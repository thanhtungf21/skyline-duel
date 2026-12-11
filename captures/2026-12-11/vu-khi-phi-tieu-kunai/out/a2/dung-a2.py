"""Dựng bốn tờ duyệt A2 Phi Tiêu (dáng B): vũ khí, đạn + vệt, nổ + hố, nhịp Pow.

Sprite kunai và shuriken lấy từ A1 (ImageGen, đã duyệt). Nền Bến Mây và hố lấy từ Godot (`chup-nen.gd`).
Vệt xé gió, chớp, vết chém, bụi, khói và mọi nhãn vẽ bằng Pillow: không có ảnh AI mới trong A2.
Chạy: python3 captures/2026-12-11/vu-khi-phi-tieu-kunai/out/a2/dung-a2.py (từ gốc repo).
"""
import importlib.util
import json
import math
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

OUT = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("a1", OUT.parent / "a1/dung-to.py")
a1 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(a1)
a1.SHURIKEN = 20  # A1 đã duyệt B kèm mặc định: shuriken đeo và cầm ~20 px (0,6 H) ở 960×540.

read, fit, put, label, panel, font = a1.read, a1.fit, a1.put, a1.label, a1.panel, a1.font
BG, CARD, WELL, INK, MUTED, GOLD = a1.BG, a1.CARD, a1.WELL, a1.INK, a1.MUTED, a1.GOLD
RESAMPLE = Image.Resampling.LANCZOS
SC = 1.5  # hệ sân 1440×810 so với lưới 960×540
MAP = json.loads((OUT / "nguon/ben-may.json").read_text())
IMPACT = tuple(MAP["impact"])
TARGET = tuple(MAP["target"])
CRATER, REACH = MAP["standard"]["crater"], MAP["standard"]["radius"]
WHITE, CREAM, DUST = (255, 255, 255), (255, 243, 196), (221, 171, 121)
RPS = 2.5  # vòng/giây của shuriken Pow
STEP_HZ, FPS = 25, 60
LAUNCH = (31, -17)  # điểm nhả theo luật, từ chân ở lưới 960×540
FIST = tuple(a1.P2_THROW["fist_from_feet"])


@lru_cache
def sprites():
    kunai, star = a1.cutout("b")
    return kunai, star


@lru_cache
def scene(kind="ben-may"):
    return read(OUT / f"nguon/{kind}.png")


def rgba(color, alpha):
    return (*color, max(0, min(255, round(alpha))))


def fx(size, painter, ss=4):
    """Vẽ lớp hiệu ứng ở độ phân giải ss lần rồi thu về, để nét mảnh mượt."""
    layer = Image.new("RGBA", (size[0] * ss, size[1] * ss))
    painter(ImageDraw.Draw(layer), ss)
    return layer.resize(size, RESAMPLE)


def taper(draw, ss, points, width, color, alpha, *, tail=0.0):
    """Vệt nhọn dần: points từ đầu (rộng) về đuôi (nhọn), alpha giảm dọc vệt."""
    n = len(points) - 1
    for i in range(n):
        t0, t1 = i / n, (i + 1) / n
        w0, w1 = width * (1 - t0) + tail, width * (1 - t1) + tail
        (x0, y0), (x1, y1) = points[i], points[i + 1]
        dx, dy = x1 - x0, y1 - y0
        length = math.hypot(dx, dy) or 1
        nx, ny = -dy / length, dx / length
        quad = [(x0 + nx * w0 / 2, y0 + ny * w0 / 2), (x1 + nx * w1 / 2, y1 + ny * w1 / 2),
                (x1 - nx * w1 / 2, y1 - ny * w1 / 2), (x0 - nx * w0 / 2, y0 - ny * w0 / 2)]
        draw.polygon([(x * ss, y * ss) for x, y in quad], fill=rgba(color, alpha * (1 - (t0 + t1) / 2) ** 1.3))


def heading_path(point, heading, length, count=14, bend=0.0):
    """Điểm lùi về sau theo hướng bay (đạn bay vòng cung nên hơi cong theo `bend`)."""
    hx, hy = math.cos(heading), math.sin(heading)
    out = []
    for i in range(count + 1):
        u = length * i / count
        out.append((point[0] - hx * u + bend * u * u * 0.01 * -hy * -1, point[1] - hy * u + bend * u * u * 0.01 * hx * -1))
    return out


def kunai_trail(size, point, heading, scale):
    """Vệt trắng mảnh nhọn dần cộng 3 sợi gió song song ngắn."""
    def paint(draw, ss):
        path = heading_path(point, heading, 46 * scale)
        taper(draw, ss, path, 3.2 * scale, WHITE, 215, tail=0.0)
        hx, hy = math.cos(heading), math.sin(heading)
        nx, ny = -hy, hx
        for offset, span, alpha in ((-4.6, 24, 150), (4.2, 30, 135), (0.0, 56, 70)):
            start = (point[0] - hx * 9 * scale + nx * offset * scale, point[1] - hy * 9 * scale + ny * offset * scale)
            sub = heading_path(start, heading, span * scale, 8)
            taper(draw, ss, sub, 1.25 * scale, (234, 244, 255), alpha)
    return fx(size, paint)


