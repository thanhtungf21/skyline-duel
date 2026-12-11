"""Dựng bốn tờ A2 Lu Gạch từ sprite A1, ma-nơ-canh P2 và render Bến Mây."""
import importlib.util
import json
import sys
from functools import lru_cache
from math import cos, hypot, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageOps

OUT = Path(__file__).resolve().parent
SOURCE = OUT / "nguon"
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("brick_a1", OUT.parent / "a1/dung-to.py")
a1 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(a1)
a, p2 = a1.a, a1.p2
FIELD = json.loads((SOURCE / "ben-may.json").read_text())
SKY = a.read(SOURCE / "ben-may.png")
CRATER = a.read(SOURCE / "ben-may-ho.png")
PACK = a1.concept("thuong", "a")
BRICK = a1.concept("brick")
POW = a1.concept("pow", "a")
FIST = p2.fist("brick")
SUPPORT = (13.1, -5.2)
STOW = (-13, -12)
LAUNCH = p2.launch("brick")
PACK_ANCHOR = (.61, .68)
BRICK_GRIP = (.34, .70)
POW_GRIP = (.30, .67)
WARM = "#ffad64"
PINK = "#ff7d9e"
VIOLET = "#c8abff"
WHITE = "#eaf4f5"
ORANGE = "#ff8a53"
ANGL = 18
AIR_BRICK = 15
REST_HAND = (7, -4.5)
AIR_POW = a.H * .77
VARIANTS = (
    ("Thường", "1 viên", (0,), False, False),
    ("+ST", "1 viên · vòng vàng", (0,), True, False),
    ("+1", "2 lượt nhả · cách 1 s", (0, 1), False, False),
    ("+2", "3 lượt nhả · cách 1 s", (0, 1, 2), False, False),
    ("×3", "3 viên · −6° / 0° / +6°", (-6, 0, 6), False, False),
    ("Pow", "1 lu · hệ số 1,38", (0,), False, True),
)


def new_sheet(title, subtitle, width, height):
    page = Image.new("RGBA", (width, height), a.BG)
    a.title(page, title, subtitle)
    return page


def save(page, name):
    page.convert("RGB").save(OUT / f"lu-gach-{name}.png", optimize=True)


def world_point(origin, offset, zoom=1, facing=1):
    return origin[0] + offset[0] * facing * zoom, origin[1] + offset[1] * zoom


def center(page, sprite, at):
    page.alpha_composite(sprite, (round(at[0] - sprite.width / 2), round(at[1] - sprite.height / 2)))


def stroke(page, points, color, width=1):
    ImageDraw.Draw(page).line(points, fill=color, width=width, joint="curve")


