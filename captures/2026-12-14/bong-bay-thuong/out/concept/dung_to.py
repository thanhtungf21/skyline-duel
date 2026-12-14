"""Dựng sáu tờ SD-07 bằng Pillow và raster hóa nét cong với gdk-pixbuf."""
from functools import lru_cache
from pathlib import Path
from tempfile import TemporaryDirectory
import math
import subprocess

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE
while not (ROOT / "project.godot").exists():
    ROOT = ROOT.parent
SOURCE = HERE.parent / "source"
MAP_SOURCE = ROOT / "captures/2026-12-14/sam-set-v2"
ITEMS = ROOT / "art/items/illustrated"
BG, PANEL, LINE = "#101c30", "#192943", "#34516c"
WHITE, MUTED, GOLD, MINT = "#f9f2de", "#b7c9d8", "#ffcb64", "#7ce7dc"
INK = "#161b36"
MARKER_EDGE, MARKER_FACE, MARKER_CORE = "#211448", "#b98aff", "#fff5ff"


def path(data, fill, stroke=INK, width=.75):
    return f'<path d="{data}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"/>'


def art(kind, sway=0):
    if kind == "ribbon":
        body = path("M0 -19.625 C7 -19.625 10.625 -15 10.625 -10 C10 -3 4 1.2 0 2.2 C-3.5 .6 -10.625 -3.8 -10.625 -10 C-10.625 -15.5 -5.5 -19.625 0 -19.625Z", "#805bd1")
        body += path("M-9 -12 C-8.5 -15.4 -5 -18.2 -.5 -18.25 C2.2 -18.25 4.2 -17.4 5 -16.1 C-.2 -16.6 -3.4 -14.1 -5.1 -11.2 C-6.5 -9.1 -9.3 -9.5 -9 -12Z", "#dec6ff", "none")
        body += path("M-7.6 -7.6 L0 -3.6 7 -7.6 5.8 -4.4 0 -.9 -5.6 -4.4Z", "#fff0c8", "none")
        body += path("M-1.8 2.8 L0 1 1.8 2.8 .9 4.8 -.9 4.8Z", "#ffd477")
        cargo = path("M-5.7 12.1 L0 10.8 5.7 12.1 5.15 18.3 0 19.625 -5.15 18.3Z", "#f4a649")
        cargo += path("M-5.5 12.5 L0 15.5 5.5 12.5 0 11.15Z", "#ffe29a", "none")
        cargo += path("M-5.5 12.5 L0 15.5 5.5 12.5 M0 16.1v2.5", "none", INK, .55)
    elif kind == "wing":
        body = path("M-12.625 -5.5 C-12.625 -13.4 -7.3 -17.625 -.5 -17.625 C6.8 -17.625 12 -13.1 12.625 -5.5 L7.1 -6 .3 -2.15 -7 -6Z", "#008e9c")
        body += path("M-10.7 -8.2 C-9.3 -13.3 -5.2 -15.75 -.6 -15.75 C3.6 -15.75 7.3 -13.7 9.5 -9.1 C4 -12.9 -4.4 -12.8 -10.7 -8.2Z", "#91ecdb", "none")
        body += path("M-12.2 -5.7 -6.8 -8.1 0 -4.9 6.9 -8.1 12.2 -5.7 7.1 -6 .3 -2.2 -7 -6Z", "#ffd283", "none")
        body += path("M-10.3 -5.7 -1 5 M10.3 -5.7 1 5", "none", INK, 1.05)
        cargo = path("M-4.8 11.2 L4.8 11.2 6 14.7 0 19.625 -6 14.7Z", "#ffc15b")
        cargo += path("M-4.2 11.9 H4.2 L5.05 14.1 H-5.05Z", "#fff0b2", "none")
    else:
        body = path("M0 -19.625 C1 -19.625 1.8 -18.25 4.1 -13.1 L10.2 -12.5 Q12.55 -12.1 10.5 -10 L6.4 -6.3 7.4 -.5 Q7.8 1.6 5.5 .75 L0 -2 -5.6 1 Q-7.8 1.8 -7.4 -.5 L-6.5 -6.3 -10.625 -10.1 Q-12.3 -12 -10.2 -12.5 L-4.2 -13.1 Q-1.2 -19.625 0 -19.625Z", "#df467c")
        body += path("M-.6 -17.4 -2.95 -12.2 -9.4 -11.1 -5.2 -8 Q-4.2 -11.6 .3 -14.9Z", "#ffc0da", "none")
        body += path("M-1.5 .7 0 -1 1.7 .65 .8 3 -.8 3Z", "#ffe1a0")
        cargo = path("M0 10.6 5.8 14.8 0 19.625 -5.8 14.8Z", "#f2ad55")
        cargo += path("M0 11.2 4.6 14.6 0 15.75 -4.6 14.6Z", "#ffecac", "none")
    cords = f"M-1.1 3.5 Q{-.6+sway*.3} 7 {sway-2.8} 12.7 M1.1 3.5 Q{1.4+sway*.3} 7 {sway+2.8} 12.7"
    ties = path(cords, "none", INK, 1.05)
    if kind == "ribbon":
        ties += path(cords, "none", "#f9d99b", .48)
    return ties + body + f'<g transform="translate({sway} 0)">{cargo}</g>'


