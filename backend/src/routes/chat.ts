import { Router, type Request, type Response } from 'express';
import { geminiText, CHAT_MODEL } from '../services/gemini';
import { providerNotConfigured, hasGemini } from '../config';

export const chatRouter = Router();

interface ChatMessage {
  role: 'user' | 'assistant' | 'system';
  content: string;
}

/**
 * POST /api/chat
 * Body: { messages: [{ role, content }], systemPrompt?: string }
 * Returns: { reply: string, model: string }
 * Without GEMINI_API_KEY: 503 with a setup message — never a fake answer.
 */
chatRouter.post('/', async (req: Request, res: Response) => {
  const { messages, systemPrompt } = req.body as {
    messages?: ChatMessage[];
    systemPrompt?: string;
  };

  if (!Array.isArray(messages) || messages.length === 0) {
    return res.status(400).json({ error: 'validation_error', message: 'messages must be a non-empty array.' });
  }
  if (messages.length > 50) {
    return res.status(400).json({ error: 'validation_error', message: 'Too many messages (max 50 per request).' });
  }
  for (const m of messages) {
    if (!m || typeof m.content !== 'string' || m.content.length === 0 || m.content.length > 20000) {
      return res.status(400).json({ error: 'validation_error', message: 'Each message needs content of 1–20000 characters.' });
    }
    if (!['user', 'assistant', 'system'].includes(m.role)) {
      return res.status(400).json({ error: 'validation_error', message: 'Message role must be user, assistant or system.' });
    }
  }

  if (!hasGemini()) {
    return res
      .status(503)
      .json(providerNotConfigured('Gemini AI chat', 'Set GEMINI_API_KEY in .env (free key from https://aistudio.google.com/app/apikey) and restart the server.'));
  }

  const transcript = messages
    .map((m) => `${m.role === 'user' ? 'User' : m.role === 'assistant' ? 'NEXORA' : 'System'}: ${m.content}`)
    .join('\n\n');

  const reply = await geminiText(CHAT_MODEL, transcript, {
    systemPrompt:
      systemPrompt ??
      'You are NEXORA, a helpful AI assistant inside the NEXORA AI app. Answer clearly and honestly. If you do not know something, say so.',
  });
  return res.json({ reply, model: CHAT_MODEL });
});
