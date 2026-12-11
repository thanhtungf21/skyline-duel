"""Dựng tờ cổng A MB-18 P2. Chạy bằng python3 với Pillow."""
import csv
import importlib.util
import sys
from functools import lru_cache
from math import asin, cos, dist, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("concept_t1", OUT.parent / "a/dung-concept.py")
a = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = a
spec.loader.exec_module(a)

T1 = a.OPTIONS[0]
AIMS = (15, 45, 78)
ANGLES = (0, 15, 25)
GUNS = ("cannon", "grenade", "lightning", "standard")
TUBES = ("standard", "brass", "clay", "silver", "coil")
THROWS = ("dart", "brick", "boom", "boom_pow")
ITEMS = {entry["item_id"].removeprefix("weapon_"): entry for entry in a.CATALOG["slots"]["weapon"]}
LABEL = {key: item["name"] for key, item in ITEMS.items()} | {
    "boom": "Boomerang Thường", "boom_pow": "Boomerang Pow v1",
}
GUN_FIST_Y = -4.9
THROW_FIST_Y = -8.1
GRIPS = {
    "cannon": (42, 108), "grenade": (43, 123), "lightning": (111, 87),
    "standard": (25, 145), "brass": (15, 135), "clay": (30, 145),
    "silver": (40, 160), "coil": (20, 145), "tv": (60, 8),
}
POSE = {key: 0 for key in (*GUNS, *TUBES)} | {
    "cannon": 0, "grenade": 15, "lightning": 15, "standard": 15,
    "brass": 25, "clay": 15, "silver": 0, "coil": 15,
    "dart": 0, "brick": 0, "boom": 80, "boom_pow": -27,
    "medicine": 0, "arsenal": 0, "tv": 80, "fruit": 0,
}
# Positive angles point upwards. Coordinates are relative to the cropped sprite.
BOOM_GRIPS = {"boom": (.10, .085), "boom_pow": (75 / 839, 825 / 886)}


def is_gun(key):
    return key in ITEMS and "muzzle_from_grip" in ITEMS[key]["hold"]


def fist(key):
    y = GUN_FIST_Y if is_gun(key) else THROW_FIST_Y
    theta = asin((y - a.MANNEQUIN_SHOULDER[1]) / T1.reach)
    return a.move(a.MANNEQUIN_SHOULDER, (cos(theta) * T1.reach, sin(theta) * T1.reach))


def payload(key):
    """PIL mock-up of BattleWeaponArt.projectile at 0.78×, with a 10 px/unit source grid."""
    if key == "dart":
        image, _, _ = a.weapon_art(a.DART)
        return image, (34, 45), .078
    if key == "brick":
        image = Image.new("RGBA", (120, 70))
        draw = ImageDraw.Draw(image)
        draw.rectangle((0, 0, 119, 69), fill="#26263b")
        draw.rectangle((10, 10, 109, 59), fill="#c86448")
        draw.line((20, 20, 100, 20), fill="#ee996b", width=13)
        return image, (24, 45), .078
    if key == "medicine":
        image = Image.new("RGBA", (145, 80))
        draw = ImageDraw.Draw(image)
        draw.rounded_rectangle((3, 6, 142, 73), radius=33, fill="#26263b")
        draw.rounded_rectangle((13, 16, 132, 63), radius=23, fill="#e57b4c")
        draw.rounded_rectangle((13, 16, 72, 63), radius=23, fill="#ffc98e")
        return image, (40, 42), .078
    if key in ("arsenal", "fruit"):
        image = Image.new("RGBA", (84, 84))
        draw = ImageDraw.Draw(image)
        color = "#e2b5fd" if key == "arsenal" else "#ffc581"
        draw.ellipse((0, 0, 83, 83), fill="#26263b")
        draw.ellipse((9, 9, 74, 74), fill=color)
        draw.ellipse((18, 15, 39, 36), fill="#fff4dd")
        return image, (35, 43), .078
    raise KeyError(key)


