#!/usr/bin/env python3
"""Đoàn Tàu Mây, cổng A bước 1: ba hướng bố cục phác khối (chưa tô).

Mỗi hướng ghi dat.png (đất khoét được: thân toa, nóc, vật chắn) và nen-cung.png (bất hoại: đệm mây
dưới bánh từng toa), cỡ 1440 x 810. Alpha là va chạm; màu chỉ để đọc khối. Khe nối toa thông xuống
hư không (D3). Mặt nóc liền mạch qua khe (lệch <= 7 px) để đi bộ qua được; vật chắn ghi trong chan.json.

  python3 dung-bo-cuc.py   (ghi vào huong-a/, huong-b/, huong-c/ cạnh script)
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw

W, H = 1440, 810
CHASSIS_Y = 690  # đáy thân toa
WHEEL_Y = 706
PUFF_TOP, PUFF_BOTTOM = 704, 772
HERE = Path(__file__).parent

CAR_COLORS = [(214, 92, 74), (90, 150, 214), (238, 196, 92), (120, 190, 140), (176, 128, 210)]
OBSTACLE = (150, 110, 80)


DECK = 36   # sàn nối mỗi đầu toa nhô ra trên hư không
DECK_THICK = 16


def draw_car(d, x0, x1, roof, color):
    """Thân toa lùi vào DECK px mỗi đầu; hai đầu là sàn nối mỏng DECK_THICK px nằm trên hư không.
    Hố khoét vào sàn nối làm người đứng đó rơi khỏi sân (D3)."""
    b0, b1 = x0 + DECK, x1 - DECK
    body = [(x, roof(x)) for x in range(b0, b1 + 1, 2)] + [(b1, CHASSIS_Y), (b0, CHASSIS_Y)]
    d.polygon(body, fill=color + (255,), outline=(60, 50, 70, 255))
    for a, b in ((x0, b0 + 2), (b1 - 2, x1)):
        deck = [(x, roof(x)) for x in range(a, b + 1, 2)] + [(x, roof(x) + DECK_THICK) for x in range(b, a - 1, -2)]
        d.polygon(deck, fill=tuple(int(c * 0.8) for c in color) + (255,), outline=(60, 50, 70, 255))
    d.rectangle([b0 + 6, CHASSIS_Y, b1 - 6, CHASSIS_Y + 6], fill=(70, 64, 80, 255))
    n = max(2, (b1 - b0) // 90)
    for k in range(n):
        cx = b0 + 26 + k * (b1 - b0 - 52) / max(1, n - 1)
        d.ellipse([cx - 12, CHASSIS_Y - 2, cx + 12, WHEEL_Y + 4], fill=(70, 64, 80, 255))


def draw_puff(d, x0, x1):
    """Đệm mây bất hoại dưới một toa, không vươn qua khe."""
    d.rounded_rectangle([x0 + 4, PUFF_TOP, x1 - 4, PUFF_BOTTOM - 16], 18, fill=(238, 242, 255, 255))
    step = 46
    x = x0 + 32
    while x <= x1 - 32:
        d.ellipse([x - 26, PUFF_TOP + 20, x + 26, PUFF_BOTTOM], fill=(238, 242, 255, 255))
        x += step


def build(name, cars, roof, obstacles, walls, spawns, note):
    out = HERE / name
    out.mkdir(exist_ok=True)
    dat = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hard = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dd, hd = ImageDraw.Draw(dat), ImageDraw.Draw(hard)
    for i, (x0, x1) in enumerate(cars):
        draw_car(dd, x0, x1, roof, CAR_COLORS[i % len(CAR_COLORS)])
        draw_puff(hd, x0 + DECK, x1 - DECK)
    for shape in obstacles:
        kind, box = shape[0], shape[1]
        if kind == "rect":
            dd.rounded_rectangle(box, 6, fill=OBSTACLE + (255,), outline=(60, 50, 70, 255))
        elif kind == "poly":
            dd.polygon(box, fill=OBSTACLE + (255,), outline=(60, 50, 70, 255))
    dat.save(out / "dat.png")
    hard.save(out / "nen-cung.png")
    json.dump({"walls": walls}, open(out / "chan.json", "w"))
    meta = {"name": name, "note": note, "cars": cars, "spawns": spawns,
            "gaps": [[cars[i][1], cars[i + 1][0]] for i in range(len(cars) - 1)]}
    json.dump(meta, open(out / "bo-cuc.json", "w"), ensure_ascii=False, indent=1)


def flat(y):
    return lambda x: y


# Hướng A · Toa hàng giữa: bốn khối, nóc phẳng, hai chồng thùng hàng hai bên khe giữa chắn bắn thẳng.
build(
    "huong-a",
    cars=[(24, 352), (376, 708), (732, 1064), (1088, 1416)],
    roof=flat(600),
    obstacles=[
        ("rect", [88, 536, 124, 600]),     # ống khói đầu máy (sau lưng điểm đứng trái)
        ("rect", [1316, 536, 1352, 600]),  # chòi canh toa cuối (sau lưng điểm đứng phải)
        ("rect", [632, 488, 700, 600]),    # chồng thùng trái khe giữa
        ("rect", [740, 488, 808, 600]),    # chồng thùng phải khe giữa
    ],
    walls=[[84, 128], [1312, 1356], [628, 704], [736, 812]],
    spawns=[200, 1240],
    note="Bốn khối, nóc phẳng y=600. Chắn giữa là hai chồng thùng cao 112 hai bên khe giữa: đạn thẳng chạm thùng, bắn vòng phải qua 'cổng hẹp'. Khe giữa thành hố bẫy khi thùng bị khoét.",
)


# Hướng B · Toa hai tầng: năm khối, toa giữa hai tầng cao hơn 90 px, có dốc bậc hai đầu để leo lên.
def roof_b(x):
    if 584 <= x <= 856:
        if x < 674:
            return 610 - (x - 584)
        if x > 766:
            return 520 + (x - 766)
        return 520
    return 610


build(
    "huong-b",
    cars=[(20, 290), (314, 560), (584, 856), (880, 1126), (1150, 1420)],
    roof=roof_b,
    obstacles=[
        ("poly", [(692, 520), (700, 494), (720, 482), (740, 494), (748, 520)]),  # vòm kính trên nóc
        ("rect", [84, 548, 118, 610]),
        ("rect", [1322, 548, 1356, 610]),
    ],
    walls=[[80, 122], [1318, 1360], [688, 752]],
    spawns=[200, 1240],
    note="Năm khối, nóc y=610. Toa giữa hai tầng cao hơn 90 px, hai đầu là dốc 45° leo được. Đứng trên nóc toa giữa là chỗ cao duy nhất; khoét dốc thì mất đường lên.",
)


# Hướng C · Thung lũng toa: năm khối, hai đầu cao, giữa thấp; toa giữa có khung cẩu hình cổng.
def roof_c(x):
    if x <= 324:
        return 560
    if x <= 584:
        return 560 + round((x - 324) * 60 / 260)
    if x <= 856:
        return 620
    if x <= 1116:
        return 620 - round((x - 856) * 60 / 260)
    return 560


build(
    "huong-c",
    cars=[(20, 300), (324, 584), (608, 832), (856, 1116), (1140, 1420)],
    roof=roof_c,
    obstacles=[
        ("rect", [652, 520, 672, 620]),  # chân cổng trái
        ("rect", [768, 520, 788, 620]),  # chân cổng phải
        ("rect", [640, 512, 800, 536]),  # xà cổng; khoảng trống dưới xà cao 84 px
        ("rect", [84, 500, 118, 560]),
        ("rect", [1322, 500, 1356, 560]),
    ],
    walls=[[636, 676], [764, 804], [80, 122], [1318, 1360]],
    spawns=[200, 1240],
    note="Năm khối, hai đầu cao y=560, dốc nhẹ xuống toa giữa y=620. Khung cẩu hình cổng trên toa giữa: đạn thấp xuyên qua lòng cổng, đạn cao chạm xà. Chân cổng chặn đi bộ; lòng cổng (cao 84) chỉ cho đạn thấp lọt qua.",
)
print("ok")
