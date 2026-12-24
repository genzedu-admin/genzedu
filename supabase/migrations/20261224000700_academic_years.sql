-- GenZ Edu: academic-year aware class directory and learner profiles.
-- Run after 20261224000600_class_management.sql.
begin;

alter table public.genzedu_classes
  add column if not exists academic_year text not null default '2026-2027';

alter table public.genzedu_classes
  drop constraint if exists genzedu_classes_name_unique;

alter table public.genzedu_classes
  drop constraint if exists genzedu_classes_name_year_unique;

alter table public.genzedu_classes
  add constraint genzedu_classes_name_year_unique unique (class_name, academic_year);

alter table public.profiles
  add column if not exists academic_year text;

create index if not exists genzedu_classes_year_name_idx
  on public.genzedu_classes (academic_year desc, class_name asc);

create index if not exists profiles_academic_year_class_idx
  on public.profiles (academic_year, class_name);

create or replace function public.handle_new_genzedu_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
  v_class text;
  v_year text;
  v_type text;
  v_base text;
  v_candidate text;
  v_suffix integer := 1;
begin
  v_name := coalesce(nullif(new.raw_user_meta_data ->> 'display_name',''),
                     nullif(new.raw_user_meta_data ->> 'full_name',''), 'Thành viên');
  v_class := nullif(new.raw_user_meta_data ->> 'class_name','');
  v_year := nullif(new.raw_user_meta_data ->> 'academic_year','');
  v_type := coalesce(nullif(new.raw_user_meta_data ->> 'account_type',''),'learner');
  v_base := public.make_genzedu_base_id(v_name, v_class, v_type);
  perform pg_advisory_xact_lock(hashtext(v_base));
  v_candidate := v_base;
  while exists(select 1 from public.profiles where genz_id = v_candidate) loop
    v_suffix := v_suffix + 1;
    v_candidate := v_base || v_suffix::text;
  end loop;
  insert into public.profiles(id,display_name,full_name,phone,class_name,academic_year,account_type,genz_id)
  values(new.id,v_name,v_name,nullif(new.raw_user_meta_data ->> 'phone',''),v_class,v_year,v_type,v_candidate)
  on conflict(id) do nothing;
  return new;
end;
$$;

commit;
