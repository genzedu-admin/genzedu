-- GenZ Edu: Lớp học của tôi
create table if not exists public.genzedu_assignments (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 description text,
 subject text,
 class_name text not null,
 academic_year text not null,
 due_at timestamptz,
 attachment_url text,
 created_by uuid references auth.users(id) on delete set null default auth.uid(),
 created_at timestamptz not null default now()
);
create table if not exists public.genzedu_assignment_submissions (
 id uuid primary key default gen_random_uuid(),
 assignment_id uuid not null references public.genzedu_assignments(id) on delete cascade,
 student_id uuid not null references auth.users(id) on delete cascade,
 answer_text text,
 attachment_url text,
 submitted_at timestamptz,
 grade numeric(5,2),
 feedback text,
 status text not null default 'not_started' check(status in ('not_started','submitted','graded')),
 updated_at timestamptz not null default now(),
 unique(assignment_id,student_id)
);
create table if not exists public.genzedu_tests (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 description text,
 subject text,
 class_name text not null,
 academic_year text not null,
 starts_at timestamptz,
 ends_at timestamptz,
 duration_minutes integer,
 max_score numeric(5,2) not null default 10,
 published boolean not null default false,
 created_by uuid references auth.users(id) on delete set null default auth.uid(),
 created_at timestamptz not null default now()
);
create table if not exists public.genzedu_test_attempts (
 id uuid primary key default gen_random_uuid(),
 test_id uuid not null references public.genzedu_tests(id) on delete cascade,
 student_id uuid not null references auth.users(id) on delete cascade,
 score numeric(5,2),
 status text not null default 'not_started' check(status in ('not_started','in_progress','submitted','graded')),
 started_at timestamptz,
 submitted_at timestamptz,
 feedback text,
 unique(test_id,student_id)
);
create table if not exists public.genzedu_course_shortcuts (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
 title text not null,
 url text not null,
 description text,
 created_at timestamptz not null default now(),
 constraint genzedu_course_shortcuts_https check(url ~ '^https://')
);
create index if not exists genzedu_assignments_class_year_idx on public.genzedu_assignments(class_name,academic_year);
create index if not exists genzedu_tests_class_year_idx on public.genzedu_tests(class_name,academic_year);
create index if not exists genzedu_assignment_submissions_student_idx on public.genzedu_assignment_submissions(student_id);
create index if not exists genzedu_test_attempts_student_idx on public.genzedu_test_attempts(student_id);
create index if not exists genzedu_course_shortcuts_student_idx on public.genzedu_course_shortcuts(student_id);

alter table public.genzedu_assignments enable row level security;
alter table public.genzedu_assignment_submissions enable row level security;
alter table public.genzedu_tests enable row level security;
alter table public.genzedu_test_attempts enable row level security;
alter table public.genzedu_course_shortcuts enable row level security;

-- Staff (Founder/admin/teacher) can manage learning activities.
drop policy if exists "genzedu_assignments_read_class" on public.genzedu_assignments;
create policy "genzedu_assignments_read_class" on public.genzedu_assignments for select to authenticated
using (
 exists(select 1 from public.profiles p where p.id=auth.uid() and p.class_name=genzedu_assignments.class_name and p.academic_year=genzedu_assignments.academic_year)
 or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher'))
);
drop policy if exists "genzedu_assignments_staff_manage" on public.genzedu_assignments;
create policy "genzedu_assignments_staff_manage" on public.genzedu_assignments for all to authenticated
using (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')))
with check (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')));

drop policy if exists "genzedu_submissions_own_or_staff_read" on public.genzedu_assignment_submissions;
create policy "genzedu_submissions_own_or_staff_read" on public.genzedu_assignment_submissions for select to authenticated
using (student_id=auth.uid() or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')));
drop policy if exists "genzedu_submissions_own_insert" on public.genzedu_assignment_submissions;
create policy "genzedu_submissions_own_insert" on public.genzedu_assignment_submissions for insert to authenticated
with check (student_id=auth.uid() and exists(select 1 from public.genzedu_assignments a join public.profiles p on p.id=auth.uid() where a.id=assignment_id and a.class_name=p.class_name and a.academic_year=p.academic_year));
drop policy if exists "genzedu_submissions_own_update" on public.genzedu_assignment_submissions;
create policy "genzedu_submissions_own_update" on public.genzedu_assignment_submissions for update to authenticated
using (student_id=auth.uid() and status <> 'graded')
with check (student_id=auth.uid() and status in ('not_started','submitted'));
drop policy if exists "genzedu_submissions_staff_update" on public.genzedu_assignment_submissions;
create policy "genzedu_submissions_staff_update" on public.genzedu_assignment_submissions for update to authenticated
using (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')))
with check (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')));

drop policy if exists "genzedu_tests_read_class" on public.genzedu_tests;
create policy "genzedu_tests_read_class" on public.genzedu_tests for select to authenticated
using (
 (published and exists(select 1 from public.profiles p where p.id=auth.uid() and p.class_name=genzedu_tests.class_name and p.academic_year=genzedu_tests.academic_year))
 or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher'))
);
drop policy if exists "genzedu_tests_staff_manage" on public.genzedu_tests;
create policy "genzedu_tests_staff_manage" on public.genzedu_tests for all to authenticated
using (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')))
with check (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')));

drop policy if exists "genzedu_attempts_own_or_staff_read" on public.genzedu_test_attempts;
create policy "genzedu_attempts_own_or_staff_read" on public.genzedu_test_attempts for select to authenticated
using (student_id=auth.uid() or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')));
drop policy if exists "genzedu_attempts_own_insert" on public.genzedu_test_attempts;
create policy "genzedu_attempts_own_insert" on public.genzedu_test_attempts for insert to authenticated
with check (student_id=auth.uid() and exists(select 1 from public.genzedu_tests t join public.profiles p on p.id=auth.uid() where t.id=test_id and t.class_name=p.class_name and t.academic_year=p.academic_year and t.published));
drop policy if exists "genzedu_attempts_own_update" on public.genzedu_test_attempts;
create policy "genzedu_attempts_own_update" on public.genzedu_test_attempts for update to authenticated
using (student_id=auth.uid() and status in ('not_started','in_progress'))
with check (student_id=auth.uid() and status in ('in_progress','submitted'));
drop policy if exists "genzedu_attempts_staff_update" on public.genzedu_test_attempts;
create policy "genzedu_attempts_staff_update" on public.genzedu_test_attempts for update to authenticated
using (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')))
with check (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher')));

drop policy if exists "genzedu_course_shortcuts_own" on public.genzedu_course_shortcuts;
create policy "genzedu_course_shortcuts_own" on public.genzedu_course_shortcuts for all to authenticated
using (student_id=auth.uid())
with check (student_id=auth.uid());

grant select,insert,update,delete on public.genzedu_assignments,public.genzedu_assignment_submissions,public.genzedu_tests,public.genzedu_test_attempts,public.genzedu_course_shortcuts to authenticated;
