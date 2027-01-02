-- GenZ Test integration into the existing GenZ Edu Supabase project.
create extension if not exists pgcrypto;
create or replace function public.genztest_is_staff()
returns boolean language sql stable security definer set search_path=public as $$
 select auth.uid() is not null and exists(select 1 from public.profiles p where p.id=auth.uid() and p.approval_status='approved')
 and exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin','teacher'));
$$;
create or replace function public.genztest_is_admin()
returns boolean language sql stable security definer set search_path=public as $$
 select auth.uid() is not null and exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin'));
$$;
revoke all on function public.genztest_is_staff() from public; revoke all on function public.genztest_is_admin() from public;
grant execute on function public.genztest_is_staff() to anon,authenticated; grant execute on function public.genztest_is_admin() to authenticated;
create table if not exists public.genztest_exams(
 id uuid primary key default gen_random_uuid(),owner_id uuid not null references public.profiles(id) on delete restrict,
 title text not null check(length(trim(title)) between 3 and 240),subject text not null default '',
 grade smallint not null check(grade between 1 and 12),duration_minutes integer not null check(duration_minutes between 1 and 300),
 status text not null default 'draft' check(status in ('draft','scheduled','live','closed')),starts_at timestamptz,ends_at timestamptz,
 shuffle_questions boolean not null default false,access_code text unique,public_access boolean not null default false,deleted_at timestamptz,
 created_at timestamptz not null default now(),check(ends_at is null or starts_at is null or ends_at>starts_at));
create table if not exists public.genztest_questions(
 id uuid primary key default gen_random_uuid(),exam_id uuid not null references public.genztest_exams(id) on delete cascade,
 position integer not null,question_type text not null check(question_type in('single_choice','multiple_choice','short_answer','essay')),
 prompt jsonb not null,options jsonb,points numeric(7,2) not null default 1 check(points>=0),answer_key jsonb,
 is_active boolean not null default true,created_at timestamptz not null default now(),unique(exam_id,position));
create table if not exists public.public_exam_attempts(
 id uuid primary key default gen_random_uuid(),access_token uuid not null unique default gen_random_uuid(),
 exam_id uuid not null references public.genztest_exams(id) on delete cascade,
 student_name text not null check(length(trim(student_name)) between 2 and 120),
 started_at timestamptz not null default now(),deadline_at timestamptz not null,submitted_at timestamptz,
 status text not null default 'in_progress' check(status in('in_progress','submitted','auto_submitted')),
 auto_score numeric(8,2) not null default 0,manual_score numeric(8,2) not null default 0,max_auto_score numeric(8,2) not null default 0,
 max_manual_score numeric(8,2) not null default 0,total_score numeric(8,2),questions_snapshot jsonb,created_at timestamptz not null default now());
create table if not exists public.public_exam_answers(
 id uuid primary key default gen_random_uuid(),attempt_id uuid not null references public.public_exam_attempts(id) on delete cascade,
 question_id uuid not null references public.genztest_questions(id) on delete cascade,answer jsonb,points_awarded numeric(8,2),
 saved_at timestamptz not null default now(),unique(attempt_id,question_id));
