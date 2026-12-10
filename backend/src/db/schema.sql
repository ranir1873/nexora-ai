-- NEXORA AI — Supabase PostgreSQL schema
-- Run this in the Supabase SQL editor (free tier) after creating a project.
-- Row Level Security (RLS) is enabled on every table: users can only read/write
-- their own rows. Service-role key bypasses RLS (server use only).

create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------- profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  full_name text,
  username text unique,
  country text,
  language text check (language in ('bn', 'hi', 'en')) default 'en',
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
create policy "users can view own profile"
  on public.profiles for select using (auth.uid() = id);
create policy "users can insert own profile"
  on public.profiles for insert with check (auth.uid() = id);
create policy "users can update own profile"
  on public.profiles for update using (auth.uid() = id);
create policy "users can delete own profile"
  on public.profiles for delete using (auth.uid() = id);

-- ---------------------------------------------------------------- projects
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  description text,
  type text,
  files jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.projects enable row level security;
create policy "owners can manage own projects"
  on public.projects for all using (auth.uid() = owner_id);

-- ---------------------------------------------------------------- chats
create table if not exists public.chats (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  project_id uuid references public.projects (id) on delete set null,
  title text,
  messages jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.chats enable row level security;
create policy "owners can manage own chats"
  on public.chats for all using (auth.uid() = owner_id);

-- ---------------------------------------------------------------- memories
-- Long-term facts the user asked NEXORA to remember (per user, private).
create table if not exists public.memories (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  key text not null,
  value text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, key)
);
alter table public.memories enable row level security;
create policy "owners can manage own memories"
  on public.memories for all using (auth.uid() = owner_id);

-- ---------------------------------------------------------------- build_jobs
-- Records a BuildHub code-generation / export job and its outcome.
create table if not exists public.build_jobs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users (id) on delete set null,
  project_id uuid references public.projects (id) on delete set null,
  prompt text not null,
  status text not null check (status in ('pending', 'done', 'failed')) default 'pending',
  file_count int not null default 0,
  error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.build_jobs enable row level security;
create policy "owners can view own build jobs"
  on public.build_jobs for select using (auth.uid() = owner_id);
create policy "owners can insert own build jobs"
  on public.build_jobs for insert with check (auth.uid() = owner_id);

-- Storage bucket for user uploads (avatars, documents, generated images).
-- Create in the Supabase dashboard: Storage -> New bucket "nexora-uploads" (private),
-- then add a policy allowing authenticated users to upload to their own folder.
-- insert into storage.buckets (id, name, public) values ('nexora-uploads', 'nexora-uploads', false);
