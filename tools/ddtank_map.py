#!/usr/bin/env python3
"""Convert a DDTank41 collision map (fore.map / dead.map) into a preview PNG and Rect2 terrain.

Research tool for SD-09 (terrain from Gunny-like maps). It reads only the solid/empty shape,
never map art.

DDTank41 format (Game.Logic/Phy/Maps/Tile.cs, commit 7fcb552): int32 width, int32 height
(little-endian), then height rows of width/8+1 bytes, 1 bit per pixel, most significant bit
first, 1 = solid.

By default the map is scaled to the field width (1440) and anchored to the field bottom (810),
like the existing maps whose floor sits at the bottom; rows above the field are cropped and
reported. --scale 1 keeps the DDTank41 size instead (its fighter is 30 px wide, ours 28 px), and
the field takes the map size. Terrain is built as 4 px columns (the crater cut width in MatchRules), one Rect2 per
vertical solid run; neighbouring columns with the same run are merged into one wider Rect2.

Usage:
  tools/ddtank_map.py <ddtank-map-dir> <out-dir> [--id NAME] [--scale fit|NUMBER]

Writes <id>-mask.png (source size: white fore, red dead), <id>-field.png (1440x810 with the
Rect2 outlines) and <id>-terrain.json ({"fore": [[x, y, w, h], ...], "dead": [...], ...}).
"""

import argparse
import json
import re
import struct
from pathlib import Path

from PIL import Image, ImageDraw

FIELD_W = 1440
FIELD_H = 810
COLUMN = 4


def read_tile(path: Path) -> tuple[int, int, bytes]:
    data = path.read_bytes()
    width, height = struct.unpack_from("<ii", data, 0)
    row = width // 8 + 1
    body = data[8:]
    if len(body) != row * height:
        raise ValueError(f"{path}: expected {row * height} bytes after header, got {len(body)}")
    return width, height, body


def tile_image(width: int, height: int, body: bytes) -> Image.Image:
    """1-bit image of the tile: 255 = solid."""
    row = width // 8 + 1
    packed = b"".join(body[y * row:y * row + (width + 7) // 8] for y in range(height))
    return Image.frombytes("1", (width, height), packed).convert("L")


def field_rects(mask: Image.Image, scale: float, offset_y: float, field: tuple[int, int]) -> list[list[float]]:
    """Rect2 list [x, y, w, h] in field coordinates from a solid mask (255 = solid)."""
    field_w, field_h = field
    width, height = mask.size
    scaled = mask.resize((max(1, round(width * scale)), max(1, round(height * scale))), Image.NEAREST)
    placed = Image.new("L", (field_w, field_h), 0)
    placed.paste(scaled, (0, round(offset_y)))
    rects = []
    open_runs: dict[tuple[int, int], list[float]] = {}
    for left in range(0, field_w, COLUMN):
        x = min(field_w - 1, left + COLUMN // 2)
        column = placed.crop((x, 0, x + 1, field_h)).tobytes()
        next_open = {}
        for match in re.finditer(rb"[^\x00]+", column):
            run = (match.start(), match.end())
            rect = open_runs.get(run)
            if rect is not None:
                rect[2] += COLUMN
            else:
                rect = [float(left), float(run[0]), float(min(COLUMN, field_w - left)), float(run[1] - run[0])]
                rects.append(rect)
            next_open[run] = rect
        open_runs = next_open
    return rects


def cropped_share(mask: Image.Image, scale: float, offset_y: float) -> float:
    """Share of solid source pixels that land above the field top."""
    cut_rows = max(0, int(-offset_y / scale))
    if cut_rows == 0:
        return 0.0
    total = mask.histogram()[255]
    lost = mask.crop((0, 0, mask.size[0], cut_rows)).histogram()[255]
    return lost / total if total else 0.0


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("map_dir", type=Path, help="DDTank41 map/<ID> folder with fore.map and/or dead.map")
    parser.add_argument("out_dir", type=Path)
    parser.add_argument("--id", help="output name prefix (default: folder name)")
    parser.add_argument("--scale", default="fit",
                        help='"fit" (default): shrink to the 1440x810 field, bottom anchored; '
                             "a number: keep that scale and size the field to the map (1 = DDTank41 size)")
    args = parser.parse_args()
    name = args.id or args.map_dir.name
    args.out_dir.mkdir(parents=True, exist_ok=True)

    layers = {}
    for layer in ("fore", "dead"):
        path = args.map_dir / f"{layer}.map"
        if path.exists():
            layers[layer] = tile_image(*read_tile(path))
    if not layers:
        raise SystemExit(f"no fore.map or dead.map in {args.map_dir}")
    size = next(iter(layers.values())).size
    for layer, image in layers.items():
        if image.size != size:
            raise SystemExit(f"{layer}.map is {image.size}, expected {size}")

    preview = Image.new("RGB", size, (20, 24, 32))
    if "dead" in layers:
        preview.paste((200, 60, 60), mask=layers["dead"])
    if "fore" in layers:
        preview.paste((235, 235, 235), mask=layers["fore"])
    preview.save(args.out_dir / f"{name}-mask.png")

    if args.scale == "fit":
        scale = FIELD_W / size[0]
        field_size = (FIELD_W, FIELD_H)
        offset_y = FIELD_H - size[1] * scale
    else:
        scale = float(args.scale)
        field_size = (round(size[0] * scale), round(size[1] * scale))
        offset_y = 0.0
    result = {"source": str(args.map_dir), "source_size": list(size), "field_size": list(field_size),
              "scale": scale, "offset_y": offset_y}
    field = Image.new("RGB", field_size, (20, 24, 32))
    draw = ImageDraw.Draw(field)
    colours = {"dead": (200, 60, 60), "fore": (235, 235, 235)}
    for layer, image in layers.items():
        if layer == "dead" and "fore" in layers:
            # Keep dead only where fore is empty, so each pixel belongs to one layer.
            image = Image.composite(Image.new("L", size, 0), image, layers["fore"])
        rects = field_rects(image, scale, offset_y, field_size)
        result[layer] = rects
        result[f"{layer}_count"] = len(rects)
        result[f"{layer}_cropped_share"] = round(cropped_share(image, scale, offset_y), 4)
        for x, y, w, h in rects:
            draw.rectangle((x, y, x + w - 1, y + h - 1), fill=tuple(c // 2 for c in colours[layer]),
                           outline=colours[layer])
    field.save(args.out_dir / f"{name}-field.png")
    (args.out_dir / f"{name}-terrain.json").write_text(json.dumps(result))
    summary = {k: v for k, v in result.items() if k not in ("fore", "dead")}
    print(json.dumps(summary, ensure_ascii=False))


if __name__ == "__main__":
    main()
