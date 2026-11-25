<!-- ═══════════════════════════════════════════════════════════════════════════
     2026-08-13 DENETİMİ — BU BELGE DİSKLE ÇELİŞİYOR
     ═══════════════════════════════════════════════════════════════════════════
     Aşağıdaki metin bir POLİTİKA belgesi olarak yazılmış ama bugünkü ürünü
     anlatmıyor. Diskten doğrulanan üç çelişki:

     1) "Quaternius — approved source family, NOT YET BULK-IMPORTED" (§Quaternius)
        YANLIŞ. Quaternius varlıkları DÖRT oyunda sevk ediliyor:
        `assets/models/humans/` (bibo-bash, bibo-dash, bibo-market, bibo-tumble)
        ve `assets/models/q_env/` (bibo-dash, 147 glb). Lisans kaydına ve
        klasör içi LICENSE.txt dosyalarına 2026-08-12'de eklendi; hepsi CC0,
        resmî paket sayfasından doğrulandı.

     2) "no CC-BY/CC-BY-SA/GPL in shipping build unless explicitly paused and
        approved" (Import rule) YANLIŞ. Kevin MacLeod'un CC-BY 4.0 müziği ÜÇ
        oyunda sevk ediliyor: aurora-2048, card-royale, bibo-dash. Bu bir
        sorun DEĞİL (CC-BY izinli bir lisans) ama kural "yok" diyorsa ve varsa,
        belge denetim aracı olmaktan çıkar. Atıf şartları 2026-08-12'de
        tamamlandı (lisans bağlantısı + değişiklik bildirimi eklendi).

     3) Belge `Chaos Street Arena` gibi depoda OLMAYAN oyunlara göre yazılmış.
        Yayınlanacak sekiz oyun: card-royale · aurora-2048 · bibo-dash ·
        bibo-tumble · bibo-market · bibo-bash · okey-classic · night-hunt.

     GEÇERLİ KAYNAK ARTIK ŞUNLAR: her oyunun `assets/LICENSES/README.md`
     dosyası (sekizinde de var, dosya dosya doğrulandı) ve `tools/qa/
     release_gate.py` denetimi. Bu belge YÖN GÖSTERİR, kanıt değildir.
     ═══════════════════════════════════════════════════════════════════════════ -->

# Umuty Asset Source Matrix

Date: 2026-05-18 00:00 +03

This matrix prevents the project from depending on one asset provider while still keeping App Store and Google Play risk under control. "Free", "royalty-free", "no copyright", "commercial use allowed", and "AI generated" are not enough by themselves. Every imported asset needs an exact source page, exact license, repo copy, and manifest entry.

## Source Tiers

### Tier A: Preferred For Shipping

Use these first because the license story is simple and app-store compatible.

- Internal original Umuty assets
- License status: `internal_original`
- Use for: characters, brand identity, app icons, key game jokes, UI identity, core item chains, store screenshots
- Requirement: source file must live in the repo, usually under `assets/source/`, `branding/`, `audio/source/`, or `shared/godot/umuty_core/`
- Why: this is the safest path for identity, trademarks, and future company value

- Creative Commons CC0 / public-domain-equivalent assets from reputable providers
- License status: `cc0_1_0`
- Use for: support textures, neutral props, UI SFX, impact SFX, generic environment pieces, prototype-to-production art support
- Requirement: source page must explicitly say CC0 or public domain; provider page alone is not enough when the site has mixed licenses
- Why: simplest third-party license for commercial games when provenance is recorded

- SIL Open Font License 1.1 fonts
- License status: `ofl_1_1`
- Use for: bundled UI fonts and display typography
- Requirement: keep the font file and `OFL.txt`; do not sell the font by itself; respect Reserved Font Names if modifying
- Why: OFL is designed for font bundling and commercial app usage

### Tier B: Allowed With Per-Asset Review

Use these only if the asset solves a real problem and we can track obligations.

