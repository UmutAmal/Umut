> **KÜNYE (2026-11-20) — BU BELGE BAYATTIR, GÖVDESİ TARİHSEL KAYITTIR.**
> Aşağıdaki metin emekli DÖRT oyun için yazıldı (meme-dash-arena, merge-shitpost-market, parkur-fail-simulator,
> chaos-street-arena). Bugün depoda ON BİR oyun var, hepsi `games/<slug>/` altında ayrı bir Godot projesi:
> aurora-2048 · bibo-bash · bibo-dash · bibo-market · bibo-tumble · card-royale · ilmek · night-hunt · okey-classic ·
> payanda · sudoku-mozaik (sayım: `ls games`, `Eski` hariç).
> `games/<slug>/godot/...` iç yolları YALNIZ emekli oyunlar için (`games/Eski/` altında) geçerlidir; bugünkü
> oyunlarda proje kökü doğrudan `games/<slug>/` dizinidir.
> Motor: proje dosyaları `4.6` yazar, yüklü sürüm 4.6.2 (aşağıdaki "4.6.1" bayattır).
> **Bugünkü giriş noktaları:** `README.md` + `docs/KALAN_ISLER.md` (yalnız SON bölüm) + `docs/QA_TESTING.md`.
> Aşağıdaki "BU BELGENİN TAMAMINI KOD YAZMADAN ÖNCE OKU" talimatı bugün GEÇERSİZDİR.

# CODEX ULTRA-DETAILED MASTER PLAN — Umuty Mobile Games Monorepo

> **READ THIS ENTIRE DOCUMENT BEFORE WRITING ANY CODE.**
> This is an exhaustive, line-by-line technical specification. Every code reference has been verified.
> Target: Transform 4 prototype Godot 4.6.1 games into AAA-quality mobile products.

---

# PART 1: COMPLETE REPOSITORY MAP

## 1.1 Root Directory Structure
```
/
├── games/
│   ├── meme-dash-arena/godot/         # Game 1 - Runner
│   ├── merge-shitpost-market/godot/   # Game 2 - Merge Puzzle
│   ├── parkur-fail-simulator/godot/   # Game 3 - Platformer
│   └── chaos-street-arena/godot/      # Game 4 - Brawler
├── shared/godot/umuty_core/           # Shared autoloads & utilities
├── assets/source/                      # SVG source art files
├── audio/source/                       # Audio JSON definitions
├── audio/rendered/                     # Generated WAV files
├── audio/manifest/                     # Audio asset registry
├── scripts/                            # Build & generation scripts
├── docs/                               # Design documents
└── branding/                           # Brand assets
```

## 1.2 SVG Asset Files Available (ALREADY IN REPO — IMPORT THESE)
```
assets/source/meme-dash-arena/runner-hero.svg
assets/source/meme-dash-arena/theme-kit.svg
assets/source/meme-dash-arena/obstacle-crate.svg
assets/source/merge-meme-market/item-tier-sheet.svg
assets/source/merge-meme-market/storefront-kit.svg
assets/source/parkour-fail-simulator/parkour-hero.svg
assets/source/parkour-fail-simulator/obstacle-set.svg
assets/source/parkour-fail-simulator/zone-kit.svg
assets/source/chaos-street-arena/arena-kit.svg
assets/source/common/ui-kit.svg
assets/source/common/umuty-ui-glyphs.svg
assets/source/common/avatar-base.svg
```

## 1.3 Game Configs (from game_config.json)

**Meme Dash Arena**: world_count=6, stages_per_world=20, total=120, portrait 1080×1920, currencies=[coins], unlock_tracks=[skins, emotes]

**Merge Meme Market**: district_count=8, stages_per_district=15, total=120, portrait 1080×1920, board 5×5, currencies=[cash, tickets], unlock_tracks=[board_skins, badge_frames]

**Parkour Fail Simulator**: zone_count=8, stages_per_zone=15, total=120, landscape 1280×720, medals=[bronze,silver,gold], unlock_tracks=[costumes]

**Chaos Street Arena**: map_count=10, missions_per_map=12, total=120, landscape 1280×720, medals=[bronze,silver,gold], currencies=[style_points], unlock_tracks=[costumes]

## 1.4 Shared Autoloads (DO NOT MODIFY)

**SaveBus** (`shared/godot/umuty_core/autoload/save_bus.gd`):
- `configure(game_id: String, defaults: Dictionary)` — Initialize per-game save
- `get_value(key: String, default)` — Read saved value
- `set_value(key: String, value)` — Write saved value
- `bump_to_stage(stage_id: int)` — Update highest_stage if new is higher

**LocaleBus** (`shared/godot/umuty_core/autoload/locale_bus.gd`):
- `configure_catalogs(paths: Array[String])` — Load JSON locale files
- `translate_text(key: String, params: Dictionary = {})` — Get translated text
- `toggle_locale()` — Switch between EN/TR
- `get_locale() -> String` — Current locale code
- Signal: `locale_changed(locale: String)`

**StageLibrary** (`shared/godot/umuty_core/scripts/stage_library.gd`):
- `load_from_files(config_path, stages_path)` — Load game config + stages
- `get_stage(stage_id: int) -> Dictionary` — Get stage by ID
- `stage_list() -> Array` — All stages, `stage_count() -> int`
- `.config` — The parsed game_config.json

---

# PART 2: EXACT CURRENT CODE — WHAT TO REPLACE

## 2.1 MEME DASH ARENA

### Constants (lines 5-17 of main.gd)
```gdscript
PLAYER_BASE_Y = 1540.0
PLAYER_DRAW_SCALE = 4.5
LANE_LOCK_INDEX = 1
SLIDE_DURATION = 0.42
WORLD_STAGE_COUNT = 20
lane_positions = [300.0, 540.0, 780.0]
```

### Player Drawing (lines ~426-432) — REPLACE WITH AnimatedSprite2D
Currently draws: rectangle body + rectangle trim + circle helmet + rectangle visor
```gdscript
draw_rect(Rect2(px, py, 88.0, player_height), palette.get("body"))
draw_rect(Rect2(px+12, py+player_height-24, 64, 8), palette.get("trim"))
draw_circle(Vector2(px+44, py-26), 28.0, palette.get("helmet"))
draw_rect(Rect2(px+20, py-20, 48, 10), Color(0.05,0.07,0.12,0.48))
```

**REPLACEMENT** — Create `scenes/entities/player.tscn`:
```
Player (Node2D)
├── SquashStretch (Node2D) — for deformation effects
│   └── AnimatedSprite (AnimatedSprite2D)
│       └── SpriteFrames with: run(4f@12fps), jump(2f), slide(2f), hit(2f), idle(2f)
├── TrailEffect (GPUParticles2D) — speed trail
│   amount:6, lifetime:0.3, one_shot:false, emitting:false
│   process_material: direction(0,0,0), spread:10, velocity:20-40, gravity(0,0,0)
│   scale:0.3-0.8, color: #57E3FF(40%) → #57E3FF(0%), lifetime_randomness:0.3
├── LandDust (GPUParticles2D) — landing dust puff
│   amount:8, lifetime:0.25, one_shot:true, emitting:false
│   emission_shape:SPHERE(r:12), direction(0,-1,0), spread:70, velocity:30-60
│   gravity(0,300,0), scale:0.5-1.5, color: #F5F7FC(50%) → #F5F7FC(0%)
├── JumpDust (GPUParticles2D) — jump launch dust
│   amount:6, lifetime:0.2, one_shot:true, emitting:false
│   emission_shape:SPHERE(r:8), direction(0,1,0), spread:60, velocity:20-40
│   gravity(0,100,0), scale:0.4-1.0, color: #F5F7FC(40%) → #F5F7FC(0%)
└── HitFlashTimer (Timer) — wait_time:0.08, one_shot:true
```

**player.gd** (attach to Player):
```gdscript
extends Node2D

@onready var sprite: AnimatedSprite2D = $SquashStretch/AnimatedSprite
@onready var squash: Node2D = $SquashStretch
@onready var trail: GPUParticles2D = $TrailEffect
@onready var land_dust: GPUParticles2D = $LandDust
@onready var jump_dust: GPUParticles2D = $JumpDust

var current_anim := "run"
var was_grounded := true

func play_anim(name: String) -> void:
    if current_anim == name and sprite.is_playing():
        return
    current_anim = name
    sprite.play(name)

func do_jump() -> void:
    play_anim("jump")
    jump_dust.restart()
    jump_dust.emitting = true
    # Vertical stretch
    var tw = create_tween()
    squash.scale = Vector2(0.7, 1.3)
    tw.tween_property(squash, "scale", Vector2.ONE, 0.15).set_ease(Tween.EASE_OUT)

func do_slide() -> void:
    play_anim("slide")
    # Horizontal squash
    var tw = create_tween()
    squash.scale = Vector2(1.3, 0.7)
    tw.tween_property(squash, "scale", Vector2.ONE, 0.3).set_ease(Tween.EASE_OUT)

func do_land() -> void:
    play_anim("run")
    land_dust.restart()
    land_dust.emitting = true
    var tw = create_tween()
    squash.scale = Vector2(1.2, 0.8)
    tw.tween_property(squash, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)

func do_hit() -> void:
    play_anim("hit")
    sprite.modulate = Color.WHITE
    await get_tree().create_timer(0.08).timeout
    sprite.modulate = Color(1,1,1,1)

func set_trail(active: bool) -> void:
    trail.emitting = active

func apply_skin(palette: Dictionary) -> void:
    sprite.self_modulate = palette.get("body", Color("57e3ff"))
```

### Background (lines ~346-401) — REPLACE WITH ParallaxBackground
Currently: flat `draw_rect()` fills + line strips for skyline

**REPLACEMENT** — Create `scenes/backgrounds/runner_bg.tscn`:
```
ParallaxBackground
├── SkyLayer (ParallaxLayer) motion_scale:(0,0)
│   └── SkyGradient (ColorRect) — full viewport, sky color from world palette
├── HorizonGlowLayer (ParallaxLayer) motion_scale:(0.02,0)
│   └── HorizonGlow (Sprite2D) — soft gradient glow band, 50px tall, world haze color
├── FarSkylineLayer (ParallaxLayer) motion_scale:(0.08,0) motion_mirroring:(2160,0)
│   └── FarSkyline (Sprite2D) — silhouette buildings, import from theme-kit.svg
├── MidBuildingsLayer (ParallaxLayer) motion_scale:(0.25,0) motion_mirroring:(2160,0)
│   └── MidBuildings (Sprite2D) — closer buildings with lit windows
├── NearDecorLayer (ParallaxLayer) motion_scale:(0.6,0) motion_mirroring:(2160,0)
│   └── NearDecor (Sprite2D) — poles, signs, neon
└── RoadLayer (ParallaxLayer) motion_scale:(1.0,0) motion_mirroring:(2160,0)
    └── RoadSurface (Sprite2D) — lane lines, arrows, road texture
```

```gdscript
# runner_bg.gd
extends ParallaxBackground

var scroll_speed := 0.0

func _process(delta: float) -> void:
    scroll_offset.x -= scroll_speed * delta

func set_speed(speed: float) -> void:
    scroll_speed = speed

func apply_palette(palette: Dictionary) -> void:
    $SkyLayer/SkyGradient.color = palette.get("sky", Color("10141f"))
    $HorizonGlowLayer/HorizonGlow.modulate = palette.get("haze", Color("ffc857"))
```

### Obstacle Drawing (~lines 403-423) — REPLACE WITH Sprite2D scenes
Currently: `draw_rect()` for hurdles/blockers, `draw_circle()` for coins