@lru_cache(maxsize=None)
def sprite(kind="ribbon", scale=1., sway=0.):
    edge = math.ceil(64 * scale / 2) * 2
    supersample = edge * 4
    scene = f'<svg xmlns="http://www.w3.org/2000/svg" width="{supersample}" height="{supersample}" viewBox="-32 -32 64 64">{art(kind, sway)}</svg>'
    with TemporaryDirectory(dir=HERE) as temp:
        src, dst = Path(temp) / "preview.svg", Path(temp) / "preview.png"
        src.write_text(scene)
        subprocess.run(["gdk-pixbuf-thumbnailer", "-s", str(supersample), src, dst], check=True)
        with Image.open(dst) as rendered:
            return rendered.convert("RGBA").resize((edge, edge), Image.Resampling.LANCZOS)


@lru_cache(maxsize=None)
def font(size, bold=False):
    suffix = "-Bold" if bold else ""
    return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{suffix}.ttf", size)


class Sheet:
    def __init__(self, width, height, number, title, summary, gate="A"):
        self.image = Image.new("RGBA", (width, height), BG)
        self.draw = ImageDraw.Draw(self.image)
        self.text((36, 29), f"SKYLINE DUEL  /  SD-07  /  CỔNG {gate}", 14, MINT, True)
        self.text((36, 55), title, 37, WHITE, True)
        self.text((37, 113), summary, 17, MUTED)
        self.text((width - 36, 32), number, 22, GOLD, True, "ra")
        self.line([(36, 150), (width - 36, 150)], LINE)

    def text(self, pos, value, size=17, color=WHITE, bold=False, anchor="la", stroke=0):
        self.draw.text(pos, value, fill=color, font=font(size, bold), anchor=anchor,
                       stroke_width=stroke, stroke_fill=INK, spacing=4)

    def line(self, points, color=LINE, width=1):
        self.draw.line(points, color, width=width, joint="curve")

    def box(self, xy, fill=PANEL, outline=LINE, radius=12, width=1):
        self.draw.rounded_rectangle(xy, radius, fill, outline, width)

    def pic(self, image, x, y):
        self.image.alpha_composite(image.convert("RGBA"), (round(x), round(y)))

    def balloon(self, x, y, scale=1., kind="ribbon", sway=0.):
        image = sprite(kind, round(scale, 4), sway)
        self.pic(image, x - image.width / 2, y - image.height / 2)

    def save(self, name):
        self.image.convert("RGB").save(HERE / f"{name}.png", optimize=True)


def geometry_bounds(kind):
    image = sprite(kind, 4.)
    return image.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0).getbbox()


