-- GenZ Edu: account foundation
-- Apply this migration in Supabase SQL Editor for project kmchommwpiemdbzudiqk.
-- Founder assignment is intentionally a separate, manual step after the founder account exists.

begin;

do $$ begin
  create type public.genzedu_role as enum (
    'founder',
    'admin',
    'teacher',
    'learner',
    'parent',
    'contributor',
    'editor',
    'moderator'
  );
exception when duplicate_object then null;
end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.genzedu_role not null,
  assigned_by uuid references auth.users(id) on delete set null,
  assigned_at timestamptz not null default now(),
  unique (user_id, role)
);

create table if not exists public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  target_user_id uuid references auth.users(id) on delete set null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists user_roles_user_id_idx on public.user_roles(user_id);
create index if not exists audit_logs_actor_created_idx on public.audit_logs(actor_id, created_at desc);
create index if not exists audit_logs_target_created_idx on public.audit_logs(target_user_id, created_at desc);

create or replace function public.has_genzedu_role(
  p_user_id uuid,
  p_role public.genzedu_role
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.user_roles ur
    where ur.user_id = p_user_id
      and ur.role = p_role
  );
$$;

revoke all on function public.has_genzedu_role(uuid, public.genzedu_role) from public;
grant execute on function public.has_genzedu_role(uuid, public.genzedu_role) to authenticated;

create or replace function public.handle_new_genzedu_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, full_name)
  values (
    new.id,
    nullif(new.raw_user_meta_data ->> 'display_name', ''),
    nullif(new.raw_user_meta_data ->> 'full_name', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_genzedu on auth.users;
create trigger on_auth_user_created_genzedu
  after insert on auth.users
  for each row execute procedure public.handle_new_genzedu_user();

create or replace function public.set_genzedu_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute procedure public.set_genzedu_updated_at();

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.audit_logs enable row level security;

drop policy if exists "Users can read own profile or administrators can read all" on public.profiles;
create policy "Users can read own profile or administrators can read all"
on public.profiles for select to authenticated
using (
  auth.uid() = id
  or public.has_genzedu_role(auth.uid(), 'founder')
  or public.has_genzedu_role(auth.uid(), 'admin')
);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile"
on public.profiles for update to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

drop policy if exists "Users can read own roles or founder can read all" on public.user_roles;
create policy "Users can read own roles or founder can read all"
on public.user_roles for select to authenticated
using (
  auth.uid() = user_id
  or public.has_genzedu_role(auth.uid(), 'founder')
);

drop policy if exists "Only founder can assign roles" on public.user_roles;
create policy "Only founder can assign roles"
on public.user_roles for insert to authenticated
with check (public.has_genzedu_role(auth.uid(), 'founder'));

drop policy if exists "Only founder can revoke roles" on public.user_roles;
create policy "Only founder can revoke roles"
on public.user_roles for delete to authenticated
using (public.has_genzedu_role(auth.uid(), 'founder'));

drop policy if exists "Founder can read audit logs" on public.audit_logs;
create policy "Founder can read audit logs"
on public.audit_logs for select to authenticated
using (public.has_genzedu_role(auth.uid(), 'founder'));

drop policy if exists "Authenticated users can create own audit entries" on public.audit_logs;
create policy "Authenticated users can create own audit entries"
on public.audit_logs for insert to authenticated
with check (auth.uid() = actor_id);

grant select, update on public.profiles to authenticated;
grant select, insert, delete on public.user_roles to authenticated;
grant select, insert on public.audit_logs to authenticated;
grant usage, select on sequence public.user_roles_id_seq to authenticated;
grant usage, select on sequence public.audit_logs_id_seq to authenticated;

commit;

-- ONE-TIME FOUNDER BOOTSTRAP:
-- 1) First create/confirm the founder account in Supabase Auth.
-- 2) Replace founder@example.com with that account's exact email.
-- 3) Run this separately in SQL Editor and confirm exactly one row is returned.
--
-- insert into public.user_roles (user_id, role, assigned_by)
-- select id, 'founder'::public.genzedu_role, id
-- from auth.users
-- where lower(email) = lower('founder@example.com')
-- on conflict (user_id, role) do nothing
-- returning user_id, role;
