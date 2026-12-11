#!/usr/bin/env python3
"""Thay phần kính trong toa bằng họa tiết rèm lần 1 và làm mềm mép ngoài."""
from math import hypot

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from ghep_lop import A, LAYERS, OUT, RESAMPLE, SOURCE, SIZE

BASE = A / "lan-2"
# Các hộp kính tính từ mép trong nẹp đồng, tọa độ x/y gồm cả pixel biên.
CABIN = (187, 637, 237, 660)
WINDOW_ROWS = (
    ((370, 640, 394, 655), (409, 640, 433, 655), (448, 640, 473, 655), (487, 640, 512, 655)),
    ((710, 560, 731, 579),),
    ((650, 626, 675, 650), (698, 628, 727, 650), (748, 628, 774, 650)),
    ((934, 638, 959, 656), (974, 638, 998, 656), (1014, 638, 1037, 656), (1053, 638, 1076, 656)),
    ((1211, 638, 1243, 656), (1269, 638, 1301, 656), (1328, 638, 1361, 656)),
)
UPPER_SIDES = (
    ((665, 556), (673, 556), (678, 560), (689, 560), (692, 564),
     (692, 578), (689, 582), (681, 582), (675, 579), (665, 578), (663, 573)),
    ((751, 560), (761, 560), (768, 555), (774, 555), (776, 558),
     (776, 574), (774, 578), (763, 580), (758, 583), (750, 582), (748, 578), (748, 564)),
)


def pane_texture():
    source = Image.open(SOURCE / "tau.png").convert("RGB")
    scale = source.width / 1440
    donor = source.crop(tuple(round(v * scale) for v in (367, 258, 395, 286)))
    # Dùng lại nét rèm và phản sáng chéo từ tranh lần 1.
    return Image.blend(donor, Image.new("RGB", donor.size, "#b9ccd3"), .13)


def place_pane(art, glass, box, polygon=None, cabin=False):
    x0, y0, x1, y1 = box
    w, h = x1 - x0 + 1, y1 - y0 + 1
    fill = glass.resize((w, h), RESAMPLE)
    if cabin:
        # Cabin vẫn là một ô kính rộng với hai rèm hẹp.
        left = round(glass.width * .36)
        right = round(glass.width * .63)
        inset = 12
        fill.paste(glass.crop((0, 0, left, glass.height)).resize((inset, h), RESAMPLE), (0, 0))
        fill.paste(glass.crop((left, 0, right, glass.height)).resize((w-2*inset, h), RESAMPLE), (inset, 0))
        fill.paste(glass.crop((right, 0, glass.width, glass.height)).resize((inset, h), RESAMPLE), (w-inset, 0))
    mask = Image.new("L", (w, h))
    draw = ImageDraw.Draw(mask)
    if polygon:
        draw.polygon([(x - x0, y - y0) for x, y in polygon], fill=255)
    else:
        draw.rounded_rectangle((0, 0, w - 1, h - 1), radius=3, fill=255)
    # Làm mềm vào phía trong kính, giữ nẹp đồng.
    inset_mask = mask.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(.70))
    mask = ImageChops.multiply(mask, ImageChops.lighter(mask.point(lambda v: v * 3 // 4), inset_mask))
    art.paste(fill, (x0, y0), mask)


def repaint_windows(original):
    pane = pane_texture()
    art = original.convert("RGB")
    place_pane(art, pane, CABIN, cabin=True)
    for group in WINDOW_ROWS:
        for i, box in enumerate(group):
            # Đổi hướng nếp rèm giữa hai cửa kề nhau.
            texture = pane if i % 2 == 0 else pane.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            place_pane(art, texture, box)
    for poly in UPPER_SIDES:
        xs, ys = zip(*poly)
        place_pane(art, pane, (min(xs), min(ys), max(xs), max(ys)), poly)
    art.putalpha(original.getchannel("A"))
    return art


def soften_edge(layer):
    src = layer.load()
    out = layer.copy()
    dst = out.load()
    w, h = layer.size
    alpha = layer.getchannel("A")
    # Chỉ lấy dải 2 pixel bên ngoài viền đất đặc.
    band = ImageChops.subtract(alpha.filter(ImageFilter.MaxFilter(5)), alpha)
    offsets = [(dx, dy, 1.0 if hypot(dx, dy) == 1 else .55 if abs(dx) == abs(dy) else .20)
               for dy in range(-2, 3) for dx in range(-2, 3) if 0 < hypot(dx, dy) <= 2]
    count = 0
    left, top, right, bottom = band.getbbox()
    for y in range(top, bottom):
        for x in range(left, right):
            if src[x, y][3] or not band.getpixel((x, y)):
                continue
            neighbors = [(src[x + dx, y + dy], weight) for dx, dy, weight in offsets
                         if 0 <= x + dx < w and 0 <= y + dy < h and src[x + dx, y + dy][3] > 100]
            if neighbors:
                weight = sum(v for _, v in neighbors)
                rgb = tuple(round(sum(c[i] * v for c, v in neighbors) / weight) for i in range(3))
                dst[x, y] = (*rgb, min(100, round(49 * weight)))
                count += 1
    after = out.getchannel("A")
    solid = lambda a: 255 if a > 100 else 0
    assert after.point(solid).tobytes() == alpha.point(solid).tobytes()
    return out, count


def main():
    for name in ("dat", "nen-cung"):
        old = Image.open(BASE / f"{name}.png").convert("RGBA")
        edited = repaint_windows(old) if name == "dat" else old
        new, count = soften_edge(edited)
        new.save(OUT / f"{name}.png")
        print(f"{name}: {count} pixel mép mềm")
    composite = Image.new("RGBA", SIZE)
    for name in LAYERS:
        composite.alpha_composite(Image.open(OUT / f"{name}.png").convert("RGBA"))
    composite.convert("RGB").save(OUT / "ghep.png")


if __name__ == "__main__":
    main()
