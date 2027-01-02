-- GenZ Test: assignments to registered GenZ Edu learners.
create table if not exists public.genztest_exam_assignments (
 id uuid primary key default gen_random_uuid(),
 exam_id uuid not null references public.genztest_exams(id) on delete cascade,
 student_id uuid not null references auth.users(id) on delete cascade,
 assigned_by uuid not null references auth.users(id) on delete restrict,
 assigned_at timestamptz not null default now(),
 status text not null default 'assigned' check(status in ('assigned','in_progress','submitted')),
 attempt_id uuid unique,
 unique(exam_id,student_id)
);
alter table public.public_exam_attempts
 add column if not exists student_id uuid references auth.users(id) on delete set null,
 add column if not exists assignment_id uuid references public.genztest_exam_assignments(id) on delete set null;
create index if not exists genztest_assignments_student_idx on public.genztest_exam_assignments(student_id,assigned_at desc);
create index if not exists genztest_assignments_exam_idx on public.genztest_exam_assignments(exam_id,assigned_at desc);
alter table public.genztest_exam_assignments enable row level security;
revoke all on public.genztest_exam_assignments from anon,authenticated;

create or replace function public.genztest_is_staff()
returns boolean language sql stable security definer set search_path=public as $$
 select auth.uid() is not null and exists(select 1 from public.user_roles r where r.user_id=auth.uid()
 and (r.role in ('founder','admin') or (r.role='teacher' and exists(select 1 from public.profiles p where p.id=auth.uid() and p.approval_status='approved'))));
$$;
revoke all on function public.genztest_is_staff() from public;
grant execute on function public.genztest_is_staff() to authenticated;

create or replace function public.teacher_list_assignable_students()
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_admin boolean; v_result jsonb;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền giao đề.'; end if;
 v_admin:=public.genztest_is_admin();
 select coalesce(jsonb_agg(jsonb_build_object('id',p.id,'full_name',coalesce(nullif(p.display_name,''),nullif(p.full_name,''),'Học sinh'),'genz_id',p.genz_id,'class_name',p.class_name,'academic_year',p.academic_year) order by p.academic_year desc,p.class_name,p.full_name),'[]'::jsonb)
 into v_result from public.profiles p
 where p.account_type='learner' and p.approval_status='approved' and p.class_name is not null and p.academic_year is not null
 and (v_admin or exists(select 1 from public.genzedu_classes c where c.class_name=p.class_name and c.academic_year=p.academic_year and c.created_by=v_uid));
 return v_result;
end $$;

create or replace function public.teacher_assign_online_exam(p_exam_id uuid,p_student_ids uuid[])
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam public.genztest_exams; v_admin boolean; v_student uuid; v_count integer:=0; v_profile public.profiles;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền giao đề.'; end if;
 select * into v_exam from public.genztest_exams where id=p_exam_id and deleted_at is null and (owner_id=v_uid or public.genztest_is_admin());
 if not found then raise exception 'Không tìm thấy đề hoặc bạn không có quyền.'; end if;
 if coalesce(array_length(p_student_ids,1),0)<1 or array_length(p_student_ids,1)>500 then raise exception 'Hãy chọn từ 1 đến 500 học sinh.'; end if;
 v_admin:=public.genztest_is_admin();
 foreach v_student in array p_student_ids loop
  select * into v_profile from public.profiles where id=v_student and account_type='learner' and approval_status='approved';
  if not found or v_profile.class_name is null or v_profile.academic_year is null then raise exception 'Danh sách có học sinh không hợp lệ hoặc chưa được duyệt.'; end if;
  if not v_admin and not exists(select 1 from public.genzedu_classes c where c.class_name=v_profile.class_name and c.academic_year=v_profile.academic_year and c.created_by=v_uid) then raise exception 'Bạn chỉ được giao đề cho học sinh thuộc lớp mình quản lý.'; end if;
  insert into public.genztest_exam_assignments(exam_id,student_id,assigned_by) values(p_exam_id,v_student,v_uid)
  on conflict(exam_id,student_id) do update set assigned_by=excluded.assigned_by,assigned_at=now()
  where public.genztest_exam_assignments.status='assigned';
  if found then
   v_count:=v_count+1;
   insert into public.genzedu_notifications(title,body,category,target_user_id,created_by)
   values('Bạn có bài kiểm tra mới','Giáo viên đã giao bài: '||v_exam.title||'. Mở mục Lớp học của tôi để làm bài.','learning',v_student,v_uid);
  end if;
 end loop;
 return jsonb_build_object('assigned_count',v_count);
end $$;

create or replace function public.student_list_assigned_exams()
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_result jsonb;
begin
 if v_uid is null then raise exception 'Vui lòng đăng nhập để xem bài được giao.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('assignment_id',a.id,'exam_id',e.id,'title',e.title,'subject',e.subject,'grade',e.grade,'duration_minutes',e.duration_minutes,'assigned_at',a.assigned_at,'status',a.status) order by a.assigned_at desc),'[]'::jsonb)
 into v_result from public.genztest_exam_assignments a join public.genztest_exams e on e.id=a.exam_id where a.student_id=v_uid and e.deleted_at is null;
 return v_result;
end $$;