def ruler(sheet, a, b, label=None, offset=(0, 0), color=WHITE):
    x, y = a
    xx, yy = b
    sheet.line([a, b], color)
    if x == xx:
        for v in (y, yy):
            sheet.line([(x - 4, v), (x + 4, v)], color)
    else:
        for v in (x, xx):
            sheet.line([(v, y - 4), (v, y + 4)], color)
    if label:
        sheet.text(((x + xx) / 2 + offset[0], (y + yy) / 2 + offset[1]), label,
                   13, color, True, "mm", 1)


def dashed(sheet, a, b, color=MINT, dash=5, gap=4):
    length = math.dist(a, b)
    for i in range(0, round(length), dash + gap):
        end = min(length, i + dash)
        sheet.line([tuple(x + (y - x) * t / length for x, y in zip(a, b)) for t in (i, end)], color)


def hitbox(sheet, x, y, scale=1, color=MINT):
    d = 15 * scale
    points = [(x-d, y-d), (x+d, y-d), (x+d, y+d), (x-d, y+d)]
    for a, b in zip(points, points[1:] + points[:1]):
        dashed(sheet, a, b, color)
    sheet.line([(x-3, y), (x+3, y)], color)
    sheet.line([(x, y-3), (x, y+3)], color)


def arrow(sheet, start, end, color=GOLD, width=2):
    sheet.line([start, end], color, width)
    angle = math.atan2(end[1] - start[1], end[0] - start[0])
    p = [(end[0] - 10 * math.cos(angle + t), end[1] - 10 * math.sin(angle + t)) for t in (-.46, .46)]
    sheet.draw.polygon([end, *p], color)


def star(sheet, x, y, r, color=GOLD, angle=0):
    pts = []
    for i in range(8):
        a = angle + i * math.pi / 4
        d = r if i % 2 == 0 else r * .25
        pts.append((x + math.cos(a) * d, y + math.sin(a) * d))
    sheet.draw.polygon(pts, color)


def glow(sheet, x, y, radius, color, width=0):
    box = (x-radius, y-radius, x+radius, y+radius)
    if width:
        sheet.draw.ellipse(box, outline=color, width=width)
    else:
        sheet.draw.ellipse(box, fill=color)


def a1():
    sheet = Sheet(1264, 925, "A1", "Ba dáng bóng thưởng",
                  "Cùng tỉ lệ trên hai nền. Các số đo tính cả nét viền, dây và gói treo.")
    for col, (kind, title, caption) in enumerate((
        ("ribbon", "01  Giọt tím", "Đã duyệt · dải chữ V và gói vàng"),
        ("wing", "02  Dù ngọc", "Tán cánh cong và dây chạc"),
        ("star", "03  Sao hồng", "Đường bao sao và gói hình thoi"),
    )):
        x = 36 + col * 400
        sheet.box((x, 174, x + 384, 823))
        sheet.text((x+17, 191), title, 24, GOLD if col == 0 else WHITE, True)
        sheet.text((x+18, 232), caption, 15, MUTED)
        left, top, right, bottom = geometry_bounds(kind)
        width, height = (right-left)/4, (bottom-top)/4
        for row, (label, sky) in enumerate((("TRỜI SÁNG", "#aeddf3"), ("TRỜI TỐI", "#473957"))):
            y = 271 + row * 246
            sheet.box((x+14, y, x+370, y+229), sky, sky, 8)
            sheet.text((x+29, y+12), label, 13, INK if row == 0 else WHITE, True)
            sheet.balloon(x+125, y+125, 4, kind)
            sheet.balloon(x+291, y+124, 1, kind)
            sheet.text((x+125, y+210), "×4", 13, INK if row == 0 else WHITE, True, "mm")
            sheet.text((x+291, y+210), "×1", 13, INK if row == 0 else WHITE, True, "mm")
            if row == 0:
                ruler(sheet, (x+201, y+125+top-128), (x+201, y+125+bottom-128),
                      f"{height:g} px", (1, 0))
        sheet.text((x+18, 791), f"Biên hình ×1    {width:g} × {height:g} px".replace(".", ","), 17, WHITE, True)
    sheet.text((37, 850), "Giọt tím dùng dải kem, viền xanh than và gói giấy hổ phách để giữ dấu hiệu nhặt được ở cỡ nhỏ.", 17)
    sheet.text((37, 880), "Viền danh định 0,75 px ở 960×540, tương ứng 1,5 px ở 1920×1080.", 15, MUTED)
    sheet.save("A1-hinh-bong")


