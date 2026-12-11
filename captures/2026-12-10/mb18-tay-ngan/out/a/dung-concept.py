"""Dựng concept MB-18 và đo vùng chồng bằng Pillow. Chạy bằng python3."""
import csv
import json
import re
from dataclasses import dataclass, replace
from functools import lru_cache
from math import asin, atan2, cos, degrees, dist, radians, sin, sqrt
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
BODY = ROOT / "art/equipment/body/chuan"
FIT = BODY / "fit"
ARSENAL = ROOT / "art/equipment/arsenal"
BOOM = ROOT / "captures/2026-12-10/vu-khi-boomerang/out/a1/nguon"
CATALOG = json.loads((ROOT / "equipment/catalog.json").read_text())
WEAPON_FIT = json.loads((ROOT / "equipment/weapon_fit.json").read_text())
CANVASES = json.loads((FIT / "fit.json").read_text())["canvases"]
RULES = (ROOT / "battle/match_rules.gd").read_text()
H = 33
CANVAS_K = 81 * 0.75 * 0.24 / (520 - 203)
BASE = (112, 72)
FEET = (48, 58)
HOLD_FEET = (574 - 4 / CANVAS_K, 1083)
BG, CARD, INK, MUTED = "#101c27", "#1d3240", "#fff4dd", "#b9cbd3"
GOLD, RED, GREEN, CYAN = "#ffd079", "#ff6d84", "#abf0ad", "#72eaff"
ANGLE_SAMPLES = (0, 45, 78)
HELD_ANGLES = (15, 45, 78)


def numeric_constant(name):
    return tuple(map(float, re.findall(r"-?\d+(?:\.\d+)?", re.search(
        rf"^const {name} := (?:Vector2\()?([^\n)]+)", RULES, re.M
    )[1])))


RULE_SHOULDER = numeric_constant("HOLD_SHOULDER")
OLD_REACH, = numeric_constant("HOLD_REACH")
OLD_LIFT = numeric_constant("HOLD_ARM_DEGREES")
FIXED = numeric_constant("MUZZLE_OFFSET")


@dataclass(frozen=True)
class Arm:
    name: str
    upper: float
    fore: float
    hand_run: float
    diameter: float
    reach: float
    lift: tuple


def read(path):
    with Image.open(path) as image:
        return image.convert("RGBA")


def dimensions(image, scale):
    return tuple(max(1, round(length * scale)) for length in image.size)


def move(a, b, k=1.0):
    return a[0] + b[0] * k, a[1] + b[1] * k


def delta(a, b):
    return a[0] - b[0], a[1] - b[1]


def rotated(a, angle):
    c, s = cos(angle), sin(angle)
    return a[0] * c - a[1] * s, a[0] * s + a[1] * c


def along(a, b, fraction):
    return move(a, delta(b, a), fraction)


def angle_of(a, b):
    x, y = delta(b, a)
    return atan2(y, x)


def affine(image, size, anchor, at, scale, turn=0.0, across=None, rest=0.0,
           resample=Image.Resampling.BICUBIC):
    across = scale if across is None else across
    # Đổi hệ đích về trục xương, chia theo hai trục rồi đổi về hệ ảnh nguồn.
    u = rotated((cos(turn) / scale, -sin(turn) / across), rest)
    v = rotated((sin(turn) / scale, cos(turn) / across), rest)
    ax, ay = anchor
    x, y = at
    inverse = (u[0], v[0], ax - u[0] * x - v[0] * y,
               u[1], v[1], ay - u[1] * x - v[1] * y)
    return image.transform(size, Image.Transform.AFFINE, inverse, resample)


def on_canvas(image, size, anchor, at, scale, turn=0):
    return affine(image, size, anchor, at, scale, turn)


MANNEQUIN = read(FIT / "body_hold.png")
MASK = Image.open(FIT / CANVASES["body_hold"]["head_zone"]).convert("L")
HOLD_CROP = (0, 0, 980, 1126)
UPPER = MANNEQUIN.crop((993, 843, 1333, 1063))
FORE = MANNEQUIN.crop((1538, 893, 1908, 1058))
UPPER_ANCHOR = (90, 110)
UPPER_END = (290, 135)
FORE_ANCHOR = (45, 70)
FORE_END = (305, 85)
WRIST = along(FORE_ANCHOR, FORE_END, 0.71)
GLOVE_LEFT = 218
MANNEQUIN_SHOULDER = tuple(v * CANVAS_K for v in delta((563, 958), HOLD_FEET))
FORE_LENGTH = dist(FORE_ANCHOR, FORE_END) * CANVAS_K
UPPER_LENGTH = dist(UPPER_ANCHOR, UPPER_END) * CANVAS_K
OLD = Arm("Hiện tại", UPPER_LENGTH, FORE_LENGTH, 0, 0, OLD_REACH, OLD_LIFT)


