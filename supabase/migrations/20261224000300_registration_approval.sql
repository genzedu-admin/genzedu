-- GenZ Edu: self-registration, approval workflow, GenZ ID and in-app notifications.
-- Apply after 20261224000100_accounts_and_roles.sql and 20261224000200_protect_founder.sql.

begin;

create sequence if not exists public.genzedu_id_seq start with 100001;

alter table public.profiles
  add column if not exists genz_id text,
  add column if not exists phone text,
  add column if not exists approval_status text not null default 'pending',
  add column if not exists approved_at timestamptz,
  add column if not exists approved_by uuid references auth.users(id) on delete set null,
  add column if not exists approval_note text;

alter table public.profiles
  drop constraint if exists profiles_approval_status_check;
alter table public.profiles
  add constraint profiles_approval_status_check
  check (approval_status in ('pending', 'approved', 'rejected', 'suspended'));

update public.profiles
set genz_id = 'GZ-' || lpad(nextval('public.genzedu_id_seq')::text, 6, '0')
where genz_id is null;

update public.profiles p
set approval_status = 'approved',
    approved_at = coalesce(p.approved_at, now())
where exists (
  select 1 from public.user_roles ur
  where ur.user_id = p.id and ur.role = 'founder'::public.genzedu_role
);

alter table public.profiles
  alter column genz_id set default ('GZ-' || lpad(nextval('public.genzedu_id_seq')::text, 6, '0')),
  alter column genz_id set not null;

create unique index if not exists profiles_genz_id_uidx on public.profiles(genz_id);
create index if not exists profiles_approval_status_idx on public.profiles(approval_status, created_at desc);

create table if not exists public.user_notifications (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  message text not null,
  notification_type text not null default 'info',
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists user_notifications_user_created_idx
  on public.user_notifications(user_id, created_at desc);

alter table public.user_notifications enable row level security;

drop policy if exists "Users read their own notifications" on public.user_notifications;
create policy "Users read their own notifications"
on public.user_notifications for select to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users mark their own notifications read" on public.user_notifications;
create policy "Users mark their own notifications read"
on public.user_notifications for update to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

grant select, update on public.user_notifications to authenticated;

-- Keep approval fields and the generated GenZ ID under administrator control.
create or replace function public.protect_genzedu_profile_fields()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if auth.uid() is not null
     and current_setting('app.genzedu_approval_rpc', true) is distinct from 'on'
     and (
       new.genz_id is distinct from old.genz_id
       or new.approval_status is distinct from old.approval_status
       or new.approved_at is distinct from old.approved_at
       or new.approved_by is distinct from old.approved_by
       or new.approval_note is distinct from old.approval_note
     ) then
    raise exception 'GenZ ID and approval status can only be changed by the approval workflow.';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_genzedu_profile_fields on public.profiles;
create trigger protect_genzedu_profile_fields
before update on public.profiles
for each row execute function public.protect_genzedu_profile_fields();

-- Administrators may review profiles and manage ordinary roles; Founder remains protected.
drop policy if exists "Users can read own profile or administrators can read all" on public.profiles;
create policy "Users can read own profile or administrators can read all"
on public.profiles for select to authenticated
using (
  auth.uid() = id
  or public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role)
  or public.has_genzedu_role(auth.uid(), 'admin'::public.genzedu_role)
);

drop policy if exists "Only founder can assign roles" on public.user_roles;
create policy "Founder and admins can assign non-founder roles"
on public.user_roles for insert to authenticated
with check (
  (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role)
   or public.has_genzedu_role(auth.uid(), 'admin'::public.genzedu_role))
  and role <> 'founder'::public.genzedu_role
);

drop policy if exists "Only founder can revoke roles" on public.user_roles;
create policy "Founder and admins can revoke non-founder roles"
on public.user_roles for delete to authenticated
using (
  (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role)
   or public.has_genzedu_role(auth.uid(), 'admin'::public.genzedu_role))
  and role <> 'founder'::public.genzedu_role
);

drop policy if exists "Users can read own roles or founder can read all" on public.user_roles;
create policy "Users can read own roles or administrators can read all"
on public.user_roles for select to authenticated
using (
  auth.uid() = user_id
  or public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role)
  or public.has_genzedu_role(auth.uid(), 'admin'::public.genzedu_role)
);

create or replace function public.approve_genzedu_registration(
  p_user_id uuid,
  p_decision text,
  p_roles public.genzedu_role[] default '{}'::public.genzedu_role[],
  p_note text default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_name text;
  v_status text;
  v_role public.genzedu_role;
begin
  if v_actor is null
     or not (
       public.has_genzedu_role(v_actor, 'founder'::public.genzedu_role)
       or public.has_genzedu_role(v_actor, 'admin'::public.genzedu_role)
     ) then
    raise exception 'Only Founder or Admin can review registrations.';
  end if;

  if p_decision not in ('approved', 'rejected') then
    raise exception 'Decision must be approved or rejected.';
  end if;

  if p_decision = 'approved' and coalesce(cardinality(p_roles), 0) = 0 then
    raise exception 'Choose at least one role before approving the account.';
  end if;

  if coalesce('founder'::public.genzedu_role = any(p_roles), false) then
    raise exception 'Founder role cannot be granted through registration approval.';
  end if;

  select coalesce(nullif(display_name, ''), nullif(full_name, ''), 'thành viên'),
         approval_status
  into v_name, v_status
  from public.profiles
  where id = p_user_id
  for update;

  if not found then
    raise exception 'Registration profile not found.';
  end if;

  if v_status = 'suspended' then
    raise exception 'Suspended accounts cannot be approved through this workflow.';
  end if;

  perform set_config('app.genzedu_approval_rpc', 'on', true);

  update public.profiles
  set approval_status = p_decision,
      approved_at = case when p_decision = 'approved' then now() else null end,
      approved_by = v_actor,
      approval_note = nullif(trim(coalesce(p_note, '')), '')
  where id = p_user_id;

  if p_decision = 'approved' then
    foreach v_role in array p_roles loop
      insert into public.user_roles(user_id, role, assigned_by)
      values (p_user_id, v_role, v_actor)
      on conflict (user_id, role) do nothing;
    end loop;

    insert into public.user_notifications(user_id, title, message, notification_type)
    values (
      p_user_id,
      'Tài khoản đã được phê duyệt',
      'Chúc mừng ' || v_name || '! Tài khoản GenZ Edu của bạn đã được phê duyệt. Bạn có thể bắt đầu sử dụng các tính năng theo quyền được cấp.',
      'success'
    );
  else
    insert into public.user_notifications(user_id, title, message, notification_type)
    values (
      p_user_id,
      'Kết quả xét duyệt tài khoản',
      'Đăng ký GenZ Edu của bạn chưa được phê duyệt.' ||
      case when nullif(trim(coalesce(p_note, '')), '') is not null then ' Ghi chú: ' || trim(p_note) else '' end,
      'warning'
    );
  end if;

  insert into public.audit_logs(actor_id, action, target_user_id, details)
  values (
    v_actor,
    case when p_decision = 'approved' then 'registration.approved' else 'registration.rejected' end,
    p_user_id,
    jsonb_build_object('roles', coalesce(to_jsonb(p_roles), '[]'::jsonb), 'note', p_note)
  );
end;
$$;

revoke all on function public.approve_genzedu_registration(uuid, text, public.genzedu_role[], text) from public;
grant execute on function public.approve_genzedu_registration(uuid, text, public.genzedu_role[], text) to authenticated;

commit;

-- New sign-ups receive a GenZ ID and remain pending until approved.
-- The existing auth.users trigger creates the profile; column defaults generate the ID.