def a2():
    sheet = Sheet(1264, 821, "A2", "Nở tại chỗ và lơ lửng",
                  "Phương án A · tia sáng → vầng sáng → bóng nở tại chỗ theo easing out-back.")
    timings = [(0, "Tia đầu"), (55, "Vầng sáng"), (118, "Bóng hiện"),
               (169, "Vượt nhẹ"), (280, "Ổn định")]
    for i, (ms, caption) in enumerate(timings):
        x, y = 149 + i * 242, 333
        sheet.box((x-113, 180, x+113, 468), "#344e6c")
        sheet.text((x, 197), f"{ms} ms", 20, GOLD, True, "ma")
        if i < 4:
            radius = [23, 33, 59, 81][i]
            glow(sheet, x, y, radius, ["#698898", "#8ba5a4", "#a6bcb2", "#789491"][i], 2)
            for ox, oy, r in [(-54, -31, 8), (51, -39, 9), (60, 32, 6), (-48, 38, 5)]:
                star(sheet, x + ox * radius/59, y + oy * radius/59, r, WHITE)
        scale = 0
        if i == 0:
            star(sheet, x, y, 18)
        elif i == 1:
            glow(sheet, x, y, 24, "#c5cbb5")
            glow(sheet, x, y, 14, "#fff1c2")
        elif i >= 2:
            t = (ms - 55) / 225
            scale = 1 + 3.164 * (t-1)**3 + 2.164 * (t-1)**2
            if i == 2:
                glow(sheet, x, y, 45, "#d4d6b8")
            sheet.balloon(x, y, scale * 3)
        sheet.text((x, 415), caption, 17, WHITE, True, "ma")
        factor = (f"{scale:.2f}" if scale else "0").replace(".", ",")
        sheet.text((x, 441), f"Scale {factor}", 13, MUTED, False, "ma")
    sheet.text((36, 492), "LƠ LỬNG   /   1,6 s mỗi vòng   /   ±2,5 px theo chiều dọc", 20, WHITE, True)
    for i, (ms, dy, sway) in enumerate(((0, 0, -.75), (400, -2.5, .25),
                                             (800, 0, .75), (1200, 2.5, -.25), (1600, 0, -.75))):
        x, y = 149 + i * 242, 648
        sheet.box((x-112, 538, x+112, 753), "#263f59")
        sheet.balloon(x, y + 3*dy, 3, sway=sway)
        hitbox(sheet, x, y, 3)
        sheet.text((x, 550), f"{ms/1000:g} s".replace(".", ","), 15, GOLD, True, "ma")
        label = ("0" if not dy else f"{dy:+g}".replace(".", ",")) + " px"
        sheet.text((x, 723), label, 15, WHITE, False, "ma")
    sheet.text((36, 776), "Khung 30×30 luôn ở cùng một tâm. Bóng đứng yên trước gió và tiếp tục lơ lửng đến khi được nhặt.", 15, MUTED)
    sheet.save("A2-trang-thai")


@lru_cache(maxsize=None)
def item(name, side):
    return Image.open(ITEMS / f"{name}.png").convert("RGBA").resize((side, side), Image.Resampling.LANCZOS)