def candidate(name, reach_h, upper_h, fore_h, diameter_h):
    reach, upper, fore, diameter = (n * H for n in (reach_h, upper_h, fore_h, diameter_h))
    lift = tuple(degrees(asin((RULE_SHOULDER[1] - y) / reach)) for y in (-5.2, -4.55))
    bend = radians(15)
    # Giữ đúng tầm vai → tâm nắm khi gập 15° ở khuỷu. Phần còn lại là cổ tay → tâm nắm.
    hand_run = sqrt(reach ** 2 - (upper * sin(bend)) ** 2) - upper * cos(bend) - fore
    return Arm(name, upper, fore, hand_run, diameter, reach, lift)


OPTIONS = (
    candidate("T1", .45, .20, .18, .22),
    candidate("T2", .40, .18, .15, .24),
    candidate("T3", .35, .16, .12, .25),
)
CANNON, GRENADE, DART, NORMAL, POW = "Pháo", "Lựu Đạn", "Phi Tiêu", "B Thường", "B Pow v1"
WEAPONS = (CANNON, GRENADE, DART, NORMAL, POW)
HELD = (CANNON, GRENADE)
BOOMERANGS = (NORMAL, POW)


def fist(arm, aim, shoulder=RULE_SHOULDER):
    start, end = arm.lift
    lift = start + (end - start) * (min(90, max(0, aim)) / 90)
    return move(shoulder, rotated((arm.reach, 0), -radians(lift)))


def joints(arm, shoulder, grip):
    span = dist(shoulder, grip)
    fore = arm.fore + arm.hand_run
    if not abs(arm.upper - fore) < span < arm.upper + fore:
        raise ValueError(f"{arm.name}: nắm tay vượt tầm với")
    direction = tuple(x / span for x in delta(grip, shoulder))
    down = (-direction[1], direction[0])
    if down[1] < 0:
        down = (-down[0], -down[1])
    side = (arm.upper ** 2 - fore ** 2 + span ** 2) / (2 * span)
    elbow = move(move(shoulder, direction, side), down, sqrt(arm.upper ** 2 - side ** 2))
    wrist = along(elbow, grip, arm.fore / fore)
    return shoulder, elbow, wrist, grip


def boom_art(path):
    sprite = read(path)
    alpha = bytes(0 if g > 1.20 * max(r, b) + 15 else a for r, g, b, a in sprite.getdata())
    sprite.putalpha(Image.frombytes("L", sprite.size, alpha))
    box = sprite.getchannel("A").point(lambda v: 255 if v > 15 else 0).getbbox()
    return sprite.crop(box)


def weapon_item(key):
    return next(entry for entry in CATALOG["slots"]["weapon"] if entry["item_id"] == f"weapon_{key}")


@lru_cache
def weapon_art(name):
    if name in HELD:
        key = "cannon" if name == CANNON else "grenade"
        image = read(ARSENAL / f"{key}.png")
        k = WEAPON_FIT[key].get("size", 28) / max(image.size)
        pivot = (0.93, 0.48) if name == CANNON else (0.855, 0.419)
        grip_fraction = move(pivot, WEAPON_FIT[key]["hand"])
        grip = tuple(p * n for p, n in zip(grip_fraction, image.size))
        return image, grip, k
    if name == DART:
        # Hình viên tiêu đang cầm, theo BattleWeaponArt.projectile().
        image = Image.new("RGBA", (160, 80))
        drawing = ImageDraw.Draw(image)
        points = [(0, 10), (50, 25), (150, 40), (50, 55), (0, 70), (20, 40), (0, 10)]
        drawing.polygon(points, fill="#cf9cf8")
        drawing.line(points, fill="#26263b", width=10, joint="curve")
        drawing.line((80, 40, 140, 40), fill="#e3e9ff", width=11)
        return image, (72, 54), .078
    is_pow = name == POW
    image = boom_art(BOOM / ("b-pow.png" if is_pow else "b-thuong.png"))
    fx = .50 if is_pow else .43
    return image, (image.width * fx, image.height * .50), H * (.79 if is_pow else .74) / max(image.size)


