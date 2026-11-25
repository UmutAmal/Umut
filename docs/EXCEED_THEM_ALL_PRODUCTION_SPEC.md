# EXCEED THEM ALL — Umuty Master Production Spec

Date: 2026-07-01
Owner: Umut Amal (umutamal@hotmail.com)
Author role: Creative + Production Director
Scope: The 4 Umuty games, benchmarked against their genre winners.

| Umuty game | Repo path | Genre | Boss to beat |
|---|---|---|---|
| Bibo Bash | `games/bibo-bash` | 3D physics/ragdoll party brawler | Stumble Guys, Party Animals |
| Meme Dash Arena | `games/meme-dash-arena` | Endless / lane runner | Subway Surfers, Temple Run 2 |
| Merge Shitpost Market | `games/merge-shitpost-market` | Merge-2 puzzle + story meta | Gossip Harbor, Travel Town |
| Parkur Fail Simulator | `games/parkur-fail-simulator` | Fail / ragdoll obstacle platformer | Stumble Guys, Human Fall Flat |

Engine: Godot, shared code lives in `umuty_engine` addon (already present at `games/bibo-bash/addons/umuty_engine`). Asset policy: CC0/OFL or repo-authored only (per `docs/SINGLE_SOURCE_OF_TRUTH.md` and the production principles — no real memes, brands, likenesses, or unclear "no-copyright" packs).

This document is a battle plan, not a mood board. Every target is checkable.

---

## 1. HONEST CEILING — what free assets buy you vs. what beating the charts costs

### The blunt truth

**Game-FEEL and JUICE do not need money. Top-chart VISUAL FIDELITY does.**

The teardowns repeatedly show that the mobile leaders (Stumble Guys, Ragdoll 3D, most merge clones) do **not** win on raw art fidelity — they win on animation systems, feedback stacking, content volume, and live-ops cadence. Party Animals and Fall Guys *do* win on fidelity (fur shading, GI lighting, bespoke character animation), but they are the exceptions and they had multi-million-dollar art budgets and years.

So there are two separable ceilings:

**Ceiling A — Game feel / systems (FREE, we own this):**
Active-ragdoll physics, input buffering, hitstop, screen shake, camera FOV kick, particle bursts, squash-and-stretch, adaptive audio mixing, live-ops event framework, battle pass, procedural level stitching, clip export. **All of this is code + tuning.** It costs zero dollars and it is exactly where the cheap clones are weakest. This is where the AI (me) delivers the most, fastest.

**Ceiling B — Visual fidelity (COSTS MONEY above a point):**

| Investment level | What it looks like | Cost | Effort | Where it lands vs. field |
|---|---|---|---|---|
| **Stay free (CC0/OFL + authored SVG/primitive + procedural VFX)** | "Clean competitive indie." Cohesive flat/gradient-shaded look, strong palette discipline, heavy juice hiding modest meshes. Reads fine at thumbnail size. | $0 | AI can build most of it. Weeks of tuning. | **Beats the bottom 60% of the field** (hypercasual clones, .io ragdolls, thin merge clones). **Loses the side-by-side to Stumble Guys/Travel Town/Gossip Harbor** on character warmth. |
| **Commercial AI-art tool** (e.g. paid image gen for 2D board items, skins, character sheets, backgrounds; NOT for 3D rigs) | "Polished casual." 512px board items with AO/rim, varied skins, illustrated backgrounds, marketing/store art. Matches merge/runner 2D bar. | ~$20–60/mo per seat | AI can drive generation + integration. Heavy human curation for consistency + IP-safety. | **Reaches parity with Travel Town / mid-tier runners on 2D surfaces.** Still short of bespoke character animation. **IP/licensing risk must be legally cleared** — output provenance and training-data terms per your `docs/LEGAL_IP_CHECK.md` policy. |
| **Contract pro artist** (character designer + 2D/3D animator, part-time) | "Store-featurable." Bespoke mascot with real personality, Spine/skeletal rigs, fur/soft shading on hero skins, cohesive world art. | ~$3k–8k per game for a hero character + 6–8 rig states + a skin line; ~$25k–60k/game to fully match Party Animals-tier across content | Months per game. Human-led, AI assists pipeline. | **This is the only path to genuinely out-looking Party Animals/Fall Guys.** Not required to out-perform the mobile leaders on revenue. |

