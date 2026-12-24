-- GenZ Edu Learning Library: Drive links with public/community/private visibility.
create table if not exists public.genzedu_learning_resources (
 id uuid primary key default gen_random_uuid(),
 title text not null check (char_length(title) between 1 and 180),
 category text,
 subject text,
 grade text,
 description text,
 drive_url text not null check (drive_url ~* '^https://'),
 cover_url text check (cover_url is null or cover_url ~* '^https://'),
 visibility text not null default 'public'
   check (visibility in ('public','community','private')),
 created_by uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);

create index if not exists genzedu_learning_resources_created_idx
 on public.genzedu_learning_resources(created_at desc);
create index if not exists genzedu_learning_resources_category_idx
 on public.genzedu_learning_resources(category, created_at desc);
create index if not exists genzedu_learning_resources_visibility_idx
 on public.genzedu_learning_resources(visibility, created_at desc);

alter table public.genzedu_learning_resources enable row level security;

drop policy if exists "learning resources visible by sharing scope" on public.genzedu_learning_resources;
create policy "learning resources visible by sharing scope"
 on public.genzedu_learning_resources
 for select to anon, authenticated
 using (
   visibility = 'public'
   or (
     auth.uid() is not null and (
       visibility = 'community'
       or created_by = auth.uid()
       or exists (
         select 1 from public.user_roles r
         where r.user_id = auth.uid() and r.role in ('founder','admin')
       )
     )
   )
 );

drop policy if exists "teachers and admins insert learning resources" on public.genzedu_learning_resources;
create policy "teachers and admins insert learning resources"
 on public.genzedu_learning_resources
 for insert to authenticated
 with check (
   created_by = auth.uid()
   and exists (
     select 1 from public.user_roles r
     where r.user_id = auth.uid() and r.role in ('teacher','founder','admin')
   )
 );

drop policy if exists "owners or admins update learning resources" on public.genzedu_learning_resources;
create policy "owners or admins update learning resources"
 on public.genzedu_learning_resources
 for update to authenticated
 using (
   created_by = auth.uid()
   or exists (
     select 1 from public.user_roles r
     where r.user_id = auth.uid() and r.role in ('founder','admin')
   )
 )
 with check (
   (created_by = auth.uid() and exists (
     select 1 from public.user_roles r
     where r.user_id = auth.uid() and r.role in ('teacher','founder','admin')
   ))
   or exists (
     select 1 from public.user_roles r
     where r.user_id = auth.uid() and r.role in ('founder','admin')
   )
 );

drop policy if exists "owners or admins delete learning resources" on public.genzedu_learning_resources;
create policy "owners or admins delete learning resources"
 on public.genzedu_learning_resources
 for delete to authenticated
 using (
   created_by = auth.uid()
   or exists (
     select 1 from public.user_roles r
     where r.user_id = auth.uid() and r.role in ('founder','admin')
   )
 );

grant select on public.genzedu_learning_resources to anon, authenticated;
grant insert, update, delete on public.genzedu_learning_resources to authenticated;