def point(p, zoom):
    return tuple(v * zoom for v in move(FEET, p))


def layer_size(zoom):
    return tuple(round(n * zoom) for n in BASE)


@lru_cache
def head_mask(zoom):
    return affine(MASK, layer_size(zoom), HOLD_FEET, point((0, 0), zoom), CANVAS_K * zoom,
                  resample=Image.Resampling.NEAREST)


def weapon_layer(arm, aim, name, zoom):
    hand = fist(arm, aim)
    if name is None:
        return Image.new("RGBA", layer_size(zoom)), hand, None
    sprite, grip, scale = weapon_art(name)
    turn = -radians(aim)
    muzzle = None
    if name in HELD:
        key = "cannon" if name == CANNON else "grenade"
        muzzle = move(hand, rotated(weapon_item(key)["hold"]["muzzle_from_grip"], turn))
    if name == DART:
        muzzle = FIXED
    return on_canvas(sprite, layer_size(zoom), grip, point(hand, zoom), scale * zoom, turn), hand, muzzle


def count_overlap(weapon, mask):
    # Mọi alpha > 0 đều tính, kể cả viền khử răng cưa. Mặt nạ gốc là ảnh L.
    return sum(ImageChops.multiply(weapon.getchannel("A").point(lambda a: 255 if a else 0),
                                  mask.point(lambda m: 255 if m else 0)).histogram()[1:])


def coverage(arm, aim, name, zoom):
    return count_overlap(weapon_layer(arm, aim, name, zoom)[0], head_mask(zoom))


@lru_cache
def pilot_hold():
    sheet = read(BODY / "body_hold.png")
    sheet = sheet.resize(dimensions(sheet, 2), Image.Resampling.NEAREST)
    canvas = Image.new("RGBA", MANNEQUIN.size)
    canvas.alpha_composite(sheet, (30, 740))  # HOLD_ORIGIN trừ sheet_offset của fit.json.
    torso = canvas.crop(HOLD_CROP)
    torso.paste(0, (0, 0, 980, 743))
    return torso, canvas.crop((993, 843, 1333, 1063)), canvas.crop((1538, 893, 1908, 1058))


def arm_layers(arm, rig, zoom, upper_sprite=UPPER, fore_sprite=FORE):
    shoulder, elbow, wrist, hand = rig
    size = layer_size(zoom)
    k = CANVAS_K * zoom
    upper = affine(upper_sprite, size, UPPER_ANCHOR, point(shoulder, zoom),
                   arm.upper * zoom / dist(UPPER_ANCHOR, UPPER_END), angle_of(shoulder, elbow), k,
                   angle_of(UPPER_ANCHOR, UPPER_END))
    turn = angle_of(elbow, hand)
    rest = angle_of(FORE_ANCHOR, FORE_END)
    if not arm.hand_run:
        fore = affine(fore_sprite, size, FORE_ANCHOR, point(elbow, zoom), k, turn, k, rest)
        return upper, fore
    sleeve = fore_sprite.crop((0, 0, 235, fore_sprite.height))
    fore = affine(sleeve, size, FORE_ANCHOR, point(elbow, zoom),
                  arm.fore * zoom / dist(FORE_ANCHOR, WRIST), turn, k, rest)
    glove = fore_sprite.crop((GLOVE_LEFT, 0, fore_sprite.width, fore_sprite.height))
    glove_anchor = (FORE_END[0] - GLOVE_LEFT, FORE_END[1])
    glove_scale = arm.diameter * zoom / max(glove.getchannel("A").getbbox()[3] -
                                            glove.getchannel("A").getbbox()[1], glove.width)
    fore.alpha_composite(affine(glove, size, glove_anchor, point(hand, zoom), glove_scale, turn, glove_scale, rest))
    return upper, fore


