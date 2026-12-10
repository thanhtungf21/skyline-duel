"""Ghép tờ duyệt A1 · B từ concept ImageGen và tài sản Skyline."""
from functools import lru_cache
from math import atan2, cos, dist, hypot, radians, sin
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
ART = ROOT / "art"
ARSENAL = ART / "equipment/arsenal"
H = 33  # Quy ước concept, px ở khung 960 × 540
RESAMPLE = Image.Resampling.LANCZOS
BG, CARD, TILE = "#101f2a", "#182f3b", "#294451"
INK, MUTED, GOLD = "#fff1db", "#b5cbd0", "#ffcc76"

NORMAL_LENGTH = 0.74
POW_LENGTH = 0.79
BODY_ORIGIN = (574, 1083)
SHOULDER = (563, 958)
BODY_SCALE = H / (732 * 0.9802334)


def read(path):
    return Image.open(path).convert("RGBA")


def crop_alpha(im):
    box = im.getchannel("A").point(lambda value: 255 if value > 15 else 0).getbbox()
    return im.crop(box)


def artwork(path):
    raw = read(path)
    alpha = bytearray()
    for r, g, b, a in raw.getdata():
        # Khóa phông xanh của concept khi ghép vào tờ duyệt.
        alpha.append(0 if g > 1.20 * max(r, b) + 15 else a)
    raw.putalpha(Image.frombytes("L", raw.size, bytes(alpha)))
    return crop_alpha(raw)


def fit(im, length):
    scale = length / max(im.size)
    return im.resize(tuple(max(1, round(dim * scale)) for dim in im.size), RESAMPLE)


def paste(im, sprite, point, anchor=(0.5, 0.5)):
    im.alpha_composite(sprite, tuple(round(v - a * d) for v, a, d in zip(point, anchor, sprite.size)))


@lru_cache
def font(size, bold=False):
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/{name}", size)


def label(im, xy, value, size=16, color=INK, bold=False, anchor="la", stroke=0):
    ImageDraw.Draw(im).text(xy, value, font=font(size, bold), fill=color, anchor=anchor,
                            stroke_width=stroke, stroke_fill=BG)


def box(im, xy, size, color=CARD):
    x, y = xy
    w, h = size
    ImageDraw.Draw(im).rounded_rectangle((x, y, x + w - 1, y + h - 1), 10, fill=color)


def line(im, points, color=MUTED):
    ImageDraw.Draw(im).line(points, color, width=1)


def tile(im, xy, side, sprite, length, silhouette=False):
    box(im, xy, (side, side), TILE)
    icon = fit(sprite, length)
    if silhouette:
        mask = icon.getchannel("A")
        icon = Image.new("RGBA", icon.size, INK)
        icon.putalpha(mask)
    paste(im, icon, (xy[0] + side / 2, xy[1] + side / 2))


def limb(im, part, a, b, start, turn, scale):
    ax, ay = a
    rest = atan2(b[1] - ay, b[0] - ax)
    delta = turn - rest
    c, s = cos(delta) / scale, sin(delta) / scale
    x, y = start
    matrix = (c, s, ax - c * x - s * y, -s, c, ay + s * x - c * y)
    im.alpha_composite(part.transform(im.size, Image.Transform.AFFINE, matrix, Image.Resampling.BICUBIC))


FIT = ART / "equipment/body/chuan/fit"
MANNEQUIN = read(FIT / "body_hold.png")
TORSO = MANNEQUIN.crop((0, 0, 980, 1126))
ARM = (
    (MANNEQUIN.crop((993, 843, 1333, 1063)), (90, 110), (290, 135)),
    (MANNEQUIN.crop((1538, 893, 1908, 1058)), (45, 70), (305, 85)),
)
COMPACT_POSE = (26, -72)
PREVIOUS_POSE = (12, -49)


def hold_joints(pose=COMPACT_POSE):
    shoulder = tuple((point - origin) * BODY_SCALE for point, origin in zip(SHOULDER, BODY_ORIGIN))
    joints = [shoulder]
    for (_, a, b), angle in zip(ARM, pose):
        turn = radians(angle)
        length = hypot(b[0] - a[0], b[1] - a[1]) * BODY_SCALE
        x, y = joints[-1]
        joints.append((x + length * cos(turn), y + length * sin(turn)))
    return joints


def item_position(hand):
    return hand[0] + 1.5, hand[1] - 0.8


def binary_alpha(icon):
    return icon.getchannel("A").point(lambda a: 255 if a >= 128 else 0)


