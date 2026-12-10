import { Router, type Request, type Response } from 'express';
import archiver from 'archiver';
import { geminiText, CHAT_MODEL } from '../services/gemini';
import { providerNotConfigured, hasGemini } from '../config';

export const buildHubRouter = Router();

const MAX_FILES = 200;
const MAX_TOTAL_BYTES = 5 * 1024 * 1024; // 5 MB total zip content
const MAX_FILE_BYTES = 1 * 1024 * 1024;

/** Reject absolute paths, traversal and empty names. */
export function isSafePath(p: string): boolean {
  if (typeof p !== 'string' || p.length === 0 || p.length > 200) return false;
  if (p.startsWith('/') || p.startsWith('\\') || /^[a-zA-Z]:/.test(p)) return false;
  const parts = p.split(/[\\/]/);
  return parts.every((seg) => seg !== '' && seg !== '.' && seg !== '..');
}

/**
 * POST /api/buildhub/generate
 * Body: { prompt: string, projectType?: string }
 * Asks Gemini to design a project and return a JSON map of { "path": "file content" }.
 * Without GEMINI_API_KEY: 503. Generated code is returned as text only and is
 * NEVER executed on the server.
 */
buildHubRouter.post('/generate', async (req: Request, res: Response) => {
  const { prompt, projectType } = req.body as { prompt?: string; projectType?: string };
  if (typeof prompt !== 'string' || prompt.trim().length === 0 || prompt.length > 5000) {
    return res.status(400).json({ error: 'validation_error', message: 'prompt must be a non-empty string up to 5000 characters.' });
  }
  if (projectType !== undefined && (typeof projectType !== 'string' || projectType.length > 100)) {
    return res.status(400).json({ error: 'validation_error', message: 'projectType must be a string up to 100 characters.' });
  }
  if (!hasGemini()) {
    return res
      .status(503)
      .json(providerNotConfigured('BuildHub code generation (Gemini)', 'Set GEMINI_API_KEY in .env (free key from https://aistudio.google.com/app/apikey) and restart the server.'));
  }

  const type = projectType?.trim() || 'web app';
  const raw = await geminiText(
    CHAT_MODEL,
    `Design a complete, minimal ${type} for this request: ${prompt.trim()}\n\n` +
      `Reply with ONLY a JSON object mapping file paths to file contents, e.g. {"index.html": "<!doctype html>...", "README.md": "..."}. ` +
      `Keep it to at most 20 files, each file under 8000 characters. No markdown fences, no commentary — raw JSON only.`,
    { systemPrompt: 'You are NEXORA BuildHub. You output only raw JSON mapping file paths to file contents.', maxOutputTokens: 8192 },
  );

  let files: Record<string, string>;
  try {
    const cleaned = raw.replace(/^```(?:json)?\s*/i, '').replace(/\s*```$/i, '').trim();
    files = JSON.parse(cleaned) as Record<string, string>;
  } catch {
    return res.status(502).json({ error: 'generation_failed', message: 'The AI response was not valid JSON. Try again with a simpler prompt.' });
  }
  if (!files || typeof files !== 'object' || Array.isArray(files)) {
    return res.status(502).json({ error: 'generation_failed', message: 'The AI response was not a file map. Try again.' });
  }
  const entries = Object.entries(files).filter(([p, c]) => isSafePath(p) && typeof c === 'string');
  if (entries.length === 0) {
    return res.status(502).json({ error: 'generation_failed', message: 'The AI returned no valid files. Try again.' });
  }
  return res.json({ projectType: type, files: Object.fromEntries(entries.slice(0, 20)), model: CHAT_MODEL });
});

/**
 * POST /api/buildhub/export-zip
 * Body: { projectName?: string, files: { "path/to/file": "content", ... } }
 * Creates a REAL .zip of the supplied files and streams it back.
 * Paths are validated (no traversal/absolute), total size capped at 5 MB.
 * Files are never executed — they are only zipped.
 */
buildHubRouter.post('/export-zip', (req: Request, res: Response) => {
  const { projectName, files } = req.body as { projectName?: string; files?: Record<string, string> };
  if (!files || typeof files !== 'object' || Array.isArray(files) || Object.keys(files).length === 0) {
    return res.status(400).json({ error: 'validation_error', message: 'files must be a non-empty object mapping paths to contents.' });
  }
  const entries = Object.entries(files);
  if (entries.length > MAX_FILES) {
    return res.status(400).json({ error: 'validation_error', message: `Too many files (max ${MAX_FILES}).` });
  }
  let total = 0;
  for (const [p, c] of entries) {
    if (!isSafePath(p)) {
      return res.status(400).json({ error: 'validation_error', message: `Unsafe file path: ${p}` });
    }
    if (typeof c !== 'string') {
      return res.status(400).json({ error: 'validation_error', message: `Content for ${p} must be a string.` });
    }
    const bytes = Buffer.byteLength(c, 'utf-8');
    if (bytes > MAX_FILE_BYTES) {
      return res.status(400).json({ error: 'validation_error', message: `File too large: ${p} (max 1 MB each).` });
    }
    total += bytes;
  }
  if (total > MAX_TOTAL_BYTES) {
    return res.status(400).json({ error: 'validation_error', message: 'Total files too large (max 5 MB).' });
  }

  const safeName = (projectName ?? 'nexora-project').replace(/[^a-zA-Z0-9-_]/g, '-').slice(0, 50) || 'nexora-project';
  res.setHeader('Content-Type', 'application/zip');
  res.setHeader('Content-Disposition', `attachment; filename="${safeName}.zip"`);

  const archive = archiver('zip', { zlib: { level: 9 } });
  archive.on('error', (err: Error) => {
    if (!res.headersSent) res.status(500).json({ error: 'zip_failed', message: err.message });
    else res.end();
  });
  archive.pipe(res);
  for (const [p, c] of entries) archive.append(c, { name: p });
  void archive.finalize();
});
