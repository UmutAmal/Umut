#!/usr/bin/env python3
from __future__ import annotations

import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent

GAMES = {
    "meme-dash-arena": {
        "game_id": "meme_dash_arena",
        "atlas_id": "meme_dash_production_atlas_v1",
        "size": (12, 12, 96),
        "groups": [
            ("RUN", 12, "#57E3FF", "#10141F"),
            ("OBS", 36, "#FFC857", "#10141F"),
            ("MUT", 30, "#FF5FD2", "#10141F"),
            ("COS", 66, "#B8FF65", "#10141F"),
        ],
    },
    "merge-shitpost-market": {
        "game_id": "merge_meme_market",
        "atlas_id": "merge_market_production_atlas_v1",
        "size": (15, 12, 72),
        "groups": [
            ("ITM", 180, "#FF8F57", "#10141F"),
        ],
    },
    "parkur-fail-simulator": {
        "game_id": "parkour_fail_simulator",
        "atlas_id": "parkour_fail_production_atlas_v1",
        "size": (14, 14, 80),
        "groups": [
            ("PLY", 16, "#57E3FF", "#10141F"),
            ("OBS", 70, "#FFC857", "#10141F"),
            ("CST", 40, "#FF5FD2", "#10141F"),
            ("FAIL", 70, "#B8FF65", "#10141F"),
        ],
    },
    "chaos-street-arena": {
        "game_id": "chaos_street_arena",
        "atlas_id": "chaos_street_production_atlas_v1",
        "size": (18, 12, 72),
        "groups": [
            ("PRP", 120, "#FFC857", "#10141F"),
            ("NPC", 24, "#57E3FF", "#10141F"),
            ("BOS", 36, "#FF5FD2", "#10141F"),
            ("FX", 36, "#B8FF65", "#10141F"),
        ],
    },
}


def load_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=True) + "\n", encoding="utf-8")


def hex_to_rgb(value: str) -> tuple[int, int, int]:
    value = value.lstrip("#")
    return tuple(int(value[index : index + 2], 16) for index in (0, 2, 4))