@lru_cache
def sprite(key):
    if key in BOOM_GRIPS:
        source = a.BOOM / ("b-thuong.png" if key == "boom" else "b-pow.png")
        image = a.boom_art(source)
        grip = tuple(round(f * n) for f, n in zip(BOOM_GRIPS[key], image.size))
        return image, grip, a.H * (.74 if key == "boom" else .79 * .80) / max(image.size), None
    if key in ("dart", "brick", "medicine", "arsenal", "fruit"):
        return (*payload(key), None)
    art = a.CATALOG["art"][f"weapon_{key}"]
    x, y, w, h = art["region"]
    directory = a.ARSENAL.parent if key in TUBES else a.ARSENAL
    image = a.read(directory / (art["sheet"] + ".png")).crop((x, y, x + w, y + h))
    grip = a.delta(art["grip"], (x, y))
    tip = a.delta(art["anchor"], (x, y))
    if key in ("cannon", "grenade", "lightning"):
        scale = 28 / max(image.size)
        grip = tuple(v * n for v, n in zip(a.move(
            (.855, .419) if key == "grenade" else (.93, .48), a.WEAPON_FIT[key]["hand"]), image.size))
        tip = tuple(v * n for v, n in zip(
            (.855, .419) if key == "grenade" else (.93, .48), image.size))
    elif key == "tv":
        scale = 20 / max(image.size)
    else:
        scale = art["scale"]
    return image, GRIPS.get(key, grip), scale, tip


def weapon(key, angle, zoom, *, grip=None, at=None):
    image, default_grip, scale, _ = sprite(key)
    return a.on_canvas(image, a.layer_size(zoom), default_grip if grip is None else grip,
                       a.point(fist(key) if at is None else at, zoom), scale * zoom, -radians(angle))


def measured(key, angle, zoom, facing=1, **kwargs):
    layer, mask = weapon(key, angle, zoom, **kwargs), a.head_mask(zoom)
    if facing == -1:
        layer, mask = ImageOps.mirror(layer), ImageOps.mirror(mask)
    return a.count_overlap(layer, mask)


def depth(layer, zoom):
    return layer.getbbox()[3] / zoom - a.FEET[1]


def launch(key, angle=None):
    image, grip, scale, tip = sprite(key)
    if not is_gun(key):
        return (31, -17)
    turn = -radians(POSE[key] if angle is None else angle)
    return a.move(fist(key), a.rotated(a.delta(tip, grip), turn), scale)


@lru_cache
def pilot_head():
    head = a.CANVASES["body_hold"]["head"]
    corner = a.move(head["at"], (217, 242), head["scale"])
    anchor = tuple(v * a.CANVAS_K for v in a.delta(corner, a.HOLD_FEET))
    return anchor, head["scale"] * 2 * a.CANVAS_K, [
        a.read(a.BODY / name) for name in ("head_side.png", "hair_side.png")
    ]