### The recommendation (cost/benefit)

1. **Do not spend on art to launch.** Ship Ceiling-A game feel on free/authored assets first. A juiced free game beats an un-juiced expensive one, and the teardowns prove feel is where clones die.
2. **Spend art money on exactly ONE thing per game: the mascot.** The single highest-ROI art dollar is a memeable, silhouette-readable hero character (Bibo, the Meme Dash runner archetypes, the Merge story cast, the Parkur mascot). The teardowns are unanimous: *the character is the IP.* A great mascot on modest stages beats generic mascots on great stages. Budget: **one pro character designer + one animator, ~$3k–8k per game hero, sequenced one game at a time.**
3. **Use a commercial AI-art tool for the 2D "volume" surfaces** (merge board items, runner skins, store screenshots, season theming) — ONLY after a lawyer signs off on the tool's commercial-use + indemnity terms and you log provenance per repo policy. This closes the 2D fidelity gap cheaply. Do **not** use AI gen for anything that could reproduce a real brand/face/character.
4. **Never buy 3D character rigs from asset stores** as your identity — it makes you look like every other clone and creates provenance risk. Authored-in-Godot primitives + great shading + great animation is a stronger, safer identity.

**Net:** ~$0 to reach "clean competitive indie that out-feels the field." ~$15k–35k total (mascot art across 4 games + one AI-art seat + legal review) to reach "polished casual that out-looks the mobile leaders on the surfaces players actually screenshot." Party-Animals-tier fidelity ($100k+) is not on the critical path to winning.

---

## 2. THE UNIVERSAL QUALITY BAR

Every one of the 4 games must pass ALL of these before a build is called "better than the field." These are gates, not aspirations. Where a number is device-dependent, the reference device is **mid-tier Android, Snapdragon 6-series, 60fps target**.

### 2.1 Visual bar (checkable)
- [ ] **Locked frame rate:** 60fps sustained on the reference device with the maximum on-screen entity count (32 characters for Bibo/Parkur; full obstacle+particle load for Meme Dash; full board + VFX for Merge). Dynamic resolution scaling allowed; frame drops below 55fps for >1% of a session = fail.
- [ ] **One dramatic key light + rim separation:** every scene has a single strong directional key, a warm/cool rim on the hero for silhouette pop, baked AO/GI or SSAO, and soft contact shadows. Flat unlit = fail.
- [ ] **Per-theme color grade:** each world/stage/season has a distinct LUT or color-grade; bloom on highlights only.
- [ ] **Locked palette:** 3–4 hero colors + one consistent "danger/lethal" accent color used nowhere else. Hazards must be parseable in **<200ms**.
- [ ] **Thumbnail readability:** hero + primary interactable read clearly at 120px (store-icon size). If you can't tell what it is at thumbnail size, it fails.
- [ ] **Everything animates:** no static PNG/mesh for a character or a primary interactable. Idle motion on anything the player looks at (breathing, wobble, blink, drift).

### 2.2 Content bar (per-game numbers in §3; universal minimums here)
- [ ] Launch content is **visibly not thin** vs. the named boss (specific counts in §3).
- [ ] A **publicly visible 3-month content roadmap** exists at launch.
- [ ] A **data-driven live-ops event framework** ships day one: a designer can configure and release a new themed event from JSON/config **without an engine change or client update** (hot-swappable theme LUT, reward table, banner, obstacle/skin swaps).
- [ ] **Battle pass** (free + premium track) present at launch.

