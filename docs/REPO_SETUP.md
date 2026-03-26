# GitHub Setup (Clean Start)

## Current State

- Local git repo exists.
- No remote configured yet.
- No commits yet.

## Step-by-Step

1. Create a new empty GitHub repository (private or public).
2. Copy the repository URL.
3. Run:

```bash
git remote add origin <YOUR_GITHUB_REPO_URL>
git branch -M main
git add .
git commit -m "chore: initialize JoltNoodle Studio monorepo"
git push -u origin main
```

## Recommended Repo Name

- `joltnoodle-mobile-games`

## Branch Strategy

- `main`: stable line
- `feature/<game>-<scope>`: active work branches
- example:
- `feature/meme-dash-core-runner`
- `feature/merge-market-core-grid`
- `feature/parkur-fail-core-movement`

## Commit Convention

- `chore:` tooling or repo structure
- `docs:` planning, logs, specs
- `feat:` new gameplay/system work
- `fix:` bug/regression fixes