def star_trail(size, point, heading, scale, angle_deg, spin_sign, radius):
    """Lõi vệt trắng ngả vàng nhẹ phía sau và bốn cung xoáy kéo ra từ bốn mũi cánh."""
    def paint(draw, ss):
        path = heading_path(point, heading, 70 * scale)
        taper(draw, ss, path, radius * 1.15, CREAM, 130, tail=0.0)
        taper(draw, ss, path, radius * 0.45, WHITE, 190, tail=0.0)
        for blade in range(4):
            tip = math.radians(angle_deg + 90 * blade)
            for k in range(14):
                u0, u1 = k / 14, (k + 1) / 14
                a0 = tip - spin_sign * math.radians(70) * u0
                a1_ = tip - spin_sign * math.radians(70) * u1
                r = radius * (1.02 - 0.12 * u0)
                p0 = (point[0] + math.cos(a0) * r, point[1] + math.sin(a0) * r)
                p1 = (point[0] + math.cos(a1_) * r, point[1] + math.sin(a1_) * r)
                alpha = 235 * (1 - u0) ** 1.4
                draw.line([(p0[0] * ss, p0[1] * ss), (p1[0] * ss, p1[1] * ss)],
                          fill=rgba(WHITE if k < 5 else CREAM, alpha), width=max(1, round((2.8 * scale) * (1 - u0 * 0.7) * ss)))
    return fx(size, paint)


def place(canvas, sprite, point, span, rotation=0.0, flip=False):
    """Đặt sprite với cạnh lớn nhất `span` px, xoay `rotation` độ theo chiều kim đồng hồ trên màn hình."""
    work = ImageOps.mirror(sprite) if flip else sprite
    work = fit(work, span)
    if rotation:
        work = work.rotate(-rotation, Image.Resampling.BICUBIC, expand=True)
    put(canvas, work, point)


def draw_kunai(canvas, point, heading, span):
    kunai, _ = sprites()
    work = fit(kunai, span).rotate(-math.degrees(heading), Image.Resampling.BICUBIC, expand=True)
    put(canvas, work, point)


def draw_star(canvas, point, span, angle, left=False):
    """Bay sang trái: lật sprite (cánh cong đổi chiều) và quay ngược chiều. Mũi cánh luôn dẫn đầu."""
    _, star = sprites()
    place(canvas, star, point, span, -angle if left else angle, flip=left)


def flight(canvas, kind, point, heading, scale, angle=0.0, *, trail=True):
    """Vẽ một đạn đang bay: vệt rồi sprite. kind: 'kunai' | 'star'. scale: px màn hình trên 1 đơn vị lưới 960."""
    left = math.cos(heading) < 0
    if kind == "kunai":
        if trail:
            canvas.alpha_composite(kunai_trail(canvas.size, point, heading, scale))
        draw_kunai(canvas, point, heading, 14 * scale)
    else:
        span = 25 * scale
        if trail:
            canvas.alpha_composite(star_trail(canvas.size, point, heading, scale, -angle if left else angle,
                                              -1 if left else 1, span * 0.46))
        draw_star(canvas, point, span, angle, left)


def mark(im, at, caption, *, color=GOLD, side="r", size=13, dot=5):
    draw = ImageDraw.Draw(im)
    x, y = at
    draw.ellipse((x - dot, y - dot, x + dot, y + dot), outline=color, width=2)
    draw.line((x - dot - 3, y, x + dot + 3, y), fill=color)
    draw.line((x, y - dot - 3, x, y + dot + 3), fill=color)
    dx = {"r": dot + 8, "l": -dot - 8, "u": 0, "d": 0}[side]
    dy = {"u": -dot - 8, "d": dot + 8, "r": -7, "l": -7}[side]
    anchor = {"r": "la", "l": "ra", "u": "md", "d": "ma"}[side]
    label(im, (x + dx, y + dy), caption, size, color, anchor=anchor)


def feet_crop(layer, zoom, left, x0, x1, y0, y1):
    """Cắt lớp nhân vật theo khung tính bằng đơn vị lưới 960 từ chân; trả ảnh cắt và hàm đổi điểm (dx, dy)."""
    fx_, fy_ = 56 * zoom, 67 * zoom
    if left:
        cx = layer.width - fx_
        box = (cx - x1 * zoom, fy_ + y0 * zoom, cx - x0 * zoom, fy_ + y1 * zoom)
    else:
        box = (fx_ + x0 * zoom, fy_ + y0 * zoom, fx_ + x1 * zoom, fy_ + y1 * zoom)
    box = tuple(round(v) for v in box)
    crop = layer.crop(box)

    def to_px(dx, dy):
        x = (layer.width - fx_ - dx * zoom) if left else (fx_ + dx * zoom)
        return x - box[0], fy_ + dy * zoom - box[1]
    return crop, to_px