def actor(arm, aim, name, zoom, facing=1, marks=False, pilot=False):
    torso, upper_part, fore_part = pilot_hold() if pilot else (MANNEQUIN.crop(HOLD_CROP), UPPER, FORE)
    layer = on_canvas(torso, layer_size(zoom), HOLD_FEET, point((0, 0), zoom), CANVAS_K * zoom)
    weapon, hand, muzzle = weapon_layer(arm, aim, name, zoom)
    rig = joints(arm, MANNEQUIN_SHOULDER, hand)
    upper, fore = arm_layers(arm, rig, zoom, upper_part, fore_part)
    layer.alpha_composite(upper)
    layer.alpha_composite(weapon)
    layer.alpha_composite(fore)
    if pilot:
        head = CANVASES["body_hold"]["head"]
        head_corner = move(head["at"], (217, 242), head["scale"])
        at = point(tuple(v * CANVAS_K for v in delta(head_corner, HOLD_FEET)), zoom)
        for name in ("head_side.png", "hair_side.png"):
            layer.alpha_composite(on_canvas(read(BODY / name), layer.size, (0, 0), at,
                                            2 * head["scale"] * CANVAS_K * zoom))
    if facing == -1:
        layer = ImageOps.mirror(layer)
    if marks:
        draw = ImageDraw.Draw(layer)
        points = [point(p, zoom) for p in (*rig, muzzle) if p is not None]
        if facing == -1:
            points = [(layer.width - x, y) for x, y in points]
        draw.line((points[0], points[1], points[3]), fill="#ffebba", width=1)
        for index, color in ((0, RED), (1, GOLD), (3, CYAN)):
            x, y = points[index]
            draw.ellipse((x - 3, y - 3, x + 3, y + 3), fill=color, outline=BG, width=1)
        if muzzle is not None:
            x, y = points[-1]
            draw.ellipse((x - 5, y - 5, x + 5, y + 5), outline=GREEN, width=2)
    return layer


@lru_cache
def font(size, bold=False):
    filename = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/{filename}", size)


def text(page, at, value, size=17, color=INK, bold=False, anchor="la", stroke=0):
    ImageDraw.Draw(page).text(at, value, font=font(size, bold), fill=color, anchor=anchor,
                              stroke_width=stroke, stroke_fill=BG)


def box(page, bounds, color=CARD):
    ImageDraw.Draw(page).rounded_rectangle(bounds, radius=9, fill=color)


def title(page, first, second):
    text(page, (24, 18), first, 28, bold=True)
    text(page, (25, 57), second, 16, MUTED)


def line(page, points, fill=MUTED, width=1):
    ImageDraw.Draw(page).line(points, fill=fill, width=width)


def guide_height(page, x, y, zoom):
    height = H * zoom
    line(page, ((x, y), (x, y + height)), GOLD)
    for row in (y, y + height):
        line(page, ((x - 4, row), (x + 4, row)), GOLD)
    text(page, (x - 7, y + height / 2), "H", 14, GOLD, anchor="rm")


def place_actor(page, rendered, feet, zoom, facing=1):
    point_x = FEET[0] if facing == 1 else BASE[0] - FEET[0]
    page.alpha_composite(rendered, (round(feet[0] - point_x * zoom), round(feet[1] - FEET[1] * zoom)))


def save(page, name):
    page.convert("RGB").save(OUT / name, optimize=True)


def compare():
    page = Image.new("RGBA", (1120, 435), BG)
    title(page, "MB-18 · Ba tỉ lệ tay trên ma-nơ-canh", "Dáng cầm ở 0° · H = 33 px ở 960 × 540 · Hình trên tờ phóng ×5")
    z = 5
    for i, arm in enumerate((OLD, *OPTIONS)):
        x = 20 + i * 273
        box(page, (x, 92, x + 260, 381))
        text(page, (x + 16, 101), arm.name, 21, GOLD if arm == PICK else INK, True)
        feet = (x + 124, 341)
        place_actor(page, actor(arm, 0, None, z, marks=True), feet, z)
        line(page, ((x + 12, feet[1]), (x + 248, feet[1])), "#537080")
        guide_height(page, x + 29, feet[1] + (148 - HOLD_FEET[1]) * CANVAS_K * z, z)
        fist_label = f"  ·  Nắm {arm.diameter / H:.2f} H" if arm.diameter else ""
        arm_label = "Tay ≈ 0,65 H" if arm == OLD else f"Tay {arm.reach / H:.2f} H".replace(".", ",")
        text(page, (x + 16, 350), arm_label + fist_label.replace(".", ","), 16)
    text(page, (25, 399), "Đỏ · vai     Vàng · khuỷu     Lam · tâm nắm tay", 16, MUTED)
    save(page, "01-ba-ti-le.png")


