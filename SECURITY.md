# Security

Chemo Floor Games is a small recreational project for a group of nurses. This file records the security decisions so future changes, by people or by AI assistants, keep to them.

## Decisions (2026-11-28)

- **One public repository** holds both games and the shared development workflow.
- **No commercial plans.** The games won't be sold or licensed.
- **Never commit** private credentials (passwords, secret or service-role keys, access tokens), personal reference photographs, or sensitive personal information. The game art is cartoon-style and made for the games.
- **The Supabase publishable key and project URL stay in the browser code.** They're public configuration by design; the database permissions are what protect the data.

## Reviews

**2026-11-28, Scott with ChatGPT.**
- **The repository:** all HTML and Markdown sources and the commit history were checked. No private keys, passwords, tokens, service-role keys or database credentials were found.
- **The database:** Row Level Security was already on, with a single insert-only policy. The table grants were broader than needed and were narrowed (`leaderboard/002_least_privilege.sql`).
- **Testing:** the leaderboard function was tested as the anonymous role, permissions were checked with PostgreSQL privilege queries, and a live score submission was tested. No scores were changed or deleted.

The full permission table and the migration history are in [`leaderboard/README.md`](leaderboard/README.md).

## Accepted risk

Scores are sent from the browser, so someone could submit a made-up score or spam entries. Row Level Security protects the existing records, but nothing checks that a score came from real gameplay. For a game among friends, that's accepted. A bad entry gets deleted by hand in the Supabase dashboard. Logins or server-side anti-cheat will be considered only if abuse becomes a real problem.

## Rules for future changes

- Don't widen database permissions or rerun applied migrations. New changes go in a new numbered migration.
- Never put a Supabase **secret** key (`sb_secret_…`) or the service-role key in any file in this repository.
- Before committing new art, check that it's game art and not a reference photo.
