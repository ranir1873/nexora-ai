import { Router, type Request, type Response } from 'express';
import multer from 'multer';
import { providerNotConfigured } from '../config';

export const voiceRouter = Router();

// Audio uploads capped at 10 MB; stored in memory only for this request.
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024, files: 1 },
});

/**
 * POST /api/voice/transcribe
 * Multipart: audio file field "audio".
 * No speech-to-text provider is configured in this build, so this endpoint
 * always returns 503 with a setup message. It NEVER returns fake transcription.
 * To enable: add a provider (e.g. Gemini audio or Whisper API) and wire it here.
 */
voiceRouter.post('/transcribe', upload.single('audio'), (req: Request, res: Response) => {
  void req.file; // accepted and validated, but no provider exists to process it
  return res
    .status(503)
    .json(providerNotConfigured('Speech-to-text', 'No speech provider is configured yet. Add a provider (e.g. Gemini audio / Whisper API) in src/routes/voice.ts and set its key in .env.'));
});

/**
 * POST /api/voice/tts
 * Body: { text: string, voice?: string }
 * No text-to-speech provider is configured in this build — always 503.
 * To enable: add a provider (e.g. Gemini TTS or a free TTS API) and wire it here.
 */
voiceRouter.post('/tts', (req: Request, res: Response) => {
  const { text } = req.body as { text?: string };
  if (typeof text !== 'string' || text.trim().length === 0 || text.length > 5000) {
    return res.status(400).json({ error: 'validation_error', message: 'text must be a non-empty string up to 5000 characters.' });
  }
  return res
    .status(503)
    .json(providerNotConfigured('Text-to-speech', 'No TTS provider is configured yet. Add a provider (e.g. Gemini TTS) in src/routes/voice.ts and set its key in .env.'));
});
