import test from 'node:test';
import assert from 'node:assert/strict';

// Force "no providers configured" mode BEFORE importing the app, so the
// 503-behaviour tests are deterministic regardless of the shell environment.
delete process.env.GEMINI_API_KEY;
delete process.env.SUPABASE_URL;
delete process.env.SUPABASE_ANON_KEY;
delete process.env.SUPABASE_SERVICE_ROLE_KEY;
delete process.env.SERPER_API_KEY;

const mod = await import('../dist/index.js');
// dist is CommonJS: module.exports = { default: <express app> }
const app = mod.default?.default ?? mod.default;
const { hasGemini, hasSupabase, providerNotConfigured } = await import('../dist/config.js');

let server;
let base;

test.before(async () => {
  server = app.listen(0, '127.0.0.1');
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(async () => {
  await new Promise((resolve) => server.close(resolve));
});

test('health endpoint returns ok with provider flags', async () => {
  const res = await fetch(`${base}/health`);
  assert.equal(res.status, 200);
  const body = await res.json();
  assert.equal(body.status, 'ok');
  assert.equal(body.app, 'nexora-ai-backend');
  assert.equal(body.providers.gemini, false);
  assert.equal(body.providers.supabase, false);
});

test('env validation: no providers configured without keys', () => {
  assert.equal(hasGemini(), false);
  assert.equal(hasSupabase(), false);
  const payload = providerNotConfigured('Gemini AI chat', 'Set GEMINI_API_KEY.');
  assert.equal(payload.error, 'provider_not_configured');
  assert.equal(payload.provider, 'Gemini AI chat');
  assert.match(payload.message, /GEMINI_API_KEY/);
});

test('chat returns 503 (not a fake answer) when GEMINI_API_KEY is missing', async () => {
  const res = await fetch(`${base}/api/chat`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ messages: [{ role: 'user', content: 'Hello' }] }),
  });
  assert.equal(res.status, 503);
  const body = await res.json();
  assert.equal(body.error, 'provider_not_configured');
  assert.match(body.message, /GEMINI_API_KEY/);
});

test('chat rejects an empty messages array with 400', async () => {
  const res = await fetch(`${base}/api/chat`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ messages: [] }),
  });
  assert.equal(res.status, 400);
});

test('images returns 503 when GEMINI_API_KEY is missing', async () => {
  const res = await fetch(`${base}/api/images`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ prompt: 'a cat' }),
  });
  assert.equal(res.status, 503);
});

test('voice transcribe returns 503 (never fake transcription)', async () => {
  const form = new FormData();
  form.append('audio', new Blob(['fake-audio'], { type: 'audio/mpeg' }), 'test.mp3');
  const res = await fetch(`${base}/api/voice/transcribe`, { method: 'POST', body: form });
  assert.equal(res.status, 503);
  const body = await res.json();
  assert.equal(body.error, 'provider_not_configured');
});

test('video analyze returns 503 (never fake analysis)', async () => {
  const res = await fetch(`${base}/api/video/analyze`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title: 'test' }),
  });
  assert.equal(res.status, 503);
});

test('buildhub export-zip creates a valid zip', async () => {
  const res = await fetch(`${base}/api/buildhub/export-zip`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      projectName: 'hello-app',
      files: { 'index.html': '<h1>Hello</h1>', 'README.md': '# Hello' },
    }),
  });
  assert.equal(res.status, 200);
  assert.match(res.headers.get('content-type'), /application\/zip/);
  const buf = Buffer.from(await res.arrayBuffer());
  // ZIP files start with the "PK\x03\x04" local file header signature.
  assert.equal(buf[0], 0x50);
  assert.equal(buf[1], 0x4b);
  assert.equal(buf[2], 0x03);
  assert.equal(buf[3], 0x04);
  assert.ok(buf.length > 100);
});

test('buildhub export-zip rejects path traversal', async () => {
  const res = await fetch(`${base}/api/buildhub/export-zip`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ files: { '../evil.txt': 'x' } }),
  });
  assert.equal(res.status, 400);
});

test('projects CRUD works in local guest mode', async () => {
  const created = await fetch(`${base}/api/projects`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title: 'Test Project', type: 'web app' }),
  });
  assert.equal(created.status, 201);
  const { project, storage } = await created.json();
  assert.equal(storage, 'local');
  assert.equal(project.title, 'Test Project');
  assert.ok(project.id);

  const fetched = await fetch(`${base}/api/projects/${project.id}`);
  assert.equal(fetched.status, 200);
  assert.equal((await fetched.json()).project.id, project.id);

  const listed = await fetch(`${base}/api/projects`);
  assert.equal(listed.status, 200);
  assert.ok((await listed.json()).projects.some((p) => p.id === project.id));

  const deleted = await fetch(`${base}/api/projects/${project.id}`, { method: 'DELETE' });
  assert.equal(deleted.status, 200);
  assert.equal((await deleted.json()).deleted, true);

  const gone = await fetch(`${base}/api/projects/${project.id}`);
  assert.equal(gone.status, 404);
});

test('unknown route returns 404', async () => {
  const res = await fetch(`${base}/api/nope`);
  assert.equal(res.status, 404);
});
