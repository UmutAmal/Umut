# Umuty Single Source Of Truth

Last updated: 2026-11-20

## Decision

The single source for Umuty is the GitHub repository:

`https://github.com/UmutAmal/Umut`

(Confirmed as the configured `origin` remote.)

The repository is the canonical place for:

- source code
- Godot project source files
- original SVG/vector assets
- original/generated-internal audio source data
- store metadata source files
- QA tooling under `tools/`
- legal/provenance manifests
- the running work log, `docs/KALAN_ISLER.md`

There is no per-game `LOG.md` in this repository. Work is logged in
`docs/KALAN_ISLER.md`, and only its **last section** describes the present
state; earlier sections are historical record.

GitHub remains the single online home, but not every byte belongs in normal Git commits. Generated build caches and platform binaries are either regenerated from source or published as GitHub Release assets.

## Repository Shape This Document Assumes

- Eleven games live directly under `games/<slug>/`, each one a standalone
  Godot project whose `project.godot` sits at that level. There is **no**
  `games/<slug>/godot/` level any more; that layout belongs only to the four
  retired games under `games/Eski/`.
- Verify the list with `ls games/`.

## Why This Split Still Counts As One Source

Everything is under the same GitHub repository identity:

- Git repository: source of truth for editable source and manifests.
- GitHub Releases: source of truth for packaged APK, iOS export archives, QA bundles, and other build outputs when we intentionally publish them.
- Local build directories: disposable working cache only.

This keeps the project recoverable from one online location without damaging Git history with giant generated files.

## GitHub Limits We Must Respect

Official GitHub guidance says repository `.git` on-disk size should stay manageable, large generated files should be outside Git, and single Git objects are blocked at 100 MB. GitHub also recommends Git LFS for binary files.

Reference: https://docs.github.com/en/enterprise-cloud@latest/repositories/creating-and-managing-repositories/repository-limits

Git LFS is available but has free quota limits. On GitHub Free, the included LFS quota is 10 GiB storage and 10 GiB monthly bandwidth, so we should not casually put every generated binary in LFS.

Reference: https://docs.github.com/en/billing/concepts/product-billing/git-lfs

GitHub Releases can hold build packages. Official GitHub docs state each release asset must be under 2 GiB, with up to 1000 assets per release and no total release size or bandwidth limit.

Reference: https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases

## What Goes Into Git

Commit these:

- `README.md`, `CODEX_MASTER_PLAN.md`, `docs/`, `store/`
- `branding/`
- `assets/source/` and `assets/manifest/`
- `audio/source/`, curated `audio/rendered/` runtime sounds, and `audio/manifest/`
- `shared/`
- `tools/` — the QA, asset, content, and store tooling
- `scripts/`
- `games/<slug>/` source files except the generated caches and builds listed
  below: `project.godot`, `export_presets.cfg`, `scenes/`, `scripts/`,
  `addons/`, `assets/`, `tests/`, `store/`, `THIRD_PARTY_LICENSES.txt`, and
  the per-game `data/`, `docs/`, `locale/`, `shaders/`, `tools/` directories
  where a game has them
- `games/<slug>/README.md` where one exists (four games have one today:
  `aurora-2048`, `bibo-bash`, `night-hunt`, `okey-classic`)

`export_presets.cfg` is deliberately tracked so its non-secret content is
versioned. Signing passwords go into environment variables, never into that
file.

## What Does Not Go Into Git

Do not commit these. The authoritative list is `.gitignore`; this section
explains the groups.

Generated engine and build output:

- `**/.godot/`, `**/.import/`
- `games/*/android/build/`, `games/*/android/.build_version`
- `games/*/build/`, `**/build/`, `**/dist/`, `**/tmp/`
- `*.apk`, `*.aab`, `*.ipa`
- `*.xcarchive`, `*.xcframework/`, `*.dSYM/`
- `release-artifacts/`, `release-manifests/`, `.tmp-frames/`
- `.qa-work/` (QA scratch area, including the Godot run lock) and
  `docs/qa/diffs/`

Credentials and signing keys — second line of defence behind the rule that
secrets are never written into tracked files:

- `*.keystore`, `*.jks`, `*.p12`, `*.pfx`, `*.pem`, `*.key`, `*.cer`
- `*.mobileprovision`
- `google-services.json`, `GoogleService-Info.plist`
- `service-account*.json`, `*-credentials.json`
- `.env`, `.env.*`, `secrets.*`

The downloaded asset-curation library — roughly 2.2 GB of raw packs:

- `assets/kenney/`, `assets/quaternius/`, `assets/quaternius_glb/`

These are a curation source, not shipped assets. The Quaternius QAL v1.0
§3(a) terms forbid redistributing the assets as assets, and the size alone
would damage the repository.

One-off QA probes dropped at a project root (`games/*/_*.gd`) are also
ignored, because they otherwise leak into the exported APK.

Everything above is generated, heavy, unstable, reproducible, or legally
restricted. If a build package matters, put it in a GitHub Release with a
checksum manifest.

## Recovery Rule

A clean machine should be able to recover the project by:

1. Cloning `https://github.com/UmutAmal/Umut`.
2. Installing Godot, Xcode, and the Android SDK locally.
3. Re-importing each game's assets before running anything, because Godot
   reads `.godot/imported/` at runtime and that cache is not in Git.
4. Downloading optional GitHub Release build packages only when needed.
5. Running `python3 scripts/check_single_source_ready.py`.

Re-downloading `assets/kenney/` and `assets/quaternius*/` is only needed for
asset curation work, not to build or run the games.

## Required Gate Before Push

Run this before pushing source:

```sh
python3 scripts/check_single_source_ready.py
```

The check fails if source-control candidates include files at or above
GitHub's 100 MB hard limit or if dangerous generated paths are not ignored.
Last run on 2026-11-20: passed, over 17096 source candidates.

Known limitation: the script's `expected_ignored` self-test still names paths
from the retired layout (`games/meme-dash-arena/godot/...`,
`games/chaos-street-arena/godot/...`). Those paths no longer exist, and the
assertion passes only because `.gitignore` patterns still match them. The
size check and the dangerous-path scan do cover today's layout, since they
match on `/build/` and `/.godot/` anywhere in the path.
