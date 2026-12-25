-- DSA Path: Normalized Relational Tables, Onboarding Preferences & Strict RLS
-- Tables included:
--   question_concepts, user_bookmarks, user_notes
--   + profiles.role, profiles.onboarding_completed
--   + strict RLS isolating private data to owners and shared content read to authenticated users
--   + admin-only content editing policies + privilege escalation protection trigger

-- ---------------------------------------------------------------------------
-- 1. Extend Profiles for Roles & Onboarding Preferences
-- ---------------------------------------------------------------------------

alter table public.profiles
  add column if not exists role text not null default 'learner' check (role in ('learner', 'admin')),
  add column if not exists onboarding_completed boolean not null default false;

create or replace function public.prevent_profile_role_escalation()
returns trigger
language plpgsql
as $$
begin
  if new.role is distinct from old.role
     and coalesce(current_setting('request.jwt.claim.role', true), '') <> 'service_role' then
    raise exception 'Profile role can only be updated by database administrators.';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_profiles_prevent_role_escalation on public.profiles;
create trigger trg_profiles_prevent_role_escalation
  before update on public.profiles
  for each row execute function public.prevent_profile_role_escalation();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (
    id,
    full_name,
    role,
    onboarding_completed
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    'learner',
    false
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

-- ---------------------------------------------------------------------------
-- 2. Question-to-Concept Mapping Table (Many-to-Many + Primary Link)
-- ---------------------------------------------------------------------------

create table if not exists public.question_concepts (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  concept_id uuid not null references public.concepts(id) on delete cascade,
  is_primary boolean not null default false,
  created_at timestamptz not null default now(),
  unique (question_id, concept_id)
);

create index if not exists idx_question_concepts_concept
  on public.question_concepts (concept_id, question_id);
create index if not exists idx_question_concepts_question
  on public.question_concepts (question_id);

-- Backfill all existing primary question -> concept relationships
insert into public.question_concepts (question_id, concept_id, is_primary)
select id, concept_id, true
from public.questions
where concept_id is not null
on conflict (question_id, concept_id) do update
  set is_primary = excluded.is_primary;

-- ---------------------------------------------------------------------------
-- 3. Dedicated User Bookmarks & User Notes Tables
-- ---------------------------------------------------------------------------

create table if not exists public.user_bookmarks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  concept_id uuid references public.concepts(id) on delete cascade,
  question_id uuid references public.questions(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint chk_user_bookmarks_single_target check (
    (concept_id is not null and question_id is null)
    or (concept_id is null and question_id is not null)
  )
);

create unique index if not exists idx_user_bookmarks_user_concept
  on public.user_bookmarks (user_id, concept_id)
  where concept_id is not null;

create unique index if not exists idx_user_bookmarks_user_question
  on public.user_bookmarks (user_id, question_id)
  where question_id is not null;

create index if not exists idx_user_bookmarks_user
  on public.user_bookmarks (user_id, created_at desc);

create table if not exists public.user_notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  concept_id uuid references public.concepts(id) on delete cascade,
  question_id uuid references public.questions(id) on delete cascade,
  content text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint chk_user_notes_single_target check (
    (concept_id is not null and question_id is null)
    or (concept_id is null and question_id is not null)
  )
);

create unique index if not exists idx_user_notes_user_concept
  on public.user_notes (user_id, concept_id)
  where concept_id is not null;

create unique index if not exists idx_user_notes_user_question
  on public.user_notes (user_id, question_id)
  where question_id is not null;

create index if not exists idx_user_notes_user
  on public.user_notes (user_id, updated_at desc);

drop trigger if exists trg_user_notes_updated_at on public.user_notes;
create trigger trg_user_notes_updated_at
  before update on public.user_notes
  for each row execute function public.set_updated_at();

-- Backfill existing bookmarks & notes cleanly from progress rows
insert into public.user_bookmarks (user_id, concept_id)
select user_id, concept_id
from public.user_concept_progress
where bookmarked = true
on conflict do nothing;

insert into public.user_bookmarks (user_id, question_id)
select user_id, question_id
from public.user_question_progress
where bookmarked = true
on conflict do nothing;

insert into public.user_notes (user_id, concept_id, content)
select user_id, concept_id, notes
from public.user_concept_progress
where length(trim(notes)) > 0
on conflict (user_id, concept_id) where concept_id is not null do update
  set content = excluded.content;

insert into public.user_notes (user_id, question_id, content)
select user_id, question_id, notes
from public.user_question_progress
where length(trim(notes)) > 0
on conflict (user_id, question_id) where question_id is not null do update
  set content = excluded.content;

-- ---------------------------------------------------------------------------
-- 4. Row Level Security: Shared Content (Auth Read / Admin Write) & Private Owner Only
-- ---------------------------------------------------------------------------

alter table public.question_concepts enable row level security;
alter table public.user_bookmarks enable row level security;
alter table public.user_notes enable row level security;

-- Replace anon+auth read policies on shared curriculum with authenticated-only read + admin-only write
drop policy if exists "Roadmap stages are publicly readable" on public.roadmap_stages;
drop policy if exists "Authenticated users can read roadmap stages" on public.roadmap_stages;
create policy "Authenticated users can read roadmap stages"
  on public.roadmap_stages for select
  to authenticated
  using (true);

drop policy if exists "Admins can manage roadmap stages" on public.roadmap_stages;
create policy "Admins can manage roadmap stages"
  on public.roadmap_stages for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Concepts are publicly readable" on public.concepts;
drop policy if exists "Authenticated users can read concepts" on public.concepts;
create policy "Authenticated users can read concepts"
  on public.concepts for select
  to authenticated
  using (true);

drop policy if exists "Admins can manage concepts" on public.concepts;
create policy "Admins can manage concepts"
  on public.concepts for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Questions are publicly readable" on public.questions;
drop policy if exists "Authenticated users can read questions" on public.questions;
create policy "Authenticated users can read questions"
  on public.questions for select
  to authenticated
  using (true);

drop policy if exists "Admins can manage questions" on public.questions;
create policy "Admins can manage questions"
  on public.questions for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Authenticated users can read question concept mappings" on public.question_concepts;
create policy "Authenticated users can read question concept mappings"
  on public.question_concepts for select
  to authenticated
  using (true);

drop policy if exists "Admins can manage question concept mappings" on public.question_concepts;
create policy "Admins can manage question concept mappings"
  on public.question_concepts for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Owner-only private tables
drop policy if exists "Users can manage their own bookmarks" on public.user_bookmarks;
create policy "Users can manage their own bookmarks"
  on public.user_bookmarks for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can manage their own notes" on public.user_notes;
create policy "Users can manage their own notes"
  on public.user_notes for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
