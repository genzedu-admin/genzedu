-- GenZ Edu: sổ kết quả học tập
create table if not exists public.genzedu_learning_results (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.genzedu_classes(id) on delete cascade,
  student_id uuid not null references auth.users(id) on delete cascade,
  academic_year text not null,
  semester text not null check (semester in ('hk1','hk2')),
  tx_scores jsonb not null default '["","","",""]'::jsonb,
  gk_score numeric(4,2),
  ck_score numeric(4,2),
  teacher_note text not null default '',
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint genzedu_learning_results_unique unique (class_id, student_id, academic_year, semester),
  constraint genzedu_learning_results_tx_array check (jsonb_typeof(tx_scores) = 'array' and jsonb_array_length(tx_scores) = 4),
  constraint genzedu_learning_results_gk_range check (gk_score is null or (gk_score >= 0 and gk_score <= 10)),
  constraint genzedu_learning_results_ck_range check (ck_score is null or (ck_score >= 0 and ck_score <= 10))
);

create index if not exists genzedu_learning_results_student_idx
  on public.genzedu_learning_results(student_id, academic_year desc);
create index if not exists genzedu_learning_results_class_idx
  on public.genzedu_learning_results(class_id, academic_year desc, semester);

alter table public.genzedu_learning_results enable row level security;

drop policy if exists "Founder reads all learning results" on public.genzedu_learning_results;
create policy "Founder reads all learning results"
  on public.genzedu_learning_results for select to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = auth.uid() and ur.role = 'founder'
  ));

drop policy if exists "Students read own learning results" on public.genzedu_learning_results;
create policy "Students read own learning results"
  on public.genzedu_learning_results for select to authenticated
  using (student_id = auth.uid());

drop policy if exists "Founder inserts learning results" on public.genzedu_learning_results;
create policy "Founder inserts learning results"
  on public.genzedu_learning_results for insert to authenticated
  with check (
    updated_by = auth.uid()
    and exists (select 1 from public.user_roles ur where ur.user_id = auth.uid() and ur.role = 'founder')
  );

drop policy if exists "Founder updates learning results" on public.genzedu_learning_results;
create policy "Founder updates learning results"
  on public.genzedu_learning_results for update to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = auth.uid() and ur.role = 'founder'
  ))
  with check (
    updated_by = auth.uid()
    and exists (select 1 from public.user_roles ur where ur.user_id = auth.uid() and ur.role = 'founder')
  );

drop policy if exists "Founder deletes learning results" on public.genzedu_learning_results;
create policy "Founder deletes learning results"
  on public.genzedu_learning_results for delete to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = auth.uid() and ur.role = 'founder'
  ));

grant select, insert, update, delete on public.genzedu_learning_results to authenticated;
