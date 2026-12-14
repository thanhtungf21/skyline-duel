"""Tờ và GIF bản mẫu thô nhổm khi ném, từ khung của ghep.gd. Chạy: python3 -I ra-to.py"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
ZOOM, FEET, PIVOT = 4.0, (230.0, 300.0), (-8.75, 0.0)
RULE = (21.4, -8.6)
IDLE, CHARGE, FPS = 0.30, 0.80, 50.0
ROWS = [("that", 0, "Nằm (hiện tại)"), ("30", 30, "Nhổm 30°"), ("60", 60, "Nhổm 60°"), ("75", 75, "Nhổm 75°")]
KEYS = [(0.20, "Nằm"), (0.36, "Ngắm"), (0.50, "Lấy đà"), (1.00, "Giữ lực"), (1.12, "Nhả"),
        (1.20, "Theo đà"), (1.34, "Thu"), (1.58, "Nằm lại")]
BG = (29, 48, 64, 255)


def ease(u):
    u = min(1.0, max(0.0, u))
    return u * u * (3 - 2 * u)


def lift(t):
    if t < IDLE:
        return 0.0
    if t < IDLE + CHARGE:
        return ease((t - IDLE - 0.12) / 0.16)
    return 1.0 - ease((t - IDLE - CHARGE - 0.10) / 0.22)


def screen(local):
    return FEET[0] + local[0] * ZOOM, FEET[1] + local[1] * ZOOM


def turned(point, deg):
    a = -math.radians(deg)
    dx, dy = point[0] - PIVOT[0], point[1] - PIVOT[1]
    return PIVOT[0] + dx * math.cos(a) - dy * math.sin(a), PIVOT[1] + dx * math.sin(a) + dy * math.cos(a)


def frame(name, tag, top, i):
    t = i / FPS
    deg = top * lift(t)
    # Góc 0 lấy khung BattleRig thật (dáng nằm yên dùng tờ thân nằm riêng).
    source = "that" if deg < 0.01 else tag
    im = Image.open(os.path.join(HERE, "ghep", name, source, "%03d.png" % i)).convert("RGBA")
    out = Image.new("RGBA", im.size, BG)
    d = ImageDraw.Draw(out)
    d.line((40, FEET[1], 420, FEET[1]), fill=(90, 120, 130, 255), width=3)
    out.alpha_composite(im)
    d = ImageDraw.Draw(out)
    for point, colour in ((RULE, (255, 90, 90)), (turned(RULE, deg), (255, 225, 80))):
        x, y = screen(point)
        d.line((x - 7, y - 7, x + 7, y + 7), fill=colour, width=3)
        d.line((x - 7, y + 7, x + 7, y - 7), fill=colour, width=3)
    return out, deg


os.makedirs(os.path.join(HERE, "ra"), exist_ok=True)
title = ImageFont.truetype(FONT, 22)
small = ImageFont.truetype(FONT, 16)
for name, label in (("phi-cong", "Phi công nam"), ("nhan-gia", "Nhẫn Giả Gió")):
    count = len(os.listdir(os.path.join(HERE, "ghep", name, "that")))
    cw, ch = 240, 190
    sheet = Image.new("RGB", (170 + cw * len(KEYS), 100 + ch * len(ROWS)), (22, 36, 50))
    d = ImageDraw.Draw(sheet)
    d.text((14, 12), "Bản mẫu THÔ nhổm khi ném · %s · Lu Gạch · ×2" % label, font=title, fill=(255, 244, 218))
    d.text((14, 44), "Đỏ = điểm phóng hiện tại (21,4; −8,6) · vàng = điểm phóng khi nhổm. Ghép từ mảnh MB-19 thật, "
           "chưa vẽ lại.", font=small, fill=(200, 220, 230))
    for c, (t, text) in enumerate(KEYS):
        d.text((170 + c * cw + 8, 74), "%s · %d ms" % (text, round(t * 1000)), font=small, fill=(200, 220, 230))
    for r, (tag, top, text) in enumerate(ROWS):
        d.text((14, 100 + r * ch + 80), text, font=small, fill=(255, 225, 120) if top else (200, 220, 230))
        for c, (t, _) in enumerate(KEYS):
            im, deg = frame(name, tag, top, min(count - 1, round(t * FPS)))
            tile = im.crop((70, 60, 430, 340)).resize((cw - 6, ch - 6), Image.LANCZOS)
            sheet.paste(tile.convert("RGB"), (170 + c * cw, 100 + r * ch))
    sheet.save(os.path.join(HERE, "ra", "nhom-%s.png" % name))
    frames = []
    for i in range(count):
        row = Image.new("RGBA", (4 * 330, 300), (22, 36, 50, 255))
        rd = ImageDraw.Draw(row)
        for k, (tag, top, text) in enumerate(ROWS):
            im, _ = frame(name, tag, top, i)
            row.paste(im.crop((80, 50, 410, 340)), (k * 330, 10))
            rd.text((k * 330 + 10, 6), text, font=small, fill=(255, 244, 218))
        frames.append(row.convert("RGB").resize((990, 225), Image.LANCZOS).quantize(192, dither=Image.Dither.NONE))
    durations = [20] * len(frames)
    durations[-1] = 600
    frames[0].save(os.path.join(HERE, "ra", "nhom-%s.gif" % name), save_all=True, append_images=frames[1:],
                   duration=durations, loop=0, optimize=True)
    print(name, count)
