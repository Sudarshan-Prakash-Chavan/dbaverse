-- DBAverse learning progress and feedback helpers.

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
begin
  if auth.uid() is null then
    raise exception 'Authentication required';
  end if;

  if p_progress_percent < 0 or p_progress_percent > 100 then
    raise exception 'Progress must be between 0 and 100';
  end if;

  if p_last_position < 0 then
    raise exception 'Position cannot be negative';
  end if;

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
    auth.uid(),
    p_lesson_id,
    case when p_completed then 'completed' else 'started' end,
    case when p_completed then 100 else p_progress_percent end,
    p_last_position,
    case when p_completed then now() else null end,
    now()
  )
  on conflict (user_id, lesson_id)
  do update set
    status = case
      when public.user_learning_progress.status = 'completed'
        then 'completed'
      when excluded.status = 'completed'
        then 'completed'
      else 'started'
    end,
    progress_percent = greatest(
      public.user_learning_progress.progress_percent,
      excluded.progress_percent
    ),
    last_position = excluded.last_position,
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

grant execute
on function public.save_lesson_progress(uuid,int,int,boolean)
to authenticated;


-- FEEDBACK SUBMISSION FUNCTION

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
begin
  if length(trim(coalesce(p_message, ''))) < 5 then
    raise exception 'Please provide a little more detail';
  end if;

  if p_rating is not null
     and (p_rating < 1 or p_rating > 5) then
    raise exception 'Rating must be between 1 and 5';
  end if;

  insert into public.feedback (
    user_id,
    category,
    rating,
    message,
    page_path
  )
  values (
    auth.uid(),
    coalesce(nullif(trim(p_category), ''), 'general'),
    p_rating,
    trim(p_message),
    left(p_page_path, 300)
  )
  returning id into v_id;

  return v_id;
end;
$$;

grant execute
on function public.submit_feedback(text,int,text,text)
to anon, authenticated;
