-- Allow the Founder to maintain student placement and basic student profile details.
-- Sensitive identity and approval fields remain protected by the existing profile trigger.
begin;

drop policy if exists "Founder manages student profiles" on public.profiles;
create policy "Founder manages student profiles"
on public.profiles
for update
to authenticated
using (
  public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role)
)
with check (
  public.has_genzedu_role(auth.uid(), 'founder'::public.genzedu_role)
);

grant select, update on public.profiles to authenticated;

commit;
