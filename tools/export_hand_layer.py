#!/usr/bin/env python3
"""Export the approved SD-11 MB-19 hand layer into the game art (art/equipment/body/chuan/hand/).

The source is the gate B draft that the user approved on 2026-12-11 (muzzles raised 30°):
captures/2026-12-11/mb19-tay-de/v2/b/ with than-tay.json and sprite/. That draft carries grey arm
layers plus a cloth mask; Godot dyed them at load. Here every arm layer is dyed once per body with
the cloth colours of that body's holding sheet, cropped to its visible pixels and written with its
rectangle in battle units (right-facing, feet at the origin, y down), so the game only draws.

Bodies:
  0 pilot  armless torso from the draft (body_hold.png with the joined arm cut away)
  3 ninja  the same cut applied to body_ninja_hold.png, shoulder patch painted in ninja cloth

Output:
  hand/hand_layer.json         frames (rects, grip, fingers), strips and timings, effects, bodies
  hand/<body>/<frame>-<layer>.png   layers gan (near arm), xa (far arm), ngon (fingers over the grip)
  hand/<body>/torso.png        armless holding torso
  hand/fx/<effect>.png         throw swing, muzzle flash (normal, Pow), Pow halo at the fist

Usage:
  tools/export_hand_layer.py [--source captures/2026-12-11/mb19-tay-de/v2/b]
"""
import argparse
import io
import json
from pathlib import Path

import cairo
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
BODY = ROOT / "art/equipment/body/chuan"
OUT = BODY / "hand"
DEFAULT_SOURCE = ROOT / "captures/2026-12-11/mb19-tay-de/v2/b"
# Points of the holding sheet sampled for base, shade and edge cloth (same as the draft).
CLOTH_SAMPLES = [(247, 124), (265, 132), (210, 99)]
BODIES = {0: ("pilot", "body_hold.png"), 3: ("ninja", "body_ninja_hold.png")}
# Ninja cloth: base and edge at the pilot points; the pilot shade point is nearly the base on this
# sheet, so the shade comes from the darker side of the sleeve.
NINJA_SAMPLES = [(247, 124), (118, 150), (210, 99)]
TORSO_RECT = [-21.020568, -15.775836, 30.539828259459757, 16.281775909410776]
CONTOUR = ((204, 49), (240, 37, 275, 43, 296, 64), (313, 81, 308, 111, 296, 132),
           (280, 157, 249, 167, 211, 168))


def hex_of(rgb):
    return "#%02x%02x%02x" % tuple(rgb[:3])


def rgb(value):
    return tuple(bytes.fromhex(value.lstrip("#")))


def palette(sheet, points):
    image = Image.open(BODY / sheet).convert("RGBA")
    return [hex_of(image.getpixel(point)) for point in points]


def dye(gray, mask, cloth):
    """Same mapping as the gate B capture (_colorize): grey index → edge, shade, base."""
    base, shade, edge = (tuple(c / 255 for c in rgb(value)) for value in cloth)
    out = gray.copy()
    px, mx, ox = gray.load(), mask.load(), out.load()
    for y in range(gray.height):
        for x in range(gray.width):
            r, g, b, a = px[x, y]
            if a == 0 or mx[x, y][3] < a * 0.7:
                continue
            if r >= 140:
                t = min(max((r - 140) / 70, 0), 1)
                c = [s + (bb - s) * t for s, bb in zip(shade, base)]
            else:
                t = min(max((r - 56) / 84, 0), 1)
                c = [e + (s - e) * t for e, s in zip(edge, shade)]
            ox[x, y] = (*(round(v * 255) for v in c), a)
    return out


def crop(image, rect):
    """Crops to the visible pixels and returns (image, rect in battle units)."""
    box = image.getbbox()
    if box is None:
        return None, None
    unit = rect[2] / image.width
    part = image.crop(box)
    return part, [round(rect[0] + box[0] * unit, 5), round(rect[1] + box[1] * unit, 5),
                  round(part.width * unit, 5), round(part.height * unit, 5)]


