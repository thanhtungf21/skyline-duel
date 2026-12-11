#!/usr/bin/env python3
"""Đăng ký tranh sinh vào khuôn B rồi xuất các lớp concept 1440 × 810."""
from bisect import bisect_right
from collections import deque
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

A = Path(__file__).resolve().parent
SOURCE = A.parent / "nguon"
MASK = A.parents[1] / "a/huong-b"
OUT = A / "lop"
SIZE = (1440, 810)
RESAMPLE = Image.Resampling.LANCZOS
LAYERS = ("troi", "canh-xa", "nen-cung", "dat", "trang-tri", "may-gan")

# Tọa độ x của mép sân, mép thành và chân từng khối ở bản B / tranh nguồn.
CARS = [
    ((20, 57, 254, 290), (19, 56, 254, 292)),
    ((314, 350, 524, 560), (312, 348, 528, 565)),
    ((584, 620, 674, 766, 820, 856), (580, 620, 674, 767, 820, 864)),
    ((880, 916, 1090, 1126), (878, 914, 1095, 1131)),
    ((1150, 1186, 1384, 1420), (1149, 1186, 1385, 1422)),
]
# Tách trần, thân, bánh và chân mây để biến dạng đều giữa các mốc.
ORDINARY_Y = ((548, 610, 626, 690, 711), (163, 234, 250, 316, 344))
CENTER_Y = ((482, 520, 610, 626, 690, 711), (108, 147, 234, 250, 316, 344))
CLOUD_Y = ((704, 714, 773), (333, 349, 396))


def remap(value, current, source):
    i = max(0, min(len(current) - 2, bisect_right(current, value) - 1))
    fraction = (value - current[i]) / (current[i + 1] - current[i])
    return round(source[i] + fraction * (source[i + 1] - source[i]))


def spill_free(name):
    """Mở rộng màu vẽ từ pixel chắc chắn ở trong hình để vật liệu đi hết khuôn cứng."""
    strip = Image.open(SOURCE / name).convert("RGB").resize((1440, 480), RESAMPLE)
    w, h = strip.size
    colors = list(strip.getdata())
    valid = bytearray(w * h)
    queue = deque()
    for y in range(100, 407):
        for x in range(w):
            at = y * w + x
            r, g, b = colors[at]
            if g <= 1.45 * max(r, b) + 18:
                valid[at] = 1
                queue.append(at)
    while queue:
        at = queue.popleft()
        for near in (at - w, at + w, at - 1 if at % w else -1, at + 1 if at % w < w - 1 else -1):
            if 0 <= near < len(colors) and not valid[near]:
                valid[near] = 1
                colors[near] = colors[at]
                queue.append(near)
    strip.putdata(colors)
    return strip


def registered_layer(strip, name, cloud=False):
    alpha = Image.open(MASK / f"{name}.png").getchannel("A")
    src, mask = strip.load(), alpha.load()
    paint = Image.new("RGB", SIZE)
    pixels = paint.load()
    for i, (target_x, source_x) in enumerate(CARS):
        y_map = CLOUD_Y if cloud else CENTER_Y if i == 2 else ORDINARY_Y
        for x in range(target_x[0], target_x[-1] + 1):
            sx = remap(x, target_x, source_x)
            if cloud:
                target_bottom = next((y for y in range(772, 703, -1) if mask[x, y]), 704)
                source_bottom = next((y for y in range(395, 351, -1)
                                      if max(src[sx, y]) > 120), 372)
            for y in range(704 if cloud else 482, 773 if cloud else 711):
                if not mask[x, y]:
                    continue
                sy = remap(y, *y_map)
                # Vành ống/chòi được căn riêng; cao độ gốc giữ nguyên.
                if i == 0 and y < 610:
                    sx = remap(x, (84, 101, 118), (78, 103, 127))
                elif i == 4 and y < 610:
                    sx = remap(x, (1322, 1339, 1356), (1320, 1342, 1363))
                    sy = remap(y, (548, 610), (169, 234))
                if cloud:
                    depth = (y - 704) / max(1, target_bottom - 704)
                    sy = round(345 + depth * (source_bottom - 345))
                color = src[sx, max(0, min(479, sy))]
                if i != 3 or y < 626 or y >= 690:
                    r, g, b = color
                    color = (r, min(g, max(r, b) + 7), b)
                if not cloud and i != 2 and 614 <= y <= 624 and (x < target_x[1] or x > target_x[-2]):
                    # Lộ đầu ván nối, tách màu khỏi gờ kim loại nằm trên thân toa.
                    r, g, b = color
                    grain = .83 if (x - target_x[0]) % 9 in (0, 1) else 1.0
                    color = (round(r * .86 * grain), round(g * .70 * grain), round(b * .92 * grain))
                if cloud and y in (706, 707, 708, 709) and mask[x, y - 2]:
                    rail = {706: (224, 206, 181), 707: (143, 123, 139),
                            708: (96, 81, 119), 709: (122, 103, 145)}[y]
                    color = tuple(round(a * .28 + b * .72) for a, b in zip(color, rail))
                pixels[x, y] = color

    inner_edge = ImageChops.subtract(alpha, alpha.filter(ImageFilter.MinFilter(3)))
    softened = Image.blend(paint, Image.new("RGB", SIZE, "#3b2b42" if cloud else "#38262f"), .44)
    paint.paste(softened, mask=inner_edge)

    if not cloud:
        lit = Image.new("L", SIZE)
        pen = ImageDraw.Draw(lit)
        for x in range(20, 1421):
            # Lấy mặt đi được bên dưới các vật chắn rời.
            expected = (max(520, 610 - min(x - 584, 856 - x)) if 584 <= x <= 856 else 610)
            hits = [y for y in range(expected - 2, expected + 4) if mask[x, y]]
            if hits:
                y = hits[0]
                pen.line((x, y + 1, x, y + 2), fill=150 if x < 856 else 125)
        paint.paste("#ffe6a1", mask=lit)
    if name == "dat":
        tail = ImageDraw.Draw(paint)
        tail.ellipse((1367, 645, 1383, 661), fill="#482938")
        tail.ellipse((1369, 647, 1381, 659), fill="#a33649")
        tail.ellipse((1370, 648, 1379, 657), fill="#e65355")
        tail.ellipse((1371, 648, 1376, 652), fill="#ffb28b")
    paint.putalpha(alpha)
    paint.save(OUT / f"{name}.png")