CROPS = {0: (-28, 28, -60, 4), 1: (-28, 28, -42, 4), 2: (-26, 50, -50, 4), 3: (-26, 50, -50, 4)}


# ───────── Tờ 1 · vũ khí ─────────
def sheet_weapon():
    kunai, star = sprites()
    W, H_ = 1700, 1560
    im = Image.new("RGBA", (W, H_), BG)
    label(im, (26, 18), "Phi Tiêu · A2 · Vũ khí, đeo lưng và cầm ném", 32, bold=True)
    label(im, (26, 62), "Dáng B Cánh liềm đã duyệt · shuriken đeo và cầm 20 px (0,6 H) · kunai 14 px (0,42 H)", 16, MUTED)

    panel(im, (24, 100, 1676, 410))
    label(im, (44, 112), "Hai vật đứng riêng", 20, bold=True)
    put(im, fit(star, 250), (210, 262))
    put(im, fit(kunai, 330), (620, 262))
    a1.span(im, 210, 398, 250, "shuriken 20 px · 0,6 H (đeo, cầm)")
    a1.span(im, 620, 398, 330, "kunai 14 px · 0,42 H")
    label(im, (860, 126), "Quy ước chiều cong và xoay", 18, GOLD, bold=True)
    for i, line in enumerate((
            "• Mũi cánh dẫn đầu khi quay thuận chiều kim đồng hồ (sprite gốc).",
            "• Bay sang phải: sprite gốc, quay thuận chiều kim đồng hồ.",
            "• Bay sang trái: lật sprite, quay ngược chiều. Mũi cánh vẫn dẫn đầu.",
            "• Đeo lưng và cầm: lật cả sprite cùng nhân vật như mọi món khác.",
            "• Kunai không xoay, mũi dọc theo tiếp tuyến đường bay.",
            "• Cỡ bay: kunai 14 px, shuriken 25 px (0,76 H, ~1,25 lần cỡ đeo).")):
        label(im, (860, 164 + i * 32), line, 16, INK)

    poses = (("Đứng đeo", 0), ("Bò đeo", 1), ("Cầm kunai", 2), ("Cầm Pow (shuriken)", 3))
    points = {
        0: ((-12, -22, "điểm đeo shuriken"), (-7, -20, "kunai cài dây")),
        1: ((-16, -13, "điểm đeo shuriken"), (-11, -11, "kunai cài dây")),
        2: ((FIST[0], FIST[1], "điểm nắm"), (LAUNCH[0], LAUNCH[1], "điểm nhả (31; −17)")),
        3: ((FIST[0], FIST[1], "điểm nắm"), (LAUNCH[0], LAUNCH[1], "điểm nhả (31; −17)")),
    }
    zoom = 4.5
    top = 430
    panel(im, (24, top, 1676, top + 700))
    label(im, (44, top + 12), "Tư thế P2 · hai hướng · mốc từ chân ở lưới 960×540", 20, bold=True)
    for index, (name, pose) in enumerate(poses):
        col, row = index % 2, index // 2
        bx = 44 + col * 820
        by = top + 50 + row * 322
        label(im, (bx, by), name, 18, GOLD, bold=True)
        legend = "   ".join(f"{i + 1} {p[2]}" for i, p in enumerate(points[pose]))
        label(im, (bx + 230, by + 3), legend, 13, MUTED)
        for hand, left in enumerate((False, True)):
            layer, _, _ = a1.actor("b", 0.5, pose, zoom, left)
            crop, to_px = feet_crop(layer, zoom, left, *CROPS[pose])
            ox, oy = bx + hand * 400, by + 28
            tile = Image.new("RGBA", crop.size, WELL)
            tile.alpha_composite(crop)
            im.alpha_composite(tile, (ox, oy))
            label(im, (ox + 8, oy + 6), "trái" if left else "phải", 13, INK, bold=True)
            for i, (dx, dy, _) in enumerate(points[pose]):
                x, y = to_px(dx, dy)
                draw = ImageDraw.Draw(im)
                draw.ellipse((ox + x - 9, oy + y - 9, ox + x + 9, oy + y + 9), fill="#142331", outline=GOLD, width=2)
                label(im, (ox + x, oy + y - 1), str(i + 1), 13, GOLD, bold=True, anchor="mm")
    label(im, (44, top + 676), "Tay vẽ nắm bầu tròn đặt đúng tâm nắm P2; cẳng tay và nhịp do rig thật ở cổng B. "
          "Đứng đeo ghép thân chính diện với đầu ngang (ma-nơ-canh chuẩn chưa có thân ngang đứng).", 13, MUTED)

    # cỡ chơi
    panel(im, (24, 1150, 1676, 1540))
    label(im, (44, 1162), "Đúng cỡ chơi trên Bến Mây (nhân vật đứng đeo, bò đeo, cầm Pow)", 20, bold=True)
    bg = scene()
    for i, (lab, zoom_, w, h) in enumerate((("960×540 (×2)", 1.0, 960, 540), ("640×360 (×3)", 2 / 3, 640, 360))):
        scaled = bg.resize((w, h), RESAMPLE)
        box = (150, 340, 150 + 180, 340 + 70) if w == 960 else (100, 227, 100 + 180, 227 + 70)
        small = scaled.crop(box)
        for j, pose in enumerate((0, 1, 3)):
            layer, _, _ = a1.actor("b", 0.5, pose, zoom_, False)
            put(small, layer, (28 + j * 56, 62), (0.5, 0.84))
        factor = 2 if w == 960 else 3
        tile = small.resize((small.width * factor, small.height * factor), Image.Resampling.NEAREST)
        im.alpha_composite(tile, (44 + i * 560, 1206))
        label(im, (44 + i * 560, 1206 + tile.height + 8), lab, 14, MUTED)
    kx, ky = 1190, 1206
    label(im, (kx, ky - 4), "Đạn, cỡ chơi ×4", 16, GOLD, bold=True)
    for j, (lab, sc) in enumerate((("960×540", 1.0), ("640×360", 2 / 3))):
        tile = Image.new("RGBA", (110, 30), (51, 112, 168, 255))
        put(tile, fit(kunai, 14 * sc), (22, 15))
        put(tile, fit(star, 25 * sc), (80, 15))
        tile = tile.resize((440, 120), Image.Resampling.NEAREST)
        im.alpha_composite(tile, (kx, ky + 28 + j * 150))
        label(im, (kx, ky + 152 + j * 150), f"{lab}: kunai {round(14 * sc)} px · shuriken {round(25 * sc)} px", 13, MUTED)
    im.convert("RGB").save(OUT / "phi-tieu-vu-khi.png", optimize=True)


