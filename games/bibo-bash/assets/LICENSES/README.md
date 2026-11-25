# Asset License Register — Bibo Bash

Every downloaded/third-party asset MUST have a row here before it ships.
Allowed licenses only: **CC0-1.0, Public Domain/Unlicense, OFL-1.1 (fonts), CC-BY-4.0 (attribution required)**.
Anything NonCommercial, "personal use only", or with a redistribution-forbidding EULA is rejected.

| asset_id | file(s) | source URL | license | attribution required | notes |
|---|---|---|---|---|---|
| font_bangers | assets/fonts/bangers/Bangers-Regular.ttf | https://github.com/google/fonts/tree/main/ofl/bangers | OFL-1.1 | no (bundle OFL.txt) | HUD display font; OFL.txt shipped alongside |
| kenney_city_suburban | assets/models/buildings/*.glb, assets/models/env/*.glb | https://kenney.nl/assets/city-kit-suburban | CC0-1.0 | no | 6 buildings + 2 trees; License.txt in buildings/ |
| kenney_furniture | assets/models/props/{cardboardBoxClosed,cardboardBoxOpen,chairRounded,lampRoundFloor,desk,loungeChair,plantSmall1}.glb | https://kenney.nl/assets/furniture-kit | CC0-1.0 | no | breakable prop models; License.txt in props/ |
| kenney_city_planter | assets/models/props/planter.glb | https://kenney.nl/assets/city-kit-suburban | CC0-1.0 | no | planter prop |
| ambientcg_asphalt026c | assets/textures/ground/asphalt_*.jpg | https://ambientcg.com/view?id=Asphalt026C | CC0-1.0 | no | ground PBR (color/normal/rough); LICENSE.txt alongside |
| polyhaven_dikhololo_night | assets/textures/sky/dikhololo_night_1k.hdr | https://polyhaven.com/a/dikhololo_night | CC0-1.0 | no | night HDRI (reserved for night-theme arena); LICENSE.txt alongside |
| kenney_blocky_characters | assets/models/characters/character-{a..h}.glb + Textures/ | https://kenney.nl/assets/blocky-characters | CC0-1.0 | no | 8 fully-animated characters (27 clips: idle/walk/sprint/attacks/die/...); License.txt alongside |
| kenney_food_kit | assets/models/market/*.glb + Textures/colormap.png | https://kenney.nl/assets/food-kit | CC0-1.0 | no | market produce (apple/banana/orange/bread/tomato/carrot/pineapple); License.txt alongside |
| kenney_impact_sounds | assets/audio/sfx/*.ogg | https://kenney.nl/assets/impact-sounds | CC0-1.0 | no | 20 curated impacts (wood/soft/plate/mining); License.txt alongside |
| kenney_interface_sounds | assets/audio/ui/*.ogg | https://kenney.nl/assets/interface-sounds | CC0-1.0 | no | UI clicks/selects + combo blips; License.txt alongside |
| kenney_music_jingles | assets/audio/jingles/*.ogg | https://kenney.nl/assets/music-jingles | CC0-1.0 | no | win (NES/HIT) + comedic fail (SAX) stingers; License.txt alongside |
| umuty_market_loop | assets/audio/music/market_loop.wav | repo-authored (audio/rendered/chaos-street-arena/chaos_loop.wav) | internal_original | no | our own procedural music loop |
| kenney_city_commercial | assets/models/commercial/*.glb + Textures/ | https://kenney.nl/assets/city-kit-commercial | CC0-1.0 | no | 8 commercial buildings + 2 skyscrapers; License.txt alongside |
| kenney_nature_kit | assets/models/nature/*.glb | https://kenney.nl/assets/nature-kit | CC0-1.0 | no | 6 trees + rocks/flowers/grass; License.txt alongside |
| umuty_muzik | assets/audio/music/*.ogg | repo-authored (tools/assets/muzik.py) | internal_original | hayır | bash_theme · bash_menu · bash_boss · bash_bolge_parti · bash_bolge_carsi · bash_bolge_gece — motor üretimi ÖZGÜN parçalar (mod/kök/tempo kimliği oyuna özel). 2026-11-08'de Kevin MacLeod CC-BY parçalarının yerini aldı; eskileri `/Volumes/ZA/.umuty-olu/muzik-mp3-2026-11-08/` altında. |
| umuty_proc_audio | assets/audio/proc/*.ogg | repo-authored (scripts/generate_bibo_audio.py) | internal_original | hayır | vox_* konuşma cıvıltıları ve amb_* ortam döngüleri — depo betiğiyle üretildi, üçüncü parti değil. |
| kenney_pack_textures | assets/models/*/Textures/*.png | https://kenney.nl/assets | CC0-1.0 | hayır | Kenney model paketlerinin renk atlasları; ilgili paketin License.txt'i klasörde. |
| kenney_blocky_characters_ext | assets/models/characters/character-{i,j,k,l,m,n,o,p,q,r}.glb | https://kenney.nl/assets/blocky-characters | CC0-1.0 | hayır | aynı paketin ek karakterleri; License.txt klasörde |
| kenney_furniture_ext | assets/models/props/{bench,plantSmall2,plantSmall3}.glb | https://kenney.nl/assets/furniture-kit | CC0-1.0 | hayır | ek kırılabilir dekor |
| city_roads | assets/models/roads/*.glb | https://kenney.nl/assets/city-kit-roads | CC0-1.0 | hayır | ızgaraya oturan yol/kavşak/kaldırım parçaları — düzensiz sokak sorunu için · 72 dosya · tools/assets/fetch.py ile alındı |
| city_commercial | assets/models/commercial2/*.glb | https://kenney.nl/assets/city-kit-commercial | CC0-1.0 | hayır | ek ticari bina kütleleri — bölge siluetini çeşitlendirir · 41 dosya · tools/assets/fetch.py ile alındı |
| survival_props | assets/models/props2/*.glb | https://kenney.nl/assets/survival-kit | CC0-1.0 | hayır | varil, sandık, kütük, çadır — kırılabilir çeşitliliği · 80 dosya · tools/assets/fetch.py ile alındı |
| holiday_props | assets/models/props2/*.glb | https://kenney.nl/assets/holiday-kit | CC0-1.0 | hayır | hediye, süs, kardan adam — mevsimlik/festival bölge propları · 99 dosya · tools/assets/fetch.py ile alındı |
| arcade_props | assets/models/props2/*.glb | https://kenney.nl/assets/mini-arcade | CC0-1.0 | hayır | arcade dolabı, oyun masası — game_alley/arcade_hall bölgeleri için · 20 dosya · tools/assets/fetch.py ile alındı |
| toy_cars | assets/models/vehicles/*.glb | https://kenney.nl/assets/toy-car-kit | CC0-1.0 | hayır | araçlar — sokaklara trafik ve kırılabilir hedef · 157 dosya · tools/assets/fetch.py ile alındı |
| prototype_tex | assets/textures/ground2/*.png | https://kenney.nl/assets/prototype-textures | CC0-1.0 | hayır | ızgaralı zemin dokuları — bomboş beyaz meydan sorununu kırar · 67 dosya · tools/assets/fetch.py ile alındı |
| nature_props | assets/models/nature2/*.glb | https://kenney.nl/assets/nature-kit | CC0-1.0 | hayır | ağaç, kaya, çalı, mantar — green_grove ve parkur dekoru · 329 dosya · tools/assets/fetch.py ile alındı |

## Attribution (CC-BY assets)

_None yet._

## OFL bundling note

OFL-1.1 requires the license text to travel with the font — `OFL.txt` is kept next to each `.ttf`.

## Music (added 2026-07-15 — 3A soundscape pass)

> ⚠ TARİHSEL KAYIT — aşağıdaki parçalar 2026-11-08\'de
> `tools/assets/muzik.py` ile üretilen ÖZGÜN parçalarla değiştirildi
> ve artık SEVK EDİLMİYOR. Satırlar silinmedi: hangi eserin ne zaman
> kullanıldığı CC-BY geçmişi açısından kayıtta kalmalı.
- `assets/audio/music/bash_theme.mp3` — "Run Amok" by Kevin MacLeod (incompetech.com)
  License: CC BY 4.0 — https://creativecommons.org/licenses/by/4.0/
  REQUIRED ATTRIBUTION (must appear in in-app credits + store listing):
  "Run Amok" Kevin MacLeod (incompetech.com), Licensed under Creative Commons: By Attribution 4.0
  (FreePD.com kalıcı kapandı 2025 — CC0 müzik kaynağı olarak artık YOK; MacLeod CC-BY ana kaynak.)

- `assets/audio/music/bash_menu.mp3` — "Amazing Plan" by Kevin MacLeod (incompetech.com) — CC-BY 4.0; ana menü teması
- `assets/audio/music/bash_boss.mp3` — "Volatile Reaction" by Kevin MacLeod (incompetech.com) — CC-BY 4.0; boss teması
- `assets/audio/music/bash_region_monkeys_spin.mp3` — "Monkeys Spinning Monkeys" by Kevin MacLeod (incompetech.com) — CC-BY 4.0; bölge 1 (günbatımı parti) teması
- `assets/audio/music/bash_region_fluffing_a_d.mp3` — "Fluffing a Duck" by Kevin MacLeod (incompetech.com) — CC-BY 4.0; bölge 2 (bulutlu çarşı) teması
- `assets/audio/music/bash_region_sneaky_snitc.mp3` — "Sneaky Snitch" by Kevin MacLeod (incompetech.com) — CC-BY 4.0; bölge 3 (gece neon) teması
- `assets/audio/proc/*.ogg` — Bibo vokalleri (13) + ambiyans loop'ları (8): Umuty ÖZGÜN prosedürel üretim (scripts/generate_bibo_audio.py) — lisans gerekmez.
- `assets/audio/**/*_v1/_v2/_v3.ogg` — Kenney CC0 seslerinin pitch türevleri (CC0 türeve izin verir).
| quaternius_modular_men | assets/models/humans/Humans_Master.glb, assets/models/humans/Superhero_*.gltf + T_*.png | https://quaternius.com/packs/ultimatemodularcharacters.html | CC0-1.0 | hayır | Ultimate Modular Men Pack — 11 karakter × 4 değiştirilebilir parça × 24 animasyon; `Humans_Master.glb` içeriği paket tanımıyla birebir uyuşuyor. Resmî sayfadan doğrulandı (2026-08-12): CC0, atıf gerekmez. |