def sky_layers():
    sky = ImageOps.fit(Image.open(SOURCE / "troi.png").convert("RGB"), SIZE, RESAMPLE, centering=(.5, .6))
    sky.save(OUT / "troi.png")
    for part, box, opacity in (
        ("canh-xa", (0, 501, 1440, 792), .44),
        ("may-gan", (0, 778, 1440, 831), .72),
    ):
        paint = Image.open(SOURCE / f"{part}.png").convert("RGBA")
        if paint.getchannel("A").getextrema()[0] == 255:
            raise ValueError(f"{part} cần alpha từ ảnh nguồn")
        content = paint.getchannel("A").point(lambda a: 255 if a >= 16 else 0).getbbox()
        left, top, right, bottom = content
        bounds = (left, max(0, top - 8), right, min(paint.height, bottom + 8))
        paint = paint.crop(bounds).resize((box[2] - box[0], box[3] - box[1]), RESAMPLE)
        paint.putalpha(paint.getchannel("A").point(lambda a: round(a * opacity)))
        full = Image.new("RGBA", SIZE)
        full.paste(paint, box[:2])
        full.save(OUT / f"{part}.png")


def decorations():
    strip = Image.new("RGBA", SIZE)
    if (SOURCE / "khoi.png").exists():
        smoke = Image.open(SOURCE / "khoi.png").convert("RGBA")
        smoke = smoke.crop(smoke.getbbox()).resize((200, 105), RESAMPLE)
        smoke.putalpha(smoke.getchannel("A").point(lambda a: round(a * .78)))
        strip.paste(smoke, (94, 442))
    else:
        # Những lớp nhạt cách nhau tạo đường khói mỏng xuôi về sau đầu máy.
        for x, y, w, h, density in [
            (105, 541, 8, 5, 96), (114, 533, 11, 7, 93), (124, 522, 14, 8, 90),
            (141, 513, 18, 10, 84), (164, 504, 26, 11, 68), (190, 493, 31, 12, 47),
            (224, 487, 39, 13, 33), (247, 484, 44, 14, 20),
        ]:
            puff = Image.new("RGBA", SIZE)
            pen = ImageDraw.Draw(puff)
            pen.ellipse((x - w, y - h, x + w, y + h), fill=(98, 109, 142, density))
            pen.ellipse((x - w + 2, y - h - 3, x + w - 4, y + 1), fill=(255, 240, 223, density))
            strip.alpha_composite(puff.filter(ImageFilter.GaussianBlur(4)))
    streaks = Image.new("RGBA", SIZE)
    pen = ImageDraw.Draw(streaks)
    for x, y, length in [(277, 458, 154), (964, 527, 118), (1185, 487, 96), (115, 679, 93), (340, 743, 154)]:
        pen.ellipse((x, y, x + length, y + 2), fill=(255, 244, 213, 48))
    strip.alpha_composite(streaks.filter(ImageFilter.GaussianBlur(1)))
    strip.save(OUT / "trang-tri.png")


def main():
    strip = spill_free("tau.png")
    registered_layer(strip, "dat")
    registered_layer(strip, "nen-cung", cloud=True)
    sky_layers()
    decorations()
    composite = Image.new("RGBA", SIZE)
    for name in LAYERS:
        composite.alpha_composite(Image.open(OUT / f"{name}.png").convert("RGBA"))
    composite.convert("RGB").save(OUT / "ghep.png")


if __name__ == "__main__":
    main()
