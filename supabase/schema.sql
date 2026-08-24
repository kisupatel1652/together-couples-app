-- Together secure MVP database
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'You',
  created_at timestamptz not null default now()
);

create table if not exists public.couples (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.couple_members (
  couple_id uuid not null references public.couples(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (couple_id, user_id),
  unique (user_id)
);

create table if not exists public.couple_invites (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples(id) on delete cascade,
  token_hash text not null unique,
  created_by uuid not null references auth.users(id) on delete cascade,
  expires_at timestamptz not null default (now() + interval '24 hours'),
  accepted_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);

create table if not exists public.memories (
  id uuid primary key default gen_random_uuid(),
  couple_id uuid not null references public.couples(id) on delete cascade,
  created_by uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Our memory',
  note text,
  created_at timestamptz not null default now()
);

create or replace function public.is_couple_member(p_couple_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.couple_members
    where couple_id = p_couple_id and user_id = auth.uid()
  );
$$;

alter table public.profiles enable row level security;
alter table public.couples enable row level security;
alter table public.couple_members enable row level security;
alter table public.couple_invites enable row level security;
alter table public.messages enable row level security;
alter table public.memories enable row level security;

create policy "profiles own row" on public.profiles
for all to authenticated
using (id = auth.uid()) with check (id = auth.uid());

create policy "couples members can view" on public.couples
for select to authenticated
using (public.is_couple_member(id));

create policy "creator can create couple" on public.couples
for insert to authenticated
with check (created_by = auth.uid());

create policy "members can view membership" on public.couple_members
for select to authenticated
using (user_id = auth.uid() or public.is_couple_member(couple_id));

create policy "creator can add self" on public.couple_members
for insert to authenticated
with check (user_id = auth.uid() and exists (
  select 1 from public.couples c where c.id = couple_id and c.created_by = auth.uid()
));

create policy "members read messages" on public.messages
for select to authenticated
using (public.is_couple_member(couple_id));

create policy "members send messages" on public.messages
for insert to authenticated
with check (public.is_couple_member(couple_id) and user_id = auth.uid());

create policy "members read memories" on public.memories
for select to authenticated
using (public.is_couple_member(couple_id));

create policy "members create memories" on public.memories
for insert to authenticated
with check (public.is_couple_member(couple_id) and created_by = auth.uid());

-- Invites are intentionally NOT readable by arbitrary clients.
-- Accepting an invite should be implemented through a server-side Edge Function
-- that hashes the token, verifies expiry, checks the current user's auth.uid(),
-- and inserts the second member. This prevents invite tokens from becoming
-- a general database lookup mechanism.

-- Create a profile automatically after signup.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name','You'))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
