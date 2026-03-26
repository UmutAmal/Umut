# Meme Dash Arena Development Log

## Logging Standard

Each entry must document:

- Exact time and timezone
- Decision context
- Concrete actions
- Commands and outcome summary
- Files changed
- Risks and assumptions
- Explicit next step

## [2026-03-26 15:56:40 +03 +0300] Bootstrap and Repository Audit

### What Was Done

Performed initial local repository inspection before any implementation.
Validated that repository was empty and had no pre-existing code or remote.
Confirmed this is a clean baseline for project setup.

### Commands Run

- `git status -sb && git remote -v`
- Result summary: no commits, no remote configured.
- `ls -la`
- Result summary: only `.git` directory existed.

### Files Changed

- No file changes during this step.

### Why This Step

- Prevent accidental overwrite of unknown state.
- Establish factual baseline for future agents and reproducibility.

### Next Step

- Define shared studio brand and initialize monorepo scaffolding.

## [2026-03-26 15:59:33 +03 +0300] Scope Anchored in Triple-Game Plan

### What Was Done

Recorded that `Meme Dash Arena` is Game 1 in a three-game rollout.
Locked early MVP expectation to low-cost production with no paid backend.
Created this dedicated per-game log as requested.

### Commands Run

- No additional commands beyond setup and file creation.

### Files Changed

- `games/meme-dash-arena/README.md`
- `games/meme-dash-arena/LOG.md`

### Why This Step

- Keeps project history isolated per game.
- Enables clean handoff for future agents without cross-game confusion.

### Next Step

- Create initial Godot project skeleton for core runner prototype.


## [2026-03-26 16:01:26 +03 +0300] Brand rename and IP risk mitigation

### What Was Done
Reviewed naming risk for the studio identity after explicit copyright/trademark concern was raised. The initial candidate name (MemeForge Studio) was flagged as high-risk because active public usage was found. Switched to JoltNoodle Studio to reduce collision risk, updated brand docs, and recorded legal screening notes in docs/LEGAL_IP_CHECK.md. Created original SVG logo assets in-repo to avoid third-party asset copyright issues. This entry exists in game log so future agents working only this game still see cross-project legal decisions.

### Commands Run
- `web.search_query`: searched for "MemeForge" usage and conflict signals.
- `web.search_query`: tested new name candidate "JoltNoodle" on web/App Store/Google Play/GitHub query patterns.
- `date '+%Y-%m-%d %H:%M:%S %Z %z'`: captured deterministic log timestamps.
- `chmod +x scripts/log-step.sh`: enabled executable logging helper.
- `scripts/log-step.sh meme-dash-arena "...": appended standardized log entry for this step.

### Files Changed
- `README.md`
- `docs/BRAND_GUIDE.md`
- `docs/LEGAL_IP_CHECK.md`
- `docs/REPO_SETUP.md`
- `branding/logo-primary.svg`
- `branding/logo-mark.svg`
- `scripts/log-step.sh`
- `games/meme-dash-arena/LOG.md`
- `games/merge-shitpost-market/LOG.md`
- `games/parkur-fail-simulator/LOG.md`

### Why This Step
- Name and asset decisions affect all three game store listings, social handles, and long-term legal risk.
- Early correction is cheap; late correction after release is expensive and can block publishing.

### Next Step
- Start `Meme Dash Arena` Godot project skeleton and log every implementation step in this file.

## [2026-03-26 16:05:26 +03 +0300] Initial monorepo commit finalized

### What Was Done
Created the first root commit to freeze the clean starting state of the studio monorepo. Commit hash: d0b1afe. The commit includes branding assets, legal screening notes, per-game README files, and dedicated per-game LOG files. Repository status was verified clean after commit (git status -sb -> ## main). This gives future agents a deterministic baseline before core gameplay implementation starts.

Commands used in this step:
- git add .
- git commit -m "chore: initialize JoltNoodle Studio monorepo scaffolding"
- git rev-parse --short HEAD
- git status -sb

Files included by commit:
- .gitignore, README.md
- branding/logo-primary.svg, branding/logo-mark.svg
- docs/BRAND_GUIDE.md, docs/LEGAL_IP_CHECK.md, docs/REPO_SETUP.md
- games/*/README.md, games/*/LOG.md
- scripts/log-step.sh

### Commands Run
- `git add .`
- `git commit -m "chore: initialize JoltNoodle Studio monorepo scaffolding"`
- Result summary: root commit created with hash `d0b1afe`.
- `git rev-parse --short HEAD`
- Result summary: returned `d0b1afe`.
- `git status -sb`
- Result summary: clean branch state `## main` after first commit.

