-- Titanium Loft database setup (Supabase SQL Editor)
-- Run this whole script once in your Supabase project.

create extension if not exists pgcrypto;

create table if not exists public.lofts (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Titanium Loft',
  invite_code text unique not null,
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.loft_members (
  loft_id uuid not null references public.lofts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (loft_id,user_id)
);
create table if not exists public.birds (
  id uuid primary key default gen_random_uuid(),
  loft_id uuid not null references public.lofts(id) on delete cascade,
  ring_number text not null,
  name text,
  sex text,
  birth_date text,
  father_ring text,
  mother_ring text,
  color text,
  origin text,
  notes text,
  photo_path text,
  created_at timestamptz not null default now(),
  unique(loft_id,ring_number)
);
create table if not exists public.breeding_pairs (
  id uuid primary key default gen_random_uuid(),
  loft_id uuid not null references public.lofts(id) on delete cascade,
  name text not null,
  season text,
  male_bird_id uuid references public.birds(id) on delete set null,
  female_bird_id uuid references public.birds(id) on delete set null,
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.breeding_results (
  id uuid primary key default gen_random_uuid(),
  loft_id uuid not null references public.lofts(id) on delete cascade,
  season text not null,
  pair_id uuid references public.breeding_pairs(id) on delete set null,
  round_name text,
  eggs integer not null default 0,
  hatched integer not null default 0,
  weaned integer not null default 0,
  best_young_ring text,
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.race_results (
  id uuid primary key default gen_random_uuid(),
  loft_id uuid not null references public.lofts(id) on delete cascade,
  bird_id uuid not null references public.birds(id) on delete cascade,
  race_name text not null,
  race_date date,
  distance_km numeric,
  participants integer,
  placing text,
  speed_m_min numeric,
  race_type text,
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.pedigree_scans (
  id uuid primary key default gen_random_uuid(),
  loft_id uuid not null references public.lofts(id) on delete cascade,
  bird_id uuid not null references public.birds(id) on delete cascade,
  image_path text not null,
  ocr_text text,
  reviewed boolean not null default false,
  created_at timestamptz not null default now()
);

-- Helper: current user must belong to this loft
create or replace function public.is_loft_member(check_loft uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.loft_members m where m.loft_id=check_loft and m.user_id=auth.uid()); $$;

alter table public.lofts enable row level security;
alter table public.loft_members enable row level security;
alter table public.birds enable row level security;
alter table public.breeding_pairs enable row level security;
alter table public.breeding_results enable row level security;
alter table public.race_results enable row level security;
alter table public.pedigree_scans enable row level security;

-- Users can only read lofts they already belong to.
create policy "lofts read members" on public.lofts for select to authenticated using (public.is_loft_member(id) or owner_id=auth.uid());
create policy "members read own memberships" on public.loft_members for select to authenticated using (user_id=auth.uid() or public.is_loft_member(loft_id));

-- Invite codes are checked server-side. Do not expose a policy that lets users enumerate all loft codes.
create or replace function public.join_loft_by_code(p_code text)
returns uuid language plpgsql security definer set search_path=public
as $$
declare found_id uuid;
begin
  if auth.uid() is null then raise exception 'Je moet ingelogd zijn.'; end if;
  select id into found_id from public.lofts where invite_code=upper(trim(p_code));
  if found_id is null then raise exception 'Geen loft gevonden met deze code.'; end if;
  insert into public.loft_members(loft_id,user_id) values(found_id,auth.uid())
  on conflict(loft_id,user_id) do nothing;
  return found_id;
end; $$;

create or replace function public.create_loft_by_code(p_code text)
returns uuid language plpgsql security definer set search_path=public
as $$
declare new_id uuid;
begin
  if auth.uid() is null then raise exception 'Je moet ingelogd zijn.'; end if;
  if length(trim(p_code)) < 8 then raise exception 'Kies een loftcode van minstens 8 tekens.'; end if;
  insert into public.lofts(name,invite_code,owner_id)
  values('Titanium Loft',upper(trim(p_code)),auth.uid()) returning id into new_id;
  insert into public.loft_members(loft_id,user_id) values(new_id,auth.uid());
  return new_id;
end; $$;

revoke all on function public.join_loft_by_code(text) from public;
revoke all on function public.create_loft_by_code(text) from public;
grant execute on function public.join_loft_by_code(text) to authenticated;
grant execute on function public.create_loft_by_code(text) to authenticated;

do $$ declare t text; begin
 foreach t in array array['birds','breeding_pairs','breeding_results','race_results','pedigree_scans'] loop
  execute format('create policy "%1$s members access" on public.%1$I for all to authenticated using (public.is_loft_member(loft_id)) with check (public.is_loft_member(loft_id))',t);
 end loop;
end $$;

-- Storage bucket for bird photos and original pedigree card scans.
insert into storage.buckets(id,name,public) values ('loft-media','loft-media',false) on conflict(id) do nothing;
create policy "loft media members read" on storage.objects for select to authenticated using (bucket_id='loft-media' and public.is_loft_member(((storage.foldername(name))[1])::uuid));
create policy "loft media members upload" on storage.objects for insert to authenticated with check (bucket_id='loft-media' and public.is_loft_member(((storage.foldername(name))[1])::uuid));
create policy "loft media members update" on storage.objects for update to authenticated using (bucket_id='loft-media' and public.is_loft_member(((storage.foldername(name))[1])::uuid));
create policy "loft media members delete" on storage.objects for delete to authenticated using (bucket_id='loft-media' and public.is_loft_member(((storage.foldername(name))[1])::uuid));
