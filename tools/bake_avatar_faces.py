#!/usr/bin/env python3
"""Bake expression variants of the base chibi head into art/equipment/faces.png.

The source head lives in art/equipment/base.png (catalog art "base_head"). Each variant
paints the eyes over with the head's skin colour and draws new eyes with the same ink.
Columns, left to right: hurt, ko, happy, tired. Run from the repository root:

    python3 tools/bake_avatar_faces.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "art/equipment/base.png"
OUTPUT = ROOT / "art/equipment/faces.png"
HEAD = (308, 139, 510, 452)  # base_head region: x, y, w, h
GAP = 40
SUPER = 4
SKIN = (252, 189, 136, 254)
INK = (36, 26, 26, 255)
STROKE = 15
# Eye boxes in base.png coordinates (left eye is the larger, nearer one).
LEFT_EYE = (636, 342, 699, 459)
RIGHT_EYE = (749, 346, 786, 439)
EXPRESSIONS = ("hurt", "ko", "happy", "tired")


def _scaled(points):
    x0, y0 = HEAD[0], HEAD[1]
    return [((x - x0) * SUPER, (y - y0) * SUPER) for x, y in points]


def _box(box):
    (a, b), (c, d) = _scaled([(box[0], box[1]), (box[2], box[3])])
    return (a, b, c, d)


def _line(draw, points):
    pts = _scaled(points)
    width = STROKE * SUPER
    draw.line(pts, fill=INK, width=width, joint="curve")
    radius = width / 2
    for x, y in (pts[0], pts[-1]):
        draw.ellipse((x - radius, y - radius, x + radius, y + radius), fill=INK)


def _erase(draw, boxes):
    for box in boxes:
        draw.ellipse(_box(box), fill=SKIN)


def bake(name, head):
    big = head.resize((head.width * SUPER, head.height * SUPER), Image.LANCZOS)
    draw = ImageDraw.Draw(big)
    if name == "tired":
        # Keep the lower half of each eye under a heavy lid.
        draw.rectangle(_box((LEFT_EYE[0], LEFT_EYE[1], LEFT_EYE[2], 402)), fill=SKIN)
        draw.rectangle(_box((RIGHT_EYE[0], RIGHT_EYE[1], RIGHT_EYE[2], 394)), fill=SKIN)
        _line(draw, [(640, 404), (667, 398), (694, 404)])
        _line(draw, [(752, 396), (767, 391), (782, 396)])
    else:
        _erase(draw, [LEFT_EYE, RIGHT_EYE])
        if name == "hurt":
            _line(draw, [(650, 374), (684, 400), (650, 426)])
            _line(draw, [(779, 372), (757, 394), (779, 416)])
        elif name == "ko":
            _line(draw, [(651, 377), (683, 423)])
            _line(draw, [(683, 377), (651, 423)])
            _line(draw, [(757, 374), (779, 412)])
            _line(draw, [(779, 374), (757, 412)])
        elif name == "happy":
            _line(draw, [(647, 414), (656, 392), (667, 384), (678, 392), (687, 414)])
            _line(draw, [(756, 408), (762, 390), (768, 384), (774, 390), (780, 408)])
    return big.resize(head.size, Image.LANCZOS)


def main():
    source = Image.open(SOURCE).convert("RGBA")
    x, y, w, h = HEAD
    head = source.crop((x, y, x + w, y + h))
    sheet = Image.new("RGBA", (len(EXPRESSIONS) * (w + GAP) + GAP, h + 2 * GAP), (0, 0, 0, 0))
    for index, name in enumerate(EXPRESSIONS):
        face = bake(name, head)
        # Only keep pixels inside the original head silhouette.
        face.putalpha(head.getchannel("A"))
        sheet.alpha_composite(face, (GAP + index * (w + GAP), GAP))
        print("face_%s region: [%d, %d, %d, %d]" % (name, GAP + index * (w + GAP), GAP, w, h))
    sheet.save(OUTPUT)
    print("Saved", OUTPUT.relative_to(ROOT))


if __name__ == "__main__":
    main()
