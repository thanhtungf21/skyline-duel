"""Dựng tờ duyệt A1 từ ba ảnh nguồn ImageGen và ma-nơ-canh Skyline."""
import csv
import json
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
ART = ROOT / "art"
ARSENAL = ART / "equipment/arsenal"
FIT = ART / "equipment/body/chuan/fit"
P2 = ROOT / "captures/2026-12-10/mb18-tay-ngan/out/b2"
P2_DATA = json.loads((P2 / "than-cam.json").read_text())
P2_THROW = P2_DATA["bodies"]["mannequin"]["throw"]
H, KUNAI, SHURIKEN = 33, 14, 25
BG, CARD, WELL = "#142331", "#1c3142", "#304856"
INK, MUTED, GOLD = "#f4f5f2", "#b8ccd4", "#ffe1a1"
RESAMPLE = Image.Resampling.LANCZOS
VARIANTS = (
    ("a", "Cánh thẳng", "Kunai lá hẹp · shuriken 4 cánh thẳng", 0.35),
    ("b", "Cánh liềm", "Kunai lá rộng có khía · shuriken 4 cánh cong", 0.32),
    ("c", "Sáu cánh", "Kunai ngắn, vòng lớn · shuriken 6 cánh", 0.40),
)
POSES = ("Đứng đeo", "Bò đeo", "Cầm kunai P2", "Cầm Pow P2")


def read(path):
    return Image.open(path).convert("RGBA")


def fit(sprite, span):
    scale = span / max(sprite.size)
    return sprite.resize(tuple(max(1, round(d * scale)) for d in sprite.size), RESAMPLE)


def put(layer, sprite, at, anchor=(0.5, 0.5)):
    layer.alpha_composite(sprite, tuple(round(v - a * d) for v, a, d in zip(at, anchor, sprite.size)))


