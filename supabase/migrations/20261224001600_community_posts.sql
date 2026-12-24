-- GenZ Edu: Community posts, comments and likes
create table if not exists public.genzedu_community_posts (
 id uuid primary key default gen_random_uuid(),
 author_id uuid not null references auth.users(id) on delete cascade,
 author_name text not null default 'Thành viên GenZ Edu',
 title text,
 body text not null check (char_length(body) between 1 and 10000),
 category text not null default 'Chia sẻ',
 image_url text,
 created_at timestamptz not null default now()
);
create table if not exists public.genzedu_community_comments (
 id uuid primary key default gen_random_uuid(),
 post_id uuid not null references public.genzedu_community_posts(id) on delete cascade,
 author_id uuid not null references auth.users(id) on delete cascade,
 body text not null check (char_length(body) between 1 and 1500),
 created_at timestamptz not null default now()
);
create table if not exists public.genzedu_community_likes (
 post_id uuid not null references public.genzedu_community_posts(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(),
 primary key(post_id,user_id)
);
create index if not exists genzedu_community_posts_created_idx on public.genzedu_community_posts(created_at desc);
create index if not exists genzedu_community_comments_post_idx on public.genzedu_community_comments(post_id,created_at);
alter table public.genzedu_community_posts enable row level security;
alter table public.genzedu_community_comments enable row level security;
alter table public.genzedu_community_likes enable row level security;
drop policy if exists "community posts readable" on public.genzedu_community_posts;
create policy "community posts readable" on public.genzedu_community_posts for select to anon, authenticated using (true);
drop policy if exists "community posts insert own" on public.genzedu_community_posts;
create policy "community posts insert own" on public.genzedu_community_posts for insert to authenticated with check (auth.uid()=author_id);
drop policy if exists "community posts update own" on public.genzedu_community_posts;
create policy "community posts update own" on public.genzedu_community_posts for update to authenticated using (auth.uid()=author_id) with check (auth.uid()=author_id);
drop policy if exists "community posts delete own or admin" on public.genzedu_community_posts;
create policy "community posts delete own or admin" on public.genzedu_community_posts for delete to authenticated using (
 auth.uid()=author_id or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin'))
);
drop policy if exists "community comments readable" on public.genzedu_community_comments;
create policy "community comments readable" on public.genzedu_community_comments for select to anon, authenticated using (true);
drop policy if exists "community comments insert own" on public.genzedu_community_comments;
create policy "community comments insert own" on public.genzedu_community_comments for insert to authenticated with check (auth.uid()=author_id);
drop policy if exists "community comments delete own or admin" on public.genzedu_community_comments;
create policy "community comments delete own or admin" on public.genzedu_community_comments for delete to authenticated using (
 auth.uid()=author_id or exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('founder','admin'))
);
drop policy if exists "community likes readable" on public.genzedu_community_likes;
create policy "community likes readable" on public.genzedu_community_likes for select to anon, authenticated using (true);
drop policy if exists "community likes insert own" on public.genzedu_community_likes;
create policy "community likes insert own" on public.genzedu_community_likes for insert to authenticated with check (auth.uid()=user_id);
drop policy if exists "community likes delete own" on public.genzedu_community_likes;
create policy "community likes delete own" on public.genzedu_community_likes for delete to authenticated using (auth.uid()=user_id);
grant select on public.genzedu_community_posts,public.genzedu_community_comments,public.genzedu_community_likes to anon,authenticated;
grant insert,update,delete on public.genzedu_community_posts to authenticated;
grant insert,delete on public.genzedu_community_comments to authenticated;
grant insert,delete on public.genzedu_community_likes to authenticated;
do $$ begin alter publication supabase_realtime add table public.genzedu_community_posts; exception when duplicate_object then null; when undefined_object then null; end $$;
