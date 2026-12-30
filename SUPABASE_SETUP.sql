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

-- Aggregate opt-in usage metrics. No nickname, email, or study state is stored here.
create table if not exists public.app_usage_devices (
  app_id text not null check (app_id = 'nihongo-study'),
  device_id uuid not null,
  first_seen timestamptz not null default now(),
  last_seen timestamptz not null default now(),
  primary key (app_id, device_id)
);

create table if not exists public.app_usage_daily (
  app_id text not null check (app_id = 'nihongo-study'),
  device_id uuid not null,
  active_date date not null default current_date,
  primary key (app_id, device_id, active_date)
);

alter table public.app_usage_devices enable row level security;
alter table public.app_usage_daily enable row level security;
revoke all on public.app_usage_devices from anon, authenticated;
revoke all on public.app_usage_daily from anon, authenticated;

create or replace function public.record_nihongo_visit(p_device_id uuid)
returns void
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  if p_device_id is null then
    raise exception 'A device id is required';
  end if;

  insert into public.app_usage_devices (app_id, device_id)
  values ('nihongo-study', p_device_id)
  on conflict (app_id, device_id)
  do update set last_seen = now();

  insert into public.app_usage_daily (app_id, device_id, active_date)
  values ('nihongo-study', p_device_id, current_date)
  on conflict do nothing;

  delete from public.app_usage_daily
  where app_id = 'nihongo-study'
    and active_date < current_date - 29;
  delete from public.app_usage_devices
  where app_id = 'nihongo-study'
    and last_seen < now() - interval '180 days';
end;
$$;

create or replace function public.forget_nihongo_device(p_device_id uuid)
returns void
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  delete from public.app_usage_daily
  where app_id = 'nihongo-study' and device_id = p_device_id;
  delete from public.app_usage_devices
  where app_id = 'nihongo-study' and device_id = p_device_id;
end;
$$;

create or replace function public.get_nihongo_usage_summary()
returns jsonb
language sql
security definer
set search_path = pg_catalog, public
as $$
  select jsonb_build_object(
    'totalDevices', (select count(*) from public.app_usage_devices where app_id = 'nihongo-study' and last_seen >= now() - interval '180 days'),
    'active7d', (select count(*) from public.app_usage_devices where app_id = 'nihongo-study' and last_seen >= now() - interval '7 days'),
    'trend', (
      select coalesce(
        jsonb_agg(jsonb_build_object('date', daily.day::date, 'count', daily.visitors) order by daily.day),
        '[]'::jsonb
      )
      from (
        select days.day, count(usage.device_id)::integer as visitors
        from generate_series(current_date - 29, current_date, interval '1 day') as days(day)
        left join public.app_usage_daily as usage
          on usage.app_id = 'nihongo-study' and usage.active_date = days.day::date
        group by days.day
      ) as daily
    )
  );
$$;

revoke all on function public.record_nihongo_visit(uuid) from public;
revoke all on function public.forget_nihongo_device(uuid) from public;
revoke all on function public.get_nihongo_usage_summary() from public;
grant execute on function public.record_nihongo_visit(uuid) to anon, authenticated;
grant execute on function public.forget_nihongo_device(uuid) to anon, authenticated;
grant execute on function public.get_nihongo_usage_summary() to anon, authenticated;
