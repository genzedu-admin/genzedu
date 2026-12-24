-- GenZ Edu Blog: member-submitted articles with administrator moderation.
create table if not exists public.genzedu_blog_posts (
 id uuid primary key default gen_random_uuid(),
 author_id uuid not null references auth.users(id) on delete cascade,
 author_name text not null default 'Thành viên GenZ Edu',
 title text not null check (char_length(title) between 1 and 180),
 body text not null check (char_length(body) between 1 and 30000),
 category text not null default 'Chia sẻ'
  check (category in ('Tản văn','Chia sẻ','Cuốn sách tôi yêu','Tri thức','Giáo dục','Sáng tạo','Cảm hứng','Khác')),
 moderation_status text not null default 'pending'
  check (moderation_status in ('pending','approved','rejected')),
 moderated_by uuid references auth.users(id),
 moderated_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists genzedu_blog_posts_created_idx on public.genzedu_blog_posts(created_at desc);
create index if not exists genzedu_blog_posts_category_idx on public.genzedu_blog_posts(category,created_at desc);
alter table public.genzedu_blog_posts enable row level security;
drop policy if exists "blog posts readable" on public.genzedu_blog_posts;
create policy "blog posts readable" on public.genzedu_blog_posts for select to anon,authenticated
 using (moderation_status='approved' or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')));
drop policy if exists "blog posts insert own pending" on public.genzedu_blog_posts;
create policy "blog posts insert own pending" on public.genzedu_blog_posts for insert to authenticated
 with check (auth.uid()=author_id and moderation_status='pending');
drop policy if exists "blog posts admin moderate" on public.genzedu_blog_posts;
create policy "blog posts admin moderate" on public.genzedu_blog_posts for update to authenticated
 using (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')))
 with check (exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')));
drop policy if exists "blog posts delete own or admin" on public.genzedu_blog_posts;
create policy "blog posts delete own or admin" on public.genzedu_blog_posts for delete to authenticated
 using (auth.uid()=author_id or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin')));
grant select on public.genzedu_blog_posts to anon,authenticated;
grant insert,delete on public.genzedu_blog_posts to authenticated;
grant update(moderation_status,moderated_by,moderated_at) on public.genzedu_blog_posts to authenticated;