def ninja_torso(cloth):
    """The draft's torso cut (dung-v2.py torso) on the ninja sheet."""
    source = Image.open(BODY / "body_ninja_hold.png").convert("RGBA").crop((0, 0, 332, 177))
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, *source.size)
    ctx = cairo.Context(surface)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    base, shade, edge = cloth

    def fill(value):
        ctx.set_source_rgb(*(c / 255 for c in rgb(value)))

    def trace(points, close):
        ctx.new_path()
        ctx.move_to(*points[0])
        for value in points[1:]:
            ctx.curve_to(*value) if len(value) == 6 else ctx.line_to(*value)
        if close:
            ctx.close_path()

    trace(CONTOUR + ((196, 164), (198, 54)), True)
    fill(shade)
    ctx.fill()
    trace(((201, 54), (244, 43, 270, 47, 288, 63), (301, 77, 298, 98, 284, 118),
           (272, 136, 243, 147, 201, 151)), True)
    fill(base)
    ctx.fill()
    trace(CONTOUR, False)
    fill(edge)
    ctx.set_line_width(5.5)
    ctx.stroke()
    data = io.BytesIO()
    surface.write_to_png(data)
    data.seek(0)
    patch = Image.open(data).convert("RGBA")
    blend = Image.new("L", source.size)
    blend.putdata([round(255 * max(0, min(1, (x - 197) / 15)))
                   for y in range(source.height) for x in range(source.width)])
    return Image.composite(patch, source, blend)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    args = parser.parse_args()
    src = args.source.resolve()
    data = json.loads((src / "than-tay.json").read_text())
    OUT.mkdir(exist_ok=True)
    (OUT / "fx").mkdir(exist_ok=True)
    cloths = {0: data["palette"]["cloth"], 3: palette("body_ninja_hold.png", NINJA_SAMPLES)}
    frames = {}
    for body, (name, _sheet) in BODIES.items():
        folder = OUT / name
        folder.mkdir(exist_ok=True)
        torso = Image.open(src / data["body"]["file"]).convert("RGBA") if body == 0 \
            else ninja_torso(cloths[body])
        torso.save(folder / "torso.png")
        for frame, arm in data["arms"].items():
            entry = frames.setdefault(frame, {"near_fist": arm["near_fist"], "fingers": arm["fingers"],
                                              "layers": {}})
            for layer in ("gan", "xa", "ngon"):
                record = arm["layers"].get(layer)
                if record is None:
                    continue
                gray = Image.open(src / record["file"]).convert("RGBA")
                if "cloth_mask" in record:
                    gray = dye(gray, Image.open(src / record["cloth_mask"]).convert("RGBA"), cloths[body])
                part, rect = crop(gray, record["rect"])
                if part is None:
                    continue
                part.save(folder / f"{frame}-{layer}.png")
                entry["layers"][layer] = rect
    effects = {}
    for key, record in data["effects"].items():
        part, rect = crop(Image.open(src / record["file"]).convert("RGBA"), record["rect"])
        part.save(OUT / "fx" / f"{key}.png")
        effects[key] = rect
    contract = {
        "source": "captures/2026-12-11/mb19-tay-de/v2/b (gate B approved 2026-12-11, muzzles raised 30°)",
        "bodies": {str(body): name for body, (name, _sheet) in BODIES.items()},
        "cloth": {str(body): cloth for body, cloth in cloths.items()},
        "torso_rect": TORSO_RECT,
        "throw_release": data["throw_release"],
        "frames": frames,
        "effects": effects,
        "strips": {action: [{key: pose[key] for key in ("id", "ms", "grip", "travel", "swivel", "effect",
                                                        "effect_offset")} for pose in poses]
                   for action, poses in data["frames"].items()},
    }
    (OUT / "hand_layer.json").write_text(json.dumps(contract, ensure_ascii=False, indent=1) + "\n")
    print("Đã xuất", sum(len(f["layers"]) for f in frames.values()) * len(BODIES), "lớp tay,",
          len(effects), "hiệu ứng vào", OUT.relative_to(ROOT))
    print("Vải:", json.dumps(contract["cloth"]))


if __name__ == "__main__":
    main()
