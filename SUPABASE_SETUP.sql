create table if not exists public.user_study_state (
  user_id uuid primary key references auth.users (id) on delete cascade,
  state jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_study_state enable row level security;
grant select, insert, update on public.user_study_state to authenticated;

drop policy if exists "Users can read their own study state" on public.user_study_state;
create policy "Users can read their own study state"
  on public.user_study_state for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can insert their own study state" on public.user_study_state;
create policy "Users can insert their own study state"
  on public.user_study_state for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own study state" on public.user_study_state;
create policy "Users can update their own study state"
  on public.user_study_state for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
