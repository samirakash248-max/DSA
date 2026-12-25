-- DSA Path: Expand Roadmap to 19 Structured Topics + Explicit Topic Progress Tracking

alter table public.roadmap_stages
  add column if not exists phase text not null default 'Phase 1: Foundations',
  add column if not exists subtopics text[] not null default '{}',
  add column if not exists prerequisite_slugs text[] not null default '{}';

create table if not exists public.user_topic_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  stage_id uuid not null references public.roadmap_stages(id) on delete cascade,
  status text not null default 'not_started' check (status in ('not_started', 'in_progress', 'completed')),
  updated_at timestamptz not null default now(),
  unique (user_id, stage_id)
);

create index if not exists idx_user_topic_progress_user
  on public.user_topic_progress (user_id, stage_id);

drop trigger if exists trg_user_topic_progress_updated_at on public.user_topic_progress;
create trigger trg_user_topic_progress_updated_at
  before update on public.user_topic_progress
  for each row execute function public.set_updated_at();

alter table public.user_topic_progress enable row level security;

drop policy if exists "Users can manage their own topic progress" on public.user_topic_progress;
create policy "Users can manage their own topic progress"
  on public.user_topic_progress for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Expand study_activity_logs activity_type check constraint for topic status milestones
do $$
declare
  cname text;
begin
  select conname into cname
  from pg_constraint
  where conrelid = 'public.study_activity_logs'::regclass
    and contype = 'c'
    and pg_get_constraintdef(oid) ilike '%activity_type%';

  if cname is not null then
    execute format('alter table public.study_activity_logs drop constraint %I', cname);
  end if;
end $$;

alter table public.study_activity_logs
  add constraint study_activity_logs_activity_type_check
  check (
    activity_type in (
      'concept_completed',
      'concept_started',
      'question_solved',
      'question_attempted',
      'question_review',
      'topic_started',
      'topic_completed'
    )
  );
