import { Router, type Request, type Response } from 'express';
import multer from 'multer';
import { providerNotConfigured } from '../config';

export const videoRouter = Router();

// Video metadata / small clips capped at 50 MB; stored in memory only.
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 50 * 1024 * 1024, files: 1 },
});

/**
 * POST /api/video/analyze
 * Multipart: video file field "video" (optional) + JSON fields title/description.
 * No video-analysis provider (e.g. Gemini video / Veo) is configured in this
 * build, so this endpoint always returns 503 with a setup message.
 * It NEVER returns a fake analysis. To enable: wire a provider in this file.
 */
videoRouter.post('/analyze', upload.single('video'), (req: Request, res: Response) => {
  const { title, description } = req.body as { title?: string; description?: string };
  if (req.file) {
    // Accepted for size/type validation only; no provider exists to analyse it.
    const okTypes = ['video/mp4', 'video/webm', 'video/quicktime', 'video/x-matroska'];
    if (!okTypes.includes(req.file.mimetype)) {
      return res.status(400).json({ error: 'validation_error', message: `Unsupported video type: ${req.file.mimetype}. Use mp4, webm, mov or mkv.` });
    }
  }
  void title;
  void description;
  return res
    .status(503)
    .json(providerNotConfigured('Video analysis', 'No video AI provider is configured yet (Gemini video / Veo). Add a provider in src/routes/video.ts and set its key in .env.'));
});