def aim_sheet(arm):
    page = Image.new("RGBA", (1310, 1098), BG)
    title(page, f"{arm.name} · Góc ngắm và vùng đầu",
          "Đỏ · vai    Vàng · khuỷu    Lam · nắm tay    Vòng lục · đầu nòng hoặc điểm phóng cố định")
    labels = ("Pháo", "Lựu Đạn", "Phi Tiêu (ném)", "Boomerang B Thường", "Boomerang B Pow v1")
    for column, (facing, angle) in enumerate((facing, angle) for facing in (1, -1) for angle in ANGLE_SAMPLES):
        x = 26 + column * 211
        arrow = "→" if facing == 1 else "←"
        text(page, (x + 101, 92), f"{arrow}  {angle}°", 22, bold=True, anchor="ma")
        for row, (name, label) in enumerate(zip(WEAPONS, labels)):
            y = 129 + row * 185
            box(page, (x, y, x + 200, y + 173))
            if column in (0, 3):
                text(page, (x + 9, y + 7), label, 14, bold=True)
            feet = (x + (76 if facing == 1 else 124), y + 120)
            place_actor(page, actor(arm, angle, name, 2.6, facing, marks=True), feet, 2.6, facing)
            line(page, ((x + 10, feet[1]), (x + 190, feet[1])), "#537080")
            px = overlap_at_facing(arm, angle, name, facing, 1)
            dense_px = overlap_at_facing(arm, angle, name, facing, 4)
            text(page, (x + 100, y + 147), f"{px} px  ·  ×4 {dense_px}", 15,
                 RED if px or dense_px else GREEN, bold=True, anchor="ma")
    text(page, (26, 1064), "Số đầu tính ở 960 × 540. Số sau đếm trên lưới ×4. Boomerang chưa có điểm phóng chốt.", 15, MUTED)
    save(page, f"02-goc-ngam-{arm.name.lower()}.png")


def overlap_at_facing(arm, angle, name, facing, zoom):
    weapon = weapon_layer(arm, angle, name, zoom)[0]
    mask = head_mask(zoom)
    if facing == -1:
        weapon, mask = ImageOps.mirror(weapon), ImageOps.mirror(mask)
    return count_overlap(weapon, mask)


def prone_scene(arm, zoom):
    source = read(FIT / "body_ground_0.png")
    config = CANVASES["body_ground_0"]
    head_mask_source = Image.open(FIT / config["head_zone"]).convert("L")
    k = 81 * 0.75 * 0.24 / (519 - 271)
    feet = (447 - 4 / k, 855)
    at = point((0, 0), zoom)
    size = layer_size(zoom)
    if arm == OLD:
        return on_canvas(source, size, feet, at, k * zoom), []
    # Che phần tay liền khung, giữ đầu, mép cổ, lưng, quần và giày.
    mask = Image.new("L", source.size)
    ImageDraw.Draw(mask).polygon(((380, 826), (388, 787), (420, 747), (462, 712),
                                 (502, 680), (740, 685), (755, 884), (380, 885)), fill=255)
    mask = ImageChops.subtract(mask, head_mask_source)
    source.putalpha(ImageChops.subtract(source.getchannel("A"), mask))
    result = on_canvas(source, size, feet, at, k * zoom)
    hands = []
    for start, end in (((418, 714), (579, 722)), ((348, 720), (499, 722))):
        shoulder = tuple(v * k for v in delta(start, feet))
        hand = tuple(v * k for v in delta(end, feet))
        rig = joints(arm, shoulder, hand)
        hands.append(hand)
        for piece in arm_layers(arm, rig, zoom):
            result.alpha_composite(piece)
    return result, hands


def prone_sheet():
    page = Image.new("RGBA", (920, 428), BG)
    title(page, "Dáng nằm · Hai nắm tay chống cằm", "Giữ thân nằm và đầu B · Ghép thử tay ngắn từ các mảnh của Skyline")
    for i, arm in enumerate((OLD, PICK)):
        x = 23 + i * 443
        box(page, (x, 96, x + 429, 392))
        text(page, (x + 20, 108), "Khung nằm hiện tại" if i == 0 else f"{arm.name} · Thử chống cằm", 19, bold=True)
        feet = (x + 207, 362)
        z = 4.8
        art, hands = prone_scene(arm, z)
        place_actor(page, art, feet, z)
        line(page, ((x + 12, feet[1]), (x + 417, feet[1])), "#537080")
        for hand in hands:
            px, py = move(feet, hand, z)
            ImageDraw.Draw(page).ellipse((px - 3, py - 3, px + 3, py + 3), fill=CYAN)
    save(page, "03-dang-nam.png")


