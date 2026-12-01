-- Run this SQL inside Supabase SQL Editor

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  invite_code text unique not null default ('TSB-' || upper(substr(md5(random()::text), 1, 6))),
  is_anonymous boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.friendships (
  user_id uuid not null references public.profiles(id) on delete cascade,
  friend_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, friend_id),
  check (user_id <> friend_id)
);

create table if not exists public.tasbih_logs (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  dhikr_id text not null,
  count int not null check (count > 0),
  created_at timestamptz not null default now()
);

create index if not exists idx_tasbih_logs_created_at on public.tasbih_logs (created_at desc);
create index if not exists idx_tasbih_logs_user_date on public.tasbih_logs (user_id, created_at);

alter table public.profiles enable row level security;
alter table public.friendships enable row level security;
alter table public.tasbih_logs enable row level security;

create policy "Profiles are readable by authenticated users"
  on public.profiles for select to authenticated using (true);

create policy "Users manage own profile"
  on public.profiles for all to authenticated using (auth.uid() = id);

create policy "Users manage own friendships"
  on public.friendships for all to authenticated using (auth.uid() = user_id);

create policy "Users insert own tasbih logs"
  on public.tasbih_logs for insert to authenticated with check (auth.uid() = user_id);

create policy "Authenticated users read tasbih logs for leaderboard"
  on public.tasbih_logs for select to authenticated using (true);

-- Add friend by invite code
create or replace function public.add_friend_by_code(code text)
returns void language plpgsql security definer as $$
declare
  target_id uuid;
begin
  select id into target_id from public.profiles where invite_code = upper(code);
  if target_id is null then
    raise exception 'Invite code not found';
  end if;
  insert into public.friendships (user_id, friend_id)
  values (auth.uid(), target_id), (target_id, auth.uid())
  on conflict do nothing;
end;
$$;

-- Helper leaderboard query generator
create or replace function public.get_daily_leaderboard(only_friends boolean default true)
returns table (user_id uuid, display_name text, is_anonymous boolean, total_count bigint)
language sql stable security definer as $$
  select p.id, p.display_name, p.is_anonymous, coalesce(sum(l.count), 0) as total_count
  from public.profiles p
  left join public.tasbih_logs l
    on l.user_id = p.id and l.created_at >= date_trunc('day', now())
  where (not only_friends)
     or p.id = auth.uid()
     or exists (select 1 from public.friendships f where f.user_id = auth.uid() and f.friend_id = p.id)
  group by p.id
  order by total_count desc
  limit 50;
$$;

create or replace function public.get_weekly_leaderboard(only_friends boolean default true)
returns table (user_id uuid, display_name text, is_anonymous boolean, total_count bigint)
language sql stable security definer as $$
  select p.id, p.display_name, p.is_anonymous, coalesce(sum(l.count), 0) as total_count
  from public.profiles p
  left join public.tasbih_logs l
    on l.user_id = p.id and l.created_at >= date_trunc('week', now())
  where (not only_friends)
     or p.id = auth.uid()
     or exists (select 1 from public.friendships f where f.user_id = auth.uid() and f.friend_id = p.id)
  group by p.id
  order by total_count desc
  limit 50;
$$;

create or replace function public.get_monthly_leaderboard(only_friends boolean default true)
returns table (user_id uuid, display_name text, is_anonymous boolean, total_count bigint)
language sql stable security definer as $$
  select p.id, p.display_name, p.is_anonymous, coalesce(sum(l.count), 0) as total_count
  from public.profiles p
  left join public.tasbih_logs l
    on l.user_id = p.id and l.created_at >= date_trunc('month', now())
  where (not only_friends)
     or p.id = auth.uid()
     or exists (select 1 from public.friendships f where f.user_id = auth.uid() and f.friend_id = p.id)
  group by p.id
  order by total_count desc
  limit 50;
$$;
