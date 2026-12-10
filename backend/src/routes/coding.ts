import { Router, type Request, type Response } from 'express';
import { geminiText, CHAT_MODEL } from '../services/gemini';
import { providerNotConfigured, hasGemini } from '../config';

export const codingRouter = Router();

const TASKS = ['generate', 'debug', 'explain', 'review'] as const;
type CodingTask = (typeof TASKS)[number];

/**
 * POST /api/coding
 * Body: { task: 'generate'|'debug'|'explain'|'review', prompt: string, language?: string, code?: string }
 * Code generation / debugging / explanation via Gemini when configured.
 * Without GEMINI_API_KEY: 503 — never fake code.
 * NOTE: generated code is returned as text only. It is NEVER executed on the server.
 */
codingRouter.post('/', async (req: Request, res: Response) => {
  const { task, prompt, language, code } = req.body as {
    task?: string;
    prompt?: string;
    language?: string;
    code?: string;
  };

  if (!task || !(TASKS as readonly string[]).includes(task)) {
    return res.status(400).json({ error: 'validation_error', message: `task must be one of: ${TASKS.join(', ')}.` });
  }
  if (typeof prompt !== 'string' || prompt.trim().length === 0 || prompt.length > 10000) {
    return res.status(400).json({ error: 'validation_error', message: 'prompt must be a non-empty string up to 10000 characters.' });
  }
  if (code !== undefined && (typeof code !== 'string' || code.length > 50000)) {
    return res.status(400).json({ error: 'validation_error', message: 'code must be a string up to 50000 characters.' });
  }
  if (language !== undefined && (typeof language !== 'string' || language.length > 50)) {
    return res.status(400).json({ error: 'validation_error', message: 'language must be a string up to 50 characters.' });
  }

  if (!hasGemini()) {
    return res
      .status(503)
      .json(providerNotConfigured('Coding assistant (Gemini)', 'Set GEMINI_API_KEY in .env (free key from https://aistudio.google.com/app/apikey) and restart the server.'));
  }

  const lang = language?.trim() || 'any language';
  const taskPrompt: Record<CodingTask, string> = {
    generate: `Write clean, well-commented code in ${lang} for the following request. Return code in fenced code blocks with a short explanation.`,
    debug: `Find and fix the bug in the following ${lang} code. Explain the cause, then show the corrected code.`,
    explain: `Explain the following ${lang} code clearly, step by step, for a beginner.`,
    review: `Review the following ${lang} code for bugs, security issues and style. List concrete improvements.`,
  };
  const fullPrompt = `${taskPrompt[task as CodingTask]}\n\nRequest: ${prompt.trim()}${code ? `\n\nCode:\n\`\`\`\n${code}\n\`\`\`` : ''}`;

  const result = await geminiText(CHAT_MODEL, fullPrompt, {
    systemPrompt: 'You are NEXORA, an expert coding assistant. Output code only in fenced code blocks.',
    maxOutputTokens: 4096,
  });
  return res.json({ task, language: lang, result, model: CHAT_MODEL });
});
