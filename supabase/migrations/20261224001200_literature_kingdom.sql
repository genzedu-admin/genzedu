-- Vương quốc văn học: huy chương và chức vụ theo lớp/năm học.
create table if not exists public.genzedu_kingdom_records (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.genzedu_classes(id) on delete cascade,
  student_id uuid not null references auth.users(id) on delete cascade,
  medals integer not null default 0 check (medals between 0 and 9999),
  teacher_note text not null default '',
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (class_id, student_id)
);

create index if not exists genzedu_kingdom_records_student_idx
  on public.genzedu_kingdom_records(student_id);

create table if not exists public.genzedu_kingdom_ranks (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (length(trim(name)) between 1 and 40),
  medals integer not null unique check (medals between 1 and 9999),
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

insert into public.genzedu_kingdom_ranks(name, medals, sort_order)
values
  ('Học đồ', 3, 1),
  ('Thi sĩ', 8, 2),
  ('Văn sĩ', 15, 3),
  ('Hiệp sĩ Văn chương', 25, 4),
  ('Đại văn hào', 40, 5)
on conflict (name) do nothing;

alter table public.genzedu_kingdom_records enable row level security;
alter table public.genzedu_kingdom_ranks enable row level security;

drop policy if exists "Founder manages literature kingdom records" on public.genzedu_kingdom_records;
create policy "Founder manages literature kingdom records"
on public.genzedu_kingdom_records
for all to authenticated
using (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role))
with check (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role));

drop policy if exists "Students read own literature kingdom records" on public.genzedu_kingdom_records;
create policy "Students read own literature kingdom records"
on public.genzedu_kingdom_records
for select to authenticated
using (student_id = auth.uid());

drop policy if exists "Authenticated read literature kingdom ranks" on public.genzedu_kingdom_ranks;
create policy "Authenticated read literature kingdom ranks"
on public.genzedu_kingdom_ranks
for select to authenticated
using (true);

drop policy if exists "Founder manages literature kingdom ranks" on public.genzedu_kingdom_ranks;
create policy "Founder manages literature kingdom ranks"
on public.genzedu_kingdom_ranks
for all to authenticated
using (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role))
with check (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role));

grant select, insert, update, delete on public.genzedu_kingdom_records to authenticated;
grant select, insert, update, delete on public.genzedu_kingdom_ranks to authenticated;

create or replace function public.genzedu_kingdom_touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists genzedu_kingdom_records_touch on public.genzedu_kingdom_records;
create trigger genzedu_kingdom_records_touch
before update on public.genzedu_kingdom_records
for each row execute function public.genzedu_kingdom_touch_updated_at();

drop trigger if exists genzedu_kingdom_ranks_touch on public.genzedu_kingdom_ranks;
create trigger genzedu_kingdom_ranks_touch
before update on public.genzedu_kingdom_ranks
for each row execute function public.genzedu_kingdom_touch_updated_at();