def dot(page, pt, color, radius=3):
    x, y = pt
    ImageDraw.Draw(page).ellipse((x - radius, y - radius, x + radius, y + radius),
                                 outline=color, width=max(1, radius // 3))


def arrow(page, start, end, color, width=2, tip=6):
    dx, dy = end[0] - start[0], end[1] - start[1]
    length = hypot(dx, dy)
    ux, uy = dx / length, dy / length
    ax, ay = end[0] - tip * ux, end[1] - tip * uy
    stroke(page, (start, end), color, width)
    ImageDraw.Draw(page).polygon((end, (ax - uy * tip * .55, ay + ux * tip * .55),
                                  (ax + uy * tip * .55, ay - ux * tip * .55)), fill=color)


def mounted(sprite, fraction, point, zoom, length, turn=0):
    anchor = tuple(dim * frac for dim, frac in zip(sprite.size, fraction))
    return a.on_canvas(sprite, a.layer_size(zoom), anchor, a.point(point, zoom),
                       length * zoom / max(sprite.size), radians(turn))


def hand_only(layer, point, zoom):
    mask = Image.new("L", layer.size)
    x, y = a.point(point, zoom)
    r = 3.25 * zoom
    ImageDraw.Draw(mask).ellipse((x - r, y - r, x + r, y + r), fill=255)
    result = layer.copy()
    result.putalpha(ImageChops.multiply(mask, result.getchannel("A")))
    return result


@lru_cache
def moved_arm(point, zoom, far=False):
    _, upper, fore = a.pilot_hold()
    shoulder = a.move(a.MANNEQUIN_SHOULDER, (-2.0, .7)) if far else a.MANNEQUIN_SHOULDER
    rig = a.joints(p2.T1, shoulder, point)
    layers = a.arm_layers(p2.T1, rig, zoom, upper, fore)
    return layers


@lru_cache
def body_at(hand, zoom):
    if hand == FIST:
        return a1.pilot(zoom)
    torso, _, _ = a.pilot_hold()
    body = a.on_canvas(torso, a.layer_size(zoom), a.HOLD_FEET, a.point((0, 0), zoom), a.CANVAS_K * zoom)
    for layer in moved_arm(hand, zoom):
        body.alpha_composite(layer)
    origin, scale, layers = p2.pilot_head()
    for layer in layers:
        body.alpha_composite(a.on_canvas(layer, body.size, (0, 0), a.point(origin, zoom), scale * zoom))
    return body


def pose_layers(state, zoom, hand=FIST, pack_on=None, shake=0, heat=1):
    body = body_at(hand, zoom).copy()
    if pack_on is None:
        pack_on = state in ("rest", "brick")
    pack = mounted(PACK, PACK_ANCHOR, STOW, zoom, .72 * a.H)
    if pack_on:
        body = Image.alpha_composite(pack, body)
    held = Image.new("RGBA", body.size)
    if state == "pow":
        # Tay xa đỡ từ phía dưới, ống tay nằm sau thân và phần nắm ở trước lu.
        upper, fore = moved_arm(SUPPORT, zoom, far=True)
        far_arm = Image.alpha_composite(upper, fore)
        body = Image.alpha_composite(far_arm, body)
        jar = POW if heat == 1 else ImageEnhance.Brightness(POW).enhance(heat)
        held = mounted(jar, POW_GRIP, hand, zoom, AIR_POW, shake)
    elif state == "brick":
        held = mounted(BRICK, BRICK_GRIP, hand, zoom, .30 * a.H)
    body.alpha_composite(held)
    if state == "pow":
        body.alpha_composite(hand_only(fore, SUPPORT, zoom))
    if state in ("pow", "brick"):
        body.alpha_composite(hand_only(body_at(hand, zoom), hand, zoom))
    return body, held, pack


def mirror(image, facing):
    return image if facing == 1 else ImageOps.mirror(image)


def measure(state, z, facing):
    _, held, pack = pose_layers(state, z, hand=REST_HAND if state == "rest" else FIST)
    source = pack if state == "rest" else held
    return a.count_overlap(mirror(source, facing), mirror(a.head_mask(z), facing))


def actor(page, feet, z, state, facing=1, marks=False, **options):
    body, held, pack = pose_layers(state, z, **options)
    if marks:
        mask = held.getchannel("A").point(lambda n: 255 if n else 0)
        if state == "rest":
            mask = pack.getchannel("A").point(lambda n: 255 if n else 0)
        overlap = ImageChops.multiply(mask, a.head_mask(z))
        tint = Image.new("RGBA", body.size, PINK)
        tint.putalpha(overlap.point(lambda n: n // 2))
        body.alpha_composite(tint)
    a.place_actor(page, mirror(body, facing), feet, z, facing=facing)
    if marks:
        hand = options.get("hand", FIST)
        radius = max(2, round(z))
        if state in ("rest", "brick"):
            dot(page, world_point(feet, STOW, z, facing), VIOLET, radius)
        if state in ("brick", "pow"):
            dot(page, world_point(feet, hand, z, facing), a.CYAN, radius)
            dot(page, world_point(feet, LAUNCH, z, facing), a.GREEN, radius)
        if state == "pow":
            dot(page, world_point(feet, SUPPORT, z, facing), a.GOLD, radius)


def pane(origin, width, height, scale=1, dug=False):
    image = CRATER if dug else SKY
    x, y = origin
    crop = (round(x), round(y), round(x + width / scale), round(y + height / scale))
    return image.crop(crop).resize((width, height), Image.Resampling.LANCZOS)


def pose_field(width, height, z):
    # Khung 960×540 = 1 px trên tờ cho mỗi px luật. Khung 640×360 dùng cùng phần sân ở 2/3.
    image = pane((0, 155), width, height, z)
    sections = (
        ("Đeo lưng", "rest", ((83, 549), (237, 549))),
        ("Thường", "brick", ((403, 585), (557, 621))),
        ("Pow", "pow", ((723, 405), (877, 621))),
    )
    for index, (title, state, spots) in enumerate(sections):
        x = (index * 2 + 1) * width / 6
        tag = f"{title} · {width}×{height}"
        a.text(image, (x, 28 * z), tag, max(12, round(19 * z)), anchor="ma", bold=True, stroke=2)
        for spot, facing in zip(spots, (1, -1)):
            feet = world_point((0, 0), a.delta(spot, (0, 155)), z)
            options = {"hand": REST_HAND} if state == "rest" else {}
            actor(image, feet, z, state, facing, True, **options)
            if state != "rest":
                angle = 25 if facing == 1 else 65
                image.alpha_composite(p2.aim_guide(image.size, feet, facing, angle, z,
                                                   "Cung có kim", True, LAUNCH))
    return image


def weapon_sheet():
    page = new_sheet("Lu Gạch A · Đeo và cầm",
                     "MB-18 P2 · Vũ khí đứng ở góc 0° khi ngắm · Mốc đo theo chân nhân vật", 1248, 1740)
    states = (
        ("Đeo lưng", "rest", PACK, .72, VIOLET),
        ("Ném thường", "brick", BRICK, .30, a.CYAN),
        ("Ôm lu Pow", "pow", POW, .77, a.GOLD),
    )
    for i, (title, state, sprite, ratio, tint) in enumerate(states):
        x = 24 + i * 402
        a.box(page, (x, 94, x + 382, 595))
        a.text(page, (x + 18, 110), title, 22, tint, True)
        a1.place_center(page, sprite, x + 81, 269, ratio * 150)
        a.text(page, (x + 81, 337), f"{ratio:.2f} H".replace(".", ","), 15, a.MUTED, anchor="ma")
        for y, facing, label in ((268, 1, "Quay phải ×4"), (475, -1, "Quay trái ×4")):
            options = {"hand": REST_HAND} if state == "rest" else {}
            actor(page, (x + 246, y), 4, state, facing, True, **options)
            a.text(page, (x + 246, y+12), label, 14, a.MUTED, anchor="ma")
        for j, (label, z) in enumerate((("960×540", 1), ("640×360", 2 / 3), ("×4", 4))):
            overlap = f"{measure(state, z, 1)} / {measure(state, z, -1)} px²"
            a.text(page, (x + 18, 512 + 24*j), label, 15, a.MUTED)
            a.text(page, (x + 362, 512 + 24*j), overlap, 15, a.INK, anchor="ra")
    a.text(page, (24, 610), "Số đo giao vùng đầu theo hướng phải / trái. Hồng · vùng đầu giao với sprite.",
           15, a.MUTED)
    a.text(page, (24, 636), "Tím · neo đeo   Lam · tay nắm   Vàng · tay đỡ   Lục · điểm nhả", 16, a.INK)
    page.alpha_composite(pose_field(960, 540, 1), (144, 679))
    page.alpha_composite(pose_field(640, 360, 2 / 3), (304, 1249))
    a.text(page, (24, 1641), "Góc ở thước ngắm thay đổi giữa 25° và 65°. Tư thế và mốc cầm lật cùng nhân vật.",
           16, a.MUTED)
    save(page, "vu-khi")


@lru_cache
def airborne_sprite(pow_shot, size, angle):
    return a1.resize(POW if pow_shot else BRICK, size).rotate(angle, Image.Resampling.BICUBIC, expand=True)


def projectile(page, point, scale, heading, time, pow_shot=False, boost=False, reduced=False):
    length = (AIR_POW if pow_shot else AIR_BRICK) * scale
    turns = 1 if pow_shot else 2
    # Sprite gạch gốc nghiêng lên khoảng 20°. Lu đứng thẳng ở góc mỹ thuật 0°.
    angle = heading - (0 if pow_shot else 20)
    if not reduced:
        angle -= time * 360 * turns
    sprite = airborne_sprite(pow_shot, length, angle)
    x, y = point
    ux, uy = cos(radians(heading)), -sin(radians(heading))
    tail = (1.95 if pow_shot else 2.15) * length * (.55 if reduced else 1)
    for fraction, color in ((1., "#8e523e"), (.75, ORANGE), (.40, "#ffc384")):
        stroke(page, ((x-tail*ux*fraction, y-tail*uy*fraction), point),
               color, max(1, round(length * .085)))
    if boost:
        # Vòng +ST dùng tâm đạn và hướng màn hình. Cung hở bên phải cho thấy vòng không tự xoay.
        r = length * .73
        ImageDraw.Draw(page).arc((x-r, y-r, x+r, y+r), 23, 337, fill="#ffe173", width=max(1, round(scale)))
    center(page, sprite, point)
    return sprite.getbbox()


def flight_samples(page, variant, origin, scale, reduced=False):
    title, description, sequence, boost, pow_shot = variant
    x, y = origin
    for j, number in enumerate(sequence):
        heading = ANGL + (number if title == "×3" else 0)
        if title == "×3":
            dx, dy = 0, number * (4.8 if scale <= 1 else 5.2)
        else:
            dx, dy = (j - (len(sequence)-1)/2) * 36, -(j - (len(sequence)-1)/2) * 16
        age = .12 + (number if title in ("+1", "+2") else j * .07)
        projectile(page, (x+dx*scale, y+dy*scale), scale, heading, age, pow_shot, boost, reduced)


def small_ammo(reduced):
    scene = pane((492, 120), 640, 360, 2/3)
    for idx, variant in enumerate(VARIANTS):
        x, y = 18 + (idx % 3) * 205, 52 + (idx // 3) * 138
        tile = Image.new("RGBA", (193, 110), "#142230c4")
        scene.alpha_composite(tile, (x, y))
        a.text(scene, (x+12, y+9), variant[0], 15, bold=True)
        a.text(scene, (x+12, y+29), variant[1], 12, a.MUTED)
        flight_samples(scene, variant, (x+100, y+76), 2/3, reduced)
    title = "640×360 · Giảm chuyển động" if reduced else "640×360 · Đang xoay"
    a.text(scene, (18, 13), title, 17, bold=True, stroke=2)
    return scene


def projectile_sheet():
    page = new_sheet("Lu Gạch A · Đạn và vệt bay",
                     "Gạch xoay 2 vòng/s · Lu Pow xoay 1 vòng/s · Cùng chiều kim đồng hồ khi bay sang phải", 1360, 1070)
    for i, variant in enumerate(VARIANTS):
        x = 24 + i * 219
        a.box(page, (x, 99, x + 208, 371))
        a.text(page, (x+15, 115), variant[0], 21, bold=True)
        a.text(page, (x+15, 146), variant[1], 14, a.MUTED)
        flight_samples(page, variant, (x+116, 233), 1.63)
        arrow(page, (x+107, 330), (x+159, 310), a.GREEN)
        a.text(page, (x+14, 320), "Hướng bay", 13, a.MUTED)
        a.text(page, (x+14, 349), "↻ 1 vòng/s" if variant[-1] else "↻ 2 vòng/s", 13, WARM)
    for index, reduced in enumerate((False, True)):
        page.alpha_composite(small_ammo(reduced), (24 + index*672, 412))
    a.text(page, (24, 805), "Hai khung 640×360 hiển thị đúng cỡ", 20, bold=True)
    for index, line in enumerate((
        "Gạch bay 15 px, lu bay 25,41 px ở hệ 960×540. Thu về 640×360 và kiểm đủ vòng xoay có viền.",
        "+1/+2 trình các lượt nhả cách 1 s trên cùng đường bay. ×3 trình ba đường đồng thời sau khi đã tách.",
        "Vòng +ST đứng theo màn hình khi sprite xoay. Bay sang trái đảo chiều xoay.",
        "Giảm chuyển động: đạn ngừng tự xoay, bám theo tiếp tuyến đường bay, vệt ngắn hơn.",
        "Kiểm ảnh tại 640×360 qua 360 góc: cạnh lớn nhất của gạch tối thiểu 9 px, lu tối thiểu 16 px.",
    )):
        a.text(page, (24, 842 + 42*index), line, 17, a.MUTED)
    save(page, "dan")


@lru_cache
def effect_frames(pow_shot):
    source = a.read(SOURCE / ("no-pow.png" if pow_shot else "no-thuong.png"))
    red, green, blue, alpha = source.split()
    excess = ImageChops.subtract(green, ImageChops.lighter(red, blue))
    key = excess.point(lambda value: 255 - min(255, max(0, (value - 30) * 6)))
    source.putalpha(ImageChops.multiply(alpha, key))
    frames = []
    for index in range(4):
        tile = source.crop((index * source.width // 4, 0, (index + 1) * source.width // 4, source.height))
        assert tile.getbbox(), f"Khung nổ trống: {pow_shot=} {index=}"
        frames.append(tile.crop(tile.getbbox()))
    return frames


def effect(page, at, pow_shot, frame, scale):
    sizes = (52, 61, 66, 71) if pow_shot else (34, 43, 53, 59)
    tile = a1.resize(effect_frames(pow_shot)[frame], sizes[frame] * scale)
    if frame == 3:
        red, green, blue, alpha = tile.split()
        green = ImageChops.darker(green, red.point(lambda n: n * 83 // 100))
        tile = Image.merge("RGBA", (red, green, blue, alpha.point(lambda n: n * 60 // 100)))
    page.alpha_composite(tile, (round(at[0] - tile.width/2), round(at[1] - tile.height)))


def rim(page, impact, radius, scale, color):
    x, y = impact
    r = radius * scale
    ImageDraw.Draw(page).ellipse((x-r, y-r, x+r, y+r), outline=color, width=2)


def blast_panel(pow_shot, frame):
    variant = FIELD["pow" if pow_shot else "standard"]
    scene_origin, scale = (96, 448), 1.2
    scene = pane(scene_origin, 240, 230, scale, dug=frame > 0)
    impact = world_point((0, 0), a.delta(FIELD["impact"], scene_origin), scale)
    target = world_point((0, 0), a.delta(FIELD["target"], scene_origin), scale)
    landing = world_point((0, 0), a.delta(variant["landing"], scene_origin), scale)
    if frame == 4:
        # Đo cùng thước: điểm rơi dùng kết quả thật và vòng dùng bán kính thật.
        rim(scene, impact, variant["radius"], scale, a.CYAN)
        rim(scene, impact, variant["crater"], scale, a.GOLD)
        dot(scene, impact, WHITE)
        box = ImageDraw.Draw(scene)
        x, y = target
        box.rectangle((x - 14*scale, y-42*scale, x + 14*scale, y), outline="#b6dddf8c", width=1)
        stroke(scene, (target, (target[0]+25, target[1])), WHITE)
        stroke(scene, (landing, (landing[0]+25, landing[1])), WHITE)
        arrow(scene, (target[0]+25, target[1]), (landing[0]+25, landing[1]), WHITE, 1, 4)
    actor(scene, target if frame == 0 else landing, scale, "idle", facing=-1, hand=(-6, -15))
    if frame < 4:
        effect(scene, impact, pow_shot, frame, scale)
    return scene


def blast_sheet():
    page = new_sheet("Lu Gạch A · Va chạm và hố",
                     "Bến Mây render từ Godot · Vòng hố và vòng sát thương dùng cùng tỉ lệ", 1296, 854)
    titles = ("Chớp", "Mảnh văng", "Bụi đất nung", "Khói tan", "Hố và điểm rơi")
    for i, pow_shot in enumerate((False, True)):
        y = 99 + 310*i
        a.text(page, (24, y), "Pow · lu vỡ, gạch văng" if pow_shot else "Thường · gạch vỡ",
               21, a.GOLD if pow_shot else a.INK, True)
        timing = ("0,00 s", "0,14 s", "0,25 s", "0,42 s", "0,60 s") if pow_shot else (
            "0,00 s", "0,08 s", "0,17 s", "0,31 s", "0,46 s")
        for frame, (title, time) in enumerate(zip(titles, timing)):
            x = 24 + frame * 252
            page.alpha_composite(blast_panel(pow_shot, frame), (x, y+35))
            a.text(page, (x+8, y+48), title, 15, bold=True, stroke=2)
            a.text(page, (x+230, y+243), time, 14, anchor="ra", stroke=2)
    a.text(page, (24, 729), "Vàng · bán kính hố 32 px", 17, a.GOLD)
    a.text(page, (349, 729), "Lam · bán kính sát thương 82 px", 17, a.CYAN)
    a.text(page, (24, 769), "Chân mục tiêu hạ 11,14 px xuống nền đỡ kế tiếp ở cả hai phát. Vệt mảnh Pow chỉ là hiệu ứng.",
           17, a.MUTED)
    a.text(page, (24, 802), "Các bán kính trên dùng đơn vị luật. Mỗi ô phóng 1,2×. Mốc giây tính từ lúc chạm.",
           15, a.MUTED)
    save(page, "no-ho")


def story_panel(index, pow_shot):
    scale = 1.55
    origin = (132, 458)
    page = pane(origin, 166, 195, scale, dug=index >= 4)
    feet = world_point((0, 0), a.delta((166, 549), origin), scale)
    impact = world_point((0, 0), a.delta(FIELD["impact"], origin), scale)
    if index == 0:
        hand = (-6, -15)
        actor(page, feet, scale, "rest" if pow_shot else "brick", hand=hand)
        start = world_point(feet, (-13, -21), scale)
        end = world_point(feet, (-5 if pow_shot else -7, -34 if pow_shot else -25), scale)
        arrow(page, start, end, a.GOLD, 2)
    elif index == 1:
        actor(page, feet, scale, "pow" if pow_shot else "brick",
              shake=4 if pow_shot else 0, heat=.92)
        if pow_shot:
            for x in (57, 89):
                stroke(page, ((x-3, 108), (x+1, 103), (x-1, 99)), a.GOLD, 2)
    elif index == 2:
        actor(page, feet, scale, "idle", hand=(16, -12.5), pack_on=not pow_shot)
        launch = world_point(feet, LAUNCH, scale)
        projectile(page, (launch[0] + 13, launch[1] - 7), scale, ANGL, 0, pow_shot)
        dot(page, launch, a.GREEN)
    elif index == 3:
        arrow(page, (29, 136), (82, 105), "#ebc79e", tip=5)
        projectile(page, (104, 96), scale, ANGL, .12, pow_shot)
    elif index == 4:
        effect(page, impact, pow_shot, 1, scale)
    elif index == 5:
        rim(page, impact, FIELD["pow" if pow_shot else "standard"]["crater"], scale, a.GOLD)
        effect(page, impact, pow_shot, 3, scale)
    else:
        actor(page, feet, scale, "rest", hand=REST_HAND)
        dot(page, world_point(feet, STOW, scale), VIOLET)
    return page


def storyboard():
    page = new_sheet("Lu Gạch A · Nhịp thao tác",
                     "Thường ném gạch một tay · Pow nhấc lu khỏi lưng, ôm bằng hai tay rồi ném", 1280, 816)
    for row, pow_shot in enumerate((False, True)):
        y = 103 + 309*row
        a.text(page, (24, y), "Pow · một lu" if pow_shot else "Thường · một viên gạch",
               21, a.GOLD if pow_shot else a.INK, bold=True)
        titles = ("Gỡ lu", "Rung · giữ lực", "Nhả", "Bay", "Chạm", "Hố", "Đeo lại") if pow_shot else (
            "Rút gạch", "Giữ lực", "Nhả", "Bay", "Chạm", "Hố", "Về tư thế nghỉ")
        times = ("0,00–0,12 s", "0,12–0,37 s · +giữ", "t₀", "t₀ + 0,12 s", "t₁ · chạm",
                 "t₁ + 0,42 s", "Sau phát") if pow_shot else (
            "0,00–0,16 s", "Theo người chơi", "t₀", "t₀ + 0,12 s", "t₁ · chạm", "t₁ + 0,31 s", "Sau phát")
        for i, (title, time) in enumerate(zip(titles, times)):
            x = 24 + i * 176
            page.alpha_composite(story_panel(i, pow_shot), (x, y+51))
            a.text(page, (x+7, y+27), title, 16, bold=True)
            a.text(page, (x+7, y+253), time, 14, a.MUTED)
    a.text(page, (24, 716), "Hai ô Nhả dùng cùng điểm P2 (31, −17). Chấm lục là điểm nhả, ảnh đạn ở ngay sau mốc.",
           16, a.MUTED)
    a.text(page, (24, 752), "Rung và nóng lên 0,25 s là nhịp hình. t₀ là lúc luật phóng, t₁ phụ thuộc quỹ đạo.",
           16, a.MUTED)
    save(page, "pow")


def check_geometry():
    _, held, _ = pose_layers("pow", 4)
    alpha = held.getchannel("A")
    assert alpha.getpixel(tuple(round(v) for v in a.point(LAUNCH, 4))) == 0
    assert alpha.getpixel(tuple(round(v) for v in a.point(FIST, 4))) == 255
    _, far = moved_arm(SUPPORT, 4, far=True)
    for layer, point in ((far, SUPPORT), (body_at(FIST, 4), FIST)):
        assert layer.getchannel("A").getpixel(tuple(round(v) for v in a.point(point, 4))) > 0
    for pow_shot, length in ((False, AIR_BRICK), (True, AIR_POW)):
        short = []
        for turn in range(360):
            sprite = airborne_sprite(pow_shot, length * 2 / 3, turn)
            bounds = sprite.getchannel("A").point(lambda n: 255 if n >= 128 else 0).getbbox()
            short.append(max(bounds[2] - bounds[0], bounds[3] - bounds[1]))
        print("Cạnh lớn nhất nhỏ nhất qua 360 góc tại 640:", "Pow" if pow_shot else "Gạch", min(short))
        assert min(short) >= 8
    for stage in ("rest", "brick", "pow"):
        print(stage, [(z, measure(stage, z, 1), measure(stage, z, -1)) for z in (1, 2/3, 4)])
    for sprite, fraction in ((PACK, PACK_ANCHOR), (BRICK, BRICK_GRIP), (POW, POW_GRIP)):
        print("Sprite:", sprite.size, "Mốc:", tuple(round(n * f) for n, f in zip(sprite.size, fraction)))


if __name__ == "__main__":
    check_geometry()
    weapon_sheet()
    projectile_sheet()
    blast_sheet()
    storyboard()