### 2.3 Gameplay-feel bar (universal, see playbook §4 for implementation)
- [ ] **Input-to-animation latency < 2 frames** (~33ms) and **end-to-end input latency < 50ms**, measured, gated in CI perf smoke.
- [ ] **Input buffering** ~120–150ms on the primary verb (jump/grab/swipe/merge-drag) so slightly-early inputs still land.
- [ ] **Coyote time** (~80–120ms) wherever there's a ledge/landing (Bibo, Parkur, Meme Dash).
- [ ] **The full impact stack fires on every meaningful hit** from a single impulse value (see §4.1): hitstop + screen shake + zoom/FOV kick + squash-stretch + particle puff + layered SFX + haptic.
- [ ] **Hitstop 40–120ms** scaled by impulse; **trauma-based (amplitude²) screen shake** that decays; never on trivial events.
- [ ] **Losing is funny, fast to retry:** <1s re-attempt/respawn, and a slow-mo replay/"so close" read on failure.

### 2.4 Audio bar (universal)
- [ ] **Layered, pitch-varied SFX:** every core verb has ≥3 randomized layers with pitch variation so it never repeats-fatigues.
- [ ] **Progression-encoded pitch:** where there's a chain/combo (Merge tiers, runner combo, brawl streak), pitch/brightness rises with progress so progress is *audible*.
- [ ] **Adaptive music:** intensity shifts by phase (calm → frantic final / low-tier → high-tier), music ducks under big impacts, victory sting + comedic fail sting.
- [ ] **Gibberish/mumble VO or character barks** on key beats (grab/fall/KO/jump/merge/order-complete) — localization-free comedy, cheap to produce.
- [ ] **Haptics paired to audio:** distinct, short patterns per event class. Merge clones and ragdoll toys skip haptics — free differentiation.
- [ ] **UI SFX on every button/reward.**

### 2.5 Story / meta bar (universal)
- [ ] **A memeable, silhouette-distinct mascot/roster** is the brand. Clips must be identifiable as *ours* at a glance.
- [ ] **Season-themed worlds**, not a linear plot campaign (except Merge, which additionally needs an episodic story — see §3.3).
- [ ] **Meta-progression scaffolding:** account level, daily login streak, daily/weekly challenges feeding the pass, a trophy/mastery ladder, a collection album.
- [ ] **A social surface:** friend leaderboards at minimum; party/clubs where the genre rewards it.
- [ ] **One-tap vertical (9:16) clip export** of the highlight/fail moment, auto-slow-mo'd, branded frame, native share to TikTok/Reels/Shorts. This is a launch feature, not a fast-follow — it is the cheapest UA in every one of these genres.

### 2.6 Accessibility / onboarding bar (universal)
- [ ] Interactive tutorial delivers the core dopamine loop in **≤ first 3 minutes** (first game: 30s to first "win/merge/qualify").
- [ ] One-handed mode; colorblind-safe hazard telegraphing; adjustable haptics/shake intensity.
- [ ] Difficulty front-loads easy readable content; first stage is near-unloseable.

---

## 3. PER-GAME CONTENT TARGETS

Numbers are **launch minimums to not read as thin** against the named boss, plus the sustaining cadence. "SFX cues" = distinct sound families before pitch/layer variants.

### 3.1 Bibo Bash — 3D party brawler
Boss: Stumble Guys (~17.3M MAU, 60+ maps, 1000s of skins, monthly seasons).

