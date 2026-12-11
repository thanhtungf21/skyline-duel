#!/usr/bin/env python3
"""Các tờ so phác, lớp tranh và thử viền hố ở cổng A."""
import math

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps
from do_hinh import measure
from dung_to_b import HERE, MAU, W, H, label

PHAC = HERE.parents[1] / "a/huong-a"
SIZE = (W, H)
TYPES = ("troi", "canh-xa", "nen-cung", "dat", "trang-tri", "may-gan")
KIND = ("đá núi", "gỗ sơn", "đá hố thang")


def rgba(path):
    return Image.open(path).convert("RGBA")


def checker(size, tile=12):
    w, h = size
    a = Image.new("RGBA", size, "#ededf0")
    d = ImageDraw.Draw(a)
    for y in range(0, h, tile):
        for x in range(y // tile % 2 * tile, w, tile * 2):
            d.rectangle((x, y, x + tile - 1, y + tile - 1), fill="#d4d5dd")
    return a


def draw_rim(art, hard, base, center, patterns, material, depth=0):
    # Lấy lát cắt 4 px cùng hình học với MatchRules; mép chỉ nằm trên pixel đất còn lại.
    x, y = center
    cut = Image.new("L", SIZE)
    d = ImageDraw.Draw(cut)
    for sx in range((x - 28) // 4 * 4, (x + 31) // 4 * 4, 4):
        dx = abs(sx + 2 - x)
        if dx >= 28:
            continue
        if depth:
            top = y - depth / 3
            bottom = top + depth * min(1, (28 - dx) / 7)
        else:
            dy = math.sqrt(28 ** 2 - dx ** 2)
            top, bottom = y - dy, y + dy
        d.rectangle((sx, math.ceil(top), sx + 3, math.ceil(bottom) - 1), fill=255)
    alpha = ImageChops.subtract(art.getchannel("A"), cut)
    edge = ImageChops.multiply(alpha, ImageChops.subtract(cut.filter(ImageFilter.MaxFilter(13)), cut))
    def textured_rim(pattern, mask):
        w, h = pattern.size
        core = pattern.crop((w // 6, h // 3, 5 * w // 6, 2 * h // 3))
        resized = core.resize((80, 80), Image.Resampling.LANCZOS)
        paint = Image.new("RGBA", SIZE)
        paint.paste(resized, (x - 40, y - 40))
        paint.putalpha(ImageChops.multiply(mask, paint.getchannel("A")))
        return paint

    if material == 1:
        timber = Image.new("L", SIZE)
        ImageDraw.Draw(timber).rectangle((758, 484, 789, 608), fill=255)
        paint = textured_rim(patterns[0], ImageChops.subtract(edge, timber))
        paint.alpha_composite(textured_rim(patterns[1], ImageChops.multiply(edge, timber)))
    else:
        paint = textured_rim(patterns[material], edge)
    field = base.copy()
    field.alpha_composite(hard)
    art = art.copy()
    art.putalpha(alpha)
    field.alpha_composite(art)
    field.alpha_composite(paint)
    return field.crop((x - 78, y - 50, x + 78, y + 70))


def revisions(concept):
    prior = rgba(HERE / "lan-1/00-concept.png")
    overview = Image.new("RGB", (2 * W + 24, H + 52), "#f4f1ec")
    d = ImageDraw.Draw(overview)
    for i, im in enumerate((prior, concept)):
        x = i * (W + 8) + 8
        label(d, (x + 4, 10), f"Cổng A · Lần {i + 1} · 1440 × 810", 22)
        overview.paste(im, (x, 42))
    overview.save(HERE / "01-lan-1-va-lan-2.png")

    zoom = Image.new("RGB", (1100, 1014), "#f4f1ec")
    d = ImageDraw.Draw(zoom)
    label(d, (14, 10), "Mép đá · phóng 3×", 25)
    panels = (("Sườn ngoài mỏm trái", (12, 490, 160, 676)),
              ("Chân núi trái", (120, 690, 290, 802)))
    y = 52
    for subject, box in panels:
        w, h = box[2] - box[0], box[3] - box[1]
        for i, im in enumerate((prior, concept)):
            x = 14 + 540 * i
            label(d, (x + 4, y), f"{subject} · lần {i + 1}", 17)
            cut = im.crop(box).resize((w * 3, h * 3), Image.Resampling.NEAREST)
            zoom.paste(cut, (x, y + 29))
        y += h * 3 + 38
    zoom.save(HERE / "01-mep-da-3x.png")


def main():
    concept = rgba(HERE / "00-concept.png")
    compare = Image.new("RGBA", (1460, 895), "#f4f1ec")
    draw = ImageDraw.Draw(compare)
    label(draw, (14, 8), "01 · So tranh với bản phác", 25)
    panels = ((concept, "Tranh cổng A", 10), (rgba(PHAC / "tong-quan.png"), "Bản phác đo luật", 730))
    for im, name, x in panels:
        label(draw, (x + 4, 42), name, 17)
        compare.paste(im.resize((710, 399), Image.Resampling.LANCZOS), (x, 72))

    overlay = concept.copy()
    for name, color in (("dat", "#fff07a"), ("nen-cung", "#70f6ff")):
        mask = rgba(PHAC / f"{name}.png").getchannel("A").point(lambda value: 255 if value > 100 else 0)
        edge = ImageChops.subtract(mask, mask.filter(ImageFilter.MinFilter(5)))
        overlay.paste(color, mask=edge)
    compare.paste(overlay.resize((710, 399), Image.Resampling.LANCZOS), (10, 480))
    label(draw, (16, 488), "Viền phác · vàng: đất khoét · lam: chân cứng", 15)
    measures = measure()
    label(draw, (748, 493), "Số đo từ alpha > 100 · lệch so với phác", 20)
    for i, (name, value) in enumerate(measures["rows"]):
        label(draw, (748, 534 + i * 34), f"{name}  ·  {value}", 16)
    a, b = measures["alpha_delta"]
    label(draw, (748, 790), f"Pixel đặc khác phác · đất {a:,} · chân cứng {b:,}", 18)
    a, b = measures["soft"]
    label(draw, (748, 824), f"Pixel mép alpha 1–100 · đất {a:,} · chân cứng {b:,}", 18)
    compare.convert("RGB").save(HERE / "01-so-phac.png")
    revisions(concept)

    layers = Image.new("RGBA", (1380, 1240), "#f4f1ec")
    d = ImageDraw.Draw(layers)
    label(d, (14, 8), "02 · Lớp tranh và mép hố", 26)
    pics = []
    for i, name in enumerate(TYPES):
        im = rgba(MAU / f"{name}.png")
        pics.append(im)
        card = checker((440, 247))
        card.alpha_composite(im.resize(card.size, Image.Resampling.LANCZOS))
        x, y = 14 + i % 3 * 455, 55 + i // 3 * 282
        label(d, (x + 3, y), f"{name}.png", 16)
        layers.paste(card, (x, y + 26))
    patterns = [rgba(MAU / f"vien-ho-{n}.png") for n in ("da", "go", "thang")]
    for i, pattern in enumerate(patterns):
        x, y = 14 + i * 455, 630
        label(d, (x + 4, y), f"Viền hố · {KIND[i]}", 17)
        card = checker((440, 123))
        card.alpha_composite(ImageOps.contain(pattern, (418, 104)), (10, 8))
        layers.paste(card, (x, y + 26))
    bg = pics[0].copy()
    bg.alpha_composite(pics[1])
    demos = (
        ("Mỏm · hố r28", (200, 470), 0, 0),
        ("Bậc thang · hố r28", (412, 568), 0, 0),
        ("Chân cổng · hố r28", (774, 603), 1, 0),
        ("Lu Gạch · miệng 56, sâu 24", (273, 470), 2, 24),
    )
    for i, (caption, center, material, depth) in enumerate(demos):
        x, y = 14 + i * 342, 842
        label(d, (x + 3, y), caption, 17)
        result = draw_rim(pics[3], pics[2], bg, center, patterns, material, depth)
        layers.paste(result.resize((312, 240), Image.Resampling.NEAREST), (x, y + 29))
    label(d, (18, 1130), "Hố minh họa ở cỡ 2× · xóa alpha và dán chất liệu vào phía trong mép còn lại", 20)
    layers.crop((0, 0, 1380, 1185)).convert("RGB").save(HERE / "02-lop.png")


if __name__ == "__main__":
    main()
