DBAVERSE — MOBILE-FRIENDLY SETUP PACK
Pack 1: GitHub repository + Supabase database foundation

IMPORTANT
- This pack creates the initial DBAverse database foundation and starter content.
- It is designed for a new Supabase project.
- If you already ran earlier DBAverse SQL scripts in this project, STOP before running these scripts. Tell ChatGPT which scripts succeeded so we can prepare a safe upgrade instead.
- Never put a Supabase service_role key in GitHub, frontend code, screenshots, or public files.
- The frontend must use only the Supabase publishable/anon key.

ORDER OF WORK
A. Create GitHub repository
1. Open https://github.com/new in your mobile browser.
2. Repository name: dbaverse
3. Choose Public (needed for the free GitHub Pages workflow in a later pack) or Private if you plan another hosting provider.
4. Do not add a README, .gitignore, or license yet; create an empty repository.
5. Tap Create repository.

B. Create Supabase project
1. Open https://supabase.com/dashboard
2. Create a new project named dbaverse.
3. Save the database password privately. Do not put it in GitHub.
4. Wait until the project is ready.
5. Open SQL Editor -> New query.

C. Run the SQL files in this exact order
Run each file separately, in sequence:
1. supabase/migrations/001_core_schema.sql
2. supabase/migrations/002_security_and_public_views.sql
3. supabase/migrations/003_learning_progress_and_feedback.sql
4. supabase/seed/004_starter_content.sql

For each:
- Open the file in the downloaded ZIP.
- Select and copy the entire file text.
- Paste into Supabase SQL Editor.
- Press Run.
- Wait for Success before moving to the next file.
- If an error appears, stop and share the complete error. Do not skip ahead.

D. Add the SQL files to GitHub from your phone
For each file:
1. Open your dbaverse GitHub repository.
2. Tap Add file -> Create new file.
3. In the filename field, enter the exact path shown below, including folders.
4. Paste the complete contents of that file.
5. Tap Commit changes.
GitHub creates nested folders automatically when you commit a file with a path such as supabase/migrations/001_core_schema.sql.
Repeat for each file. The SQL files in GitHub are documentation/version control; GitHub does NOT execute them in Supabase.

E. Confirm the database
In Supabase SQL Editor, run:
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

Then run:
SELECT code, name FROM public.cloud_providers ORDER BY sort_order;
SELECT code, name FROM public.cloud_services ORDER BY provider_code, sort_order;

Expected: four providers (AWS, Azure, OCI, GCP) and starter service records.

WHAT THIS PACK INCLUDES
- Profiles and roles
- Database technologies
- Cloud providers and cloud services
- Service components
- Learning paths, modules and lessons
- Migration scenarios and steps
- Blogs and bookmarks
- Troubleshooting incidents
- User learning progress
- Feedback
- Row Level Security (RLS)
- Public read-only views for published learning content
- Starter cloud service, blog and incident records

NOT INCLUDED YET
The next pack should provide the complete frontend files (React + Vite + TypeScript), premium dashboard, service explorer, animated service detail view, blogs, incident learning UI, deployment workflow and environment setup. This database pack alone is not the full website.

MOBILE NOTE
You do not need Git CLI, terminal, VS Code, or Git Bash. All GitHub file creation can be done in the GitHub mobile website using Add file -> Create new file.
