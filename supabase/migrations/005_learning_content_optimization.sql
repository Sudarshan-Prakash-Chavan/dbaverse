-- DBAverse
-- Migration 005: normalized learning content and performance optimization.
-- Safe additive migration: preserves existing tables and records.

begin;

-- ============================================================
-- 1. CONNECT LEARNING PATHS TO THEIR TECHNOLOGY
-- ============================================================
-- A learning path can belong to:
--   - A database system
--   - A cloud provider
--   - An individual cloud service
--   - An on-premises learning category
--
-- Provider information is stored once in cloud_providers.
-- Service information is stored once in cloud_services.
-- Lessons reference modules, and modules reference paths.

create table if not exists public.learning_path_targets (
  id uuid primary key default gen_random_uuid(),

  path_id uuid not null
    references public.learning_paths(id)
    on delete cascade,

  target_type text not null
    check (
      target_type in (
        'database',
        'cloud_provider',
        'cloud_service',
        'onprem'
      )
    ),

  database_system_id uuid
    references public.database_systems(id)
    on delete cascade,

  provider_code text
    references public.cloud_providers(code)
    on delete cascade,

  cloud_service_id uuid
    references public.cloud_services(id)
    on delete cascade,

  onprem_code text,

  created_at timestamptz not null default now(),

  constraint learning_path_targets_one_target check (
    (
      target_type = 'database'
      and database_system_id is not null
      and provider_code is null
      and cloud_service_id is null
      and onprem_code is null
    )
    or
    (
      target_type = 'cloud_provider'
      and database_system_id is null
      and provider_code is not null
      and cloud_service_id is null
      and onprem_code is null
    )
    or
    (
      target_type = 'cloud_service'
      and database_system_id is null
      and provider_code is null
      and cloud_service_id is not null
      and onprem_code is null
    )
    or
    (
      target_type = 'onprem'
      and database_system_id is null
      and provider_code is null
      and cloud_service_id is null
      and onprem_code is not null
    )
  )
);

-- Prevent duplicate associations.

create unique index if not exists
  learning_path_targets_database_uidx
on public.learning_path_targets(path_id, database_system_id)
where database_system_id is not null;

create unique index if not exists
  learning_path_targets_provider_uidx
on public.learning_path_targets(path_id, provider_code)
where provider_code is not null;

create unique index if not exists
  learning_path_targets_service_uidx
on public.learning_path_targets(path_id, cloud_service_id)
where cloud_service_id is not null;

create unique index if not exists
  learning_path_targets_onprem_uidx
on public.learning_path_targets(path_id, onprem_code)
where onprem_code is not null;


-- ============================================================
-- 2. PAGINATION AND CONTENT LOOKUP INDEXES
-- ============================================================
-- These indexes support loading one section at a time.
-- Stable ordering uses sort_order followed by id.

create index if not exists
  learning_paths_published_order_idx
on public.learning_paths(sort_order, id)
where is_published = true;

create index if not exists
  learning_modules_path_order_idx
on public.learning_modules(path_id, sort_order, id);

create index if not exists
  lessons_published_module_order_idx
on public.lessons(module_id, sort_order, id)
where is_published = true;

create index if not exists
  cloud_services_published_provider_order_idx
on public.cloud_services(provider_code, sort_order, id)
where is_published = true;

create index if not exists
  cloud_service_components_service_order_idx
on public.cloud_service_components(service_id, position, id);

create index if not exists
  learning_path_targets_path_idx
on public.learning_path_targets(path_id);

create index if not exists
  learning_path_targets_database_idx
on public.learning_path_targets(database_system_id)
where database_system_id is not null;

create index if not exists
  learning_path_targets_provider_idx
on public.learning_path_targets(provider_code)
where provider_code is not null;

create index if not exists
  learning_path_targets_service_idx
on public.learning_path_targets(cloud_service_id)
where cloud_service_id is not null;


-- ============================================================
-- 3. SECURITY FOR LEARNING PATH TARGETS
-- ============================================================

alter table public.learning_path_targets
enable row level security;

