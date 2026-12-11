#!/usr/bin/env python3
"""Đoàn Tàu Mây hướng B (đã chọn 2026-12-11): tô màu ảnh đất và vẽ nền trời.

Alpha của dat.png và nen-cung.png giữ **đúng** alpha của khối đã duyệt (huong-b/), nên va chạm
không đổi: chỉ thêm màu, viền, cửa sổ, ván sàn bên trong khối. Nền trời và mây là lớp riêng, không
có va chạm. Mọi hình vẽ bằng code, không dùng ảnh ngoài.

Ghi vào mau-b/: dat.png, nen-cung.png, troi.png (trời + mây xa), may-gan.png (mây trôi phía dưới),
trang-tri.png (khói, không va chạm), ghep.png (ghép đủ lớp, không nhân vật).
"""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = Path(__file__).parent
SRC = HERE / "huong-b"
OUT = HERE / "mau-b"
W, H = 1440, 810
CHASSIS_Y, WHEEL_Y = 690, 706
DECK, DECK_THICK = 36, 16
CARS = [(20, 290), (314, 560), (584, 856), (880, 1126), (1150, 1420)]
INK = (58, 46, 78)

# Bảng màu pastel theo khóa phong cách: thân, sẫm, sáng, nóc
PAL = [
    ((232, 104, 92), (186, 70, 74), (255, 170, 150), (120, 70, 96)),     # đầu máy đỏ san hô
    ((112, 170, 232), (74, 122, 196), (178, 214, 255), (70, 84, 140)),   # toa khách xanh
    ((246, 204, 96), (214, 156, 64), (255, 236, 160), (150, 96, 70)),    # toa hai tầng vàng
    ((128, 204, 156), (84, 160, 118), (190, 240, 204), (64, 118, 104)),  # toa khách xanh lá
    ((182, 140, 222), (138, 100, 186), (222, 196, 250), (96, 76, 140)),  # toa cuối tím
]


def solid(path):
    a = Image.open(path).getchannel("A")
    return a.point(lambda v: 255 if v > 100 else 0)


def roof_b(x):
    if 584 <= x <= 856:
        if x < 674:
            return 610 - (x - 584)
        if x > 766:
            return 520 + (x - 766)
        return 520
    return 610


def outline(mask, width):
    eroded = mask.filter(ImageFilter.MinFilter(width * 2 + 1))
    return ImageChops.subtract(mask, eroded)