def a3():
    sheet = Sheet(1264, 673, "A3", "Đạn xuyên qua và nhận thưởng",
                  "Vụ nổ ~120 ms, icon bay ~300 ms. Ví dụ dùng icon Tăng sát thương 30% đang có trong game.")
    for i, (ms, caption, detail) in enumerate((
        (0, "Chạm khung", "Đạn đi tiếp"),
        (55, "Bóng nổ", "Mảnh vỡ bung quanh tâm"),
        (120, "Thưởng hiện", "Icon rời điểm nhặt"),
        (265, "Bay vào thanh", "Theo cung vào ô tương ứng"),
        (420, "Vào ô +30%", "Viền vàng · miễn thể lực"),
    )):
        x, y = 36 + i * 242, 185
        sheet.box((x, y, x+224, y+355))
        sheet.text((x+14, y+11), f"{ms} ms", 18, GOLD, True)
        sheet.box((x+9, y+52, x+175, y+271), "#38526c", "#38526c", 7)
        sheet.box((x+180, y+52, x+215, y+271), "#101f34", "#3d596e", 7)
        for j, name in enumerate(("damage_40", "damage_30", "damage_20")):
            cy = y + 107 + j * 42
            active = j == 1 and i == 4
            sheet.box((x+184, cy-14, x+211, cy+14), "#4c3c34" if active else "#213750",
                      GOLD if active else "#527085", 4, 2 if active else 1)
            sheet.pic(item(name, 19), x+188, cy-9)
        cx, cy = x+66, y+139
        if i == 0:
            sheet.balloon(cx, cy, 1.7)
            hitbox(sheet, cx, cy, 1.45)
        elif i < 3:
            distance = 26 if i == 1 else 38
            glow(sheet, cx, cy, distance, GOLD if i == 1 else "#9b8876", 2)
            if i == 1:
                star(sheet, cx, cy, 16, WHITE)
            for j, (dx, dy) in enumerate(((-.9, -.8), (.45, -1), (.94, -.2), (.65, .85), (-.7, .85), (-1.13, .12))):
                star(sheet, cx+distance*dx, cy+distance*dy, 6 if i == 1 else 3,
                     (GOLD, "#cbb5ff", WHITE)[j % 3], .32*j)
        if i < 3:
            head = (cx-18, cy+5) if i == 0 else ((cx+35, cy-13) if i == 1 else (cx+69, cy-24))
            arrow(sheet, (head[0]-22, head[1]+8), head, "#ff976e")
        if i in (2, 3):
            mx, my = (cx+6, cy+2) if i == 2 else (x+139, y+107)
            sheet.pic(item("damage_30", 27), mx-13, my-13)
            if i == 3:
                sheet.line([(x+76, y+139), (x+95, y+114), (x+112, y+105), (x+121, y+104)], GOLD, 2)
        if i >= 2:
            sheet.text((x+17, y+209), "+ Tăng sát thương", 14, WHITE, True, stroke=1)
            sheet.text((x+17, y+228), "30%", 14, GOLD, True, stroke=1)
        sheet.text((x+12, y+281), caption, 18, WHITE, True)
        sheet.text((x+12, y+314), detail, 13, MUTED)
    sheet.text((36, 559), "TẠI CỠ HUD GỐC  /  19 px", 15, MINT, True)
    for i, name in enumerate(("extra_one", "extra_two", "triple", "damage_20", "damage_30")):
        x = 36 + 38 * i
        sheet.box((x, 592, x+30, 621), "#203551", LINE, 4)
        sheet.pic(item(name, 19), x+5, 597)
    sheet.text((252, 592), "Ô vàng giữ dấu hiệu miễn thể lực cho tới khi dùng lượt thưởng.", 16)
    sheet.save("A3-bi-nhat")


def shot(name, width=960):
    return Image.open(SOURCE / f"{name}-{width}.png").convert("RGBA")


def inset(sheet, source, left, top, x, y, title, target=None, height=200):
    sheet.text((x, y-30), title, 15, WHITE, True)
    sheet.pic(source.crop((left, top, left+318, top+height)), x, y)
    if target:
        sheet.balloon(x + target[0]-left, y + target[1]-top)


