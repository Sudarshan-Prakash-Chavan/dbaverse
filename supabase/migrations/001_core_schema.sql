
-- DBAverse core schema. Run only once in a NEW Supabase project.
create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- USER PROFILES
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  bio text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- USER ROLES
create table if not exists public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('learner','editor','admin')),
  created_at timestamptz not null default now(),
  primary key (user_id, role)
);

-- DATABASE TECHNOLOGIES
create table if not exists public.database_systems (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  category text not null default 'relational',
  description text,
  sort_order int not null default 100,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- CLOUD PROVIDERS
create table if not exists public.cloud_providers (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  tagline text,
  description text,
  logo_key text,
  website_url text,
  documentation_url text,
  sort_order int not null default 100,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- CLOUD SERVICES
create table if not exists public.cloud_services (
  id uuid primary key default gen_random_uuid(),
  provider_code text not null references public.cloud_providers(code),
  code text not null,
  name text not null,
  category text not null,
  short_description text,
  full_description text,
  purpose text,
  use_cases jsonb not null default '[]'::jsonb,
  dba_responsibilities jsonb not null default '[]'::jsonb,
  architecture jsonb not null default '{}'::jsonb,
  advantages jsonb not null default '[]'::jsonb,
  limitations jsonb not null default '[]'::jsonb,
  related_services jsonb not null default '[]'::jsonb,
  documentation_url text,
  difficulty text not null default 'intermediate'
    check (difficulty in ('beginner','intermediate','advanced')),
  sort_order int not null default 100,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(provider_code, code)
);

-- CLICKABLE SERVICE COMPONENTS
create table if not exists public.cloud_service_components (
  id uuid primary key default gen_random_uuid(),
  service_id uuid not null references public.cloud_services(id) on delete cascade,
  component_key text not null,
  name text not null,
  description text,
  function_details text,
  position int not null default 0,
  created_at timestamptz not null default now(),
  unique(service_id, component_key)
);

-- LEARNING PATHS
create table if not exists public.learning_paths (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  description text,
  level text not null default 'beginner'
    check (level in ('beginner','intermediate','advanced','all')),
  estimated_minutes int not null default 0,
  sort_order int not null default 100,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- LEARNING MODULES
create table if not exists public.learning_modules (
  id uuid primary key default gen_random_uuid(),
  path_id uuid not null references public.learning_paths(id) on delete cascade,
  title text not null,
  description text,
  sort_order int not null default 100,
  created_at timestamptz not null default now()
);

-- LESSONS
create table if not exists public.lessons (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.learning_modules(id) on delete cascade,
  title text not null,
  slug text not null unique,
  summary text,
  content jsonb not null default '[]'::jsonb,
  estimated_minutes int not null default 5,
  difficulty text not null default 'beginner'
    check (difficulty in ('beginner','intermediate','advanced')),
  sort_order int not null default 100,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- DATABASE MIGRATION SCENARIOS
create table if not exists public.migration_scenarios (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  source_engine text,
  source_environment text,
  target_engine text,
  target_provider text,
  target_service text,
  migration_type text not null default 'homogeneous'
    check (migration_type in (
      'homogeneous',
      'heterogeneous',
      'cloud_to_cloud',
      'version_upgrade'
    )),
  complexity text not null default 'intermediate'
    check (complexity in ('beginner','intermediate','advanced')),
  downtime_category text,
  overview text,
  prerequisites jsonb not null default '[]'::jsonb,
  compatibility_notes jsonb not null default '[]'::jsonb,
  tools jsonb not null default '[]'::jsonb,
  validation_steps jsonb not null default '[]'::jsonb,
  rollback_plan jsonb not null default '[]'::jsonb,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- MIGRATION STEPS
create table if not exists public.migration_steps (
  id uuid primary key default gen_random_uuid(),
  scenario_id uuid not null references public.migration_scenarios(id) on delete cascade,
  step_number int not null,
  title text not null,
  explanation text,
  commands jsonb not null default '[]'::jsonb,
  expected_result text,
  warning text,
  unique(scenario_id, step_number)
);

-- TECHNICAL BLOGS
create table if not exists public.blog_posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text not null unique,
  excerpt text,
  body jsonb not null default '[]'::jsonb,
  category text not null default 'General',
  tags text[] not null default '{}',
  difficulty text not null default 'intermediate'
    check (difficulty in ('beginner','intermediate','advanced')),
  reading_minutes int not null default 5,
  author_id uuid references auth.users(id) on delete set null,
  status text not null default 'draft'
    check (status in ('draft','review','published','archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- BLOG BOOKMARKS
create table if not exists public.blog_bookmarks (
  user_id uuid not null references auth.users(id) on delete cascade,
  blog_id uuid not null references public.blog_posts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id, blog_id)
);

-- TROUBLESHOOTING INCIDENTS
create table if not exists public.incident_articles (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  slug text not null unique,
  database_code text references public.database_systems(code),
  provider_code text references public.cloud_providers(code),
  severity text not null default 'medium'
    check (severity in ('low','medium','high','critical')),
  difficulty text not null default 'intermediate'
    check (difficulty in ('beginner','intermediate','advanced')),
  problem_statement text not null,
  symptoms jsonb not null default '[]'::jsonb,
  diagnostic_commands jsonb not null default '[]'::jsonb,
  expected_observations jsonb not null default '[]'::jsonb,
  root_cause text,
  resolution_steps jsonb not null default '[]'::jsonb,
  verification_steps jsonb not null default '[]'::jsonb,
  prevention jsonb not null default '[]'::jsonb,
  source_type text not null default 'dba_simulation'
    check (source_type in (
      'dba_simulation',
      'verified_case_study',
      'technical_article'
    )),
  source_references jsonb not null default '[]'::jsonb,
  status text not null default 'draft'
    check (status in ('draft','review','published','archived')),
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- LEARNER PROGRESS
create table if not exists public.user_learning_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  status text not null default 'started'
    check (status in ('started','completed')),
  progress_percent int not null default 0
    check (progress_percent between 0 and 100),
  last_position int not null default 0,
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key(user_id, lesson_id)
);

-- FEEDBACK
create table if not exists public.feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  category text not null default 'general',
  rating int check (rating between 1 and 5),
  message text not null,
  page_path text,
  status text not null default 'new'
    check (status in ('new','reviewing','resolved','closed')),
  created_at timestamptz not null default now()
);

-- INDEXES
create index if not exists idx_cloud_services_provider_category
  on public.cloud_services(provider_code, category, sort_order)
  where is_published = true;

create index if not exists idx_cloud_components_service
  on public.cloud_service_components(service_id, position);

create index if not exists idx_lessons_module_sort
  on public.lessons(module_id, sort_order);

create index if not exists idx_migration_scenarios_published
  on public.migration_scenarios(is_published, complexity);

create index if not exists idx_blogs_status_date
  on public.blog_posts(status, published_at desc);

create index if not exists idx_incidents_status_severity
  on public.incident_articles(status, severity);

create index if not exists idx_progress_user_updated
  on public.user_learning_progress(user_id, updated_at desc);

-- AUTOMATIC UPDATED_AT TRIGGERS
drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists trg_cloud_providers_updated_at on public.cloud_providers;
create trigger trg_cloud_providers_updated_at
before update on public.cloud_providers
for each row execute function public.set_updated_at();

drop trigger if exists trg_cloud_services_updated_at on public.cloud_services;
create trigger trg_cloud_services_updated_at
before update on public.cloud_services
for each row execute function public.set_updated_at();

drop trigger if exists trg_learning_paths_updated_at on public.learning_paths;
create trigger trg_learning_paths_updated_at
before update on public.learning_paths
for each row execute function public.set_updated_at();

drop trigger if exists trg_lessons_updated_at on public.lessons;
create trigger trg_lessons_updated_at
before update on public.lessons
for each row execute function public.set_updated_at();

drop trigger if exists trg_migration_scenarios_updated_at on public.migration_scenarios;
create trigger trg_migration_scenarios_updated_at
before update on public.migration_scenarios
for each row execute function public.set_updated_at();

drop trigger if exists trg_blog_posts_updated_at on public.blog_posts;
create trigger trg_blog_posts_updated_at
before update on public.blog_posts
for each row execute function public.set_updated_at();

drop trigger if exists trg_incident_articles_updated_at on public.incident_articles;
create trigger trg_incident_articles_updated_at
before update on public.incident_articles
for each row execute function public.set_updated_at();

-- CREATE A PROFILE WHEN A USER SIGNS UP
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles(id, display_name)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data->>'name',
      new.raw_user_meta_data->>'full_name'
    )
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();