def actor(item, ratio, grip, zoom, left, pose=COMPACT_POSE):
    scale = zoom * BODY_SCALE
    width, height = round(120 * zoom), round(73 * zoom)
    x, y = width / 2, 62 * zoom
    layer = Image.new("RGBA", (width, height))

    def rig(dx, dy):
        return x + dx * zoom, y + dy * zoom

    torso = fit(TORSO, max(TORSO.size) * scale)
    body_anchor = (BODY_ORIGIN[0] / 980, BODY_ORIGIN[1] / 1126)
    paste(layer, torso, (x, y), body_anchor)

    shoulder, elbow, hand = hold_joints(pose)
    limb(layer, *ARM[0], rig(*shoulder), radians(pose[0]), scale)
    paste(layer, fit(item, H * ratio * zoom), rig(*item_position(hand)), grip)
    limb(layer, *ARM[1], rig(*elbow), radians(pose[1]), scale)
    if left:
        layer = ImageOps.mirror(layer)
    return layer, (x, y)


def hold(im, feet, item, ratio, grip, *, zoom=1, left=False, pose=COMPACT_POSE):
    layer, local_feet = actor(item, ratio, grip, zoom, left, pose)
    paste(im, layer, (feet[0] - local_feet[0], feet[1] - local_feet[1]), (0, 0))


def span(im, cx, y, length, text):
    x0, x1 = round(cx - length / 2), round(cx + length / 2)
    line(im, ((x0, y), (x1, y)), GOLD)
    for x in (x0, x1):
        line(im, ((x, y - 4), (x, y + 4)), GOLD)
    label(im, (cx, y + 8), text, 15, GOLD, anchor="ma")


def ratio_text(ratio):
    return f"{ratio:.2f}".replace(".", ",") + " H"


def compare_arms(pow_):
    im = Image.new("RGBA", (900, 499), BG)
    label(im, (25, 19), "Đối chiếu tay cầm · B Pow v1", 30, bold=True)
    label(im, (25, 66), "Cùng sprite body_hold, cùng tỉ lệ. Chấm vàng đánh dấu vai, khuỷu và nắm tay.", 16, MUTED)
    zoom = 5
    for i, (title, pose) in enumerate((("Dáng trước", PREVIOUS_POSE), ("Dáng gập mới", COMPACT_POSE))):
        x = 25 + 435 * i
        feet = (x + 179, 379)
        box(im, (x, 102), (415, 326))
        label(im, (x + 20, 121), title, 21, bold=True)
        hold(im, feet, pow_, POW_LENGTH, (0.5, 0.5), zoom=zoom, pose=pose)
        joints = hold_joints(pose)
        points = [(feet[0] + px * zoom, feet[1] + py * zoom) for px, py in joints]
        line(im, points, GOLD)
        draw = ImageDraw.Draw(im)
        for px, py in points:
            draw.ellipse((px - 4, py - 4, px + 4, py + 4), fill=GOLD, outline=BG, width=2)
        reach = f"{dist(joints[0], joints[-1]):.1f}".replace(".", ",")
        label(im, (x + 20, 396), f"Vai → nắm tay · {reach} px", 15, GOLD)
    label(im, (25, 447), "Ở khung 960 × 540, bắp tay 9,3 px và cẳng tay 12,0 px trong cả hai dáng.", 15, MUTED)
    im.convert("RGB").save(OUT / "doi-chieu-tay.png", optimize=True)


def preview_640(normal, pow_):
    scene = read(ART / "skyport.webp").resize((960, 540), RESAMPLE)
    scene.alpha_composite(Image.new("RGBA", scene.size, (18, 37, 55, 105)))
    draw = ImageDraw.Draw(scene)
    for x in (15, 495):
        draw.rounded_rectangle((x, 294, x + 449, 361), 12, fill="#345663", outline="#243945", width=3)
        draw.rounded_rectangle((x, 294, x + 449, 304), 5, fill="#e5b979")

    poses = [
        ("Thường", 100, normal, NORMAL_LENGTH, (0.43, 0.5), False),
        ("Pow", 335, pow_, POW_LENGTH, (0.5, 0.5), False),
        ("Thường", 625, normal, NORMAL_LENGTH, (0.43, 0.5), True),
        ("Pow", 860, pow_, POW_LENGTH, (0.5, 0.5), True),
    ]
    for _, x, art, ratio, grip, left in poses:
        hold(scene, (x, 294), art, ratio, grip, left=left)

    small = scene.resize((640, 360), RESAMPLE)
    label(small, (20, 16), "B · Dáng cầm ở 640 × 360", 21, bold=True, stroke=2)
    label(small, (20, 47), "Ghép tĩnh từ body_hold trên nền Bến Mây", 13, stroke=2)

    for index, title in enumerate(("Quay phải", "Quay trái")):
        box(small, (index * 320 + 66, 109), (188, 29))
        label(small, (index * 320 + 160, 114), title, 15, bold=True, anchor="ma")
    box(small, (10, 244), (620, 106), BG)
    label(small, (20, 250), "Vùng tay ×3", 13, bold=True)
    item_x, item_y = item_position(hold_joints()[-1])
    for state, x, art, ratio, grip, left in poses:
        cx = round(x * 2 / 3)
        label(small, (cx, 206), state, 14, GOLD if state == "Pow" else INK, anchor="ma")
        direction = -1 if left else 1
        w, h = fit(art, H * ratio).size
        weapon_x = round((x + (item_x + w * (0.5 - grip[0])) * direction) * 2 / 3)
        weapon_y = round((294 + item_y + h * (0.5 - grip[1])) * 2 / 3)
        detail = small.crop((weapon_x - 17, weapon_y - 11, weapon_x + 17, weapon_y + 11))
        paste(small, detail.resize((102, 66), Image.Resampling.NEAREST), (cx, 308))
    small.convert("RGB").save(OUT / "boomerang-640.png", optimize=True)
    return small


