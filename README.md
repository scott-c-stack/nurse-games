# Chemo Floor Games

Two small phone games made for the nurses on the chemo floor.

- **Chemo Floor Runner** (`runner/`): a hallway runner. Jump, slide, collect snacks, survive the Joint Commission. It has a shared leaderboard.
- **The Elevator's Broken** (`elevator/`): climb the stairwell; there's a break room every 10 floors.

Each game is one `index.html` plus an `art/` folder. Art is made in ChatGPT, and the games are built with Claude.

Play: https://scott-c-stack.github.io/nurse-games/

## Project docs

- [`SECURITY.md`](SECURITY.md): security decisions, accepted risks, and rules for changes.
- [`leaderboard/README.md`](leaderboard/README.md): the Supabase database, its permissions, and migrations.
- `leaderboard/*.sql`: numbered database migrations, already applied. Run them in order only to rebuild the database.
