from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ENHANCE = HERE.parents[2] / "sd11-da-cuong-hoa/out/concept"
FONTS = Path("/usr/share/fonts/truetype/dejavu")
HUD, PAPER = "#183c37", "#faf4e6"
INK, MUTED = "#203935", "#47635d"
OUTLINE, EDGE = "#141f35", "#fffcf2"
SS = 4
FAMILIES = (
    ("Chu Tước", "Công", "#d96752", "#f0987e", "#ae493b", "#763127"),
    ("Huyền Vũ", "Thủ", "#6885c5", "#a1b8e8", "#495f9e", "#293e6e"),
    ("Thanh Long", "Nhanh", "#6b9b45", "#a0c772", "#4b7433", "#2e4c20"),
    ("Bạch Hổ", "May mắn", "#9d69b6", "#cea2db", "#774d9a", "#512b66"),
)


def rounded(points, trim):
    curve = []
    for index, center in enumerate(points):
        previous, following = points[index - 1], points[(index + 1) % len(points)]
        a = tuple(v + (p - v) * trim for v, p in zip(center, previous))
        b = tuple(v + (p - v) * trim for v, p in zip(center, following))
        for step in range(9):
            t = step / 8
            curve.append(tuple((1 - t) ** 2 * x + 2 * (1 - t) * t * y + t * t * z
                               for x, y, z in zip(a, center, b)))
    return curve


def bezier(start, *curves):
    result = [start]
    for curve in curves:
        a, b, c, d = start, *curve
        for step in range(1, 17):
            t = step / 16
            u = 1 - t
            result.append(tuple(u**3 * w + 3 * u*u*t * x + 3 * u*t*t * y + t**3 * z
                                for w, x, y, z in zip(a, b, c, d)))
        start = d
    return result


def polygon(draw, points, fill):
    draw.polygon([(round(x * SS), round(y * SS)) for x, y in points], fill=fill)


def line(draw, points, fill, width):
    points = [(round(x * SS), round(y * SS)) for x, y in points]
    draw.line(points, fill=fill, width=round(width * SS), joint="curve")
    r = width * SS / 2
    for x, y in (points[0], points[-1]):
        draw.ellipse((x - r, y - r, x + r, y + r), fill=fill)


def feather(draw, shape, color, offset, width):
    paths = (
        bezier((-32, 31), ((-36, 11), (-33, -7), (-16, -16)),
               ((-14, 3), (-19, 19), (-32, 31))),
        bezier((-28, 34), ((-22, 13), (-10, -8), (12, -33)),
               ((14, -19), (8, -4), (0, 4)),
               ((-10, 15), (-20, 25), (-28, 34))),
        bezier((-20, 33), ((-13, 17), (9, 2), (36, -4)),
               ((31, 10), (6, 27), (-20, 33))),
    )
    for path in paths:
        polygon(draw, shape(path, offset), color)


def shell(draw, shape, color, offset, width):
    ring = rounded([(-34, -2), (-18, -28), (15, -28),
                    (34, -4), (19, 26), (-15, 28)], 0.21)
    line(draw, shape(ring + [ring[0]], offset), color, width)
    center = [(-15, -2), (-7, -14), (9, -14), (17, -2), (9, 13), (-7, 14)]
    line(draw, shape(center + [center[0]], offset), color, width * 0.65)
    for a, b in zip(center, [(-31, -2), (-16, -25), (14, -25),
                             (31, -4), (17, 23), (-14, 25)]):
        line(draw, shape([a, b], offset), color, width * 0.55)


def wind(draw, shape, color, offset, width):
    upper = bezier((-37, 1), ((-25, -15), (-7, -27), (10, -27)),
                   ((28, -27), (29, -6), (16, -7)),
                   ((9, -8), (9, -15), (16, -16)))
    lower = bezier((-35, 20), ((-17, 8), (1, 4), (14, 6)),
                   ((32, 9), (37, 1), (38, -8)),
                   ((43, 7), (34, 24), (20, 26)),
                   ((11, 28), (5, 23), (8, 18)))
    line(draw, shape(upper, offset), color, width)
    line(draw, shape(lower, offset), color, width)