@lru_cache
def cutout(key):
    raw = read(OUT / f"nguon/{key}-goc.png")
    w, h = raw.size
    pair = []
    for left, right in ((0, w // 2), (w // 2, w)):
        crop = raw.crop((left, 0, right, h))
        alpha = [0 if g > max(r, b) * 1.16 + 22 else 255 for r, g, b, _ in crop.getdata()]
        crop.putalpha(Image.frombytes("L", crop.size, bytes(alpha)))
        pair.append(crop.crop(crop.getbbox()))
    return tuple(pair)


@lru_cache
def font(size, bold=False):
    style = "-Bold" if bold else ""
    return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{style}.ttf", size)


def label(im, at, value, size=16, color=INK, bold=False, anchor="la"):
    ImageDraw.Draw(im).text(at, value, fill=color, font=font(size, bold), anchor=anchor)


def panel(im, bounds, fill=CARD):
    ImageDraw.Draw(im).rounded_rectangle(bounds, radius=8, fill=fill)


def silhouette(sprite):
    mask = Image.new("RGBA", sprite.size, INK)
    mask.putalpha(sprite.getchannel("A"))
    return mask


def square(im, center, side, sprite, length, flat=False):
    x, y = center
    d = side // 2
    panel(im, (x - d, y - d, x + d - 1, y + d - 1), WELL)
    reduced = fit(sprite, length)
    put(im, silhouette(reduced) if flat else reduced, center)


def span(im, x, y, length, caption):
    draw = ImageDraw.Draw(im)
    l, r = x - length / 2, x + length / 2
    draw.line((l, y, r, y), fill=GOLD)
    for edge in (l, r):
        draw.line((edge, y - 4, edge, y + 4), fill=GOLD)
    label(im, (x, y + 6), caption, 13, GOLD, anchor="ma")


def on_frame(layer, source, rect, point, zoom):
    x, y, w, h = rect
    layer.alpha_composite(source.resize((round(w * zoom), round(h * zoom)), RESAMPLE),
                          (round(point[0] + x * zoom), round(point[1] + y * zoom)))


def intersection(sprite, other):
    overlap = ImageChops.multiply(sprite.getchannel("A"), other.getchannel("A"))
    return sum(overlap.histogram()[128:])


@lru_cache
def mannequin(pose, zoom):
    size = round(112 * zoom), round(80 * zoom)
    torso, head = (Image.new("RGBA", size) for _ in range(2))
    feet = (56 * zoom, 67 * zoom)
    if pose == 0:
        # Đứng là phép ghép concept: thân Phi công chính diện với đầu ngang Model B.
        pilot = read(ART / "equipment/body/chuan/body_front.png")
        body = ImageOps.grayscale(pilot).convert("RGBA")
        body.putalpha(pilot.getchannel("A"))
        on_frame(torso, body, (-10, -25, 20, 25), feet, zoom)
        data = P2_THROW["head"]
        x, y, w, h = data["rect"]
        on_frame(head, read(P2 / data["file"]), (x - 8, y - 13, w, h), feet, zoom)
    elif pose == 1:
        original = read(FIT / "body_ground_1.png")
        neck_to_feet = (-490, -855)
        scale = H / 560
        rect = tuple(d * scale for d in (*neck_to_feet, *original.size))
        zone = Image.open(FIT / "zones/body_ground_1-đầu.png").convert("L")
        head_source = original.copy()
        head_source.putalpha(ImageChops.multiply(original.getchannel("A"), zone))
        original.putalpha(ImageChops.subtract(original.getchannel("A"), head_source.getchannel("A")))
        on_frame(torso, original, rect, feet, zoom)
        on_frame(head, head_source, rect, feet, zoom)
    else:
        data = P2_THROW["head"]
        on_frame(torso, read(P2 / P2_THROW["file"]), P2_THROW["rect"], feet, zoom)
        on_frame(head, read(P2 / data["file"]), data["rect"], feet, zoom)
    return torso, head, feet


def actor(key, grip, pose, zoom=1, left=False, *, overlay=False):
    kunai, shuriken = cutout(key)
    torso, head, feet = mannequin(pose, zoom)
    layer, weapon = (Image.new("RGBA", torso.size) for _ in range(2))

    def at(dx, dy):
        return feet[0] + dx * zoom, feet[1] + dy * zoom

    if pose < 2:
        mount = (-12, -22) if pose == 0 else (-16, -13)
        star = shuriken.rotate(-10, Image.Resampling.BICUBIC, expand=True)
        put(weapon, fit(star, SHURIKEN * zoom), at(*mount))
        layer.alpha_composite(weapon)
        layer.alpha_composite(torso)
        harness = Image.new("RGBA", layer.size)
        draw = ImageDraw.Draw(harness)
        start, end = ((-9, -21), (5, -13)) if pose == 0 else ((-12, -15), (1, -8))
        for width, color in ((3.4, "#272732"), (1.6, "#a87957")):
            draw.line((at(*start), at(*end)), fill=color, width=max(1, round(width * zoom)))
        harness.putalpha(ImageChops.multiply(harness.getchannel("A"), torso.getchannel("A")))
        layer.alpha_composite(harness)
        put(layer, fit(kunai.rotate(-57, Image.Resampling.BICUBIC, expand=True), 8 * zoom),
            at(mount[0] + 5, mount[1] + 2))
        layer.alpha_composite(head)
    else:
        hand = tuple(P2_THROW["fist_from_feet"])
        if pose == 2:
            put(weapon, fit(kunai, KUNAI * zoom), at(*hand), (grip, 0.5))
        else:
            star = shuriken.rotate(-14, Image.Resampling.BICUBIC, expand=True)
            put(weapon, fit(star, SHURIKEN * zoom), at(*hand), (0.38, 0.69))
        layer.alpha_composite(torso)
        layer.alpha_composite(head)
        layer.alpha_composite(weapon)
        # Một nắm bầu, đặt trên chính tâm nắm P2 để hiện tiếp xúc.
        x, y = at(*hand)
        rx, ry = 2.9 * zoom, 3.05 * zoom
        ImageDraw.Draw(layer).ellipse((x - rx, y - ry, x + rx, y + ry), fill="#a39c91",
                                     outline="#343536", width=max(1, round(0.65 * zoom)))
    if overlay:
        for region, color in ((torso, (76, 211, 230)), (head, (255, 131, 123))):
            intersection_alpha = ImageChops.multiply(weapon.getchannel("A"), region.getchannel("A"))
            tint = Image.new("RGBA", layer.size, color)
            tint.putalpha(intersection_alpha.point(lambda a: 178 if a >= 128 else 0))
            layer.alpha_composite(tint)
    if left:
        layer, weapon, torso, head = map(ImageOps.mirror, (layer, weapon, torso, head))
    return layer, intersection(weapon, torso), intersection(weapon, head)


def preview_640(key, name, grip):
    im = read(ART / "skyport.webp").resize((640, 360), RESAMPLE)
    im.alpha_composite(Image.new("RGBA", im.size, (12, 28, 40, 95)))
    label(im, (20, 14), f"{key.upper()} · {name} · 640 × 360", 23, bold=True)
    label(im, (20, 45), "Ghép tĩnh A1 trên nền Bến Mây", 13, MUTED)
    draw = ImageDraw.Draw(im)
    for row, left in enumerate((False, True)):
        top = 78 + row * 91
        panel(im, (20, top, 619, top + 82), CARD)
        label(im, (73, top + 33), "Quay trái" if left else "Quay phải", 13, anchor="ma")
        for pose, caption in enumerate(POSES):
            x = 163 + 128 * pose
            sample, _, _ = actor(key, grip, pose, 2 / 3, left)
            put(im, sample, (x, top + 25))
            draw.line((x - 33, top + 43, x + 32, top + 43), fill=WELL)
            label(im, (x, top + 56), caption, 12, anchor="ma")
    panel(im, (20, 262, 619, 340), CARD)
    for x, sprite, span_px, caption in (
        (165, cutout(key)[0], KUNAI, "Thường · kunai"),
        (470, cutout(key)[1], SHURIKEN, "Pow · 1 shuriken"),
    ):
        sample = fit(sprite, span_px * 2 / 3)
        put(im, sample, (x, 290))
        label(im, (x, 311), f"{caption} · {max(sample.size)} px", 13, anchor="ma")
    filename = OUT / f"phi-tieu-640-{key}.png"
    im.convert("RGB").save(filename, optimize=True)
    return im


def overlap_sheet():
    table = Image.new("RGBA", (1780, 1160), BG)
    label(table, (26, 18), "Vùng chồng và dáng cầm P2", 30, bold=True)
    label(table, (26, 60), "×4 · lam: giao thân · hồng: giao đầu · số đo tính trước lớp che", 16, MUTED)
    rows = []
    for index, (key, name, _, grip) in enumerate(VARIANTS):
        top = 105 + 348 * index
        panel(table, (24, top, 1756, top + 326))
        label(table, (41, top + 12), f"{key.upper()} · {name}", 20, bold=True)
        for pose, caption in enumerate(POSES):
            x = 242 + 432 * pose
            label(table, (x, top + 46), caption, 17, anchor="ma")
            for left in (False, True):
                for zoom in (1, 2 / 3, 4):
                    sample, body, head = actor(key, grip, pose, zoom, left, overlay=True)
                    rows.append((key.upper(), caption, "trái" if left else "phải",
                                 {1: "960", 2 / 3: "640", 4: "×4"}[zoom], body, head))
                    if zoom == 4:
                        crop = sample.crop(sample.getbbox())
                        put(table, crop, (x + (104 if left else -104), top + 173))
                        label(table, (x + (104 if left else -104), top + 299),
                              f"{'Trái' if left else 'Phải'} · {body}/{head}", 13, MUTED, anchor="ma")
    table.convert("RGB").save(OUT / "phi-tieu-vung-chong.png", optimize=True)
    with (OUT / "vung-chong.csv").open("w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(("phuong_an", "tu_the", "huong", "luoi", "than_px", "dau_px"))
        writer.writerows(rows)
    assert len(rows) == 3 * 4 * 2 * 3
    for i in range(0, len(rows), 6):
        assert [r[4:] for r in rows[i:i+3]] == [r[4:] for r in rows[i+3:i+6]]


def main():
    sheet = Image.new("RGBA", (1570, 1680), BG)
    label(sheet, (25, 18), "Phi Tiêu · A1 chọn dáng", 34, bold=True)
    label(sheet, (26, 64), "Thường · kunai thép trắng xanh     Pow · một shuriken thép sáng, viền vàng kem", 18, MUTED)
    for idx, (key, name, notes, grip) in enumerate(VARIANTS):
        x = 25 + 515 * idx
        kunai, star = cutout(key)
        panel(sheet, (x, 104, x + 489, 1371))
        label(sheet, (x + 18, 117), f"{key.upper()} · {name}", 27, bold=True)
        label(sheet, (x + 18, 154), notes, 15, MUTED)
        put(sheet, fit(kunai, 106), (x + 117, 243))
        put(sheet, fit(star, 188), (x + 337, 267))
        span(sheet, x + 117, 292, 106, "14 px · 0,42 H")
        span(sheet, x + 337, 373, 188, "25 px · 0,76 H")
        label(sheet, (x + 18, 410), "Hình bóng · cùng cạnh lớn nhất 20 px", 15, MUTED)
        square(sheet, (x + 379, 420), 30, kunai, 20, flat=True)
        square(sheet, (x + 436, 420), 30, star, 20, flat=True)
        for row, caption in enumerate(POSES):
            y = 460 + row * 155
            label(sheet, (x + 17, y - 9), caption, 16, GOLD)
            for left in (False, True):
                sample, _, _ = actor(key, grip, row, 2.6, left)
                put(sheet, sample, (x + (364 if left else 122), y + 62))
                label(sheet, (x + (364 if left else 122), y + 128),
                      "← Trái" if left else "Phải →", 13, MUTED, anchor="ma")
        label(sheet, (x + 18, 1084), "Ô trang bị · 144 × 144 và 48 × 48", 15, MUTED)
        for xx, sprite in ((x + 130, kunai), (x + 355, star)):
            square(sheet, (xx, 1185), 144, sprite, 110)
            square(sheet, (xx, 1301), 48, sprite, 36)
        preview_640(key, name, grip)

    label(sheet, (25, 1390), "Đối chiếu nhận diện · mọi món có cạnh lớn nhất 25 px ở 960×540", 20, bold=True)
    label(sheet, (25, 1425), "Ảnh lớn ×4 và mẫu 1:1 · cùng tỉ lệ đối chiếu, món khác theo hình đang dùng", 14, MUTED)
    comparisons = [(f"Phi Tiêu {key.upper()}", cutout(key)[1]) for key, *_ in VARIANTS] + [
        (name, read(ARSENAL / f"{key}.png")) for key, name in (
            ("dart", "Phi Tiêu hiện tại"), ("grenade", "Lựu Đạn"), ("brick", "Lu Gạch"),
            ("cannon", "Pháo"), ("arsenal", "Túi Vũ Khí"), ("medicine", "Tủ Thuốc"),
        )
    ]
    for i, (name, sprite) in enumerate(comparisons):
        x = 105 + i * 170
        square(sheet, (x, 1515), 124, sprite, 100)
        put(sheet, fit(sprite, 25), (x, 1601))
        label(sheet, (x, 1630), name, 14, anchor="ma")
    sheet.convert("RGB").save(OUT / "phi-tieu-dang.png", optimize=True)
    overlap_sheet()
    print("Đã tạo tờ chính, tờ vùng chồng, ba khung 640×360 và 72 số đo.")


if __name__ == "__main__":
    main()