create or replace function public.assigned_exam_start(p_assignment_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_assignment public.genztest_exam_assignments; v_exam public.genztest_exams; v_attempt public.public_exam_attempts; v_questions jsonb; v_snapshot jsonb; v_name text;
begin
 if v_uid is null then raise exception 'Vui lòng đăng nhập để làm bài.'; end if;
 select * into v_assignment from public.genztest_exam_assignments where id=p_assignment_id and student_id=v_uid for update;
 if not found then raise exception 'Bài kiểm tra này không được giao cho tài khoản của bạn.'; end if;
 if v_assignment.status<>'assigned' then raise exception 'Bài kiểm tra đã được bắt đầu hoặc đã nộp.'; end if;
 select * into v_exam from public.genztest_exams where id=v_assignment.exam_id and deleted_at is null and status='live';
 if not found then raise exception 'Đề kiểm tra hiện không mở.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key) order by q.position),'[]'::jsonb) into v_snapshot from public.genztest_questions q where q.exam_id=v_exam.id and q.is_active;
 select coalesce(jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points) order by q.position),'[]'::jsonb) into v_questions from public.genztest_questions q where q.exam_id=v_exam.id and q.is_active;
 select coalesce(nullif(display_name,''),nullif(full_name,''),'Học sinh') into v_name from public.profiles where id=v_uid;
 insert into public.public_exam_attempts(exam_id,student_name,deadline_at,questions_snapshot,student_id,assignment_id)
 values(v_exam.id,coalesce(v_name,'Học sinh'),now()+make_interval(mins=>v_exam.duration_minutes),v_snapshot,v_uid,v_assignment.id) returning * into v_attempt;
 update public.genztest_exam_assignments set status='in_progress',attempt_id=v_attempt.id where id=v_assignment.id;
 return jsonb_build_object('attempt_id',v_attempt.id,'token',v_attempt.access_token,'title',v_exam.title,'subject',v_exam.subject,'grade',v_exam.grade,'duration_minutes',v_exam.duration_minutes,'started_at',v_attempt.started_at,'deadline_at',v_attempt.deadline_at,'questions',v_questions,'student_name',v_attempt.student_name);
end $$;

create or replace function public.public_exam_submit(p_attempt_id uuid,p_token uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_attempt public.public_exam_attempts; v_auto numeric:=0; v_max_auto numeric:=0; v_max_manual numeric:=0; v_status text;
begin
 select * into v_attempt from public.public_exam_attempts where id=p_attempt_id and access_token=p_token for update;
 if not found then raise exception 'Không tìm thấy lượt làm bài.'; end if;
 if v_attempt.status<>'in_progress' then return jsonb_build_object('status',v_attempt.status,'auto_score',v_attempt.auto_score,'manual_score',v_attempt.manual_score,'max_auto_score',v_attempt.max_auto_score,'max_manual_score',v_attempt.max_manual_score); end if;
 if now()>v_attempt.deadline_at then v_status:='auto_submitted'; else v_status:='submitted'; end if;
 select coalesce(sum(case when s.q->>'type' in ('single_choice','multiple_choice') then (s.q->>'points')::numeric else 0 end),0),coalesce(sum(case when s.q->>'type' in ('essay','short_answer') then (s.q->>'points')::numeric else 0 end),0)
 into v_max_auto,v_max_manual from jsonb_array_elements(coalesce(v_attempt.questions_snapshot,'[]'::jsonb)) as s(q);
 select coalesce(sum((s.q->>'points')::numeric),0) into v_auto from jsonb_array_elements(coalesce(v_attempt.questions_snapshot,'[]'::jsonb)) as s(q)
 join public.public_exam_answers a on a.attempt_id=v_attempt.id and a.question_id=(s.q->>'id')::uuid
 where s.q->>'type' in ('single_choice','multiple_choice') and s.q->'answer_key' is not null and a.answer=s.q->'answer_key';
 update public.public_exam_attempts set status=v_status,submitted_at=now(),auto_score=v_auto,manual_score=0,max_auto_score=v_max_auto,max_manual_score=v_max_manual,total_score=case when v_max_manual=0 then v_auto else null end where id=v_attempt.id;
 if v_attempt.assignment_id is not null then update public.genztest_exam_assignments set status='submitted' where id=v_attempt.assignment_id and student_id=v_attempt.student_id; end if;
 return jsonb_build_object('status',v_status,'auto_score',v_auto,'manual_score',0,'max_auto_score',v_max_auto,'max_manual_score',v_max_manual);
end $$;

revoke all on function public.teacher_list_assignable_students() from public;
revoke all on function public.teacher_assign_online_exam(uuid,uuid[]) from public;
revoke all on function public.student_list_assigned_exams() from public;
revoke all on function public.assigned_exam_start(uuid) from public;
revoke all on function public.public_exam_submit(uuid,uuid) from public;
grant execute on function public.teacher_list_assignable_students() to authenticated;
grant execute on function public.teacher_assign_online_exam(uuid,uuid[]) to authenticated;
grant execute on function public.student_list_assigned_exams() to authenticated;
grant execute on function public.assigned_exam_start(uuid) to authenticated;
grant execute on function public.public_exam_submit(uuid,uuid) to anon,authenticated;