def blend(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def star_points(cx: int, cy: int, outer: int, inner: int, count: int = 5, rotation: float = -math.pi / 2.0) -> list[tuple[float, float]]:
    points: list[tuple[float, float]] = []
    for point in range(count * 2):
        radius = outer if point % 2 == 0 else inner
        angle = rotation + math.tau * point / float(count * 2)
        points.append((cx + math.cos(angle) * radius, cy + math.sin(angle) * radius))
    return points


def draw_cell(draw: ImageDraw.ImageDraw, rect: tuple[int, int, int, int], label: str, index: int, fill_hex: str, ink_hex: str, font: ImageFont.ImageFont) -> None:
    x0, y0, x1, y1 = rect
    fill = hex_to_rgb(fill_hex)
    ink = hex_to_rgb(ink_hex)
    warm = blend(fill, (255, 255, 255), 0.38)
    hot = blend(fill, (255, 240, 160), 0.34)
    dark = blend(fill, ink, 0.44)
    pad = max(5, int((x1 - x0) * 0.08))
    width = x1 - x0
    height = y1 - y0
    cx = (x0 + x1) // 2
    cy = (y0 + y1) // 2
    radius = max(8, int(width * 0.22))
    phase = index % 10

    draw.rounded_rectangle((x0 + pad + 4, y0 + pad + 6, x1 - pad + 4, y1 - pad + 6), radius=14, fill=(0, 0, 0, 72))
    draw.rounded_rectangle((x0 + pad, y0 + pad, x1 - pad, y1 - pad), radius=15, fill=dark + (255,), outline=ink + (255,), width=3)
    draw.rounded_rectangle((x0 + pad + 3, y0 + pad + 3, x1 - pad - 3, y1 - pad - 3), radius=12, fill=fill + (238,))

    for stripe in range(4):
        sx = x0 + pad + stripe * max(8, width // 5) - width // 5
        draw.polygon(
            [
                (sx, y0 + pad),
                (sx + width // 8, y0 + pad),
                (sx + width // 3, y1 - pad),
                (sx + width // 5, y1 - pad),
            ],
            fill=warm + (28,),
        )
    draw.ellipse((x0 + pad + 5, y0 + pad + 5, x0 + pad + 18, y0 + pad + 18), fill=(255, 255, 255, 90))

    if label in {"RUN", "PLY"}:
        lean = (phase - 4) * max(1, width // 80)
        draw.ellipse((cx - radius // 2 + lean, cy - radius - 4, cx + radius // 2 + lean, cy - 4), fill=warm + (255,), outline=ink + (255,), width=3)
        draw.rounded_rectangle((cx - radius + lean, cy - 4, cx + radius + lean, cy + radius + 12), radius=8, fill=hot + (255,), outline=ink + (255,), width=3)
        draw.rectangle((cx - radius // 2, cy + 4, cx + radius // 2, cy + 10), fill=ink + (190,))
        draw.line((cx - radius + lean, cy + radius + 6, cx - radius - 12, cy + radius + 18 + phase), fill=ink + (235,), width=4)
        draw.line((cx + radius + lean, cy + radius + 6, cx + radius + 14, cy + radius + 22 - phase), fill=ink + (235,), width=4)
        if phase % 3 == 0:
            draw.arc((cx - radius + 4, cy - radius - 12, cx + radius + 18, cy + radius // 2), 210, 330, fill=ink + (210,), width=4)
        elif phase % 3 == 1:
            draw.polygon(star_points(cx + radius, cy - radius // 2, max(5, radius // 4), max(2, radius // 8), 5), fill=(255, 255, 255, 140))
        else:
            draw.rectangle((cx - radius // 2, cy - radius // 2, cx + radius // 2, cy - radius // 2 + 5), fill=(255, 255, 255, 120))
        for trail in range(3):
            draw.line((x0 + pad + 7, cy + trail * 7 + phase % 3, x0 + pad + 22, cy + trail * 7 - 6), fill=warm + (120,), width=3)
    elif label == "OBS":
        if phase in {0, 4, 8}:
            draw.polygon([(cx, y0 + pad + 13), (x1 - pad - 8, y1 - pad - 8), (x0 + pad + 8, y1 - pad - 8)], fill=hot + (255,), outline=ink + (255,))
            draw.rectangle((cx - radius, cy + radius // 2, cx + radius, cy + radius // 2 + 5), fill=(255, 255, 255, 105))
        elif phase in {1, 5, 9}:
            draw.rounded_rectangle((cx - radius - 10, cy - radius, cx + radius + 10, cy + radius), radius=8, fill=hot + (255,), outline=ink + (255,), width=3)
            draw.line((cx - radius - 4, cy, cx + radius + 4, cy), fill=ink + (180,), width=4)
            draw.line((cx - radius + 8, cy - radius, cx - radius + 8, cy + radius), fill=(255, 255, 255, 105), width=4)
        else:
            draw.arc((cx - radius - 10, cy - radius - 8, cx + radius + 10, cy + radius + 24), 200, 340, fill=ink + (255,), width=6)
            draw.rectangle((cx - radius - 12, cy + 8, cx + radius + 12, cy + 18), fill=hot + (255,), outline=ink + (255,), width=3)
    elif label == "MUT":
        draw.rounded_rectangle((cx - radius - 9, cy - radius - 13, cx + radius + 9, cy + radius + 13), radius=10, fill=hot + (255,), outline=ink + (255,), width=3)
        if phase % 3 == 0:
            draw.line((cx, cy - radius // 2, cx - 8, cy + 2, cx + 4, cy + 2, cx - 4, cy + radius), fill=ink + (255,), width=5)
        elif phase % 3 == 1:
            draw.arc((cx - radius // 2, cy - radius // 2, cx + radius // 2, cy + radius // 2), 30, 310, fill=ink + (255,), width=5)
            draw.polygon([(cx + radius // 2, cy - 5), (cx + radius // 2 + 9, cy - 1), (cx + radius // 2, cy + 6)], fill=ink + (255,))
        else:
            draw.ellipse((cx - radius // 2, cy - radius // 2, cx + radius // 2, cy + radius // 2), outline=ink + (255,), width=5)
            draw.rectangle((cx - radius // 3, cy + 2, cx + radius // 3, cy + 7), fill=ink + (255,))
    elif label in {"COS", "CST"}:
        draw.rounded_rectangle((cx - radius - 8, cy - radius, cx + radius + 8, cy + radius + 18), radius=13, fill=hot + (255,), outline=ink + (255,), width=3)
        draw.ellipse((cx - radius // 2, cy - radius - 6, cx + radius // 2, cy + radius // 2), fill=warm + (255,), outline=ink + (255,), width=3)
        if phase % 4 == 0:
            draw.polygon(star_points(cx + radius // 2, cy + radius // 2, max(6, radius // 3), max(3, radius // 7), 5), fill=(255, 255, 255, 150))
        elif phase % 4 == 1:
            draw.rectangle((cx - radius // 2, cy + radius // 3, cx + radius // 2, cy + radius // 3 + 5), fill=ink + (180,))
        elif phase % 4 == 2:
            draw.arc((cx - radius, cy - radius // 2, cx + radius, cy + radius), 20, 160, fill=(255, 255, 255, 155), width=4)
        else:
            draw.ellipse((cx + radius // 3, cy + radius // 4, cx + radius, cy + radius), fill=(255, 255, 255, 128), outline=ink + (140,), width=2)
    elif label == "ITM":
        if phase == 0:
            draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=hot + (255,), outline=ink + (255,), width=3)
            draw.rectangle((cx - radius // 2, cy + radius // 3, cx + radius // 2, cy + radius // 2), fill=ink + (210,))
        elif phase == 1:
            draw.rounded_rectangle((cx - radius, cy - radius - 7, cx + radius, cy + radius + 7), radius=8, fill=warm + (255,), outline=ink + (255,), width=3)
            draw.ellipse((cx - radius // 5, cy + radius // 2, cx + radius // 5, cy + radius // 2 + 5), fill=ink + (230,))
        elif phase == 2:
            draw.polygon(star_points(cx, cy, radius + 4, radius // 2, 6), fill=hot + (255,))
            draw.line(star_points(cx, cy, radius + 4, radius // 2, 6) + [star_points(cx, cy, radius + 4, radius // 2, 6)[0]], fill=ink + (255,), width=3)
        elif phase == 3:
            draw.rounded_rectangle((cx - radius - 8, cy - radius // 2, cx + radius + 8, cy + radius), radius=6, fill=hot + (255,), outline=ink + (255,), width=3)
            draw.arc((cx + radius // 2, cy - radius // 2, cx + radius + 18, cy + radius // 2), -90, 90, fill=ink + (255,), width=4)
        elif phase == 4:
            draw.polygon([(cx, cy - radius), (cx + radius, cy), (cx + radius // 2, cy + radius), (cx - radius // 2, cy + radius), (cx - radius, cy)], fill=warm + (255,))
            draw.line([(cx, cy - radius), (cx + radius, cy), (cx + radius // 2, cy + radius), (cx - radius // 2, cy + radius), (cx - radius, cy), (cx, cy - radius)], fill=ink + (255,), width=3)
        elif phase == 5:
            draw.rectangle((cx - radius, cy - radius // 2, cx + radius, cy + radius), fill=hot + (255,), outline=ink + (255,), width=3)
            draw.line((cx, cy - radius // 2, cx, cy + radius), fill=(255, 255, 255, 120), width=4)
            draw.line((cx - radius, cy, cx + radius, cy), fill=ink + (150,), width=3)
        elif phase == 6:
            draw.rounded_rectangle((cx - radius // 2, cy - radius, cx + radius // 2, cy + radius), radius=5, fill=warm + (255,), outline=ink + (255,), width=3)
            draw.rectangle((cx - radius // 2 - 4, cy - radius - 4, cx + radius // 2 + 4, cy - radius + 3), fill=hot + (255,), outline=ink + (255,), width=2)
        elif phase == 7:
            draw.rectangle((cx - radius, cy - radius // 2, cx + radius, cy + radius // 3), fill=hot + (255,), outline=ink + (255,), width=3)
            draw.line((cx - radius, cy + radius // 3, cx - radius // 2, cy + radius), fill=ink + (220,), width=4)
            draw.line((cx + radius, cy + radius // 3, cx + radius // 2, cy + radius), fill=ink + (220,), width=4)
        elif phase == 8:
            for stack in range(3):
                offset = stack * 6
                draw.ellipse((cx - radius + offset, cy - radius // 2 - offset, cx + radius + offset, cy + radius // 2 - offset), fill=hot + (255,), outline=ink + (255,), width=2)
        else:
            draw.ellipse((cx - radius, cy - radius, cx + radius, cy + radius), fill=warm + (255,), outline=ink + (255,), width=3)
            draw.ellipse((cx - radius // 2, cy - radius // 4, cx - radius // 4, cy), fill=ink + (255,))
            draw.ellipse((cx + radius // 4, cy - radius // 4, cx + radius // 2, cy), fill=ink + (255,))
            draw.arc((cx - radius // 2, cy, cx + radius // 2, cy + radius // 2), 20, 160, fill=ink + (255,), width=3)
    elif label == "PRP":
        if phase in {0, 5}:
            draw.rectangle((cx - radius - 8, cy - radius, cx + radius + 8, cy + radius + 6), fill=hot + (255,), outline=ink + (255,), width=3)
            draw.line((cx - radius - 8, cy - radius, cx + radius + 8, cy + radius + 6), fill=ink + (190,), width=3)
            draw.line((cx + radius + 8, cy - radius, cx - radius - 8, cy + radius + 6), fill=ink + (150,), width=3)
        elif phase in {1, 6}:
            draw.rounded_rectangle((cx - radius, cy - radius - 6, cx + radius, cy + radius + 12), radius=12, fill=hot + (255,), outline=ink + (255,), width=3)
            draw.rectangle((cx - radius + 5, cy - radius // 2, cx + radius - 5, cy - radius // 2 + 5), fill=ink + (160,))
            draw.rectangle((cx - radius + 5, cy + radius // 2, cx + radius - 5, cy + radius // 2 + 5), fill=ink + (160,))
        elif phase in {2, 7}:
            draw.rectangle((cx - radius - 12, cy - radius // 2, cx + radius + 12, cy + radius // 2), fill=hot + (255,), outline=ink + (255,), width=3)
            draw.rectangle((cx - radius, cy + radius // 2, cx - radius + 7, cy + radius + 14), fill=dark + (255,))
            draw.rectangle((cx + radius - 7, cy + radius // 2, cx + radius, cy + radius + 14), fill=dark + (255,))
        elif phase in {3, 8}:
            draw.rectangle((cx - radius, cy - radius, cx + radius, cy + radius), fill=ink + (255,))
            draw.rectangle((cx - radius + 5, cy - radius + 5, cx + radius - 5, cy + radius - 5), fill=warm + (255,))
            draw.rectangle((cx - radius + 11, cy - radius + 11, cx + radius - 11, cy + radius - 11), fill=fill + (210,))
        else:
            draw.polygon([(cx, cy - radius), (cx + radius, cy + radius), (cx - radius, cy + radius)], fill=hot + (255,), outline=ink + (255,))
            draw.rectangle((cx - radius - 3, cy + radius - 5, cx + radius + 3, cy + radius + 2), fill=ink + (185,))
    elif label == "NPC":
        draw.ellipse((cx - radius // 2, cy - radius - 6, cx + radius // 2, cy - 6), fill=warm + (255,), outline=ink + (255,), width=3)
        draw.rounded_rectangle((cx - radius, cy - 4, cx + radius, cy + radius + 16), radius=10, fill=hot + (255,), outline=ink + (255,), width=3)
        draw.line((cx - radius, cy + 6, cx - radius - 12, cy - 8 + phase), fill=ink + (230,), width=4)
        draw.line((cx + radius, cy + 6, cx + radius + 12, cy - 2 - phase), fill=ink + (230,), width=4)
        draw.ellipse((cx - 4, cy - radius // 2, cx, cy - radius // 2 + 4), fill=ink + (255,))
        draw.ellipse((cx + 5, cy - radius // 2, cx + 9, cy - radius // 2 + 4), fill=ink + (255,))
    elif label == "BOS":
        draw.polygon(star_points(cx, cy, radius + 12, radius // 2, 7), fill=hot + (255,))
        draw.line(star_points(cx, cy, radius + 12, radius // 2, 7) + [star_points(cx, cy, radius + 12, radius // 2, 7)[0]], fill=ink + (255,), width=3)
        draw.rectangle((cx - radius, cy + radius // 2, cx + radius, cy + radius // 2 + 6), fill=ink + (210,))
        draw.ellipse((cx - radius // 2, cy - radius // 3, cx - radius // 6, cy), fill=ink + (240,))
        draw.ellipse((cx + radius // 6, cy - radius // 3, cx + radius // 2, cy), fill=ink + (240,))
    else:
        draw.polygon(star_points(cx, cy, radius + 11, radius // 2, 8), fill=hot + (255,))
        draw.line(star_points(cx, cy, radius + 11, radius // 2, 8) + [star_points(cx, cy, radius + 11, radius // 2, 8)[0]], fill=ink + (255,), width=3)
        for bubble in range(3):
            bx = cx - radius + bubble * radius
            draw.ellipse((bx, cy + radius // 2, bx + radius // 2, cy + radius), fill=(255, 255, 255, 110))

    draw.rounded_rectangle((x0 + pad, y0 + pad, x1 - pad, y1 - pad), radius=15, outline=ink + (255,), width=3)


def atlas_cells(config: dict) -> list[dict]:
    cells: list[dict] = []
    for prefix, count, fill, ink in config["groups"]:
        for index in range(1, count + 1):
            cells.append(
                {
                    "id": f"{prefix.lower()}_{index:03d}",
                    "label": prefix,
                    "index": index,
                    "fill": fill,
                    "ink": ink,
                }
            )
    max_cells = config["size"][0] * config["size"][1]
    return cells[:max_cells]


def render_atlas(slug: str, config: dict) -> tuple[Path, Path]:
    cols, rows, cell_size = config["size"]
    width = cols * cell_size
    height = rows * cell_size
    atlas = Image.new("RGBA", (width, height), (13, 17, 24, 255))
    draw = ImageDraw.Draw(atlas, "RGBA")
    font = ImageFont.load_default()

    for y in range(height):
        t = y / max(1, height - 1)
        color = blend((14, 18, 28), (32, 24, 44), t)
        draw.line((0, y, width, y), fill=color + (255,))

    cells = atlas_cells(config)
    for slot, cell in enumerate(cells):
        col = slot % cols
        row = slot // cols
        x0 = col * cell_size
        y0 = row * cell_size
        draw_cell(
            draw,
            (x0, y0, x0 + cell_size, y0 + cell_size),
            cell["label"],
            cell["index"],
            cell["fill"],
            cell["ink"],
            font,
        )

    game_root = ROOT / "games" / slug / "godot"
    source_path = game_root / "data" / "atlas_sources" / f"{config['atlas_id']}.json"
    export_path = game_root / "assets" / "generated" / f"{config['atlas_id']}.png"
    source_payload = {
        "schema_version": 1,
        "atlas_id": config["atlas_id"],
        "generator": "scripts/generate_production_atlases.py",
        "license_status": "internal_original",
        "cell_size": cell_size,
        "columns": cols,
        "rows": rows,
        "cells": cells,
    }
    write_json(source_path, source_payload)
    export_path.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(export_path)
    return source_path, export_path


def upsert_asset_manifest(slug: str, config: dict, source_path: Path, export_path: Path) -> None:
    manifest_path = ROOT / "games" / slug / "godot" / "data" / "asset_manifest.json"
    manifest = load_json(manifest_path)
    entries = [entry for entry in manifest.get("assets", []) if entry.get("asset_id") != config["atlas_id"]]
    entries.append(
        {
            "asset_id": config["atlas_id"],
            "source_path": str(source_path.relative_to(ROOT)),
            "export_target": str(export_path.relative_to(ROOT)),
            "license_status": "internal_original",
            "usage": "production_sprite_atlas_seed",
        }
    )
    manifest["assets"] = entries
    write_json(manifest_path, manifest)


def mark_catalog_seeded(slug: str, config: dict) -> None:
    catalog_path = ROOT / "games" / slug / "godot" / "data" / "content_catalog.json"
    catalog = load_json(catalog_path)
    for entries in catalog.get("catalogs", {}).values():
        if not isinstance(entries, list):
            continue
        for entry in entries:
            if isinstance(entry, dict):
                entry["status"] = "atlas_seeded"
                entry["atlas_id"] = config["atlas_id"]
    write_json(catalog_path, catalog)


def main() -> None:
    for slug, config in GAMES.items():
        source_path, export_path = render_atlas(slug, config)
        upsert_asset_manifest(slug, config, source_path, export_path)
        mark_catalog_seeded(slug, config)
        print(f"Generated {export_path}")


if __name__ == "__main__":
    main()
