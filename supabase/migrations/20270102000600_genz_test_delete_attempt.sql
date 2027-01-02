-- GenZ Test: allow authorized teachers/founders to delete an individual attempt.
-- Answers are removed by FK cascade; assigned learners are reset so they can retry.
create or replace function public.teacher_delete_online_attempt(p_attempt_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_attempt public.public_exam_attempts;
begin
 if v_uid is null or not public.genztest_is_staff() then raise exception 'Bạn không có quyền xóa bài làm.'; end if;
 select a.* into v_attempt
 from public.public_exam_attempts a join public.genztest_exams e on e.id=a.exam_id
 where a.id=p_attempt_id and (e.owner_id=v_uid or public.genztest_is_admin())
 for update of a;
 if not found then raise exception 'Không tìm thấy bài làm hoặc bạn không có quyền quản lý bài làm này.'; end if;
 if v_attempt.assignment_id is not null then
  update public.genztest_exam_assignments set status='assigned',attempt_id=null
  where id=v_attempt.assignment_id and student_id=v_attempt.student_id and attempt_id=v_attempt.id;
 end if;
 delete from public.public_exam_attempts where id=v_attempt.id;
 return jsonb_build_object('deleted',true,'assignment_reset',v_attempt.assignment_id is not null);
end;
$$;
revoke all on function public.teacher_delete_online_attempt(uuid) from public;
grant execute on function public.teacher_delete_online_attempt(uuid) to authenticated;
drop policy if exists genztest_staff_delete_answer_files on storage.objects;
create policy genztest_staff_delete_answer_files on storage.objects for delete to authenticated
using (bucket_id='genz-test-answers' and public.genztest_can_read_attempt_file(name));
