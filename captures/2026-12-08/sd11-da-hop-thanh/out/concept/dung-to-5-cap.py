from pathlib import Path
from runpy import run_path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
helpers = run_path(str(HERE / "dung-to.py"))
ENHANCE = helpers["ENHANCE"]
HUD, PAPER = helpers["HUD"], helpers["PAPER"]
INK, MUTED = helpers["INK"], helpers["MUTED"]
OUTLINE, EDGE, SS = (helpers[key] for key in ("OUTLINE", "EDGE", "SS"))
polygon, rounded, line, label, put, strip_cells = (
    helpers[key] for key in ("polygon", "rounded", "line", "label", "put", "strip_cells")
)

# Each cut defines a shared silhouette, broad facets, a highlight, and the future glyph center.
CUTS = (
    (
        [(9, 132), (20, 112), (20, 90), (39, 60), (67, 50), (79, 37),
         (94, 31), (127, 46), (136, 59), (173, 71), (178, 98), (190, 116),
         (191, 132), (179, 154), (164, 158), (148, 174), (113, 181),
         (96, 172), (68, 167), (52, 175), (21, 164)],
        [
            ("light", [(13, 94), (37, 55), (65, 46), (77, 33), (96, 25),
                       (83, 70), (50, 96), (40, 118)]),
            ("shade", [(118, 126), (139, 94), (160, 61), (193, 74),
                       (199, 170), (113, 194), (95, 170), (64, 167),
                       (48, 177), (19, 171), (36, 137), (52, 134)]),
            ("base", [(118, 126), (157, 156), (166, 124), (190, 114),
                      (183, 62), (155, 59), (139, 94)]),
        ],
        [(31, 83), (45, 63), (71, 54)], (86, 99), 1.0, 0.25, 4,
    ),
    (
        [(28, 138), (37, 116), (35, 85), (63, 43), (121, 8),
         (151, 36), (160, 52), (168, 64), (171, 105), (160, 152),
         (130, 184), (84, 190), (72, 174), (48, 167)],
        [
            ("light", [(32, 85), (61, 39), (121, 8), (127, 46), (93, 73), (39, 101)]),
            ("shade", [(121, 8), (158, 22), (177, 66), (177, 120),
                       (151, 170), (128, 190), (83, 196), (56, 172),
                       (75, 153), (109, 133), (126, 95), (126, 45)]),
            ("base", [(126, 45), (156, 31), (163, 65), (167, 110),
                      (153, 151), (108, 174), (109, 133), (126, 95)]),
            ("shade", [(25, 133), (39, 110), (60, 137), (74, 154), (54, 173), (28, 163)]),
        ],
        [(48, 76), (67, 50), (98, 31)], (88, 110), 0.87, 0.17, 4.5,
    ),
    (
        [(10, 114), (20, 82), (55, 47), (120, 24), (168, 43), (188, 70),
         (194, 117), (180, 135), (174, 152), (143, 169), (120, 166),
         (95, 181), (66, 174), (47, 156), (24, 153)],
        [
            ("light", [(9, 113), (20, 78), (53, 43), (124, 21), (121, 51),
                       (58, 73), (38, 113)]),
            ("shade", [(121, 51), (169, 42), (192, 66), (200, 118), (178, 153),
                       (148, 173), (119, 167), (96, 185), (65, 174),
                       (47, 156), (21, 154), (9, 113), (38, 113),
                       (64, 137), (111, 134), (153, 105), (157, 68)]),
            ("base", [(157, 68), (173, 48), (189, 71), (194, 118),
                      (174, 150), (143, 169), (141, 145), (153, 105)]),
        ],
        [(27, 87), (59, 55), (103, 39)], (99, 99), 0.92, 0.14, 4.5,
    ),
    (
        [(15, 83), (43, 44), (77, 31), (152, 34), (181, 58),
         (191, 103), (174, 143), (145, 169), (63, 173), (28, 151), (11, 117)],
        [
            ("light", [(13, 83), (42, 41), (77, 28), (154, 31), (182, 56),
                       (148, 64), (78, 60), (49, 91), (13, 120)]),
            ("shade", [(148, 64), (182, 56), (197, 105), (175, 148),
                       (147, 175), (61, 177), (25, 155), (8, 117),
                       (49, 91), (43, 118), (69, 144), (131, 143), (159, 108)]),
            ("base", [(159, 108), (192, 102), (176, 145),
                      (147, 174), (131, 144)]),
        ],
        [(38, 64), (56, 49), (92, 42)], (102, 104), 1.02, 0.16, 5,
    ),
    (
        [(100, 7), (126, 23), (159, 49), (176, 70), (184, 91), (190, 111),
         (183, 132), (169, 153), (136, 180), (102, 194), (78, 185), (54, 169),
         (30, 146), (16, 123), (12, 109), (22, 77), (36, 54), (67, 28)],
        [
            ("shade", [(100, 3), (143, 30), (179, 60), (198, 111), (187, 157),
                       (103, 201), (58, 181), (15, 142), (4, 109), (35, 94),
                       (70, 123), (97, 149), (142, 109), (148, 61), (112, 44)]),
            ("base", [(147, 59), (178, 62), (172, 108), (134, 148), (102, 193),
                      (97, 149), (143, 108)]),
            ("light", [(100, 8), (123, 22), (148, 59), (65, 60), (22, 78),
                       (35, 55), (65, 31)]),
            ("base", [(65, 60), (148, 59), (143, 109), (97, 149), (46, 123)]),
        ],
        [(35, 64), (57, 44), (81, 29)], (96, 99), 1.06, 0.18, 5,
    ),
)
NEUTRAL = {"base": "#a4aaa9", "light": "#cfd5d0", "shade": "#697679"}
CAPTIONS = (
    "Đá thô", "Tinh thể thô", "Mài nửa mặt", "Mài đệm", "Mài khiên",
)