drop policy if exists
  "Published learning path targets are readable"
on public.learning_path_targets;

create policy
  "Published learning path targets are readable"
on public.learning_path_targets
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.learning_paths lp
    where lp.id = learning_path_targets.path_id
      and lp.is_published = true
  )
);

drop policy if exists
  "Content staff manage learning path targets"
on public.learning_path_targets;

create policy
  "Content staff manage learning path targets"
on public.learning_path_targets
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

grant select
on public.learning_path_targets
to anon, authenticated;

grant insert, update, delete
on public.learning_path_targets
to authenticated;

commit;

-- ============================================================
-- 4. OPTIMIZE LEARNING PROGRESS WRITES
-- ============================================================
-- Existing progress records are retained.
--
-- Save an update when:
--   - Progress increases by at least 5 percentage points.
--   - Last position advances by at least 120 units.
--   - The lesson is completed.
--
-- New progress records are always inserted.
-- Completed lessons are never downgraded.
-- Small repeated updates are skipped.

create or replace function public.save_lesson_progress(
  p_lesson_id uuid,
  p_progress_percent integer,
  p_last_position integer default 0,
  p_completed boolean default false
)
returns public.user_learning_progress
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_row public.user_learning_progress;
  v_completed boolean;
begin
  v_user_id := auth.uid();

  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if p_lesson_id is null then
    raise exception 'Lesson ID is required';
  end if;

  if p_progress_percent is null
     or p_progress_percent < 0
     or p_progress_percent > 100 then
    raise exception 'Progress must be between 0 and 100';
  end if;

  if p_last_position is null or p_last_position < 0 then
    raise exception 'Position cannot be negative';
  end if;

  v_completed := coalesce(p_completed, false)
                 or p_progress_percent = 100;

  -- Only allow progress on published lessons
  -- belonging to published learning paths.

  if not exists (
    select 1
    from public.lessons l
    join public.learning_modules lm
      on lm.id = l.module_id
    join public.learning_paths lp
      on lp.id = lm.path_id
    where l.id = p_lesson_id
      and l.is_published = true
      and lp.is_published = true
  ) then
    raise exception 'Lesson is unavailable';
  end if;

  -- Insert new progress or update only meaningful changes.

  insert into public.user_learning_progress (
    user_id,
    lesson_id,
    status,
    progress_percent,
    last_position,
    started_at,
    completed_at,
    updated_at
  )
  values (
    v_user_id,
    p_lesson_id,
    case
      when v_completed then 'completed'
      else 'started'
    end,
    case
      when v_completed then 100
      else p_progress_percent
    end,
    p_last_position,
    now(),
    case
      when v_completed then now()
      else null
    end,
    now()
  )

  on conflict (user_id, lesson_id)
  do update set

    status = case
      when user_learning_progress.status = 'completed'
        then 'completed'
      when v_completed
        then 'completed'
      else 'started'
    end,

    progress_percent = greatest(
      user_learning_progress.progress_percent,
      excluded.progress_percent
    ),

    last_position = greatest(
      user_learning_progress.last_position,
      excluded.last_position
    ),

    completed_at = case
      when user_learning_progress.completed_at is not null
        then user_learning_progress.completed_at
      when v_completed
        then now()
      else null
    end,

    updated_at = now()

  where
    user_learning_progress.status <> 'completed'
    and (
      v_completed
      or excluded.progress_percent >=
         user_learning_progress.progress_percent + 5
      or excluded.last_position >=
         user_learning_progress.last_position + 120
    )

  returning *
  into v_row;

  -- If the update was intentionally skipped,
  -- return the existing progress without writing again.

  if not found then
    select *
    into v_row
    from public.user_learning_progress
    where user_id = v_user_id
      and lesson_id = p_lesson_id;
  end if;

  return v_row;
end;
$$;

-- Restrict execution to authenticated users.

revoke all
on function public.save_lesson_progress(uuid, integer, integer, boolean)
from public, anon;

grant execute
on function public.save_lesson_progress(uuid, integer, integer, boolean)
to authenticated;
