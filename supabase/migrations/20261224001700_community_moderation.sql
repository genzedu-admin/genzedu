-- Community moderation: all new posts and comments require approval.
alter table public.genzedu_community_posts
 add column if not exists moderation_status text not null default 'pending'
 check (moderation_status in ('pending','approved','rejected')),
 add column if not exists moderated_by uuid references auth.users(id),
 add column if not exists moderated_at timestamptz;
alter table public.genzedu_community_comments
 add column if not exists moderation_status text not null default 'pending'
 check (moderation_status in ('pending','approved','rejected')),
 add column if not exists moderated_by uuid references auth.users(id),
 add column if not exists moderated_at timestamptz;

-- Previously published content remains visible; future submissions default to pending.
update public.genzedu_community_posts set moderation_status='approved' where moderation_status='pending' and created_at < now();
update public.genzedu_community_comments set moderation_status='approved' where moderation_status='pending' and created_at < now();

drop policy if exists "community posts readable" on public.genzedu_community_posts;
create policy "community posts readable" on public.genzedu_community_posts for select to anon,authenticated
 using (moderation_status='approved' or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')));
drop policy if exists "community posts insert own" on public.genzedu_community_posts;
create policy "community posts insert own" on public.genzedu_community_posts for insert to authenticated
 with check (auth.uid()=author_id and moderation_status='pending');
drop policy if exists "community posts update own" on public.genzedu_community_posts;
drop policy if exists "community posts admin moderate" on public.genzedu_community_posts;
create policy "community posts admin moderate" on public.genzedu_community_posts for update to authenticated
 using (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')))
 with check (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')));

drop policy if exists "community comments readable" on public.genzedu_community_comments;
create policy "community comments readable" on public.genzedu_community_comments for select to anon,authenticated
 using (moderation_status='approved' or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')));
drop policy if exists "community comments insert own" on public.genzedu_community_comments;
create policy "community comments insert own" on public.genzedu_community_comments for insert to authenticated
 with check (auth.uid()=author_id and moderation_status='pending');
drop policy if exists "community comments admin moderate" on public.genzedu_community_comments;
create policy "community comments admin moderate" on public.genzedu_community_comments for update to authenticated
 using (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')))
 with check (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')));

grant update(moderation_status,moderated_by,moderated_at) on public.genzedu_community_posts to authenticated;
grant update(moderation_status,moderated_by,moderated_at) on public.genzedu_community_comments to authenticated;
do $$ begin alter publication supabase_realtime add table public.genzedu_community_comments; exception when duplicate_object then null; when undefined_object then null; end $$;
