-- Thư viện cá nhân của Founder: chỉ lưu metadata và liên kết, không lưu tệp Drive.
create table if not exists public.genzedu_personal_library (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 1 and 180),
  category text,
  subject text,
  grade text,
  description text,
  drive_url text not null check (drive_url ~* '^https://'),
  cover_url text check (cover_url is null or cover_url ~* '^https://'),
  created_by uuid not null default auth.uid() references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists genzedu_personal_library_created_at_idx
  on public.genzedu_personal_library (created_at desc);
create index if not exists genzedu_personal_library_category_idx
  on public.genzedu_personal_library (category);

alter table public.genzedu_personal_library enable row level security;

drop policy if exists "Founder manages personal library" on public.genzedu_personal_library;
create policy "Founder manages personal library"
on public.genzedu_personal_library
for all
to authenticated
using (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role))
with check (public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role));

grant select, insert, update, delete on public.genzedu_personal_library to authenticated;

create or replace function public.set_genzedu_personal_library_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_genzedu_personal_library_updated_at on public.genzedu_personal_library;
create trigger trg_genzedu_personal_library_updated_at
before update on public.genzedu_personal_library
for each row execute function public.set_genzedu_personal_library_updated_at();