# ───────── Tờ 2 · đạn + vệt ─────────
def sheet_bullet():
    W, H_ = 1700, 1580
    im = Image.new("RGBA", (W, H_), BG)
    label(im, (26, 18), "Phi Tiêu · A2 · Đạn và vệt xé gió", 32, bold=True)
    label(im, (26, 62), "Thường: kunai trắng, bám hướng, không xoay · Pow: một shuriken xoay, vệt trắng ngả vàng nhẹ #fff3c4", 16, MUTED)

    panel(im, (24, 100, 836, 560))
    panel(im, (864, 100, 1676, 560))
    label(im, (44, 112), "Thường · kunai (×6 so với cỡ chơi)", 19, bold=True)
    label(im, (884, 112), "Pow · shuriken, một viên (×6)", 19, bold=True)
    sky = scene().crop((300, 40, 780, 290)).resize((780, 406), RESAMPLE).crop((0, 0, 780, 400))
    for x0 in (36, 876):
        im.alpha_composite(sky, (x0, 150))
    big = Image.new("RGBA", (780, 400))
    flight(big, "kunai", (560, 200), math.radians(-18), 6.0)
    im.alpha_composite(big, (36, 150))
    big2 = Image.new("RGBA", (780, 400))
    flight(big2, "star", (560, 190), math.radians(-18), 6.0, angle=20)
    im.alpha_composite(big2, (876, 150))
    label(im, (44, 532), "Lõi trắng nhọn dần, ba sợi gió song song ngắn · lõi #ffffff, gió #eaf4ff", 13, MUTED)
    label(im, (884, 532), "Lõi #fff3c4 và bốn cung xoáy kéo từ bốn mũi cánh, ngược chiều quay", 13, MUTED)

    panel(im, (24, 580, 1676, 900))
    label(im, (44, 592), f"Pha xoay của shuriken · {RPS:g} vòng/giây · hình lặp mỗi 90° (bốn cánh)", 19, bold=True)
    label(im, (44, 622), "Trái: 4 pha cách đều 22,5° trong một chu kỳ.   Phải: 8 bước liên tiếp ở nhịp luật 25 Hz, mỗi bước quay 36°.", 14, MUTED)
    for i in range(4):
        cell = Image.new("RGBA", (180, 180), WELL)
        flight(cell, "star", (90, 90), 0.0, 4.2, angle=22.5 * i, trail=False)
        im.alpha_composite(cell, (44 + i * 200, 650))
        label(im, (134 + i * 200, 836), f"{22.5 * i:g}°", 14, anchor="ma")
    for i in range(8):
        cell = Image.new("RGBA", (104, 104), WELL)
        flight(cell, "star", (52, 52), 0.0, 2.4, angle=36 * i, trail=False)
        im.alpha_composite(cell, (860 + i * 100, 650))
        label(im, (912 + i * 100, 756), f"{36 * i % 360}°", 12, MUTED, anchor="ma")
    label(im, (860, 790), "Bước 36° nhỏ hơn 45° (nửa chu kỳ) nên hướng quay không bị đọc ngược.", 14, GOLD)
    label(im, (860, 816), "Quay thuận chiều kim đồng hồ, mũi cánh dẫn đầu.", 14, MUTED)

    panel(im, (24, 920, 836, 1210))
    label(im, (44, 932), "Chọn tốc độ xoay (4 cánh, chu kỳ 90°)", 19, bold=True)
    for c, (x, t) in enumerate(((44, "vòng/s"), (160, "°/bước 25 Hz"), (330, "°/khung 60 Hz"), (500, "kết luận"))):
        label(im, (x, 970), t, 14, GOLD, bold=True)
    for r, rps in enumerate((1.5, 2.0, RPS, 3.1, 4.0)):
        y = 1000 + r * 34
        s25, s60 = 360 * rps / STEP_HZ, 360 * rps / FPS
        verdict = "chậm, nhìn lờ đờ" if rps < 2.0 else ("tốt" if s25 < 40 else ("sát ngưỡng 45°" if s25 < 45 else "alias: quay ngược"))
        if rps == RPS:
            verdict = "chọn · mượt, còn dư 9°"
        for x, v in zip((44, 160, 330, 500), (f"{rps:g}", f"{s25:.1f}", f"{s60:.1f}", verdict)):
            label(im, (x, y), v, 14, GOLD if rps == RPS else INK)
    label(im, (44, 1180), "Góc xoay tính theo thời gian hiển thị, không theo bước luật.", 13, MUTED)

    panel(im, (864, 920, 1676, 1210))
    label(im, (884, 932), "Hai hướng bay (cỡ 960 trên sân 1440)", 19, bold=True)
    sky2 = scene().crop((100, 150, 500, 290)).resize((780, 273))
    cell = Image.new("RGBA", (780, 190))
    cell.alpha_composite(sky2.crop((0, 0, 780, 190)))
    flight(cell, "kunai", (170, 100), math.radians(-12), 4.2)
    flight(cell, "kunai", (420, 100), math.radians(-168), 4.2)
    flight(cell, "star", (640, 100), math.radians(-12), 4.2, angle=10)
    im.alpha_composite(cell, (876, 970))
    flight(Image.new("RGBA", (10, 10)), "kunai", (5, 5), 0.0, 1.0)
    label(im, (884, 1170), "Bay phải: sprite gốc, quay thuận · bay trái: lật sprite, quay ngược chiều.", 13, MUTED)

    panel(im, (24, 1230, 1676, 1560))
    label(im, (44, 1242), "Đọc ở 640×360 (trái: cỡ thật · phải: phóng ×2)", 19, bold=True)
    base = scene().resize((640, 360), RESAMPLE)
    tile = Image.new("RGBA", (320, 100))
    tile.alpha_composite(base.crop((60, 190, 380, 290)))
    for kind, pt, head_, ang in (("kunai", (60, 62), -18, 0), ("kunai", (150, 45), -32, 0),
                                 ("star", (225, 52), -18, 30), ("star", (290, 70), -14, 70)):
        flight(tile, kind, pt, math.radians(head_), 2 / 3, angle=ang)
    im.alpha_composite(tile, (44, 1290))
    im.alpha_composite(tile.resize((640, 200), Image.Resampling.NEAREST), (400, 1290))
    label(im, (44, 1500), "Kunai ~9 px, shuriken ~17 px. Vệt trắng vẫn tách khỏi nền mây và nền mái.", 14, MUTED)
    label(im, (44, 1528), "Phần đạn chỉ có vệt và hình bóng; khía và lỗ vòng của kunai không đọc được ở cỡ này.", 14, MUTED)
    im.convert("RGB").save(OUT / "phi-tieu-dan.png", optimize=True)


