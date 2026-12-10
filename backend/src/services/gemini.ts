import { config, hasGemini } from '../config';

const GEMINI_BASE = 'https://generativelanguage.googleapis.com/v1beta/models';

export interface GeminiPart {
  text?: string;
  inlineData?: { mimeType: string; data: string };
}

export interface GeminiResponse {
  text: string;
  imageBase64?: string;
  imageMimeType?: string;
}

/**
 * Call a Gemini model. Throws an Error with `status = 503` when no API key is
 * configured — callers turn that into a setup message and NEVER fake an answer.
 */
export async function callGemini(
  model: string,
  parts: GeminiPart[],
  opts: { temperature?: number; maxOutputTokens?: number } = {},
): Promise<GeminiResponse> {
  if (!hasGemini()) {
    const err = new Error(
      'GEMINI_API_KEY is not set. Add a free key from https://aistudio.google.com/app/apikey to your .env file and restart the server.',
    ) as Error & { status?: number };
    err.status = 503;
    throw err;
  }

  const url = `${GEMINI_BASE}/${model}:generateContent?key=${encodeURIComponent(config.geminiApiKey)}`;
  const res = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [{ parts }],
      generationConfig: {
        temperature: opts.temperature ?? 0.7,
        maxOutputTokens: opts.maxOutputTokens ?? 4096,
      },
    }),
  });

  if (!res.ok) {
    const body = await res.text().catch(() => '');
    const err = new Error(
      `Gemini API error (${res.status}). ${res.status === 429 ? 'Free-tier quota reached — try again later.' : 'Check GEMINI_API_KEY and try again.'}`,
    ) as Error & { status?: number };
    err.status = res.status === 429 ? 429 : 502;
    // Log status only — never log the key or full response body.
    console.error(`[gemini] upstream error status=${res.status} body_len=${body.length}`);
    throw err;
  }

  const data = (await res.json()) as {
    candidates?: Array<{
      content?: { parts?: Array<{ text?: string; inlineData?: { mimeType: string; data: string } }> };
    }>;
  };
  const candidateParts = data.candidates?.[0]?.content?.parts ?? [];
  let text = '';
  let imageBase64: string | undefined;
  let imageMimeType: string | undefined;
  for (const p of candidateParts) {
    if (p.text) text += p.text;
    if (p.inlineData) {
      imageBase64 = p.inlineData.data;
      imageMimeType = p.inlineData.mimeType;
    }
  }
  return { text, imageBase64, imageMimeType };
}

/** Plain-text chat/completion helper. */
export async function geminiText(
  model: string,
  prompt: string,
  opts?: { temperature?: number; maxOutputTokens?: number; systemPrompt?: string },
): Promise<string> {
  const parts: GeminiPart[] = [];
  if (opts?.systemPrompt) parts.push({ text: opts.systemPrompt });
  parts.push({ text: prompt });
  const out = await callGemini(model, parts, opts);
  return out.text;
}

export const CHAT_MODEL = 'gemini-2.5-flash';
export const IMAGE_MODEL = 'gemini-2.5-flash-image';
