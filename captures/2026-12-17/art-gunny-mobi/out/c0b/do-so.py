"""Measure gold-range pixels, dark pixels, and median lit saturation."""

from collections import Counter
import colorsys
from pathlib import Path
from statistics import median

from PIL import Image

OUT = Path(__file__).resolve().parent
C0 = OUT.with_name("c0")
MAP = OUT.parents[4] / "art/lobby_map"
FILES = (
    ("Sân Đấu", MAP/"arena.png", C0/"cong-trinh-sandau-V2.png", OUT/"cong-trinh-sandau-V25.png"),
    ("Xưởng Rèn", MAP/"forge.png", C0/"cong-trinh-xuongren-V2.png", OUT/"cong-trinh-xuongren-V25.png"),
    ("HUD", OUT/"hud-dai-hien-tai.png", C0/"hud-dai-V2.png", OUT/"hud-dai-V25.png"),
    ("Nền đảo", OUT/"nen-dao-hien-tai.png", OUT/"nen-dao-hien-tai.png", OUT/"nen-dao-V25.png"),
)


def measure(path):
    with Image.open(path) as image:
        colors = Counter((r, g, b) for r, g, b, a in image.convert("RGBA").getdata() if a >= 128)
    gold = dark = 0
    saturation = Counter()
    for rgb, count in colors.items():
        h, s, v = colorsys.rgb_to_hsv(*(c / 255 for c in rgb))
        if 0.09 <= h <= 0.16 and s > 0.5 and v > 0.55:
            gold += count
        if v < 0.25:
            dark += count
        else:
            saturation[s] += count
    area = colors.total()
    middle = median(s for s, n in saturation.items() for _ in range(n))
    return area, gold / area, dark / area, middle


def main():
    lines = [
        "SD-02 · C0b · Đo HSV trên pixel alpha ≥ 128",
        "Vàng: H 0,09–0,16, S > 0,5, V > 0,55. Tối: V < 0,25.",
        "Bão hòa trung vị: loại pixel tối. Cột vàng đếm theo màu, gồm cả ánh lửa.",
        "HUD hiện tại dùng năm vùng chụp cùng tờ, gồm chữ và nền ảnh Godot.",
        "V2 dùng nền hiện tại vì C0 chưa có mẫu vẽ lại nền.",
        "",
        f"{'Hạng mục':<13} {'Mức':<10} {'Pixel':>10} {'Vàng':>8} {'Tối':>8} {'S trung vị':>12}",
    ]
    cache = {}
    for name, *files in FILES:
        for level, path in zip(("Hiện tại", "V2", "V2.5"), files):
            if path not in cache:
                cache[path] = measure(path)
            area, gold, dark, saturation = cache[path]
            lines.append(f"{name:<13} {level:<10} {area:>10,d} {gold:>8.2%} {dark:>8.2%} {saturation:>12.2%}")
    (OUT / "do-so.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