def render_actor(key, zoom, facing=1, angle=None, integrated=False,
                 current=False, marks=False, armed=True, head=True):
    torso, upper, fore = a.pilot_hold()
    base = a.on_canvas(torso, a.layer_size(zoom), a.HOLD_FEET, a.point((0, 0), zoom), a.CANVAS_K * zoom)
    hand = fist(key)
    display_angle = POSE[key] if angle is None else angle
    art = weapon(key, display_angle, zoom)
    point = launch(key, display_angle)
    arm = T1
    if current:
        arm = a.OLD
        hand = a.fist(arm, 45)
        if is_gun(key):
            art = weapon(key, 45, zoom, grip=old_grip(key), at=hand)
        elif key == "dart":
            hand = a.move(a.MANNEQUIN_SHOULDER, (18, 0))
            actual_dart = a.move(hand, (2.8, -1.6))
            # Center of the projectile model is (80,40) in the source grid.
            art = weapon(key, 45, zoom, grip=(80, 40), at=actual_dart)
        else:
            # Boomerang has no live rig. Show P2 source art on the long arm as a proxy.
            art = weapon(key, POSE[key], zoom, at=hand)
    rig = a.joints(arm, a.MANNEQUIN_SHOULDER, hand)
    upper_layer, fore_layer = a.arm_layers(arm, rig, zoom, upper, fore)
    if integrated:
        base.alpha_composite(upper_layer)
        # Flatten the sleeve and fist over the torso. The illustration keeps the weapon separate.
        base.alpha_composite(fore_layer)
        if armed:
            base = Image.alpha_composite(art, base)
    else:
        base.alpha_composite(upper_layer)
        if armed:
            base.alpha_composite(art)
        base.alpha_composite(fore_layer)
    if head:
        anchor, scale, images = pilot_head()
        for image in images:
            base.alpha_composite(a.on_canvas(image, base.size, (0, 0), a.point(anchor, zoom), scale * zoom))
    if facing == -1:
        base = ImageOps.mirror(base)
    if marks:
        p = [a.point(coord, zoom) for coord in (*rig, point)]
        if facing == -1:
            p = [(base.width - x, y) for x, y in p]
        a.line(base, p[:4], "#ffebba", 1)
        draw = ImageDraw.Draw(base)
        for index, color in ((0, a.RED), (1, a.GOLD), (3, a.CYAN)):
            x, y = p[index]
            draw.ellipse((x - 3, y - 3, x + 3, y + 3), fill=color, outline=a.BG)
        if armed:
            x, y = p[4]
            draw.ellipse((x - 4, y - 4, x + 4, y + 4), outline=a.GREEN, width=2)
    return base


def old_grip(key):
    image, _, _, tip = sprite(key)
    if key in a.WEAPON_FIT:
        return a.move(tip, tuple(f * n for f, n in zip(a.WEAPON_FIT[key]["hand"], image.size)))
    art = a.CATALOG["art"][f"weapon_{key}"]
    return a.delta(art["grip"], art["region"][:2])


def poses_sheet(filename, heading, keys, angle_options, data, caption):
    z = 3
    w = 216 if len(angle_options) > 1 else 300
    h = 214
    columns = tuple((direction, i) for direction in (1, -1) for i in range(len(angle_options)))
    page = Image.new("RGBA", (32 + w * len(columns), 147 + h * len(keys)), a.BG)
    a.title(page, heading, "Đỏ · vai     Vàng · khuỷu     Lam · tâm nắm     Vòng lục · điểm phóng")
    for col, (facing, index) in enumerate(columns):
        x = 16 + w * col
        angle = angle_options[index]
        arrow = "→" if facing == 1 else "←"
        a.text(page, (x + w / 2, 99), f"{arrow}  {angle}°" if angle is not None else arrow,
               21, bold=True, anchor="ma")
        for row, key in enumerate(keys):
            y = 129 + h * row
            chosen = angle is None or POSE[key] == angle
            turn = POSE[key] if angle is None else angle
            a.box(page, (x, y, x + w - 9, y + h - 12), "#284455" if chosen else a.CARD)
            a.text(page, (x + 10, y + 8), f"{LABEL[key]}{' · ' + str(turn) + '°' if angle is None else ''}",
                   15, a.GOLD if chosen else a.INK, True)
            feet = (x + (w / 2 - 39 if facing == 1 else w / 2 + 32), y + 150)
            a.line(page, ((x + 6, feet[1]), (x + w - 15, feet[1])), "#638493")
            actor = render_actor(key, z, facing, angle=turn, marks=True)
            a.place_actor(page, actor, feet, z, facing)
            px, dense = data[key, turn, facing]
            a.text(page, (x + (w - 9) / 2, y + 172), f"960: {px} px  ·  ×4: {dense} px",
                   14, a.RED if px or dense else a.GREEN, bold=True, anchor="ma")
    a.text(page, (19, page.height - 24), caption, 15, a.MUTED)
    a.save(page, filename)