# ───────── Tờ 3 · nổ + hố ─────────
def burst(draw, ss, center, progress, power, direction):
    """Chớp xẹt → vết chém → bụi → khói. progress 0..1."""
    cx, cy = center
    k = 2.1 if power else 1.9
    if progress < 0.3:
        u = progress / 0.3
        rays = 9 if power else 6
        for i in range(rays):
            a = direction + math.pi + (i - (rays - 1) / 2) * 0.40
            length = (13 + 10 * u) * k
            draw.line([(cx * ss, cy * ss), ((cx + math.cos(a) * length) * ss, (cy + math.sin(a) * length) * ss)],
                      fill=rgba(WHITE, 255 - 60 * u), width=round(1.8 * k * ss))
        draw.ellipse(((cx - 5 * k) * ss, (cy - 5 * k) * ss, (cx + 5 * k) * ss, (cy + 5 * k) * ss), fill=rgba(CREAM, 240))
    if 0.2 <= progress < 0.7:
        u = (progress - 0.2) / 0.5
        a = 1 - u
        reach = (14 + 7 * u) * k
        angles = (-math.pi / 2 + 0.62, -math.pi / 2 - 0.62) if power else (-math.pi / 2 + 0.55, -math.pi / 2 - 0.55)
        for ang in angles:
            if power:
                p0 = (cx - math.cos(ang) * reach, cy - math.sin(ang) * reach)
            else:
                p0 = (cx, cy)
            p1 = (cx + math.cos(ang) * reach, cy + math.sin(ang) * reach)
            draw.line([(p0[0] * ss, p0[1] * ss), (p1[0] * ss, p1[1] * ss)], fill=rgba(CREAM, 200 * a), width=round(3.6 * k * ss))
            draw.line([(p0[0] * ss, p0[1] * ss), (p1[0] * ss, p1[1] * ss)], fill=rgba(WHITE, 255 * a), width=round(1.6 * k * ss))
    if progress >= 0.35:
        u = (progress - 0.35) / 0.65
        for i in range(-3, 4):
            ang = -math.pi / 2 + i * 0.36
            r = (6 + 14 * u) * k
            px, py = cx + math.cos(ang) * r, cy + math.sin(ang) * r * 0.8 - 6 * u * (1 - abs(i) / 4) * k
            size = (1.6 - 1.0 * u) * k
            draw.rectangle([(px - size) * ss, (py - size) * ss, (px + size) * ss, (py + size) * ss], fill=rgba(DUST, 235 * (1 - u)))
    if progress >= 0.6:
        u = (progress - 0.6) / 0.4
        for i in range(-2, 3):
            px = cx + i * 4.5 * k
            py = cy - 6 * k - 10 * u * k - abs(i) * 1.5
            r = (3.2 + 4.4 * u) * k
            draw.ellipse(((px - r) * ss, (py - r) * ss, (px + r) * ss, (py + r) * ss), fill=rgba((244, 240, 228), 140 * (1 - u)))


