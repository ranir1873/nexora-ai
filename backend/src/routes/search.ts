import { Router, type Request, type Response } from 'express';
import { webSearch } from '../services/search';

export const searchRouter = Router();

/**
 * POST /api/search
 * Body: { query: string }
 * Returns: { query, results: [{ title, url, snippet }], citations: string[] }
 * Uses Serper when SERPER_API_KEY is set, otherwise free DuckDuckGo HTML.
 * If the search provider fails, returns 502 — never invented results.
 */
searchRouter.post('/', async (req: Request, res: Response) => {
  const { query } = req.body as { query?: string };
  if (typeof query !== 'string' || query.trim().length === 0 || query.length > 500) {
    return res.status(400).json({ error: 'validation_error', message: 'query must be a non-empty string up to 500 characters.' });
  }
  const results = await webSearch(query.trim());
  return res.json({
    query: query.trim(),
    results,
    citations: results.map((r) => r.url),
  });
});