def draw_stone(cut, palette=NEUTRAL, *, crop=True):
    silhouette, facets, edge, _, _, trim, width = cut
    perimeter = rounded(silhouette, trim)
    canvas = Image.new("RGBA", (200 * SS, 200 * SS))
    draw = ImageDraw.Draw(canvas)
    polygon(draw, perimeter, palette["base"])
    for tone, face in facets:
        polygon(draw, face, palette[tone])
    mask = Image.new("L", canvas.size)
    polygon(ImageDraw.Draw(mask), perimeter, 255)
    canvas.putalpha(mask)
    draw = ImageDraw.Draw(canvas)
    line(draw, perimeter + [perimeter[0]], OUTLINE, 8)
    if edge:
        line(draw, edge, EDGE, width)
    return canvas.crop(canvas.getbbox()) if crop else canvas


def draw_sheet():
    stones = [draw_stone(cut) for cut in CUTS]
    enhance = (strip_cells(ENHANCE / "nguyen-ban-imagegen-v2.png", 5)[:3]
               + strip_cells(ENHANCE / "nguyen-ban-imagegen-v3-c4-c5.png", 2))
    board = Image.new("RGBA", (1352, 846), "#fffdf8")
    draw = ImageDraw.Draw(board)
    centers = (299, 518, 737, 956, 1175)
    label(draw, (32, 43), "Đá Hợp thành · Dáng C1–C5", 33, True)
    label(draw, (1320, 43), "SD-11 · Cổng A", 18, True, MUTED, "rm")
    draw.line((32, 78, 1320, 78), fill="#dcd6c8")
    for index, (x, caption) in enumerate(zip(centers, CAPTIONS), 1):
        label(draw, (x, 109), f"C{index}", 22, True, anchor="mm")
        label(draw, (x, 136), caption, 16, fill=MUTED, anchor="mm")

    for y, size, background, subtitle in (
        (250, 192, None, "Dáng chung"),
        (393, 56, None, ""),
        (450, 32, None, ""),
        (504, 19, HUD, "Nền HUD"),
        (558, 19, PAPER, "Nền Túi"),
    ):
        if background:
            draw.rounded_rectangle((24, y - 23, 1328, y + 23), 7, fill=background)
        elif size != 192:
            draw.line((32, y - 31, 1320, y - 31), fill="#eae3d5")
        foreground = "#eff8ed" if background == HUD else INK
        label(draw, (40, y - 8 if subtitle else y), f"{size} px", 17, True, foreground)
        if subtitle:
            label(draw, (40, y + 12), subtitle, 14, fill=foreground)
        for x, icon in zip(centers, stones):
            put(board, icon, x, y, size)

    draw.line((32, 601, 1320, 601), fill="#dcd6c8")
    label(draw, (40, 623), "Hợp thành  /  Cường hóa", 18, True)
    label(draw, (1320, 623), "Cường hóa lượt 3 · Cùng cấp", 15, fill=MUTED, anchor="rm")
    for y, size, offset in ((670, 56, 39), (724, 19, 17)):
        if size == 19:
            draw.rounded_rectangle((24, y - 19, 1328, y + 19), 7, fill=PAPER)
        label(draw, (40, y), f"{size} px", 17, True)
        for x, cut, old in zip(centers, stones, enhance):
            put(board, cut, x - offset, y, size)
            put(board, old, x + offset, y, size)
    draw.line((32, 759, 1320, 759), fill="#eae3d5")
    label(draw, (40, 791), "Chu Tước · VNG", 16, True)
    label(draw, (40, 811), "Ảnh tham chiếu", 14, fill=MUTED)
    for level, x in enumerate(centers, 1):
        with Image.open(HERE / "ref-vng" / f"zhuque{level}.png") as icon:
            put(board, icon.convert("RGBA"), x, 803, 50)
    board.convert("RGB").save(HERE / "cong-a-da-hop-thanh-5-cap.png", optimize=True)


if __name__ == "__main__":
    draw_sheet()