alter table public.public_exam_attempts add column if not exists questions_snapshot jsonb;
alter table public.genztest_questions add column if not exists is_active boolean not null default true;
create index if not exists genztest_exams_owner_idx on public.genztest_exams(owner_id,created_at desc);
create index if not exists genztest_questions_exam_idx on public.genztest_questions(exam_id,position);
create index if not exists genztest_attempts_exam_idx on public.public_exam_attempts(exam_id,started_at desc);
create index if not exists genztest_answers_attempt_idx on public.public_exam_answers(attempt_id);
alter table public.genztest_exams enable row level security;alter table public.genztest_questions enable row level security;
alter table public.public_exam_attempts enable row level security;alter table public.public_exam_answers enable row level security;
revoke all on public.genztest_exams,public.genztest_questions,public.public_exam_attempts,public.public_exam_answers from anon,authenticated;
drop policy if exists genztest_staff_exam_select on public.genztest_exams;
create policy genztest_staff_exam_select on public.genztest_exams for select to authenticated using(owner_id=auth.uid() or public.genztest_is_admin());
drop policy if exists genztest_staff_exam_insert on public.genztest_exams;
create policy genztest_staff_exam_insert on public.genztest_exams for insert to authenticated with check(owner_id=auth.uid() and public.genztest_is_staff());
drop policy if exists genztest_staff_exam_update on public.genztest_exams;
create policy genztest_staff_exam_update on public.genztest_exams for update to authenticated using((owner_id=auth.uid() and public.genztest_is_staff()) or public.genztest_is_admin()) with check((owner_id=auth.uid() and public.genztest_is_staff()) or public.genztest_is_admin());
drop policy if exists genztest_staff_question_manage on public.genztest_questions;
create policy genztest_staff_question_manage on public.genztest_questions for all to authenticated using(exists(select 1 from public.genztest_exams e where e.id=exam_id and (e.owner_id=auth.uid() or public.genztest_is_admin()))) with check(exists(select 1 from public.genztest_exams e where e.id=exam_id and (e.owner_id=auth.uid() or public.genztest_is_admin())));
create or replace function public.genztest_can_upload_attempt_file(p_name text)
returns boolean language plpgsql stable security definer set search_path=public as $$
declare f text[]; a public.public_exam_attempts; q uuid;
begin f:=storage.foldername(p_name);if coalesce(array_length(f,1),0)<3 then return false;end if;
begin q:=f[3]::uuid;exception when others then return false;end;
select * into a from public.public_exam_attempts where id=(f[1])::uuid and access_token=(f[2])::uuid;
return found and a.status='in_progress' and now()<=a.deadline_at and exists(select 1 from public.genztest_questions where id=q and exam_id=a.exam_id and coalesce((prompt->>'allow_image')::boolean,false));
exception when others then return false;end $$;
create or replace function public.genztest_can_read_attempt_file(p_name text)
returns boolean language plpgsql stable security definer set search_path=public as $$
declare f text[]; a public.public_exam_attempts;
begin f:=storage.foldername(p_name);if coalesce(array_length(f,1),0)<1 then return false;end if;
select * into a from public.public_exam_attempts where id=(f[1])::uuid;
return found and public.genztest_is_staff() and exists(select 1 from public.genztest_exams e where e.id=a.exam_id and (e.owner_id=auth.uid() or public.genztest_is_admin()));
exception when others then return false;end $$;
revoke all on function public.genztest_can_upload_attempt_file(text) from public;revoke all on function public.genztest_can_read_attempt_file(text) from public;
grant execute on function public.genztest_can_upload_attempt_file(text) to anon,authenticated;grant execute on function public.genztest_can_read_attempt_file(text) to authenticated;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('genz-test-answers','genz-test-answers',false,10485760,array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict(id) do update set public=false,file_size_limit=10485760,allowed_mime_types=excluded.allowed_mime_types;
drop policy if exists genztest_guest_upload_answer_files on storage.objects;
create policy genztest_guest_upload_answer_files on storage.objects for insert to anon,authenticated with check(bucket_id='genz-test-answers' and public.genztest_can_upload_attempt_file(name));
drop policy if exists genztest_staff_read_answer_files on storage.objects;
create policy genztest_staff_read_answer_files on storage.objects for select to authenticated using(bucket_id='genz-test-answers' and public.genztest_can_read_attempt_file(name));
-- GenZ Test Online Exam V1.0
-- Run AFTER supabase/setup.sql in Supabase SQL Editor.
create extension if not exists pgcrypto;
alter table public.genztest_exams add column if not exists access_code text;
alter table public.genztest_exams add column if not exists public_access boolean not null default false;
create unique index if not exists exams_access_code_uidx on public.genztest_exams(access_code) where access_code is not null;

create table if not exists public.public_exam_attempts (
 id uuid primary key default gen_random_uuid(), access_token uuid not null unique default gen_random_uuid(),
 exam_id uuid not null references public.genztest_exams(id) on delete cascade,
 student_name text not null check(length(trim(student_name)) between 2 and 120),
 started_at timestamptz not null default now(), deadline_at timestamptz not null,
 submitted_at timestamptz, status text not null default 'in_progress' check(status in ('in_progress','submitted','auto_submitted')),
 auto_score numeric(8,2) not null default 0, manual_score numeric(8,2) not null default 0,
 max_auto_score numeric(8,2) not null default 0, max_manual_score numeric(8,2) not null default 0,
 total_score numeric(8,2), created_at timestamptz not null default now()
);
create table if not exists public.public_exam_answers (
 id uuid primary key default gen_random_uuid(),
 attempt_id uuid not null references public.public_exam_attempts(id) on delete cascade,
 question_id uuid not null references public.genztest_questions(id) on delete cascade,
 answer jsonb, points_awarded numeric(8,2), saved_at timestamptz not null default now(),
 unique(attempt_id,question_id)
);
create index if not exists public_exam_attempts_exam_idx on public.public_exam_attempts(exam_id,started_at desc);
create index if not exists public_exam_answers_attempt_idx on public.public_exam_answers(attempt_id);
alter table public.public_exam_attempts enable row level security;
alter table public.public_exam_answers enable row level security;
revoke all on public.public_exam_attempts, public.public_exam_answers from anon, authenticated;

create or replace function public.teacher_create_online_exam(p_title text,p_subject text,p_grade integer,p_duration integer,p_questions jsonb)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam public.genztest_exams; v_code text; v_q jsonb; v_pos int:=0;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Bạn không có quyền tạo đề kiểm tra.'; end if;
 if length(trim(coalesce(p_title,'')))<3 or p_grade not between 1 and 12 or p_duration not between 1 and 300 then raise exception 'Thông tin đề kiểm tra không hợp lệ.'; end if;
 if jsonb_typeof(p_questions)<>'array' or jsonb_array_length(p_questions)=0 then raise exception 'Đề phải có ít nhất một câu hỏi.'; end if;
 loop v_code:=upper(substr(encode(gen_random_bytes(6),'hex'),1,8)); exit when not exists(select 1 from genztest_exams where access_code=v_code); end loop;
 insert into genztest_exams(owner_id,title,subject,grade,duration_minutes,status,access_code,public_access)
 values(v_uid,trim(p_title),trim(p_subject),p_grade,p_duration,'live',v_code,true) returning * into v_exam;
 for v_q in select value from jsonb_array_elements(p_questions) loop
  v_pos:=v_pos+1;
  if coalesce(v_q->>'type','') not in ('single_choice','multiple_choice','short_answer','essay') then raise exception 'Loại câu hỏi ở vị trí % không hợp lệ.',v_pos; end if;
  insert into genztest_questions(exam_id,position,question_type,prompt,options,points,answer_key)
  values(v_exam.id,v_pos,v_q->>'type',jsonb_build_object('text',coalesce(v_q->>'prompt',''),'passage',coalesce(v_q->>'passage',''),'allow_image',coalesce((v_q->>'allow_image')::boolean,false),'allow_text',coalesce((v_q->>'allow_text')::boolean,true)),
   case when jsonb_typeof(v_q->'options')='array' then v_q->'options' else null end,
   greatest(0,coalesce((v_q->>'points')::numeric,1)),case when v_q ? 'answer_key' then v_q->'answer_key' else null end);
 end loop;
 return jsonb_build_object('id',v_exam.id,'code',v_code,'title',v_exam.title,'question_count',v_pos);
end $$;

create or replace function public.public_exam_start(p_code text,p_student_name text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_exam genztest_exams; v_attempt public_exam_attempts; v_questions jsonb;
begin
 select * into v_exam from genztest_exams where access_code=upper(trim(p_code)) and public_access and status='live';
 if not found then raise exception 'Mã đề không hợp lệ hoặc đề chưa mở.'; end if;
 if length(trim(coalesce(p_student_name,''))) not between 2 and 120 then raise exception 'Vui lòng nhập họ tên hợp lệ.'; end if;
 insert into public_exam_attempts(exam_id,student_name,deadline_at) values(v_exam.id,trim(p_student_name),now()+make_interval(mins=>v_exam.duration_minutes)) returning * into v_attempt;
 select jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points) order by q.position) into v_questions from genztest_questions q where q.exam_id=v_exam.id;
 return jsonb_build_object('attempt_id',v_attempt.id,'token',v_attempt.access_token,'title',v_exam.title,'subject',v_exam.subject,'grade',v_exam.grade,'duration_minutes',v_exam.duration_minutes,'started_at',v_attempt.started_at,'deadline_at',v_attempt.deadline_at,'genztest_questions',coalesce(v_questions,'[]'::jsonb));
