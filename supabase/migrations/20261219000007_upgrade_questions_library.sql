-- DSA Path: Upgrade Recommended Questions Schema
-- Adds additional_patterns, is_foundational, and enforces unique leetcode_number.

alter table public.questions
  add column if not exists additional_patterns text[] not null default '{}',
  add column if not exists is_foundational boolean not null default false;

create unique index if not exists idx_questions_leetcode_number_unique
  on public.questions (leetcode_number);

create index if not exists idx_questions_foundational
  on public.questions (stage_id, is_foundational, order_index);