def page():
    normal = artwork(OUT / "nguon/b-thuong.png")
    pow_ = artwork(OUT / "nguon/b-pow.png")
    pow_v2 = artwork(OUT / "nguon/b-pow-v2.png")

    im = Image.new("RGBA", (1050, 1130), BG)
    label(im, (30, 22), "Boomerang · B Ba cánh chữ Y", 36, bold=True)
    label(im, (31, 77), "A1 · Duyệt dáng cầm và khung 640", 19, MUTED)
    box(im, (30, 118), (990, 601))

    for index, (title, item, ratio, grip) in enumerate((
        ("Thường", normal, NORMAL_LENGTH, (0.43, 0.5)),
        ("Pow v1", pow_, POW_LENGTH, (0.5, 0.5)),
        ("Pow v2", pow_v2, POW_LENGTH, (0.5, 0.5)),
    )):
        cx = 195 + index * 330
        if index:
            line(im, ((cx - 165, 140), (cx - 165, 697)), TILE)
        label(im, (cx, 145), title, 23, GOLD if index == 1 else INK, True, anchor="ma")
        art = fit(item, 188 * ratio)
        if index == 2:
            art.putalpha(art.getchannel("A").point(lambda value: round(value * 0.42)))
        paste(im, art, (cx, 264))
        span(im, cx, 355, max(art.size), ratio_text(ratio))
        if index == 2:
            label(im, (cx, 412), "không chọn", 16, MUTED, anchor="ma")
            continue

        hold(im, (cx - 45, 524), item, ratio, grip, zoom=3)
        tile(im, (cx - 120, 550), 82, item, 64)
        tile(im, (cx - 21, 550), 48, item, 38)
        label(im, (cx - 79, 638), "Ô lớn", 13, MUTED, anchor="ma")
        label(im, (cx + 3, 605), "48 px", 13, MUTED, anchor="ma")
        tile(im, (cx + 44, 550), 28, item, 20)
        tile(im, (cx + 79, 550), 28, item, 20, silhouette=True)
        label(im, (cx + 75, 585), "20 px", 13, MUTED, anchor="ma")
        mask = binary_alpha(fit(item, 20))
        zoom = Image.new("RGBA", mask.size, INK)
        zoom.putalpha(mask)
        box(im, (cx + 42, 608), (68, 68), TILE)
        paste(im, zoom.resize((zoom.width * 3, zoom.height * 3), Image.Resampling.NEAREST),
              (cx + 76, 642))
        label(im, (cx + 76, 682), "Hình bóng ×3", 12, MUTED, anchor="ma")

    paste(im, preview_640(normal, pow_), (30, 740), (0, 0))
    x = 686
    box(im, (x, 740), (334, 360))
    label(im, (x + 16, 755), "So cỡ với bộ arsenal", 21, bold=True)
    label(im, (x + 16, 786), "Cùng thước · H = 104 px", 15, MUTED)
    comparisons = [
        ("Phi Tiêu", crop_alpha(read(ARSENAL / "dart.png")), 25 / H),
        ("Lựu Đạn", crop_alpha(read(ARSENAL / "grenade.png")), 28 / H),
        ("B Thường", normal, NORMAL_LENGTH),
        ("B Pow v1", pow_, POW_LENGTH),
    ]
    for i, (name, sprite, ratio) in enumerate(comparisons):
        cx = x + 92 + i % 2 * 150
        cy = 853 + i // 2 * 132
        paste(im, fit(sprite, 104 * ratio), (cx, cy))
        label(im, (cx, cy + 49), name, 14, anchor="ma")
        label(im, (cx, cy + 68), ratio_text(ratio), 13, MUTED, anchor="ma")
    im.convert("RGB").save(OUT / "boomerang-dang.png", optimize=True)
    compare_arms(pow_)


if __name__ == "__main__":
    page()
