-- ============================================================================
-- Ruvia — optional cloud sync schema for Supabase (PostgreSQL)
-- ============================================================================
-- Run this once in your Supabase project: Dashboard → SQL Editor → New query
-- → paste this whole file → Run. It is safe to run again (idempotent).
--
-- What it creates
--   1. public.ruvia_user_data  One JSON row per signed-in user. Holds the
--                              synced cookbook/preferences payload. Recipe
--                              notes and the shopping list are never uploaded.
--   2. Row Level Security      Each user can only read/write their own row
--                              (auth.uid() = user_id). The anon role has no
--                              table access at all.
--   3. public.delete_my_account()  Lets the signed-in user delete their own
--                              auth account; the row is removed by cascade.
--
-- Client keys
--   Ruvia only accepts your project's PUBLIC anon key or a sb_publishable_…
--   key. It refuses service_role and sb_secret_… keys. RLS below is what
--   actually protects the data, so never disable it.
-- ============================================================================

-- 1. Table -------------------------------------------------------------------
create table if not exists public.ruvia_user_data (
  user_id        uuid primary key references auth.users (id) on delete cascade,
  payload        jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  updated_at     bigint not null,
  device_id      text,
  schema_version integer not null default 2
);

comment on table public.ruvia_user_data is
  'Optional Ruvia cloud sync. One row per auth user; payload excludes recipe notes and shopping list.';
comment on column public.ruvia_user_data.updated_at is
  'Client millisecond timestamp, used for optimistic concurrency (PATCH ... ?updated_at=eq.<old>).';
comment on column public.ruvia_user_data.device_id is
  'Random per-browser id of the device that wrote the row (for support/debugging only).';

-- 2. Row Level Security ------------------------------------------------------
alter table public.ruvia_user_data enable row level security;

drop policy if exists "ruvia_read_own"   on public.ruvia_user_data;
drop policy if exists "ruvia_insert_own" on public.ruvia_user_data;
drop policy if exists "ruvia_update_own" on public.ruvia_user_data;
drop policy if exists "ruvia_delete_own" on public.ruvia_user_data;

create policy "ruvia_read_own"
  on public.ruvia_user_data for select
  to authenticated
  using (auth.uid() = user_id);

create policy "ruvia_insert_own"
  on public.ruvia_user_data for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "ruvia_update_own"
  on public.ruvia_user_data for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "ruvia_delete_own"
  on public.ruvia_user_data for delete
  to authenticated
  using (auth.uid() = user_id);

-- 3. Privileges: signed-in users only ----------------------------------------
-- Supabase grants ALL on new public tables to anon + authenticated by default.
-- Revoke that so anonymous requests cannot touch the table at all, then grant
-- exactly the four operations RLS already limits to the owner.
revoke all on table public.ruvia_user_data from public, anon;
grant select, insert, update, delete on table public.ruvia_user_data to authenticated;

-- 4. Account deletion RPC ----------------------------------------------------
-- A signed-in user can delete ONLY their own auth account. Deleting the
-- auth.users row cascades to ruvia_user_data, so the synced copy is removed
-- with it. Runs as the function owner because auth.users is not writable by
-- the authenticated role directly.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Not authenticated' using errcode = '42501';
  end if;
  delete from auth.users where id = uid;
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

comment on function public.delete_my_account() is
  'Deletes the calling authenticated user''s auth account and (by cascade) their Ruvia cloud row.';

-- 5. Optional housekeeping ---------------------------------------------------
-- Rows are removed automatically when the auth user is deleted. Nothing else
-- is required. To let Ruvia open directly after sign-up while you test, you can
-- turn off "Confirm email" in Authentication → Providers → Email. With it on,
-- Ruvia asks the user to confirm by email before signing in.
--
-- Quick verification (run after applying):
--   select tablename, rowsecurity from pg_tables where tablename = 'ruvia_user_data';
--   -- expect: ruvia_user_data | t
--   select grantee, privilege_type from information_schema.role_table_grants
--    where table_name = 'ruvia_user_data' order by grantee, privilege_type;
--   -- expect: authenticated select/insert/update/delete; no anon rows
