#!/usr/bin/env python3
"""Cổng B: cắt bốn icon Cổng A (nền hồng sen) thành sprite 128×128 trong suốt, khử viền hồng.

Dùng lại `key` của tools/cut_dock_icons.py (alpha mềm + un-mix hồng ở mép) để cùng cách cắt bộ dock.
Chạy từ gốc repo: python3 captures/2026-12-15/side-icon/out/cat-ingame.py
Ra: out/ingame/*.png, out/ingame/kiem-vien.png (sprite trên năm màu nền) và số đo vệt hồng còn sót.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "tools"))
from cut_dock_icons import FIT, FRAME, key  # noqa: E402

OUT = Path(__file__).resolve().parent
SOURCES = {"quest": "dock_quest", "friends": "dock_friends", "event-trai": "side_event", "ranking": "side_ranking"}
BACKS = ["#4f8fd8", "#e0913a", "#d9574a", "#3fa39a", "#ffffff", "#1b2a3a"]


def cut(source: str) -> Image.Image:
    keyed = key(Image.open(OUT / "source" / f"{source}.png"))
    box = keyed.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
    art = keyed.crop(box)
    scale = FRAME * FIT / max(art.size)
    size = (max(1, round(art.width * scale)), max(1, round(art.height * scale)))
    # Thu nhỏ ở dạng premultiplied để mép trong suốt không kéo màu nền vào.
    art = art.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")
    sheet = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
    sheet.alpha_composite(art, ((FRAME - art.width) // 2, (FRAME - art.height) // 2))
    return sheet


def spill(sprite: Image.Image) -> tuple[int, int]:
    """Số điểm mép (0 < alpha < 255) và số điểm còn ngả hồng sen rõ (min(r, b) - g > 40)."""
    edge = pink = 0
    for r, g, b, a in sprite.getdata():
        if 0 < a < 255:
            edge += 1
            if min(r, b) - g > 40 and abs(r - b) < 60:
                pink += 1
    return edge, pink


def main() -> None:
    dst = OUT / "ingame"
    dst.mkdir(exist_ok=True)
    sprites = {}
    for source, name in SOURCES.items():
        sprite = cut(source)
        sprite.save(dst / f"{name}.png", optimize=True)
        sprites[name] = sprite
        a = sprite.getchannel("A").getbbox()
        edge, pink = spill(sprite)
        print(f"{name}: bbox {a}, lề {min(a[0], a[1], FRAME - a[2], FRAME - a[3])} px, "
              f"mép {edge}, còn hồng {pink}")
    # Tờ kiểm viền: 128 px và 46 px phóng 3× trên sáu màu nền.
    cell = 140
    sheet = Image.new("RGBA", (cell * len(BACKS), cell * len(sprites) * 2), "#f8f2e8")
    font = ImageFont.truetype("DejaVuSans.ttf", 11)
    for row, (name, sprite) in enumerate(sprites.items()):
        small = sprite.resize((46, 46), Image.LANCZOS).resize((138, 138), Image.NEAREST)
        for col, back in enumerate(BACKS):
            for k, img in enumerate((sprite, small)):
                tile = Image.new("RGBA", (cell - 4, cell - 4), back)
                tile.alpha_composite(img, ((tile.width - img.width) // 2, (tile.height - img.height) // 2))
                sheet.alpha_composite(tile, (col * cell + 2, (row * 2 + k) * cell + 2))
        ImageDraw.Draw(sheet).text((4, row * 2 * cell + 4), f"{name} 128 / 46×3", font=font, fill="#3b2414")
    sheet.save(dst / "kiem-vien.png", optimize=True)


if __name__ == "__main__":
    main()