### Files Changed
- All initial scaffold files staged in first commit:
- `.gitignore`, `README.md`
- `branding/logo-primary.svg`, `branding/logo-mark.svg`
- `docs/BRAND_GUIDE.md`, `docs/LEGAL_IP_CHECK.md`, `docs/REPO_SETUP.md`
- `games/meme-dash-arena/README.md`, `games/meme-dash-arena/LOG.md`
- `games/merge-shitpost-market/README.md`, `games/merge-shitpost-market/LOG.md`
- `games/parkur-fail-simulator/README.md`, `games/parkur-fail-simulator/LOG.md`
- `scripts/log-step.sh`

### Why This Step
- Locks a reproducible baseline before gameplay code starts.
- Prevents future confusion about pre-existing files and legal/branding decisions.

### Next Step
- Create and commit the `Meme Dash Arena` Godot project skeleton in a dedicated feature branch.

## [2026-03-26 16:14:19 +03 +0300] Studio name reconsideration after user feedback

### What Was Done
User feedback: JoltNoodle was not liked, requested fresh copyright-safe alternatives before GitHub remote setup. Performed rapid public pre-screening across web and app-store indexed pages for a shortlist of new names. Candidate checks included combinations such as BloopMint, MemeRokit, KopukPixel, RoflMatic, ChaosMisket, Failmatik, and others. Also reconfirmed why the previous name MemeForge had been rejected. Outcome: prepared a safer shortlist for user selection, with explicit note that formal trademark databases are still required before release.

Search notes summary:
- MemeForge conflict signal still present on a live web product.
- App Store / Google Play indexed searches returned no obvious direct hits for several new candidates.
- ClipOrbit showed existing social usage; deprioritized.

Next action planned:
- User selects one final studio name.
- Rename repository brand files and handles to final chosen name.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:16:38 +03 +0300] Second naming batch with synthetic candidates

### What Was Done
Ran a second naming batch after user asked for completely new options. Shifted strategy to synthetic and uncommon roots to reduce collision probability. Tested exact phrase queries for studio-form names and app-store-indexed queries where relevant. Working shortlist extracted: Vobrixo Studio, Kliptiva Studio, Mimbloop Studio, Noplico Studio, Roflava Studio, Gobzuu Studio, Zirpanda Studio, Qlopster Studio. Excluded byte-based names due broad collision noise in search results. 

Command/search summary:
- web.search_query exact phrase checks for each "<name> Studio" group.
- web.search_query app index checks with site:apps.apple.com and site:play.google.com for select candidates.
- web.search_query broad non-quoted checks identified noise-heavy roots to avoid.

Risk note:
- This remains preliminary availability screening; formal trademark DB checks are still required before store launch.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:17:00 +03 +0300] Naming constraint updated: Studio suffix not required

### What Was Done
User clarified that the brand name does not need to include the "Studio" suffix. Naming strategy updated to prioritize short standalone root names that can be used directly as publisher identity or combined later with optional suffixes (Games, Labs, Interactive) only if needed per store listing style.

Immediate impact:
- Existing candidate pool will be presented in bare-name form.
- Next shortlist response will avoid forcing a suffix.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:20:20 +03 +0300] Naming criteria tightened for future company branding

### What Was Done
User rejected highly synthetic naming style and requested a more universal, company-grade brand name suitable both for app publishing and future sole proprietorship registration. Naming direction was updated: short, globally pronounceable, professional tone, low-meme in legal identity while keeping meme tone in product branding. Follow-up response will provide cleaner alternatives and include legal caution about formal trademark clearance before launch.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:29:38 +03 +0300] Global legal/name conflict screening for user shortlist

### What Was Done
Performed a cross-market preliminary legal/name screening for the user-provided shortlist: Orynta, Orynta Studios, Irohas, Veritas, Lunar, Lunar Studio, Arcor, Karpuz. Reviewed official trademark-search guidance sources (WIPO, USPTO, EUIPO, UKIPO, TÜRKPATENT portal links) and checked high-signal public usage in app stores and company websites.

High-risk findings observed during screening:
- Veritas: heavy existing usage, including game/app naming and Veritas Technologies trademark claims.
- Lunar / Lunar Studio: many active uses in apps and many existing entities using Lunar Studios naming.
- Arcor: established multinational brand with broad international footprint.