def front_sheet():
    page = Image.new("RGBA", (760, 673), BG)
    title(page, "Phi công · Chính diện hiện tại", "Thân và đầu ghép theo canvas mặt trước · Chấm đo tại vai và tâm nắm")
    box(page, (25, 97, 735, 650))
    z = .38  # Front canvas pixels → tờ duyệt. Cả đầu và thân dùng chung một phép biến đổi.
    offset = (26, -32)

    def front_point(canvas_point):
        return move(offset, canvas_point, z)

    for name, origin in (("body_front", (544, 1092)), ("head_front", (395, 301))):
        image = read(BODY / f"{name}.png")
        image = image.resize(dimensions(image, 2 * z), Image.Resampling.LANCZOS)
        page.alpha_composite(image, tuple(round(p) for p in front_point(origin)))
    for p, q in (((54, 73), (37, 195)), ((254, 73), (269, 195))):
        start, end = [front_point(move((544, 1092), xy, 2)) for xy in (p, q)]
        line(page, (start, end), GOLD, 2)
        for pt, color in ((start, RED), (end, CYAN)):
            x, y = pt
            ImageDraw.Draw(page).ellipse((x - 4, y - 4, x + 4, y + 4), fill=color, outline=BG)
    y0 = front_point((395, 401))[1]
    y1 = front_point((395, 1225))[1]
    line(page, ((154, y0), (154, y1)), GOLD)
    for y in (y0, y1):
        line(page, ((149, y), (159, y)), GOLD)
    text(page, (143, (y0 + y1) / 2), "H", 16, GOLD, anchor="rm")
    text(page, (550, 212), "Vai → tâm nắm", 17, MUTED)
    text(page, (550, 235), "≈ 0,30 H", 23, bold=True)
    text(page, (550, 288), "Ngang nắm tay", 17, MUTED)
    text(page, (550, 311), "≈ 0,14–0,15 H", 23, bold=True)
    save(page, "04-chinh-dien.png")


def stage(scale):
    page = read(ROOT / "art/skyport.webp").resize((round(960 * scale), round(540 * scale)),
                                                 Image.Resampling.LANCZOS)
    page.alpha_composite(Image.new("RGBA", page.size, (12, 27, 42, 78)))
    drawing = ImageDraw.Draw(page)
    for rectangle, fill in (((0, 414, 960, 540), "#284b59"), ((0, 414, 960, 420), "#ffca83"),
                            ((0, 366, 242, 414), "#416975"), ((718, 366, 960, 414), "#416975"),
                            ((0, 366, 242, 371), "#ffca83"), ((718, 366, 960, 371), "#ffca83")):
        drawing.rectangle(tuple(round(n * scale) for n in rectangle), fill=fill)
    for x in range(24, 960, 64):
        line(page, ((x * scale, 423 * scale), (x * scale, 540 * scale)), "#416975", max(1, round(2 * scale)))
    poses = [
        (278, 414, OLD, 45, CANNON, 1), (405, 414, PICK, 45, CANNON, 1),
        (555, 414, OLD, 78, POW, -1), (682, 414, PICK, 78, POW, -1),
    ]
    for x, y, arm, angle, name, facing in poses:
        place_actor(page, actor(arm, angle, name, scale, facing, pilot=True), (x * scale, y * scale), scale, facing)
    return page, poses


def stage_sheets():
    for scale in (1, 2 / 3):
        page, poses = stage(scale)
        text(page, (round(24 * scale), round(20 * scale)),
             f"Cỡ trận · {page.width} × {page.height}", round(27 * scale), bold=True, stroke=2)
        for x, y, arm, angle, name, _ in poses:
            text(page, (x * scale, (y + 15) * scale), arm.name, round(17 * scale), bold=True,
                 color=GOLD if arm == PICK else INK, anchor="ma", stroke=1)
            text(page, (x * scale, (y + 40) * scale), f"{name} · {angle}°", round(15 * scale),
                 anchor="ma", stroke=1)
        save(page, f"05-co-tran-{page.width}.png")
    big, poses = stage(3)
    page = Image.new("RGBA", (880, 310), BG)
    title(page, "Cỡ trận · Vùng tay ×3", "Cắt trực tiếp từ khung dựng 2880 × 1620")
    for i, (x, y, arm, _, name, facing) in enumerate(poses):
        cx = (x + 8 * facing) * 3
        cy = (y - 16) * 3
        crop = big.crop((cx - 99, cy - 86, cx + 99, cy + 86))
        page.alpha_composite(crop, (21 + i * 215, 90))
        text(page, (120 + i * 215, 269), f"{arm.name} · {name}", 14, anchor="ma")
    save(page, "05-co-tran-chi-tiet-x3.png")


