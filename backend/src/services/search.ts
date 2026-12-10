import { config, hasSerper } from '../config';

export interface SearchResult {
  title: string;
  url: string;
  snippet: string;
}

const MAX_RESULTS = 8;

/** Web search. Prefers Serper when SERPER_API_KEY is set, else DuckDuckGo HTML. */
export async function webSearch(query: string): Promise<SearchResult[]> {
  if (hasSerper()) return searchSerper(query);
  return searchDuckDuckGo(query);
}

async function searchSerper(query: string): Promise<SearchResult[]> {
  const res = await fetch('https://google.serper.dev/search', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'X-API-KEY': config.serperApiKey,
    },
    body: JSON.stringify({ q: query, num: MAX_RESULTS }),
  });
  if (!res.ok) {
    throw Object.assign(new Error(`Serper search failed (HTTP ${res.status}).`), { status: 502 });
  }
  const data = (await res.json()) as {
    organic?: Array<{ title?: string; link?: string; snippet?: string }>;
  };
  return (data.organic ?? []).slice(0, MAX_RESULTS).map((r) => ({
    title: r.title ?? '',
    url: r.link ?? '',
    snippet: r.snippet ?? '',
  }));
}

/** DuckDuckGo HTML endpoint — free, no key. Parses result links from the HTML. */
async function searchDuckDuckGo(query: string): Promise<SearchResult[]> {
  const url = `https://html.duckduckgo.com/html/?q=${encodeURIComponent(query)}`;
  const res = await fetch(url, {
    headers: { 'User-Agent': 'Mozilla/5.0 (NEXORA AI backend; +https://nexora.ai)' },
  });
  if (!res.ok) {
    throw Object.assign(new Error(`DuckDuckGo search failed (HTTP ${res.status}).`), {
      status: 502,
    });
  }
  const html = await res.text();
  const results: SearchResult[] = [];
  // Matches <a class="result__a" href="...">Title</a> ... <a class="result__snippet">Snippet</a>
  const re =
    /<a[^>]*class="result__a"[^>]*href="([^"]+)"[^>]*>(.*?)<\/a>[\s\S]{0,600}?<a[^>]*class="result__snippet"[^>]*>(.*?)<\/a>/g;
  let m: RegExpExecArray | null;
  while ((m = re.exec(html)) && results.length < MAX_RESULTS) {
    const strip = (s: string) =>
      s.replace(/<[^>]+>/g, '').replace(/&amp;/g, '&').replace(/&quot;/g, '"').trim();
    let href = strip(m[1]);
    // DuckDuckGo wraps links as /l/?uddg=<urlencoded>
    const uddg = href.match(/uddg=([^&]+)/);
    if (uddg) {
      try {
        href = decodeURIComponent(uddg[1]);
      } catch {
        /* keep original */
      }
    }
    if (href.startsWith('//')) href = `https:${href}`;
    results.push({ title: strip(m[2]), url: href, snippet: strip(m[3]) });
  }
  return results;
}
