#!/usr/bin/env python3
"""Tách nền tranh lần 2 và đăng ký các mặt đi được trong khung 1440 × 810."""
from bisect import bisect_right
from collections import deque
from pathlib import Path
import runpy

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

A = Path(__file__).resolve().parent
SOURCE = A.parent / "nguon"
MASK = A.parents[1] / "a/huong-b"
OUT = A / "lop"
SIZE = (1440, 810)
RESAMPLE = Image.Resampling.LANCZOS
LAYERS = ("troi", "canh-xa", "nen-cung", "dat", "trang-tri", "may-gan")
CAR_X = ((20, 290), (314, 560), (584, 856), (880, 1126), (1150, 1420))


def project(value, output, source):
    i = min(len(output) - 2, max(0, bisect_right(output, value) - 1))
    t = (value - output[i]) / (output[i + 1] - output[i])
    return round(source[i] + t * (source[i + 1] - source[i]))


def isolate(image, is_foreground):
    """Key xanh và giữ thành phần liên thông chính trong ô của một vật thể."""
    image = image.convert("RGB")
    rgb = list(image.getdata())
    w, h = image.size
    valid = bytearray(is_foreground(*pixel) for pixel in rgb)
    largest = []
    for start in range(len(valid)):
        if not valid[start]:
            continue
        found = [start]
        queue = deque([start])
        valid[start] = 0
        while queue:
            at = queue.popleft()
            for near in (at - w, at + w, at - 1 if at % w else -1,
                         at + 1 if at % w != w - 1 else -1):
                if 0 <= near < len(valid) and valid[near]:
                    valid[near] = 0
                    queue.append(near)
                    found.append(near)
        if len(found) > len(largest):
            largest = found
    rgba = [(0, 0, 0, 0)] * len(rgb)
    for at in largest:
        r, g, b = rgb[at]
        rgba[at] = r, min(g, round(max(r, b) * 1.80 + 10)), b, 255
    out = Image.new("RGBA", image.size)
    out.putdata(rgba)
    return out


def over_green(r, g, b):
    return g <= 1.45 * max(r, b) + 14


def over_green_mint(r, g, b):
    return g <= 2.10 * max(r, b) + 14


def hard_alpha(im):
    im.putalpha(im.getchannel("A").point(lambda a: 255 if a >= 140 else 0))
    return im


def source_piece(strip, box):
    tile = isolate(strip.crop(box), over_green)
    return tile.crop(tile.getbbox())


def roof_y(x, i):
    if i == 2:
        return max(520, 610 - min(x - 584, 856 - x))
    return 610


def paint_car(source, shoulders, i, out, obstacle=None):
    """Căn theo đường đi được, lấy biên thân và gầm trực tiếp từ tranh đã key."""
    xl, xr = CAR_X[i]
    deck = Image.new("RGBA", (xr - xl + 1, source.height))
    left, right = shoulders
    for a, b, c, d in ((0, left, 0, 36), (left, right, 36, deck.width - 36),
                       (right, source.width, deck.width - 36, deck.width)):
        part = source.crop((a, 0, b, source.height)).resize((d - c, source.height), RESAMPLE)
        deck.paste(part, (c, 0))
    hard_alpha(deck)
    pix = deck.load()
    out_px = out.load()
    for dx in range(deck.width):
        x = xl + dx
        solid = [sy for sy in range(deck.height) if pix[dx, sy][3]]
        if not solid:
            continue
        src_top = solid[0]
        top = roof_y(x, i)
        # Thân và bánh dùng một mốc dọc chung. Chỉ nắn bề dày của phần ván hẫng.
        tip = len(solid) < 28 and (dx < 48 or dx >= deck.width - 48)
        if tip:
            # Ván hẫng có thớ được trang trí cả trong phần có alpha.
            anchors = (top, top + 16), (src_top, max(src_top + 1, solid[-1]))
            bottom = top + 16
        else:
            anchors = (top, 713), (src_top, deck.height - 1)
            bottom = 713
        for y in range(top, bottom + 1):
            sy = project(y, *anchors)
            r, g, b, a = pix[dx, sy]
            if a:
                if tip and i != 2 and 4 <= y - top <= 14:
                    seam = .88 if dx % 9 in (0, 1) else 1
                    r, g, b = round(r * .90 * seam), round(g * .76 * seam), round(b * .90 * seam)
                out_px[x, y] = r, g, b, a

    light = Image.new("L", SIZE)
    pen = ImageDraw.Draw(light)
    for x in range(xl, xr + 1):
        top = roof_y(x, i)
        if out_px[x, top + 1][3]:
            pen.line((x, top + 1, x, top + 2), fill=145 if i == 2 else 174)
    glint = Image.new("RGBA", SIZE, (255, 221, 145))
    glint.putalpha(ImageChops.multiply(light, out.getchannel("A")))
    out.alpha_composite(glint)

    if obstacle:
        asset, box = obstacle
        asset = hard_alpha(asset.resize((box[2] - box[0], box[3] - box[1]), RESAMPLE))
        out.alpha_composite(asset, box[:2])


