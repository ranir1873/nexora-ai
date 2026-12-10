import { Router, type Request, type Response } from 'express';
import { callGemini, IMAGE_MODEL } from '../services/gemini';
import { providerNotConfigured, hasGemini } from '../config';

export const imagesRouter = Router();

/**
 * POST /api/images
 * Body: { prompt: string, aspectRatio?: string }
 * Returns: { imageBase64, mimeType, model } on success.
 * Without GEMINI_API_KEY: 503 — never a placeholder/fake image.
 */
imagesRouter.post('/', async (req: Request, res: Response) => {
  const { prompt } = req.body as { prompt?: string };
  if (typeof prompt !== 'string' || prompt.trim().length === 0 || prompt.length > 2000) {
    return res.status(400).json({ error: 'validation_error', message: 'prompt must be a non-empty string up to 2000 characters.' });
  }
  if (!hasGemini()) {
    return res
      .status(503)
      .json(providerNotConfigured('Gemini image generation', 'Set GEMINI_API_KEY in .env (free key from https://aistudio.google.com/app/apikey) and restart the server.'));
  }
  const out = await callGemini(IMAGE_MODEL, [{ text: prompt.trim() }], { temperature: 0.8 });
  if (!out.imageBase64) {
    return res.status(502).json({ error: 'generation_failed', message: 'The image model returned no image. Try a different prompt.' });
  }
  return res.json({ imageBase64: out.imageBase64, mimeType: out.imageMimeType ?? 'image/png', model: IMAGE_MODEL });
});
