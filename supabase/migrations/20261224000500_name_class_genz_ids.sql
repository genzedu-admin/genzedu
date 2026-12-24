-- GenZ Edu: name/class-based IDs and administrator bulk account provisioning.
begin;

create schema if not exists extensions;
create extension if not exists unaccent with schema extensions;

-- If unaccent was installed earlier in another schema, move it so the
-- schema-qualified call below works consistently.
do $unaccent_schema$
declare
  v_schema text;
begin
  select n.nspname into v_schema
  from pg_extension e
  join pg_namespace n on n.oid = e.extnamespace
  where e.extname = 'unaccent';

  if v_schema is not null and v_schema <> 'extensions' then
    execute 'alter extension unaccent set schema extensions';
  end if;
end;
$unaccent_schema$;

alter table public.profiles
  add column if not exists class_name text,
  add column if not exists account_type text not null default 'learner';

create or replace function public.make_genzedu_base_id(p_name text, p_class text, p_account_type text default 'learner')
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_name text;
  v_parts text[];
  v_base text := '';
  v_i integer;
  v_class text;
begin
  v_name := lower(extensions.unaccent(trim(coalesce(p_name, ''))));
  v_name := regexp_replace(v_name, '[^a-z0-9 ]', '', 'g');
  v_parts := regexp_split_to_array(trim(regexp_replace(v_name, '\s+', ' ', 'g')), ' ');
  if coalesce(array_length(v_parts,1),0) = 0 or v_parts[1] = '' then
    raise exception 'A valid full name is required.';
  end if;
  if array_length(v_parts,1) = 1 then
    v_base := v_parts[1];
  else
    for v_i in 1..array_length(v_parts,1)-1 loop
      v_base := v_base || left(v_parts[v_i],1);
    end loop;
    v_base := v_base || v_parts[array_length(v_parts,1)];
  end if;
  v_class := regexp_replace(lower(coalesce(p_class,'')), '[^a-z0-9]', '', 'g');
  if coalesce(p_account_type,'learner') = 'learner' and v_class = '' then
    raise exception 'Class is required for learner accounts.';
  end if;
  if v_class <> '' then v_base := v_base || v_class; end if;
  return left(v_base, 40);
end;
$$;

create or replace function public.handle_new_genzedu_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
  v_class text;
  v_type text;
  v_base text;
  v_candidate text;
  v_suffix integer := 1;
begin
  v_name := coalesce(nullif(new.raw_user_meta_data ->> 'display_name',''),
                     nullif(new.raw_user_meta_data ->> 'full_name',''), 'Thành viên');
  v_class := nullif(new.raw_user_meta_data ->> 'class_name','');
  v_type := coalesce(nullif(new.raw_user_meta_data ->> 'account_type',''),'learner');
  v_base := public.make_genzedu_base_id(v_name, v_class, v_type);
  perform pg_advisory_xact_lock(hashtext(v_base));
  v_candidate := v_base;
  while exists(select 1 from public.profiles where genz_id = v_candidate) loop
    v_suffix := v_suffix + 1;
    v_candidate := v_base || v_suffix::text;
  end loop;
  insert into public.profiles(id,display_name,full_name,phone,class_name,account_type,genz_id)
  values(new.id,v_name,v_name,nullif(new.raw_user_meta_data ->> 'phone',''),v_class,v_type,v_candidate)
  on conflict(id) do nothing;
  return new;
end;
$$;

commit;