| Dimension | Launch target | Sustaining cadence |
|---|---|---|
| Stages | **20–30** across 4 mode families: knockout race, ragdoll melee arena, co-op physics sandbox, dismount/score | +1 stage or mode every 6–8 weeks |
| Mode families | **4** at launch | — |
| Playable characters | **8–15** with distinct silhouettes (Bibo = flagship) | new character per season |
| Launch cosmetics | **40–60** (skins/emotes/victory anims/trails) | 8–12 per ~4-week season via battle pass |
| Story beats | Light — **1 comedic tournament framing** + per-season world theme (no plot campaign) | 1 season theme / ~4–6 wks |
| Music tracks | **6–8** (menu, 3–4 stage themes by phase-intensity, victory, fail) | +1 per new world |
| SFX cue families | **25–30** (grab, punch, KO, throw, land, hazard tells, crowd, UI, win, fail…) each ≥3 layers | +2–3 per season |
| Bots | Invisible bot-backfill so lobbies never wait | — |

### 3.2 Meme Dash Arena — endless/lane runner
Boss: Subway Surfers (monthly World Tour, ~50 characters, ~50 boards).

| Dimension | Launch target | Sustaining cadence |
|---|---|---|
| World biomes | **8–12** distinct themes | new themed event every 2–4 wks |
| Characters | **25–40** meme-archetype runners (each unique idle/run/jump/roll/trip-fall + voice bark + emote) | 2–3 per monthly season |
| Boards / mounts | **25–40** | 1–2 per season |
| Modes | **4:** endless, timed challenge, weekly boss, daily gauntlet | — |
| Level chunks | **150+** hand-authored, difficulty-tagged, validated (min reaction window ≥0.5s at current speed, no impossible walls) | +20–30 per season |
| Story beats | Light "meme lore" framing + monthly season theme; a customizable hub "Feed" | 1 season theme/mo |
| Music tracks | **8–10** (per-world adaptive stems + boost mix + boss + menu + victory) | +1 per world |
| SFX cue families | **20–25** (swipe/roll/jump/coin/near-miss/crash/boost/magnet/UI + comedic stingers: airhorn, record-scratch, "bruh") each pitched/layered | +2 per season |

### 3.3 Merge Shitpost Market — merge-2 + story
Boss: Gossip Harbor (~$650M/2025), Travel Town (clean UX). **Adopt board-based energy-merge core + episodic story-meta (Gossip Harbor formula).**

| Dimension | Launch target | Sustaining cadence |
|---|---|---|
| Chain items | **250–400** across **20–30 generators** (each new generator teaches exactly ONE new tier; 5-step chains, silhouette-readable at thumbnail) | +1 generator line per drop |
| Restoration tasks | **60–100** discrete restoration/decoration areas | steady weekly |
| Named animated characters | **12–20**, each on a skeletal rig (Spine/DragonBones-style), **6+ emote states**, blink/idle/lip-flap, full-body story-reaction poses | +1–2 per arc |
| Story | **Episodic weekly-chapter soap opera** (cliffhangers as UA fuel) + tangible restoration scene with parallax reveals — **fuse both metas** | weekly chapter drop |
| Event templates | **≥3** ready to rotate (merge-a-thon points race, collection/gacha board, decoration event) on 3–4 day cycles | rotate continuously |
| Battle pass | **30-tier**, refreshing biweekly + daily login ladder | biweekly |
| Monetization surfaces | Energy economy (generous first ~30–45 min, then gated w/ ad + idle-regen valve), starter pack, VIP/club daily-energy subscription | offer walls on stall/board-full |
| Decor choice | **2–3 style options per restored area** (makeover choice — hard-currency sink) | per area |
| Music tracks | **4–6** cozy loopable per-theme beds | +1 per theme |
| SFX cue families | **15–20** incl. **pitch-rising merge tier system**, order-complete cascade, level-up, generator pop, character voice stingers | — |

### 3.4 Parkur Fail Simulator — fail/obstacle platformer
Boss: Stumble Guys + Human Fall Flat (physics comedy + UGC).

