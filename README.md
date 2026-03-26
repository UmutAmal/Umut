# JoltNoodle Studio Monorepo

This repository is the single source of truth for three mobile games:

1. `Meme Dash Arena`
2. `Merge Shitpost Market`
3. `Parkur Fail Simulator`

The repo is designed for low-cost production:

- Engine target: `Godot` (free, open-source)
- Initial publishing cost only:
- Google Play: one-time registration fee
- Apple Developer Program: annual membership fee
- No paid backend or paid art pipeline in MVP phase

## Brand Identity

- Studio name: `JoltNoodle Studio`
- Publisher handle candidate: `joltnoodle-studio`
- Logo files:
- `branding/logo-primary.svg`
- `branding/logo-mark.svg`

## Repository Layout

```text
branding/                      -> Logo and visual identity assets
docs/                          -> Strategy, setup, and detailed progress logs
games/meme-dash-arena/         -> Game 1 files + dedicated LOG.md
games/merge-shitpost-market/   -> Game 2 files + dedicated LOG.md
games/parkur-fail-simulator/   -> Game 3 files + dedicated LOG.md
scripts/                       -> Helper scripts (including logging helper)
```

## Logging Policy (Important)

Every meaningful step must be written to each game's own log file:

- `games/meme-dash-arena/LOG.md`
- `games/merge-shitpost-market/LOG.md`
- `games/parkur-fail-simulator/LOG.md`

Every entry must include:

- Date + time + timezone
- What was done
- Why it was done
- Files changed
- Commands run (and result summary)
- Next step

Use `scripts/log-step.sh` to append a standardized entry to a specific game log.

## GitHub Clean Start

This local repo currently has no remote. To connect GitHub:

```bash
git remote add origin <YOUR_GITHUB_REPO_URL>
git branch -M main
git add .
git commit -m "chore: initialize JoltNoodle Studio monorepo"
git push -u origin main
```

If you want:
- one monorepo for all three games, keep this structure.
- one repo per game, we can split later without losing history.
