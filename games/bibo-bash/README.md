# Bibo Bash

Independent full-3D rebuild of the former *Chaos Street Arena* — the **golden-template**
project for the Umuty AAA program. Original IP (see `../../docs/CREATIVE_BIBLE.md`).

- **Genre:** 3D slapstick sandbox chaos brawler (landscape, mobile)
- **Engine:** Godot 4.6.2 (`gl_compatibility` renderer, real 3D)
- **Mascot:** Bibo — a rubbery little troublemaker
- **Antagonist:** the Tidy Bots
- **Fantasy:** turn a quiet city block into stylish chaos before the cleanup crew stops you

## Status — Faz 0 (foundation)

Runnable minimal 3D slice built in code from `scripts/main.gd`:
- lit 3D ground, follow camera
- `Bibo` player (`CharacterBody3D`) — move / jump / placeholder punch (shoves props)
- physics props in the `breakable` group
- independent `umuty_engine` addon (SaveBus / LocaleBus / DebugBus), copied — no monorepo symlink

## Architecture target (Faz 1+)

```
scenes/  main/ player/ props/ npc/ ui/     (authored scenes — no monolith)
scripts/ systems/ entities/ data/          (one responsibility per file, <=~400 lines)
tests/   headless smoke + GUT unit tests
assets/  models/ audio/ fonts/ LICENSES/   (free/CC0 only, license-tracked)
```

## Run / verify

```bash
# headless import + boot check
godot --headless --path . --quit-after 2
# desktop play
godot --path .
```