def claws(draw, shape, color, offset, width):
    cut = bezier((-20, -25), ((-22, -12), (-28, 5), (-33, 18)),
                 ((-29, 20), (-15, 10), (-9, -3)),
                 ((-4, -13), (-7, -21), (-13, -26)),
                 ((-16, -28), (-19, -28), (-20, -25)))
    for dx, dy in ((-3, 3), (19, -1), (41, -5)):
        polygon(draw, shape([(x + dx, y + dy) for x, y in cut], offset), color)


SYMBOLS = (feather, shell, wind, claws)


def stone(family, tier):
    _, _, base, light, shade, groove = FAMILIES[family]
    canvas = Image.new("RGBA", (200 * SS, 200 * SS))
    if tier == 1:
        silhouette = [(9, 132), (20, 112), (20, 90), (39, 60),
                      (67, 50), (79, 37), (94, 31), (127, 46),
                      (136, 59), (173, 71), (178, 98), (190, 116),
                      (191, 132), (179, 154), (164, 158), (148, 174),
                      (113, 181), (96, 172), (68, 167), (52, 175), (21, 164)]
        faces = (
            (light, [(13, 94), (37, 55), (65, 46), (77, 33), (96, 25),
                     (83, 70), (50, 96), (40, 118)]),
            (shade, [(118, 126), (139, 94), (160, 61), (193, 74), (199, 170),
                     (113, 194), (95, 170), (64, 167), (48, 177), (19, 171),
                     (36, 137), (52, 134)]),
            (base, [(118, 126), (157, 156), (166, 124), (190, 114),
                    (183, 62), (155, 59), (139, 94)]),
        )
        edge = [(31, 83), (45, 63), (71, 54)]
        center, scale, bevel, weight = (86, 99), 1.0, 3.5, 10
    else:
        silhouette = [(100, 7), (126, 23), (159, 49), (176, 70),
                      (184, 91), (190, 111), (183, 132), (169, 153),
                      (136, 180), (102, 194), (78, 185), (54, 169),
                      (30, 146), (16, 123), (12, 109), (22, 77), (36, 54), (67, 28)]
        faces = (
            (shade, [(100, 3), (143, 30), (179, 60), (198, 111),
                     (187, 157), (103, 201), (58, 181), (15, 142),
                     (4, 109), (35, 94), (70, 123), (97, 149),
                     (142, 109), (148, 61), (112, 44)]),
            (base, [(147, 59), (178, 62), (172, 108), (134, 148),
                    (102, 193), (97, 149), (143, 108)]),
            (light, [(100, 8), (123, 22), (148, 59), (65, 60), (22, 78),
                     (35, 55), (65, 31)]),
            (base, [(65, 60), (148, 59), (143, 109), (97, 149), (46, 123)]),
        )
        edge = [(35, 64), (57, 44), (81, 29)]
        center, scale, bevel, weight = (96, 99), 1.06, 2.5, 9.5

    perimeter = rounded(silhouette, 0.25 if tier == 1 else 0.18)
    draw = ImageDraw.Draw(canvas)
    polygon(draw, perimeter, base)
    for fill, face in faces:
        polygon(draw, face, fill)
    outside = Image.new("L", canvas.size)
    polygon(ImageDraw.Draw(outside), perimeter, 255)
    canvas.putalpha(outside)
    draw = ImageDraw.Draw(canvas)
    line(draw, perimeter + [perimeter[0]], OUTLINE, 8)
    line(draw, edge, EDGE, 4 if tier == 1 else 5)

    def shape(points, offset):
        cx, cy = center
        return [(cx + x * scale, cy + y * scale + offset) for x, y in points]

    symbol = SYMBOLS[family]
    symbol(draw, shape, light, bevel, weight)
    symbol(draw, shape, groove, 0, weight)
    return canvas.crop(canvas.getchannel("A").getbbox())


def strip_cells(path, columns):
    strip = Image.open(path).convert("RGBA")
    cells = []
    for index in range(columns):
        frame = strip.crop((round(strip.width * index / columns), 0,
                            round(strip.width * (index + 1) / columns), strip.height))
        box = frame.getchannel("A").point(lambda alpha: 255 if alpha >= 32 else 0).getbbox()
        assert box and box[0] > 0 and box[2] < frame.width, (path, index, box)
        cells.append(frame.crop(box))
    return cells