def a4():
    sheet = Sheet(1708, 2495, "A4", "Đọc bóng trên sân",
                  "Ảnh nền Godot giữ nguyên kích thước hiển thị. Bóng Giọt tím được ghép ở cỡ trận, phía trước đầu đạn.")
    views = [("Cầu Vồng · phương án bỏ bóng nền", "cau-vong-bo", (421, 226)),
             ("Bến Mây", "ben-may", (480, 275))]
    for index, (title, name, target) in enumerate(views):
        y = 215 + index * 592
        sheet.text((36, y-39), title, 24, WHITE, True)
        sheet.text((36+960-8, y-29), "960×540", 15, MINT, True, "ra")
        sheet.text((1012+640, y-29), "640×360", 15, MINT, True, "ra")
        for left, width in ((36, 960), (1012, 640)):
            scale = width / 960
            sheet.pic(shot(name, width), left, y)
            sheet.balloon(left + target[0] * scale, y + target[1] * scale, scale)
        sheet.text((1012, y+383), "KÍCH THƯỚC TƯƠNG ĐỐI", 15, MINT, True)
        sheet.text((1012, y+409), "Ở 960×540   Bóng 22×40 px   •   Nhân vật chuẩn 28×42 px", 17, WHITE)
        sheet.text((1012, y+438), "Ở 640×360   Bóng ≈15×27 px   •   Nhân vật ≈19×28 px", 17, WHITE)
        sheet.text((1012, y+467), "Bóng cao 95% và rộng 79% so với nhân vật chuẩn.", 16, MUTED)

    sheet.text((36, 1366), "Bóng trang trí Cầu Vồng", 26, WHITE, True)
    for x, name, label in (
        (36, "cau-vong-cu", "Hiện tại · Ø66 px, cao ≈140 px"),
        (376, "cau-vong-bo", "Đã chọn bỏ bóng trang trí"),
    ):
        inset(sheet, shot(name), 184, 79, x, 1450, label, height=320)
    inset(sheet, shot("cau-vong-bo"), 245, 151, 716, 1450,
          "Bóng thưởng · Ø22 px, cao 40 px", (421, 226), height=320)
    sheet.box((1056, 1450, 1672, 1770))
    sheet.text((1080, 1472), "SO CỠ · ×3", 17, MINT, True)
    sheet.balloon(1209, 1600, 3)
    sheet.draw.rectangle((1430, 1537, 1514, 1663), outline=GOLD, width=1)
    ruler(sheet, (1290, 1540), (1290, 1660), "40 px", (28, 0))
    ruler(sheet, (1538, 1537), (1538, 1663), "42 px", (28, 0))
    sheet.text((1209, 1692), "Bóng, dây và gói treo", 15, MUTED, False, "ma")
    sheet.text((1472, 1692), "Khung người chuẩn", 15, MUTED, False, "ma")

    sheet.text((36, 1792), "Cùng một dấu hiệu trên cả năm sân", 26, WHITE, True)
    sources = (
        ("Cầu Vồng", shot("cau-vong-bo"), (421, 226)),
        ("Bến Mây", shot("ben-may"), (480, 275)),
        ("Sân thượng", Image.open(MAP_SOURCE / "g-ho-mai-nha-960.png"), (676, 277)),
        ("Tàu trời", Image.open(MAP_SOURCE / "e-ho-doan-tau-960.png"), (645, 264)),
        ("Đền Gió", Image.open(MAP_SOURCE / "f-ho-den-gio-960.png"), (638, 240)),
    )
    for i, (title, source, (cx, cy)) in enumerate(sources):
        x = 36 + i*328
        inset(sheet, source, cx-159, cy-100, x, 1865, title, (cx, cy))
    sheet.text((36, 2094), "Cắt ×1 từ khung 640×360 · Bóng ~15×27 px", 26, WHITE, True)
    for i, (name, source, (cx, cy)) in enumerate(sources[1:4]):
        image = shot("ben-may", 640) if i == 0 else source.resize((640, 360), Image.Resampling.LANCZOS)
        target = (round(cx * 2/3), round(cy * 2/3))
        inset(sheet, image, target[0]-159, target[1]-77, 36+i*340, 2166,
              name, target, height=150)
    sheet.text((1060, 2175), "ĐỘ ĐỌC Ở CỠ NHỎ", 15, MINT, True)
    sheet.text((1060, 2210), "Tím sáng hơn và có lõi kem mảnh trên dây.", 18, WHITE)
    sheet.text((1060, 2242), "Dải chữ V và gói vàng vẫn tách hình trên nền tím.", 17, WHITE)
    sheet.text((1060, 2280), "Bến Mây chụp 640 gốc. Hai sân còn lại hạ cỡ từ ảnh 960.", 15, MUTED)
    sheet.text((36, 2350), "Số đo theo biên alpha ≥50%. Hai ảnh Cầu Vồng đối chiếu dùng cùng góc máy và khung đạn.", 15, MUTED)
    sheet.text((36, 2385), "Cầu Vồng và Bến Mây có ảnh Godot ở cả hai kích thước gốc. Các ảnh cắt giữ đúng số pixel hiển thị.", 15, MUTED)
    sheet.save("A4-dat-trong-tran")


