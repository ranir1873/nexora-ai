import { Router, type Request, type Response } from 'express';
import { getSupabase } from '../db/supabase';
import { localStore, newId, type ProjectRecord } from '../services/localStore';
import type { AuthedRequest } from '../middleware/auth';

export const projectsRouter = Router();

function ownerId(req: Request): string | null {
  return (req as AuthedRequest).userId ?? null;
}

/** Supabase path: returns null when Supabase is not configured. */
async function supabaseList(owner: string | null): Promise<ProjectRecord[] | null> {
  const sb = getSupabase();
  if (!sb || !owner) return null;
  const { data, error } = await sb
    .from('projects')
    .select('*')
    .eq('owner_id', owner)
    .order('updated_at', { ascending: false });
  if (error) throw Object.assign(new Error(`Supabase error: ${error.message}`), { status: 502 });
  return (data ?? []).map((r) => ({
    id: r.id as string,
    ownerId: r.owner_id as string,
    title: r.title as string,
    description: r.description as string | undefined,
    type: r.type as string | undefined,
    files: (r.files ?? {}) as Record<string, string>,
    createdAt: r.created_at as string,
    updatedAt: r.updated_at as string,
  }));
}

async function supabaseCreate(owner: string, p: ProjectRecord): Promise<ProjectRecord | null> {
  const sb = getSupabase();
  if (!sb) return null;
  const { error } = await sb.from('projects').insert({
    id: p.id,
    owner_id: owner,
    title: p.title,
    description: p.description ?? null,
    type: p.type ?? null,
    files: p.files ?? {},
  });
  if (error) throw Object.assign(new Error(`Supabase error: ${error.message}`), { status: 502 });
  return p;
}

async function supabaseUpdate(owner: string, id: string, patch: Partial<ProjectRecord>): Promise<ProjectRecord | null> {
  const sb = getSupabase();
  if (!sb) return null;
  const { data, error } = await sb
    .from('projects')
    .update({
      title: patch.title,
      description: patch.description ?? null,
      type: patch.type ?? null,
      files: patch.files ?? undefined,
      updated_at: new Date().toISOString(),
    })
    .eq('id', id)
    .eq('owner_id', owner)
    .select()
    .single();
  if (error) return null;
  return {
    id: data.id as string,
    ownerId: data.owner_id as string,
    title: data.title as string,
    description: data.description as string | undefined,
    type: data.type as string | undefined,
    files: (data.files ?? {}) as Record<string, string>,
    createdAt: data.created_at as string,
    updatedAt: data.updated_at as string,
  };
}

async function supabaseDelete(owner: string, id: string): Promise<boolean | null> {
  const sb = getSupabase();
  if (!sb) return null;
  const { error, count } = await sb.from('projects').delete({ count: 'exact' }).eq('id', id).eq('owner_id', owner);
  if (error) throw Object.assign(new Error(`Supabase error: ${error.message}`), { status: 502 });
  return (count ?? 0) > 0;
}

/** GET /api/projects — list own projects (guest: local store; logged-in + Supabase: cloud). */
projectsRouter.get('/', async (req: Request, res: Response) => {
  const owner = ownerId(req);
  const cloud = await supabaseList(owner);
  if (cloud) return res.json({ projects: cloud, storage: 'supabase' });
  const local = await localStore.listProjects(owner);
  return res.json({ projects: local, storage: 'local' });
});

/** POST /api/projects — create. Body: { title, description?, type?, files? } */
projectsRouter.post('/', async (req: Request, res: Response) => {
  const { title, description, type, files } = req.body as {
    title?: string;
    description?: string;
    type?: string;
    files?: Record<string, string>;
  };
  if (typeof title !== 'string' || title.trim().length === 0 || title.length > 200) {
    return res.status(400).json({ error: 'validation_error', message: 'title must be a non-empty string up to 200 characters.' });
  }
  if (files !== undefined && (typeof files !== 'object' || Array.isArray(files))) {
    return res.status(400).json({ error: 'validation_error', message: 'files must be an object mapping paths to contents.' });
  }
  const now = new Date().toISOString();
  const project: ProjectRecord = {
    id: newId(),
    ownerId: ownerId(req),
    title: title.trim(),
    description: typeof description === 'string' ? description : undefined,
    type: typeof type === 'string' ? type : undefined,
    files: files ?? {},
    createdAt: now,
    updatedAt: now,
  };
  const owner = ownerId(req);
  if (owner) {
    const created = await supabaseCreate(owner, project);
    if (created) return res.status(201).json({ project: created, storage: 'supabase' });
  }
  const created = await localStore.createProject(project);
  return res.status(201).json({ project: created, storage: 'local' });
});

/** GET /api/projects/:id */
projectsRouter.get('/:id', async (req: Request, res: Response) => {
  const owner = ownerId(req);
  const cloud = await supabaseList(owner);
  if (cloud) {
    const found = cloud.find((p) => p.id === req.params.id);
    if (!found) return res.status(404).json({ error: 'not_found', message: 'Project not found.' });
    return res.json({ project: found, storage: 'supabase' });
  }
  const found = await localStore.getProject(req.params.id, owner);
  if (!found) return res.status(404).json({ error: 'not_found', message: 'Project not found.' });
  return res.json({ project: found, storage: 'local' });
});

/** PATCH /api/projects/:id — update title/description/type/files */
projectsRouter.patch('/:id', async (req: Request, res: Response) => {
  const owner = ownerId(req);
  const patch: Partial<ProjectRecord> = {};
  if (typeof req.body?.title === 'string') patch.title = req.body.title.slice(0, 200);
  if (typeof req.body?.description === 'string') patch.description = req.body.description;
  if (typeof req.body?.type === 'string') patch.type = req.body.type;
  if (req.body?.files && typeof req.body.files === 'object') patch.files = req.body.files;
  if (Object.keys(patch).length === 0) {
    return res.status(400).json({ error: 'validation_error', message: 'Nothing to update.' });
  }
  if (owner) {
    const updated = await supabaseUpdate(owner, req.params.id, patch);
    if (updated) return res.json({ project: updated, storage: 'supabase' });
  }
  const updated = await localStore.updateProject(req.params.id, owner, patch);
  if (!updated) return res.status(404).json({ error: 'not_found', message: 'Project not found.' });
  return res.json({ project: updated, storage: 'local' });
});

/** DELETE /api/projects/:id */
projectsRouter.delete('/:id', async (req: Request, res: Response) => {
  const owner = ownerId(req);
  if (owner) {
    const deleted = await supabaseDelete(owner, req.params.id);
    if (deleted) return res.json({ deleted: true, storage: 'supabase' });
    if (deleted === false) return res.status(404).json({ error: 'not_found', message: 'Project not found.' });
  }
  const deleted = await localStore.deleteProject(req.params.id, owner);
  if (!deleted) return res.status(404).json({ error: 'not_found', message: 'Project not found.' });
  return res.json({ deleted: true, storage: 'local' });
});
