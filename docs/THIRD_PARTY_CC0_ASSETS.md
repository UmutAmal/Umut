# Third-Party Asset Register

Date: 2026-05-18 00:00 +03

This project can use third-party assets only when the license is explicit, commercially safe, and stored with provenance. "No copyright" is not accepted as a source claim by itself. The preferred baseline is `CC0 1.0 / public domain equivalent`; bundled fonts may also use `SIL Open Font License 1.1` when the font file and license are stored in the repo.

Detailed multi-source sourcing rules now live in `docs/ASSET_SOURCE_MATRIX.md`.

## Approved Sources Used

- Provider: Kenney
- Official license/support page: https://kenney.nl/support
- License standard used by the imported packs: Creative Commons CC0 1.0
- CC0 legal text: https://creativecommons.org/publicdomain/zero/1.0/

- Provider: Google Fonts
- Official Google Fonts license file guide: https://googlefonts.github.io/gf-guide/license-file.html
- SIL Open Font License home: https://openfontlicense.org/
- License standard used by imported fonts: SIL Open Font License 1.1

- Provider: OpenGameArt
- Official FAQ/license guidance: https://opengameart.org/content/faq
- License standard used by imported OpenGameArt asset: Creative Commons CC0 1.0

## Imported Packs

- Kenney UI Pack: https://kenney.nl/assets/ui-pack
- Kenney UI Audio: https://kenney.nl/assets/ui-audio
- Kenney Interface Sounds: https://kenney.nl/assets/interface-sounds
- Kenney Impact Sounds: https://kenney.nl/assets/impact-sounds
- Kenney Digital Audio: https://kenney.nl/assets/digital-audio
- Kenney Platformer Art Pixel: https://kenney.nl/assets/platformer-art-pixel
- OpenGameArt UI Sounds by HaelDB: https://opengameart.org/content/ui-sounds-0
- OpenGameArt "Short Loops Background Music Pack" by hernandack: https://opengameart.org/content/short-loops-background-music-pack
  - License field on source page: CC0
  - Imported 2026-08-20 with owner approval. 4 tracks:
    `A Brand New Wisdom.ogg` (265 KB) · `Just Saying Tho.ogg` (398 KB) ·
    `Winter Dust.ogg` (469 KB) · `Swinging Sweet.ogg` (405 KB)
  - Used in bibo-market as region music (Mutfak · Izgara · Kış Şenliği · İçecek)
