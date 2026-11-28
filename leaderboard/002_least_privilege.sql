-- Migration 002: least-privilege grants and a hardened hall_of_fame function
-- Applied to Supabase project vgbhtfaemakcyohmzmjy on 2026-11-28 after a security review (Scott + ChatGPT).
-- Already applied to the live database: do NOT run it again there. It is kept here so a new
-- database can be rebuilt by running 001 then 002. Scoring logic is unchanged.
--
-- Why: Supabase gives the anon and authenticated roles all standard privileges on new tables in
-- public by default. Row Level Security already blocked reads, updates and deletes, but the grants
-- were broader than needed. After this, the browser (anon) can only INSERT scores and call
-- hall_of_fame; authenticated users get nothing (the game has no logins).

BEGIN;

REVOKE ALL PRIVILEGES
ON TABLE public.scores
FROM anon, authenticated, PUBLIC;

GRANT INSERT
ON TABLE public.scores
TO anon;

ALTER FUNCTION public.hall_of_fame(text, integer)
SET search_path = pg_catalog, pg_temp;

REVOKE EXECUTE
ON FUNCTION public.hall_of_fame(text, integer)
FROM PUBLIC, authenticated;

GRANT EXECUTE
ON FUNCTION public.hall_of_fame(text, integer)
TO anon;

COMMIT;