def crop_scene(kind, box, zoom):
    return scene(kind).crop(box).resize((round((box[2] - box[0]) * zoom), round((box[3] - box[1]) * zoom)), RESAMPLE)


def sheet_blast():
    box = (96, 459, 316, 619)
    zoom = 2.0
    cell = (round(220 * zoom), round(160 * zoom))
    W = 24 + 5 * (cell[0] + 12) + 12
    H_ = 130 + 2 * (cell[1] + 70) + 560
    im = Image.new("RGBA", (W, H_), BG)
    label(im, (26, 18), "Phi Tiêu · A2 · Chạm, vết chém và hố", 32, bold=True)
    label(im, (26, 62), f"Nền và hố do Godot dựng (Bến Mây, hố tròn bán kính {CRATER:g}, tầm sát thương {REACH:g}). Hiệu ứng vẽ bằng Pillow.", 16, MUTED)
    names = ("Chớp xẹt", "Vết chém", "Mảnh bụi", "Khói tan", "Hố còn lại")
    progress = (0.1, 0.4, 0.62, 0.9)
    for row, (title, power) in enumerate((("Thường · kunai · vết V · 0,40 s", False), ("Pow · shuriken · vết X, hiệu ứng lớn hơn · 0,55 s", True))):
        top = 100 + row * (cell[1] + 70)
        label(im, (26, top), title, 20, GOLD, bold=True)
        for col in range(5):
            x = 24 + col * (cell[0] + 12)
            y = top + 32
            tile = crop_scene("ben-may-ho" if col == 4 else "ben-may", box, zoom)
            if col < 4:
                ix, iy = (IMPACT[0] - box[0]) * zoom, (IMPACT[1] - box[1]) * zoom
                tile.alpha_composite(fx(tile.size, lambda d, ss, p=progress[col]: burst(d, ss, (ix, iy), p, power, math.radians(-30))))
            actor_layer, _, _ = a1.actor("b", 0.5, 0, 1.5 * zoom)
            fx_, fy_ = (TARGET[0] - box[0]) * zoom, (TARGET[1] - box[1]) * zoom
            tile.alpha_composite(actor_layer, (round(fx_ - 56 * 1.5 * zoom), round(fy_ - 67 * 1.5 * zoom)))
            im.alpha_composite(tile, (x, y))
            label(im, (x + 8, y + 6), names[col], 15, INK, bold=True)
        label(im, (24, top + 32 + cell[1] + 6), "Hố giữ nguyên bán kính theo luật. Chỉ vết chém, bụi và khói đổi theo thường hoặc Pow.", 13, MUTED)

    top = 100 + 2 * (cell[1] + 70) + 6
    box2 = (56, 449, 356, 649)
    z2 = 2.4
    tile = crop_scene("ben-may-ho", box2, z2)
    tile.alpha_composite(fx(tile.size, lambda d, ss: _rings(d, ss, box2, z2)))
    actor_layer, _, _ = a1.actor("b", 0.5, 0, 1.5 * z2)
    fx_, fy_ = (TARGET[0] - box2[0]) * z2, (TARGET[1] - box2[1]) * z2
    tile.alpha_composite(actor_layer, (round(fx_ - 56 * 1.5 * z2), round(fy_ - 67 * 1.5 * z2)))
    label(im, (26, top), "Vòng bán kính theo luật (sân 1440×810)", 20, GOLD, bold=True)
    im.alpha_composite(tile, (24, top + 34))
    tx = 24 + tile.width + 30
    for i, line in enumerate((
            f"Vòng vàng: hố {CRATER:g}. Pow không đổi hố.",
            f"Vòng trắng: tầm sát thương {REACH:g}, giảm dần theo khoảng cách.",
            "Mục tiêu cách điểm chạm 15 px, nằm trong tầm, không rơi vì hố nhỏ.",
            "Pow khác thường chỉ ở hình hiển thị: vết X, bụi nhiều và khói to hơn.",
            "Mặt đất và hố là bản render Godot thật. Số trong luật không đổi.")):
        label(im, (tx, top + 80 + i * 34), line, 16, INK)
    im.convert("RGB").save(OUT / "phi-tieu-no-ho.png", optimize=True)