| Dimension | Launch target | Sustaining cadence |
|---|---|---|
| Handcrafted courses | **40–60** | new themed season every 4–6 wks (12–13/yr) |
| Modes | **4–6:** 32-player knockout race, solo no-checkpoint climb (Only-Up/Getting-Over-It crowd), team relay, survival gauntlet, time-trial, build-the-trap troll mode | + LTMs weekly |
| Character skins | **150+** with battle-pass drip | drip per season |
| Emotes / celebrations | **30+** | +per season |
| Single-player campaign | **Mascot-driven fail-comedy campaign** with light narrative arcs (white-space vs. all competitors) — target **~20 scripted "so close" setpieces** at launch | +chapters |
| UGC | Level/course editor + curated community rotation at/shortly after launch | community-driven |
| Music tracks | **6–8** (per-season theme + final-stretch intensifier + victory/qualify/eliminate stingers) | +1 per season |
| SFX cue families | **20–25** (force-scaled impacts, comedic foley: whoosh/boing/slide-whistle, per-limb ragdoll collision, announcer VO lines, crowd "oooh") each layered/randomized | +2 per season |

**Cross-game shared minimum:** each game ships with the universal §2 bar, one-tap clip export, a battle pass, and a live-ops event config framework — all built once in `umuty_engine`.

---

## 4. GAMEPLAY-FEEL PLAYBOOK (build once in `umuty_engine`, reuse across all 4)

These are concrete systems, with numbers, to implement as shared modules under `games/*/addons/umuty_engine` (promote the existing Bibo Bash copy to a shared submodule). Every game consumes the same modules; only the tuning tables differ.

### 4.1 `ImpactFeedback` event bus (the core of "juice")
One function: `emit_impact(impulse, position, tags)`. From a single `impulse` scalar it drives ALL channels so designers tune everything from one number:
- **Hitstop:** freeze 40–120ms, `lerp(40,120, clamp(impulse/IMPULSE_MAX))`. (Merge: 50–80ms. Runner crash: 70–90ms. Merge order-complete: no freeze, use cascade instead.)
- **Screen shake:** trauma-based; `shake = trauma²`, trauma += `impulse * k`, decays ~1.5/sec, Perlin offset, amplitude 2–8px capped. Gentle "settle" (2–4px) for soft events; real shake reserved for KO/crash/level-up.
- **Zoom / FOV kick:** brief punch-in (2D) or FOV +8–15° on launch/boost, ease back over ~200ms.
- **Squash-and-stretch:** overshoot to 1.15x then elastic settle on merges/landings/pops; compress ~15% on land then spring back.
- **Particle puff:** additive, short-lived (<400ms), pooled. Shockwave ring + 8–15 sparkles; escalate to confetti/god-rays on high-value events.
- **SFX:** fire the matching layered cue (see 4.4), pitch scaled by impulse/tier.
- **Haptic:** distinct pattern per tag class.
- **Optional slow-mo:** on kills/near-miss/spectacular fail (timescale ~0.4x for 300ms + whoosh).

Deliverable gate: designers can retune the entire feel of a hit by editing one impulse curve, no code.

### 4.2 `ActiveRagdoll` (Bibo + Parkur)
- PD / muscle-controller joint drives. Per-bone drive **stiffness curve**: high while standing/intent, ramps to low on collision so the body **resists then flops**.
- Blend authored keyframe "intent" poses onto the sim with per-bone weight that **drops on collision** and blends back over **4–8 frames** (not instant).
- Hands/feet snap to authored targets (IK foot-planting, procedural grab) so it looks alive standing, floppy on hit.
- Secondary motion: jiggle bones, cloth, ears/tails.
- Tuned on the reference device at 60fps with 16–32 bodies.
- This is the single biggest differentiator vs. stiff mobile clones AND cheaper to run than Gang Beasts. Get BOTH precision and comedy in one rig.