end $$;

create or replace function public.public_exam_save_answer(p_attempt_id uuid,p_token uuid,p_question_id uuid,p_answer jsonb)
returns boolean language plpgsql security definer set search_path=public as $$
declare v_attempt public_exam_attempts;
begin
 select * into v_attempt from public_exam_attempts where id=p_attempt_id and access_token=p_token;
 if not found or v_attempt.status<>'in_progress' or now()>v_attempt.deadline_at then return false; end if;
 if not exists(select 1 from genztest_questions where id=p_question_id and exam_id=v_attempt.exam_id) then return false; end if;
 insert into public_exam_answers(attempt_id,question_id,answer,saved_at) values(p_attempt_id,p_question_id,p_answer,now())
 on conflict(attempt_id,question_id) do update set answer=excluded.answer,saved_at=now() where public_exam_answers.points_awarded is null;
 return true;
end $$;

create or replace function public.public_exam_submit(p_attempt_id uuid,p_token uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_attempt public_exam_attempts; v_auto numeric:=0; v_max_auto numeric:=0; v_max_manual numeric:=0; v_status text;
begin
 select * into v_attempt from public_exam_attempts where id=p_attempt_id and access_token=p_token for update;
 if not found then raise exception 'Không tìm thấy lượt làm bài.'; end if;
 if v_attempt.status<>'in_progress' then return jsonb_build_object('status',v_attempt.status,'auto_score',v_attempt.auto_score,'manual_score',v_attempt.manual_score,'max_auto_score',v_attempt.max_auto_score,'max_manual_score',v_attempt.max_manual_score); end if;
 if now()>v_attempt.deadline_at then v_status:='auto_submitted'; else v_status:='submitted'; end if;
 select coalesce(sum(case when question_type in ('single_choice','multiple_choice') then points else 0 end),0),
 coalesce(sum(case when question_type in ('essay','short_answer') then points else 0 end),0) into v_max_auto,v_max_manual from genztest_questions where exam_id=v_attempt.exam_id;
 select coalesce(sum(q.points),0) into v_auto from genztest_questions q join public_exam_answers a on a.question_id=q.id and a.attempt_id=v_attempt.id
 where q.question_type in ('single_choice','multiple_choice') and q.answer_key is not null and a.answer=q.answer_key;
 update public_exam_attempts set status=v_status,submitted_at=now(),auto_score=v_auto,manual_score=0,max_auto_score=v_max_auto,max_manual_score=v_max_manual,total_score=case when v_max_manual=0 then v_auto else null end where id=v_attempt.id;
 return jsonb_build_object('status',v_status,'auto_score',v_auto,'manual_score',0,'max_auto_score',v_max_auto,'max_manual_score',v_max_manual);
end $$;

create or replace function public.teacher_list_online_attempts()
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_result jsonb;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Bạn không có quyền xem kết quả.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('attempt_id',a.id,'student_name',a.student_name,'exam_title',e.title,'exam_code',e.access_code,'started_at',a.started_at,'submitted_at',a.submitted_at,'deadline_at',a.deadline_at,'status',a.status,'auto_score',a.auto_score,'manual_score',a.manual_score,'max_auto_score',a.max_auto_score,'max_manual_score',a.max_manual_score,'total_score',a.total_score) order by a.started_at desc),'[]'::jsonb)
 into v_result from public_exam_attempts a join genztest_exams e on e.id=a.exam_id where e.owner_id=v_uid or public.genztest_is_admin();
 return v_result;
