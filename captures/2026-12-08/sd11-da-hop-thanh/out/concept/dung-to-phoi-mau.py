from pathlib import Path
from runpy import run_path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
raw = run_path(str(HERE / "dung-to-5-cap-v2.py"))
base_art = run_path(str(HERE / "dung-to.py"))
CHUNKS, CUTS, SS = (raw[key] for key in ("CHUNKS", "CUTS", "SS"))
HUD, PAPER, INK, MUTED = (raw[key] for key in ("HUD", "PAPER", "INK", "MUTED"))
draw_stone, label, put, strip_cells = (raw[key] for key in ("draw_stone", "label", "put", "strip_cells"))
SYMBOLS, ENHANCE = (base_art[key] for key in ("SYMBOLS", "ENHANCE"))
FAMILIES = (*base_art["FAMILIES"][:3],
            ("Bạch Hổ", "May mắn", "#f2d582", "#fff1c1", "#b8913d", "#75591f"))
MARK_NAMES = ("Lông vũ", "Mai rùa", "Xoáy gió", "Vuốt hổ")
CUT_TONES = ("#c45d49", "#5772ae", "#5b863a", "#d8b85a")
LARGE_COLUMNS = (244, 448, 652, 856, 1060)
SMALL_COLUMNS = (1266, 1331, 1396, 1461, 1526)
FAMILY_ROWS = (234, 459, 684, 909)


def family_icons(index, *, engraved=True):
    _, _, base, light, shade, groove = FAMILIES[index]
    palette = {"base": base, "light": light, "shade": shade, "side": CUT_TONES[index]}
    chips = Image.new("RGBA", (200 * SS, 200 * SS))
    for cut in CHUNKS:
        chips.alpha_composite(draw_stone(cut, palette, crop=False))
    icons = [chips.crop(chips.getbbox())]
    for level, cut in enumerate(CUTS, start=2):
        icon = draw_stone(cut, palette, crop=False)
        if engraved and level in (4, 5):
            mark = SYMBOLS[index]
            center, scale = ((103, 95), 0.87) if level == 4 else ((100, 98), 1.1)

            def place(points, offset):
                cx, cy = center
                return [(cx + x * scale, cy + y * scale + offset) for x, y in points]

            draw = ImageDraw.Draw(icon)
            mark(draw, place, light, 2.8, 9.8 * scale)
            mark(draw, place, groove, 0, 9.8 * scale)
        icons.append(icon.crop(icon.getbbox()))
    return icons


def draw_sheet():
    icons = [family_icons(index) for index in range(len(FAMILIES))]
    max_length = max(max(icon.size) for family in icons for icon in family)

    def sample(image, x, y, size):
        put(board, image, x, y, round(size * max(image.size) / max_length))

    board = Image.new("RGBA", (1604, 1242), "#fffdf8")
    draw = ImageDraw.Draw(board)
    label(draw, (32, 42), "Đá Hợp thành · Phối màu C1–C5", 34, True)
    label(draw, (1572, 42), "SD-11 · Cổng A", 18, True, MUTED, "rm")
    draw.line((32, 76, 1572, 76), fill="#dcd6c8")
    label(draw, (32, 105), "192 px", 17, True)
    for level, (large, small) in enumerate(zip(LARGE_COLUMNS, SMALL_COLUMNS), start=1):
        for x in (large, small):
            label(draw, (x, 105), f"C{level}", 17, True, anchor="mm")
    draw.line((1166, 92, 1166, 1014), fill="#eae3d5")

    for index, (row, family) in enumerate(zip(FAMILY_ROWS, icons)):
        name, stat, base, *_ = FAMILIES[index]
        draw.rounded_rectangle((32, row - 48, 62, row - 43), 2, fill=base)
        label(draw, (32, row - 24), name, 19, True)
        label(draw, (32, row), stat, 15, fill=MUTED)
        label(draw, (32, row + 23), MARK_NAMES[index], 15, fill=MUTED)
        for x, icon in zip(LARGE_COLUMNS, family):
            sample(icon, x, row, 192)

        for y, size, bg, name in (
            (row - 72, 56, None, "56 px"),
            (row - 16, 32, None, "32 px"),
            (row + 30, 19, HUD, "19 · HUD"),
            (row + 74, 19, PAPER, "19 · Túi"),
        ):
            if bg:
                draw.rounded_rectangle((1176, y - 19, 1566, y + 19), 6, fill=bg)
            foreground = "#eff8ed" if bg == HUD else INK
            label(draw, (1186, y), name, 13, True, foreground)
            for x, icon in zip(SMALL_COLUMNS, family):
                sample(icon, x, y, size)
        draw.line((32, row + 111, 1572, row + 111), fill="#eae3d5")

    label(draw, (32, 1045), "Hợp thành  /  Cường hóa", 18, True)
    label(draw, (1572, 1045), "C4–C5 · Cường hóa lượt 3", 15, fill=MUTED, anchor="rm")
    enhancement = strip_cells(ENHANCE / "nguyen-ban-imagegen-v3-c4-c5.png", 2)
    group_centers = (329, 667, 1005, 1343)
    for index, (group, family) in enumerate(zip(group_centers, icons)):
        label(draw, (group, 1076), FAMILIES[index][0], 15, True, anchor="mm")
        for offset, level, art, ref in zip((-72, 72), (4, 5), family[-2:], enhancement):
            x = group + offset
            label(draw, (x, 1100), f"C{level}", 13, fill=MUTED, anchor="mm")
            sample(art, x - 32, 1138, 56)
            put(board, ref, x + 32, 1138, 56)

    draw.rounded_rectangle((24, 1186, 1580, 1229), 6, fill=PAPER)
    label(draw, (40, 1207), "19 px", 16, True)
    for group, family in zip(group_centers, icons):
        for offset, art, ref in zip((-72, 72), family[-2:], enhancement):
            x = group + offset
            sample(art, x - 17, 1207, 19)
            put(board, ref, x + 17, 1207, 19)
    label(draw, (40, 1138), "56 px", 16, True)
    board.convert("RGB").save(HERE / "cong-a-da-hop-thanh-phoi-mau.png", optimize=True)


if __name__ == "__main__":
    draw_sheet()