def fmt(number):
    return f"{number:.2f}".replace(".", ",").replace("-", "−")


def label_xy(point):
    return f"({fmt(point[0])}; {fmt(point[1])})"


def muzzle_table():
    lines = [
        "# MB-18 · Độ dời điểm phóng",
        "",
        "Đơn vị là px ở 960 × 540 theo thước concept. Gốc ở chân, X hướng mặt, Y dương xuống. "
        "Khi quay trái, đảo dấu X của tọa độ. Độ dời là khoảng cách Euclid nên bằng nhau ở hai hướng.",
        "",
        "Giữ vectơ chuôi → nòng đang lưu trong `hold.muzzle_from_grip` của từng món. "
        "Mỗi điểm bằng nắm tay cộng vectơ đó xoay theo góc ngắm. "
        "Vì chỉ đổi nắm tay, độ dời tại một góc giống nhau cho cả tám món.",
        "",
        "| Vũ khí | Góc | Hiện tại (x; y) | T1 (x; y) / Δ | T2 (x; y) / Δ | T3 (x; y) / Δ |",
        "| --- | ---: | --- | --- | --- | --- |",
    ]
    entries = [entry for entry in CATALOG["slots"]["weapon"] if "muzzle_from_grip" in entry.get("hold", {})]
    assert len(entries) == 8
    for entry in entries:
        vector = entry["hold"]["muzzle_from_grip"]
        for aim in HELD_ANGLES:
            offset = rotated(vector, -radians(aim))
            old = move(fist(OLD, aim), offset)
            new = [move(fist(arm, aim), offset) for arm in OPTIONS]
            cells = " | ".join(f"{label_xy(point)} / {fmt(dist(old, point))}" for point in new)
            lines.append(f"| {entry['name']} | {aim}° | {label_xy(old)} | {cells} |")
    lines.extend(["", "Phi Tiêu ở cả ba phương án có điểm phóng cố định `(31; −17)`, "
                  "hoặc `(−31; −17)` khi quay trái. Boomerang dùng ảnh concept A1 và chưa có điểm phóng chốt.", ""])
    (OUT / "DIEM-PHONG.md").write_text("\n".join(lines))


def overlap_report():
    with (OUT / "chong-vung-dau.csv").open("w", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(("phuong_an", "vu_khi", "goc_do", "huong", "px_960", "pixel_luoi_x4"))
        for arm in OPTIONS:
            for name in WEAPONS:
                for angle in range(91):
                    results = [overlap_at_facing(arm, angle, name, 1, z) for z in (1, 4)]
                    if angle in ANGLE_SAMPLES:
                        assert results == [overlap_at_facing(arm, angle, name, -1, z) for z in (1, 4)]
                    writer.writerow((arm.name, name, angle, "phải", *results))
                    # Cùng phép lật ngang cho cả lớp vũ khí lẫn mặt nạ: số pixel giao bất biến.
                    writer.writerow((arm.name, name, angle, "trái", *results))


def pow_height_sweep():
    # Tâm nắm từ mép dưới vùng đầu đến mức bàn tay tròn chạm đế.
    chin = (MASK.getbbox()[3] - HOLD_FEET[1]) * CANVAS_K
    for arm in OPTIONS:
        top, bottom = chin, -arm.diameter / 2
        lifts = [degrees(asin((RULE_SHOULDER[1] - (top + (bottom - top) * i / 100)) / arm.reach))
                 for i in range(101)]
        poses = [replace(arm, lift=(lift, lift)) for lift in lifts]
        minimum = [min(coverage(pose, aim, POW, 1) for pose in poses) for aim in ANGLE_SAMPLES]
        print(f"{arm.name} · B Pow v1 · ít chồng nhất tại 0°/45°/78°: {minimum} px")


PICK = OPTIONS[0]

if __name__ == "__main__":
    compare()
    for arm in OPTIONS:
        aim_sheet(arm)
    prone_sheet()
    front_sheet()
    stage_sheets()
    muzzle_table()
    overlap_report()
    pow_height_sweep()
