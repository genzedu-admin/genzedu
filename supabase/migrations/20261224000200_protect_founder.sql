-- GenZ Edu: protect the Founder identity and role.
-- Apply after 20261224000100_accounts_and_roles.sql.
begin;

create unique index if not exists user_roles_single_founder_idx
  on public.user_roles (role)
  where role = 'founder'::public.genzedu_role;

create or replace function public.protect_genzedu_founder_role()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' and old.role = 'founder'::public.genzedu_role then
    raise exception 'The GenZ Edu Founder role is protected and cannot be deleted.';
  end if;

  if tg_op = 'UPDATE'
     and old.role = 'founder'::public.genzedu_role
     and (new.role is distinct from old.role or new.user_id is distinct from old.user_id) then
    raise exception 'The GenZ Edu Founder role cannot be transferred or changed directly.';
  end if;

  if tg_op = 'UPDATE' then
    return new;
  end if;
  return old;
end;
$$;

drop trigger if exists protect_genzedu_founder_role on public.user_roles;
create trigger protect_genzedu_founder_role
  before update or delete on public.user_roles
  for each row execute function public.protect_genzedu_founder_role();

create or replace function public.protect_genzedu_founder_account()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if exists (
    select 1
    from public.user_roles ur
    where ur.user_id = old.id
      and ur.role = 'founder'::public.genzedu_role
  ) then
    raise exception 'The GenZ Edu Founder account cannot be deleted.';
  end if;
  return old;
end;
$$;

drop trigger if exists protect_genzedu_founder_account on auth.users;
create trigger protect_genzedu_founder_account
  before delete on auth.users
  for each row execute function public.protect_genzedu_founder_account();

commit;
