-- Label Check: run once in Supabase > SQL Editor (safe to run again)
-- Project: Browser Tools (the same project and sign-in as the Exercise Tool)

-- One row per scan: the result and the web pages it was based on
create table if not exists public.label_scans (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at  timestamptz not null default now(),
  product     text,
  level       text,
  data        jsonb not null,
  sources     jsonb
);
create index if not exists label_scans_user_time on public.label_scans (user_id, created_at desc);

-- One row per user: model, region, Australian-sources list and dietary profile
create table if not exists public.label_settings (
  user_id     uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data        jsonb not null,
  updated_at  timestamptz not null default now()
);

-- each signed-in user can only see and change their own rows
alter table public.label_scans enable row level security;
drop policy if exists "own label scans" on public.label_scans;
create policy "own label scans" on public.label_scans
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

alter table public.label_settings enable row level security;
drop policy if exists "own label settings" on public.label_settings;
create policy "own label settings" on public.label_settings
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke all on public.label_scans, public.label_settings from anon;
grant select, insert, update, delete on public.label_scans, public.label_settings to authenticated;
