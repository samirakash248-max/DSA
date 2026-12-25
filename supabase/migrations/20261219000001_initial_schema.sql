-- DSA Path: Initial PostgreSQL Schema & Row Level Security
-- Target: Supabase PostgreSQL 15+

-- ---------------------------------------------------------------------------
-- 1. Helper Functions
-- ---------------------------------------------------------------------------

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- 2. Curriculum Catalog Tables (Public Read-Only)
-- ---------------------------------------------------------------------------

create table if not exists public.roadmap_stages (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  subtitle text not null,
  description text not null,
  order_index integer not null unique,
  estimated_hours integer not null default 4 check (estimated_hours > 0),
  difficulty_band text not null check (difficulty_band in ('beginner', 'intermediate', 'advanced')),
  prerequisite_stage_id uuid references public.roadmap_stages(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.concepts (
  id uuid primary key default gen_random_uuid(),
  stage_id uuid not null references public.roadmap_stages(id) on delete cascade,
  slug text not null unique,
  title text not null,
  summary text not null,
  intuition text not null,
  overview text not null,
  walkthrough_steps jsonb not null default '[]'::jsonb,
  key_takeaways jsonb not null default '[]'::jsonb,
  common_pitfalls jsonb not null default '[]'::jsonb,
  code_snippets jsonb not null default '{}'::jsonb,
  time_complexity text not null,
  space_complexity text not null,
  order_index integer not null unique,
  read_time_minutes integer not null default 8 check (read_time_minutes > 0),
  created_at timestamptz not null default now()
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  stage_id uuid not null references public.roadmap_stages(id) on delete cascade,
  concept_id uuid references public.concepts(id) on delete set null,
  slug text not null unique,
  leetcode_number integer not null unique,
  title text not null,
  difficulty text not null check (difficulty in ('easy', 'medium', 'hard')),
  leetcode_url text not null,
  pattern_name text not null,
  order_index integer not null unique,
  estimated_minutes integer not null default 25 check (estimated_minutes > 0),
  why_recommended text not null,
  beginner_hint text not null,
  expected_time_complexity text not null,
  expected_space_complexity text not null,
  tags text[] not null default '{}',
  created_at timestamptz not null default now()
);

create index if not exists idx_roadmap_stages_order on public.roadmap_stages (order_index);
create index if not exists idx_concepts_stage_order on public.concepts (stage_id, order_index);
create index if not exists idx_questions_stage_order on public.questions (stage_id, order_index);
create index if not exists idx_questions_concept on public.questions (concept_id);

-- ---------------------------------------------------------------------------
-- 3. User Accounts & Persistent Progress Tables (Strict RLS)
-- ---------------------------------------------------------------------------

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  username text unique,
  experience_level text not null default 'beginner' check (experience_level in ('beginner', 'intermediate', 'interview_prep')),
  preferred_language text not null default 'python' check (preferred_language in ('python', 'typescript', 'java', 'cpp')),
  daily_goal_minutes integer not null default 45 check (daily_goal_minutes between 10 and 480),
  weekly_question_target integer not null default 5 check (weekly_question_target between 1 and 50),
  theme_preference text not null default 'system' check (theme_preference in ('system', 'light', 'dark')),
  current_streak integer not null default 0 check (current_streak >= 0),
  longest_streak integer not null default 0 check (longest_streak >= 0),
  last_study_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_concept_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  concept_id uuid not null references public.concepts(id) on delete cascade,
  status text not null default 'not_started' check (status in ('not_started', 'in_progress', 'completed')),
  notes text not null default '',
  bookmarked boolean not null default false,
  completed_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (user_id, concept_id)
);

create table if not exists public.user_question_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  status text not null default 'todo' check (status in ('todo', 'attempted', 'solved', 'review')),
  confidence integer check (confidence is null or confidence between 1 and 5),
  attempts_count integer not null default 0 check (attempts_count >= 0),
  time_spent_minutes integer not null default 0 check (time_spent_minutes >= 0),
  solution_language text check (solution_language is null or solution_language in ('python', 'typescript', 'java', 'cpp')),
  notes text not null default '',
  bookmarked boolean not null default false,
  last_practiced_at timestamptz,
  solved_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (user_id, question_id)
);

create table if not exists public.study_activity_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  activity_date date not null default current_date,
  activity_type text not null check (activity_type in ('concept_completed', 'concept_started', 'question_solved', 'question_attempted', 'question_review')),
  entity_id uuid not null,
  entity_title text not null,
  minutes_spent integer not null default 0 check (minutes_spent >= 0),
  created_at timestamptz not null default now()
);

create index if not exists idx_user_concept_progress_user on public.user_concept_progress (user_id, concept_id);
create index if not exists idx_user_question_progress_user on public.user_question_progress (user_id, question_id);
create index if not exists idx_user_question_progress_status on public.user_question_progress (user_id, status);
create index if not exists idx_study_activity_logs_user_date on public.study_activity_logs (user_id, activity_date desc, created_at desc);

-- ---------------------------------------------------------------------------
-- 4. Triggers (updated_at & Auto-Create Profile on Sign Up)
-- ---------------------------------------------------------------------------

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists trg_user_concept_progress_updated_at on public.user_concept_progress;
create trigger trg_user_concept_progress_updated_at
  before update on public.user_concept_progress
  for each row execute function public.set_updated_at();

drop trigger if exists trg_user_question_progress_updated_at on public.user_question_progress;
create trigger trg_user_question_progress_updated_at
  before update on public.user_question_progress
  for each row execute function public.set_updated_at();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- 5. Row Level Security Policies
-- ---------------------------------------------------------------------------

alter table public.roadmap_stages enable row level security;
alter table public.concepts enable row level security;
alter table public.questions enable row level security;
alter table public.profiles enable row level security;
alter table public.user_concept_progress enable row level security;
alter table public.user_question_progress enable row level security;
alter table public.study_activity_logs enable row level security;

-- Public read-only access to curriculum catalog
drop policy if exists "Roadmap stages are publicly readable" on public.roadmap_stages;
create policy "Roadmap stages are publicly readable"
  on public.roadmap_stages for select
  to anon, authenticated
  using (true);

drop policy if exists "Concepts are publicly readable" on public.concepts;
create policy "Concepts are publicly readable"
  on public.concepts for select
  to anon, authenticated
  using (true);

drop policy if exists "Questions are publicly readable" on public.questions;
create policy "Questions are publicly readable"
  on public.questions for select
  to anon, authenticated
  using (true);

-- User profiles: owner only
drop policy if exists "Users can view their own profile" on public.profiles;
create policy "Users can view their own profile"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

drop policy if exists "Users can insert their own profile" on public.profiles;
create policy "Users can insert their own profile"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = id);

drop policy if exists "Users can update their own profile" on public.profiles;
create policy "Users can update their own profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- User concept progress: owner only
drop policy if exists "Users can manage their own concept progress" on public.user_concept_progress;
create policy "Users can manage their own concept progress"
  on public.user_concept_progress for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- User question progress: owner only
drop policy if exists "Users can manage their own question progress" on public.user_question_progress;
create policy "Users can manage their own question progress"
  on public.user_question_progress for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Study activity logs: owner only
drop policy if exists "Users can manage their own study activity logs" on public.study_activity_logs;
create policy "Users can manage their own study activity logs"
  on public.study_activity_logs for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
