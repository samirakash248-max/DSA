-- DSA Path: Upgrade Concepts Library with structured lesson fields & categories

alter table public.concepts
  add column if not exists category text not null default 'Foundations',
  add column if not exists why_useful text not null default '',
  add column if not exists worked_example jsonb not null default '{}'::jsonb,
  add column if not exists when_to_use jsonb not null default '[]'::jsonb,
  add column if not exists diagram_type text not null default 'generic';

create index if not exists idx_concepts_category on public.concepts (category);
