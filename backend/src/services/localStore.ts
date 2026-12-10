import { promises as fs } from 'fs';
import path from 'path';

/**
 * Local JSON file store — guest-mode fallback when Supabase is not configured.
 * Data lives in backend/data/<collection>.json and is never synced to the cloud.
 */
const DATA_DIR = path.join(__dirname, '..', '..', 'data');

export interface ProjectRecord {
  id: string;
  ownerId: string | null; // null = guest
  title: string;
  description?: string;
  type?: string;
  files?: Record<string, string>;
  createdAt: string;
  updatedAt: string;
}

async function readCollection<T>(name: string): Promise<T[]> {
  try {
    const raw = await fs.readFile(path.join(DATA_DIR, `${name}.json`), 'utf-8');
    const parsed = JSON.parse(raw) as T[];
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

async function writeCollection<T>(name: string, rows: T[]): Promise<void> {
  await fs.mkdir(DATA_DIR, { recursive: true });
  const tmp = path.join(DATA_DIR, `.${name}.tmp`);
  await fs.writeFile(tmp, JSON.stringify(rows, null, 2), 'utf-8');
  await fs.rename(tmp, path.join(DATA_DIR, `${name}.json`));
}

export const localStore = {
  async listProjects(ownerId: string | null): Promise<ProjectRecord[]> {
    const all = await readCollection<ProjectRecord>('projects');
    return all.filter((p) => p.ownerId === ownerId);
  },
  async getProject(id: string, ownerId: string | null): Promise<ProjectRecord | null> {
    const all = await readCollection<ProjectRecord>('projects');
    return all.find((p) => p.id === id && p.ownerId === ownerId) ?? null;
  },
  async createProject(p: ProjectRecord): Promise<ProjectRecord> {
    const all = await readCollection<ProjectRecord>('projects');
    all.push(p);
    await writeCollection('projects', all);
    return p;
  },
  async updateProject(
    id: string,
    ownerId: string | null,
    patch: Partial<ProjectRecord>,
  ): Promise<ProjectRecord | null> {
    const all = await readCollection<ProjectRecord>('projects');
    const idx = all.findIndex((p) => p.id === id && p.ownerId === ownerId);
    if (idx === -1) return null;
    all[idx] = { ...all[idx], ...patch, updatedAt: new Date().toISOString() };
    await writeCollection('projects', all);
    return all[idx];
  },
  async deleteProject(id: string, ownerId: string | null): Promise<boolean> {
    const all = await readCollection<ProjectRecord>('projects');
    const kept = all.filter((p) => !(p.id === id && p.ownerId === ownerId));
    if (kept.length === all.length) return false;
    await writeCollection('projects', kept);
    return true;
  },
};

export function newId(): string {
  return `${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 10)}`;
}