def marker_sprite(side):
    sample = side * 8
    image = Image.new("RGBA", (sample, sample))
    draw = ImageDraw.Draw(image)
    x = y = sample / 2
    for radius, color in ((.5, MARKER_EDGE), (.375, MARKER_FACE), (.155, MARKER_CORE)):
        r = radius * sample
        draw.polygon([(x, y-r), (x+r, y), (x, y+r), (x-r, y)], color)
    return image.resize((side, side), Image.Resampling.LANCZOS)


def marker(sheet, x, y, scale=1):
    side = round(10*scale)
    sheet.pic(marker_sprite(side), x-side/2, y-side/2)


def a5():
    sheet = Sheet(1264, 591, "A5", "Chấm bóng trên bản đồ nhỏ",
                  "Hình thoi tím viền chàm, tâm trắng. Dấu bóng giữ nguyên vị trí khi hình trên sân nhún.")
    crop = (790, 32, 950, 141)
    source = shot("cau-vong-bo")
    minimap = source.crop(crop)
    sheet.box((36, 178, 292, 515))
    sheet.text((58, 199), "CỠ HUD GỐC · ×1", 16, MINT, True)
    sheet.pic(minimap, 80, 265)
    marker(sheet, 80+56, 265+44)
    sheet.text((58, 237), "10×10 px tại 960×540", 15, WHITE, True)
    sheet.text((58, 394), "7×7 px tại 640×360", 15, WHITE, True)
    small = shot("cau-vong-bo", 640).crop((527, 21, 634, 95))
    sheet.pic(small, 80, 419)
    marker(sheet, 117, 449, 2/3)

    sheet.box((313, 178, 845, 570))
    sheet.text((338, 199), "PHÓNG ×3", 16, MINT, True)
    sheet.pic(minimap.resize((480, 327), Image.Resampling.NEAREST), 338, 230)
    marker(sheet, 338+56*3, 230+44*3, 3)
    sheet.box((867, 178, 1228, 499))
    sheet.text((892, 199), "CHÚ GIẢI", 16, MINT, True)
    marker(sheet, 908, 262, 2)
    sheet.text((931, 247), "Bóng thưởng", 19, WHITE, True)
    for cy, color, label in ((310, MINT, "Người chơi P1"), (358, "#ffd37b", "Người chơi P2"),
                             (406, "#e7b862", "Đạn đang bay")):
        glow(sheet, 908, cy, 6 if cy != 406 else 4, color)
        sheet.text((931, cy-12), label, 18)
    sheet.text((892, 450), "Ẩn dấu bóng ngay khi nhặt.", 15, MUTED)
    sheet.save("A5-ban-do-nho")


