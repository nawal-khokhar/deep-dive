-- Deep Dive: live circles. Paste this whole file into Supabase > SQL Editor and press Run.

-- Public-ish profile: name, invite code and the shared snapshot (goal + milestone names, depth).
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  name text,
  code text unique not null default substr(md5(random()::text || clock_timestamp()::text), 1, 6),
  snapshot jsonb,
  updated_at timestamptz not null default now()
);

-- Your full app data, synced between your devices. Only you can read it.
create table if not exists public.private_state (
  id uuid primary key references auth.users on delete cascade,
  state jsonb,
  updated_at timestamptz not null default now()
);

-- Who is in whose circle. Always stored both ways.
create table if not exists public.connections (
  a uuid not null references auth.users on delete cascade,
  b uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now(),
  primary key (a, b)
);

-- Cheers. Deliberately vague: just who, to whom, and when.
create table if not exists public.cheers (
  id bigint generated always as identity primary key,
  from_id uuid not null references auth.users on delete cascade,
  to_id uuid not null references auth.users on delete cascade,
  from_name text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.private_state enable row level security;
alter table public.connections enable row level security;
alter table public.cheers enable row level security;

drop policy if exists "see self and circle" on public.profiles;
create policy "see self and circle" on public.profiles for select using (
  id = auth.uid() or exists (select 1 from public.connections c where c.a = auth.uid() and c.b = profiles.id));
drop policy if exists "make own profile" on public.profiles;
create policy "make own profile" on public.profiles for insert with check (id = auth.uid());
drop policy if exists "edit own profile" on public.profiles;
create policy "edit own profile" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "own state" on public.private_state;
create policy "own state" on public.private_state for all using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "see own connections" on public.connections;
create policy "see own connections" on public.connections for select using (a = auth.uid() or b = auth.uid());

drop policy if exists "cheer your circle" on public.cheers;
create policy "cheer your circle" on public.cheers for insert with check (
  from_id = auth.uid() and exists (select 1 from public.connections c where c.a = auth.uid() and c.b = to_id));
drop policy if exists "see your cheers" on public.cheers;
create policy "see your cheers" on public.cheers for select using (to_id = auth.uid() or from_id = auth.uid());

-- Add someone by their invite code (connects both ways). Returns their name.
create or replace function public.connect_by_code(invite text) returns text
language plpgsql security definer set search_path = public as $$
declare other uuid; other_name text;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  select id, name into other, other_name from profiles where code = lower(trim(invite));
  if other is null then raise exception 'no such code'; end if;
  if other = auth.uid() then raise exception 'that is your own code'; end if;
  insert into connections (a, b) values (auth.uid(), other), (other, auth.uid()) on conflict do nothing;
  return coalesce(other_name, 'your friend');
end $$;

-- Remove someone from your circle (both ways).
create or replace function public.disconnect(other uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from connections where (a = auth.uid() and b = other) or (a = other and b = auth.uid());
end $$;

revoke all on function public.connect_by_code(text) from public, anon;
revoke all on function public.disconnect(uuid) from public, anon;
grant execute on function public.connect_by_code(text) to authenticated;
grant execute on function public.disconnect(uuid) to authenticated;

-- Instant cheers.
do $$ begin
  alter publication supabase_realtime add table public.cheers;
exception when duplicate_object then null; end $$;