end $$;

create or replace function public.teacher_grade_online_answer(p_attempt_id uuid,p_question_id uuid,p_points numeric)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam_id uuid; v_max numeric; v_manual numeric; v_auto numeric;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền chấm bài.'; end if;
 select a.exam_id into v_exam_id from public_exam_attempts a join genztest_exams e on e.id=a.exam_id where a.id=p_attempt_id and (e.owner_id=v_uid or public.genztest_is_admin());
 if v_exam_id is null then raise exception 'Không tìm thấy bài làm.'; end if;
 select points into v_max from genztest_questions where id=p_question_id and exam_id=v_exam_id and question_type in ('essay','short_answer');
 if v_max is null or p_points<0 or p_points>v_max then raise exception 'Điểm chấm không hợp lệ.'; end if;
 insert into public_exam_answers(attempt_id,question_id,points_awarded) values(p_attempt_id,p_question_id,p_points)
 on conflict(attempt_id,question_id) do update set points_awarded=excluded.points_awarded;
 select coalesce(sum(points_awarded),0) into v_manual from public_exam_answers a join genztest_questions q on q.id=a.question_id where a.attempt_id=p_attempt_id and q.question_type in ('essay','short_answer') and points_awarded is not null;
 select auto_score into v_auto from public_exam_attempts where id=p_attempt_id;
 update public_exam_attempts set manual_score=v_manual,total_score=case when not exists(select 1 from genztest_questions q where q.exam_id=v_exam_id and q.question_type in ('essay','short_answer') and not exists(select 1 from public_exam_answers a where a.attempt_id=p_attempt_id and a.question_id=q.id and a.points_awarded is not null)) then v_auto+v_manual else null end where id=p_attempt_id;
 return jsonb_build_object('manual_score',v_manual,'auto_score',v_auto);
