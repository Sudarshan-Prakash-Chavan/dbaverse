
-- DBAverse learning progress and feedback helpers.
-- Updated and security-hardened version.

-- =====================================================
-- 1. SAVE LESSON PROGRESS
-- =====================================================

create or replace function public.save_lesson_progress(
  p_lesson_id uuid,
  p_progress_percent int,
  p_last_position int default 0,
  p_completed boolean default false
)
returns public.user_learning_progress
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row public.user_learning_progress;
  v_user_id uuid;
begin
  -- Require an authenticated user.
  v_user_id := auth.uid();

  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  -- Validate inputs.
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

  if p_completed is null then
    raise exception 'Completion status is required';
  end if;

  -- Only allow progress on published lessons
  -- belonging to published learning paths.
  if not exists (
    select 1
    from public.lessons l
    join public.learning_modules m
      on m.id = l.module_id
    join public.learning_paths p
      on p.id = m.path_id
    where l.id = p_lesson_id
      and l.is_published = true
      and p.is_published = true
  ) then
    raise exception 'Lesson is unavailable';
  end if;

  -- Insert or update this user's progress.
  insert into public.user_learning_progress (
    user_id,
    lesson_id,
    status,
    progress_percent,
    last_position,
    completed_at,
    updated_at
  )
  values (
    v_user_id,
    p_lesson_id,
    case
      when p_completed then 'completed'
      else 'started'
    end,
    case
      when p_completed then 100
      else p_progress_percent
    end,
    p_last_position,
    case
      when p_completed then now()
      else null
    end,
    now()
  )
  on conflict (user_id, lesson_id)
  do update set

    -- Never downgrade a completed lesson.
    status = case
      when public.user_learning_progress.status = 'completed'
        then 'completed'
      when excluded.status = 'completed'
        then 'completed'
      else 'started'
    end,

    -- Progress percentage never moves backwards.
    progress_percent = greatest(
      public.user_learning_progress.progress_percent,
      excluded.progress_percent
    ),

    -- Preserve the furthest lesson position.
    last_position = greatest(
      public.user_learning_progress.last_position,
      excluded.last_position
    ),

    -- Preserve the original completion timestamp.
    completed_at = case
      when public.user_learning_progress.completed_at is not null
        then public.user_learning_progress.completed_at
      when excluded.status = 'completed'
        then now()
      else null
    end,

    updated_at = now()

  returning * into v_row;

  return v_row;
end;
$$;

-- Restrict progress function execution.
revoke all on function
  public.save_lesson_progress(uuid,int,int,boolean)
from public, anon;

grant execute on function
  public.save_lesson_progress(uuid,int,int,boolean)
to authenticated;


-- =====================================================
-- 2. FEEDBACK SUBMISSION
-- =====================================================

create or replace function public.submit_feedback(
  p_category text,
  p_rating int,
  p_message text,
  p_page_path text default null
)
returns uuid
language plpgsql
security invoker
set search_path = public
as $$
declare
  v_id uuid;
  v_message text;
  v_category text;
  v_user_id uuid;
begin
  -- Normalize input.
  v_message := trim(coalesce(p_message, ''));
  v_category := coalesce(
    nullif(trim(p_category), ''),
    'general'
  );

  v_user_id := auth.uid();

  -- Validate feedback message.
  if length(v_message) < 5 then
    raise exception 'Please provide at least 5 characters';
  end if;

  if length(v_message) > 5000 then
    raise exception 'Feedback cannot exceed 5000 characters';
  end if;

  -- Validate rating.
  if p_rating is not null
     and (p_rating < 1 or p_rating > 5) then
    raise exception 'Rating must be between 1 and 5';
  end if;

  -- Validate category length.
  if length(v_category) > 100 then
    raise exception 'Feedback category is too long';
  end if;

  -- Save feedback.
  insert into public.feedback (
    user_id,
    category,
    rating,
    message,
    page_path
  )
  values (
    v_user_id,
    v_category,
    p_rating,
    v_message,
    left(p_page_path, 300)
  )
  returning id into v_id;

  return v_id;
end;
$$;

-- Restrict feedback function execution.
revoke all on function
  public.submit_feedback(text,int,text,text)
from public;

grant execute on function
  public.submit_feedback(text,int,text,text)
to anon, authenticated;


-- =====================================================
-- 3. COMPLETE
-- =====================================================

-- Progress is private to each authenticated user.
-- Feedback is submitted through the validated function.
-- Staff access remains controlled by Script 2.
