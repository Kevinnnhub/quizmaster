-- QuizMaster — database schema
-- Run this once in the Supabase SQL Editor (Project → SQL → New query).
-- After this completes successfully, run seed.sql.

-- =============================================================
-- Tables
-- =============================================================

create table if not exists categories (
  id   serial primary key,
  name text not null unique
);

create table if not exists questions (
  id             serial primary key,
  category_id    int    not null references categories(id) on delete cascade,
  question_text  text   not null,
  option_a       text   not null,
  option_b       text   not null,
  option_c       text   not null,
  option_d       text   not null,
  correct_option char(1) not null check (correct_option in ('A','B','C','D')),
  difficulty     text   not null default 'medium'
                 check (difficulty in ('easy','medium','hard'))
);

create table if not exists scores (
  id              serial primary key,
  player_name     text not null,
  score           int  not null check (score >= 0),
  total_questions int  not null check (total_questions > 0),
  category_id     int  references categories(id) on delete set null,
  created_at      timestamptz not null default now()
);

-- =============================================================
-- Indexes
-- =============================================================

create index if not exists idx_questions_category on questions(category_id);
create index if not exists idx_scores_score_desc  on scores(score desc);
create index if not exists idx_scores_created_at  on scores(created_at desc);

-- =============================================================
-- Row Level Security
-- The anon key is what the Flutter app uses. We allow:
--   - public SELECT on categories, questions, scores
--   - public INSERT on scores (so anyone can save a score)
-- and nothing else.
-- =============================================================

alter table categories enable row level security;
alter table questions  enable row level security;
alter table scores     enable row level security;

drop policy if exists "public read categories" on categories;
drop policy if exists "public read questions"  on questions;
drop policy if exists "public read scores"     on scores;
drop policy if exists "public insert scores"   on scores;

create policy "public read categories" on categories
  for select using (true);

create policy "public read questions" on questions
  for select using (true);

create policy "public read scores" on scores
  for select using (true);

create policy "public insert scores" on scores
  for insert with check (true);