end $$;

revoke all on function public.teacher_create_online_exam(text,text,integer,integer,jsonb) from public;
revoke all on function public.public_exam_start(text,text) from public;
revoke all on function public.public_exam_save_answer(uuid,uuid,uuid,jsonb) from public;
revoke all on function public.public_exam_submit(uuid,uuid) from public;
revoke all on function public.teacher_list_online_attempts() from public;
revoke all on function public.teacher_grade_online_answer(uuid,uuid,numeric) from public;
grant execute on function public.teacher_create_online_exam(text,text,integer,integer,jsonb) to authenticated;
grant execute on function public.public_exam_start(text,text) to anon,authenticated;
grant execute on function public.public_exam_save_answer(uuid,uuid,uuid,jsonb) to anon,authenticated;
grant execute on function public.public_exam_submit(uuid,uuid) to anon,authenticated;
grant execute on function public.teacher_list_online_attempts() to authenticated;
grant execute on function public.teacher_grade_online_answer(uuid,uuid,numeric) to authenticated;

create or replace function public.teacher_get_online_attempt(p_attempt_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam_id uuid; v_result jsonb;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền xem bài làm.'; end if;
 select a.exam_id into v_exam_id from public_exam_attempts a join genztest_exams e on e.id=a.exam_id
 where a.id=p_attempt_id and (e.owner_id=v_uid or public.genztest_is_admin());
 if v_exam_id is null then raise exception 'Không tìm thấy bài làm.'; end if;
 select jsonb_build_object(
  'student_name',(select student_name from public_exam_attempts where id=p_attempt_id),
  'exam_title',(select title from genztest_exams where id=v_exam_id),
  'genztest_questions',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer',a.answer,'points_awarded',a.points_awarded,'answer_key',q.answer_key) order by q.position)
   from genztest_questions q left join public_exam_answers a on a.question_id=q.id and a.attempt_id=p_attempt_id where q.exam_id=v_exam_id),'[]'::jsonb))
 into v_result;
 return v_result;
end $$;
revoke all on function public.teacher_get_online_attempt(uuid) from public;
grant execute on function public.teacher_get_online_attempt(uuid) to authenticated;


-- Existing exam editing with immutable attempt snapshots.
alter table public.genztest_questions add column if not exists is_active boolean not null default true;
alter table public.public_exam_attempts add column if not exists questions_snapshot jsonb;

update public.public_exam_attempts a
set questions_snapshot = coalesce((
 select jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key) order by q.position)
 from public.genztest_questions q where q.exam_id=a.exam_id
),'[]'::jsonb)
where questions_snapshot is null;