**REPLACEMENT** — Create `scenes/entities/obstacle.tscn`:
```
Obstacle (Node2D)
├── Sprite (Sprite2D) — loaded per type
├── Shadow (Sprite2D) — offset 6px down, 18% alpha black
├── CollectParticles (GPUParticles2D) — for coins
│   amount:16, lifetime:0.35, one_shot:true, explosiveness:0.9
│   emission:SPHERE(r:6), direction(0,-1,0), spread:180, velocity:60-120
│   gravity(0,250,0), angular_velocity:180-360, scale:0.4-1.2
│   color: #FFC857(100%) → #FFC857(0%), damping:20
└── DestroyParticles (GPUParticles2D) — for obstacles
    amount:10, lifetime:0.3, one_shot:true, explosiveness:0.85
    emission:SPHERE(r:10), direction(0,-1,0), spread:120, velocity:40-100
    gravity(0,400,0), scale:0.3-1.0, color: per obstacle type
```

### 7 Skin Palettes (lines 68-76)
```gdscript
"starter_runner": {"body": Color("57e3ff"), "helmet": Color("ff5fd2"), "trim": Color("f5f7fc")}
"receipt_visor": {"body": Color("ffc857"), "helmet": Color("57e3ff"), "trim": Color("10141f")}
"sticker_wrap": {"body": Color("ff5fd2"), "helmet": Color("f5f7fc"), "trim": Color("57e3ff")}
"loop_foil": {"body": Color("b8ff65"), "helmet": Color("ffc857"), "trim": Color("10141f")}
"lag_shell": {"body": Color("f5f7fc"), "helmet": Color("57e3ff"), "trim": Color("ff5fd2")}
"royal_chrome": {"body": Color("ffc857"), "helmet": Color("ff5fd2"), "trim": Color("f5f7fc")}
"glitch_glass": {"body": Color("57e3ff"), "helmet": Color("b8ff65"), "trim": Color("ff5fd2")}
```
Each skin should modulate the sprite differently. When skin changes, call `player.apply_skin(palette)`.

### 6 World Theme Palettes (lines 18-67)
```
trashwave_boardwalk: sky="#171c2d" haze="#ffc857" road="#1b2538" lane="#57e3ff" accent="#57e3ff" trim="#ffc857"
glitch_metro:        sky="#131f30" haze="#57e3ff" road="#141d2b" lane="#ff5fd2" accent="#57e3ff" trim="#ff5fd2"
sticker_storm:       sky="#1e1225" haze="#ff5fd2" road="#1a1728" lane="#ffc857" accent="#ff5fd2" trim="#b8ff65"
heat_leak:           sky="#201612" haze="#ff8f57" road="#1c1814" lane="#ff6b57" accent="#ffc857" trim="#57e3ff"
mono_overdrive:      sky="#111115" haze="#f5f7fc" road="#18181c" lane="#f5f7fc" accent="#f5f7fc" trim="#57e3ff"
royal_circuit:       sky="#141028" haze="#ffc857" road="#141024" lane="#ffc857" accent="#ff5fd2" trim="#ffc857"
```

### Save Data Structure
```gdscript
SaveBus.configure("meme_dash_arena", {
    "highest_stage": 1,
    "coins": 0,
    "last_stage": 1,
    "best_stars": {},        # {"1": 2, "2": 3, ...}
    "best_times": {},        # {"1": 45.2, ...}
    "best_tokens": {},       # {"1": 5, ...}
    "unlocked_skins": ["starter_runner"],
    "unlocked_emotes": ["starter_hype"],
    "claimed_world_rewards": [],
})
```

---

## 2.2 CHAOS STREET ARENA

### All Constants (lines 1-49)
```gdscript
ARENA_RECT = Rect2(120.0, 408.0, 1040.0, 248.0)
EXIT_RECT = Rect2(1108.0, 462.0, 46.0, 112.0)
PLAYER_SPEED = 300.0
PLAYER_RADIUS = 20.0
PLAYER_MAX_HEALTH = 5
NPC_SPEED = 92.0
ATTACK_PUSH = 180.0
THROW_SPEED = 520.0
PROP_HOLD_OFFSET = 38.0
DEFAULT_COMBO_WINDOW = 2.35
DEFAULT_HAZARD_WARNING_WINDOW = 0.75
DEFAULT_ATTACK_BUFFER_WINDOW = 0.14
DEFAULT_STAGE_INTRO_DURATION = 1.35
DEFAULT_TOUCH_DEADZONE = 0.18
DEFAULT_TOUCH_SMOOTH_ACTIVE = 18.0
DEFAULT_TOUCH_SMOOTH_RELEASE = 24.0
DEFAULT_MAX_IMPACT_RINGS = 18
PROP_TYPES = ["crate", "barrel", "bench", "screen", "cone"]
MAP_MISSION_COUNT = 12
```

### All Variable Declarations (lines 51-176)
Total: **126 variables** all in one script. These need to be distributed across modules:

**Game State** → `game_manager.gd`:
- `current_stage_id`, `preview_stage_id`, `active_stage`, `preview_stage`, `mode`
- `player_health`, `mission_time`, `chaos_score`, `destroyed_props`, `defeated_npcs`
- `combo_count`, `combo_timer`, `combo_peak`

**Entity Data** → individual entity scripts:
- `player_pos`, `player_facing`, `player_hit_cd`, `attack_cd`, `held_prop_index`
- `props: Array[Dictionary]`, `npcs: Array[Dictionary]`, `hazards: Array[Dictionary]`

**Input State** → `input_manager.gd`:
- `touch_move_vector`, `touch_move_target`, `touch_pointer_id`, `touch_mouse_drag`
- `buffered_attack_kind`, `buffered_attack_timer`

**UI References** → individual UI scene scripts:
- All 37 UI node variables (lines 78-116)

**Audio** → `audio_manager.gd`:
- `audio_streams`, 5 AudioStreamPlayer references

**Visual Feedback** → `feedback_manager.gd`:
- `flash_color`, `flash_alpha`, `screen_shake`, `impact_rings`

**Settings** → `game_manager.gd`:
- `sfx_enabled`, `shake_enabled`

**Smoke Test** → `smoke_test_manager.gd` (optional):
- All smoke_* variables (lines 160-176)

### Player Drawing (lines 1516-1519) — REPLACE
```gdscript
# Current: 36×40 rect body + 14px circle head + direction line
draw_rect(Rect2(player_pos.x - 18.0, player_pos.y - 20.0, 36.0, 40.0), body_color)
draw_circle(player_pos + Vector2(0.0, -26.0), 14.0, accent_color)
draw_line(player_pos, player_pos + player_facing * 28.0, Color("b8ff65"), 3.0)
```

**REPLACEMENT** — `scenes/entities/brawler_player.tscn`:
```
BrawlerPlayer (Node2D)
├── SquashStretch (Node2D)
│   └── AnimatedSprite (AnimatedSprite2D)
│       └── SpriteFrames:
│           idle: 2f @ 4fps (breathing)
│           walk: 4f @ 8fps (walk cycle)
│           punch: 3f @ 12fps (wind→strike→recover)
│           kick: 3f @ 12fps (wind→extend→return)
│           grab: 2f @ 10fps (reach→hold)
│           throw: 3f @ 12fps (wind→release→follow)
│           hit: 2f @ 10fps (knockback→recover)
│           die: 3f @ 6fps (collapse)
├── DirectionArrow (Line2D)
│   width:3.0, default_color: #B8FF65
├── HealthBar (ProgressBar) — 40px wide, 6px tall, offset (0, -44)
│   min:0, max:PLAYER_MAX_HEALTH
├── ComboLabel (Label) — offset (0, -56), font_size:14
├── PunchImpact (GPUParticles2D)
│   amount:12, lifetime:0.2, one_shot:true, explosiveness:0.95
│   emission:SPHERE(r:8), spread:90, velocity:80-160
│   gravity(0,100,0), scale:0.3-1.0
│   color: #FFC857→#FFC85700, angular_velocity:200-400
├── KickImpact (GPUParticles2D)
│   amount:16, lifetime:0.25, one_shot:true, explosiveness:0.95
│   emission:SPHERE(r:12), spread:120, velocity:100-200
│   gravity(0,80,0), scale:0.4-1.2
│   color: #57E3FF→#57E3FF00, angular_velocity:300-500
├── GrabIndicator (Sprite2D) — visible when holding prop
├── InvincibilityBlink (Timer) — wait_time:0.08, one_shot:false
└── HitStopTimer (Timer) — wait_time:0.033, one_shot:true
```

### NPC Drawing (lines 1566-1592) — REPLACE
```gdscript
# Current: 28×32 rect body + 11px circle head + archetype-specific decorations
draw_rect(Rect2(npc_pos.x-14, npc_pos.y-10, 28, 32), body_color)
draw_circle(npc_pos + Vector2(0, -24), 11.0, Color("f5f7fc"))
# Guard: horizontal bar above head
# Hype: two arms up (lines)
# Runner: two legs extended (lines)
# Boss: larger 44×44 rect + health bar
```

**REPLACEMENT** — `scenes/entities/npc.tscn`:
```
NPC (Node2D)
├── AnimatedSprite (AnimatedSprite2D)
│   SpriteFrames per archetype:
│   panicker: idle(2f), panic(4f@10fps), die(2f)
│   guard: idle(2f), hostile(4f@8fps), patrol(4f), die(2f)
│   hype: idle(2f), cheer(4f@8fps), die(2f)
│   runner: idle(2f), escape(4f@10fps), die(2f)
│   boss: idle(2f), hostile(4f@6fps), hit(2f), die(3f)
├── StateIcon (Sprite2D) — above head, shows !/!!/♫/→
│   visible:false (shown on state change)
├── HealthBar (ProgressBar) — boss only, 40px×6px, offset(0,-44)
├── HitEffect (GPUParticles2D)
│   amount:8, lifetime:0.15, one_shot:true
│   emission:SPHERE(r:6), velocity:40-80, gravity(0,200,0)
│   color: #FFC857
├── DefeatEffect (GPUParticles2D)
│   amount:20, lifetime:0.4, one_shot:true
│   emission:SPHERE(r:14), velocity:60-140, gravity(0,300,0)
│   color: archetype color, scale:0.3-1.0
└── ExclamationEffect (GPUParticles2D)
    amount:4, lifetime:0.3, one_shot:true
    direction(0,-1,0), velocity:20-40, gravity(0,-50,0)
    color: #FFC857
```

**NPC Color by Archetype + State** (from `_npc_color()` function):
```
panicker + idle = #9BA6B8
panicker + panic = #D0D7E6
guard + idle = #FF6B57
guard + hostile = #FF3B2F
hype + idle = #B8FF65
hype + cheer = #D4FF99
runner + idle = #FFC857
runner + escape = #FFD98A
boss + any = #FF5FD2
```

### Prop Drawing (lines 1535-1563) — REPLACE
5 prop types, each with unique geometry:
```
crate: rectangle + inner rectangle shadow
barrel: rectangle + 2 horizontal stripe details
bench: horizontal rectangle + 2 vertical leg rectangles
screen: nested rectangles (frame + screen + glow inner)
cone: triangle (draw_colored_polygon) + white stripe
```

**REPLACEMENT** — `scenes/entities/prop.tscn`:
```
Prop (Node2D)
├── Sprite (Sprite2D) — loaded per kind
├── Shadow (Sprite2D) — offset(4,4), modulate:#000000(18%)
├── HighlightRing (Node2D) — shown when nearby + grabbable
│   └── draw_arc in _draw() or use Line2D circle
├── CarryTether (Line2D) — visible when carried, connects to player
│   width:2.0, default_color:#B8FF65(22%)
├── BreakEffect (GPUParticles2D) — on destruction
│   crate: amount:12, color:#8B6F47, velocity:80-160, gravity(0,400,0)
│   barrel: amount:10, color:#4A6B3A, velocity:60-140, gravity(0,350,0)
│   bench: amount:8, color:#6B5E50, velocity:40-100, gravity(0,300,0)
│   screen: amount:16, color:#57E3FF/#0F141C, velocity:100-200, gravity(0,500,0)
│   cone: amount:6, color:#FF8F57, velocity:50-120, gravity(0,350,0)
└── ThrowTrail (GPUParticles2D) — when thrown
    amount:4, lifetime:0.2, emitting:false
    direction(0,0,0), spread:5, velocity:10-20
    color: #F5F7FC(30%)→#F5F7FC(0%)
```

