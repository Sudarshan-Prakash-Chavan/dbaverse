
-- DBAverse security and public read-only content views.
-- Safe public access through RLS-protected, security-invoker views.

-- STAFF CHECK FUNCTION
create or replace function public.is_content_staff()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.user_roles r
    where r.user_id = auth.uid()
      and r.role in ('editor','admin')
  );
$$;

-- ENABLE ROW LEVEL SECURITY
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.database_systems enable row level security;
alter table public.cloud_providers enable row level security;
alter table public.cloud_services enable row level security;
alter table public.cloud_service_components enable row level security;
alter table public.learning_paths enable row level security;
alter table public.learning_modules enable row level security;
alter table public.lessons enable row level security;
alter table public.migration_scenarios enable row level security;
alter table public.migration_steps enable row level security;
alter table public.blog_posts enable row level security;
alter table public.blog_bookmarks enable row level security;
alter table public.incident_articles enable row level security;
alter table public.user_learning_progress enable row level security;
alter table public.feedback enable row level security;

-- PROFILES
drop policy if exists profiles_select_own on public.profiles;

create policy profiles_select_own
on public.profiles
for select
to authenticated
using (
  id = auth.uid()
  or public.is_content_staff()
);

drop policy if exists profiles_update_own on public.profiles;

create policy profiles_update_own
on public.profiles
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

-- USER ROLES
drop policy if exists roles_select_self_or_staff on public.user_roles;

create policy roles_select_self_or_staff
on public.user_roles
for select
to authenticated
using (
  user_id = auth.uid()
  or public.is_content_staff()
);

-- Role changes are not allowed from browser users.

-- DATABASE SYSTEMS
drop policy if exists systems_staff_all on public.database_systems;
drop policy if exists systems_public_published on public.database_systems;

create policy systems_staff_all
on public.database_systems
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy systems_public_published
on public.database_systems
for select
to anon, authenticated
using (is_published = true);

-- CLOUD PROVIDERS
drop policy if exists providers_staff_all on public.cloud_providers;
drop policy if exists providers_public_published on public.cloud_providers;

create policy providers_staff_all
on public.cloud_providers
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy providers_public_published
on public.cloud_providers
for select
to anon, authenticated
using (is_published = true);

-- CLOUD SERVICES
drop policy if exists services_staff_all on public.cloud_services;
drop policy if exists services_public_published on public.cloud_services;

create policy services_staff_all
on public.cloud_services
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy services_public_published
on public.cloud_services
for select
to anon, authenticated
using (
  is_published = true
  and exists (
    select 1
    from public.cloud_providers p
    where p.code = provider_code
      and p.is_published = true
  )
);

-- SERVICE COMPONENTS
drop policy if exists components_staff_all on public.cloud_service_components;
drop policy if exists components_public_published on public.cloud_service_components;

create policy components_staff_all
on public.cloud_service_components
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy components_public_published
on public.cloud_service_components
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.cloud_services s
    join public.cloud_providers p
      on p.code = s.provider_code
    where s.id = service_id
      and s.is_published = true
      and p.is_published = true
  )
);

-- LEARNING PATHS
drop policy if exists paths_staff_all on public.learning_paths;
drop policy if exists paths_public_published on public.learning_paths;

create policy paths_staff_all
on public.learning_paths
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy paths_public_published
on public.learning_paths
for select
to anon, authenticated
using (is_published = true);

-- LEARNING MODULES
drop policy if exists modules_staff_all on public.learning_modules;
drop policy if exists modules_public_published on public.learning_modules;

create policy modules_staff_all
on public.learning_modules
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy modules_public_published
on public.learning_modules
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.learning_paths p
    where p.id = path_id
      and p.is_published = true
  )
);

-- LESSONS
drop policy if exists lessons_staff_all on public.lessons;
drop policy if exists lessons_public_published on public.lessons;

