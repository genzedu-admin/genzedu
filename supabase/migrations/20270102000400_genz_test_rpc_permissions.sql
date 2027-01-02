-- Tighten the staff-check helper: guests use only the public exam RPCs.
-- Storage upload validation remains executable by anon because the storage INSERT policy calls it.
revoke all on function public.genztest_is_staff() from public;
revoke execute on function public.genztest_is_staff() from anon;
grant execute on function public.genztest_is_staff() to authenticated;
