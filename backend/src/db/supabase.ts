import { createClient, type SupabaseClient } from '@supabase/supabase-js';
import { config, hasSupabase } from '../config';

/**
 * Supabase client. Returns null when SUPABASE_URL / SUPABASE_ANON_KEY are not
 * set — callers must fall back to the local guest store in that case.
 * The service-role client is only created when SUPABASE_SERVICE_ROLE_KEY is
 * set, and is only used server-side (never exposed to clients).
 */
let anonClient: SupabaseClient | null = null;
let serviceClient: SupabaseClient | null = null;

export function getSupabase(): SupabaseClient | null {
  if (!hasSupabase()) return null;
  if (!anonClient) {
    anonClient = createClient(config.supabaseUrl, config.supabaseAnonKey);
  }
  return anonClient;
}

export function getSupabaseService(): SupabaseClient | null {
  if (!hasSupabase() || !config.supabaseServiceRoleKey) return null;
  if (!serviceClient) {
    serviceClient = createClient(config.supabaseUrl, config.supabaseServiceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });
  }
  return serviceClient;
}

export function isSupabaseConfigured(): boolean {
  return hasSupabase();
}