### 4.3 `TouchInput` layer (all games)
- Dynamic-recentering floating virtual stick with per-action dead-zones (Bibo/Parkur/Chaos).
- Swipe detection on **touch-move** (not release), ~15–30px threshold (Meme Dash).
- **Input buffering** queue: hold an action ~120–150ms so mistimed taps land.
- **Coyote time** ~80–120ms.
- One queued action (chain slide→jump→slide, grab-buffer).
- Auto-assist grab-snap (Bibo), lane-change lerp ~120–200ms ease-out (Meme Dash), magnetic merge snap ~120ms ease (Merge).
- Optional gyro/tilt.
- Gate: measured <2-frame input-to-anim.

### 4.4 `AudioDirector` (all games)
- Layered SFX bank: ≥3 randomized layers per cue, pitch-variation, tier/impulse-scaled pitch.
- Adaptive music: intensity buses by phase; ducking sidechain under `ImpactFeedback` big events.
- Victory sting + comedic fail sting per game.
- Barks/gibberish VO hooks on event tags.
- Reuses the existing `scripts/generate_sfx_variants.py` pipeline — extend cue families per §3, keep provenance JSON.

### 4.5 `ClipExport` (all games) — the growth engine
- Ring-buffer the last **6–10s** of gameplay state (not raw frames — replay state, re-render offscreen at export).
- Auto-detect the highlight (KO / win / crash / near-miss / big merge).
- Auto slow-mo the impact, add branded frame + music, encode vertical **9:16** via platform MediaCodec (Android) / AVAssetWriter (iOS).
- One-tap native share intent to TikTok/Reels/Shorts.
- No mobile competitor in ANY of these 4 genres does this well. Build it as core.

### 4.6 `LiveOps` config framework (all games)
- JSON/resource-defined event: theme LUT, reward table, banner art, obstacle/skin swaps, schedule.
- Battle pass (free+premium tracks, tier table).
- Daily login ladder, daily/weekly challenges feeding the pass.
- Hot-swap without client update. A designer ships a season with no engineering.

### 4.7 `RewardChoreography` (all games, critical for Merge/casual)
- Staggered arc-to-HUD payouts with easing so multiple rewards cascade like a slot machine (check-stamp → confetti → coins arc → gems arc). Copy Royal Match's reward choreography.

### 4.8 Camera rig (all games)
- Spring-arm follow with lookahead; FOV kick on speed/boost; whip-pan on turns; Dutch tilt in tunnels; punch-in on death; auto slow-mo orbit **Fail Cam** on elimination (feeds ClipExport).

---

## 5. PRIORITIZED ROADMAP — maximum visible quality jump, in order

Ordering rule: **build the shared feel systems once, apply to all 4, then pour in content.** Feel systems give the biggest visible jump for zero art spend, so they come first. Legend: **[AI-free]** = I can build/tune it at no cost; **[Owner]** = needs your money or a decision.

### Phase 0 — Foundation (week 0–1) — [AI-free]
1. Promote `umuty_engine` from the Bibo-Bash-local addon to a **shared module** all four Godot projects import. Single source for the playbook systems. **[AI-free]**
2. Stand up the **CI perf gate**: extend `scripts/run_android_performance_smoke.py` to fail a build if 60fps or <50ms input latency isn't met on the reference device. Feel is now enforced, not hoped-for. **[AI-free]**
3. **[Owner decision]** Pick the art path per §1 (stay-free to launch is the recommended default). Decide the AI-art-tool + legal-review question now so procurement/legal can run in parallel — it does not block Phase 1.

### Phase 1 — The feel core (week 1–4) — biggest quality jump, zero art — [AI-free]
Build the §4 shared modules in dependency order:
4. `ImpactFeedback` bus (§4.1) — wire into all 4 games' existing hit/merge/crash/land events. **This alone lifts every game above the un-juiced clones.** **[AI-free]**
5. `TouchInput` layer (§4.3) with buffering + coyote time + measured latency. **[AI-free]**
6. `AudioDirector` (§4.4) on top of the existing SFX-variant pipeline; add layered/pitch-rising cues. **[AI-free]**
7. `Camera` rig + Fail Cam (§4.8). **[AI-free]**
8. `ActiveRagdoll` (§4.2) for Bibo + Parkur (the two physics games). **[AI-free]** — most complex; tune on device.

