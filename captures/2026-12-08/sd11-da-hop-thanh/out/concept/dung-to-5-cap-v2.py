from pathlib import Path
from runpy import run_path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
previous = run_path(str(HERE / "dung-to-5-cap.py"))
draw_stone, label, put, strip_cells = (
    previous[key] for key in ("draw_stone", "label", "put", "strip_cells")
)
ENHANCE = previous["ENHANCE"]
HUD, PAPER, INK = (previous[key] for key in ("HUD", "PAPER", "INK"))
MUTED, SS = (previous[key] for key in ("MUTED", "SS"))
NEUTRAL = {"base": "#a4aaa9", "light": "#cfd5d0", "shade": "#697679", "side": "#889392"}

# Contours and facets are on the same 200-unit grid to preserve relative size between levels.
CHUNKS = (
    (
        [(24, 127), (30, 104), (59, 80), (86, 85), (112, 114),
         (108, 139), (91, 154), (58, 154), (53, 146), (36, 146)],
        [
            ("light", [(26, 107), (59, 79), (87, 83), (74, 108), (44, 119)]),
            ("shade", [(74, 108), (87, 83), (116, 115), (111, 144),
                       (90, 159), (55, 156), (51, 148), (31, 147),
                       (41, 131), (66, 137), (84, 120)]),
        ],
        [(37, 103), (59, 86), (70, 87)], (66, 113), 0.66, 0.16, 4,
    ),
    (
        [(125, 79), (135, 62), (154, 55), (172, 70), (171, 87),
         (151, 99), (133, 95)],
        [
            ("light", [(125, 79), (134, 59), (154, 54), (148, 75)]),
            ("shade", [(148, 75), (173, 68), (175, 90), (149, 102), (130, 95)]),
        ],
        [], (149, 76), 0, 0.18, 0,
    ),
    (
        [(126, 138), (145, 120), (165, 124), (180, 141),
         (175, 160), (151, 169), (129, 160)],
        [
            ("light", [(125, 143), (144, 119), (166, 123), (159, 138), (140, 146)]),
            ("shade", [(159, 138), (181, 139), (179, 163), (150, 172), (130, 161), (145, 153)]),
        ],
        [], (152, 144), 0, 0.17, 0,
    ),
)

CUTS = (
    # C2 · One ore lump, with sloping shoulder and a broad broken face.
    (
        [(12, 125), (19, 106), (42, 80), (52, 58), (84, 47),
         (116, 27), (145, 34), (160, 53), (170, 88), (185, 101),
         (190, 128), (176, 152), (146, 169), (112, 172), (99, 182),
         (66, 175), (35, 171), (19, 152)],
        [
            ("light", [(15, 114), (40, 77), (52, 55), (84, 44), (116, 26),
                       (147, 32), (132, 70), (101, 75), (76, 100), (53, 113)]),
            ("shade", [(132, 70), (146, 33), (165, 52), (172, 88), (190, 101),
                       (195, 132), (177, 156), (147, 172), (112, 174),
                       (99, 185), (64, 177), (31, 174), (19, 154), (59, 151),
                       (98, 135), (131, 136), (155, 103)]),
            ("base", [(155, 103), (171, 90), (189, 103), (191, 129),
                      (147, 150), (131, 136)]),
        ],
        [(58, 61), (83, 53), (103, 41)], (91, 108), 0.88, 0.19, 4,
    ),
    # C3 · A roughly squared blank. Two cut planes meet at a blunt shoulder.
    (
        [(27, 65), (61, 39), (117, 22), (160, 37), (176, 61),
         (174, 139), (160, 162), (117, 184), (88, 181), (68, 169),
         (43, 171), (22, 150), (19, 117)],
        [
            ("light", [(27, 64), (60, 37), (116, 21), (162, 35), (176, 62),
                       (103, 86), (56, 77)]),
            ("shade", [(103, 86), (176, 62), (178, 140), (162, 166),
                       (116, 187), (85, 183), (89, 171), (104, 155)]),
            ("shade", [(18, 150), (43, 152), (65, 146), (89, 156), (104, 155),
                       (87, 182), (69, 173), (42, 174)]),
        ],
        [(34, 61), (62, 44), (99, 32)], (62, 114), 0.70, 0.13, 4.3,
    ),
    # C4 · Deliberate corner cuts, a wide table and a visible deep side.
    (
        [(14, 91), (41, 53), (78, 31), (150, 31), (180, 52),
         (192, 93), (178, 135), (145, 167), (67, 172), (28, 148), (11, 120)],
        [
            ("light", [(13, 91), (41, 51), (78, 29), (151, 30), (179, 50),
                       (146, 60), (84, 61), (55, 84), (46, 114), (11, 121)]),
            ("shade", [(146, 60), (180, 50), (194, 93), (180, 138),
                       (146, 170), (67, 174), (27, 151), (10, 121),
                       (46, 114), (68, 132), (130, 129), (159, 101)]),
            ("side", [(130, 129), (160, 102), (193, 92), (178, 135),
                      (145, 166), (141, 151)]),
        ],
        [(38, 65), (55, 51), (81, 40), (115, 40)], (103, 97), 0.96, 0.14, 5,
    ),
    # C5 · Symmetric jewel, with matched bevels around a broad table.
    (
        [(77, 11), (123, 11), (157, 37), (181, 76), (181, 124),
         (157, 163), (123, 189), (77, 189), (43, 163), (19, 124),
         (19, 76), (43, 37)],
        [
            ("light", [(18, 75), (42, 36), (76, 10), (124, 10), (158, 36),
                       (132, 51), (114, 42), (86, 42), (64, 57), (46, 83),
                       (46, 115), (19, 125)]),
            ("shade", [(158, 36), (183, 76), (183, 125), (158, 165),
                       (124, 190), (76, 190), (42, 165), (18, 125),
                       (46, 115), (63, 141), (86, 157), (114, 157), (136, 141),
                       (154, 115), (154, 84), (136, 57), (132, 51)]),
            ("side", [(154, 83), (184, 74), (183, 125), (158, 165),
                      (124, 190), (114, 156), (135, 140), (153, 115)]),
            ("base", [(86, 42), (114, 42), (136, 57), (154, 83), (154, 115),
                      (136, 141), (114, 157), (86, 157), (64, 141), (46, 115),
                      (46, 83), (64, 57)]),
        ],
        [(31, 78), (52, 46), (80, 22), (111, 22)], (100, 99), 1.04, 0.12, 5,
    ),
)