def paint_stairs(train):
    """Bậc ván và tay vịn đồng sơn vào dốc, dùng alpha tranh hiện có."""
    alpha = train.getchannel("A")
    overlay = Image.new("RGBA", SIZE)
    pen = ImageDraw.Draw(overlay)
    for mirror in (False, True):
        def at(x, y):
            return (1440 - x if mirror else x, y)
        # Nét xiên mảnh là trụ đồng, các đầu bậc có mặt gỗ sáng và cổ bậc sẫm.
        for x in range(593, 674, 9):
            y = 610 - (x - 584)
            pen.line((at(x - 7, y + 9), at(x + 1, y + 9)), fill=(105, 54, 32, 230), width=3)
            pen.line((at(x - 7, y + 6), at(x + 2, y + 6)), fill=(255, 223, 151, 191), width=2)
            pen.line((at(x + 1, y + 5), at(x + 1, y + 12)), fill=(144, 74, 44, 178), width=2)
    overlay.putalpha(ImageChops.multiply(overlay.getchannel("A"), alpha))
    train.alpha_composite(overlay)


def train_layer():
    strip = Image.open(SOURCE / "tau-v2.png").convert("RGB").resize((1440, 480), RESAMPLE)
    cuts = ((10, 233, 302, 368), (305, 233, 572, 368), (575, 145, 868, 368),
            (872, 233, 1136, 368), (1141, 233, 1431, 368))
    walls = {
        0: ((74, 153, 137, 235), (82, 548, 121, 612)),
        2: ((687, 91, 754, 147), (690, 482, 751, 527)),
        4: ((1308, 143, 1369, 235), (1320, 548, 1359, 612)),
    }
    train = Image.new("RGBA", SIZE)
    for i, box in enumerate(cuts):
        chip = strip.crop(box)
        if i == 2:
            # Tách thanh vịn và các khoảng trống phía trên bậc vào lớp trang trí.
            pix = chip.load()
            for sx in range(chip.width):
                x = sx + box[0]
                stair_tread = max(145, 236 - min(x - 584, 855 - x))
                for y in range(box[1], min(235, stair_tread)):
                    pix[sx, y - box[1]] = (0, 255, 0)
        piece = isolate(chip, over_green_mint if i == 3 else over_green)
        bounds = piece.getbbox()
        probe_row = 315 - box[1]
        shoulders = piece.getchannel("A").crop((0, probe_row, piece.width, probe_row + 1)).getbbox()
        shoulders = (shoulders[0] - bounds[0], shoulders[2] - bounds[0])
        piece = piece.crop(bounds)
        obstacle = (source_piece(strip, walls[i][0]), walls[i][1]) if i in walls else None
        paint_car(piece, shoulders, i, train, obstacle)
    paint_stairs(train)
    clean_alpha(train).save(OUT / "dat.png")


def clouds():
    cloud = Image.open(SOURCE / "may-v2.png")
    cloud = isolate(cloud, over_green)
    cloud = cloud.crop(cloud.getbbox())
    out = Image.new("RGBA", SIZE)
    for i, (x, width) in enumerate(((57, 198), (349, 177), (619, 202), (915, 177), (1185, 198))):
        source = ImageOps.mirror(cloud) if i in (1, 4) else cloud
        adjusted = hard_alpha(source.resize((width, (68, 65, 71, 65, 68)[i]), RESAMPLE))
        # Thanh ray chìm trong mặt đệm tới chân bánh.
        rail = Image.new("RGBA", adjusted.size)
        d = ImageDraw.Draw(rail)
        d.rounded_rectangle((13, 3, width - 14, 9), 3, fill=(106, 97, 139, 225))
        d.line((19, 4, width - 20, 4), fill=(245, 219, 175, 255), width=2)
        rail.putalpha(ImageChops.multiply(rail.getchannel("A"), adjusted.getchannel("A")))
        adjusted.alpha_composite(rail)
        out.alpha_composite(adjusted, (x, 699))
    clean_alpha(out).save(OUT / "nen-cung.png")


