# Leaderboard database (Supabase)

The shared leaderboard for Chemo Floor Runner lives in a Supabase (Postgres) project. The games talk to it straight from the browser with the **publishable key**, which is designed to be public. The database itself decides what that key is allowed to do.

## Migrations

Run these in order in the Supabase SQL Editor to rebuild the database from nothing. Both are **already applied** to the live project, so don't run them again there.

| File | What it does | Applied |
|---|---|---|
| `001_create_leaderboard.sql` | Creates the `scores` table with checks, turns on Row Level Security, adds the insert-only policy and the `hall_of_fame` function | 2026-11-28 |
| `002_least_privilege.sql` | Removes Supabase's broad default grants, so the browser can only add scores and call `hall_of_fame`; pins the function's `search_path` | 2026-11-28 |

Any future database change goes in a new numbered file (`003_…sql`). Don't edit the old ones: they record what was actually run.

## Design

- **`public.scores`**: one row per submitted score. The columns are `created_at`, `game` (`runner` or `elevator`), `name` (1–16 characters), `score` (0–100,000) and `nurse` (the character played). The database rejects anything outside those limits.
- **`hall_of_fame(p_game, p_limit)`**: returns each player's best score for a game, highest first, up to 50 rows. Names match regardless of capital letters. It's `SECURITY DEFINER`, so it can read the table even though the browser can't.
- **The game's calls:**
  - `POST /rest/v1/scores` with the `Prefer: return=minimal` header. That header is required, because the browser isn't allowed to read rows back.
  - `POST /rest/v1/rpc/hall_of_fame`

  The key goes in the `apikey` header only.

## Permissions (verified 2026-11-28)

| Permission | anon (the browser) | authenticated |
|---|---|---|
| Insert scores | Allowed | Denied |
| Read raw scores | Denied | Denied |
| Update scores | Denied | Denied |
| Delete scores | Denied | Denied |
| Truncate table | Denied | Denied |
| Execute `hall_of_fame` | Allowed | Denied |

## Running it

- **Removing a bad or joke entry:** Supabase dashboard → Table Editor → `scores` → select the row → Delete. The dashboard uses an admin role, so this works even though the browser can't delete.
- **Pausing:** free Supabase projects pause after about a week of low activity. The game keeps working with the leaderboard hidden. Click **Resume project** in the dashboard to bring it back.

## Before the next database change

- **Changing what `hall_of_fame` returns** (for example, adding the planned "level reached" column) means dropping and re-creating the function. That resets its grants and its `search_path`, so the new migration must repeat the `ALTER FUNCTION … SET search_path`, `REVOKE … FROM PUBLIC, authenticated`, and `GRANT EXECUTE … TO anon` lines from 002.
- **Adding a column to `scores`** needs no new grant. Insert privileges apply to the whole table.
- **After any change,** re-check the permissions table above and test one live score submission.
