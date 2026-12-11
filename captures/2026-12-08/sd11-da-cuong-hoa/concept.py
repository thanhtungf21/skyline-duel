"""Gate A concept for forge stone icons (SD-11). Draws vector crystals; no third-party art is copied."""
import sys
from PIL import ImageFont

def F(size):
    f = ImageFont.truetype("/home/f1/Documents/dev/skyline-duel/art/fonts/Baloo2-Variable.ttf", size)
    try:
        f.set_variation_by_name("ExtraBold")
    except Exception:
        pass
    return f
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1]
SS = 4
NAVY = (31, 45, 61, 255)
CREAM = (250, 238, 208, 255)
GOLD = (232, 178, 72, 255)
FAMILIES = [("enhance", "Đá cường hóa", (21, 157, 139)), ("attack", "Chu Tước", (217, 103, 82)),
            ("defence", "Huyền Vũ", (104, 133, 197)), ("agility", "Thanh Long", (107, 155, 69)),
            ("luck", "Bạch Hổ", (157, 105, 182))]
ROMAN = ["I", "II", "III", "IV", "V"]


def mix(c, t, k):
    return tuple(int(c[i] + (t[i] - c[i]) * k) for i in range(3)) + (255,)


def crystal(d, cx, base, w, h, color, lw, tilt=0.0):
    import math
    a = math.radians(tilt)

    def R(x, y):
        dx, dy = x - cx, y - base
        return (cx + dx * math.cos(a) - dy * math.sin(a), base + dx * math.sin(a) + dy * math.cos(a))
    top = R(cx, base - h)
    sl = R(cx - w / 2, base - h * 0.62)
    sr = R(cx + w / 2, base - h * 0.62)
    bl = R(cx - w / 2, base - h * 0.14)
    br = R(cx + w / 2, base - h * 0.14)
    bot = R(cx, base)
    mid = R(cx + w * 0.08, base - h * 0.55)
    d.polygon([top, sl, bl, bot, br, sr], fill=mix(color, (0, 0, 0), 0.32))
    d.polygon([top, sl, bl, bot, mid], fill=mix(color, (255, 255, 255), 0.12))
    d.polygon([top, sl, mid], fill=mix(color, (255, 255, 255), 0.55))
    d.polygon([mid, bl, bot], fill=color)
    d.line([top, mid, bot], fill=mix(color, (255, 255, 255), 0.75), width=int(lw * 0.45))
    d.line([top, sl, bl, bot, br, sr, top], fill=NAVY, width=lw, joint="curve")
    for p in [top, sl, bl, bot, br, sr]:
        d.ellipse([p[0] - lw / 2, p[1] - lw / 2, p[0] + lw / 2, p[1] + lw / 2], fill=NAVY)


def rock(d, S, lw, gold):
    pts = [(S * 0.16, S * 0.9), (S * 0.22, S * 0.8), (S * 0.4, S * 0.75), (S * 0.62, S * 0.76),
           (S * 0.8, S * 0.8), (S * 0.86, S * 0.9)]
    d.polygon(pts, fill=(122, 98, 84, 255))
    d.polygon([pts[1], pts[2], pts[3], pts[4], (S * 0.7, S * 0.84), (S * 0.3, S * 0.84)], fill=(158, 130, 108, 255))
    d.line(pts + [pts[0]], fill=NAVY, width=lw, joint="curve")
    if gold:
        d.line([(S * 0.2, S * 0.86), (S * 0.82, S * 0.86)], fill=GOLD, width=int(lw * 1.2))


