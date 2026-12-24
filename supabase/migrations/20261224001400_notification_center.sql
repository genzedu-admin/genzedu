create table if not exists public.genzedu_notifications (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) between 1 and 120),
  body text not null check (char_length(trim(body)) between 1 and 2000),
  category text not null default 'system' check (category in ('system','learning','class','achievement')),
  target_user_id uuid references auth.users(id) on delete cascade,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists genzedu_notifications_created_at_idx
  on public.genzedu_notifications (created_at desc);
create index if not exists genzedu_notifications_target_user_idx
  on public.genzedu_notifications (target_user_id);

create table if not exists public.genzedu_notification_reads (
  notification_id uuid not null references public.genzedu_notifications(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  read_at timestamptz not null default now(),
  primary key (notification_id, user_id)
);

alter table public.genzedu_notifications enable row level security;
alter table public.genzedu_notification_reads enable row level security;

drop policy if exists "Users read global or own notifications" on public.genzedu_notifications;
create policy "Users read global or own notifications"
on public.genzedu_notifications for select to authenticated
using (target_user_id is null or target_user_id = (select auth.uid()));

drop policy if exists "Admins create notifications" on public.genzedu_notifications;
create policy "Admins create notifications"
on public.genzedu_notifications for insert to authenticated
with check (
  created_by = (select auth.uid())
  and exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid())
      and ur.role in ('founder','admin')
  )
);

drop policy if exists "Admins delete notifications" on public.genzedu_notifications;
create policy "Admins delete notifications"
on public.genzedu_notifications for delete to authenticated
using (
  exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid())
      and ur.role in ('founder','admin')
  )
);

drop policy if exists "Users read own notification receipts" on public.genzedu_notification_reads;
create policy "Users read own notification receipts"
on public.genzedu_notification_reads for select to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "Users mark own notifications read" on public.genzedu_notification_reads;
create policy "Users mark own notifications read"
on public.genzedu_notification_reads for insert to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.genzedu_notifications n
    where n.id = notification_id
      and (n.target_user_id is null or n.target_user_id = (select auth.uid()))
  )
);

drop policy if exists "Users update own notification receipts" on public.genzedu_notification_reads;
create policy "Users update own notification receipts"
on public.genzedu_notification_reads for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

drop policy if exists "Users delete own notification receipts" on public.genzedu_notification_reads;
create policy "Users delete own notification receipts"
on public.genzedu_notification_reads for delete to authenticated
using (user_id = (select auth.uid()));

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin
      alter publication supabase_realtime add table public.genzedu_notifications;
    exception when duplicate_object then
      null;
    end;
  end if;
end $$;

grant select, insert, delete on public.genzedu_notifications to authenticated;
grant select, insert, update, delete on public.genzedu_notification_reads to authenticated;