def clean_alpha(layer):
    """Khử lỗ và mẩu rời dưới 16 px do tách nền hoặc thu nhỏ."""
    clean = runpy.run_path(str(A.parents[2] / "cong-cu/alpha_to_terrain.py"))["clean"]
    w, h = layer.size
    pixels = list(layer.getdata())
    original = bytearray(bool(pixel[3]) for pixel in pixels)
    mask = original[:]
    clean(mask, w, h)
    for i, (before, after) in enumerate(zip(original, mask)):
        if before == after:
            continue
        if not after:
            pixels[i] = (0, 0, 0, 0)
            continue
        x, y = i % w, i // w
        around = [pixels[py * w + px] for py in range(max(0, y - 2), min(h, y + 3))
                  for px in range(max(0, x - 2), min(w, x + 3)) if original[py * w + px]]
        if not around:
            around = [(92, 61, 64, 255)]
        pixels[i] = tuple(round(sum(p[c] for p in around) / len(around)) for c in range(3)) + (255,)
    layer.putdata(pixels)
    return layer


def trim_transparent(im, threshold=16):
    a = im.getchannel("A")
    box = a.point(lambda v: 255 if v >= threshold else 0).getbbox()
    return im.crop((max(0, box[0] - 6), max(0, box[1] - 6), min(im.width, box[2] + 6), min(im.height, box[3] + 6)))


def sky_layers():
    sky = ImageOps.fit(Image.open(SOURCE / "troi.png").convert("RGB"), SIZE, RESAMPLE, centering=(.5, .6))
    sky.save(OUT / "troi.png")
    for part, box, opacity in (
        ("canh-xa", (0, 481, 1440, 765), .77),
        ("may-gan", (0, 749, 1440, 832), .88),
    ):
        paint = trim_transparent(Image.open(SOURCE / f"{part}.png").convert("RGBA"))
        paint = paint.resize((box[2] - box[0], box[3] - box[1]), RESAMPLE)
        paint.putalpha(paint.getchannel("A").point(lambda a: round(a * opacity)))
        full = Image.new("RGBA", SIZE)
        full.paste(paint, box[:2])
        full.save(OUT / f"{part}.png")


def decorations():
    strip = Image.new("RGBA", SIZE)
    smoke = trim_transparent(Image.open(SOURCE / "khoi-v2.png").convert("RGBA"), 25)
    smoke = smoke.resize((758, 140), RESAMPLE)
    smoke.putalpha(smoke.getchannel("A").point(lambda a: round(a * .87)))
    strip.alpha_composite(smoke, (88, 416))
    streaks = Image.new("RGBA", SIZE)
    pen = ImageDraw.Draw(streaks)
    for x, y, length, a in [(48, 397, 104, 98), (382, 394, 148, 120), (842, 456, 134, 115),
                            (1017, 511, 161, 120), (1210, 574, 123, 125), (39, 582, 93, 105),
                            (325, 701, 131, 110), (899, 686, 103, 105)]:
        pen.polygon(((x, y + 2), (x + length // 3, y), (x + length, y + 1), (x + length // 3, y + 3)),
                    fill=(255, 247, 223, a))
    strip.alpha_composite(streaks.filter(ImageFilter.GaussianBlur(.55)))
    # Tay vịn bậc bằng đồng, một dải mảnh nằm trong lớp không va chạm.
    rail = Image.new("RGBA", SIZE)
    d = ImageDraw.Draw(rail)
    for a, b in ((589, 667), (851, 773)):
        sign = 1 if b > a else -1
        d.line((a, 596, b, 518), fill="#76462d", width=5)
        d.line((a, 594, b, 516), fill="#e9af5f", width=3)
        for offset in (0, 25, 50, 78):
            x, y = a + offset * sign, 595 - offset
            d.line((x, y, x, y + 13), fill="#a56b3c", width=3)
            d.line((x - 1, y + 2, x - 1, y + 10), fill="#efb96c", width=2)
            d.ellipse((x - 3, y - 3, x + 3, y + 3), fill="#d8904d", outline="#9b583c")
            d.ellipse((x - 2, y - 2, x, y), fill="#fff0b2")
    strip.alpha_composite(rail)
    strip.save(OUT / "trang-tri.png")


def main():
    train_layer()
    clouds()
    sky_layers()
    decorations()
    composite = Image.new("RGBA", SIZE)
    for name in LAYERS:
        composite.alpha_composite(Image.open(OUT / f"{name}.png").convert("RGBA"))
    composite.convert("RGB").save(OUT / "ghep.png")


if __name__ == "__main__":
    main()
