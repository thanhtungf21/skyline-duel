"""Xuất sprite Boomerang cho bản nháp cổng B trên dải ném MB-19 (2026-12-11).

Nguồn đã duyệt: ảnh cầm vòng 2b (`../../2026-12-10/mb18-tay-ngan/out/b2/boomerang/sprite/`, từ A1 dáng B
và B Pow v1) và tờ nổ A2 (`../../2026-12-10/vu-khi-boomerang/out/a2/nguon-no-a2-goc.png`, nền #00ff00).
Thu về mật độ 0,111 đơn vị trận/px (như Búa Minotaur) và làm đậm viền về khoảng 1,5 px màn hình
(chuẩn MB-20). Ghi `sprite/` và `sprite/moc.json`.

  python3 xuat-sprite.py
"""
import json
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageChops

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
B2 = ROOT / "captures/2026-12-10/mb18-tay-ngan/out/b2/boomerang"
A2 = ROOT / "captures/2026-12-10/vu-khi-boomerang/out/a2"
OUT = HERE / "sprite"
DENSITY = 0.111  # đơn vị trận / px, tỉ lệ texel 4,5 ở 1080p
OUTLINE = {"boomerang": 7.0, "boomerang_pow": 7.5}  # px ảnh: ≈1,55 px màn hình; Pow cầm (0,089) ≈1,33
# Cạnh dài khi bay theo A1/A2 (H = 33): Thường 0,74 H, Pow 0,79 H. Pow khi cầm 0,632 H.
LENGTH = {"boomerang": 24.42, "boomerang_pow": 26.07}
POW_HELD = 20.856
BLAST_POW_MAX = 66.0  # cạnh rộng nhất của khung nổ Pow lớn nhất, đơn vị trận


def resized(src, length):
    im = Image.open(src).convert("RGBA")
    im = im.crop(im.getbbox())
    factor = length / DENSITY / max(im.size)
    return im.resize((round(im.width * factor), round(im.height * factor)), Image.Resampling.LANCZOS), factor


def thicken(path, width):
    subprocess.run([sys.executable, str(ROOT / "tools/thicken_outline.py"), str(path), str(path), str(width)],
                   check=True)


def key_green(cell):
    """Nền #00ff00 → alpha, khử viền xanh."""
    rgb = cell.convert("RGB")
    r, g, b = rgb.split()
    spill = ImageChops.subtract(g, ImageChops.lighter(r, b))  # độ xanh nhô lên
    alpha = spill.point(lambda n: 255 - max(0, min(255, (n - 60) * 3)))
    g = ImageChops.darker(g, ImageChops.lighter(r, b))
    im = Image.merge("RGBA", (r, g, b, alpha))
    return im.crop(alpha.point(lambda n: 255 if n > 24 else 0).getbbox())


def main():
    OUT.mkdir(exist_ok=True)
    moc = {"density": DENSITY}
    with open(B2 / "than-cam.json") as handle:
        source = json.load(handle)["weapons"]
    for name, key in (("boomerang", "boomerang"), ("boomerang_pow", "boomerang-pow")):
        im, factor = resized(B2 / f"sprite/weapon-{key}.png", LENGTH[name])
        path = OUT / f"{name}.png"
        im.save(path)
        thicken(path, OUTLINE[name])
        grip = [round(v * factor, 1) for v in source[key]["grip"]]
        moc[name] = {"size": list(im.size), "grip": grip, "scale": DENSITY,
                     "length": LENGTH[name], "source_angle": source[key]["angle"]}
    moc["boomerang_pow"]["held_scale"] = round(POW_HELD / max(moc["boomerang_pow"]["size"]), 5)
    sheet = Image.open(A2 / "nguon-no-a2-goc.png")
    frames = {}
    for row, state in enumerate(("thuong", "pow")):
        for col in range(4):
            cell = sheet.crop((col * sheet.width // 4, row * sheet.height // 2,
                               (col + 1) * sheet.width // 4, (row + 1) * sheet.height // 2))
            frames[f"no_{state}_{col}"] = key_green(cell)
    scale = BLAST_POW_MAX / max(f.width for k, f in frames.items() if k.startswith("no_pow"))
    moc["blast_widths"] = {}
    for name, frame in frames.items():
        frame.save(OUT / f"{name}.png")
        moc["blast_widths"][name] = round(frame.width * scale, 1)
    for name, colors in (("vet_thuong", ((196, 66, 120), (255, 170, 200))),
                         ("vet_pow", ((214, 46, 128), (255, 214, 92)))):
        trail = Image.new("RGBA", (96, 8))
        for x in range(trail.width):
            progress = x / 95
            color = colors[progress >= .37]
            thickness = 1 + round(progress * 3)
            alpha = round(255 * min(1, 2.5 * progress))
            for y in range(4 - thickness, 4 + thickness):
                trail.putpixel((x, y), (*color, alpha))
        trail.save(OUT / f"{name}.png")
    with open(OUT / "moc.json", "w") as handle:
        json.dump(moc, handle, indent=1, ensure_ascii=False)
    print(json.dumps(moc, ensure_ascii=False))


main()