- OpenGameArt assets with explicit `CC0`
- Use for: backup 2D sprites, icons, particles, small effects, tiles
- Requirement: import only the asset download, not preview images/audio unless the page explicitly licenses previews too
- Warning: OpenGameArt hosts many licenses, including CC-BY, CC-BY-SA, GPL, LGPL, and OGA-BY; do not bulk-import from search results

- Freesound sounds with explicit `CC0`
- Use for: extra impact sounds, crowd stingers, ambience layers, weird comedic Foley
- Requirement: individual sound page must show CC0; store uploader, title, page URL, download date, and original filename
- Warning: Freesound has mixed licenses; CC-BY and CC-BY-NC sounds must not be mixed into our shipping SFX without a separate decision

- Quaternius packs that explicitly show `CC0 License`
- Use for: 3D source models that can be rendered into our own sprite sheets, props, environmental reference, optional future 3D prototypes
- Requirement: import only packs/pages that show CC0; store pack URL and package version/date if available
- Warning: large 3D packs can bloat the repo; prefer extracting a small curated subset or rendering sprites from a source workspace

### Tier C: Use Only After Legal/Design Pause

These are not banned forever, but they require a deliberate stop because obligations are heavier.

- CC-BY assets
- Main issue: attribution obligations and possible platform/DRM conflict depending on the exact license version and distribution route
- Default decision: avoid for initial shipping builds

- OGA-BY assets
- Main issue: attribution required, but more app-store friendly than old CC-BY variants because it avoids some DRM conflict
- Default decision: acceptable only if the asset is uniquely valuable and credits UI/legal text is ready

- Marketplace freebies such as Itch.io, Unity Asset Store, Unreal Marketplace, Sketchfab, Pixabay, Mixkit, or similar
- Main issue: every provider has its own terms, and "free" usually does not mean public domain
- Default decision: per-asset legal read before import; no bulk import

### Tier D: Do Not Use

- Pinterest images, TikTok/Instagram/Twitter/X meme images, YouTube audio rips, Discord packs, Telegram packs, Reddit reposts, and random "no copyright" blogs
- AI-image dumps without a clear license and provenance
- Real meme faces, celebrity faces, streamer/youtuber likenesses, brand logos, product packaging, copyrighted characters, cartoon/anime/game references, song snippets, or recognizable UI copied from competitors
- OpenGameArt preview images/audio when not explicitly included in the downloadable licensed asset
- Any asset marked non-commercial, editorial-only, fan art, personal use only, no redistribution, or unclear license

## Approved Source Families

### Kenney

- Current use: already imported
- Source type: CC0 game art and audio packs
- Good for: UI audio, impact sounds, clean UI textures, platformer support textures, generic game pieces
- Repo placement:
- `audio/source/third_party/kenney/`
- `audio/rendered/cc0/kenney/`
- `shared/godot/umuty_core/assets/kenney/`
- Current role: shipping-safe support texture/audio layer

### Google Fonts

- Current use: Bungee and Fredoka imported
- Source type: fonts under SIL Open Font License 1.1
- Good for: expressive UI typography and bilingual readability
- Repo placement:
- `shared/godot/umuty_core/assets/fonts/bungee/`
- `shared/godot/umuty_core/assets/fonts/fredoka/`
- Current role:
- Bungee for big title/display labels
- Fredoka for body/status/result labels

### Quaternius

- Current use: approved source family, not yet bulk-imported
- Source type: many packs explicitly marked CC0
- Good for: Chaos props, parkour environment pieces, future sandbox object sprite renders, optional 3D source pipeline
- Candidate packs for our games:
- `Modular Streets Pack` for `Chaos Street Arena`
- `Furniture Pack` or `Ultimate Furniture Pack` for breakable props
- `Universal Animation Library` for future 3D humanoid pose reference
- `Platformer Game Kit` for parkour/runner environment references
- Import rule: do not dump an entire large pack into runtime; curate or render only what the game actually needs

### Freesound

