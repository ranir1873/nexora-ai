import { Router, type Request, type Response } from 'express';
import multer from 'multer';
import { geminiText, CHAT_MODEL } from '../services/gemini';
import { providerNotConfigured, hasGemini } from '../config';

export const documentsRouter = Router();

// Plain-text document uploads capped at 5 MB.
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024, files: 1 },
});

const MAX_TEXT_CHARS = 100_000;

/**
 * POST /api/documents/analyze
 * Accepts either:
 *  - JSON body: { text: string, instruction?: string }
 *  - Multipart: text file field "file" (.txt/.md/.csv/.json), optional "instruction" field
 * Extracts the text and summarises/answers via Gemini when configured.
 * Without GEMINI_API_KEY: 503 — never a fake summary.
 * Only plain-text formats are supported in this build (no PDF/DOCX parsing yet).
 */
documentsRouter.post('/analyze', upload.single('file'), async (req: Request, res: Response) => {
  const instruction =
    typeof req.body?.instruction === 'string' ? req.body.instruction : 'Summarise this document in clear bullet points.';
  let text = '';

  if (req.file) {
    const okTypes = ['text/plain', 'text/markdown', 'text/csv', 'application/json'];
    const name = req.file.originalname.toLowerCase();
    const okExt = /\.(txt|md|markdown|csv|json)$/.test(name);
    if (!okTypes.includes(req.file.mimetype) && !okExt) {
      return res.status(400).json({
        error: 'validation_error',
        message: 'Only plain-text files are supported (.txt, .md, .csv, .json). PDF/DOCX parsing is not configured yet.',
      });
    }
    text = req.file.buffer.toString('utf-8');
  } else if (typeof req.body?.text === 'string') {
    text = req.body.text;
  } else {
    return res.status(400).json({ error: 'validation_error', message: 'Provide document text as JSON { text } or upload a file as "file".' });
  }

  text = text.trim();
  if (text.length === 0) {
    return res.status(400).json({ error: 'validation_error', message: 'Document text is empty.' });
  }
  if (text.length > MAX_TEXT_CHARS) {
    return res.status(400).json({ error: 'validation_error', message: `Document too long (max ${MAX_TEXT_CHARS} characters).` });
  }

  if (!hasGemini()) {
    return res
      .status(503)
      .json(providerNotConfigured('Document analysis (Gemini)', 'Set GEMINI_API_KEY in .env (free key from https://aistudio.google.com/app/apikey) and restart the server.'));
  }

  const result = await geminiText(
    CHAT_MODEL,
    `Instruction: ${instruction}\n\nDocument:\n${text}`,
    { systemPrompt: 'You are NEXORA, an AI document assistant. Analyse only the document provided.', maxOutputTokens: 2048 },
  );
  return res.json({ analysis: result, charsProcessed: text.length, model: CHAT_MODEL });
});
