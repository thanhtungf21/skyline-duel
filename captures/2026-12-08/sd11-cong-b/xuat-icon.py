"""Cổng B SD-11: xuất icon đá cường hóa, đá Hợp thành và bùa từ đúng nguồn concept đã duyệt.

Không vẽ lại. Mỗi icon cắt biên trong suốt rồi canh giữa ô 192×192, chừa 6 px (skyline-item-icon/SKILL.md).
Đá Hợp thành giữ tỉ lệ giữa các cấp như tờ duyệt (C1 nhỏ hơn C5), các họ dùng chung một thước.
"""
from pathlib import Path
from runpy import run_path

from PIL import Image

DAY = Path(__file__).resolve().parent.parent
OUT = Path(__file__).resolve().parent / "out" / "ingame"
CELL, PAD = 192, 6
SIDE = CELL - 2 * PAD


def cells(path, columns, rows=1):
    sheet = Image.open(path).convert("RGBA")
    found = []
    for row in range(rows):
        for column in range(columns):
            box = (round(sheet.width * column / columns), round(sheet.height * row / rows),
                   round(sheet.width * (column + 1) / columns), round(sheet.height * (row + 1) / rows))
            frame = sheet.crop(box)
            # Faint alpha noise sits far from the art in the ImageGen sources, so crop at alpha ≥ 32.
            bbox = frame.getchannel("A").point(lambda a: 255 if a >= 32 else 0).getbbox()
            assert bbox and bbox[0] > 0 and bbox[1] > 0 and bbox[2] < frame.width and bbox[3] < frame.height, (path, row, column, bbox)
            bbox = (max(0, bbox[0] - 2), max(0, bbox[1] - 2), min(frame.width, bbox[2] + 2), min(frame.height, bbox[3] + 2))
            found.append(frame.crop(bbox))
    return found


def save(icon, name, scale=None):
    factor = scale if scale else SIDE / max(icon.size)
    icon = icon.resize((max(1, round(icon.width * factor)), max(1, round(icon.height * factor))), Image.Resampling.LANCZOS)
    cell = Image.new("RGBA", (CELL, CELL))
    cell.alpha_composite(icon, ((CELL - icon.width) // 2, (CELL - icon.height) // 2))
    cell.save(OUT / f"{name}.png", optimize=True)


# Đá cường hóa · cổng A lượt 3: C1–C3 từ nguồn lượt 2, C4–C5 từ nguồn lượt 3.
concept = DAY / "sd11-da-cuong-hoa" / "out" / "concept"
enhance = cells(concept / "nguyen-ban-imagegen-v2.png", 5)[:3] + cells(concept / "nguyen-ban-imagegen-v3-c4-c5.png", 2)
for tier, icon in enumerate(enhance, start=1):
    save(icon, f"stone_enhance_{tier}")

# Đá Hợp thành · tờ phối màu đã duyệt, dựng lại bằng chính hàm của tờ.
compose = run_path(str(DAY / "sd11-da-hop-thanh" / "out" / "concept" / "dung-to-phoi-mau.py"))
families = [compose["family_icons"](index) for index in range(4)]
longest = max(max(icon.size) for family in families for icon in family)
for name, family in zip(("attack", "defence", "agility", "luck"), families):
    for tier, icon in enumerate(family, start=1):
        save(icon, f"stone_{name}_{tier}", SIDE / longest)

# Bùa · cổng A lượt 2, atlas 2×2: may 15%, may 25% / may 50%, chống hạ cấp.
charms = cells(DAY / "sd11-bua" / "out" / "concept" / "nguyen-ban-imagegen-v2.png", 2, 2)
longest = max(max(icon.size) for icon in charms)
for name, icon in zip(("charm_lucky_15", "charm_lucky", "charm_lucky_50", "charm_protect"), charms):
    save(icon, name, SIDE / longest)
print(sorted(path.name for path in OUT.glob("*.png")))