def label(draw, at, value, size=18, bold=False, fill=INK, anchor="lm"):
    face = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    draw.text(at, value, font=ImageFont.truetype(str(FONTS / face), size),
              fill=fill, anchor=anchor)


def put(board, icon, x, y, size):
    w, h = icon.size
    scale = size / max(w, h)
    sprite = icon.resize((round(w * scale), round(h * scale)), Image.Resampling.LANCZOS)
    board.alpha_composite(sprite, (x - sprite.width // 2, y - sprite.height // 2))


def draw_sheet():
    silver = strip_cells(ENHANCE / "nguyen-ban-imagegen-v2.png", 5)[0]
    rainbow = strip_cells(ENHANCE / "nguyen-ban-imagegen-v3-c4-c5.png", 2)[1]
    previous = strip_cells(HERE / "doi-chieu-s-stone.png", 4)
    stones = [stone(index, tier) for index in range(4) for tier in (1, 5)]
    board = Image.new("RGBA", (1872, 842), "#fffdf8")
    draw = ImageDraw.Draw(board)
    centers = [278 + 208 * index for index in range(8)]

    label(draw, (32, 49), "Đá Hợp thành", 38, True)
    label(draw, (1840, 49), "SD-11 · Cổng A", 21, True, MUTED, "rm")
    draw.line((32, 79, 1840, 79), fill="#dcd6c8")

    for index, (name, stat, color, *_) in enumerate(FAMILIES):
        x = (centers[2 * index] + centers[2 * index + 1]) // 2
        draw.line((x - 22, 95, x + 22, 95), fill=color, width=4)
        label(draw, (x, 119), name, 23, True, anchor="mm")
        label(draw, (x, 146), f"{stat} · {color}", 15, fill=MUTED, anchor="mm")
        for column, tier in ((2 * index, 1), (2 * index + 1, 5)):
            label(draw, (centers[column], 176), f"C{tier}", 16, True, anchor="mm")

    for y, size, background, subtitle in (
        (286, 192, None, "Chi tiết"),
        (428, 56, None, ""),
        (487, 32, None, ""),
        (540, 19, HUD, "Nền HUD"),
        (594, 19, PAPER, "Nền Túi"),
    ):
        if background:
            draw.rounded_rectangle((24, y - 23, 1848, y + 23), 7, fill=background)
        elif size < 192:
            draw.line((32, y - 31, 1840, y - 31), fill="#eae3d5")
        color = "#eff8ed" if background == HUD else INK
        label(draw, (40, y - 8 if subtitle else y), f"{size} px", 17, True, color)
        if subtitle:
            label(draw, (40, y + 12), subtitle, 14, fill=color)
        for x, icon in zip(centers, stones):
            put(board, icon, x, y, size)

    draw.line((32, 634, 1840, 634), fill="#dcd6c8")
    label(draw, (40, 653), "Hợp thành  /  Cường hóa", 18, True)
    label(draw, (1840, 653), "Đối chiếu cùng cấp · Cường hóa lượt 3 đã duyệt", 15,
          fill=MUTED, anchor="rm")
    for y, size, spacing in ((698, 56, 37), (750, 19, 17)):
        if size == 19:
            draw.rounded_rectangle((24, y - 18, 1848, y + 18), 6, fill=PAPER)
        label(draw, (40, y), f"{size} px", 17, True)
        for index, (x, icon) in enumerate(zip(centers, stones)):
            put(board, icon, x - spacing, y, size)
            put(board, (silver, rainbow)[index % 2], x + spacing, y, size)

    draw.line((32, 776, 1840, 776), fill="#eae3d5")
    label(draw, (40, 800), "Icon hiện tại", 17, True)
    label(draw, (40, 821), "Godot · S.stone", 14, fill=MUTED)
    for index, icon in enumerate(previous):
        put(board, icon, (centers[2 * index] + centers[2 * index + 1]) // 2, 809, 46)
    board.convert("RGB").save(HERE / "cong-a-da-hop-thanh.png", optimize=True)


if __name__ == "__main__":
    draw_sheet()
