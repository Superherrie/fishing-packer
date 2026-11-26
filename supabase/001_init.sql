-- Fishing Trip Packer. Shared Supabase project; every table is prefixed fish_.
-- Re-runnable.

create table if not exists fish_members (
  user_id uuid primary key references auth.users on delete cascade,
  display_name text not null,
  role text not null default 'owner'
);
alter table fish_members enable row level security;
create or replace function fish_is_member() returns boolean language sql stable security definer set search_path = public as
$$ select exists(select 1 from fish_members where user_id = auth.uid()) $$;
drop policy if exists fish_members_self on fish_members;
create policy fish_members_self on fish_members for select using (user_id = auth.uid());
insert into fish_members (user_id, display_name, role)
  select user_id, display_name, 'owner' from pf_members where role = 'owner' on conflict do nothing;

-- master list: one row, categories as JSON [{name, items:[{id,name}]}]
create table if not exists fish_master (
  id int primary key default 1 check (id = 1),
  categories jsonb not null default '[]'::jsonb,
  updated_at timestamptz default now()
);
alter table fish_master enable row level security;
drop policy if exists fish_master_rw on fish_master;
create policy fish_master_rw on fish_master for all using (fish_is_member()) with check (fish_is_member());

-- trips: one row per trip; items as JSON [{id,cat,name,packed}]
create table if not exists fish_trips (
  id text primary key,
  name text not null,
  place text,
  start_date date,
  end_date date,
  notes text default '',
  items jsonb not null default '[]'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table fish_trips enable row level security;
drop policy if exists fish_trips_rw on fish_trips;
create policy fish_trips_rw on fish_trips for all using (fish_is_member()) with check (fish_is_member());
