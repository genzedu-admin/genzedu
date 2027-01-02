create or replace function public.teacher_create_online_exam(p_title text,p_subject text,p_grade integer,p_duration integer,p_questions jsonb)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_exam public.genztest_exams; v_code text; v_q jsonb; v_pos int:=0;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Bạn không có quyền tạo đề kiểm tra.'; end if;
 if length(trim(coalesce(p_title,'')))<3 or p_grade not between 1 and 12 or p_duration not between 1 and 300 then raise exception 'Thông tin đề kiểm tra không hợp lệ.'; end if;
 if jsonb_typeof(p_questions)<>'array' or jsonb_array_length(p_questions)=0 then raise exception 'Đề phải có ít nhất một câu hỏi.'; end if;
 loop v_code:=upper(substr(replace(gen_random_uuid()::text,'-',''),1,8)); exit when not exists(select 1 from public.genztest_exams where access_code=v_code); end loop;
 insert into public.genztest_exams(owner_id,title,subject,grade,duration_minutes,status,access_code,public_access)
 values(v_uid,trim(p_title),trim(p_subject),p_grade,p_duration,'live',v_code,true) returning * into v_exam;
 for v_q in select value from jsonb_array_elements(p_questions) loop
  v_pos:=v_pos+1;
  if coalesce(v_q->>'type','') not in ('single_choice','multiple_choice','short_answer','essay') then raise exception 'Loại câu hỏi ở vị trí % không hợp lệ.',v_pos; end if;
  insert into public.genztest_questions(exam_id,position,question_type,prompt,options,points,answer_key)
  values(v_exam.id,v_pos,v_q->>'type',jsonb_build_object('text',coalesce(v_q->>'prompt',''),'passage',coalesce(v_q->>'passage',''),'allow_image',coalesce((v_q->>'allow_image')::boolean,false),'allow_text',coalesce((v_q->>'allow_text')::boolean,true)),
   case when jsonb_typeof(v_q->'options')='array' then v_q->'options' else null end,greatest(0,coalesce((v_q->>'points')::numeric,1)),case when v_q ? 'answer_key' then v_q->'answer_key' else null end);
 end loop;
 return jsonb_build_object('id',v_exam.id,'code',v_code,'title',v_exam.title,'question_count',v_pos);
end $$;
revoke all on function public.teacher_create_online_exam(text,text,integer,integer,jsonb) from public;
grant execute on function public.teacher_create_online_exam(text,text,integer,integer,jsonb) to authenticated;