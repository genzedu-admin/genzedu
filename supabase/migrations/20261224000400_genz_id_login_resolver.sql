-- GenZ Edu: private GenZ ID to Auth email resolver for the Edge Function only.
begin;

create or replace function public.resolve_genzedu_login_email(p_genz_id text)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select u.email
  from public.profiles p
  join auth.users u on u.id = p.id
  where upper(p.genz_id) = upper(trim(p_genz_id))
    and p.approval_status in ('pending', 'approved', 'rejected')
  limit 1;
$$;

revoke all on function public.resolve_genzedu_login_email(text) from public, anon, authenticated;
grant execute on function public.resolve_genzedu_login_email(text) to service_role;

commit;
