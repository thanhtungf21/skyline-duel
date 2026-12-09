#!/usr/bin/env python3
"""Cut the approved dock icons (hot-magenta backdrop) into transparent 128x128 sprites.

Usage: tools/cut_dock_icons.py <source-dir> <out-dir>
Reads person/bag/shop/forge.png, keys out #ff00ff with a soft alpha, removes the magenta spill from
edge pixels (un-premultiply against the backdrop), crops to the artwork and fits it into the
128x128 frame at 84% of the longest side (8% margin), centered.
"""
import sys
from pathlib import Path

from PIL import Image

NAMES = {"person": "dock_person", "bag": "dock_bag", "shop": "dock_shop", "forge": "dock_forge"}
FRAME = 128
FIT = 0.84


def key(image: Image.Image) -> Image.Image:
    rgb = image.convert("RGB")
    out = []
    for r, g, b in rgb.getdata():
        magenta = min(r, b) - g
        alpha = 1.0 - min(1.0, max(0.0, (magenta - 30.0) / 190.0))
        if alpha <= 0.0:
            out.append((0, 0, 0, 0))
            continue
        if alpha < 1.0:
            r = (r - (1.0 - alpha) * 255.0) / alpha
            b = (b - (1.0 - alpha) * 255.0) / alpha
            g = g / alpha
            # a pixel still leaning magenta after the un-mix: pull red/blue toward green
            lean = min(r, b) - g
            if lean > 0:
                r -= lean * 0.9
                b -= lean * 0.9
        out.append((int(max(0, min(255, r))), int(max(0, min(255, g))), int(max(0, min(255, b))), int(alpha * 255)))
    keyed = Image.new("RGBA", rgb.size)
    keyed.putdata(out)
    return keyed


def main() -> None:
    src, dst = Path(sys.argv[1]), Path(sys.argv[2])
    dst.mkdir(parents=True, exist_ok=True)
    for name, out_name in NAMES.items():
        keyed = key(Image.open(src / f"{name}.png"))
        box = keyed.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
        art = keyed.crop(box)
        scale = FRAME * FIT / max(art.size)
        art = art.resize((max(1, round(art.width * scale)), max(1, round(art.height * scale))), Image.LANCZOS)
        sheet = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
        sheet.alpha_composite(art, ((FRAME - art.width) // 2, (FRAME - art.height) // 2))
        sheet.save(dst / f"{out_name}.png", optimize=True)
        print("Saved", dst / f"{out_name}.png", art.size)


if __name__ == "__main__":
    main()
