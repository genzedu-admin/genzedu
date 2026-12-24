-- GenZ Edu: private GenZ ID to Auth email resolver for the Edge Function only.
begin;


-- Persist optional contact phone supplied at public registration.
create or replace function public.handle_new_genzedu_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $
begin
  insert into public.profiles (id, display_name, full_name, phone)
  values (
    new.id,
    nullif(new.raw_user_meta_data ->> 'display_name', ''),
    nullif(new.raw_user_meta_data ->> 'full_name', ''),
    nullif(new.raw_user_meta_data ->> 'phone', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$;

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
