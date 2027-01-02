create or replace function public.teacher_list_online_exams()
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_result jsonb;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Không có quyền xem danh sách đề.'; end if;
 select coalesce(jsonb_agg(jsonb_build_object('id',e.id,'title',e.title,'subject',e.subject,'grade',e.grade,'duration_minutes',e.duration_minutes,'code',e.access_code,'created_at',e.created_at,'attempt_count',(select count(*) from public_exam_attempts a where a.exam_id=e.id),'questions',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'type',q.question_type,'prompt',q.prompt,'options',q.options,'points',q.points,'answer_key',q.answer_key,'allow_image',coalesce((q.prompt->>'allow_image')::boolean,false),'allow_text',coalesce((q.prompt->>'allow_text')::boolean,true)) order by q.position) from genztest_questions q where q.exam_id=e.id and q.is_active),'[]'::jsonb)) order by e.created_at desc),'[]'::jsonb)
 into v_result from genztest_exams e where e.deleted_at is null and (e.owner_id=v_uid or public.genztest_is_admin());
 return v_result;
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
  'questions',coalesce((select jsonb_agg(s.q || jsonb_build_object('answer',a.answer,'points_awarded',a.points_awarded) order by s.ord)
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
 update public.public_exam_attempts a
 set questions_snapshot=(select coalesce(jsonb_agg(case when (x.q->>'id')::uuid=p_question_id then jsonb_set(x.q,'{points}',to_jsonb(p_points),true) else x.q end order by x.ord),'[]'::jsonb) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) with ordinality x(q,ord))
 where a.exam_id=v_exam_id and a.questions_snapshot is not null;
 update public.public_exam_attempts a set
  max_auto_score=coalesce((select sum((q->>'points')::numeric) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) q where q->>'type' in ('single_choice','multiple_choice')),0),
  max_manual_score=coalesce((select sum((q->>'points')::numeric) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) q where q->>'type' in ('essay','short_answer')),0),
  auto_score=coalesce((select sum((q->>'points')::numeric) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) q join public.public_exam_answers ans on ans.attempt_id=a.id and ans.question_id=(q->>'id')::uuid where q->>'type' in ('single_choice','multiple_choice') and q->'answer_key' is not null and ans.answer=q->'answer_key'),0),
  manual_score=coalesce((select sum(ans.points_awarded) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) q join public.public_exam_answers ans on ans.attempt_id=a.id and ans.question_id=(q->>'id')::uuid where q->>'type' in ('essay','short_answer') and ans.points_awarded is not null),0),
  total_score=case when not exists(select 1 from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) q where q->>'type' in ('essay','short_answer') and not exists(select 1 from public.public_exam_answers ans where ans.attempt_id=a.id and ans.question_id=(q->>'id')::uuid and ans.points_awarded is not null)) then
    coalesce((select sum((q->>'points')::numeric) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) q join public.public_exam_answers ans on ans.attempt_id=a.id and ans.question_id=(q->>'id')::uuid where q->>'type' in ('single_choice','multiple_choice') and q->'answer_key' is not null and ans.answer=q->'answer_key'),0)
    + coalesce((select sum(ans.points_awarded) from jsonb_array_elements(coalesce(a.questions_snapshot,'[]'::jsonb)) q join public.public_exam_answers ans on ans.attempt_id=a.id and ans.question_id=(q->>'id')::uuid where q->>'type' in ('essay','short_answer') and ans.points_awarded is not null),0)
   else null end
 where a.exam_id=v_exam_id and a.status in ('submitted','auto_submitted');
 return true;
end $$;
revoke all on function public.teacher_update_question_points(uuid,numeric) from public;
grant execute on function public.teacher_update_question_points(uuid,numeric) to authenticated;