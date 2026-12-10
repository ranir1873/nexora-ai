import 'dotenv/config';

/** Centralised, validated environment access. Never log secret values. */
export const config = {
  port: Number(process.env.PORT ?? 3000),
  supabaseUrl: process.env.SUPABASE_URL ?? '',
  supabaseAnonKey: process.env.SUPABASE_ANON_KEY ?? '',
  supabaseServiceRoleKey: process.env.SUPABASE_SERVICE_ROLE_KEY ?? '',
  geminiApiKey: process.env.GEMINI_API_KEY ?? '',
  databaseUrl: process.env.DATABASE_URL ?? '',
  serperApiKey: process.env.SERPER_API_KEY ?? '',
};

export const hasGemini = () => config.geminiApiKey.length > 0;
export const hasSupabase = () =>
  config.supabaseUrl.length > 0 && config.supabaseAnonKey.length > 0;
export const hasSerper = () => config.serperApiKey.length > 0;

/** Standard 503 payload used when a provider is not configured. Never fake data. */
export function providerNotConfigured(provider: string, setupHint: string) {
  return {
    error: 'provider_not_configured',
    provider,
    message: `${provider} is not configured on this server. ${setupHint}`,
  };
}
