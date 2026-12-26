-- Netlaqa fi Al-Hajj (نتلاقى في الحج) — Supabase Backend Schema
-- Run this SQL inside your Supabase project's SQL Editor to enable real-time
-- group location sharing, meeting points, and campaign alerts.

create extension if not exists pgcrypto;

-- 1) Private Hajj groups (with automatic privacy expiry after Hajj)
create table if not exists public.hajj_groups (
  code text primary key,
  name text not null,
  expires_at timestamptz not null default (now() + interval '30 days'),
  created_at timestamptz not null default now()
);

-- 2) Live companion positions & status (one row per member per group)
create table if not exists public.group_members (
  group_code text not null references public.hajj_groups(code) on delete cascade,
  member_id text not null,
  name text not null,
  status_label text not null default 'في طريقي',
  lat double precision not null,
  lng double precision not null,
  battery_percent integer not null default 100 check (battery_percent between 0 and 100),
  channel text not null default 'network',
  updated_at timestamptz not null default now(),
  primary key (group_code, member_id)
);

-- 3) Shared meeting points (landmark, scheduled time, compact photo hint)
create table if not exists public.meeting_points (
  id text primary key,
  group_code text not null references public.hajj_groups(code) on delete cascade,
  title text not null,
  landmark text not null,
  scheduled_time text not null,
  photo_hint text not null default '',
  note text not null default '',
  lat double precision not null,
  lng double precision not null,
  created_by text not null,
  created_at timestamptz not null default now()
);

-- 4) Prayer reminders, campaign movement notices, quick check-ins & SOS beacons
create table if not exists public.hajj_alerts (
  id text primary key,
  group_code text not null references public.hajj_groups(code) on delete cascade,
  kind text not null check (kind in ('prayer', 'campaignMovement', 'checkIn', 'emergency')),
  title text not null,
  body text not null,
  time_label text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_group_members_code on public.group_members(group_code);
create index if not exists idx_meeting_points_code on public.meeting_points(group_code, created_at desc);
create index if not exists idx_hajj_alerts_code on public.hajj_alerts(group_code, created_at desc);

-- Enable Row Level Security (RLS)
alter table public.hajj_groups enable row level security;
alter table public.group_members enable row level security;
alter table public.meeting_points enable row level security;
alter table public.hajj_alerts enable row level security;

-- Starter MVP policies (scope to non-expired groups; tighten with Supabase Auth
-- or signed group tokens before large public production launches).
create policy "Active groups are readable"
  on public.hajj_groups for select
  using (expires_at > now());

create policy "Anyone can create an active group"
  on public.hajj_groups for insert
  with check (expires_at > now());

create policy "Group members read/upsert"
  on public.group_members for all
  using (exists (select 1 from public.hajj_groups g where g.code = group_code and g.expires_at > now()))
  with check (exists (select 1 from public.hajj_groups g where g.code = group_code and g.expires_at > now()));

create policy "Meeting points read/write"
  on public.meeting_points for all
  using (exists (select 1 from public.hajj_groups g where g.code = group_code and g.expires_at > now()))
  with check (exists (select 1 from public.hajj_groups g where g.code = group_code and g.expires_at > now()));

create policy "Hajj alerts read/write"
  on public.hajj_alerts for all
  using (exists (select 1 from public.hajj_groups g where g.code = group_code and g.expires_at > now()))
  with check (exists (select 1 from public.hajj_groups g where g.code = group_code and g.expires_at > now()));

-- Enable Supabase Realtime broadcasting for live companion updates
alter publication supabase_realtime add table public.group_members;
alter publication supabase_realtime add table public.meeting_points;
alter publication supabase_realtime add table public.hajj_alerts;