def arm_sheet():
    page = Image.new("RGBA", (1100, 570), a.BG)
    a.title(page, "Phi công · Tay ghép và tay liền",
            "Cùng tỷ lệ T1, hai góc gập cố định · Bản liền ghép nháp bằng Pillow")
    for col, (title, armed, integrated) in enumerate((
        ("Hai mảnh tay ghép", True, False),
        ("Tay liền · có vũ khí", True, True),
        ("Tay liền · tờ thân", False, True),
    )):
        x = 18 + 360 * col
        a.text(page, (x + 168, 103), title, 19, bold=True, anchor="ma")
        for row, key in enumerate(("cannon", "dart")):
            y = 139 + 202 * row
            a.box(page, (x, y, x + 343, y + 186))
            a.text(page, (x + 13, y + 9), "Dáng súng" if row == 0 else "Dáng ném", 16, a.GOLD, True)
            feet = (x + 118, y + 173)
            zoom = 3.4
            art = render_actor(key, zoom, integrated=integrated, armed=armed, head=armed)
            a.place_actor(page, art, feet, zoom)
    a.save(page, "04-tay-lien-va-tay-ghep.png")
    for label, key in (("sung", "cannon"), ("nem", "dart")):
        art = render_actor(key, 4, integrated=True, armed=False, head=False)
        art.save(OUT / f"than-cam-{label}-x4.png", optimize=True)


def ground_and_front():
    a.prone_sheet()
    a.front_sheet()
    (OUT / "03-dang-nam.png").replace(OUT / "05-dang-nam.png")
    (OUT / "04-chinh-dien.png").replace(OUT / "06-chinh-dien.png")


@lru_cache
def skyport(platforms):
    """Bến Mây from the Skyline sky sprite and the deck layout in skyport_art.gd."""
    page = a.read(a.ROOT / "art/skyport.webp").resize((960, 540), Image.Resampling.LANCZOS)
    page.alpha_composite(Image.new("RGBA", page.size, (25, 44, 72, 125)))
    d = ImageDraw.Draw(page)
    decks = [(0, 414, 960, 540, "#264956")]
    if platforms:
        decks += [
            (0, 366, 242, 414, "#416975"), (718, 366, 960, 414, "#416975"),
            (252, 390, 324, 414, "#6e5750"), (636, 390, 708, 414, "#6e5750"),
            (428, 270, 532, 414, "#416975"),
        ]
    for x0, y0, x1, y1, fill in decks:
        d.rectangle((x0, y0, x1, y1), fill=fill)
        d.rectangle((x0, y0, x1, y0 + 3), fill="#ffca83")
        d.rectangle((x0, y0 + 4, x1, y0 + 9), fill="#203d50")
    for x in range(24, 960, 64):
        d.line((x, 422, x, 540), fill="#416975", width=2)
        d.rectangle((x + 10, 427, x + 46, 431), fill="#63838a")
    if not platforms:
        return page
    for x in (24, 64, 104, 194, 738, 828, 868, 908):
        d.rectangle((x, 386, x + 27, 394), fill="#203d50")
        d.rectangle((x + 3, 388, x + 24, 390), fill="#92b0a6")
    d.rectangle((435, 282, 525, 403), fill="#203d50")
    d.rectangle((443, 288, 517, 396), fill="#557e80")
    d.line((450, 398, 509, 291), fill="#355661", width=5)
    d.line((510, 398, 451, 291), fill="#355661", width=5)
    for radius, color in ((29, "#203d50"), (24, "#ffca83"), (20, "#326269")):
        d.ellipse((480-radius, 338-radius, 480+radius, 338+radius), fill=color)
    return page