def paint_dat():
    mask = solid(SRC / "dat.png")
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for i, (x0, x1) in enumerate(CARS):
        body, dark, light, top = PAL[i]
        b0, b1 = x0 + DECK, x1 - DECK
        # nền thân (tô rộng hơn khối; alpha cắt về đúng khối sau cùng)
        d.rectangle([x0 - 4, 470, x1 + 4, WHEEL_Y + 8], fill=body)
        # dải tối dưới thân, dải sáng dưới nóc
        d.rectangle([b0, CHASSIS_Y - 22, b1, CHASSIS_Y], fill=dark)
        for x in range(b0, b1 + 1):
            y = roof_b(x)
            d.line([(x, y), (x, y + 9)], fill=top)
            d.line([(x, y + 10), (x, y + 15)], fill=light)
        # sàn nối: ván gỗ
        for a, b in ((x0, b0), (b1, x1)):
            d.rectangle([a - 2, 500, b + 2, 640], fill=(168, 118, 82))
            for x in range(a, b + 2, 9):
                d.line([(x, 500), (x, 640)], fill=(128, 86, 62), width=2)
        # gầm, bánh, ray
        d.rectangle([b0 + 6, CHASSIS_Y, b1 - 6, CHASSIS_Y + 6], fill=(72, 64, 88))
        n = max(2, (b1 - b0) // 90)
        for k in range(n):
            cx = b0 + 26 + k * (b1 - b0 - 52) / max(1, n - 1)
            d.ellipse([cx - 14, CHASSIS_Y - 4, cx + 14, WHEEL_Y + 6], fill=(72, 64, 88))
            d.ellipse([cx - 7, CHASSIS_Y + 3, cx + 7, WHEEL_Y - 1], fill=(200, 190, 220))
            d.ellipse([cx - 2, CHASSIS_Y + 8, cx + 2, WHEEL_Y - 6], fill=(72, 64, 88))
        if i == 0:
            # đầu máy: mũi tròn, đèn pha, vòng nồi hơi, cabin cửa sổ phía sau
            d.ellipse([b0 + 6, 640, b0 + 30, 664], fill=(255, 240, 170), outline=INK, width=2)
            for x in range(b0 + 44, b0 + 140, 30):
                d.line([(x, 628), (x, CHASSIS_Y - 22)], fill=dark, width=4)
            d.rounded_rectangle([b1 - 74, 632, b1 - 18, 666], 8, fill=(190, 230, 255), outline=INK, width=2)
            d.rectangle([84, 548, 118, 612], fill=(70, 62, 86))           # ống khói
            d.rectangle([80, 548, 122, 560], fill=(108, 96, 124))
        elif i == 4:
            # toa cuối: chòi canh và đèn đuôi
            d.rectangle([1322, 548, 1356, 612], fill=dark)
            d.rounded_rectangle([1328, 558, 1350, 578], 4, fill=(190, 230, 255), outline=INK, width=2)
            d.ellipse([b1 - 26, 640, b1 - 6, 660], fill=(255, 120, 110), outline=INK, width=2)
            for k in range(3):
                x = b0 + 20 + k * 62
                d.rounded_rectangle([x, 630, x + 42, 662], 8, fill=(190, 230, 255), outline=INK, width=2)
        elif i == 2:
            # toa hai tầng: hai hàng cửa sổ, bậc thang trên dốc, vòm kính
            for row_y, xs0, xs1 in ((560, 650, 790), (630, b0 + 20, b1 - 20)):
                x = xs0
                while x + 34 <= xs1:
                    d.rounded_rectangle([x, row_y, x + 34, row_y + 28], 7, fill=(190, 230, 255), outline=INK, width=2)
                    x += 48
            for k in range(0, 90, 8):  # vạch bậc trên hai dốc
                d.line([(584 + k + 36 * 0, 610 - k), (584 + k + 8, 610 - k)], fill=light, width=2)
                d.line([(856 - k - 8, 610 - k), (856 - k, 610 - k)], fill=light, width=2)
            d.polygon([(692, 520), (700, 494), (720, 482), (740, 494), (748, 520)], fill=(170, 226, 250))
            d.line([(720, 484), (720, 520)], fill=INK, width=2)
        else:
            for k in range(4):
                x = b0 + 16 + k * ((b1 - b0 - 50) // 3)
                d.rounded_rectangle([x, 630, x + 34, 662], 8, fill=(190, 230, 255), outline=INK, width=2)
    # viền mực theo đúng biên khối + viền trong nhạt
    ink = Image.new("RGBA", (W, H), INK + (255,))
    im.paste(ink, mask=outline(mask, 2))
    im.putalpha(mask)
    return im


def paint_hard():
    mask = solid(SRC / "nen-cung.png")
    im = Image.new("RGBA", (W, H), (244, 246, 255, 255))
    d = ImageDraw.Draw(im)
    # bóng dưới đáy đệm mây
    shade = mask.filter(ImageFilter.MinFilter(9)).transform((W, H), Image.AFFINE, (1, 0, 0, 0, 1, -8))
    im.paste((206, 212, 244, 255), mask=ImageChops.subtract(mask, shade))
    # ray mỏng trên đệm
    for x0, x1 in CARS:
        d.line([(x0 + DECK + 4, 706), (x1 - DECK - 4, 706)], fill=(150, 140, 180), width=3)
    im.paste((120, 128, 190, 255), mask=outline(mask, 1))
    im.putalpha(mask)
    return im


def cloud(d, cx, cy, r, fill, rim):
    for dx, dy, k in ((-1.1, 0.25, 0.7), (-0.45, -0.25, 0.9), (0.35, -0.3, 1.0), (1.05, 0.2, 0.75), (0, 0.3, 0.85)):
        rr = r * k
        d.ellipse([cx + dx * r - rr, cy + dy * r - rr, cx + dx * r + rr, cy + dy * r + rr], fill=fill, outline=rim, width=2)


def paint_sky():
    im = Image.new("RGBA", (W, H))
    d = ImageDraw.Draw(im)
    for y in range(H):
        t = y / H
        d.line([(0, y), (W, y)], fill=(int(140 + 104 * t), int(186 + 52 * t), int(246 + 8 * t), 255))
    far = [(150, 150, 46), (480, 110, 38), (820, 170, 52), (1180, 120, 40), (1360, 260, 30), (300, 300, 34), (1000, 330, 30)]
    for cx, cy, r in far:
        cloud(d, cx, cy, r, (250, 252, 255, 255), (206, 220, 250, 255))
    # vệt gió ngang gợi tàu đang chạy
    lines = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(lines)
    for x, y, l in [(60, 230, 180), (700, 260, 240), (1100, 380, 160), (360, 420, 200), (900, 460, 140)]:
        ld.line([(x, y), (x + l, y)], fill=(255, 255, 255, 150), width=3)
    im.alpha_composite(lines)
    return im


def paint_near():
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    x = -20
    while x < W + 60:
        cloud(d, x, 818, 40, (255, 255, 255, 225), (214, 222, 250, 255))
        x += 120
    return im


def paint_decor():
    """Khói ống khói: lớp trang trí, không có va chạm."""
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for k, (dx, dy, r) in enumerate([(4, -22, 14), (-16, -50, 18), (-44, -80, 22), (-80, -106, 26)]):
        a = 230 - k * 40
        cloud(d, 101 + dx, 540 + dy, r * 0.8, (250, 250, 255, a), (200, 200, 230, a))
    return im


def main():
    OUT.mkdir(exist_ok=True)
    dat, hard, sky, near, decor = paint_dat(), paint_hard(), paint_sky(), paint_near(), paint_decor()
    decor.save(OUT / "trang-tri.png")
    dat.save(OUT / "dat.png")
    hard.save(OUT / "nen-cung.png")
    sky.save(OUT / "troi.png")
    near.save(OUT / "may-gan.png")
    comp = sky.copy()
    comp.alpha_composite(hard)
    comp.alpha_composite(dat)
    comp.alpha_composite(decor)
    comp.alpha_composite(near)
    comp.convert("RGB").save(OUT / "ghep.png")
    # kiểm: alpha mới phải trùng alpha khối
    for name in ("dat.png", "nen-cung.png"):
        a, b = solid(SRC / name), solid(OUT / name)
        diff = ImageChops.difference(a, b).getbbox()
        print(name, "alpha khớp khối" if diff is None else f"LỆCH {diff}")


if __name__ == "__main__":
    main()
