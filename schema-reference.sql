-- Wallie: private cloud storage
-- In Supabase, open SQL Editor, paste this file, and click Run.

create table if not exists public.finance_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{"transactions":[],"pockets":[],"transfers":[],"budgets":[],"openingBalance":0}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.finance_data enable row level security;

-- Safe to re-run: remove these policies before recreating them.
drop policy if exists "Users can read their own finance data" on public.finance_data;
drop policy if exists "Users can insert their own finance data" on public.finance_data;
drop policy if exists "Users can update their own finance data" on public.finance_data;

create policy "Users can read their own finance data"
on public.finance_data for select
to authenticated
using (auth.uid() = user_id);

create policy "Users can insert their own finance data"
on public.finance_data for insert
to authenticated
with check (auth.uid() = user_id);

create policy "Users can update their own finance data"
on public.finance_data for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- No public/anonymous access is granted. Each signed-in user can access only their own row.