def _rings(draw, ss, box, zoom):
    cx, cy = (IMPACT[0] - box[0]) * zoom, (IMPACT[1] - box[1]) * zoom
    for radius, color, width in ((CRATER, (255, 225, 161), 3), (REACH, (255, 255, 255), 2)):
        r = radius * zoom
        draw.ellipse(((cx - r) * ss, (cy - r) * ss, (cx + r) * ss, (cy + r) * ss), outline=rgba(color, 230), width=width * ss)


# ───────── Tờ 4 · nhịp Pow ─────────
def hand_fist(layer, at, zoom):
    x, y = at
    rx, ry = 2.9 * zoom, 3.05 * zoom
    ImageDraw.Draw(layer).ellipse((x - rx, y - ry, x + rx, y + ry), fill="#a39c91", outline="#343536", width=max(1, round(0.65 * zoom)))


def pose_frame(zoom, weapon_painter):
    torso, head, feet = a1.mannequin(2, zoom)
    layer = Image.new("RGBA", torso.size)
    layer.alpha_composite(torso)
    layer.alpha_composite(head)

    def at(dx, dy):
        return feet[0] + dx * zoom, feet[1] + dy * zoom

    weapon_painter(layer, at)
    return layer


def _launch_streak(draw, ss, point, zoom, pow_):
    x, y = point
    a = math.radians(-38)
    for off, length, width, alpha in ((0, 34 if pow_ else 24, 4.0, 255), (-6, 18, 2.2, 190), (6, 18, 2.2, 190)):
        ox, oy = -math.sin(a) * off, math.cos(a) * off
        x0, y0 = x + ox - math.cos(a) * 8, y + oy - math.sin(a) * 8
        x1, y1 = x0 - math.cos(a) * length, y0 - math.sin(a) * length
        draw.line([(x0 * ss, y0 * ss), (x1 * ss, y1 * ss)], fill=rgba(WHITE if off == 0 else CREAM, alpha), width=round(width * ss))