*Exit check:* all four games pass §2.3 (feel) and §2.4 (audio) gates. Side-by-side against a clone, ours already feels better.

### Phase 2 — The growth + retention machine (week 4–7) — [AI-free]
9. `ClipExport` (§4.5) — one-tap 9:16 share. Wire the Fail Cam into it. **[AI-free]** *(Store/API keys for share intents are [Owner], trivial.)*
10. `LiveOps` config framework + battle pass + daily ladder (§4.6). **[AI-free]**
11. `RewardChoreography` (§4.7) — especially Merge order-complete + level-up. **[AI-free]**
12. Universal onboarding/accessibility pass (§2.6): 3-min tutorial, one-handed, colorblind-safe hazards. **[AI-free]**

*Exit check:* every game has a share loop, a battle pass, and a retention scaffold. The live-ops engine can ship a season with no engineering.

### Phase 3 — Content to "not thin" (week 7–14) — mostly [AI-free], art is [Owner]
13. Author to the §3 launch content minimums using authored primitives + procedural VFX + CC0/OFL. Merge chains, runner chunks (150+), Bibo stages (20–30), Parkur courses (40–60). Use existing generator scripts (`generate_stage_data.py`, etc.) as the spine, then hand-tune. **[AI-free for structure/tuning]**
14. **[Owner]** Commission **one mascot per game** (highest-ROI art dollar, §1). Sequence one game at a time (~$3k–8k each). I integrate the rigs and build the animation state machines. **[Owner pays art; AI integrates]**
15. **[Owner, optional]** If AI-art path approved + legally cleared: generate the 2D volume surfaces (merge board items, runner skins, store screenshots, season theming). I drive generation + integration + provenance logging. **[Owner pays tool + legal; AI drives]**
16. Publish the **3-month content roadmap** publicly (§2.2). **[AI-free to draft]**

### Phase 4 — Fidelity + depth (week 14+) — art is [Owner]
17. Merge skeletal-rig character animation (§3.3 needs it most). Needs rigs → **[Owner]** art, I build the state machines. **[Owner + AI]**
18. Bibo/Parkur premium render pass: baked GI, rim lights, per-stage LUT, shell-fur on hero skins (§2.1). Shaders + lighting = **[AI-free]**; bespoke fur textures/hero skins = **[Owner]** if going past authored.
19. UGC editors (Parkur course editor, Bibo/Meme event tooling) — the infinite-content multiplier. **[AI-free]**
20. Cross-play + cross-progression, ranked/mastery ladders, clubs. Netcode is significant; **[Owner]** may need a backend/server budget decision; I build the client + deterministic/authoritative physics layer. **[Owner infra + AI]**

### What I (the AI) deliver at $0
Every shared feel system (§4), the CI perf gates, the live-ops + battle-pass + clip-export engines, procedural content structure, tuning, shaders/lighting, onboarding, roadmaps, and integration of any art you provide. This is ~80% of the plan and it's the 80% that out-*feels* and out-*systems* the field.

### What needs your money/decision
1. Art path decision (§1) — **do now**, recommend "stay free to launch."
2. One mascot per game (~$3k–8k each, sequenced) — the one art spend worth making.
3. Optional AI-art tool seat (~$20–60/mo) + a legal review of its commercial/indemnity terms — for 2D volume + store art.
4. Later: backend/server budget for cross-play + netcode; store/API keys for share intents.

---

### The one-line battle plan
Build the shared **feel core** first (free, biggest jump), then the **share + live-ops machine** (free), then **content to non-thin** (free structure), and spend art money on exactly one thing: **a memeable mascot per game.** That sequence out-feels, out-shares, and out-live-ops the mobile leaders without an art budget — and out-looks them on the exact surfaces players screenshot for the price of four characters.
