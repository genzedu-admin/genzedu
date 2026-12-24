-- GenZ Edu: shared class directory for Founder-managed account provisioning.
begin;

create table if not exists public.genzedu_classes (
  id uuid primary key default gen_random_uuid(),
  class_name text not null,
  created_at timestamptz not null default now(),
  created_by uuid references auth.users(id) on delete set null,
  constraint genzedu_classes_name_not_blank check (length(trim(class_name)) > 0),
  constraint genzedu_classes_name_unique unique (class_name)
);

create index if not exists genzedu_classes_name_idx
  on public.genzedu_classes (class_name);

alter table public.genzedu_classes enable row level security;

drop policy if exists "GenZ Edu administrators can read classes" on public.genzedu_classes;
create policy "GenZ Edu administrators can read classes"
on public.genzedu_classes
for select
to authenticated
using (
  public.has_genzedu_role(auth.uid(), 'founder')
  or public.has_genzedu_role(auth.uid(), 'admin')
);

drop policy if exists "Only Founder can add classes" on public.genzedu_classes;
create policy "Only Founder can add classes"
on public.genzedu_classes
for insert
to authenticated
with check (
  public.has_genzedu_role(auth.uid(), 'founder')
  and (created_by is null or created_by = auth.uid())
);

drop policy if exists "Only Founder can delete classes" on public.genzedu_classes;
create policy "Only Founder can delete classes"
on public.genzedu_classes
for delete
to authenticated
using (public.has_genzedu_role(auth.uid(), 'founder'));

grant select, insert, delete on public.genzedu_classes to authenticated;

commit;