def sheet_pow():
    zoom = 4.2
    ux0, ux1, uy0, uy1 = -26, 44, -58, 4
    cw, ch = round((ux1 - ux0) * zoom), round((uy1 - uy0) * zoom)
    cols = ("Đeo", "Rút / gỡ", "Giữ lực", "Nhả", "Bay", "Chạm", "Hố")
    gap = 12
    W = 24 + 4 * (cw + gap) + 12
    H_ = 100 + 4 * (ch + 62) + 280
    im = Image.new("RGBA", (W, H_), BG)
    label(im, (26, 18), "Phi Tiêu · A2 · Nhịp thao tác", 32, bold=True)
    label(im, (26, 62), "Hai hàng: bắn thường rút kunai, Pow gỡ shuriken lớn khỏi lưng · cùng điểm nhả (31; −17)", 16, MUTED)
    kunai, star = sprites()
    fist_px = None
    for r, (title, pow_) in enumerate((("Thường · kunai", False), ("Pow · shuriken", True))):
        for half in range(2):
            top = 100 + (r * 2 + half) * (ch + 62)
            if half == 0:
                label(im, (26, top), title, 22, GOLD, bold=True)
            idxs = range(0, 4) if half == 0 else range(4, 7)
            for slot, c in enumerate(idxs):
                x = 24 + slot * (cw + gap)
                y = top + 32
                tile = Image.new("RGBA", (cw, ch), CARD)
                span = (20 if pow_ else 14) * zoom

                def painter(layer, at, c=c, pow_=pow_, span=span):
                    if c == 1:
                        start = (-14, -13) if pow_ else (-7, -12)
                        mid = tuple(s + (f - s) * 0.55 for s, f in zip(start, FIST))
                        if pow_:
                            put(layer, fit(star.rotate(-25, Image.Resampling.BICUBIC, expand=True), span), at(*mid))
                        else:
                            put(layer, fit(kunai.rotate(-22, Image.Resampling.BICUBIC, expand=True), span), at(*mid), (0.42, 0.5))
                        hand_fist(layer, at(*mid), zoom)
                    if c == 2:
                        if pow_:
                            px, py = at(*FIST)
                            glow = fx(layer.size, lambda d, ss: d.ellipse(((px - 15 * zoom / 2) * ss, (py - 15 * zoom / 2) * ss,
                                                                          (px + 15 * zoom / 2) * ss, (py + 15 * zoom / 2) * ss),
                                                                         outline=rgba(CREAM, 170), width=2 * ss))
                            layer.alpha_composite(glow)
                            put(layer, fit(star.rotate(-14, Image.Resampling.BICUBIC, expand=True), span), at(*FIST), (0.38, 0.69))
                        else:
                            put(layer, fit(kunai, span), at(*FIST))
                        hand_fist(layer, at(*FIST), zoom)
                    if c == 3:
                        pt = at(*LAUNCH)
                        sprite = star.rotate(-40, Image.Resampling.BICUBIC, expand=True) if pow_ else kunai.rotate(-38, Image.Resampling.BICUBIC, expand=True)
                        put(layer, fit(sprite, span), pt)
                        layer.alpha_composite(fx(layer.size, lambda d, ss: _launch_streak(d, ss, pt, zoom, pow_)))
                        hand_fist(layer, at(*FIST), zoom)

                note = ""
                if c == 0:
                    layer, _, _ = a1.actor("b", 0.5, 0, zoom, False)
                    crop, _ = feet_crop(layer, zoom, False, -26, 44, -58, 4)
                    tile.alpha_composite(crop)
                    note = "shuriken sau lưng, kunai cài dây"
                elif c in (1, 2, 3):
                    layer = pose_frame(zoom, painter)
                    crop, _ = feet_crop(layer, zoom, False, ux0, ux1, uy0, uy1)
                    tile.alpha_composite(crop)
                    note = {1: "tay vươn ra sau gỡ shuriken" if pow_ else "tay rút kunai ở dây",
                            2: "xoay chậm trên tay 0,25 s" if pow_ else "giữ lực theo người chơi",
                            3: "xẹt dọc hướng ném"}[c]
                elif c == 4:
                    sky = scene().crop((260, 200, 560, 200 + round(300 * ch / cw))).resize((cw, ch), RESAMPLE)
                    tile.alpha_composite(sky)
                    path = [(34 + 45 * i, ch - 78 - (ch - 160) * math.sin(i / 5.0 * math.pi * 0.9)) for i in range(6)]
                    for i in (1, 3, 5):
                        a_ = path[min(i + 1, 5)]
                        b_ = path[max(i - 1, 0)]
                        head_ = math.atan2(a_[1] - b_[1], a_[0] - b_[0])
                        flight(tile, "star" if pow_ else "kunai", path[i], head_, 3.0, angle=36 * i, trail=(i == 5))
                    note = "mũi dẫn đầu · 2,5 vòng/s" if pow_ else "bám tiếp tuyến, không xoay"
                elif c == 5:
                    z_ = cw / 220
                    src = crop_scene("ben-may", (96, 459, 316, 459 + round(ch / z_)), z_)
                    tile.alpha_composite(src)
                    tile.alpha_composite(fx(tile.size, lambda d, ss: burst(d, ss, ((IMPACT[0] - 96) * z_, (IMPACT[1] - 459) * z_), 0.4, pow_, math.radians(-30))))
                    note = "vết X" if pow_ else "vết V"
                elif c == 6:
                    z_ = cw / 220
                    tile.alpha_composite(crop_scene("ben-may-ho", (96, 459, 316, 459 + round(ch / z_)), z_))
                    note = f"hố bán kính {CRATER:g}"
                im.alpha_composite(tile, (x, y))
                label(im, (x + 10, y + 8), f"{c + 1} · {cols[c]}", 16, INK, bold=True)
                label(im, (x + 10, y + ch - 26), note, 14, INK if c >= 4 else MUTED)
    top = 100 + 4 * (ch + 62)
    panel(im, (24, top, W - 24, top + 230))
    label(im, (44, top + 12), "Nhịp đề xuất (giây)", 20, GOLD, bold=True)
    for i, line in enumerate((
            "Thường: rút kunai 0,14 · giữ lực theo người chơi · ra đòn 0,10 · thu 0,18 (Nhanh 275, nhanh hơn nhịp chung 0,20).",
            "Pow: gỡ shuriken khỏi lưng 0,22 · xoay chậm trên tay 0,25 · ra đòn 0,10 · thu 0,22 rồi đeo lại.",
            "Điểm nhả chung (31; −17) từ chân ở lưới 960×540, khớp luật. Thời điểm phóng vẫn do luật quyết định.",
            "Pha thu: kunai cài lại dây, shuriken đeo lại đúng điểm đeo ở tờ vũ khí.")):
        label(im, (44, top + 52 + i * 38), line, 16, INK)
    im.convert("RGB").save(OUT / "phi-tieu-pow.png", optimize=True)


if __name__ == "__main__":
    sheet_weapon()
    sheet_bullet()
    sheet_blast()
    sheet_pow()
    print("Đã tạo bốn tờ A2.")