@lru_cache
def hud_font(size):
    path = a.ROOT / "art/fonts/Baloo2-Variable.ttf"
    font = ImageFont.truetype(str(path), size)
    font.set_variation_by_axes([700])
    return font


def aim_guide(size, feet, facing, angle, zoom, variant, own, muzzle):
    image = Image.new("RGBA", size)
    draw = ImageDraw.Draw(image)
    edge = "#152233"
    fill, gradation, text_color = ("#ffc87c", "#abcedc", "#fff4da") if own else (
        "#abcedc", "#aebecf", "#e3eff4")
    radius = 23

    def position(x, y):
        return feet[0] + x * facing * zoom, feet[1] + y * zoom

    def radial(deg, length, origin):
        theta = radians(deg)
        return origin[0] + length * cos(theta), origin[1] - length * sin(theta)

    def stroke(points, color, weight=2):
        pixels = [position(*p) for p in points]
        draw.line(pixels, fill=edge, width=max(2, round((weight + 2) * zoom)), joint="curve")
        draw.line(pixels, fill=color, width=max(1, round(weight * zoom)), joint="curve")

    axis = (43, -14)
    if variant == "Cung có kim":
        arc = tuple(radial(deg, radius, axis) for deg in range(0, 91, 3))
        stroke(arc, gradation, 1)
        for deg in range(0, 91, 15):
            stroke((radial(deg, radius - (6 if deg % 45 == 0 else 3), axis),
                    radial(deg, radius + 2, axis)), gradation, 1)
        stroke((axis, radial(angle, radius - 4, axis)), fill)
        cx, cy = position(*axis)
        r = max(1.5, 2 * zoom)
        draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=fill, outline=edge)
    elif variant == "Mũi tên":
        tip = radial(angle, 29, muzzle)
        stroke((radial(angle, 3, muzzle), tip), fill)
        stroke((radial(angle - 28, -8, tip), tip, radial(angle + 28, -8, tip)), fill)
    elif variant == "Vệt chấm":
        for distance in (7, 13, 20, 28):
            x, y = position(*radial(angle, distance, axis))
            r = max(1.5, 2.15 * zoom)
            draw.ellipse((x - r, y - r, x + r, y + r), fill=fill, outline=edge,
                         width=max(1, round(zoom)))
    label_x, label_y = position(70, -45)
    badge = (label_x - 16 * zoom, label_y - 9 * zoom, label_x + 16 * zoom, label_y + 9 * zoom)
    draw.rounded_rectangle(badge, radius=4 * zoom, fill="#283b53", outline=edge,
                           width=max(1, round(zoom)))
    draw.text((label_x, label_y), f"{angle}°", font=hud_font(max(10, round(14 * zoom))),
              anchor="mm", fill=text_color)
    return image


def stage(zoom, platforms=True):
    return skyport(platforms).resize((round(960 * zoom), round(540 * zoom)), Image.Resampling.LANCZOS)


def overlaps(first, second):
    left = first.getchannel("A").point(lambda value: 255 if value else 0)
    right = second.getchannel("A").point(lambda value: 255 if value else 0)
    return ImageChops.multiply(left, right).histogram()[255]


