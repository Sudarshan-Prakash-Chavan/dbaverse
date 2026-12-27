-- Allow published views to use their owner's permissions.
-- The view definitions themselves still filter unpublished records.

alter view public.published_database_systems
  set (security_invoker = false);

alter view public.published_cloud_providers
  set (security_invoker = false);

alter view public.published_cloud_services
  set (security_invoker = false);

alter view public.published_cloud_components
  set (security_invoker = false);

alter view public.published_learning_paths
  set (security_invoker = false);

alter view public.published_learning_modules
  set (security_invoker = false);

alter view public.published_lessons
  set (security_invoker = false);

alter view public.published_migration_scenarios
  set (security_invoker = false);

alter view public.published_migration_steps
  set (security_invoker = false);

alter view public.published_blogs
  set (security_invoker = false);

alter view public.published_incident_articles
  set (security_invoker = false);
