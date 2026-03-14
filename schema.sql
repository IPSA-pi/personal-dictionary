-- Personal Dictionary Schema
-- Run this in the Supabase SQL editor to set up the database.
-- Migration order matters: create parents before children, backfill before adding NOT NULL.

create extension if not exists "uuid-ossp";

-- ============================================================
-- 1. DICTIONARIES (Collections)
-- ============================================================
create table if not exists public.dictionaries (
  id          uuid primary key default uuid_generate_v4(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  name        text not null,
  slug        text not null,               -- URL-safe identifier, e.g. "react-hooks"
  description text,
  icon        text not null default '📖', -- emoji
  created_at  timestamptz not null default now(),
  unique (user_id, slug)                   -- slugs are unique per user
);

create index if not exists dictionaries_user_id_idx on public.dictionaries(user_id);

alter table public.dictionaries enable row level security;

create policy "Users can manage own dictionaries"
  on public.dictionaries for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- 2. WORDS TABLE
-- ============================================================
create table if not exists public.words (
  id               uuid primary key default uuid_generate_v4(),
  user_id          uuid not null references auth.users(id) on delete cascade,
  dictionary_id    uuid not null references public.dictionaries(id) on delete cascade,
  term             text not null,
  definition       text not null,
  example          text,
  tags             text[] default '{}',
  -- SRS Tracking
  repetition_count int not null default 0,
  ease_factor      float not null default 2.5,
  interval         int not null default 0,
  next_review_at   timestamptz not null default now(),
  last_reviewed    timestamptz,
  created_at       timestamptz not null default now()
);

create index if not exists words_dictionary_id_idx on public.words(dictionary_id);
create index if not exists words_next_review_idx   on public.words(next_review_at);
create index if not exists words_search_idx
  on public.words using gin(to_tsvector('english', term || ' ' || definition));

alter table public.words enable row level security;

-- RLS goes through the parent dictionary so future sharing works correctly
create policy "Users can manage words in own dictionaries"
  on public.words for all
  using (
    dictionary_id in (
      select id from public.dictionaries where user_id = auth.uid()
    )
  )
  with check (
    dictionary_id in (
      select id from public.dictionaries where user_id = auth.uid()
    )
  );

-- ============================================================
-- 3. MIGRATION (if upgrading from single-table schema)
-- Run these in order on an existing database.
-- ============================================================

-- Step 1: Create a default collection for each existing user
-- INSERT INTO public.dictionaries (user_id, name, slug, icon)
-- SELECT DISTINCT user_id, 'My Dictionary', 'my-dictionary', '📖'
-- FROM public.words;

-- Step 2: Backfill dictionary_id on existing words
-- ALTER TABLE public.words ADD COLUMN IF NOT EXISTS dictionary_id uuid;
-- UPDATE public.words w
-- SET dictionary_id = d.id
-- FROM public.dictionaries d
-- WHERE d.user_id = w.user_id;

-- Step 3: Enforce NOT NULL after backfill
-- ALTER TABLE public.words ALTER COLUMN dictionary_id SET NOT NULL;
-- ALTER TABLE public.words ADD CONSTRAINT words_dictionary_id_fkey
--   FOREIGN KEY (dictionary_id) REFERENCES public.dictionaries(id) ON DELETE CASCADE;

-- Step 4: Drop old RLS policies and replace with the new one above
-- DROP POLICY IF EXISTS "Users can view own words"   ON public.words;
-- DROP POLICY IF EXISTS "Users can insert own words" ON public.words;
-- DROP POLICY IF EXISTS "Users can update own words" ON public.words;
-- DROP POLICY IF EXISTS "Users can delete own words" ON public.words;