def guide_sheets():
    reports = []
    folder = OUT / "thuoc-ngam"
    folder.mkdir(exist_ok=True)
    variants = {"cung-kim": "Cung có kim", "mui-ten": "Mũi tên", "vet-cham": "Vệt chấm"}
    positions = ((82, 366), (224, 366), (360, 414), (600, 414), (745, 366), (884, 366))
    sample = None
    for zoom in (1, 2 / 3):
        for slug, variant in variants.items():
            for own, turn in ((True, "minh"), (False, "doi-thu")):
                page = stage(zoom)
                purpose = "Lượt mình" if own else "Xem lượt đối thủ"
                a.text(page, (24 * zoom, 22 * zoom), f"{variant}  ·  {purpose}", round(26 * zoom),
                       bold=True, stroke=2)
                a.text(page, (24 * zoom, 57 * zoom), "Sáu trường hợp ngắm độc lập · Phi công cầm Pháo",
                       round(16 * zoom), stroke=1)
                composed_actors = Image.new("RGBA", page.size)
                composed_guides = Image.new("RGBA", page.size)
                for index, (x, y) in enumerate(positions):
                    facing = 1 if index < 3 else -1
                    aim = AIMS[index % len(AIMS)]
                    feet = (x * zoom, y * zoom)
                    actor = Image.new("RGBA", page.size)
                    a.place_actor(actor, render_actor("cannon", zoom, facing, integrated=True), feet, zoom, facing)
                    guide = aim_guide(page.size, feet, facing, aim, zoom, variant, own, launch("cannon"))
                    if variant == "Cung có kim" and zoom == 1 and own and index == 1:
                        sample = guide.crop(guide.getbbox())
                    composed_actors.alpha_composite(actor)
                    composed_guides.alpha_composite(guide)
                    reports.append((page.width, slug, turn, aim, facing, overlaps(actor, guide)))
                    a.text(page, (x * zoom, (y + 14) * zoom), "→" if facing == 1 else "←",
                           round(18 * zoom), a.INK, bold=True, anchor="ma", stroke=1)
                page.alpha_composite(composed_actors)
                page.alpha_composite(composed_guides)
                page.convert("RGB").save(folder / f"{slug}-{turn}-{page.width}.png", optimize=True)
    with (OUT / "thuoc-chong-nhan-vat.csv").open("w", newline="") as report:
        writer = csv.writer(report)
        writer.writerow(("ngang_khung", "phuong_an", "luot", "goc", "huong", "px_che_alpha_nhan_vat"))
        writer.writerows(reports)
    palette = sample.getcolors(maxcolors=1000)
    filled = sum(n for n, color in palette if color[3] > 0)
    return [(f"#{color[0]:02x}{color[1]:02x}{color[2]:02x}", n / filled * 100)
            for n, color in sorted(palette, reverse=True) if color[3] > 0][:8]