def a6():
    sheet = Sheet(1264, 995, "A6", "Cơ chế nhặt trong trận 1v1",
                  "Bóng sinh trên một điểm hợp lệ của đường đạn lượt trước và tồn tại tới khi có người nhặt.")
    sheet.box((36, 176, 1228, 635))
    sheet.text((58, 193), "ĐIỂM SINH VÀ CÚ BẮN NHẶT BÓNG", 18, MINT, True)
    cx, cy = 634, 345
    left, right, ground = 173, 1090, 555
    sheet.draw.rectangle((66, ground, 1198, 606), "#284153")
    sheet.line([(66, ground), (1198, ground)], "#668490", 2)
    for x, color, name in ((left, MINT, "P1"), (right, GOLD, "P2")):
        sheet.box((x-15, ground-42, x+15, ground), PANEL, color, 6, 2)
        sheet.text((x, ground-17), name, 13, color, True, "mm")
    def trajectory(x):
        return cy + .00072 * (x-cx)**2
    for x in range(left, right, 17):
        sheet.line([(q, trajectory(q)) for q in range(x, x+9)], "#8499bb", 2)
    sheet.text((186, 292), "Đường đạn lượt trước", 16, MUTED)
    arrow(sheet, (362, 314), (421, trajectory(421)), "#8499bb")
    dashed(sheet, (cx, 388), (cx, ground), WHITE)
    ruler(sheet, (cx, 393), (cx, ground), "≥ 60 px tới mặt đất", (97, 0))
    for x in (left, right):
        ruler(sheet, (x, 582), (cx, 582), "≥ 120 px tới từng người", (0, -10), MINT)
    sheet.balloon(cx, cy, 2)
    hitbox(sheet, cx, cy, 2, WHITE)
    arrow(sheet, (504, 371), (763, 319), GOLD, 3)
    sheet.text((755, 240), "Khung nhặt 30×30 px", 19, WHITE, True)
    arrow(sheet, (769, 278), (667, 312), WHITE)
    sheet.text((784, 317), "Đạn xuyên và đi tiếp", 17, GOLD, True)
    sheet.text((70, 611), "Sơ đồ minh họa khoảng cách tối thiểu. Điểm sinh phải nằm ngoài khối địa hình.", 14, MUTED)

    for i, (title, lines) in enumerate((
        ("Sinh ở đầu lượt", ("Lấy điểm trên quỹ đạo cũ.", "Tỉ lệ 35% nếu lượt trước gây", "sát thương và sân chưa có bóng.")),
        ("Nhặt khi đạn xuyên", ("Đạn tiếp tục theo quỹ đạo.", "+1, +2, ×3 và Pow có thể nhặt.", "Nổ gần, đạn Bay và Băng không tính.")),
        ("Thưởng người bắn", ("1 lần dùng miễn thể lực.", "Đề xuất giữ tối đa 1 phần thưởng,", "dùng ở lượt sau của người nhặt.")),
    )):
        x = 36 + i * 400
        sheet.box((x, 655, x+384, 823))
        sheet.text((x+19, 671), title, 21, WHITE, True)
        sheet.text((x+19, 712), "\n".join(lines), 16, MUTED)
    sheet.text((36, 850), "ĐÃ CHỐT Ở CỔNG A", 15, GOLD, True)
    sheet.text((36, 879), "35% khi lượt trước gây sát thương  •  Thưởng đồng xác suất  •  Bỏ bóng trang trí Cầu Vồng", 19, WHITE, True)
    sheet.text((36, 921), "Bảng thưởng    +1  /  +2  /  ×3  /  +20%  /  +30%", 16, MUTED)
    sheet.save("A6-co-che")


if __name__ == "__main__":
    for build in (a1, a2, a3, a4, a5, a6):
        build()
    for variant in ("ribbon", "wing", "star"):
        left, top, right, bottom = geometry_bounds(variant)
        print(variant, (right-left)/4, (bottom-top)/4)
