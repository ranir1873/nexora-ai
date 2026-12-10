import type { NextFunction, Request, Response } from 'express';
import { getSupabase } from '../db/supabase';

export interface AuthedRequest extends Request {
  /** Supabase user id when a valid token was supplied; undefined in guest mode. */
  userId?: string;
  isGuest: boolean;
}

/**
 * Optional Bearer authentication. Guest mode is always allowed:
 * - No Authorization header  -> guest request (userId undefined).
 * - `Authorization: Bearer <supabase-jwt>` -> verified against Supabase when
 *   configured; invalid tokens are rejected with 401.
 * - When Supabase is not configured, any Bearer token is rejected (we cannot
 *   verify it) and the caller should use guest mode instead.
 */
export async function optionalAuth(
  req: Request,
  _res: Response,
  next: NextFunction,
): Promise<void> {
  const r = req as AuthedRequest;
  r.isGuest = true;
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) {
    next();
    return;
  }
  const token = header.slice('Bearer '.length).trim();
  const supabase = getSupabase();
  if (!supabase) {
    const err = new Error(
      'Authentication is unavailable: Supabase is not configured on this server. Use guest mode (no Authorization header).',
    ) as Error & { status?: number };
    err.status = 401;
    next(err);
    return;
  }
  const { data, error } = await supabase.auth.getUser(token);
  if (error || !data.user) {
    const err = new Error('Invalid or expired token.') as Error & { status?: number };
    err.status = 401;
    next(err);
    return;
  }
  r.userId = data.user.id;
  r.isGuest = false;
  next();
}

/** Require a logged-in user (used by endpoints that have no guest fallback). */
export function requireAuth(req: Request, _res: Response, next: NextFunction): void {
  const r = req as AuthedRequest;
  if (r.isGuest || !r.userId) {
    const err = new Error('Login required for this endpoint.') as Error & { status?: number };
    err.status = 401;
    next(err);
    return;
  }
  next();
}