create policy lessons_staff_all
on public.lessons
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy lessons_public_published
on public.lessons
for select
to anon, authenticated
using (
  is_published = true
  and exists (
    select 1
    from public.learning_modules m
    join public.learning_paths p
      on p.id = m.path_id
    where m.id = module_id
      and p.is_published = true
  )
);

-- MIGRATION SCENARIOS
drop policy if exists migrations_staff_all on public.migration_scenarios;
drop policy if exists migrations_public_published on public.migration_scenarios;

create policy migrations_staff_all
on public.migration_scenarios
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy migrations_public_published
on public.migration_scenarios
for select
to anon, authenticated
using (is_published = true);

-- MIGRATION STEPS
drop policy if exists migration_steps_staff_all on public.migration_steps;
drop policy if exists migration_steps_public_published on public.migration_steps;

create policy migration_steps_staff_all
on public.migration_steps
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy migration_steps_public_published
on public.migration_steps
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.migration_scenarios sc
    where sc.id = scenario_id
      and sc.is_published = true
  )
);

-- BLOG POSTS
drop policy if exists blogs_staff_all on public.blog_posts;
drop policy if exists blogs_public_published on public.blog_posts;

create policy blogs_staff_all
on public.blog_posts
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy blogs_public_published
on public.blog_posts
for select
to anon, authenticated
using (status = 'published');

-- BLOG BOOKMARKS
drop policy if exists bookmarks_own_all on public.blog_bookmarks;

create policy bookmarks_own_all
on public.blog_bookmarks
for all
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- INCIDENT ARTICLES
drop policy if exists incidents_staff_all on public.incident_articles;
drop policy if exists incidents_public_published on public.incident_articles;

create policy incidents_staff_all
on public.incident_articles
for all
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

create policy incidents_public_published
on public.incident_articles
for select
to anon, authenticated
using (status = 'published');

-- USER LEARNING PROGRESS
drop policy if exists progress_own_all on public.user_learning_progress;

create policy progress_own_all
on public.user_learning_progress
for all
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- FEEDBACK INSERT
drop policy if exists feedback_insert_public on public.feedback;

create policy feedback_insert_public
on public.feedback
for insert
to anon, authenticated
with check (
  user_id is null
  or user_id = auth.uid()
);

-- FEEDBACK STAFF READ
drop policy if exists feedback_read_staff on public.feedback;

create policy feedback_read_staff
on public.feedback
for select
to authenticated
using (public.is_content_staff());

-- FEEDBACK STAFF UPDATE
drop policy if exists feedback_update_staff on public.feedback;

create policy feedback_update_staff
on public.feedback
for update
to authenticated
using (public.is_content_staff())
with check (public.is_content_staff());

-- TABLE PERMISSIONS
-- Public users receive SELECT only.
-- RLS policies above restrict visible rows.
grant select on
  public.database_systems,
  public.cloud_providers,
  public.cloud_services,
  public.cloud_service_components,
  public.learning_paths,
  public.learning_modules,
  public.lessons,
  public.migration_scenarios,
  public.migration_steps,
  public.blog_posts,
  public.incident_articles
to anon, authenticated;

-- REQUIRED USER TABLE PERMISSIONS
grant select, insert, update
on public.profiles
to authenticated;

grant select
on public.user_roles
to authenticated;

grant insert
on public.feedback
to anon, authenticated;

grant select, update
on public.feedback
to authenticated;

-- PUBLIC DATABASE TECHNOLOGY VIEW
create or replace view public.published_database_systems
with (security_invoker = true)
as
select
  id,
  code,
  name,
  category,
  description,
  sort_order
from public.database_systems
where is_published = true;

-- PUBLIC CLOUD PROVIDERS VIEW
create or replace view public.published_cloud_providers
with (security_invoker = true)
as
select
  id,
  code,
  name,
  tagline,
  description,
  logo_key,
  website_url,
  documentation_url,
  sort_order
from public.cloud_providers
where is_published = true;

