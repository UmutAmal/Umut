#!/usr/bin/env python3
from __future__ import annotations

import json
import math
import random
from dataclasses import dataclass
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
STORE_ROOT = ROOT / "store"
FONT_DISPLAY = ROOT / "store/fonts/NotoSans-Bold.ttf"
FONT_BODY = ROOT / "store/fonts/NotoSans-Regular.ttf"


@dataclass(frozen=True)
class GameVisual:
    slug: str
    name: str
    atlas: Path
    stages: Path
    primary: str
    secondary: str
    accent: str
    dark: str
    shots_en: list[tuple[str, str]]
    shots_tr: list[tuple[str, str]]


GAMES = [
    GameVisual(
        slug="meme-dash-arena",
        name="Meme Dash Arena",
        atlas=ROOT / "games/meme-dash-arena/godot/assets/generated/meme_dash_production_atlas_v1.png",
        stages=ROOT / "games/meme-dash-arena/godot/data/stages.json",
        primary="#B8FF65",
        secondary="#173B2C",
        accent="#FF5FD2",
        dark="#071810",
        shots_en=[
            ("Run weird rules", "Mutators twist every stage"),
            ("Dodge, jump, slide", "Fast lane chaos for short sessions"),
            ("Collect your style", "Skins, emotes, trails, and medals"),
            ("360 stages", "A long arcade path with replay goals"),
        ],
        shots_tr=[
            ("Tuhaf kurallarda koş", "Her bölüm mutatorlarla değişir"),
            ("Kaç, zıpla, kay", "Kısa seanslar için hızlı şerit kaosu"),
            ("Tarzını topla", "Skin, emote, iz ve madalyalar"),
            ("360 bölüm", "Tek günde bitmeyen uzun arcade yolculuğu"),
        ],
    ),
    GameVisual(
        slug="merge-shitpost-market",
        name="Merge Meme Market",
        atlas=ROOT / "games/merge-shitpost-market/godot/assets/generated/merge_market_production_atlas_v1.png",
        stages=ROOT / "games/merge-shitpost-market/godot/data/stages.json",
        primary="#FFC857",
        secondary="#3A2412",
        accent="#57E3FF",
        dark="#1B1008",
        shots_en=[
            ("Merge absurd items", "Build chains of original collectibles"),
            ("Finish customer orders", "Every mission changes the board plan"),
            ("Upgrade the market", "Unlock shelves, skins, and rewards"),
            ("360 missions", "Compact puzzles with long-term progress"),
        ],
        shots_tr=[
            ("Absürt eşyaları birleştir", "Orijinal koleksiyon zincirleri kur"),
            ("Siparişleri tamamla", "Her görev tahta planını değiştirir"),
            ("Dükkanı büyüt", "Raf, tema ve ödülleri aç"),
            ("360 görev", "Kısa bulmacalar, uzun ilerleme"),
        ],
    ),
    GameVisual(
        slug="parkur-fail-simulator",
        name="Parkour Fail Simulator",
        atlas=ROOT / "games/parkur-fail-simulator/godot/assets/generated/parkour_fail_production_atlas_v1.png",
        stages=ROOT / "games/parkur-fail-simulator/godot/data/stages.json",
        primary="#FF5FD2",
        secondary="#24113A",
        accent="#B8FF65",
        dark="#13071B",
        shots_en=[
            ("Jump into chaos", "Fast retries keep every fail funny"),
            ("Traps, bounces, fakes", "Master compact parkour stages"),
            ("Medal your runs", "Bronze, silver, and gold targets"),
            ("360 stages", "A huge fail parkour campaign"),
        ],
        shots_tr=[
            ("Kaosa zıpla", "Hızlı tekrar her düşüşü komik tutar"),
            ("Tuzak, zıplatıcı, sahte bitiş", "Kısa parkurlarda ustalaş"),
            ("Koşulara madalya al", "Bronz, gümüş ve altın hedefler"),
            ("360 stage", "Dev bir fail parkur kampanyası"),
        ],
    ),
    GameVisual(
        slug="chaos-street-arena",
        name="Chaos Street Arena",
        atlas=ROOT / "games/chaos-street-arena/godot/assets/generated/chaos_street_production_atlas_v1.png",
        stages=ROOT / "games/chaos-street-arena/godot/data/stages.json",
        primary="#57E3FF",
        secondary="#102D3A",
        accent="#FFC857",
        dark="#06141A",
        shots_en=[
            ("Spawn the chaos", "Props, NPCs, and silly arena missions"),
            ("Break everything", "Debris, impacts, combos, and reactions"),
            ("Sandbox freeplay", "Make your own ridiculous street moment"),
            ("360 missions", "A long slapstick brawler campaign"),
        ],
        shots_tr=[
            ("Kaosu başlat", "Eşya, NPC ve saçma arena görevleri"),
            ("Her şeyi kır", "Parça, çarpışma, kombo ve tepkiler"),
            ("Sandbox freeplay", "Kendi absürt sokak anını kur"),
            ("360 görev", "Uzun bir slapstick dövüş kampanyası"),
        ],
    ),
]