create or replace function public.public_exam_start(p_code text,p_student_name text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_exam genztest_exams; v_attempt public_exam_attempts; v_questions jsonb;
begin
 select * into v_exam from genztest_exams where access_code=upper(trim(p_code)) and public_access and status='live';
 if not found then raise exception 'Mã đề không hợp lệ hoặc đề chưa mở.'; end if;
 if length(trim(coalesce(p_student_name,''))) not between 2 and 120 then raise exception 'Vui lòng nhập họ tên hợp lệ.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key) order by q.position),'[]'::jsonb)
 into v_questions from genztest_questions q where q.exam_id=v_exam.id and q.is_active;
 insert into public_exam_attempts(exam_id,student_name,deadline_at,questions_snapshot)
 values(v_exam.id,trim(p_student_name),now()+make_interval(mins=>v_exam.duration_minutes),v_questions) returning * into v_attempt;
 return jsonb_build_object('attempt_id',v_attempt.id,'token',v_attempt.access_token,'title',v_exam.title,'subject',v_exam.subject,'grade',v_exam.grade,'duration_minutes',v_exam.duration_minutes,'started_at',v_attempt.started_at,'deadline_at',v_attempt.deadline_at,'genztest_questions',v_questions);
end $$;

create or replace function public.teacher_list_online_exams()
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_result jsonb;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền xem danh sách đề.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',e.id,'title',e.title,'subject',e.subject,'grade',e.grade,'duration_minutes',e.duration_minutes,'code',e.access_code,'created_at',e.created_at,'attempt_count',(select count(*) from public_exam_attempts a where a.exam_id=e.id),'genztest_questions',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key,'allow_image',coalesce((q.prompt->>'allow_image')::boolean,false),'allow_text',coalesce((q.prompt->>'allow_text')::boolean,true)) order by q.position) from genztest_questions q where q.exam_id=e.id and q.is_active),'[]'::jsonb)) order by e.created_at desc),'[]'::jsonb)
 into v_result from genztest_exams e where e.owner_id=v_uid or public.genztest_is_admin();
 return v_result;
end $$;

create or replace function public.teacher_update_online_exam(p_exam_id uuid,p_title text,p_subject text,p_grade integer,p_duration integer,p_questions jsonb)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam genztest_exams; v_q jsonb; v_pos int:=0; v_qid uuid; v_type text; v_options jsonb; v_key jsonb; v_prompt jsonb; v_points numeric;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Bạn không có quyền sửa đề.'; end if;
 select * into v_exam from genztest_exams e where e.id=p_exam_id and (e.owner_id=v_uid or public.genztest_is_admin()) for update;
 if not found then raise exception 'Không tìm thấy đề hoặc bạn không có quyền sửa.'; end if;
 if length(trim(coalesce(p_title,'')))<3 or p_grade not between 1 and 12 or p_duration not between 1 and 300 or jsonb_typeof(p_questions)<>'array' or jsonb_array_length(p_questions)=0 then raise exception 'Thông tin đề hoặc danh sách câu hỏi không hợp lệ.'; end if;
 update public_exam_attempts a set questions_snapshot=coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key) order by q.position) from genztest_questions q where q.exam_id=a.exam_id),'[]'::jsonb)
 where a.exam_id=p_exam_id and a.questions_snapshot is null;
 update genztest_exams set title=trim(p_title),subject=trim(p_subject),grade=p_grade,duration_minutes=p_duration where id=p_exam_id;
 update genztest_questions set is_active=false where exam_id=p_exam_id;
 for v_q in select value from jsonb_array_elements(p_questions) loop
  v_pos:=v_pos+1; v_type:=v_q->>'type'; v_points:=greatest(0,coalesce((v_q->>'points')::numeric,1));
  if coalesce(v_type,'') not in ('single_choice','multiple_choice','short_answer','essay') then raise exception 'Loại câu hỏi ở vị trí % không hợp lệ.',v_pos; end if;
  v_options:=case when jsonb_typeof(v_q->'options')='array' then v_q->'options' else null end;
  v_key:=case when v_q ? 'answer_key' then v_q->'answer_key' else null end;
  v_prompt:=jsonb_build_object('text',coalesce(v_q->>'prompt',''),'passage',coalesce(v_q->>'passage',''),'allow_image',coalesce((v_q->>'allow_image')::boolean,false),'allow_text',coalesce((v_q->>'allow_text')::boolean,true));
  v_qid:=nullif(v_q->>'id','')::uuid;
  if v_qid is not null then
   if exists(select 1 from public_exam_answers a join public_exam_attempts at on at.id=a.attempt_id where a.question_id=v_qid and at.exam_id=p_exam_id) and exists(select 1 from genztest_questions oldq where oldq.id=v_qid and oldq.question_type<>v_type) then
    raise exception 'Không thể đổi loại câu hỏi đã có học sinh trả lời. Hãy thêm câu hỏi mới thay thế.';
   end if;
   update genztest_questions set position=v_pos,question_type=v_type,prompt=v_prompt,options=v_options,points=v_points,answer_key=v_key,is_active=true
   where id=v_qid and exam_id=p_exam_id;
   if not found then raise exception 'Câu hỏi không thuộc đề này.'; end if;
  else
   insert into genztest_questions(exam_id,position,question_type,prompt,options,points,answer_key,is_active)
   values(p_exam_id,v_pos,v_type,v_prompt,v_options,v_points,v_key,true);
  end if;
 end loop;
 return jsonb_build_object('ok',true,'question_count',v_pos);