def arena_comparison():
    keys = ("cannon", "grenade", "dart", "boom")
    group_x = (105, 322, 552, 790)
    for zoom in (1, 2 / 3, 3):
        page = stage(zoom, platforms=False)
        a.text(page, (24 * zoom, 22 * zoom), f"MB-18 P2 · Cỡ trận {page.width} × {page.height}",
               round(26 * zoom), bold=True, stroke=2)
        a.text(page, (24 * zoom, 58 * zoom), "Tay hiện tại và T1 · Cùng ngắm 45°",
               round(16 * zoom), stroke=1)
        for x, key in zip(group_x, keys):
            # All eight figures share the top of the main floor.
            y = 414
            for current, dx in ((True, -46), (False, 35)):
                feet = ((x + dx) * zoom, y * zoom)
                a.place_actor(page, render_actor(key, zoom, integrated=not current, current=current), feet, zoom)
                if not current:
                    page.alpha_composite(aim_guide(page.size, feet, 1, 45, zoom, "Cung có kim", True, launch(key)))
                if zoom != 3:
                    caption = "Tay dài mẫu" if key == "boom" and current else ("Hiện tại" if current else "T1")
                    a.text(page, ((x + dx) * zoom, (y + 8) * zoom), caption, round(14 * zoom),
                           a.INK if current else a.GOLD, bold=True, anchor="ma", stroke=1)
            if zoom != 3:
                a.text(page, (x * zoom, (y + 33) * zoom), LABEL[key], round(17 * zoom),
                       a.INK, bold=True, anchor="ma", stroke=1)
        if zoom != 3:
            a.save(page, f"07-co-tran-{page.width}.png")
        else:
            a.save(page, "07-nguon-2880.png")
    detail = Image.new("RGBA", (1340, 468), a.BG)
    a.title(detail, "Cỡ trận · Tay và vũ khí ×3",
            "Cắt từ khung dựng riêng 2880 × 1620 · Trái: hiện tại hoặc tay dài mẫu · Phải: T1")
    for i, (x, key) in enumerate(zip(group_x, keys)):
        crop = page.crop(((x - 79) * 3, (414 - 55) * 3, (x + 123) * 3, (414 + 3) * 3))
        at = (23 + (i % 2) * 663, 90 + (i // 2) * 185)
        detail.alpha_composite(crop, at)
        a.text(detail, (at[0] + 13, at[1] + 4), LABEL[key], 18, bold=True, stroke=1)
    a.save(detail, "07-co-tran-chi-tiet-x3.png")


def old_launch(key, angle):
    hold = ITEMS[key]["hold"]
    if hold.get("launch") == "fixed":
        return a.FIXED
    return a.move(a.fist(a.OLD, angle), a.rotated(hold["muzzle_from_grip"], -radians(angle)))


def point_table():
    assert len(ITEMS) == 14 and sum(is_gun(key) for key in ITEMS) == 8
    lines = [
        "# MB-18 P2 · Chỗ cầm và điểm phóng",
        "",
        "Đo ở hệ trận 960 × 540, gốc ở chân, X dương sang phải và Y dương xuống. Khi quay trái, đổi dấu X. "
        "Δ là khoảng cách Euclid từ điểm hiện tại đến điểm P2. Các góc đối chiếu 15°, 45°, 78° dùng chung "
        "để đo hàm điểm phóng, kể cả khi một góc nằm ngoài giới hạn của món.",
        "",
        "Chỗ cầm là tọa độ từ góc trên trái sprite đã cắt. Với atlas ống gió, cộng thêm tọa độ "
        "region để ra pixel trên art/equipment/weapon.png. Với viên ném dựng từ vector Skyline, "
        "tọa độ nằm trên lưới ảnh Pillow. Túi hoặc ống chứa vẫn theo vai trò hiện tại của món.",
        "",
        "| Vũ khí | Sprite (rộng × cao) | Chỗ cầm (u; v) | Dáng | Phóng P2 (x; y) | 15° hiện tại / Δ | 45° hiện tại / Δ | 78° hiện tại / Δ |",
        "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |",
    ]
    for key in ITEMS:
        image, grip, _, _ = sprite(key)
        new = launch(key)
        changes = " | ".join(f"{a.label_xy(p)} / {a.fmt(dist(p, new))}"
                             for p in (old_launch(key, angle) for angle in AIMS))
        lines.append(f"| {LABEL[key]} | {image.width} × {image.height} | {a.label_xy(grip)} | {POSE[key]}° | "
                     f"{a.label_xy(new)} | {changes} |")
    lines += [
        "",
        "## Cách đặt điểm",
        "",
        "- **Tám súng.** Điểm P2 bằng nắm T1 cộng vectơ từ chỗ cầm đến nòng, nhân tỷ lệ sprite rồi xoay "
        "theo độ nghiêng đã chọn. Dùng mốc đăng ký nòng của BattleWeaponArt và catalog. "
        "Cột hiện tại tính trực tiếp từ hold.muzzle_from_grip. Với ống gió, mốc nòng có thể nằm trên mép phải vùng cắt.",
        "- **Sáu món launch: fixed.** Giữ (31; −17) để đường đạn giữ mốc cũ. Khi ném cần một nhịp "
        "đưa viên qua mốc phóng. Với Tivi cần nối hiệu ứng từ màn hình đến mốc, kiểm lại khi có tư thế cuối.",
        "- **Boomerang.** Ngoài 14 dòng vì chưa thuộc catalog. Tạm đặt mốc thả chung (31; −17) và "
        "đánh dấu trên tờ dáng. Giá trị này đang ở mức concept.",
        "- **Nếu dùng (31; −17) cho cả tám súng**, điểm sinh đạn có thể lùi sâu vào thân súng hoặc lệch khỏi "
        "miệng nòng. Khuyến nghị điểm riêng theo nòng với súng và mốc thả chung cho vật ném. "
        "Tại cổng B cần kiểm lúc đạn rời nòng, đặc biệt ở góc thấp và mép địa hình.",
        "",
        "## Gốc ảnh và lưới",
        "",
        "- Pháo, Lựu Đạn, Sấm Sét và Tivi dùng PNG riêng trong art/equipment/arsenal/. "
        "Năm ống gió dùng đúng ô atlas của catalog.",
        "- Cầm viên tiêu 160 × 80, viên gạch 120 × 70, viên thuốc 145 × 80, viên của Túi Vũ Khí và Giỏ Đồ "
        "84 × 84. Đây là hình raster Pillow phỏng theo hình đạn trong BattleWeaponArt.projectile và _draw_orb.",
        "- Boomerang lấy b-thuong.png và b-pow.png từ A1. Tọa độ từ ảnh đã tách nền và cắt sát hình "
        "theo cùng hàm với bản T1 trước.",
    ]
    for key in ("boom", "boom_pow"):
        image, grip, scale, _ = sprite(key)
        lines.append(f"  - {LABEL[key]} · {image.width} × {image.height} · nắm {a.label_xy(grip)} · "
                     f"chiều lớn nhất {a.fmt(scale * max(image.size))} px · xoay {POSE[key]}°.")
    (OUT / "DIEM-PHONG-P2.md").write_text("\n".join(lines) + "\n")


def all_measurements():
    groups = ((GUNS, ANGLES), (THROWS, (None,)), (
        ("brass", "clay", "silver", "coil", "medicine", "arsenal", "tv", "fruit"), (None,)))
    results = {}
    with (OUT / "chong-vung-dau.csv").open("w", newline="") as report:
        writer = csv.writer(report)
        writer.writerow(("ma", "vu_khi", "goc_dang", "huong", "dung_de_xuat", "px_960", "px_luoi_x4",
                         "day_sprite_so_voi_san_px_luoi_x4_quy_ve_960"))
        for keys, angles in groups:
            for key in keys:
                for choice in angles:
                    angle = POSE[key] if choice is None else choice
                    for facing in (1, -1):
                        counts = tuple(measured(key, angle, zoom, facing) for zoom in (1, 4))
                        results[key, angle, facing] = counts
                        writer.writerow((key, LABEL[key], angle, facing, angle == POSE[key], *counts,
                                         depth(weapon(key, angle, 4), 4)))
    return results


def main():
    a.OUT = OUT
    data = all_measurements()
    poses_sheet("01-sung-t1.png", "T1 · Súng ở ba góc cố định", GUNS, ANGLES, data,
                "Nhãn vàng: dáng thử được đề xuất. Góc trên tờ là độ nghiêng hình vũ khí, độc lập với góc ngắm.")
    poses_sheet("02-vat-nem-t1.png", "T1 · Vật ném giữ trước ngực", THROWS, (None,), data,
                "Hai Boomerang cầm ở đầu một cánh. Vòng lục đánh dấu mốc thả thử.")
    poses_sheet("03-mon-con-lai.png", "T1 · Tám món còn lại trong catalog",
                ("brass", "clay", "silver", "coil", "medicine", "arsenal", "tv", "fruit"),
                (None,), data, "Vũ khí cầm thử từ nguồn Skyline. Đo trên lớp vũ khí trước khi ghép nhân vật.")
    arm_sheet()
    ground_and_front()
    palette = guide_sheets()
    arena_comparison()
    point_table()
    for key in POSE:
        print(LABEL[key], POSE[key], data[key, POSE[key], 1], launch(key))
    print("Màu thước", palette)


if __name__ == "__main__":
    main()
