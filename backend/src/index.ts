import express, { type NextFunction, type Request, type Response } from 'express';
import cors from 'cors';
import rateLimit from 'express-rate-limit';
import { config, hasGemini, hasSupabase } from './config';
import { optionalAuth } from './middleware/auth';
import { chatRouter } from './routes/chat';
import { searchRouter } from './routes/search';
import { imagesRouter } from './routes/images';
import { voiceRouter } from './routes/voice';
import { videoRouter } from './routes/video';
import { documentsRouter } from './routes/documents';
import { codingRouter } from './routes/coding';
import { buildHubRouter } from './routes/buildhub';
import { projectsRouter } from './routes/projects';

const app = express();

app.use(cors());
app.use(express.json({ limit: '6mb' })); // JSON bodies capped; file uploads use multer limits per-route
app.use(express.urlencoded({ extended: false, limit: '1mb' }));

// Basic rate limiting: 100 requests / 15 min per IP (generous for a free app).
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 100,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: 'rate_limited', message: 'Too many requests — please wait a few minutes and try again.' },
});
app.use('/api/', limiter);

/** GET /health — liveness + which providers are configured (no secrets). */
app.get('/health', (_req: Request, res: Response) => {
  res.json({
    status: 'ok',
    app: 'nexora-ai-backend',
    version: '1.0.0',
    providers: {
      gemini: hasGemini(),
      supabase: hasSupabase(),
    },
    uptimeSeconds: Math.round(process.uptime()),
  });
});

app.use('/api/', optionalAuth);
app.use('/api/chat', chatRouter);
app.use('/api/search', searchRouter);
app.use('/api/images', imagesRouter);
app.use('/api/voice', voiceRouter);
app.use('/api/video', videoRouter);
app.use('/api/documents', documentsRouter);
app.use('/api/coding', codingRouter);
app.use('/api/buildhub', buildHubRouter);
app.use('/api/projects', projectsRouter);

app.use((_req: Request, res: Response) => {
  res.status(404).json({ error: 'not_found', message: 'Route not found. See README.md for the endpoint list.' });
});

// Central error handler. Never logs or returns API keys.
app.use((err: Error & { status?: number }, _req: Request, res: Response, _next: NextFunction) => {
  const status = err.status && err.status >= 400 && err.status < 600 ? err.status : 500;
  if (status >= 500) console.error(`[error] ${status} ${err.message}`);
  res.status(status).json({
    error: status === 503 ? 'provider_not_configured' : status === 429 ? 'rate_limited' : 'server_error',
    message: err.message || 'Internal server error.',
  });
});

export default app;

if (require.main === module) {
  app.listen(config.port, () => {
    console.log(`NEXORA AI backend listening on http://localhost:${config.port}`);
    console.log(`  Gemini configured: ${hasGemini()}`);
    console.log(`  Supabase configured: ${hasSupabase()}`);
    if (!hasGemini()) console.log('  NOTE: GEMINI_API_KEY not set — AI endpoints will return 503 until it is configured.');
    if (!hasSupabase()) console.log('  NOTE: Supabase not set — projects use local guest storage (data/projects.json).');
  });
}