- OpenGameArt "Town Theme RPG" by cynicmusic: https://opengameart.org/content/town-theme-rpg
  - License field on source page: CC0 (http://creativecommons.org/publicdomain/zero/1.0/)
  - Imported 2026-08-20 with owner approval. 1 track: `TownTheme.mp3` (1.3 MB)
  - Used in bibo-market as region music (Manav)
  - Author's requested credit line: `cynicmusic.com pixelsphere.org`.
    CC0 does not require attribution; credit is given voluntarily.

- OpenGameArt "Cozy Puzzle In-Game 3" by MintoDog: https://opengameart.org/content/cozy-puzzle-in-game-3
  - License field on source page: CC0
  - Imported 2026-08-20 with owner approval. 1 track:
    `cozy_puzzle_in-game_3_bpm108.ogg` (4.4 MB), acoustic guitar + bass, 108 BPM, loopable
  - Used in bibo-market as region music (Fırın)
- OpenGameArt "Feel Good Island Loop" by Brandon Morris: https://opengameart.org/content/feel-good-island-loop
  - License field on source page: dual OGA-BY 3.0 **and** CC0; CC0 is the basis used here
  - Imported 2026-08-20 with owner approval. 1 track:
    `feel_good_island_loop.ogg` (357 KB)
  - Used in bibo-market as region music (Deniz & Asya)

### Rejected sources — recorded so the evaluation is not repeated
- **Kenney music**: no background-music packs exist, only "Music Jingles"
  (short stingers). Already imported; cannot supply region themes.
- **OpenGameArt "CC0 - Calm / Relaxing Music" (96 tracks)**: this is a
  COLLECTION, not a single submission. Each track is a separate upload with
  its own license, and the page itself states that verification is the user's
  responsibility. Importing it wholesale would violate this document's own
  rule that "'No copyright' is not accepted as a source claim by itself".
  Individual tracks from it may still be imported after per-track verification.
- **cynicmusic "November Snow"** (CC0, verified): rejected on two grounds that
  have nothing to do with licensing — the single MP3 is **14 MB** (the whole
  game's audio budget is ~30 MB), and the lo-fi ambient/downtempo mood does not
  fit a cozy market game. A correct licence is not by itself a reason to import.
- **hernandack "HCK Short Loop BGM Pack #2"**: **CC-BY 4.0**, not CC0. Tonally a
  good fit (same composer as the four tracks already used), but CC-BY carries
  attribution and change-notice obligations that CC0 does not. Kept as a
  fallback if more tracks are ever needed and the owner accepts CC-BY terms.

## Repo Placement

- Audio source copies: `audio/source/third_party/kenney/`
- OpenGameArt audio source copies: `audio/source/third_party/opengameart/`
- Audio runtime exports: `audio/rendered/cc0/kenney/`
- OpenGameArt runtime candidate exports: `audio/rendered/cc0/opengameart/`
- Visual source/runtime-candidate textures: `shared/godot/umuty_core/assets/kenney/`
- Font files and OFL license copies: `shared/godot/umuty_core/assets/fonts/`
- Visual manifest: `assets/manifest/visual_assets.json`
- Audio manifest: `audio/manifest/audio_assets.json`

## Runtime Usage

- Four games now use Kenney CC0 `.ogg` files for primary UI and action SFX while keeping original procedural audio files in the repo as fallback/archive material.
- Kenney CC0 PNG textures are manifest-registered and imported through Godot; current runtime usage adds tiled surface/panel texture detail to the runner road, parkour floor, merge UI panel, and chaos arena floor.
- Bundled fonts: see the "Bundled fonts (generated from disk)" section below. That
  list is checked against the repository by `release_gate.denetim_yazitipi_kaydi`
  — a font on disk but not listed, or listed but not on disk, fails the gate.
- OpenGameArt CC0 UI sounds are stored as an alternate UI sound bank; they are manifest-registered but not wired into runtime yet pending volume normalization and per-cue audition.
- The newest visual lift still avoids competitor characters, meme faces, branded UI, logos, and recognizable third-party jokes. The imported CC0 material is used as safe texture/audio support, while the main silhouettes and game identities remain Umuty-owned.

## Approved Source Families Not Yet Imported

- Quaternius: use only packs/pages that explicitly show `CC0 License`; best for future 3D source props, rendered sprite sheets, and sandbox/parkour environment references.
- Freesound: use only individual sounds marked `CC0`; best for extra crowd, impact, whoosh, and Foley variations after per-sound provenance capture.
- OpenGameArt: use only individual assets marked `CC0`; do not bulk-import because the site hosts mixed licenses.

## Rules Going Forward

- Do not import assets from search-result pages, random "free asset" blogs, Pinterest, social media posts, meme repositories, or AI-image dumps without a precise license page.
- Prefer `CC0 1.0`; allow `OFL 1.1` for fonts; if a future asset is not `internal_original`, `cc0_1_0`, or `ofl_1_1`, pause and document the exact license obligations before importing.
- Keep attribution/provenance even if attribution is not legally required.
- Do not use trademarked characters, real meme faces, brand logos, song snippets, or UI that is visually copied from competitors.


## night-hunt — dış varlık YOK

Night Hunt hiçbir üçüncü taraf varlığı kullanmaz.

- **Görseller**: tamamı GDScript `_draw()` ile kodla çizilir. Resim dosyası yok.
- **Sesler**: `scripts/generate_night_hunt_audio.py` ile numpy/ffmpeg kullanılarak
  yordamsal üretilir (16 dosya). Örnek (sample) kullanılmamıştır.
- **İkon ve mağaza afişi**: `games/night-hunt/tools/icon_render.gd` ile oyunun
  kendi çizim kodundan render edilir.

Bu nedenle proje için lisans atfı gerekmez; tüm varlıklar bu deponun ürünüdür.

## Kenney toplu 3B süpürgesi

Kaynak: https://kenney.nl · Lisans: **CC0 1.0** (kamu malı, ticari
kullanım serbest, atıf zorunlu değil). `tools/assets/sweep_kenney.py`
ile indirildi; hedef `assets/kenney/<paket>/`.

| paket | dosya |
|---|---|
| 3d-road-tiles | 910 |
| animated-characters-protagonists | 10 |
| animated-characters-retro | 10 |
| animated-characters-survivors | 11 |
| blaster-kit | 205 |
| blocky-characters | 110 |
| brick-kit | 1484 |
| building-kit | 401 |
| car-kit | 253 |
| castle-kit | 391 |
| city-kit-commercial | 213 |
| city-kit-industrial | 135 |
| city-kit-roads | 366 |
| city-kit-suburban | 210 |
| coaster-kit | 924 |
| cube-pets | 123 |
| factory-kit | 721 |
| fantasy-town-kit | 841 |
| food-kit | 1003 |
| furniture-kit | 1263 |
| graveyard-kit | 459 |
| hexagon-kit | 368 |
| holiday-kit | 503 |
| marble-kit | 820 |
| mini-arcade | 108 |
| mini-arena | 114 |
| mini-characters | 133 |
| mini-dungeon | 156 |
| mini-forest | 114 |
| mini-market | 108 |
| mini-skate | 105 |
| minigolf-kit | 640 |
| modular-buildings | 548 |
| modular-cave-kit | 208 |
| modular-dungeon-kit | 203 |
| modular-space-kit | 208 |
| nature-kit | 2957 |
| pirate-kit | 364 |
| platformer-kit | 771 |
| prototype-kit | 734 |
| racing-kit | 1030 |
| retro-fantasy-kit | 535 |
| retro-urban-kit | 643 |
| space-kit | 1385 |
| space-station-kit | 491 |
| survival-kit | 406 |
| tower-defense-kit | 806 |
| toy-car-kit | 798 |
| train-kit | 521 |
| watercraft-kit | 233 |

Toplam: **26053 dosya**, 50 paket.

## Bundled fonts (generated from disk)

Every font actually shipped, read from `games/*/assets/fonts/`. Bungee and
Fredoka used to be listed here and are **not in the repository**. Five further
fonts were on disk but referenced by no code (one an empty folder) and were
deleted in the 2026-09-24 sweep; see `docs/ELLE_TEST_BULGULARI.md` §67.
This table is checked against the repository by
`release_gate.denetim_yazitipi_kaydi` — a font on disk but not listed here, or
listed but not on disk, or a folder without `OFL.txt`, fails the gate.

| game | family | file | KB | OFL.txt | source |
|---|---|---|---|---|---|
| aurora-2048 | sora | `Sora.ttf` | 108 | yes | https://github.com/google/fonts/tree/main/ofl/sora |
| aurora-2048 | spacegrotesk | `SpaceGrotesk.ttf` | 133 | yes | https://github.com/google/fonts/tree/main/ofl/spacegrotesk |
| aurora-2048 | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| bibo-bash | bangers | `Bangers-Regular.ttf` | 90 | yes | https://github.com/google/fonts/tree/main/ofl/bangers |
| bibo-bash | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| bibo-dash | bangers | `Bangers-Regular.ttf` | 90 | yes | https://github.com/google/fonts/tree/main/ofl/bangers |
| bibo-dash | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| bibo-market | baloo2 | `Baloo2[wght].ttf` | 667 | yes | https://github.com/google/fonts/tree/main/ofl/baloo2 |
| bibo-market | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| bibo-tumble | bangers | `Bangers-Regular.ttf` | 90 | yes | https://github.com/google/fonts/tree/main/ofl/bangers |
| bibo-tumble | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| card-royale | sora | `Sora.ttf` | 108 | yes | https://github.com/google/fonts/tree/main/ofl/sora |
| card-royale | spacegrotesk | `SpaceGrotesk.ttf` | 133 | yes | https://github.com/google/fonts/tree/main/ofl/spacegrotesk |
| card-royale | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| night-hunt | oswald | `Oswald-Medium.ttf` | 86 | yes | https://github.com/google/fonts/tree/main/ofl/oswald |
| night-hunt | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| okey-classic | bitter | `Bitter-SemiBold.ttf` | 197 | yes | https://github.com/google/fonts/tree/main/ofl/bitter |
| okey-classic | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |
| sudoku-mozaik | spacegrotesk | `SpaceGrotesk.ttf` | 133 | yes | https://github.com/google/fonts/tree/main/ofl/spacegrotesk |
| sudoku-mozaik | umutysymbols | `UmutySymbols.ttf` | 22 | yes | see `assets/fonts/umutysymbols/KAYNAK.md` (4 Noto fonts, merged subset) |

`Bitter-SemiBold.ttf` and `Oswald-Medium.ttf` are **static instances** cut from
the upstream variable fonts with `fontTools.varLib.instancer` (wght 600 and 500).
Reason: Godot 4.6.2 does not apply `FontVariation.variation_opentype`, so a
variable font always renders at its default instance — Bitter's default is
Thin (100). OFL 1.1 permits modification; Bitter's Reserved Font Name is
"Bitter Pro", which is not used, and Oswald declares no Reserved Font Name.

`UmutySymbols.ttf` is a **merged subset** of four Noto fonts, carrying only the
56 symbols the games actually print. It exists because Android 15+ ships Noto
Color Emoji in COLRv1, which Godot 4.6.2 cannot render — every emoji silently
disappeared on an Android 16 device. Its provenance, build steps and licences
are recorded in `assets/fonts/umutysymbols/KAYNAK.md` and `OFL.txt`.
The unmodified `OFL.txt` ships beside every font file.

## sudoku-mozaik — the ninth game ships NO third-party audio or art

Every other game in this repository ships CC0 sound packs. Sudoku does not,
and the difference is worth recording: the game needed N **pitched** digit
tones on one scale, and no pack provides that (a handful of unrelated beeps
played back-to-back is dissonance, not sound design). The tones, the ten
effect families and the four music tracks were therefore synthesised in this
repository — see `tools/assets/sudoku_ses.py` and `tools/assets/muzik.py`.

Consequence for this register: the only third-party assets in that game are
the two OFL typefaces above, both already shipped with other games. Its own
asset register is at `games/sudoku-mozaik/assets/LICENSES/README.md`.

**Trademark note.** "Sudoku" is a registered trademark of Nikoli Co., Ltd. in
Japan and is used generically worldwide as the name of the puzzle type. The
distinctive element of the store name is "Mozaik"; "Sudoku" appears only
descriptively. The same note is shipped inside the package in
`games/sudoku-mozaik/THIRD_PARTY_LICENSES.txt`.
