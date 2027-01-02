-- Associate public QR/link exam attempts with the authenticated GenZ Edu learner.
-- The server, not the browser, resolves the learner name from profiles.
create or replace function public.public_exam_start(p_code text,p_student_name text)
returns jsonb
language plpgsql
security definer
set search_path=public
as $$
declare
 v_exam public.genztest_exams;
 v_attempt public.public_exam_attempts;
 v_questions jsonb;
 v_snapshot jsonb;
 v_uid uuid:=auth.uid();
 v_student_id uuid:=null;
 v_student_name text:=trim(coalesce(p_student_name,''));
begin
 select * into v_exam
 from public.genztest_exams
 where access_code=upper(trim(p_code))
   and public_access
   and status='live'
   and deleted_at is null;
 if not found then
  raise exception 'Mã đề không hợp lệ hoặc đề chưa mở.';
 end if;

 if v_uid is not null then
  select p.id,trim(coalesce(p.display_name,p.full_name,''))
    into v_student_id,v_student_name
  from public.profiles p
  where p.id=v_uid
    and p.account_type='learner'
    and p.approval_status='approved';
  if not found then
   v_student_id:=null;
   v_student_name:=trim(coalesce(p_student_name,''));
  end if;
 end if;

 if length(v_student_name) not between 2 and 120 then
  raise exception 'Vui lòng đăng nhập tài khoản học sinh GenZ Edu hoặc nhập họ tên hợp lệ.';
 end if;

 select coalesce(jsonb_agg(jsonb_build_object(
   'id',q.id,'type',q.question_type,'prompt',q.prompt,
   'options',q.options,'points',q.points,'answer_key',q.answer_key
 ) order by q.position),'[]'::jsonb)
 into v_snapshot
 from public.genztest_questions q
 where q.exam_id=v_exam.id and q.is_active;

 select coalesce(jsonb_agg(jsonb_build_object(
   'id',q.id,'type',q.question_type,'prompt',q.prompt,
   'options',q.options,'points',q.points
 ) order by q.position),'[]'::jsonb)
 into v_questions
 from public.genztest_questions q
 where q.exam_id=v_exam.id and q.is_active;

 insert into public.public_exam_attempts(
   exam_id,student_name,deadline_at,questions_snapshot,student_id
 )
 values(
   v_exam.id,v_student_name,
   now()+make_interval(mins=>v_exam.duration_minutes),
   v_snapshot,v_student_id
 )
 returning * into v_attempt;

 return jsonb_build_object(
  'attempt_id',v_attempt.id,'token',v_attempt.access_token,
  'title',v_exam.title,'subject',v_exam.subject,'grade',v_exam.grade,
  'duration_minutes',v_exam.duration_minutes,
  'started_at',v_attempt.started_at,'deadline_at',v_attempt.deadline_at,
  'questions',v_questions,'student_name',v_attempt.student_name,
  'student_id',v_attempt.student_id
 );
end $$;

revoke all on function public.public_exam_start(text,text) from public;
grant execute on function public.public_exam_start(text,text) to anon,authenticated;