end $$;

create or replace function public.teacher_get_online_attempt(p_attempt_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam_id uuid; v_result jsonb;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền xem bài làm.'; end if;
 select a.exam_id into v_exam_id from public_exam_attempts a join genztest_exams e on e.id=a.exam_id
 where a.id=p_attempt_id and (e.owner_id=v_uid or public.genztest_is_admin());
 if v_exam_id is null then raise exception 'Không tìm thấy bài làm.'; end if;
 select jsonb_build_object(
  'student_name',(select student_name from public_exam_attempts where id=p_attempt_id),
  'exam_title',(select title from genztest_exams where id=v_exam_id),
  'genztest_questions',coalesce((select jsonb_agg(s.q || jsonb_build_object('answer',a.answer,'points_awarded',a.points_awarded) order by s.ord)
   from public_exam_attempts att
   cross join lateral jsonb_array_elements(coalesce(att.questions_snapshot,'[]'::jsonb)) with ordinality as s(q,ord)
   left join public_exam_answers a on a.attempt_id=att.id and a.question_id=(s.q->>'id')::uuid
   where att.id=p_attempt_id),'[]'::jsonb))
 into v_result;
 return v_result;
end $$;

revoke all on function public.teacher_list_online_exams() from public;
revoke all on function public.teacher_update_online_exam(uuid,text,text,integer,integer,jsonb) from public;
grant execute on function public.teacher_list_online_exams() to authenticated;
grant execute on function public.teacher_update_online_exam(uuid,text,text,integer,integer,jsonb) to authenticated;

-- Score attempts against their saved question snapshot, not the subsequently edited live exam.
create or replace function public.public_exam_submit(p_attempt_id uuid,p_token uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_attempt public_exam_attempts; v_auto numeric:=0; v_max_auto numeric:=0; v_max_manual numeric:=0; v_status text;
begin
 select * into v_attempt from public_exam_attempts where id=p_attempt_id and access_token=p_token for update;
 if not found then raise exception 'Không tìm thấy lượt làm bài.'; end if;
 if v_attempt.status<>'in_progress' then return jsonb_build_object('status',v_attempt.status,'auto_score',v_attempt.auto_score,'manual_score',v_attempt.manual_score,'max_auto_score',v_attempt.max_auto_score,'max_manual_score',v_attempt.max_manual_score); end if;
 if now()>v_attempt.deadline_at then v_status:='auto_submitted'; else v_status:='submitted'; end if;
 select coalesce(sum(case when s.q->>'type' in ('single_choice','multiple_choice') then (s.q->>'points')::numeric else 0 end),0),
        coalesce(sum(case when s.q->>'type' in ('essay','short_answer') then (s.q->>'points')::numeric else 0 end),0)
 into v_max_auto,v_max_manual from jsonb_array_elements(coalesce(v_attempt.questions_snapshot,'[]'::jsonb)) as s(q);
 select coalesce(sum((s.q->>'points')::numeric),0) into v_auto
 from jsonb_array_elements(coalesce(v_attempt.questions_snapshot,'[]'::jsonb)) as s(q)
 join public_exam_answers a on a.attempt_id=v_attempt.id and a.question_id=(s.q->>'id')::uuid
 where s.q->>'type' in ('single_choice','multiple_choice') and s.q->'answer_key' is not null and a.answer=s.q->'answer_key';
 update public_exam_attempts set status=v_status,submitted_at=now(),auto_score=v_auto,manual_score=0,max_auto_score=v_max_auto,max_manual_score=v_max_manual,total_score=case when v_max_manual=0 then v_auto else null end where id=v_attempt.id;
 return jsonb_build_object('status',v_status,'auto_score',v_auto,'manual_score',0,'max_auto_score',v_max_auto,'max_manual_score',v_max_manual);
end $$;
revoke all on function public.public_exam_submit(uuid,uuid) from public;
grant execute on function public.public_exam_submit(uuid,uuid) to anon,authenticated;


-- Soft-delete genztest_exams so erroneous genztest_exams can be removed without destroying student records.
alter table public.genztest_exams add column if not exists deleted_at timestamptz;

create or replace function public.teacher_delete_online_exam(p_exam_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam genztest_exams;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Bạn không có quyền xóa đề.'; end if;
 select * into v_exam from genztest_exams e where e.id=p_exam_id and e.deleted_at is null and (e.owner_id=v_uid or public.genztest_is_admin()) for update;
 if not found then raise exception 'Không tìm thấy đề hoặc bạn không có quyền xóa.'; end if;
 update genztest_exams set deleted_at=now(),public_access=false,status='closed' where id=p_exam_id;
 return jsonb_build_object('ok',true,'message','Đề đã được đưa vào thùng lưu trữ; lịch sử bài làm được giữ nguyên.');
end $$;
revoke all on function public.teacher_delete_online_exam(uuid) from public;
grant execute on function public.teacher_delete_online_exam(uuid) to authenticated;

create or replace function public.teacher_list_online_exams()
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_result jsonb;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền xem danh sách đề.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',e.id,'title',e.title,'subject',e.subject,'grade',e.grade,'duration_minutes',e.duration_minutes,'code',e.access_code,'created_at',e.created_at,'attempt_count',(select count(*) from public_exam_attempts a where a.exam_id=e.id),'genztest_questions',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key,'allow_image',coalesce((q.prompt->>'allow_image')::boolean,false),'allow_text',coalesce((q.prompt->>'allow_text')::boolean,true)) order by q.position) from genztest_questions q where q.exam_id=e.id and q.is_active),'[]'::jsonb)) order by e.created_at desc),'[]'::jsonb)
 into v_result from genztest_exams e where e.deleted_at is null and (e.owner_id=v_uid or public.genztest_is_admin());
 return v_result;
end $$;

create or replace function public.public_exam_start(p_code text,p_student_name text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_exam genztest_exams; v_attempt public_exam_attempts; v_questions jsonb; v_snapshot jsonb;
begin
 select * into v_exam from genztest_exams where access_code=upper(trim(p_code)) and public_access and status='live' and deleted_at is null;
 if not found then raise exception 'Mã đề không hợp lệ hoặc đề chưa mở.'; end if;
 if length(trim(coalesce(p_student_name,''))) not between 2 and 120 then raise exception 'Vui lòng nhập họ tên hợp lệ.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key) order by q.position),'[]'::jsonb)
 into v_snapshot from genztest_questions q where q.exam_id=v_exam.id and q.is_active;
 select coalesce(jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points) order by q.position),'[]'::jsonb)
 into v_questions from genztest_questions q where q.exam_id=v_exam.id and q.is_active;
 insert into public_exam_attempts(exam_id,student_name,deadline_at,questions_snapshot)
 values(v_exam.id,trim(p_student_name),now()+make_interval(mins=>v_exam.duration_minutes),v_snapshot) returning * into v_attempt;
 return jsonb_build_object('attempt_id',v_attempt.id,'token',v_attempt.access_token,'title',v_exam.title,'subject',v_exam.subject,'grade',v_exam.grade,'duration_minutes',v_exam.duration_minutes,'started_at',v_attempt.started_at,'deadline_at',v_attempt.deadline_at,'questions',v_questions);
end $$;
revoke all on function public.public_exam_start(text,text) from public;
grant execute on function public.public_exam_start(text,text) to anon,authenticated;

create or replace function public.teacher_update_question_points(p_question_id uuid,p_points numeric)
returns boolean language plpgsql security definer set search_path=public as $$
declare v_exam_id uuid;v_uid uuid:=auth.uid();
begin
 if not public.genztest_is_staff() or p_points<0 or p_points>1000 then raise exception 'Không có quyền hoặc điểm tối đa không hợp lệ.';end if;
 select q.exam_id into v_exam_id from public.genztest_questions q join public.genztest_exams e on e.id=q.exam_id where q.id=p_question_id and (e.owner_id=v_uid or public.genztest_is_admin());
 if v_exam_id is null then raise exception 'Không tìm thấy câu hỏi hoặc bạn không có quyền.';end if;
 update public.genztest_questions set points=p_points where id=p_question_id;
 update public.public_exam_attempts a set questions_snapshot=(select coalesce(jsonb_agg(case when (x.q->>'id')::uuid=p_question_id then jsonb_set(x.q,'{points}',to_jsonb(p_points),true) else x.q end order by x.ord),'[]'::jsonb) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) with ordinality x(q,ord)) where a.exam_id=v_exam_id and a.questions_snapshot is not null;
 return true;
end $$;
revoke all on function public.teacher_update_question_points(uuid,numeric) from public;
grant execute on function public.teacher_update_question_points(uuid,numeric) to authenticated;