Moderate findings:
- Orynta / Orynta Studios: active business usage found (notably UK Companies House listing and orynta.com).
- Irohas: similarity pressure from I LOHAS (Coca-Cola brand usage) and existing IROHAS-form trademark records in public trademark aggregators.
- Karpuz: descriptive/common word usage in Turkish market with many app names; weak distinctiveness and weak enforceability profile.

Method and caveat:
- This is pre-clearance screening, not legal advice and not a final registrability opinion.
- Formal attorney-led clearance is still required before filing.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:36:39 +03 +0300] Universal naming sweep with global pre-screening

### What Was Done
Executed an additional broad naming pre-screening focused on user requirement: universal, company-grade naming suitable for long-term business use (beyond game publishing). Conducted repeated public web checks and app-store-indexed checks for many candidate roots. Key observation: globally, most short and modern names already show active usage in at least one region or sector (often ecommerce, SaaS, consulting, or newly formed entities). This means absolute uniqueness is rare; practical strategy should prioritize avoiding highly famous/confusing marks and selecting a coined name with lower conflict intensity, then perform formal trademark clearance before filing.

High conflict names from this sweep:
- Veritas, Lunar, Lunar Studio, Arcor (already flagged).
- Many newly tested roots also had active usage (e.g., Alviora, Veranto, Clevora, Novyra, Orelvia).

Lower-intensity candidates from this sweep (relative, not guaranteed):
- Trelvia
- Kalyro
- Torvina
- Lenvora (noting some lexical and domain-sale traces, but no high-profile app-store conflicts found in quick checks)

Final legal caveat:
- Pre-screening is directional only.
- Formal clearance in trademark databases + class 9/41 legal review remains mandatory before launch.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:52:34 +03 +0300] Shortlist legal pre-screen for selected names (9,11,3,12,2,6)

### What Was Done
Processed user-selected name indices from latest shortlist: 9, 11, 3, 12, 2, 6, mapping to Torena, Liora, Lumera, Arvela, Navela, Sorela. Conducted rapid global pre-screening via indexed public sources for app-store collisions, active company usage, and trademark signals.

Key findings by candidate:
- Liora: heavy active app-store usage and multiple trademark signals in public databases.
- Lumera: active app-store usage and repeated trademark signals across classes/owners.
- Torena: existing Google Play app + multiple active business usages.
- Navela: long-running active business usage (marine sector) and additional brand usage.
- Arvela: multiple active company/brand usages in different regions.
- Sorela: multiple active brand/business usages; historical trademark traces also found.

Risk outcome:
- None of the six appears low-risk at quick pre-clearance level.
- Relative ordering for practical selection pressure: Sorela < Arvela < Navela < Torena < Lumera < Liora (left = lower but still risky).

Legal caveat retained:
- This is pre-screening only; formal attorney-led clearance across class 9/41 and jurisdictional scope remains mandatory.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 16:56:05 +03 +0300] User escalation: require strict pre-check before suggestions

### What Was Done
User raised a valid escalation: requested that no candidate should be suggested before meaningful conflict checks. Retrospective assessment: earlier rounds mixed ideation and pre-clearance phases too loosely, which caused low-signal candidates to appear before strict filtering. Corrective rule has now been documented in this step for all future naming iterations: 1) generate longlist, 2) run conflict filters first (app stores + active company web footprint + available trademark signal checks), 3) only then present shortlist. 

Current legal truth stated to user:
- No assistant can provide a legally zero-risk name from web checks alone.
- Practical risk minimization requires official database checks + filing + opposition period handling.

Operational change from this point:
- Future recommendations will be tagged as pre-cleared tier only if they pass baseline conflict filters.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 17:07:54 +03 +0300] User request: 100 names with full elimination

### What Was Done
User explicitly requested full elimination (not pre-screen) and 100 candidates. Recorded critical legal constraint: zero-risk guarantee cannot be truthfully provided via web-only checks; definitive risk position requires official filing workflow, office examination, and opposition timeline. Operational response in this step: provide a 100-name universal/brand-grade candidate set without claiming legal certainty, and state mandatory final legal gate clearly.

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.

## [2026-03-26 17:12:27 +03 +0300] Naming preference updated: Turkish feel + English-compatible

### What Was Done
User clarified naming style preference: names should feel Turkish but remain globally pronounceable in English. This changes generation rules from purely global-coined style to TR-phonetic-compatible structures (clear vowels, easy consonant transitions, no hard Turkish-only characters required in base form).

### Commands Run
- Add exact commands and a short output summary.

### Files Changed
- Add changed file paths.

### Why This Step
- Explain intent and expected impact.

### Next Step
- One concrete follow-up action.