CAPTIONS = (
    "Quặng vụn", "Quặng nguyên khối", "Khối gọt sơ", "Cắt thành hình", "Mài hoàn chỉnh",
)
SUBTITLES = (
    "Ba mảnh vỡ", "Một cục quặng lớn", "Mặt phẳng, cạnh còn thô",
    "Góc cắt rõ, thân dày", "Cân đối, mép mài liền",
)


def render_shapes():
    # Reunite the chips at their drawing coordinates before cropping the C1 icon.
    images = []
    chunk_image = Image.new("RGBA", (200 * SS, 200 * SS))
    for cut in CHUNKS:
        chunk = draw_stone(cut, NEUTRAL, crop=False)
        chunk_image.alpha_composite(chunk)
    images.append(chunk_image.crop(chunk_image.getbbox()))
    images.extend(draw_stone(cut, NEUTRAL) for cut in CUTS)
    return images


def draw_sheet():
    stones = render_shapes()
    board = Image.new("RGBA", (1304, 776), "#fffdf8")
    draw = ImageDraw.Draw(board)
    centers = (265, 478, 691, 904, 1117)
    label(draw, (32, 44), "Đá Hợp thành · Dáng C1–C5", 34, True)
    label(draw, (1272, 44), "SD-11 · Cổng A · Lượt 2", 18, True, MUTED, "rm")
    draw.line((32, 78, 1272, 78), fill="#dcd6c8")
    for index, (x, caption, subtitle) in enumerate(zip(centers, CAPTIONS, SUBTITLES), 1):
        label(draw, (x, 111), f"C{index}", 22, True, anchor="mm")
        label(draw, (x, 141), caption, 17, True, anchor="mm")
        label(draw, (x, 165), subtitle, 14, fill=MUTED, anchor="mm")

    max_length = max(max(sprite.size) for sprite in stones)
    for y, size, background, subtitle in (
        (278, 192, None, "Dáng chung"),
        (419, 56, None, ""),
        (477, 32, None, ""),
        (531, 19, HUD, "Nền HUD"),
        (586, 19, PAPER, "Nền Túi"),
    ):
        if background:
            draw.rounded_rectangle((24, y - 23, 1280, y + 23), 7, fill=background)
        elif size != 192:
            draw.line((32, y - 31, 1272, y - 31), fill="#eae3d5")
        foreground = "#eff8ed" if background == HUD else INK
        label(draw, (40, y - 8 if subtitle else y), f"{size} px", 17, True, foreground)
        if subtitle:
            label(draw, (40, y + 12), subtitle, 14, fill=foreground)
        for x, sprite in zip(centers, stones):
            put(board, sprite, x, y, round(size * max(sprite.size) / max_length))

    draw.line((32, 624, 1272, 624), fill="#dcd6c8")
    label(draw, (40, 644), "Hợp thành  /  Cường hóa", 18, True)
    label(draw, (1272, 644), "Cường hóa lượt 3 · Cùng cấp", 15, fill=MUTED, anchor="rm")
    enhance = (strip_cells(ENHANCE / "nguyen-ban-imagegen-v2.png", 5)[:3]
               + strip_cells(ENHANCE / "nguyen-ban-imagegen-v3-c4-c5.png", 2))
    for y, size, offset in ((689, 56, 39), (745, 19, 17)):
        if size == 19:
            draw.rounded_rectangle((24, y - 19, 1280, y + 19), 7, fill=PAPER)
        label(draw, (40, y), f"{size} px", 17, True)
        for x, sprite, reference in zip(centers, stones, enhance):
            put(board, sprite, x - offset, y, round(size * max(sprite.size) / max_length))
            put(board, reference, x + offset, y, size)

    board.convert("RGB").save(HERE / "cong-a-da-hop-thanh-5-cap-v2.png", optimize=True)


if __name__ == "__main__":
    draw_sheet()