TARGETS = {
    "apple_iphone_6_9": (1290, 2796),
    "apple_ipad_13": (2064, 2752),
    "google_phone": (1080, 1920),
}


def hex_to_rgb(value: str) -> tuple[int, int, int]:
    value = value.strip("#")
    return tuple(int(value[index : index + 2], 16) for index in (0, 2, 4))


def font(path: Path, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(path), size=size)


def wrap_text(draw: ImageDraw.ImageDraw, text: str, text_font: ImageFont.FreeTypeFont, max_width: int) -> list[str]:
    words = text.split()
    lines: list[str] = []
    current = ""
    for word in words:
        candidate = word if not current else f"{current} {word}"
        if draw.textlength(candidate, font=text_font) <= max_width:
            current = candidate
        else:
            if current:
                lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def rounded_mask(size: tuple[int, int], radius: int) -> Image.Image:
    mask = Image.new("L", size, 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), radius=radius, fill=255)
    return mask


def draw_soft_grid(draw: ImageDraw.ImageDraw, width: int, height: int, color: tuple[int, int, int]) -> None:
    step = max(80, width // 14)
    overlay = color + (35,)
    for x in range(-height, width + height, step):
        draw.line((x, 0, x + height, height), fill=overlay, width=3)
    for y in range(0, height, step):
        draw.line((0, y, width, y), fill=color + (18,), width=2)


def atlas_tiles(atlas_path: Path, count: int, seed: int) -> list[Image.Image]:
    atlas = Image.open(atlas_path).convert("RGBA")
    rng = random.Random(seed)
    tiles: list[Image.Image] = []
    w, h = atlas.size
    sample = min(w, h, 220)
    for _ in range(count):
        x = rng.randrange(0, max(1, w - sample))
        y = rng.randrange(0, max(1, h - sample))
        tile = atlas.crop((x, y, x + sample, y + sample))
        alpha = tile.getchannel("A")
        if alpha.getbbox() is None:
            tile = atlas.crop((0, 0, sample, sample))
        tiles.append(tile)
    return tiles


def load_showcase_deck(game: GameVisual, locale: str) -> list[dict]:
    payload = json.loads(game.stages.read_text(encoding="utf-8"))
    stages = payload.get("stages", [])
    selected = [
        stage
        for stage in stages
        if int(stage.get("store_showcase_priority", 0)) > 0
    ]
    selected.sort(key=lambda item: int(item.get("store_showcase_priority", 0)))
    if len(selected) < 5:
        fallback = game.shots_tr if locale == "tr" else game.shots_en
        return [
            {
                "stage_id": index,
                "display_name": f"{index:02d}",
                "store_showcase_slot": index,
                "store_showcase_priority": index,
                f"store_showcase_title_{locale}": title,
                f"store_showcase_subtitle_{locale}": subtitle,
                f"store_showcase_stage_badge_{locale}": f"Stage {index}" if locale == "en" else f"Bolum {index}",
                "store_screenshot_role_en": title,
                "store_screenshot_role_tr": title,
                "tutorial_tip_en": subtitle,
                "tutorial_tip_tr": subtitle,
            }
            for index, (title, subtitle) in enumerate(fallback, start=1)
        ]
    return selected[:5]


def localized_stage_value(stage: dict, key: str, locale: str, fallback: str = "") -> str:
    value = str(stage.get(f"{key}_{locale}", ""))
    if value:
        return value
    if locale != "en":
        value = str(stage.get(f"{key}_en", ""))
        if value:
            return value
    return fallback


def paste_shadowed(base: Image.Image, asset: Image.Image, box: tuple[int, int, int, int], radius: int) -> None:
    x1, y1, x2, y2 = box
    size = (x2 - x1, y2 - y1)
    image = asset.resize(size, Image.Resampling.LANCZOS)
    mask = rounded_mask(size, radius)
    shadow = Image.new("RGBA", size, (0, 0, 0, 120))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=max(12, radius // 3)))
    base.alpha_composite(shadow, (x1 + radius // 4, y1 + radius // 3))
    image.putalpha(Image.composite(image.getchannel("A"), mask, mask))
    base.alpha_composite(image, (x1, y1))


def draw_device_frame(base: Image.Image, draw: ImageDraw.ImageDraw, game: GameVisual, target: str, shot_index: int, stage: dict, locale: str) -> None:
    width, height = base.size
    frame_w = int(width * (0.73 if target != "apple_ipad_13" else 0.58))
    frame_h = int(height * (0.48 if target != "apple_ipad_13" else 0.55))
    x = (width - frame_w) // 2
    y = int(height * (0.37 if target != "google_phone" else 0.39))
    radius = max(36, width // 22)
    draw.rounded_rectangle((x - 18, y - 18, x + frame_w + 18, y + frame_h + 18), radius=radius + 18, fill=(0, 0, 0, 165))
    draw.rounded_rectangle((x, y, x + frame_w, y + frame_h), radius=radius, fill=hex_to_rgb(game.secondary) + (255,), outline=hex_to_rgb(game.primary) + (255,), width=max(4, width // 180))

    screen = Image.new("RGBA", (frame_w - 54, frame_h - 54), hex_to_rgb(game.dark) + (255,))
    sd = ImageDraw.Draw(screen, "RGBA")
    sw, sh = screen.size
    sd.rounded_rectangle((18, 18, sw - 18, sh - 18), radius=radius // 2, fill=hex_to_rgb(game.dark) + (255,))
    draw_soft_grid(sd, sw, sh, hex_to_rgb(game.primary))

    stage_id = int(stage.get("stage_id", shot_index))
    showcase_slot = int(stage.get("store_showcase_slot", shot_index))
    tiles = atlas_tiles(game.atlas, 12, seed=stage_id * 77 + showcase_slot * 19 + len(game.slug))
    for idx, tile in enumerate(tiles):
        col = idx % 4
        row = idx // 4
        tw = sw // 5
        tx = int(sw * 0.13 + col * sw * 0.2 + math.sin(idx + shot_index) * 16)
        ty = int(sh * 0.18 + row * sh * 0.22 + math.cos(idx * 1.7) * 18)
        paste_shadowed(screen, tile, (tx, ty, tx + tw, ty + tw), radius=max(18, tw // 5))

    hud_font = font(FONT_BODY, max(28, sw // 26))
    chip_h = max(56, sh // 12)
    sd.rounded_rectangle((36, 36, sw - 36, 36 + chip_h), radius=chip_h // 2, fill=(255, 255, 255, 32), outline=hex_to_rgb(game.primary) + (160,), width=3)
    stage_badge = localized_stage_value(stage, "store_showcase_stage_badge", locale, f"Stage {stage_id}")
    sd.text((62, 43), f"{game.name}  •  {stage_badge}", font=hud_font, fill=(255, 255, 255, 235))
    role = localized_stage_value(stage, "store_screenshot_role", locale, "")
    tip = localized_stage_value(stage, "tutorial_tip", locale, "")
    if role or tip:
        role_font = font(FONT_BODY, max(20, sw // 34))
        chip_y = 36 + chip_h + 18
        sd.rounded_rectangle((42, chip_y, sw - 42, chip_y + chip_h), radius=chip_h // 2, fill=(0, 0, 0, 95), outline=hex_to_rgb(game.accent) + (120,), width=2)
        role_text = role if role else tip
        if tip and role:
            role_text = f"{role}  •  {tip}"
        for line_index, line in enumerate(wrap_text(sd, role_text, role_font, sw - 128)[:2]):
            sd.text((66, chip_y + 10 + line_index * int(role_font.size * 1.05)), line, font=role_font, fill=(255, 255, 255, 218))
    sd.rounded_rectangle((sw // 2 - 110, sh - 92, sw // 2 + 110, sh - 30), radius=31, fill=hex_to_rgb(game.primary) + (235,))
    sd.text((sw // 2 - 72, sh - 82), "PLAY", font=hud_font, fill=hex_to_rgb(game.dark) + (255,))
    base.alpha_composite(screen, (x + 27, y + 27))


def render_shot(game: GameVisual, locale: str, target: str, shot_index: int, title: str, subtitle: str, stage: dict, output: Path) -> None:
    width, height = TARGETS[target]
    primary = hex_to_rgb(game.primary)
    secondary = hex_to_rgb(game.secondary)
    accent = hex_to_rgb(game.accent)
    dark = hex_to_rgb(game.dark)

    image = Image.new("RGBA", (width, height), dark + (255,))
    draw = ImageDraw.Draw(image, "RGBA")
    for y in range(height):
        blend = y / height
        color = tuple(int(dark[i] * (1 - blend) + secondary[i] * blend) for i in range(3))
        draw.line((0, y, width, y), fill=color + (255,))
    draw.ellipse((-width * 0.35, -height * 0.18, width * 0.9, height * 0.38), fill=primary + (54,))
    draw.ellipse((width * 0.35, height * 0.58, width * 1.35, height * 1.08), fill=accent + (45,))
    draw_soft_grid(draw, width, height, primary)

    margin = int(width * 0.075)
    display_font = font(FONT_DISPLAY, max(62, int(width * (0.075 if target != "apple_ipad_13" else 0.055))))
    title_font = font(FONT_DISPLAY, max(54, int(width * (0.06 if target != "apple_ipad_13" else 0.048))))
    body_font = font(FONT_BODY, max(38, int(width * (0.039 if target != "apple_ipad_13" else 0.031))))
    small_font = font(FONT_BODY, max(28, int(width * 0.024)))

    draw.rounded_rectangle(
        (margin, margin, width - margin, margin + int(height * 0.078)),
        radius=44,
        fill=dark + (210,),
        outline=primary + (205,),
        width=4,
    )
    draw.text((margin + 38, margin + 20), "UMUTY", font=small_font, fill=primary + (245,))
    name_width = draw.textlength(game.name, font=small_font)
    draw.text((width - margin - name_width - 38, margin + 20), game.name, font=small_font, fill=primary + (245,))

    title_y = int(height * 0.15)
    max_title_w = width - 2 * margin
    for offset, fill in [((6, 8), (0, 0, 0, 150)), ((0, 0), (255, 255, 255, 255))]:
        y = title_y + offset[1]
        for line in wrap_text(draw, title, title_font, max_title_w):
            draw.text((margin + offset[0], y), line, font=title_font, fill=fill)
            y += int(title_font.size * 1.08)

    sub_y = title_y + int(title_font.size * (1.22 + 0.64 * (len(wrap_text(draw, title, title_font, max_title_w)) - 1)))
    for line in wrap_text(draw, subtitle, body_font, max_title_w):
        draw.text((margin, sub_y), line, font=body_font, fill=(255, 255, 255, 220))
        sub_y += int(body_font.size * 1.18)

    draw_device_frame(image, draw, game, target, shot_index, stage, locale)

    badge_text = "OFFLINE • 360 STAGES" if locale == "en" else "ÇEVRİMDIŞI • 360 BÖLÜM"
    badge_w = int(draw.textlength(badge_text, font=small_font) + 72)
    badge_h = int(small_font.size * 1.8)
    bx = (width - badge_w) // 2
    by = height - margin - badge_h
    draw.rounded_rectangle((bx, by, bx + badge_w, by + badge_h), radius=badge_h // 2, fill=primary + (240,))
    draw.text((bx + 36, by + badge_h * 0.22), badge_text, font=small_font, fill=dark + (255,))

    output.parent.mkdir(parents=True, exist_ok=True)
    image.convert("RGB").save(output, quality=95)


def write_manifest(entries: list[dict]) -> None:
    by_game: dict[str, list[dict]] = {}
    for entry in entries:
        by_game.setdefault(entry["game_slug"], []).append(entry)
    for slug, game_entries in by_game.items():
        manifest = {
            "schema_version": 1,
            "game_slug": slug,
            "source": "scripts/generate_store_screenshots.py",
            "license_status": "internal_original",
            "official_size_references_checked": "2026-05-20",
            "font": {
                "family": "Noto Sans",
                "source": "https://github.com/notofonts/noto-fonts",
                "license": "OFL-1.1",
                "license_file": "store/fonts/OFL.txt",
            },
            "screenshots": game_entries,
            "release_note": "Generated from original in-repo Umuty art, runtime atlas files, and stage-side showcase metadata; final strict release should confirm these against live gameplay captures.",
        }
        path = STORE_ROOT / slug / "screenshots" / "screenshot_manifest.json"
        path.write_text(json.dumps(manifest, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def main() -> int:
    entries: list[dict] = []
    for game in GAMES:
        for locale in ["en", "tr"]:
            copy = load_showcase_deck(game, locale)
            for target, size in TARGETS.items():
                for index, stage in enumerate(copy, start=1):
                    title = localized_stage_value(stage, "store_showcase_title", locale, game.name)
                    subtitle = localized_stage_value(stage, "store_showcase_subtitle", locale, "")
                    relative = Path("store") / game.slug / "screenshots" / locale / target / f"{index:02d}.png"
                    output = ROOT / relative
                    render_shot(game, locale, target, index, title, subtitle, stage, output)
                    entries.append(
                        {
                            "game_slug": game.slug,
                            "locale": locale,
                            "target": target,
                            "index": index,
                            "path": str(relative),
                            "width": size[0],
                            "height": size[1],
                            "title": title,
                            "subtitle": subtitle,
                            "stage_id": int(stage.get("stage_id", index)),
                            "display_name": str(stage.get("display_name", "")),
                            "showcase_slot": int(stage.get("store_showcase_slot", index)),
                            "showcase_priority": int(stage.get("store_showcase_priority", index)),
                            "runtime_stage_source": str(game.stages.relative_to(ROOT)),
                            "license_status": "internal_original",
                        }
                    )
    write_manifest(entries)
    print(f"Generated {len(entries)} store screenshots across {len(GAMES)} games.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