### Map Dressing (lines 1603-1702) — REPLACE
Currently: 10 different map_id styles × 9 setpiece_styles, all using `draw_rect()`, `draw_circle()`, `draw_line()`

Each map_id draws decorative elements:
- map 1: awnings (rectangles)
- map 2: tables (circles)
- map 3: floor tiles (rectangles)
- map 4: ceiling lights (circles)
- map 5: banners + lanterns (rect+circle)
- map 6: scoreboard lines (rectangles)
- map 7: cabinets (nested rectangles)
- map 8: slash marks (diagonal lines)
- map 9: cubicles (nested rectangles)
- map 10: signs (stacked rectangles)

**REPLACEMENT**: Use `TileMap` or sprite-based decoration:
- Create a `scenes/backgrounds/arena_floor.tscn` with `TileMap`
- Each map_id loads a different tileset
- Setpiece elements become placed `Sprite2D` nodes
- Animate subtle lighting with `PointLight2D` or `CanvasModulate`

### Touch Controls (lines 87-95, 906-960) — KEEP BUT IMPROVE
Virtual joystick + 3 action buttons + pause button. This system works well but needs:
- Visual upgrade: Replace `ColorRect` nub with proper joystick graphic
- Add haptic feedback hints (even if can't implement, leave hooks)
- Cooldown meter visuals (currently `_layout_touch_meter()` draws ColorRect)

### Hazard Drawing (lines 2176-2235) — REPLACE
6 hazard types, all `draw_arc()` and `draw_rect()` and `draw_circle()`:
```
blast_barrel: central circle + expanding arc radius
security_beam: horizontal rectangle bar + emitter circle
hype_speaker: central circle + expanding arc
alarm_pulse: central circle + pulsing arc
spill_zone: rectangle + inner rectangle
shockwave_pad: central circle + expanding arc
```

**REPLACEMENT** — `scenes/entities/hazard.tscn`:
```
Hazard (Node2D)
├── BaseSprite (Sprite2D) — hazard icon/emitter
├── RangeIndicator (Node2D) — draw_arc in _draw for range circle
│   Use shader for animated pulsing edge
├── WarningEffect (GPUParticles2D) — when approaching trigger
│   amount:6, lifetime:0.5, one_shot:false
│   color: hazard-specific warning color
├── TriggerEffect (GPUParticles2D) — when hazard fires
│   amount:20, lifetime:0.3, one_shot:true, explosiveness:0.9
│   color: hazard-specific
└── DamageZone (Area2D) — for collision detection (optional upgrade)
    └── CollisionShape2D
```

### 11 Costume Palettes (lines 25-37)
```
starter_streetwear: body=#57E3FF accent=#FF5FD2
corner_jacket: body=#FFC857 accent=#FF6B57
food_tray: body=#B8FF65 accent=#57E3FF
lobby_robe: body=#F5F7FC accent=#FF5FD2
rooftop_shades: body=#FF5FD2 accent=#F5F7FC
gym_wrap: body=#FF6B57 accent=#B8FF65
parking_vest: body=#FFC857 accent=#10141F
arcade_glow: body=#57E3FF accent=#B8FF65
alley_mask: body=#1D2735 accent=#FFC857
office_tie: body=#F5F7FC accent=#57E3FF
night_neon: body=#B8FF65 accent=#FF5FD2
```

### Save Data Structure (lines 181-194)
```gdscript
SaveBus.configure("chaos_street_arena", {
    "highest_stage": 1,
    "style_points": 0,
    "last_stage": 1,
    "best_scores": {},
    "best_medals": {},
    "cleared_missions": {},
    "unlocked_costumes": ["starter_streetwear"],
    "claimed_map_rewards": [],
    "sfx_enabled": true,
    "shake_enabled": true,
})
```

### Combat System Values
- Punch: damage=1, range=56px, cooldown=0.28s, score=10
- Kick: damage=2, range=82px, cooldown=0.45s, score=18
- Throw: score=12, speed=520px/s
- Prop destroy: score=18, combo_bonus=4
- NPC defeat: score=28 (regular), 80 (boss), combo_bonus=4
- NPC hit: score=8, combo_bonus=2
- Player hit: invincibility=0.7s, knockback=26px
- Combo window: 2.35s, chain scoring formula: min((combo-1)*base_bonus, 18)

### Mission Completion Conditions (lines 2518-2533)
```
destruction: destroyed_props >= stage.destruction_target
brawl: defeated_npcs >= stage.brawl_target
combo: chaos_score >= stage.chaos_target
survive: mission_time >= stage.survive_seconds
escape: chaos_score >= escape_threshold AND player in EXIT_RECT
boss: all boss NPCs defeated
```

---

## 2.3 PARKOUR FAIL SIMULATOR

### Constants (lines 5-12)
```
PLAYER_HALF_WIDTH = 20.0, PLAYER_HEIGHT = 56.0
MOVE_SPEED = 320.0, BASE_JUMP_SPEED = -560.0, BOUNCE_JUMP_SPEED = -760.0
GRAVITY = 1500.0, GROUND_Y = 576.0, FALL_LIMIT_Y = 820.0
ZONE_STAGE_COUNT = 15
```

### Player Drawing (lines 1084-1095) — REPLACE
```gdscript
# Current: rectangle body + circle head + visor + trim + speed trail
var body_rect := Rect2(px-20, py-56, 40, 56)
draw_rect(shadow_rect, Color(0,0,0,0.18))  # shadow
# Speed trail (2 fading rectangles behind)
draw_rect(body_rect, costume.get("body"))   # body
draw_rect(trim_rect, costume.get("trim"))   # trim strip
draw_circle(head_pos, 18.0, costume.get("head"))  # head
draw_rect(visor_rect, Color(0.05,0.07,0.12,0.45)) # visor
```

**REPLACEMENT** — `scenes/entities/parkour_player.tscn`:
```
ParkourPlayer (Node2D)
├── SquashStretch (Node2D)
│   └── AnimatedSprite (AnimatedSprite2D)
│       SpriteFrames: idle(2f), run(4f@10fps), jump(3f), fall(2f@6fps), land(2f), wall_slide(2f)
├── JumpDust (GPUParticles2D)
│   amount:6, lifetime:0.2, one_shot:true
│   direction(0,1,0), spread:60, velocity:20-40, gravity(0,100,0)
│   color:#F5F7FC(40%)
├── LandDust (GPUParticles2D)
│   amount:10, lifetime:0.25, one_shot:true
│   emission:SPHERE(r:16), direction(0,-1,0), spread:80, velocity:40-80
│   gravity(0,300,0), color:#F5F7FC(50%)
├── SpeedTrail (GPUParticles2D)
│   amount:4, lifetime:0.15, one_shot:false, emitting:false
│   direction(0,0,0), velocity:5-10, gravity(0,0,0)
│   color: costume body color (20%)
├── FallWind (GPUParticles2D)
│   amount:6, lifetime:0.1, one_shot:false, emitting:false
│   direction(0,-1,0), spread:20, velocity:100-200
│   color:#F5F7FC(15%)
└── DeathEffect (GPUParticles2D)
    amount:16, lifetime:0.5, one_shot:true
    emission:SPHERE(r:20), spread:180, velocity:60-140
    gravity(0,300,0), color:#FF6B57
```

### 9 Costume Palettes (lines 34-44)
```
starter_tracksuit: body=#57E3FF head=#FF5FD2 trim=#F5F7FC
warmup_jacket: body=#FFC857 head=#57E3FF trim=#10141F
billboard_bonk: body=#FF5FD2 head=#F5F7FC trim=#57E3FF
factory_flip: body=#FF8F57 head=#FFC857 trim=#10141F
sketch_runner: body=#F5F7FC head=#57E3FF trim=#FF5FD2
neon_zip: body=#57E3FF head=#B8FF65 trim=#FF5FD2
metro_mischief: body=#FFC857 head=#F5F7FC trim=#57E3FF
storm_dash: body=#8CB6FF head=#F5F7FC trim=#B8FF65
skyline_glow: body=#FF5FD2 head=#FFC857 trim=#F5F7FC
```

### 8 Zone Theme Palettes (lines 24-33)
```
warmup_roofs: sky=#171C2D horizon=#FFB36B ground=#161D2A accent=#57E3FF trim=#FFC857
billboard_blocks: sky=#1A1530 horizon=#B8FF65 ground=#141C2B accent=#FF5FD2 trim=#57E3FF
factory_air: sky=#23181B horizon=#FF8F57 ground=#1C1B24 accent=#FFC857 trim=#57E3FF
sketch_towers: sky=#1B2036 horizon=#F5F7FC ground=#171D2F accent=#57E3FF trim=#FF5FD2
neon_shafts: sky=#130F25 horizon=#FF5FD2 ground=#111723 accent=#57E3FF trim=#B8FF65
metro_frames: sky=#132232 horizon=#57E3FF ground=#17202D accent=#FFC857 trim=#F5F7FC
storm_rails: sky=#121827 horizon=#8CB6FF ground=#131A24 accent=#B8FF65 trim=#57E3FF
final_skyline: sky=#171025 horizon=#FFC857 ground=#141825 accent=#FF5FD2 trim=#57E3FF
```

### Platform Types (lines 464-514)
```
platform (normal): width=96-98, color=#F5F7FC, no special behavior
drop (crumbles): width=88, color=#FF6B57, drops 0.34s after landing
bounce (trampoline): width=86, color=#B8FF65, velocity=BOUNCE_JUMP_SPEED on land
swing (moves): width=84, color=accent, oscillates x position with sin()
narrow (thin): width=62, color=#FFC857, just smaller
```

### Save Data (lines 93-104)
```gdscript
SaveBus.configure("parkour_fail_simulator", {
    "highest_stage": 1, "style_points": 0, "last_stage": 1,
    "best_medals": {}, "best_times": {},
    "cleared_stages": {},
    "unlocked_costumes": ["starter_tracksuit"],
    "claimed_zone_rewards": [],
})
```

---

## 2.4 MERGE MEME MARKET

### Constants (lines 5-28)
```
BOARD_WIDTH=5, BOARD_SIZE=25, DISTRICT_MISSION_COUNT=15
TIER_BADGES = ["POP","ZIP","GAG","WAVE","LOOP","GLOW","RUSH","MEGA"]
```

### 8 District Theme Palettes (lines 18-27)
```
sticker_strip: bg=#F5F1EA panel=#FFF8F0 accent=#FF8F57 trim=#57E3FF ink=#10141F
reaction_row: bg=#F3EEFC panel=#FBF7FF accent=#FF5FD2 trim=#57E3FF ink=#171022
chaos_corner: bg=#FFF4EE panel=#FFFAF6 accent=#FF6B57 trim=#FFC857 ink=#1B1412
loop_plaza: bg=#EEF7FF panel=#F8FCFF accent=#57E3FF trim=#B8FF65 ink=#122032
lag_market: bg=#ECF3F0 panel=#F8FFFB accent=#7AD69F trim=#57E3FF ink=#15211E
trend_alley: bg=#FFF7F0 panel=#FFFDF8 accent=#FFC857 trim=#FF5FD2 ink=#24170A
pixel_harbor: bg=#EEF4FF panel=#F7FBFF accent=#57E3FF trim=#FFC857 ink=#122033
late_night_bazaar: bg=#15111F panel=#20172C accent=#FFC857 trim=#FF5FD2 ink=#F5F7FC
```

### Board Cell Colors by Tier (lines 842-850)
```
T1=#FFC857, T2=#57E3FF, T3=#FF5FD2, T4=#B8FF65, T5=#F5F7FC
(cycles for T6-T8)
```

### Save Data (lines 66-80)
```gdscript
SaveBus.configure("merge_meme_market", {
    "highest_stage": 1, "cash": 0, "tickets": 0, "last_stage": 1,
    "best_tiers": {}, "best_run_cash": {},
    "cleared_missions": {},
    "unlocked_board_skins": ["starter_checkout"],
    "unlocked_badges": ["starter_receipt"],
    "claimed_district_rewards": [],
})
```

---

# PART 3: AUDIO UPGRADE — COMPLETE SPECIFICATION

## 3.1 Current Generator Problems
**File**: `scripts/generate_audio_placeholders.py` (253 lines)
- Line 10: `SAMPLE_RATE = 22050` → Change to `44100`
- Line 17-26: Only `math.sin()` → Add square, saw, triangle, noise
- Line 43-51: 2 bars × 1.6s = 3.2s loops → Change to 16 bars × 2.0s = 32s
- Lines 69-88: Only 18 SFX defined → Expand to 62+ SFX
- Lines 90-187: Only 4 loops defined → Expand + improve quality

## 3.2 New Waveforms to Add
```python
SAMPLE_RATE = 44100  # UPGRADED from 22050

def square_wave(freq, t):
    return 1.0 if math.sin(2*math.pi*freq*t) >= 0 else -1.0

def sawtooth_wave(freq, t):
    return 2.0*(freq*t - math.floor(freq*t + 0.5))

def triangle_wave(freq, t):
    return 2.0*abs(sawtooth_wave(freq, t)) - 1.0

def noise():
    return random.uniform(-1.0, 1.0)

def adsr(t, total, attack=0.05, decay=0.1, sustain=0.7, release=0.2):
    if t < attack: return t/attack
    elif t < attack+decay: return 1.0-(1.0-sustain)*((t-attack)/decay)
    elif t < total-release: return sustain
    else: return sustain*(1.0-(t-(total-release))/release)

def kick_drum(dur=0.15):
    samples = []
    for i in range(int(SAMPLE_RATE*dur)):
        t = i/SAMPLE_RATE
        freq = 150*math.exp(-t*20)
        env = math.exp(-t*15)
        samples.append(int(math.sin(2*math.pi*freq*t)*env*0.5*32767))
    return samples

def snare_drum(dur=0.12):
    samples = []
    for i in range(int(SAMPLE_RATE*dur)):
        t = i/SAMPLE_RATE
        env = math.exp(-t*18)
        val = math.sin(2*math.pi*200*t)*0.3 + random.uniform(-1,1)*0.7
        samples.append(int(val*env*0.4*32767))
    return samples

def hihat(dur=0.05):
    samples = []
    for i in range(int(SAMPLE_RATE*dur)):
        t = i/SAMPLE_RATE
        env = math.exp(-t*40)
        samples.append(int(random.uniform(-1,1)*env*0.25*32767))
    return samples
```

## 3.3 Music Specs Per Game
```
MEME DASH ARENA: BPM=140, Key=C major, 16 bars (34s)
  Lead: square wave melody (C5,E5,G5,C6 pattern)
  Bass: sawtooth (C2,G2 alternating)
  Drums: kick(1,3) + snare(2,4) + hihat(every 8th)

MERGE MEME MARKET: BPM=90, Key=F major, 20 bars (44s)
  Lead: sine wave melody with vibrato
  Bass: triangle (F2,C3 alternating)
  Drums: kick(1) + soft snare(3 only)

PARKOUR FAIL SIMULATOR: BPM=130, Key=D minor, 16 bars (30s)
  Lead: triangle wave
  Bass: square (D2,A2)
  Drums: kick(1,2.5) + snare(2,4) + hihat(every 8th)

CHAOS STREET ARENA: BPM=150, Key=A minor, 16 bars (26s)
  Lead: sawtooth wave
  Bass: square (A1,E2)
  Drums: heavy kick(1,3) + snare(2,4) + double hihat
```

## 3.4 Complete SFX List (62 total)

**Common (7)**: ui_select, ui_confirm, ui_back, ui_hover[NEW], ui_error[NEW], ui_transition[NEW], ui_achievement[NEW]

**Meme Dash (15)**: dash_jump, dash_coin, dash_clear, dash_fail, meme_loop, dash_slide[NEW], dash_land[NEW], dash_near_miss[NEW], dash_combo_1[NEW], dash_combo_2[NEW], dash_combo_3[NEW], dash_star[NEW], dash_world_unlock[NEW], dash_powerup[NEW], dash_shield_break[NEW]

**Merge Market (12)**: merge_pop, merge_win, merge_loop, merge_select[NEW], merge_deselect[NEW], merge_invalid[NEW], merge_chain[NEW], merge_tier_up[NEW], merge_unlock[NEW], merge_fail[NEW], merge_cash[NEW], merge_district[NEW]

**Parkour (15)**: parkour_jump, parkour_fail, parkour_goal, parkour_loop, parkour_land[NEW], parkour_bounce[NEW], parkour_drop[NEW], parkour_swing[NEW], parkour_checkpoint[NEW], parkour_fake_finish[NEW], parkour_respawn[NEW], parkour_near_miss[NEW], parkour_wind[NEW], parkour_medal[NEW], parkour_zone_unlock[NEW]

**Chaos Street (20)**: chaos_hit, chaos_throw, chaos_break, chaos_alarm, chaos_clear, chaos_fail, chaos_loop, chaos_punch_whiff[NEW], chaos_kick_whiff[NEW], chaos_grab[NEW], chaos_npc_panic[NEW], chaos_npc_cheer[NEW], chaos_npc_flee[NEW], chaos_combo_ding[NEW], chaos_combo_break[NEW], chaos_hazard_warning[NEW], chaos_boss_roar[NEW], chaos_boss_hit[NEW], chaos_health_low[NEW], chaos_escape_open[NEW]

---

# PART 4: GAMEPLAY ADDITIONS

## 4.1 Meme Dash — Power-ups
5 types: magnet(5s), shield(1hit), speed_boost(3s,1.5x), double_coins(5s,2x), shrink(3s)
- Add `powerup_slots` array to stage JSON
- Spawn as entities in lanes
- Visual: animated bobbing sprite + PointLight2D glow
- On collect: particles + SFX + timed buff

## 4.2 Meme Dash — Combo System
- Consecutive coins without hitting obstacles
- Multiplier: x2 at 5, x3 at 10, x5 at 20 consecutive
- Window: 1.5s between coins before reset
- Visual: combo counter on HUD, color changes at thresholds
- Break: screen shake + combo_break SFX

## 4.3 Parkour — Wall Jump
- Detect wall adjacency (player x within 4px of platform edge, y within platform bounds)
- On wall: reduce fall speed by 50%, play wall_slide animation
- Jump from wall: 1.2x horizontal speed opposite direction, 0.85x vertical
- Resets double jump

## 4.4 Parkour — Double Jump
- Unlockable per zone (add to zone_config)
- One extra jump in mid-air
- 0.75x base jump speed
- Reset on grounded or wall jump

## 4.5 Chaos Street — Charged Attacks
- Hold punch/kick button for 0.4+ seconds = charged version
- Charged punch: 2x damage, 84px range (vs 56), 360° (vs arc), 25 score
- Charged kick: 3x damage, 120px range (vs 82), 36 score, larger knockback
- Visual: charging glow on button + player glow buildup

## 4.6 Chaos Street — New NPC Archetypes
- `caller`: calls 1-2 reinforcement NPCs every 6 seconds when hostile
- `healer`: heals nearest injured NPC for 1 HP every 4 seconds
- `bomber`: throws explosive at player every 5 seconds (small blast radius)
- `shield_guard`: blocks frontal attacks (must kick from behind to damage)

## 4.7 Merge Market — Special Tiles
- `wildcard`: matches any tier, 5% spawn rate
- `bomb`: on merge, clears all 4 adjacent cells, 3% spawn rate
- `multiplier`: next merge = 2x cash, 4% spawn rate
- `freeze`: locked for 3 turns then normal, placed by board events

## 4.8 Merge Market — Merge Animations
- Select: cell scales to 1.06, pulsing glow border
- Merge: both cells scale to 0.5 → target cell scales to 1.2 → bounce to 1.0
- Tier-up celebration: full-screen confetti particles
- Chain merge: auto-trigger 0.3s delay if adjacent match created

---

# PART 5: SHADERS

## 5.1 Hit Flash
```glsl
shader_type canvas_item;
uniform float flash : hint_range(0,1) = 0.0;
uniform vec4 flash_color : source_color = vec4(1);
void fragment() {
    vec4 c = texture(TEXTURE, UV);
    COLOR = mix(c, flash_color, flash);
    COLOR.a = c.a;
}
```

## 5.2 Outline
```glsl
shader_type canvas_item;
uniform float width : hint_range(0,10) = 2.0;
uniform vec4 color : source_color = vec4(0.06,0.08,0.12,1);
void fragment() {
    vec4 c = texture(TEXTURE, UV);
    if (c.a < 0.5) {
        float mx = 0.0;
        vec2 ps = TEXTURE_PIXEL_SIZE;
        for (float x=-width; x<=width; x+=1.0)
            for (float y=-width; y<=width; y+=1.0)
                mx = max(mx, texture(TEXTURE, UV+vec2(x,y)*ps).a);
        COLOR = mx > 0.5 ? color : c;
    } else COLOR = c;
}
```

## 5.3 Speed Lines
```glsl
shader_type canvas_item;
uniform float speed : hint_range(0,1) = 0.0;
uniform float t = 0.0;
void fragment() {
    vec2 d = UV - vec2(0.5);
    float a = atan(d.y, d.x);
    float line = sin(a*20.0+t*10.0)*0.5+0.5;
    float fade = smoothstep(0.2,0.5,length(d));
    COLOR = vec4(1,1,1, line*fade*speed*0.15);
}
```

---

# PART 6: UNCHANGED FILES

```
shared/godot/umuty_core/**           — ZERO modifications
games/*/godot/data/stages.json       — Structure stays same
games/*/godot/data/game_config.json  — Structure stays same
scripts/validate_repo.py             — Must still pass
docs/**, branding/**                 — Read-only reference
```

# PART 7: NEW LOCALIZATION KEYS

Add to each game's `localization.json` (both EN and TR):
```json
{"combo.display": {"en": "{count}x Combo!", "tr": "{count}x Kombo!"}},
{"powerup.magnet": {"en": "Magnet!", "tr": "Mıknatıs!"}},
{"powerup.shield": {"en": "Shield!", "tr": "Kalkan!"}},
// ... all new UI text for new features
```

# PART 8: TUTORIAL / ONBOARDING SYSTEM

Every game MUST have an interactive tutorial on the first 3 stages. No player should wonder what to do.

## 8.1 Tutorial Architecture

Create `scenes/ui/tutorial_overlay.tscn` per game:
```
TutorialOverlay (CanvasLayer) — layer: 10 (above everything)
├── DimBackground (ColorRect) — full screen, Color(0,0,0,0.4), mouse_filter:IGNORE
├── HighlightCutout (Control) — transparent hole around target element
├── InstructionPanel (PanelContainer)
│   ├── Icon (TextureRect) — finger/arrow/gesture icon
│   ├── Text (RichTextLabel) — instruction text (localized)
│   └── NextButton (Button) — "Got it" / "Anladım"
├── ArrowPointer (Sprite2D) — animated bouncing arrow
│   └── AnimationPlayer — bounce up/down loop
└── SkipButton (Button) — top-right "Skip Tutorial" / "Atla"
```

```gdscript
# tutorial_manager.gd
extends Node

signal tutorial_completed

var steps: Array[Dictionary] = []
var current_step := 0
var is_active := false

func start_tutorial(tutorial_steps: Array[Dictionary]) -> void:
    steps = tutorial_steps
    current_step = 0
    is_active = true
    _show_step(0)

func _show_step(index: int) -> void:
    if index >= steps.size():
        _complete()
        return
    var step = steps[index]
    # step format: {"target": "lane_right", "text_key": "tutorial.swipe_right", "gesture": "swipe", "pause": true}
    overlay.instruction_text.text = _t(step.get("text_key", ""))
    overlay.arrow.position = step.get("arrow_pos", Vector2.ZERO)
    overlay.arrow.visible = step.has("arrow_pos")
    if step.get("pause", false):
        get_tree().paused = true  # Pause game during instruction
    overlay.visible = true

func advance() -> void:
    current_step += 1
    _show_step(current_step)

func skip() -> void:
    _complete()

func _complete() -> void:
    is_active = false
    overlay.visible = false
    get_tree().paused = false
    SaveBus.set_value("tutorial_done", true)
    tutorial_completed.emit()
```

## 8.2 Tutorial Steps Per Game

### Meme Dash Arena (Stage 1-3)
```gdscript
var TUTORIAL_STEPS := [
    # Stage 1: Basic lane movement
    {"text_key": "tutorial.dash.welcome", "pause": true, "gesture": "none"},
    {"text_key": "tutorial.dash.move_right", "target": "lane_right", "arrow_pos": Vector2(780, 1400), "gesture": "swipe_right", "wait_for": "lane_change_right"},
    {"text_key": "tutorial.dash.move_left", "target": "lane_left", "arrow_pos": Vector2(300, 1400), "gesture": "swipe_left", "wait_for": "lane_change_left"},
    {"text_key": "tutorial.dash.collect_coin", "arrow_pos": Vector2(540, 800), "gesture": "none", "wait_for": "coin_collected"},
    # Stage 2: Jump & Slide
    {"text_key": "tutorial.dash.jump", "gesture": "swipe_up", "wait_for": "player_jumped"},
    {"text_key": "tutorial.dash.slide", "gesture": "swipe_down", "wait_for": "player_slid"},
    # Stage 3: Stars
    {"text_key": "tutorial.dash.stars", "pause": true, "gesture": "none"},
]
```

### Chaos Street Arena (Stage 1-3)
```gdscript
var TUTORIAL_STEPS := [
    {"text_key": "tutorial.chaos.welcome", "pause": true},
    {"text_key": "tutorial.chaos.move", "gesture": "joystick", "arrow_pos": Vector2(160, 580), "wait_for": "player_moved"},
    {"text_key": "tutorial.chaos.punch", "gesture": "tap", "arrow_pos": Vector2(1100, 560), "wait_for": "punch_hit"},
    {"text_key": "tutorial.chaos.kick", "gesture": "tap", "arrow_pos": Vector2(1100, 620), "wait_for": "kick_hit"},
    {"text_key": "tutorial.chaos.grab", "gesture": "tap", "arrow_pos": Vector2(1040, 590), "wait_for": "prop_grabbed"},
    {"text_key": "tutorial.chaos.throw", "gesture": "tap", "wait_for": "prop_thrown"},
]
```

### Parkour Fail Simulator (Stage 1-3)
```gdscript
var TUTORIAL_STEPS := [
    {"text_key": "tutorial.parkour.welcome", "pause": true},
    {"text_key": "tutorial.parkour.move", "gesture": "arrows", "wait_for": "player_moved"},
    {"text_key": "tutorial.parkour.jump", "gesture": "tap_jump", "wait_for": "player_jumped"},
    {"text_key": "tutorial.parkour.platform_types", "pause": true},
    {"text_key": "tutorial.parkour.checkpoint", "pause": true},
]
```

### Merge Meme Market (Stage 1-3)
```gdscript
var TUTORIAL_STEPS := [
    {"text_key": "tutorial.merge.welcome", "pause": true},
    {"text_key": "tutorial.merge.select", "arrow_pos": Vector2(432, 800), "wait_for": "cell_selected"},
    {"text_key": "tutorial.merge.merge", "wait_for": "merge_done"},
    {"text_key": "tutorial.merge.goal", "pause": true},
    {"text_key": "tutorial.merge.moves", "pause": true},
]
```

## 8.3 Tutorial Localization Keys to Add
```json
{
  "tutorial.dash.welcome": {"en": "Welcome to Meme Dash Arena! Let's learn the basics.", "tr": "Meme Dash Arena'ya hoş geldin! Temel kontrolleri öğrenelim."},
  "tutorial.dash.move_right": {"en": "Swipe RIGHT to change lane →", "tr": "SAĞA kaydır → şerit değiştir"},
  "tutorial.dash.move_left": {"en": "Swipe LEFT to change lane ←", "tr": "SOLA kaydır ← şerit değiştir"},
  "tutorial.dash.collect_coin": {"en": "Collect coins to earn points!", "tr": "Puan kazanmak için coinleri topla!"},
  "tutorial.dash.jump": {"en": "Swipe UP to jump over obstacles ↑", "tr": "Engellerin üzerinden atlamak için YUKARI kaydır ↑"},
  "tutorial.dash.slide": {"en": "Swipe DOWN to slide under arches ↓", "tr": "Kemerlerin altından kaymak için AŞAĞI kaydır ↓"},
  "tutorial.dash.stars": {"en": "Earn up to 3 stars per stage. Go for gold!", "tr": "Her stage'de 3 yıldıza kadar kazan. Altını hedefle!"},
  "tutorial.skip": {"en": "Skip", "tr": "Atla"},
  "tutorial.next": {"en": "Got it!", "tr": "Anladım!"},
  "tutorial.chaos.welcome": {"en": "Welcome to Chaos Street Arena! Time to brawl!", "tr": "Chaos Street Arena'ya hoş geldin! Dövüş zamanı!"},
  "tutorial.chaos.move": {"en": "Use the joystick to move around", "tr": "Hareket etmek için joystick'i kullan"},
  "tutorial.chaos.punch": {"en": "Tap PUNCH to attack! (Fast, low damage)", "tr": "Saldırmak için YUMRUK'a dokun! (Hızlı, düşük hasar)"},
  "tutorial.chaos.kick": {"en": "Tap KICK for heavy attack! (Slow, high damage)", "tr": "Güçlü saldırı için TEKMEye dokun! (Yavaş, yüksek hasar)"},
  "tutorial.chaos.grab": {"en": "Tap GRAB near a prop to pick it up", "tr": "Bir nesneyi almak için yakınında YAKALA'ya dokun"},
  "tutorial.chaos.throw": {"en": "Tap GRAB again to throw!", "tr": "Fırlatmak için tekrar YAKALA'ya dokun!"}
}
```

---

# PART 9: DAILY REWARD SYSTEM

## 9.1 Architecture

Create `shared/godot/umuty_core/scripts/daily_reward.gd` (new shared utility, NOT an autoload modification):
```gdscript
# daily_reward.gd — Usage: var dr = DailyReward.new(); dr.configure(SaveBus)
class_name DailyReward
extends RefCounted

const CYCLE_LENGTH := 7
const REWARDS := [
    {"type": "currency", "amount": 50},   # Day 1
    {"type": "currency", "amount": 75},   # Day 2
    {"type": "currency", "amount": 100},  # Day 3
    {"type": "currency", "amount": 150},  # Day 4
    {"type": "currency", "amount": 200},  # Day 5
    {"type": "currency", "amount": 300},  # Day 6
    {"type": "skin", "id": "daily_special", "currency_fallback": 500},  # Day 7
]

var save_bus: Node  # Reference to SaveBus autoload

func configure(bus: Node) -> void:
    save_bus = bus

func can_claim_today() -> bool:
    var last_claim_date: String = str(save_bus.get_value("daily_last_claim", ""))
    var today := _today_string()
    return last_claim_date != today

func get_current_day() -> int:
    # Returns 0-6 (which day in the cycle)
    return int(save_bus.get_value("daily_streak", 0)) % CYCLE_LENGTH

func get_streak() -> int:
    return int(save_bus.get_value("daily_streak", 0))

func claim() -> Dictionary:
    if not can_claim_today():
        return {}
    var day := get_current_day()
    var reward := REWARDS[day].duplicate()

    # Check if streak is broken (more than 48 hours since last claim)
    var last_claim: String = str(save_bus.get_value("daily_last_claim", ""))
    if last_claim != "" and _days_since(last_claim) > 1:
        # Streak broken, reset to day 0
        save_bus.set_value("daily_streak", 0)
        day = 0
        reward = REWARDS[0].duplicate()

    save_bus.set_value("daily_last_claim", _today_string())
    save_bus.set_value("daily_streak", int(save_bus.get_value("daily_streak", 0)) + 1)

    # Apply reward
    if reward.get("type") == "currency":
        var currency_key: String = str(save_bus.get_value("_primary_currency", "coins"))
        var current: int = int(save_bus.get_value(currency_key, 0))
        save_bus.set_value(currency_key, current + int(reward.get("amount", 0)))

    return reward

func _today_string() -> String:
    var dt := Time.get_date_dict_from_system()
    return "%04d-%02d-%02d" % [dt.year, dt.month, dt.day]

func _days_since(date_str: String) -> int:
    var today_unix := Time.get_unix_time_from_system()
    var parts := date_str.split("-")
    if parts.size() < 3:
        return 99
    var dt := {"year": int(parts[0]), "month": int(parts[1]), "day": int(parts[2]), "hour": 0, "minute": 0, "second": 0}
    var then_unix := Time.get_unix_time_from_datetime_dict(dt)
    return int((today_unix - then_unix) / 86400.0)
```

## 9.2 Daily Reward UI

Create `scenes/ui/daily_reward_popup.tscn` per game:
```
DailyRewardPopup (CanvasLayer) — layer: 15
├── Backdrop (ColorRect) — full screen, Color(0,0,0,0.5)
├── Panel (PanelContainer) — centered, 600×800
│   ├── Title (Label) — "Daily Reward!" / "Günlük Ödül!"
│   ├── DayGrid (GridContainer) — 7 columns
│   │   ├── DayCell_1 (VBoxContainer)
│   │   │   ├── DayLabel (Label) — "Day 1"
│   │   │   ├── Icon (TextureRect) — coin/skin icon
│   │   │   ├── AmountLabel (Label) — "+50"
│   │   │   └── CheckMark (TextureRect) — visible if already claimed
│   │   ├── DayCell_2 ... DayCell_7 (same structure)
│   ├── StreakLabel (Label) — "Streak: 5 days!" / "Seri: 5 gün!"
│   ├── ClaimButton (Button) — "Claim!" / "Al!"
│   │   └── GPUParticles2D — celebration burst on claim
│   └── CloseButton (Button) — "Close" / "Kapat"
└── ConfettiEffect (GPUParticles2D)
    amount:40, lifetime:1.5, one_shot:true, explosiveness:0.7
    color: random from brand palette
```

```gdscript
# daily_reward_popup.gd
extends CanvasLayer

@onready var day_cells: Array[Control] = []
@onready var claim_button: Button = $Panel/ClaimButton
@onready var streak_label: Label = $Panel/StreakLabel
@onready var confetti: GPUParticles2D = $ConfettiEffect

var daily_reward: DailyReward

func _ready() -> void:
    daily_reward = DailyReward.new()
    daily_reward.configure(SaveBus)
    claim_button.pressed.connect(_on_claim)

func show_popup() -> void:
    if not daily_reward.can_claim_today():
        visible = false
        return
    visible = true
    var current_day := daily_reward.get_current_day()
    streak_label.text = _t("daily.streak", {"days": daily_reward.get_streak()})
    _highlight_day(current_day)
    # Animate in
    var tween = create_tween()
    $Panel.scale = Vector2(0.5, 0.5)
    $Panel.modulate.a = 0
    tween.tween_property($Panel, "scale", Vector2.ONE, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
    tween.parallel().tween_property($Panel, "modulate:a", 1.0, 0.2)

func _on_claim() -> void:
    var reward = daily_reward.claim()
    if reward.is_empty():
        return
    confetti.emitting = true
    _play_sfx("ui_achievement")
    # Show reward amount animation
    claim_button.text = _t("daily.claimed")
    claim_button.disabled = true
    await get_tree().create_timer(1.5).timeout
    visible = false
```

## 9.3 Save Data Additions (add to each game's defaults)
```gdscript
"daily_last_claim": "",
"daily_streak": 0,
"_primary_currency": "coins",  # game-specific: coins/cash/style_points
```

## 9.4 Daily Reward Localization Keys
```json
{
  "daily.title": {"en": "Daily Reward!", "tr": "Günlük Ödül!"},
  "daily.day": {"en": "Day {day}", "tr": "Gün {day}"},
  "daily.streak": {"en": "Streak: {days} days!", "tr": "Seri: {days} gün!"},
  "daily.claim": {"en": "Claim!", "tr": "Al!"},
  "daily.claimed": {"en": "Claimed ✓", "tr": "Alındı ✓"},
  "daily.close": {"en": "Close", "tr": "Kapat"},
  "daily.special": {"en": "Special Skin!", "tr": "Özel Kostüm!"},
  "daily.broken": {"en": "Streak reset! Come back daily!", "tr": "Seri sıfırlandı! Her gün gel!"}
}
```

---

# PART 10: ACHIEVEMENT SYSTEM

## 10.1 Architecture

Create `shared/godot/umuty_core/scripts/achievement_tracker.gd`:
```gdscript
class_name AchievementTracker
extends RefCounted

signal achievement_unlocked(achievement_id: String, title: String)

var definitions: Array[Dictionary] = []
var save_bus: Node

func configure(bus: Node, achievement_list: Array[Dictionary]) -> void:
    save_bus = bus
    definitions = achievement_list

func check_all() -> void:
    var unlocked: Array = save_bus.get_value("achievements_unlocked", [])
    for ach in definitions:
        var id: String = str(ach.get("id", ""))
        if id in unlocked:
            continue
        if _is_met(ach):
            unlocked.append(id)
            save_bus.set_value("achievements_unlocked", unlocked)
            achievement_unlocked.emit(id, str(ach.get("title_key", "")))

func _is_met(ach: Dictionary) -> bool:
    var condition: String = str(ach.get("condition", ""))
    var target: int = int(ach.get("target", 0))
    var save_key: String = str(ach.get("save_key", ""))
    match condition:
        "stage_reached":
            return int(save_bus.get_value("highest_stage", 0)) >= target
        "currency_total":
            return int(save_bus.get_value(save_key, 0)) >= target
        "items_unlocked":
            return _saved_array(save_key).size() >= target
        "dict_count":
            return _saved_dict(save_key).size() >= target
    return false

func get_progress(ach_id: String) -> Dictionary:
    for ach in definitions:
        if str(ach.get("id")) == ach_id:
            var current := _get_current_value(ach)
            var target := int(ach.get("target", 0))
            return {"current": current, "target": target, "percent": clampf(float(current)/float(target), 0.0, 1.0)}
    return {}

func _get_current_value(ach: Dictionary) -> int:
    match str(ach.get("condition", "")):
        "stage_reached": return int(save_bus.get_value("highest_stage", 0))
        "currency_total": return int(save_bus.get_value(str(ach.get("save_key")), 0))
        "items_unlocked": return _saved_array(str(ach.get("save_key"))).size()
        "dict_count": return _saved_dict(str(ach.get("save_key"))).size()
    return 0

func _saved_array(key: String) -> Array:
    var v = save_bus.get_value(key, [])
    return v if v is Array else []

func _saved_dict(key: String) -> Dictionary:
    var v = save_bus.get_value(key, {})
    return v if v is Dictionary else {}
```

## 10.2 Achievement Definitions Per Game

### Meme Dash Arena
```gdscript
const ACHIEVEMENTS := [
    {"id": "first_run", "title_key": "ach.first_run", "condition": "stage_reached", "target": 1, "icon": "star"},
    {"id": "world_1", "title_key": "ach.world_1", "condition": "stage_reached", "target": 20, "icon": "trophy"},
    {"id": "world_3", "title_key": "ach.world_3", "condition": "stage_reached", "target": 60, "icon": "trophy"},
    {"id": "all_clear", "title_key": "ach.all_clear", "condition": "stage_reached", "target": 120, "icon": "crown"},
    {"id": "rich_100", "title_key": "ach.rich_100", "condition": "currency_total", "save_key": "coins", "target": 100, "icon": "coin"},
    {"id": "rich_1000", "title_key": "ach.rich_1000", "condition": "currency_total", "save_key": "coins", "target": 1000, "icon": "coin"},
    {"id": "skins_3", "title_key": "ach.skins_3", "condition": "items_unlocked", "save_key": "unlocked_skins", "target": 3, "icon": "shirt"},
    {"id": "all_skins", "title_key": "ach.all_skins", "condition": "items_unlocked", "save_key": "unlocked_skins", "target": 7, "icon": "shirt"},
    {"id": "gold_10", "title_key": "ach.gold_10", "condition": "dict_count", "save_key": "best_stars", "target": 10, "icon": "medal"},
]
```

### Chaos Street Arena
```gdscript
const ACHIEVEMENTS := [
    {"id": "first_brawl", "title_key": "ach.first_brawl", "condition": "stage_reached", "target": 1, "icon": "fist"},
    {"id": "map_1", "title_key": "ach.map_1", "condition": "stage_reached", "target": 12, "icon": "map"},
    {"id": "map_5", "title_key": "ach.map_5", "condition": "stage_reached", "target": 60, "icon": "map"},
    {"id": "all_missions", "title_key": "ach.all_missions", "condition": "stage_reached", "target": 120, "icon": "crown"},
    {"id": "style_500", "title_key": "ach.style_500", "condition": "currency_total", "save_key": "style_points", "target": 500, "icon": "star"},
    {"id": "costumes_5", "title_key": "ach.costumes_5", "condition": "items_unlocked", "save_key": "unlocked_costumes", "target": 5, "icon": "shirt"},
    {"id": "gold_15", "title_key": "ach.gold_15", "condition": "dict_count", "save_key": "best_medals", "target": 15, "icon": "medal"},
]
```

(Similar patterns for Parkour and Merge — adapt save_key and targets)

## 10.3 Achievement Notification Toast

Create `scenes/ui/achievement_toast.tscn`:
```
AchievementToast (CanvasLayer) — layer: 20
└── Panel (PanelContainer) — anchored top-center, offset_y: -80 (starts off-screen)
    ├── HBox (HBoxContainer)
    │   ├── Icon (TextureRect) — 48×48 achievement icon
    │   └── VBox (VBoxContainer)
    │       ├── Title (Label) — "Achievement Unlocked!" font_size:16
    │       └── Name (Label) — achievement name, font_size:20, accent color
    └── ProgressBar — 3.0s auto-dismiss timer
```

```gdscript
# achievement_toast.gd
extends CanvasLayer

@onready var panel: PanelContainer = $Panel

func show_achievement(title: String) -> void:
    $Panel/HBox/VBox/Name.text = title
    visible = true
    # Slide in from top
    panel.position.y = -100
    var tween = create_tween()
    tween.tween_property(panel, "position:y", 20, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
    tween.tween_interval(2.5)  # Show for 2.5 seconds
    tween.tween_property(panel, "position:y", -100, 0.3).set_ease(Tween.EASE_IN)
    tween.tween_callback(func(): visible = false)
```

---

# PART 11: SPLASH SCREEN + LOADING SYSTEM

## 11.1 Splash Screen

Create `scenes/splash.tscn` — set as `run/main_scene` in `project.godot`:
```
Splash (Control) — full_rect
├── Background (ColorRect) — Color("#10141f"), full_rect
├── LogoContainer (CenterContainer) — full_rect
│   └── Logo (TextureRect) — Umuty logo from branding/
├── AnimationPlayer
│   └── "splash_in" animation:
│       0.0s: Logo scale(0.5), modulate.a(0)
│       0.3s: Logo scale(1.05), modulate.a(1)
│       0.5s: Logo scale(1.0)
│       1.5s: hold
│       2.0s: Logo modulate.a(0)
└── LoadingBar (ProgressBar) — bottom center, 200×6px, accent color
```

```gdscript
# splash.gd
extends Control

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var loading_bar: ProgressBar = $LoadingBar

func _ready() -> void:
    anim.play("splash_in")
    loading_bar.value = 0
    # Preload resources during splash
    _preload_game()

func _preload_game() -> void:
    loading_bar.value = 20
    await get_tree().create_timer(0.3).timeout
    loading_bar.value = 50
    await get_tree().create_timer(0.4).timeout
    loading_bar.value = 80
    await get_tree().create_timer(0.3).timeout
    loading_bar.value = 100
    await get_tree().create_timer(0.5).timeout
    # Transition to main menu
    get_tree().change_scene_to_file("res://scenes/main.tscn")
```

## 11.2 Stage Loading Screen

Create `scenes/ui/loading_screen.tscn`:
```
LoadingScreen (CanvasLayer) — layer: 25
├── Background (ColorRect) — full screen, game theme color
├── CenterContent (VBoxContainer)
│   ├── TipLabel (Label) — random gameplay tip (localized)
│   ├── SpinnerIcon (TextureRect) — rotating loading indicator
│   │   └── AnimationPlayer — continuous rotation
│   └── LoadingLabel (Label) — "Loading..." / "Yükleniyor..."
└── ProgressBar — bottom, accent color
```

```gdscript
# loading_screen.gd
extends CanvasLayer

const TIPS_KEYS := [
    "tip.combo", "tip.dodge", "tip.boss", "tip.powerup",
    "tip.shortcut", "tip.coins", "tip.retry", "tip.explore",
]

func show_loading() -> void:
    visible = true
    # Random tip
    var tip_key = TIPS_KEYS[randi() % TIPS_KEYS.size()]
    $CenterContent/TipLabel.text = LocaleBus.translate_text(tip_key)
    # Fade in
    modulate.a = 0
    var tween = create_tween()
    tween.tween_property(self, "modulate:a", 1.0, 0.15)

func hide_loading() -> void:
    var tween = create_tween()
    tween.tween_property(self, "modulate:a", 0.0, 0.2)
    await tween.finished
    visible = false
```

## 11.3 Update project.godot
```ini
# Change main scene from current to splash:
run/main_scene="res://scenes/splash.tscn"
```

---

# PART 12: NOTCH / SAFE AREA HANDLING

## 12.1 Safe Area Manager

Create `scripts/safe_area_manager.gd` (add as autoload or attach to root):
```gdscript
# safe_area_manager.gd
extends Node

var safe_margins := {"top": 0, "bottom": 0, "left": 0, "right": 0}

func _ready() -> void:
    _update_safe_area()
    get_viewport().size_changed.connect(_update_safe_area)

func _update_safe_area() -> void:
    var screen_size := DisplayServer.screen_get_size()
    var safe_area := DisplayServer.get_display_safe_area()

    safe_margins.top = safe_area.position.y
    safe_margins.left = safe_area.position.x
    safe_margins.bottom = screen_size.y - (safe_area.position.y + safe_area.size.y)
    safe_margins.right = screen_size.x - (safe_area.position.x + safe_area.size.x)

func apply_to_container(container: MarginContainer) -> void:
    container.add_theme_constant_override("margin_top", safe_margins.top)
    container.add_theme_constant_override("margin_bottom", safe_margins.bottom)
    container.add_theme_constant_override("margin_left", safe_margins.left)
    container.add_theme_constant_override("margin_right", safe_margins.right)

func get_safe_rect() -> Rect2:
    var vp := get_viewport().get_visible_rect()
    return Rect2(
        safe_margins.left,
        safe_margins.top,
        vp.size.x - safe_margins.left - safe_margins.right,
        vp.size.y - safe_margins.top - safe_margins.bottom
    )
```

## 12.2 Apply to All UI Scenes

Every menu/HUD root should be wrapped in a MarginContainer:
```
MainScene
└── SafeAreaMargin (MarginContainer) — call safe_area_manager.apply_to_container(this)
    └── [actual UI content]
```

For Chaos Street Arena touch controls, clamp positions within safe area:
```gdscript
func _layout_touch_controls() -> void:
    var safe := safe_area_manager.get_safe_rect()
    touch_move_pad.position = Vector2(safe.position.x + 20, safe.end.y - 180)
    touch_punch_button.position = Vector2(safe.end.x - 160, safe.end.y - 120)
    # ... etc
```

---

# PART 13: LEADERBOARD SYSTEM

## 13.1 Local Leaderboard (Phase 1 — implement now)

Create `shared/godot/umuty_core/scripts/local_leaderboard.gd`:
```gdscript
class_name LocalLeaderboard
extends RefCounted

const MAX_ENTRIES := 10

var save_bus: Node

func configure(bus: Node) -> void:
    save_bus = bus

func submit_score(stage_id: int, score: int, time: float) -> int:
    # Returns rank (1-based) or 0 if not in top 10
    var key := "leaderboard_%d" % stage_id
    var entries: Array = save_bus.get_value(key, [])
    var entry := {"score": score, "time": time, "date": Time.get_date_string_from_system()}
    entries.append(entry)
    entries.sort_custom(func(a, b): return int(a.get("score", 0)) > int(b.get("score", 0)))
    if entries.size() > MAX_ENTRIES:
        entries.resize(MAX_ENTRIES)
    save_bus.set_value(key, entries)

    # Find rank
    for i in range(entries.size()):
        if entries[i].get("score") == score and entries[i].get("time") == time:
            return i + 1
    return 0

func get_entries(stage_id: int) -> Array:
    return save_bus.get_value("leaderboard_%d" % stage_id, [])

func get_best_score(stage_id: int) -> int:
    var entries = get_entries(stage_id)
    if entries.is_empty():
        return 0
    return int(entries[0].get("score", 0))
```

## 13.2 Leaderboard UI

Create `scenes/ui/leaderboard_panel.tscn`:
```
LeaderboardPanel (PanelContainer) — toggleable from stage select
├── Title (Label) — "Best Scores" / "En İyi Skorlar"
├── ScrollContainer
│   └── VBox (VBoxContainer)
│       └── [EntryRow × 10] (HBoxContainer each)
│           ├── RankLabel (Label) — "#1", "#2", ...
│           ├── ScoreLabel (Label) — score value
│           ├── TimeLabel (Label) — time value
│           └── DateLabel (Label) — date
└── CloseButton (Button)
```

---

# PART 14: GHOST REPLAY SYSTEM

## 14.1 Architecture (Parkour + Meme Dash only)

```gdscript
# ghost_recorder.gd
class_name GhostRecorder
extends RefCounted

var frames: Array[Dictionary] = []
var recording := false
var frame_interval := 0.05  # Record every 50ms (20 FPS ghost)
var timer := 0.0

func start_recording() -> void:
    frames.clear()
    recording = true
    timer = 0.0

func stop_recording() -> Array[Dictionary]:
    recording = false
    return frames.duplicate()

func record_frame(delta: float, pos: Vector2, anim: String) -> void:
    if not recording:
        return
    timer += delta
    if timer >= frame_interval:
        timer -= frame_interval
        frames.append({"p": pos, "a": anim})

func save_ghost(stage_id: int, save_bus: Node) -> void:
    save_bus.set_value("ghost_%d" % stage_id, frames)

func load_ghost(stage_id: int, save_bus: Node) -> Array:
    return save_bus.get_value("ghost_%d" % stage_id, [])
```

```gdscript
# ghost_player.gd — Attach to a Node2D with AnimatedSprite2D
extends Node2D

@onready var sprite: AnimatedSprite2D = $GhostSprite

var frames: Array = []
var current_frame := 0
var timer := 0.0
var playback_speed := 0.05
var active := false

func start_playback(ghost_frames: Array) -> void:
    frames = ghost_frames
    current_frame = 0
    timer = 0.0
    active = true
    modulate = Color(1, 1, 1, 0.3)  # Semi-transparent ghost

func _process(delta: float) -> void:
    if not active or frames.is_empty():
        return
    timer += delta
    if timer >= playback_speed:
        timer -= playback_speed
        current_frame += 1
        if current_frame >= frames.size():
            active = false
            visible = false
            return
    var frame = frames[current_frame]
    position = frame.get("p", Vector2.ZERO)
    var anim: String = str(frame.get("a", "run"))
    if sprite.animation != anim:
        sprite.play(anim)
```

## 14.2 Ghost Scene Tree
```
GhostPlayer (Node2D)
├── GhostSprite (AnimatedSprite2D) — same SpriteFrames as player
│   modulate: Color(1, 1, 1, 0.3)
│   material: ShaderMaterial with ghost_tint.gdshader
└── GhostTrail (GPUParticles2D) — subtle trail
    amount:3, lifetime:0.1, color: #57E3FF(15%)
```

Ghost shader:
```glsl
// ghost_tint.gdshader
shader_type canvas_item;
void fragment() {
    vec4 c = texture(TEXTURE, UV);
    COLOR = vec4(0.34, 0.89, 1.0, c.a * 0.3);  // Cyan tint, 30% opacity
}
```

---

# PART 15: CAMERA EFFECTS SYSTEM

## 15.1 Camera Manager

Create `scripts/camera_manager.gd`:
```gdscript
# camera_manager.gd — Attach to Camera2D or use as standalone
extends Node

var camera: Camera2D
var base_zoom := Vector2.ONE
var base_offset := Vector2.ZERO

func configure(cam: Camera2D) -> void:
    camera = cam
    base_zoom = cam.zoom
    base_offset = cam.offset

# --- ZOOM PUNCH (quick zoom in/out for impacts) ---
func zoom_punch(intensity: float = 0.05, duration: float = 0.1) -> void:
    if camera == null:
        return
    var tween = camera.create_tween()
    tween.tween_property(camera, "zoom", base_zoom + Vector2(intensity, intensity), duration * 0.3).set_ease(Tween.EASE_OUT)
    tween.tween_property(camera, "zoom", base_zoom, duration * 0.7).set_ease(Tween.EASE_IN_OUT)

# --- SLOW MOTION (for dramatic moments) ---
func slow_motion(time_scale: float = 0.3, duration: float = 0.5) -> void:
    Engine.time_scale = time_scale
    await camera.get_tree().create_timer(duration * time_scale).timeout
    # Smooth return to normal
    var tween = camera.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
    tween.tween_method(func(v): Engine.time_scale = v, time_scale, 1.0, 0.2)

# --- BOSS INTRO ZOOM ---
func boss_intro(boss_pos: Vector2, duration: float = 1.0) -> void:
    if camera == null:
        return
    var original_pos = camera.global_position
    var tween = camera.create_tween()
    # Zoom into boss
    tween.tween_property(camera, "zoom", base_zoom + Vector2(0.3, 0.3), duration * 0.4).set_ease(Tween.EASE_OUT)
    tween.parallel().tween_property(camera, "global_position", boss_pos, duration * 0.4).set_ease(Tween.EASE_OUT)
    tween.tween_interval(duration * 0.3)
    # Return to player
    tween.tween_property(camera, "zoom", base_zoom, duration * 0.3).set_ease(Tween.EASE_IN_OUT)
    tween.parallel().tween_property(camera, "global_position", original_pos, duration * 0.3).set_ease(Tween.EASE_IN_OUT)

# --- STAGE CLEAR CELEBRATION ---
func stage_clear_effect() -> void:
    if camera == null:
        return
    # Slow-mo + slight zoom
    Engine.time_scale = 0.3
    var tween = camera.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
    tween.tween_property(camera, "zoom", base_zoom + Vector2(0.08, 0.08), 0.15)
    tween.tween_interval(0.3)
    tween.tween_property(camera, "zoom", base_zoom, 0.2)
    tween.parallel().tween_method(func(v): Engine.time_scale = v, 0.3, 1.0, 0.3)

# --- DEATH ZOOM OUT ---
func death_zoom_out(duration: float = 0.6) -> void:
    if camera == null:
        return
    Engine.time_scale = 0.5
    var tween = camera.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
    tween.tween_property(camera, "zoom", base_zoom - Vector2(0.15, 0.15), duration * 0.6).set_ease(Tween.EASE_OUT)
    tween.tween_interval(duration * 0.4)
    tween.tween_method(func(v): Engine.time_scale = v, 0.5, 1.0, 0.2)

# --- COMBO ZOOM ---
func combo_zoom(combo_count: int) -> void:
    if camera == null or combo_count < 5:
        return
    var intensity = clampf(float(combo_count) * 0.005, 0.02, 0.1)
    zoom_punch(intensity, 0.08)
```

## 15.2 When to Trigger Camera Effects

| Event | Effect | Games |
|-------|--------|-------|
| Punch/kick hit | `zoom_punch(0.03, 0.08)` | Chaos Street |
| Boss appears | `boss_intro(boss_pos, 1.2)` | Chaos Street |
| Boss defeated | `stage_clear_effect()` + confetti | Chaos Street |
| Death/fail | `death_zoom_out(0.6)` | All 4 |
| Stage clear | `stage_clear_effect()` | All 4 |
| Combo x10+ | `combo_zoom(count)` | Meme Dash, Chaos |
| Power-up collect | `zoom_punch(0.04, 0.1)` | Meme Dash |
| Bounce on trampoline | `zoom_punch(0.05, 0.12)` | Parkour |
| Tier-up merge | `zoom_punch(0.03, 0.1)` | Merge Market |

---

# PART 16: MUSIC CROSSFADE SYSTEM

## 16.1 Crossfade Audio Manager

Upgrade the `audio_manager.gd` in each game:
```gdscript
# Audio crossfade addition to audio_manager.gd
var music_a: AudioStreamPlayer  # Currently playing
var music_b: AudioStreamPlayer  # Fade-in target
var crossfade_active := false

func _ready() -> void:
    music_a = AudioStreamPlayer.new()
    music_a.bus = "Music"
    add_child(music_a)
    music_b = AudioStreamPlayer.new()
    music_b.bus = "Music"
    music_b.volume_db = -80  # Start silent
    add_child(music_b)

func crossfade_to(stream: AudioStream, duration: float = 0.5) -> void:
    if music_a.stream == stream and music_a.playing:
        return  # Already playing this track

    music_b.stream = stream
    music_b.volume_db = -80
    music_b.play()

    var tween = create_tween()
    # Fade out current
    tween.tween_property(music_a, "volume_db", -80, duration)
    # Fade in new
    tween.parallel().tween_property(music_b, "volume_db", 0, duration)
    await tween.finished

    # Swap references
    music_a.stop()
    var temp = music_a
    music_a = music_b
    music_b = temp

func stop_music(duration: float = 0.3) -> void:
    var tween = create_tween()
    tween.tween_property(music_a, "volume_db", -80, duration)
    await tween.finished
    music_a.stop()
```

## 16.2 Music Track Assignment

Each game needs 3 tracks minimum:
```
[GAME]/godot/audio/menu_loop.wav     — Menu/idle music
[GAME]/godot/audio/game_loop.wav     — Gameplay music
[GAME]/godot/audio/result_fanfare.wav — Win/fail sting (5-10 seconds, not looping)
```

Trigger crossfades at mode transitions:
```gdscript
func _show_menu() -> void:
    audio_manager.crossfade_to(menu_music_stream, 0.5)

func _start_stage(stage_id: int) -> void:
    audio_manager.crossfade_to(game_music_stream, 0.3)

func _win_stage() -> void:
    audio_manager.crossfade_to(result_fanfare_stream, 0.2)
```

---

# PART 17: HAPTIC FEEDBACK

## 17.1 Haptic Manager

Create `scripts/haptic_manager.gd`:
```gdscript
# haptic_manager.gd
extends Node

var enabled := true

func configure(is_enabled: bool) -> void:
    enabled = is_enabled

func light() -> void:
    # UI taps, coin collect
    if enabled:
        Input.vibrate_handheld(30)

func medium() -> void:
    # Punch hit, jump land
    if enabled:
        Input.vibrate_handheld(50)

func heavy() -> void:
    # Kick hit, prop break
    if enabled:
        Input.vibrate_handheld(80)

func impact() -> void:
    # Player hit, death
    if enabled:
        Input.vibrate_handheld(120)

func success() -> void:
    # Stage clear, achievement
    if enabled:
        Input.vibrate_handheld(60)
        await get_tree().create_timer(0.1).timeout
        Input.vibrate_handheld(40)

func boss_defeat() -> void:
    # Boss defeated — pattern vibration
    if enabled:
        Input.vibrate_handheld(80)
        await get_tree().create_timer(0.08).timeout
        Input.vibrate_handheld(120)
        await get_tree().create_timer(0.08).timeout
        Input.vibrate_handheld(200)
```

## 17.2 Haptic Trigger Points

| Event | Haptic Level | Games |
|-------|-------------|-------|
| UI button tap | `light()` | All |
| Coin/token collect | `light()` | Meme Dash, Merge |
| Jump | `light()` | Meme Dash, Parkour |
| Land on platform | `medium()` | Parkour |
| Bounce pad | `medium()` | Parkour |
| Punch hit | `medium()` | Chaos Street |
| Kick hit | `heavy()` | Chaos Street |
| Prop break | `heavy()` | Chaos Street |
| Merge cells | `medium()` | Merge Market |
| Player takes damage | `impact()` | All |
| Death/fail | `impact()` | All |
| Stage clear | `success()` | All |
| Achievement unlock | `success()` | All |
| Boss defeat | `boss_defeat()` | Chaos Street |
| Combo break | `medium()` | Meme Dash, Chaos |

## 17.3 Save Setting
Add `"haptic_enabled": true` to each game's save defaults. Toggle from settings/pause menu.

---

# PART 18: RATE / REVIEW PROMPT

## 18.1 Review Prompt Manager

```gdscript
# review_prompt.gd
extends Node

const PROMPT_AFTER_STAGE := 20  # Show after stage 20
const NEVER_SHOW_KEY := "review_prompt_dismissed"

var save_bus: Node

func configure(bus: Node) -> void:
    save_bus = bus

func should_show() -> bool:
    if bool(save_bus.get_value(NEVER_SHOW_KEY, false)):
        return false  # User already responded
    if int(save_bus.get_value("highest_stage", 0)) < PROMPT_AFTER_STAGE:
        return false  # Not enough progress
    if bool(save_bus.get_value("review_shown_this_session", false)):
        return false  # Already shown this session
    return true

func mark_shown() -> void:
    save_bus.set_value("review_shown_this_session", true)

func dismiss_forever() -> void:
    save_bus.set_value(NEVER_SHOW_KEY, true)

func open_store() -> void:
    dismiss_forever()
    # Platform-specific store URL
    if OS.get_name() == "Android":
        OS.shell_open("https://play.google.com/store/apps/details?id=com.umuty.GAME_ID")
    elif OS.get_name() == "iOS":
        OS.shell_open("https://apps.apple.com/app/idAPP_ID")
```

## 18.2 Review Prompt UI

Create `scenes/ui/review_prompt.tscn`:
```
ReviewPrompt (CanvasLayer) — layer: 18
├── Backdrop (ColorRect) — Color(0,0,0,0.4)
└── Panel (PanelContainer) — centered, 500×300
    ├── Title (Label) — "Enjoying the game?" / "Oyunu beğendin mi?"
    ├── Description (Label) — "Rate us!" / "Bizi puanla!"
    ├── StarRow (HBoxContainer) — 5 star icons (decorative)
    ├── HBox (HBoxContainer)
    │   ├── RateButton (Button) — "Rate Now!" / "Puanla!"
    │   └── LaterButton (Button) — "Later" / "Sonra"
    └── NeverButton (Button) — "Don't ask again" / "Bir daha sorma"
```

```gdscript
# review_prompt_ui.gd
extends CanvasLayer

func _on_rate_pressed() -> void:
    review_prompt.open_store()
    _play_sfx("ui_confirm")
    visible = false

func _on_later_pressed() -> void:
    review_prompt.mark_shown()
    _play_sfx("ui_back")
    visible = false

func _on_never_pressed() -> void:
    review_prompt.dismiss_forever()
    _play_sfx("ui_back")
    visible = false
```

## 18.3 Review Prompt Localization
```json
{
  "review.title": {"en": "Enjoying the game?", "tr": "Oyunu beğendin mi?"},
  "review.body": {"en": "Your rating helps us improve!", "tr": "Puanın bize gelişmemizde yardımcı olur!"},
  "review.rate": {"en": "Rate Now!", "tr": "Şimdi Puanla!"},
  "review.later": {"en": "Later", "tr": "Sonra"},
  "review.never": {"en": "Don't ask again", "tr": "Bir daha sorma"}
}
```

---

# PART 19: UPDATED SAVE DATA DEFAULTS

After adding all new systems, each game's `SaveBus.configure()` needs these additional keys:

```gdscript
# Add to ALL games:
"tutorial_done": false,
"daily_last_claim": "",
"daily_streak": 0,
"achievements_unlocked": [],
"haptic_enabled": true,
"review_prompt_dismissed": false,
"review_shown_this_session": false,
"music_volume": 1.0,
"sfx_volume": 1.0,
```

---

# PART 20: UPDATED EXECUTION ORDER

1. Architecture refactor (all 4 games)
2. Import SVGs, create sprite sheets
3. Replace `_draw()` with Sprite2D/AnimatedSprite2D
4. Add particle effects
5. Add shaders
6. Upgrade audio generator + generate all SFX + 3 tracks per game
7. Replace programmatic UI with `.tscn` scenes
8. Add UI transitions (Tween-based)
9. **Add splash screen + loading system** [NEW]
10. **Add safe area / notch handling** [NEW]
11. **Add music crossfade** [NEW]
12. **Add camera effects** [NEW]
13. **Add haptic feedback** [NEW]
14. Implement gameplay additions (power-ups, combos, wall jump, charged attacks)
15. **Add tutorial / onboarding** [NEW]
16. **Add daily reward system** [NEW]
17. **Add achievement system** [NEW]
18. **Add ghost replay** [NEW]
19. **Add local leaderboard** [NEW]
20. **Add rate/review prompt** [NEW]
21. Add new localization keys (for ALL new features)
22. Run `validate_repo.py`
23. Run smoke test
24. Performance test at 60 FPS

---

# PART 21: IMPLEMENTED STATE READABILITY SLICE

Implemented on `2026-06-17 01:40:31 +0300` as the next direct production block after objective interaction guidance.

- `Meme Dash Arena`: runner reaction forecasts now draw jump/slide/blocker/reward-specific guidance from live route entities.
- `Merge Meme Market`: merge items now draw match-readiness, target-state, selection, recent-merge, board-peak, and tier-pip badges.
- `Parkour Fail Simulator`: the active runner now receives a player-centric landing intent layer with risk-colored guide arcs and platform-kind callouts.
- `Chaos Street Arena`: the real 3D sandbox now adds prop break shards, repair glints, NPC intent markers, and emotion sparks.
- Final focused proof passed: all four scene smokes, all four gameplay smokes under `state_readability_runtime_v2`, `validate_repo.py`, `validate_store_metadata.py --deep-images`, store-ready status generation, and `git diff --check`.
- No external assets were imported; all work uses repo-owned drawing, internal atlas references, primitive Godot meshes, and existing game metadata.

---

# PART 22: IMPLEMENTED ACTION CHOREOGRAPHY SLICE

Implemented on `2026-06-18` as a `12`-piece production block before validation.

- Meme runner action commitment: timing pips, commit meter, jump/slide/dodge/align/hold/reward ghost choreography.
- Merge live cascade prediction: second-merge topology scan, kinetic orbits, target links, depth pips, goal-ready marks, outcome atlas chips.
- Parkour takeoff/recovery choreography: ideal edge windows, speed pips, jump ghosts, airborne arcs, landing body/limb/foot reactions.
- Chaos pooled 3D silhouette attachments: six prop families plus NPC role tool/trail/core transforms driven by live state and urgency.
- No external art, animation, model, UI, SFX, or marketplace package was imported.
- Final proof: all four scene smokes and gameplay smokes passed under `action_choreography_runtime`; repo/store validators passed and Chaos reached `78` visible prop detail meshes plus `112` visible NPC detail meshes.

---

# PART 23: IMPLEMENTED CONTACT AND CONSEQUENCE SLICE

Implemented on `2026-06-18` as a `15`-piece production block before validation.

- Meme: live near-miss timers now drive balance arms, foot recovery and chain beats; pickup timers drive reach/reward transfer; fail pulse drives tumble and impact frames.
- Merge: each real merge now stages input, transformation and outcome nodes; live topology drives follow-up cascade routes; qualifying tiers/combos connect the board event to a customer reaction anchor.
- Parkour: near misses stage edge-balance recovery, fail ghosts expand into a five-frame tumble, and a new checkpoint recovery state distinguishes activation from respawn rebound.
- Chaos: pooled props add contact arc/core/breakoff plate meshes; pooled NPCs add hit plate/spark/recovery ring meshes; short simulation timers drive contact, damage and recovery phases.
- Asset policy: no external art, animation, model, audio, marketplace package, competitor asset, or unclear-license download was imported.

---

# PART 24: IMPLEMENTED ARTICULATED IDENTITY SLICE

Implemented on `2026-06-18` as another `15`-piece production block before validation.

- Meme runner anatomy now uses shoulder/elbow/hand and hip/knee/foot chains, shoe soles, ground-contact particles, and skin-specific scarf/cape/fin/vent/visor/crown treatments.
- Merge item rendering now adds fabric, ceramic, foil, metal, coin, crystal, energy, and crate material identities; live merge fragments inherit item family; customers receive mood-driven articulated hands and props.
- Parkour runner anatomy now reacts to velocity, air, and fail state; all nine costumes add distinct equipment silhouettes; feet produce grounded skid, dust, landing compression, and airborne streaks.
- Chaos player and NPC pools now include persistent head/shoulder/leg/foot anatomy; prop pools add family-driven mechanic left/right/panel components with live damage, carry, and throw response.
- Asset policy remains repo-authored runtime drawing and Godot primitives only.

# PART 26: IMPLEMENTED EXPRESSIVE FOLLOW-THROUGH SLICE

Implemented on `2026-06-18` as a `12`-piece production block before validation.

- Meme events now continue through facial focus, helmet recoil, visor damage, and head follow frames.
- Merge consequences now continue from board unwrapping into stocked shelves and customer receipt handoff.
- Parkour traversal now exposes wall friction, planted foot timing, and two-hand swing tension.
- Chaos damage/carry states now alter pooled shell separation, NPC armor integrity, and player forearm bracing.
- All work remains copyright-safe and built from live game state plus repository-owned runtime construction.

# PART 27: IMPLEMENTED WEATHER, POPULATION, AND FACIAL READABILITY SLICE

Implemented on `2026-06-18` as a `12`-piece production-first block: six-theme runner weather and splashes, populated market logistics, staffed parkour venues with tracking camera cranes, and pooled state-driven 3D faces for Chaos player/NPC bodies.

# PART 25: IMPLEMENTED WORLD PHYSICALITY SLICE

Implemented on `2026-06-18` as a `15`-piece production block before validation.

- Meme routes now own six authored moving surface families, pressure-driven obstacle deformation, and close-camera side props that move with route progress.
- Merge boards now expose working conveyor slats, rollers, scan motion, district packaging, and selected/merged-item transfer into the fulfillment chute.
- Parkour courses now use close foreground trusses/cables, live player-to-platform hand contact, and landing-driven bounce compression and rebound.
- Chaos uses persistent pooled three-part prop shells, role armor, and player/NPC grip anatomy responding to damage, carry, throw, combat family, urgency, and boss state.
- Asset policy remains repo-authored runtime drawing and Godot primitives only.

---

> **END OF ULTRA-DETAILED MASTER PLAN**
> Now includes 11 additional production systems: Tutorial, Daily Rewards, Achievements, Splash/Loading, Safe Area, Leaderboard, Ghost Replay, Camera Effects, Music Crossfade, Haptic Feedback, Rate/Review.
> Verified against codebase April 19, 2026.
