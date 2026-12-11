"""Dựng bốn tờ duyệt Minotaur A2. Chạy bằng Python 3 và Pillow."""
import importlib.util
import json
import sys
from functools import lru_cache
from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

OUT = Path(__file__).resolve().parent
SOURCE = OUT / "nguon"
sys.dont_write_bytecode = True


def load_script(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


a1 = load_script("minotaur_a1", OUT.parent / "a1/dung-to.py")
layout = load_script("brick_a2", OUT.parents[1] / "lu-gach/a2/dung-to.py")
a, p2 = a1.a, a1.p2
center, point, rim = layout.center, layout.world_point, layout.rim
SKY = a.read(SOURCE / "ben-may.png")
FIELD = json.loads((SOURCE / "ben-may.json").read_text())
ART = {state: a1.concept("a", state) for state in a1.STATES}
DESIGN = a1.DESIGNS["a"]
SIZE = {"thuong": a.H * DESIGN.ratio, "pow": a.H * a1.POW_RATIO}
RAISE = (7, -20)
SWING = (1, -18)
VIOLET = "#c2a2ff"
PINK = "#ff82ad"
VARIANTS = (
    ("Thường", "1 búa · xoay", "thuong"),
    ("+ST", "Vòng vàng cố định", "thuong"),
    ("+1", "2 lần nhả · cách 1 s", "thuong"),
    ("+2", "3 lần nhả · cách 1 s", "thuong"),
    ("×3", "3 nhánh · −6° / 0° / +6°", "thuong"),
    ("Pow", "1 đầu bò · bám hướng bay", "pow"),
)
STATES = (("Đeo lưng", "pack"), ("Vừa rút", "draw"), ("Cầm thường", "thuong"), ("Cầm Pow", "pow"))


def sheet(title, subtitle, size):
    image = Image.new("RGBA", size, a.BG)
    a.title(image, title, subtitle)
    return image


def save(page, name):
    page.convert("RGB").save(OUT / f"minotaur-{name}.png", optimize=True)


def crop_field(origin, width, height, zoom=1, background=SKY):
    x, y = origin
    bounds = (x, y, round(x + width / zoom), round(y + height / zoom))
    return background.crop(bounds).resize((width, height), Image.Resampling.LANCZOS)


def actor(page, feet, zoom, state, facing=1, marks=False):
    layer = a1.actor("a", state, zoom, facing, marks)
    a.place_actor(page, layer, feet, zoom, facing)
    if marks and state == "pack":
        layout.dot(page, point(feet, a1.PACK, zoom, facing), VIOLET, max(2, round(zoom)))


def pose_field(width):
    zoom = width / 960
    height = round(540 * zoom)
    origin = (0, 155)
    field = crop_field(origin, width, height, zoom)
    positions = (((90, 549), (187, 549)), ((280, 549), (449, 585)),
                 ((571, 621), (681, 405)), ((773, 405), (897, 621)))
    for index, ((title, state), spots) in enumerate(zip(STATES, positions)):
        a.text(field, ((2 * index + 1) * width / 8, 34 * zoom), title,
               max(13, round(19 * zoom)), bold=True, anchor="ma", stroke=2)
        for spot, facing in zip(spots, (1, -1)):
            feet = point((0, 0), a.delta(spot, origin), zoom)
            actor(field, feet, zoom, state, facing, True)
            if state in ART:
                field.alpha_composite(p2.aim_guide(
                    field.size, feet, facing, 25 if facing > 0 else 65, zoom,
                    "Cung có kim", True, a1.RELEASE,
                ))
    return field


def weapon_sheet():
    page = sheet("Búa Minotaur · Dáng A và các mốc P2",
                 "Búa và Pow giữ nguyên hình A1 · Tấm phóng ×4, kèm hai khung trận đúng cỡ", (1344, 1654))
    a.box(page, (24, 96, 272, 636))
    a.text(page, (148, 115), "Dáng A đứng riêng", 20, a.GOLD, True, anchor="ma")
    for y, state, label in ((239, "thuong", "Thường · 0,76 H"), (430, "pow", "Pow · 0,80 H")):
        a1.brick.place_center(page, ART[state], 148, y, 188)
        a1.brick.span(page, 54, y + 72, 188, label)
    a.text(page, (148, 564), "H = 33 px ở 960×540", 14, a.MUTED, anchor="ma")
    for i, (label, state) in enumerate(STATES):
        x = 288 + i * 260
        a.box(page, (x, 96, x + 250, 636))
        a.text(page, (x + 16, 115), label, 20, bold=True)
        for y, facing in ((320, 1), (516, -1)):
            actor(page, (x + (76 if facing > 0 else 166), y), 4, state, facing, True)
            a.text(page, (x + 125, y + 3), "Hướng phải" if facing > 0 else "Hướng trái",
                   13, a.MUTED, anchor="ma")
        for j, (label, scale) in enumerate((("960×540", 1), ("640×360", 2 / 3), ("×4", 4))):
            match = tuple(a1.overlap("a", state, scale, f) for f in (1, -1))
            a.text(page, (x + 16, 553 + j * 25), f"{label}     {match[0]} / {match[1]} px²", 15, a.INK)
    a.text(page, (24, 651), "Tím · khoen (−13; −13)    Lam · nắm (18,16; −8,10)    Lục · nhả (38; −17)    Hồng · vùng che đầu",
           16, a.MUTED)
    page.alpha_composite(pose_field(960), (24, 700))
    a.text(page, (24, 677), "960×540 · Cỡ chơi", 17, a.GOLD, True)
    a.text(page, (24, 1250), "640×360 · Cỡ chơi", 17, a.GOLD, True)
    page.alpha_composite(pose_field(640), (24, 1276))
    save(page, "vu-khi")


@lru_cache
def flight_base(state, zoom):
    return a1.brick.resize(ART[state], SIZE[state] * zoom * 4)


@lru_cache
def airborne(state, zoom, angle):
    rotated = flight_base(state, zoom).rotate(angle, Image.Resampling.BICUBIC, expand=True)
    return rotated.resize(tuple(max(1, round(n / 4)) for n in rotated.size), Image.Resampling.LANCZOS)


def projectile(page, at, zoom, heading, age, state, *, reduced=False, boost=False, facing=1):
    x, y = at
    ux, uy = facing * cos(radians(heading)), -sin(radians(heading))
    length = SIZE[state] * zoom
    angle = heading if reduced or state == "pow" else heading - 720 * age
    sprite = airborne(state, zoom, angle)
    if facing < 0:
        sprite = ImageOps.mirror(sprite)
    trail = length * (.95 if reduced else 1.65)
    offset = .22 * length
    colors = ("#652477", "#e74983") if state == "pow" else ("#766683", "#c5bdcf")
    for ratio, color in zip((1, .63), colors):
        layout.stroke(page, ((x-trail*ux*ratio, y-trail*uy*ratio), (x-offset*ux, y-offset*uy)),
                      color, max(1, round(zoom * (2 if ratio == 1 else 1))))
    if boost:
        r = length * .66
        ImageDraw.Draw(page).arc((x-r, y-r, x+r, y+r), 28, 334, fill=a.GOLD, width=max(1, round(zoom)))
    center(page, sprite, at)


def slash(page, at, zoom):
    # Dải chém gắn với tay ném, tách khỏi hình đạn bay.
    def vertices(coords):
        return [point(at, xy, zoom) for xy in coords]

    draw = ImageDraw.Draw(page)
    draw.polygon(vertices(((-23, 4), (-16, -9), (-6, -17), (9, -19), (21, -12),
                           (24, -3), (16, -9), (4, -10), (-8, -5))), fill="#6b2a9a")
    draw.polygon(vertices(((-21, 2), (-10, -12), (4, -16), (15, -15),
                           (21, -8), (11, -12), (-2, -9))), fill="#da70f0")
    draw.polygon(vertices(((-13, -5), (-4, -12), (10, -15), (15, -13), (3, -12))), fill="#f1c6ff")


def flight_field(reduced):
    page = crop_field((235, 155), 640, 360, 2 / 3)
    a.text(page, (16, 12), "640×360 · " + ("Giảm chuyển động" if reduced else "Chuyển động thường"),
           19, bold=True, stroke=2)
    for i, (label, description, state) in enumerate(VARIANTS):
        x, y = 15 + 207 * (i % 3), 52 + 143 * (i // 3)
        a.box(page, (x, y, x + 196, y + 131), "#193143ed")
        a.text(page, (x + 10, y + 8), label, 16, a.GOLD if state == "pow" else a.INK, True)
        if label == "Thường" and reduced:
            description = "1 búa · bám hướng bay"
        a.text(page, (x + 10, y + 30), description, 12, a.MUTED)
        if label == "×3":
            # Các nhánh cách nhau 24 px tại lát cắt đang trình.
            for lane in (-1, 0, 1):
                projectile(page, (x+122, y+91-lane*24), 2 / 3, 20+lane*6, .14+lane*.04,
                           state, reduced=reduced)
        elif label in ("+1", "+2"):
            for j in range(2 if label == "+1" else 3):
                at = (x+47+j*49, y+78-j*4)
                projectile(page, at, 2 / 3, 20, .13, state, reduced=reduced)
                a.text(page, (at[0], y + 101), f"t₀ + {j} s" if j else "t₀", 11, a.MUTED, anchor="ma")
        else:
            for j in range(3):
                projectile(page, (x+49+j*51, y+105-j*14), 2 / 3, 20, .125*j,
                           state, reduced=reduced, boost=label == "+ST")
    return page


def projectile_sheet():
    page = sheet("Búa Minotaur · Đạn và vệt bay",
                 "Thường xoay 2 vòng/s · Sang phải thuận chiều kim đồng hồ, sang trái đảo chiều · Pow bám tiếp tuyến", (1344, 685))
    for i, age in enumerate((0, .125, .25, .375)):
        x = 110 + 188*i
        a.box(page, (x - 81, 95, x + 81, 231))
        projectile(page, (x + 27, 160), 2.35, 17, age, "thuong", boost=True)
        a.text(page, (x, 209), f"{age:.3f} s".replace(".", ","), 14, a.MUTED, anchor="ma")
    a.box(page, (800, 95, 1319, 231))
    slash(page, (942, 166), 2.85)
    projectile(page, (1190, 161), 2.65, 17, 0, "pow")
    a.text(page, (942, 198), "Vệt chém tím · lúc nhả", 14, VIOLET, anchor="ma")
    a.text(page, (1190, 198), "Một đạn Pow · không tự xoay", 14, PINK, anchor="ma")
    page.alpha_composite(flight_field(False), (24, 251))
    page.alpha_composite(flight_field(True), (680, 251))
    sizes = measure_flight()
    a.text(page, (24, 631), f"640×360 · Cạnh ngắn nhất (alpha ≥ 50%)  ·  Thường {sizes[0]} px  ·  Pow {sizes[1]} px",
           16, a.MUTED)
    save(page, "dan")


def measure_flight():
    values = []
    for state in ART:
        span = []
        for angle in range(360):
            sprite = airborne(state, 2 / 3, angle)
            left, top, right, bottom = a1.binary_alpha(sprite, 128).getbbox()
            span.append(min(right-left, bottom-top))
        values.append(min(span))
    return tuple(values)


@lru_cache
def effect_frames(mode):
    source = a.read(SOURCE / f"no-{mode}.png")
    red, green, blue, alpha = source.split()
    excess = ImageChops.subtract(green, ImageChops.lighter(red, blue))
    mask = excess.point(lambda n: 255 - min(255, max(0, (n-30)*6)))
    source.putalpha(ImageChops.multiply(alpha, mask))
    frames = []
    for i in range(4):
        cell = source.crop((i*source.width//4, 0, (i+1)*source.width//4, source.height))
        box = cell.getbbox()
        assert box and box[0] > 0 and box[2] < cell.width, (mode, i, box)
        frames.append(cell.crop(box))
    return frames


def effect(page, at, mode, phase, zoom):
    lengths = (31, 49, 55, 59) if mode == "thuong" else (32, 46, 55, 59)
    sprite = a1.brick.resize(effect_frames(mode)[phase], lengths[phase] * zoom)
    if phase == 3:
        sprite.putalpha(sprite.getchannel("A").point(lambda n: n * 58 // 100))
    center(page, sprite, (at[0], at[1] - sprite.height * .40))


@lru_cache
def battle_bg(mode):
    return a.read(SOURCE / f"ben-may-{mode}.png")


def blast_panel(mode, phase, width=248, height=225, *, show_guides=True):
    scale = 1.23
    origin = (96, 458)
    ground = "standard" if mode == "thuong" else mode
    reference = ground == "lightning"
    guides = phase is None and show_guides
    bg = battle_bg(ground)
    image = crop_field(origin, width, height, scale, bg)
    impact = point((0, 0), a.delta(FIELD["impact"], origin), scale)
    start = point((0, 0), a.delta(FIELD["target"], origin), scale)
    report = FIELD[ground]
    landing = point((0, 0), a.delta(report["landing"], origin), scale)
    idle = layout.body_at((9, -16), scale)
    a.place_actor(image, layout.mirror(idle, -1), landing, scale, -1)
    if guides:
        rim(image, impact, report["radius"], scale, a.CYAN)
        rim(image, impact, report["crater"], scale, a.GOLD)
        layout.dot(image, impact, a.INK, 2)
        layout.stroke(image, (start, (start[0]+24, start[1])), a.INK)
        layout.stroke(image, (landing, (landing[0]+24, landing[1])), a.INK)
        if landing != start:
            layout.arrow(image, (start[0]+24, start[1]), (landing[0]+24, landing[1]), a.INK, 1, 4)
    elif reference:
        flash = crop_field(origin, width, height, scale, battle_bg("lightning-chop"))
        base = crop_field(origin, width, height, scale, bg)
        diff = ImageChops.difference(flash.convert("RGB"), base.convert("RGB"))
        red, green, blue = diff.split()
        mask = ImageChops.lighter(red, ImageChops.lighter(green, blue))
        flash.putalpha(mask.point(lambda n: 255 if n else 0))
        image.alpha_composite(flash)
    elif phase is not None:
        effect(image, impact, mode, phase, scale)
    return image


def blast_sheet():
    page = sheet("Búa Minotaur · Va chạm và hố",
                 "Ca thử trên Bến Mây · Một lần va chạm · Vòng sát thương 82 px cho cả thường lẫn Pow", (1344, 964))
    for row, (mode, label, phases, timing) in enumerate((
        ("thuong", "Thường · tím xám, mảnh sắt", ("Chớp", "Mảnh văng", "Bụi", "Khói tan"),
         ("0,00 s", "0,08 s", "0,18 s", "0,32 s", "0,46 s")),
        ("pow", "Pow · lõi trắng-vàng, tia tím-hồng", ("Chớp lõi", "Tia quanh lõi", "Tia tím-hồng", "Khói tan"),
         ("0,00 s", "0,12 s", "0,24 s", "0,42 s", "0,58 s")),
    )):
        y = 90 + row*282
        a.text(page, (24, y), label, 21, a.INK if row == 0 else PINK, True)
        for i, name in enumerate((*phases, "Hố và điểm tựa")):
            x = 24 + i*260
            page.alpha_composite(blast_panel(mode, i if i < 4 else None), (x, y + 33))
            a.text(page, (x+9, y+43), name, 15, bold=True, stroke=2)
            a.text(page, (x+236, y+232), timing[i], 14, anchor="ra", stroke=2)
    y = 662
    for i, (phase, title) in enumerate(((0, "Sấm Sét · nổ thường"), (None, "Sấm Sét · hố 24 px"))):
        x = 24 + i*260
        page.alpha_composite(blast_panel("lightning", phase), (x, y))
        a.text(page, (x+9, y+12), title, 15, bold=True, stroke=2)
    a.text(page, (565, y+11), "Cùng điểm chạm, cùng vị trí chân, cùng tỉ lệ 1,23×", 19, bold=True)
    a.text(page, (565, y+56), "Vàng · hố: 20 px thường, 16 px Pow, 24 px Sấm Sét", 16, a.GOLD)
    a.text(page, (565, y+90), "Lam · bán kính sát thương: 82 px cho cả ba ca", 16, a.CYAN)
    a.text(page, (565, y+128), "Ca này chân hạ 8,72 px với thường, 14,87 px với Sấm Sét.", 16)
    a.text(page, (565, y+160), "Pow còn nền đỡ ở mép hố nên chân giữ nguyên độ cao.", 16)
    a.text(page, (565, y+194), "Mảnh, bụi và tia chỉ là hiệu ứng.", 16, a.MUTED)
    save(page, "no-ho")


def arm_pose(page, feet, zoom, hand, turn, *, dissolve=False):
    body = layout.body_at(hand, zoom).copy()
    _, forearm = layout.moved_arm(hand, zoom)
    body.alpha_composite(forearm)
    metal = a1.layer(ART["thuong"], DESIGN.ratio, DESIGN.grip, hand, turn, zoom)
    if dissolve:
        # Cán và vài lát sắt tan dần trên tay. Hình lửa cuối lấy nguyên A1.
        metal.putalpha(metal.getchannel("A").point(lambda n: n * 49 // 100))
        fire = a1.layer(ART["pow"], a1.POW_RATIO, DESIGN.pow_grip, hand, turn, zoom)
        fire.putalpha(fire.getchannel("A").point(lambda n: n * 80 // 100))
        body.alpha_composite(fire)
    body.alpha_composite(metal)
    body.alpha_composite(layout.hand_only(forearm, hand, zoom))
    a.place_actor(page, body, feet, zoom)


def sequence_panel(index, mode):
    width, height = 176, 178
    if index >= 5:
        return blast_panel(mode, 0 if index == 5 else None, width, height, show_guides=False)
    zoom = 2
    page = crop_field((234, 478), width, height, zoom)
    feet = (60, 142)
    state = "pow" if mode == "pow" else "thuong"
    if index == 0:
        actor(page, feet, zoom, "draw", marks=True)
    elif index == 1:
        arm_pose(page, feet, zoom, RAISE if mode == "pow" else SWING, -55 if mode == "pow" else -120)
    elif index == 2:
        if mode == "pow":
            arm_pose(page, feet, zoom, RAISE, -32, dissolve=True)
        else:
            actor(page, feet, zoom, "thuong", marks=True)
    elif index == 3:
        a.place_actor(page, layout.body_at(a1.FIST, zoom), feet, zoom)
        release = point(feet, a1.RELEASE, zoom)
        if mode == "pow":
            slash(page, point(feet, (25, -12), zoom), 1.55)
        center(page, airborne(state, 1.42, 22), (release[0]+16, release[1]-9))
        layout.dot(page, release, a.GREEN, 3)
    else:
        projectile(page, (119, 100), 2, 22, .18, state)
    return page


def storyboard():
    page = sheet("Búa Minotaur · Nhịp ném và Pow",
                 "t₀ là lúc nhả · τ là lúc chạm · Nhịp bay tùy quỹ đạo", (1344, 686))
    rows = (
        ("Thường · một tay", "thuong", ("Vừa rút", "Vung qua vai", "Giữ lực", "Nhả búa", "Bay xoay", "Chạm", "Hố 20 px"),
         ("0,14 s", "0,12 s", "Theo người chơi", "t₀", "Sau t₀", "τ", "τ + 0,46 s")),
        ("Pow · búa hóa đầu bò lửa", "pow", ("Vừa rút", "Giơ cao", "Búa tan", "Nhả · chém tím", "Bay bám hướng", "Chớp lõi", "Hố 16 px"),
         ("0,14 s", "0,12 s", "0,25 s", "t₀ · chém 0,12 s", "Sau t₀", "τ", "τ + 0,58 s")),
    )
    for row, (name, mode, labels, timing) in enumerate(rows):
        y = 96 + row * 257
        a.text(page, (24, y), name, 22, a.INK if row == 0 else PINK, True)
        for i, label in enumerate(labels):
            x = 24 + i*186
            page.alpha_composite(sequence_panel(i, mode), (x, y+35))
            a.text(page, (x+9, y+47), label, 15, bold=True, stroke=2)
            a.text(page, (x+9, y+218), timing[i], 14, a.MUTED)
    a.text(page, (24, 629), "Hai dạng dùng cùng điểm nhả P2. Vệt chém nằm ở tay ném và tan trước lúc va chạm.",
           16, a.MUTED)
    save(page, "pow")


if __name__ == "__main__":
    weapon_sheet()
    projectile_sheet()
    blast_sheet()
    storyboard()
    minimum = measure_flight()
    assert min(minimum) >= 8, minimum
    print("Cạnh ngắn nhất ở 640×360:", minimum)
