# NEXORA AI — Backend

REST API for the NEXORA AI app (Ultimate). Node.js 20+ / TypeScript / Express.
Free app: no ads, no payments. Supabase PostgreSQL + Storage for cloud data,
Google Gemini (free tier) for AI features.

## Setup

```bash
cd backend
npm install
cp .env.example .env
# Edit .env and fill in your own keys (see below)
npm run dev        # development (auto-reload)
npm run build      # compile TypeScript -> dist/
npm start          # run the compiled server
npm test           # Node built-in test runner
```

Default port: `3000` (override with `PORT` in `.env`).

### Keys you need (all free tiers)

| Key | Where to get it | Needed for |
| --- | --- | --- |
| `GEMINI_API_KEY` | https://aistudio.google.com/app/apikey | Chat, images, documents, coding, BuildHub |
| `SUPABASE_URL` + `SUPABASE_ANON_KEY` | https://supabase.com (new free project) | Cloud projects/chats/memories, login |
| `SUPABASE_SERVICE_ROLE_KEY` | Same Supabase project → Settings → API | Server-side admin operations only |
| `SERPER_API_KEY` (optional) | https://serper.dev | Web search (otherwise free DuckDuckGo HTML is used) |

After creating a Supabase project, run `src/db/schema.sql` in the Supabase SQL
editor to create the tables (`profiles`, `projects`, `chats`, `memories`,
`build_jobs`) with Row Level Security.

**Never commit `.env`, and never paste real keys into chat.** `.env` is git-ignored.

## Endpoints

| Method & path | Description |
| --- | --- |
| `GET /health` | Liveness + which providers are configured (no secrets) |
| `POST /api/chat` | AI chat. Body: `{ messages: [{ role, content }], systemPrompt? }` |
| `POST /api/search` | Web search. Body: `{ query }` → `{ results, citations }` |
| `POST /api/images` | AI image generation. Body: `{ prompt }` → `{ imageBase64, mimeType }` |
| `POST /api/voice/transcribe` | Multipart `audio` file → transcript |
| `POST /api/voice/tts` | Body: `{ text }` → audio |
| `POST /api/video/analyze` | Multipart `video` (+ title/description) → analysis |
| `POST /api/documents/analyze` | JSON `{ text }` or multipart `file` (.txt/.md/.csv/.json) → summary |
| `POST /api/coding` | Body: `{ task: generate\|debug\|explain\|review, prompt, language?, code? }` |
| `POST /api/buildhub/generate` | Body: `{ prompt, projectType? }` → `{ files: { path: content } }` |
| `POST /api/buildhub/export-zip` | Body: `{ projectName?, files: { path: content } }` → real `.zip` download |
| `GET /api/projects` | List own projects |
| `POST /api/projects` | Create project. Body: `{ title, description?, type?, files? }` |
| `GET /api/projects/:id` | Get one project |
| `PATCH /api/projects/:id` | Update a project |
| `DELETE /api/projects/:id` | Delete a project |

Auth is optional: no `Authorization` header = guest mode. With Supabase
configured, `Authorization: Bearer <supabase-jwt>` identifies the user and
their projects live in Supabase; guests use the local JSON store (`data/`).

## Honest limits

- **Chat, images, documents, coding, BuildHub generate** need `GEMINI_API_KEY`.
  Without it they return **503 with a setup message — never a fake answer,
  fake image, or fake code**. Free-tier quota (429) is reported honestly.
- **Voice (transcribe + TTS) is NOT configured.** Both endpoints return 503.
  No speech provider is wired in; add one in `src/routes/voice.ts`.
- **Video analysis is NOT configured.** `POST /api/video/analyze` returns 503.
  No video AI provider (Gemini video / Veo) is wired in.
- **Web search** works without any key (DuckDuckGo HTML). With `SERPER_API_KEY`
  it uses Serper instead. Results are real search results, never invented.
- **Projects** work without Supabase (local JSON file in `data/projects.json`,
  guest mode, data stays on this machine). With Supabase + login they sync to
  the cloud with RLS. Guest data is NOT synced.
- **Documents** only supports plain-text files (`.txt`, `.md`, `.csv`, `.json`).
  PDF/DOCX parsing is not configured yet.
- **BuildHub never executes generated code** on the server. It only returns
  code as text and zips files. Building/running an app still needs a build
  environment (e.g. GitHub Actions) — see the app's BuildHub screen.
- **No real-time features yet** (no WebSockets/streaming); chat is request/response.
- Rate limit: 100 requests / 15 min per IP on `/api/*`. Upload caps: JSON 6 MB,
  audio 10 MB, video 50 MB, documents 5 MB, zip export 5 MB total.
