-- Founder-only GenZ ID editing.
begin;

create unique index if not exists profiles_genz_id_unique_idx
  on public.profiles (genz_id)
  where genz_id is not null;

create or replace function public.founder_change_genz_id(
  p_user_id uuid,
  p_new_genz_id text
)
returns table(old_genz_id text, new_genz_id text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_new_id text;
  v_old_id text;
begin
  if auth.uid() is null
     or not exists (
       select 1 from public.user_roles
       where user_id = auth.uid() and role = 'founder'::public.genzedu_role
     ) then
    raise exception 'Chỉ Founder mới được thay đổi GenZ ID.';
  end if;

  v_new_id := lower(trim(coalesce(p_new_genz_id, '')));
  if v_new_id = '' or length(v_new_id) > 40 or v_new_id !~ '^[a-z0-9]+$' then
    raise exception 'GenZ ID chỉ gồm chữ thường không dấu và chữ số, tối đa 40 ký tự.';
  end if;

  perform pg_advisory_xact_lock(hashtext(v_new_id));

  select p.genz_id into v_old_id
  from public.profiles p
  where p.id = p_user_id
  for update;

  if not found then
    raise exception 'Không tìm thấy tài khoản.';
  end if;

  if exists (
    select 1 from public.profiles p
    where p.genz_id = v_new_id and p.id <> p_user_id
  ) then
    raise exception 'GenZ ID này đã được người khác sử dụng.';
  end if;

  update public.profiles
  set genz_id = v_new_id, updated_at = now()
  where id = p_user_id;

  return query select v_old_id, v_new_id;
end;
$$;

revoke all on function public.founder_change_genz_id(uuid, text) from public;
grant execute on function public.founder_change_genz_id(uuid, text) to authenticated;

commit;