def sparkle(d, x, y, r, lw):
    pts = [(x, y - r), (x + r * 0.28, y - r * 0.28), (x + r, y), (x + r * 0.28, y + r * 0.28),
           (x, y + r), (x - r * 0.28, y + r * 0.28), (x - r, y), (x - r * 0.28, y - r * 0.28)]
    d.polygon(pts, fill=CREAM)
    d.line(pts + [pts[0]], fill=NAVY, width=max(2, lw // 2))


def stone(color, tier, size=192, numeral=True):
    S = size * SS
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    lw = int(S * 0.035)
    base = S * 0.88
    if tier >= 4:
        rock(d, S, lw, tier == 5)
        base = S * 0.8
    if tier >= 2:
        crystal(d, S * 0.36, base, S * 0.2, S * (0.4 if tier == 2 else 0.46), mix(color, (0, 0, 0), 0.08), lw, -24)
    if tier >= 3:
        crystal(d, S * 0.64, base, S * 0.2, S * 0.46, mix(color, (0, 0, 0), 0.08), lw, 24)
    if tier >= 4:
        crystal(d, S * 0.3, base + S * 0.03, S * 0.16, S * 0.3, color, lw, -50)
        crystal(d, S * 0.7, base + S * 0.03, S * 0.16, S * 0.3, color, lw, 50)
    h = S * (0.62 + 0.04 * tier) if tier < 4 else S * 0.66
    crystal(d, S * 0.5, base + S * 0.02, S * (0.32 + 0.02 * min(tier, 3)), h, color, lw)
    if tier == 5:
        sparkle(d, S * 0.8, S * 0.2, S * 0.11, lw)
    if numeral:
        font = F(int(S * 0.24))
        text = ROMAN[tier - 1]
        x0, y0, x1, y1 = d.textbbox((0, 0), text, font=font)
        bw = max(x1 - x0 + S * 0.08, S * 0.22)
        bx, by = S * 0.02, S * 0.02
        d.rounded_rectangle([bx, by, bx + bw, by + S * 0.24], radius=S * 0.07, fill=CREAM, outline=NAVY, width=lw)
        d.text((bx + bw / 2, by + S * 0.12), text, font=font, fill=NAVY, anchor="mm")
    return img.resize((size, size), Image.LANCZOS)


def current(color, size):
    """Port of ui/player_ui.gd S.stone for side-by-side comparison."""
    S = size * SS
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    r = S * 0.42
    c = (S / 2, S / 2)
    pts = [(c[0] + x * r, c[1] + y * r) for x, y in [(-0.82, 0.2), (-0.57, -0.43), (0.57, -1.0), (0.81, 0.0), (0.45, 0.63), (-0.5, 0.98)]]
    j = (c[0], c[1] - r * 0.06)
    d.polygon(pts, fill=mix(color, (0, 0, 0), 0.25))
    for a, b, e, k in [(0, 1, 2, 0.55), (2, 3, 4, 0.15), (4, 5, 0, -0.39)]:
        t = mix(color, (255, 255, 255), k) if k > 0 else mix(color, (0, 0, 0), -k)
        d.polygon([j, pts[a], pts[b], pts[e]], fill=t)
    d.line(pts + [pts[0]], fill=(38, 61, 70, 255), width=int(r * 0.06))
    return img.resize((size, size), Image.LANCZOS)


font = F(22)
small = F(16)
BG = (28, 44, 60, 255)
PANEL = (236, 222, 192, 255)

# Sheet 1: enhancement family, five tiers, big and play sizes, current icon for comparison.
W, H = 1240, 600
sheet = Image.new("RGBA", (W, H), BG)
d = ImageDraw.Draw(sheet)
d.text((20, 12), "Đá cường hóa · 5 cấp · concept cổng A (192 px · 56 px · 32 px · 19 px)", font=font, fill=CREAM)
color = FAMILIES[0][2]
for t in range(1, 6):
    x = 20 + (t - 1) * 240
    sheet.alpha_composite(stone(color, t), (x, 52))
    d.text((x + 70, 250), f"Cấp {ROMAN[t-1]}", font=font, fill=CREAM)
    sheet.alpha_composite(stone(color, t, 56), (x, 300))
    sheet.alpha_composite(stone(color, t, 32), (x + 70, 312))
    sheet.alpha_composite(stone(color, t, 19, numeral=False), (x + 115, 318))
    # on the bag's paper cell
    d.rounded_rectangle([x, 380, x + 64, 444], radius=8, fill=PANEL, outline=(131, 86, 49, 255), width=2)
    sheet.alpha_composite(stone(color, t, 56), (x + 4, 384))
d.text((20, 460), "Hiện tại (vẽ bằng code, mọi cấp cùng một hình):", font=small, fill=CREAM)
for t in range(5):
    sheet.alpha_composite(current(color, 56), (20 + t * 70, 490))
d.text((420, 470), "Cấp đọc qua: số La Mã (I–V) + số tinh thể (1→2→3→5) + bệ đá từ IV + viền vàng và sao ở V.\n"
       "Ở 19 px bỏ số La Mã, dựa vào số tinh thể. Màu theo họ đá như hiện tại.", font=small, fill=CREAM)
sheet.save(f"{OUT}/A1-da-cuong-hoa-5-cap.png")

# Sheet 2: all five families x five tiers at bag size.
sheet = Image.new("RGBA", (5 * 120 + 200, 5 * 110 + 70), BG)
d = ImageDraw.Draw(sheet)
d.text((20, 12), "Năm họ đá × 5 cấp ở cỡ Túi (88 px)", font=font, fill=CREAM)
for r, (fid, name, col) in enumerate(FAMILIES):
    y = 60 + r * 110
    d.text((20, y + 30), name, font=small, fill=CREAM)
    for t in range(1, 6):
        sheet.alpha_composite(stone(col, t, 88), (180 + (t - 1) * 120, y))
sheet.save(f"{OUT}/A2-nam-ho-da.png")
print("ok")
