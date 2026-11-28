-- Migration 001: create the leaderboard (table, RLS insert policy, hall_of_fame function)
-- Applied to Supabase project vgbhtfaemakcyohmzmjy on 2026-11-28. Kept exactly as run.
-- On its own this leaves Supabase's default table grants in place; migration 002 narrows them. Always run 001 then 002.


-- 1. The table: one row per submitted score.
create table if not exists public.scores (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  game       text not null check (game in ('runner', 'elevator')),
  name       text not null check (char_length(btrim(name)) between 1 and 16),
  score      integer not null check (score between 0 and 100000),
  nurse      text not null default '' check (char_length(nurse) <= 20)
);

-- 2. Security: browsers may ADD scores, nothing else (no reading raw rows, no edits, no deletes).
alter table public.scores enable row level security;
drop policy if exists "anyone can add a score" on public.scores;
create policy "anyone can add a score" on public.scores
  for insert to anon with check (true);
grant insert on public.scores to anon;

-- 3. The Hall of Fame: each player's best score for a game, highest first.
--    "security definer" lets it read the table even though browsers can't read it directly.
create or replace function public.hall_of_fame(p_game text, p_limit integer default 10)
returns table (player text, points integer, nurse text, played_on date)
language sql stable security definer set search_path = public
as $$
  select b.name, b.score, b.nurse, (b.created_at at time zone 'America/New_York')::date
  from (
    select distinct on (lower(btrim(s.name))) btrim(s.name) as name, s.score, s.nurse, s.created_at
    from public.scores s
    where s.game = p_game
    order by lower(btrim(s.name)), s.score desc, s.created_at
  ) b
  order by b.score desc, b.created_at
  limit least(greatest(p_limit, 1), 50);
$$;
grant execute on function public.hall_of_fame(text, integer) to anon;

-- To remove a bad entry: Table Editor > scores > select the row > Delete.