-- PUBLIC CLOUD SERVICES VIEW
create or replace view public.published_cloud_services
with (security_invoker = true)
as
select
  id,
  provider_code,
  code,
  name,
  category,
  short_description,
  full_description,
  purpose,
  use_cases,
  dba_responsibilities,
  architecture,
  advantages,
  limitations,
  related_services,
  documentation_url,
  difficulty,
  sort_order
from public.cloud_services
where is_published = true;

-- PUBLIC SERVICE COMPONENTS VIEW
create or replace view public.published_cloud_components
with (security_invoker = true)
as
select
  c.id,
  c.service_id,
  c.component_key,
  c.name,
  c.description,
  c.function_details,
  c.position
from public.cloud_service_components c
join public.cloud_services s
  on s.id = c.service_id
where s.is_published = true;

-- PUBLIC LEARNING PATHS VIEW
create or replace view public.published_learning_paths
with (security_invoker = true)
as
select
  id,
  code,
  title,
  description,
  level,
  estimated_minutes,
  sort_order
from public.learning_paths
where is_published = true;

-- PUBLIC LEARNING MODULES VIEW
create or replace view public.published_learning_modules
with (security_invoker = true)
as
select
  m.id,
  m.path_id,
  m.title,
  m.description,
  m.sort_order
from public.learning_modules m
join public.learning_paths p
  on p.id = m.path_id
where p.is_published = true;

-- PUBLIC LESSONS VIEW
create or replace view public.published_lessons
with (security_invoker = true)
as
select
  l.id,
  l.module_id,
  l.title,
  l.slug,
  l.summary,
  l.content,
  l.estimated_minutes,
  l.difficulty,
  l.sort_order
from public.lessons l
join public.learning_modules m
  on m.id = l.module_id
join public.learning_paths p
  on p.id = m.path_id
where l.is_published = true
  and p.is_published = true;

-- PUBLIC MIGRATION SCENARIOS VIEW
create or replace view public.published_migration_scenarios
with (security_invoker = true)
as
select
  id,
  code,
  title,
  source_engine,
  source_environment,
  target_engine,
  target_provider,
  target_service,
  migration_type,
  complexity,
  downtime_category,
  overview,
  prerequisites,
  compatibility_notes,
  tools,
  validation_steps,
  rollback_plan
from public.migration_scenarios
where is_published = true;

-- PUBLIC MIGRATION STEPS VIEW
create or replace view public.published_migration_steps
with (security_invoker = true)
as
select
  st.id,
  st.scenario_id,
  st.step_number,
  st.title,
  st.explanation,
  st.commands,
  st.expected_result,
  st.warning
from public.migration_steps st
join public.migration_scenarios sc
  on sc.id = st.scenario_id
where sc.is_published = true;

-- PUBLIC BLOGS VIEW
create or replace view public.published_blogs
with (security_invoker = true)
as
select
  id,
  title,
  slug,
  excerpt,
  body,
  category,
  tags,
  difficulty,
  reading_minutes,
  published_at
from public.blog_posts
where status = 'published';

-- PUBLIC INCIDENT VIEW
-- Root cause and resolution are intentionally hidden.
create or replace view public.published_incident_articles
with (security_invoker = true)
as
select
  id,
  code,
  title,
  slug,
  database_code,
  provider_code,
  severity,
  difficulty,
  problem_statement,
  symptoms,
  diagnostic_commands,
  expected_observations,
  source_type,
  source_references
from public.incident_articles
where status = 'published';

-- GRANT READ ACCESS TO PUBLISHED VIEWS
grant select on
  public.published_database_systems,
  public.published_cloud_providers,
  public.published_cloud_services,
  public.published_cloud_components,
  public.published_learning_paths,
  public.published_learning_modules,
  public.published_lessons,
  public.published_migration_scenarios,
  public.published_migration_steps,
  public.published_blogs,
  public.published_incident_articles
to anon, authenticated;
