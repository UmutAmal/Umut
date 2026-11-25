#!/usr/bin/env python3
from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
STORE_ROOT = ROOT / "store"
FONT_BOLD = ROOT / "store/fonts/NotoSans-Bold.ttf"
FONT_REGULAR = ROOT / "store/fonts/NotoSans-Regular.ttf"


@dataclass(frozen=True)
class ListingAssetGame:
    slug: str
    name: str
    icon_source: Path
    atlas_source: Path
    primary: str
    dark: str
    en_line: str
    tr_line: str


GAMES = [
    ListingAssetGame(
        "meme-dash-arena",
        "Meme Dash Arena",
        ROOT / "games/meme-dash-arena/godot/export/icons/ios_app_store_1024.png",
        ROOT / "games/meme-dash-arena/godot/assets/generated/meme_dash_production_atlas_v1.png",
        "#B8FF65",
        "#071810",
        "Run weird rules. Master 360 stages.",
        "Tuhaf kurallarda koş. 360 bölümde ustalaş.",
    ),
    ListingAssetGame(
        "merge-shitpost-market",
        "Merge Meme Market",
        ROOT / "games/merge-shitpost-market/godot/export/icons/ios_app_store_1024.png",
        ROOT / "games/merge-shitpost-market/godot/assets/generated/merge_market_production_atlas_v1.png",
        "#FFC857",
        "#1B1008",
        "Merge absurd items. Complete 360 missions.",
        "Absürt eşyaları birleştir. 360 görevi tamamla.",
    ),
    ListingAssetGame(
        "parkur-fail-simulator",
        "Parkour Fail Simulator",
        ROOT / "games/parkur-fail-simulator/godot/export/icons/ios_app_store_1024.png",
        ROOT / "games/parkur-fail-simulator/godot/assets/generated/parkour_fail_production_atlas_v1.png",
        "#FF5FD2",
        "#13071B",
        "Jump, fail, retry, win.",
        "Zıpla, düş, tekrar dene, kazan.",
    ),
    ListingAssetGame(
        "chaos-street-arena",
        "Chaos Street Arena",
        ROOT / "games/chaos-street-arena/godot/export/icons/ios_app_store_1024.png",
        ROOT / "games/chaos-street-arena/godot/assets/generated/chaos_street_production_atlas_v1.png",
        "#57E3FF",
        "#06141A",
        "Break props. Bonk NPCs. Clear arenas.",
        "Eşyaları kır. NPC’leri patakla. Arenaları temizle.",
    ),
]


def hex_to_rgb(value: str) -> tuple[int, int, int]:
    value = value.strip("#")
    return tuple(int(value[index : index + 2], 16) for index in (0, 2, 4))


def font(path: Path, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(path), size=size)


def draw_wrapped(draw: ImageDraw.ImageDraw, text: str, text_font: ImageFont.FreeTypeFont, xy: tuple[int, int], max_width: int, fill: tuple[int, int, int]) -> int:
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
    x, y = xy
    for line in lines:
        draw.text((x, y), line, font=text_font, fill=fill)
        y += int(text_font.size * 1.16)
    return y


def make_icon_assets(game: ListingAssetGame) -> list[dict]:
    output_dir = STORE_ROOT / game.slug / "icons"
    output_dir.mkdir(parents=True, exist_ok=True)
    source = Image.open(game.icon_source).convert("RGB")
    app_store = output_dir / "app_store_1024.png"
    google = output_dir / "google_play_512.png"
    source.resize((1024, 1024), Image.Resampling.LANCZOS).save(app_store, quality=96)
    source.resize((512, 512), Image.Resampling.LANCZOS).save(google, quality=96)
    return [
        {"type": "app_store_icon", "path": str(app_store.relative_to(ROOT)), "width": 1024, "height": 1024, "license_status": "internal_original"},
        {"type": "google_play_icon", "path": str(google.relative_to(ROOT)), "width": 512, "height": 512, "license_status": "internal_original"},
    ]


def make_feature_graphic(game: ListingAssetGame, locale: str, line: str) -> dict:
    width, height = 1024, 500
    primary = hex_to_rgb(game.primary)
    dark = hex_to_rgb(game.dark)
    output_dir = STORE_ROOT / game.slug / "feature_graphic"
    output_dir.mkdir(parents=True, exist_ok=True)
    image = Image.new("RGB", (width, height), dark)
    draw = ImageDraw.Draw(image, "RGBA")
    for y in range(height):
        blend = y / height
        color = tuple(int(dark[i] * (1 - blend) + primary[i] * 0.42 * blend) for i in range(3))
        draw.line((0, y, width, y), fill=color + (255,))
    draw.ellipse((width - 360, -180, width + 180, 360), fill=primary + (70,))
    draw.rectangle((0, height - 74, width, height), fill=primary + (230,))

    icon = Image.open(game.icon_source).convert("RGBA").resize((220, 220), Image.Resampling.LANCZOS)
    icon_shadow = Image.new("RGBA", icon.size, (0, 0, 0, 150)).filter(ImageFilter.GaussianBlur(18))
    image_rgba = image.convert("RGBA")
    image_rgba.alpha_composite(icon_shadow, (66, 158))
    image_rgba.alpha_composite(icon, (58, 146))
    image = image_rgba.convert("RGB")
    draw = ImageDraw.Draw(image, "RGBA")

    title_font = font(FONT_BOLD, 64)
    line_font = font(FONT_REGULAR, 36)
    badge_font = font(FONT_BOLD, 24)
    draw.text((326, 132), game.name, font=title_font, fill=(255, 255, 255, 255))
    draw_wrapped(draw, line, line_font, (330, 220), 610, (255, 255, 255))
    badge = "OFFLINE • 360 STAGES" if locale == "en" else "ÇEVRİMDIŞI • 360 BÖLÜM"
    draw.text((330, height - 54), badge, font=badge_font, fill=dark + (255,))

    atlas = Image.open(game.atlas_source).convert("RGBA")
    strip = atlas.resize((320, 320), Image.Resampling.LANCZOS).crop((0, 0, 320, 190))
    image_rgba = image.convert("RGBA")
    image_rgba.alpha_composite(strip, (690, 286))
    image = image_rgba.convert("RGB")

    output = output_dir / f"{locale}.png"
    image.save(output, quality=95)
    return {"type": "google_play_feature_graphic", "locale": locale, "path": str(output.relative_to(ROOT)), "width": width, "height": height, "license_status": "internal_original"}


def main() -> int:
    for game in GAMES:
        entries = make_icon_assets(game)
        entries.append(make_feature_graphic(game, "en", game.en_line))
        entries.append(make_feature_graphic(game, "tr", game.tr_line))
        manifest = {
            "schema_version": 1,
            "game_slug": game.slug,
            "source": "scripts/generate_store_listing_assets.py",
            "license_status": "internal_original",
            "assets": entries,
            "font": {
                "family": "Noto Sans",
                "license": "OFL-1.1",
                "license_file": "store/fonts/OFL.txt",
            },
        }
        path = STORE_ROOT / game.slug / "listing_asset_manifest.json"
        path.write_text(json.dumps(manifest, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")
    print(f"Generated store listing icons and feature graphics for {len(GAMES)} games.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