- Current use: approved source family, not yet imported
- Source type: user-uploaded sounds with mixed Creative Commons licenses
- Good for: crowd loops, comedic impacts, ambience beds, glass/wood/metal break variations
- Candidate use:
- `Chaos Street Arena`: crowd murmur, object break variations, alarm/impact sweeteners
- `Parkour Fail Simulator`: bonk, whoosh, landing, fail thud variations
- `Meme Dash Arena`: coin sparkle, swipe, hover, glitch stinger variations
- `Merge Meme Market`: paper receipt, pop, bubble, register ding variations
- Import rule: only `CC0`; record sound page URL, uploader, title, and download date

### OpenGameArt

- Current use: HaelDB `UI Sounds` CC0 pack imported as an alternate UI sound bank
- Source type: mixed licenses
- Good for: fallback icons, particle sprites, small CC0 VFX, tile variants
- Import rule: only individual assets with exact CC0 page, no CC-BY/CC-BY-SA/GPL in shipping build unless explicitly paused and approved
- Current repo placement:
- `audio/source/third_party/opengameart/hael-db-ui-sounds/`
- `audio/rendered/cc0/opengameart/hael-db-ui-sounds/`

## Game-Specific Asset Shopping List

### Meme Dash Arena

- Priority visuals:
- runner pose sprite sheet: idle, run, jump, slide, hit, victory
- lane obstacle families: blocker, arch, hurdle, token/coin, warning sign
- world set dressing: billboard faces, lane texture strips, collectible trails, finish tunnel
- Priority sounds:
- lane switch, jump, slide, coin, near miss, fail bonk, win stinger, unlock stinger
- Best source mix:
- internal original for runner and obstacle identity
- Kenney/CC0 for generic UI and pickup sweeteners
- Freesound CC0 for extra whooshes and comedic bonks

### Merge Meme Market

- Priority visuals:
- 60 original item icons across 8 districts
- merge pop VFX, item upgrade burst, receipt cards, shop shelf props, district badges
- Priority sounds:
- merge pop variants, register ding, paper tick, order complete, item unlock, fail/no-move click
- Best source mix:
- internal original for item chain identity
- Google Fonts for playful UI typography
- Freesound CC0 for paper/register/market ambience only if exact CC0 pages are recorded

### Parkour Fail Simulator

- Priority visuals:
- hero pose sheet: run, jump, fall, land, bonk, recover, victory
- zone obstacle sheets: bounce pad, drop tile, swing bar, narrow beam, checkpoint, fake finish
- fail VFX: smoke puff, impact ring, skid marks, dust trails
- Priority sounds:
- jump, air whoosh, landing, bonk, checkpoint, fake finish sting, medal clear
- Best source mix:
- internal original for hero and obstacle silhouettes
- Quaternius CC0 only as 3D source/reference if we later render platform props
- Freesound CC0 for extra whooshes/bonks

### Chaos Street Arena

- Priority visuals:
- player pose sheet: idle, punch, kick, grab, throw, hurt, victory
- NPC archetypes: panicker, guard, hype, runner, boss
- breakable props: crate, barrel, bench, screen, cone, plus debris shards
- map dressing: crowd, signs, floor decals, wall lights, setpiece props
- Priority sounds:
- punch, kick, throw, wood break, metal clang, screen crack, crowd gasp, alarm, combo, clear/fail
- Best source mix:
- internal original for characters and comedic identity
- Quaternius CC0 as optional prop reference/source render set
- Freesound CC0 for break/crowd variations after per-clip review

## Import Checklist

For every imported asset:

- Record exact URL, provider, author/uploader when available, license, download date, original filename, repo source path, runtime export path, game, and usage.
- Keep the license file next to the imported source when the provider gives one.
- Add the asset to `assets/manifest/visual_assets.json` or `audio/manifest/audio_assets.json`.
- Run `python3 scripts/validate_repo.py`.
- Run the relevant Godot project headless once after importing.
- If the asset is not `internal_original`, `cc0_1_0`, or `ofl_1_1`, pause before shipping.
