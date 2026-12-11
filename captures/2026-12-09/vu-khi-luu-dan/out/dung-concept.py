from math import atan2, cos, degrees, floor, radians, sin, sqrt
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[3]
ART = ROOT / "art"
ARSENAL = ART / "equipment/arsenal"
BODY = ART / "equipment/body/chuan"
CONCEPT = OUT / "concept"
RESAMPLE = Image.Resampling.LANCZOS

BG, PANEL = "#101f2a", "#182f3b"
INK, MUTED = "#fff1db", "#b5cbd0"
MINT, GOLD, DARK = "#82e9cf", "#ffcc76", "#081926"
H = 33
LAUNCH = (31, -17)
PIVOT = (14, -15)
REF_ANGLE = 45


def read(path):
    return Image.open(path).convert("RGBA")


def crop_alpha(im, threshold=12):
    return im.crop(im.getchannel("A").point(lambda a: 255 if a > threshold else 0).getbbox())


grenade = crop_alpha(read(ARSENAL / "grenade.png"))
shell = crop_alpha(read(ARSENAL / "shots/grenade_projectile.png"))
cannon = crop_alpha(read(ARSENAL / "cannon.png"))
rocket_original = read(OUT / "ten-lua-imagegen.png")
rocket_original.putalpha(rocket_original.getchannel("A").point(lambda a: a if a > 90 else 0))
rocket = crop_alpha(rocket_original)
head = read(BODY / "fit/head_side.png")
body = read(BODY / "body_hold.png")
torso = body.crop((1, 1, 332, 177))
upper = body.crop((481, 51, 652, 159))
fore = body.crop((753, 76, 940, 159))
lying = read(BODY / "body_ground.png").crop((0, 0, 330, 140))


def make_launcher():
    im = Image.new("RGBA", (580, 334))
    d = ImageDraw.Draw(im)
    # Flat colored blocks with broad asymmetrical silhouette, matching the inventory grenade.
    d.rounded_rectangle((145, 206, 274, 284), 16, fill="#163c43", outline=DARK, width=13)
    d.rounded_rectangle((72, 218, 220, 274), 20, fill="#ad6431", outline=DARK, width=12)
    d.line((95, 237, 177, 237), fill="#ffcd72", width=12)
    d.polygon([(260, 196), (335, 210), (315, 319), (267, 331), (248, 311)], fill=DARK)
    d.polygon([(274, 218), (318, 224), (302, 305), (269, 313)], fill="#bc7638")
    d.line((286, 235, 272, 286), fill="#ffc665", width=11)
    d.rounded_rectangle((7, 86, 123, 205), 35, fill="#076260", outline=DARK, width=15)
    d.polygon([(51, 78), (278, 70), (402, 37), (493, 47), (516, 243),
               (429, 261), (271, 236), (59, 220), (34, 189), (35, 116)], fill=DARK)
    d.polygon([(66, 94), (280, 86), (409, 54), (475, 60), (496, 227), (429, 244),
               (273, 219), (67, 203), (51, 179), (50, 122)], fill="#00867e")
    d.polygon([(52, 160), (287, 175), (431, 206), (491, 188), (496, 226), (429, 244),
               (273, 219), (67, 203), (51, 179)], fill="#005c61")
    d.line((91, 112, 245, 105), fill="#5dd1bb", width=14)
    d.polygon([(123, 87), (172, 84), (172, 216), (124, 212)], fill=DARK)
    d.polygon([(133, 96), (161, 94), (161, 203), (133, 200)], fill="#e2a539")
    d.line((138, 108, 138, 148), fill="#ffe293", width=8)
    d.ellipse((430, 5, 576, 279), fill=DARK)
    d.ellipse((442, 20, 563, 264), fill="#e9a83f")
    d.ellipse((458, 37, 555, 244), fill="#ffe094")
    d.ellipse((471, 54, 552, 232), fill="#15333f", outline=DARK, width=12)
    d.arc((480, 62, 543, 223), 40, 150, fill="#00867e", width=13)
    d.rounded_rectangle((200, 121, 258, 151), 12, fill="#edb047", outline=DARK, width=7)
    return im


launcher = make_launcher()
# World size and anchor points describe this drawing at display scale.
LAUNCHER_W = 57
STOCK, GRIP, BRACE, MOUTH = (13, 23), (28, 28), (40, 22), (51, 14)


def font(size, bold=False):
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/{name}", size)


def label(im, xy, content, size=21, color=INK, bold=False, anchor=None, stroke=0):
    ImageDraw.Draw(im).text(xy, content, font=font(size, bold), fill=color, anchor=anchor,
                            stroke_width=stroke, stroke_fill=DARK)


def pxy(point):
    return tuple(round(v) for v in point)


def resize(im, width):
    return im.resize((round(width), max(1, round(im.height * width / im.width))), RESAMPLE)


def put(im, sprite, xy, width=None, turn=0, centered=False):
    if width is not None:
        sprite = resize(sprite, max(1, width))
    if turn:
        sprite = sprite.rotate(turn, Image.Resampling.BICUBIC, expand=True)
    if centered:
        xy = (xy[0] - sprite.width / 2, xy[1] - sprite.height / 2)
    im.alpha_composite(sprite, pxy(xy))


def box(im, bounds, fill=PANEL):
    ImageDraw.Draw(im).rounded_rectangle(bounds, 13, fill=fill, outline="#294651", width=1)


def line(im, points, fill=MINT, width=2):
    ImageDraw.Draw(im).line([pxy(p) for p in points], fill=fill, width=width, joint="curve")


def circle(im, point, r, fill=None, outline=None, width=1):
    x, y = point
    ImageDraw.Draw(im).ellipse((x-r, y-r, x+r, y+r), fill=fill, outline=outline, width=width)


def arrow(im, a, b, color=MINT, width=2):
    line(im, [a, b], color, width)
    t = atan2(a[1]-b[1], a[0]-b[0])
    ImageDraw.Draw(im).polygon([b, (b[0]+9*cos(t+.5), b[1]+9*sin(t+.5)),
                                (b[0]+9*cos(t-.5), b[1]+9*sin(t-.5))], fill=color)


def arc(im, x, y, r, start, end, color, width=2):
    ImageDraw.Draw(im).arc((x-r, y-r, x+r, y+r), start, end, fill=color, width=width)


def page(title, sub, height, width=1440):
    im = Image.new("RGBA", (width, height), BG)
    label(im, (34, 23), "SKYLINE DUEL   /   SD-11   /   CỔNG A", 17, MINT, True)
    label(im, (32, 53), title, 43, INK, True)
    label(im, (35, 119), sub, 20, MUTED)
    return im


def save(im, name):
    im.convert("RGB").save(CONCEPT / f"grenade-{name}.png", optimize=True)


def local(origin, point, scale):
    return (origin[0]+point[0]*scale, origin[1]+point[1]*scale)


def rotate_point(point, angle):
    a = radians(angle)
    return (point[0]*cos(a)+point[1]*sin(a), -point[0]*sin(a)+point[1]*cos(a))


def weapon_point(feet, point, scale, angle):
    within = (point[0]-STOCK[0], point[1]-STOCK[1])
    return local(local(feet, PIVOT, scale), rotate_point(within, angle), scale)


def arm(im, origin, elbow, fist, scale):
    for sprite, start, end in [(upper, origin, elbow), (fore, elbow, fist)]:
        dx, dy = end[0]-start[0], end[1]-start[1]
        put(im, sprite, ((start[0]+end[0])/2, (start[1]+end[1])/2),
            sqrt(dx*dx+dy*dy)+5*scale, -degrees(atan2(dy, dx)), True)


def mannequin(im, feet, s, pose, angle=REF_ANGLE, recoil=False):
    # The head/torso/arm strips keep their existing anchors and scale; only the arm joints move.
    t = local(feet, (4, -14.58), s)
    h = local(t, (-.48, 2.82), s)
    turn = angle if pose == "pow" else 0
    back = local(feet, (-18, -13), s)
    release = local(feet, LAUNCH, s)
    hand = local(feet, (27, -18), s)
    if pose == "back":
        line(im, [local(feet, (-18, -19), s), local(feet, (-8, -6), s)], DARK, max(2, round(5*s)))
        put(im, grenade, back, 13*s, -28, True)
    if pose in {"back", "empty", "watch"}:
        put(im, lying, local(feet, (-20, -15.5), s), 30*s)
    else:
        put(im, torso, local(t, ((140-681)*14.58/317, (180-203)*14.58/317), s),
            660*14.58/317*s)
    hs = H / 732 * s
    if pose != "pow":
        put(im, head, (h[0]-700*hs, h[1]-1060*hs), 1479*hs)
    if pose == "ready":
        arm(im, local(feet, (1, -9), s), local(feet, (14, -6), s), hand, s)
        put(im, grenade, local(feet, (29, -22), s), 14*s, 8, True)
    elif pose == "throw":
        arm(im, local(feet, (1, -9), s), local(feet, (17, -14), s), release, s)
    elif pose == "pow":
        p = local(feet, (-3, 1), s) if recoil else feet
        grip, brace = [weapon_point(p, k, s, turn) for k in (GRIP, BRACE)]
        arm(im, local(feet, (6, -9), s), local(feet, (29, -11), s), brace, s)
        center = weapon_point(p, (LAUNCHER_W/2, launcher.height*LAUNCHER_W/launcher.width/2), s, turn)
        put(im, launcher, center, LAUNCHER_W*s, turn, True)
        put(im, head, (h[0]-700*hs, h[1]-1060*hs), 1479*hs)
        arm(im, local(feet, (0, -8), s), local(feet, (18, -5), s), grip, s)


def skyport():
    # Bến Mây backdrop and visible deck geometry from skyport_art.gd / duel_map.gd.
    im = read(ART / "skyport.webp").resize((1440, 810), RESAMPLE)
    veil = Image.new("RGBA", im.size)
    ImageDraw.Draw(veil).rectangle((0, 0, 1439, 620), fill=(25, 44, 72, 128))
    im.alpha_composite(veil)
    d = ImageDraw.Draw(im)
    for x, y, w, h, fill in [(0, 621, 1440, 189, "#264956"), (0, 549, 363, 72, "#416975"),
                               (1077, 549, 363, 72, "#416975"), (378, 585, 108, 36, "#6e5750"),
                               (954, 585, 108, 36, "#6e5750"), (642, 405, 156, 216, "#416975")]:
        d.rectangle((x, y, x+w-1, y+h-1), fill=fill, outline="#203d50", width=3)
        d.rectangle((x, y, x+w-1, y+5), fill="#ffca83")
        d.rectangle((x+3, y+6, x+w-4, y+13), fill="#203d50")
    for x in [36, 96, 156, 291, 1107, 1242, 1302, 1362]:
        d.rectangle((x, 579, x+39, 590), "#203d50")
        d.rectangle((x+4, 582, x+35, 584), "#92b0a6")
    for x in range(36, 1440, 96):
        d.line((x, 633, x, 809), fill="#416975", width=3)
        d.rectangle((x+15, 640, x+69, 645), "#63838a")
    for center in [181, 1259]:
        for i in range(-2, 3):
            x = center + i*15
            d.line((x, 567, x-8, 577), fill="#f4bc76", width=4)
    # Preserve the map's tower motif from an existing Bến Mây screenshot at its native map scale.
    ref = read(ROOT / "screenshots/sd-11/xep-lop/ben-may-960x540.png")
    im.alpha_composite(ref.crop((428, 270, 532, 414)).resize((156, 216), RESAMPLE), (642, 405))
    return im, Image.alpha_composite(read(ART / "skyport.webp").resize((1440, 810), RESAMPLE), veil)


map_art, map_backdrop = skyport()


def miniature(im, proposed=True):
    feet = (151, 549)
    if proposed:
        mannequin(im, feet, 1, "pow")
        launch = weapon_point(feet, MOUTH, 1, REF_ANGLE)
        line(im, [launch, (197, 484), (214, 465)], GOLD, 3)
        put(im, rocket, (219, 460), 22, 38, True)
    else:
        mannequin(im, feet, 1, "throw")
        line(im, [(182, 532), (192, 513), (203, 502)], MINT, 2)
        put(im, shell, (207, 497), 15, -30, True)


def point_label(im, pt, textpos, content, color=MINT):
    line(im, [pt, (textpos[0], textpos[1]+10)], color, 1)
    circle(im, pt, 4, DARK, color, 2)
    label(im, textpos, content, 16, color, True, stroke=2)


def ruler(im, x, y, width, content):
    line(im, [(x, y), (x+width, y)], MUTED)
    for pos in [x, x+width]:
        line(im, [(pos, y-5), (pos, y+5)], MUTED)
    label(im, (x+width/2, y+9), content, 18, INK, True, "mt")


def tile(im, sprite, x, y, size, turn=0):
    box(im, (x, y, x+size, y+size), "#223e46")
    put(im, sprite, (x+size/2, y+size/2), size*.78*min(1, sprite.width/sprite.height), turn, True)


def weapon_sheet():
    im = page("Lựu Đạn và thần công", "Một vũ khí · hai dáng cầm · cùng icon trang bị", 1215)
    for x, title, sub in [(32, "Lựu Đạn · hiện tại", "Dáng ném, đeo dây sau lưng"),
                          (500, "Thần công · Pow đề xuất", "Nòng loe thấp, thân xanh ngọc và đai vàng"),
                          (968, "Kiểm hình dáng và icon", "Ô đồ lớn và 48 px ở đúng kích thước")]:
        box(im, (x, 161, x+440, 730))
        label(im, (x+20, 179), title, 25, bold=True)
        label(im, (x+20, 216), sub, 17, MUTED)
    s = 4.2
    put(im, grenade, (251, 332), 14*s, centered=True)
    line(im, [(299, 332-9*s), (299, 332+9*s)], MUTED)
    for y in [332-9*s, 332+9*s]:
        line(im, [(294, y), (304, y)], MUTED)
    label(im, (313, 321), "0,55H", 18, INK, True)
    put(im, launcher, (594, 259), LAUNCHER_W*s)
    ruler(im, 594, 410, LAUNCHER_W*s, "1,73H • chiều dài")
    for x in [54, 525]:
        ruler(im, x, 462, H*s, "1H • chiều cao đầu")
    feet = (134, 681)
    mannequin(im, feet, s, "ready")
    point_label(im, local(feet, (30, -18), s), (278, 537), "Nắm")
    point_label(im, local(feet, LAUNCH, s), (244, 686), "Phát (luật)", GOLD)
    mannequin(im, (384, 681), s, "back")
    point_label(im, local((384, 681), (-18, -13), s), (365, 689), "Đeo dây")
    feet = (674, 681)
    mannequin(im, feet, s, "pow")
    mouth = weapon_point(feet, MOUTH, s, REF_ANGLE)
    point_label(im, mouth, (840, 479), "Miệng nòng", GOLD)
    point_label(im, weapon_point(feet, BRACE, s, REF_ANGLE), (840, 543), "Tay đỡ")
    point_label(im, weapon_point(feet, GRIP, s, REF_ANGLE), (840, 599), "Tay nắm")
    point_label(im, local(feet, PIVOT, s), (560, 660), "Tì vai")
    point_label(im, local(feet, LAUNCH, s), (840, 639), "Phát (luật)", GOLD)
    tile(im, grenade, 995, 264, 170)
    tile(im, grenade, 1205, 325, 48)
    label(im, (997, 452), "Icon Lựu Đạn hiện tại", 20, bold=True)
    label(im, (997, 481), "Ô lớn 170 × 170     /     Ô thật 48 × 48", 16, MUTED)
    tile(im, cannon, 1000, 539, 48, 45)
    tile(im, launcher, 1183, 539, 48)
    label(im, (997, 600), "Pháo đỏ", 20, bold=True)
    label(im, (1177, 600), "Thần công", 20, bold=True)
    label(im, (997, 635), "Ống thuôn có dây đeo", 15, MUTED)
    label(im, (1177, 635), "Loe rộng, thân ngắn", 15, MUTED)
    label(im, (997, 676), "Hai ô dưới chỉ để đối chiếu silhouette.", 16, MUTED)
    for x, proposed, title in [(32, False, "Hiện tại · ném tay"), (768, True, "Đề xuất · vác vai")]:
        label(im, (x, 759), title + " • 640 × 360", 24, MINT, True)
        scene = map_art.copy()
        miniature(scene, proposed)
        view = scene.crop((0, 153, 960, 693)).resize((640, 360), RESAMPLE)
        put(im, view, (x, 798))
    label(im, (33, 1177), "Mốc ở 45° · gốc chân · +X sang phải, +Y xuống", 17, MUTED)
    label(im, (768, 1177), "Miệng nòng (34,5; −48,2)   /   Phát (31; −17)   /   Lệch (+3,5; −31,2)", 17, MUTED)
    save(im, "vu-khi")


def flight(im, point, width, is_rocket=False, angle=30, reduced=False, boost=False):
    x, y = point
    a = radians(angle)
    trail = min(14, width*.95) if reduced else min(56, width*1.5)
    ux, uy = cos(a), -sin(a)
    col = GOLD if (is_rocket or boost) else MINT
    for step in range(1, 4 if not reduced else 2):
        p = (x-ux*trail*step*.44, y-uy*trail*step*.44 + step*step*.5)
        q = (x-ux*trail*(step-1)*.44, y-uy*trail*(step-1)*.44 + (step-1)**2*.5)
        line(im, [p, q], col if step == 1 else "#88a876", 2 if reduced else 4-step)
    if is_rocket and not reduced:
        tail = (x-ux*width*.45, y-uy*width*.45)
        d = min(width*.58, 36)
        line(im, [tail, (tail[0]-ux*d, tail[1]-uy*d)], "#f3974e", max(2, round(width*.13)))
        line(im, [tail, (tail[0]-ux*d*.65, tail[1]-uy*d*.65)], "#fff0a1", max(1, round(width*.06)))
    if boost:
        circle(im, (x, y), width*.68, None, "#ffd483", 2)
    put(im, rocket if is_rocket else shell, point, width, angle if is_rocket else (0 if reduced else -35), True)


def ammo_sheet():
    im = page("Đạn và vệt bay", "Lựu đạn xoay tròn. Tên lửa bám hướng vận tốc trên cùng quỹ đạo.", 1290)
    variants = [
        ("Thường", "1 viên • vệt xanh nhạt", [0], False, False),
        ("+ST", "1 viên • viền vàng ấm", [0], False, True),
        ("+1 phát", "2 lần nhả • cách 1,00 s", [-24, 24], False, False),
        ("+2 phát", "3 lần nhả • cách 1,00 s", [-48, 0, 48], False, False),
        ("×3", "3 hướng • −6° / 0° / +6°", [-29, 0, 29], False, False),
        ("Pow", "1 tên lửa • đuôi vàng", [0], True, False),
    ]
    for i, (title, caption, lanes, is_rocket, boost) in enumerate(variants):
        x = 32+i*230
        box(im, (x, 161, x+216, 475))
        label(im, (x+14, 176), title, 24, MINT if is_rocket else INK, True)
        label(im, (x+14, 212), caption, 15, MUTED)
        for j, lane in enumerate(lanes):
            p = (x+134+(j-1)*14, 304+lane)
            flight(im, p, 77 if is_rocket else (61 if len(lanes) == 1 else 35),
                   is_rocket, 28-lane/5 if title == "×3" else 25, False, boost)
        if is_rocket:
            arrow(im, (x+85, 372), (x+164, 337), GOLD)
        else:
            arc(im, x+130, 306, 92 if len(lanes) > 1 else 65, 270, 335, MINT)
            arrow(im, (x+183, 271), (x+188, 280))
        label(im, (x+14, 428), "Đầu theo hướng bay" if is_rocket else "Xoay khi bay", 16, MUTED)
    for proposed, x in [(False, 32), (True, 768)]:
        scene = map_art.resize((960, 540), RESAMPLE).crop((0, 80, 640, 440))
        d = ImageDraw.Draw(scene)
        d.rectangle((7, 7, 490, 32), fill=DARK)
        label(scene, (15, 11), "640 × 360   /   " + ("Pow cũ → tên lửa đề xuất" if proposed else "Thường, +ST, +1, +2 và ×3"), 14, bold=True)
        data = [(91, 150, 10, False, False, "Pow cũ"), (338, 150, 15, True, False, "Pow mới")] if proposed else [
            (75, 130, 11, False, False, "Thường"), (181, 130, 11, False, True, "+ST"),
            (285, 130, 10, False, False, "+1"), (393, 130, 8, False, False, "+2"),
            (515, 130, 8, False, False, "×3")]
        for xx, yy, w, using_rocket, using_boost, name in data:
            offsets = [(0, 0)]
            if name == "+1":
                offsets = [(-16, 13), (3, 0)]
            if name == "+2":
                offsets = [(-16, 15), (0, 0), (16, -15)]
            if name == "×3":
                offsets = [(0, 14), (0, 0), (0, -14)]
            for ox, oy in offsets:
                flight(scene, (xx+ox, yy+oy), w, using_rocket, 25-oy/3, False, using_boost)
            label(scene, (xx, yy+48), name + f" · {w} px", 13, INK, True, "mt", 2)
        put(im, scene, (x, 509))
    label(im, (34, 910), "Giảm chuyển động", 29, MINT, True)
    label(im, (34, 953), "Lựu đạn giữ góc sprite. Tên lửa vẫn đổi hướng theo vận tốc, dùng nét đuôi tĩnh ngắn.", 20, MUTED)
    for i, (title, _, lanes, is_rocket, boost) in enumerate(variants):
        x = 32+i*230
        box(im, (x, 1004, x+216, 1225))
        label(im, (x+14, 1021), title, 20, bold=True)
        for j, lane in enumerate(lanes):
            flight(im, (x+115+j*12, 1126+lane*.68), 68 if len(lanes) == 1 else 29,
                   is_rocket, 25, True, boost)
    save(im, "dan")


def cut_scene(im, center, x_origin, y_origin):
    d = ImageDraw.Draw(im)
    cx, cy = center
    r = 47
    for sx in range(floor((cx-r)/4)*4, floor((cx+r)/4)*4+4, 4):
        dy = sqrt(max(0, r*r-(sx+2-cx)**2))
        if dy:
            px, py = sx-x_origin, cy-y_origin
            bounds = (px, py, px+4, py+round(dy))
            im.paste(map_backdrop.crop((sx, cy, sx+4, cy+round(dy))), bounds)
            d.rectangle((px, bounds[3], px+3, bounds[3]+4), fill="#203d50")
            d.line((px, bounds[3], px+3, bounds[3]), fill="#b08763", width=2)


def blast(im, pt, stage, pow_fx=False):
    x, y = pt
    col = "#f5bd6e" if pow_fx else "#f4d58a"
    if stage == 0:
        circle(im, pt, 15, "#e38b45")
        if pow_fx:
            ImageDraw.Draw(im).polygon([(x, y-16), (x+13, y), (x, y+8), (x-13, y)], fill="#fff1aa")
        else:
            circle(im, pt, 9, "#fff1aa")
        for k in range(7):
            a = k*.86
            line(im, [(x+14*cos(a), y-3-11*abs(sin(a))), (x+27*cos(a), y-21*abs(sin(a)))], col, 2)
    elif stage == 1:
        arc(im, x, y, 19, 184, 354, col, 2)
        for i, (dx, dy) in enumerate([(-26,-12),(-17,-22),(-8,-17),(5,-27),(16,-16),(28,-10)]):
            px, py = x+dx, y+dy
            ImageDraw.Draw(im).polygon([(px, py-2), (px+4, py), (px+1, py+3), (px-3, py+1)],
                                        fill="#b58058" if i % 2 else col)
    elif stage == 2:
        layer = Image.new("RGBA", im.size)
        for dx, dy, r in [(-37,-4,9),(-21,-9,13),(-4,-14,14),(17,-11,13),(34,-5,9)]:
            circle(layer, (x+dx,y+dy), r, (224, 186, 141, 138), (255, 223, 163, 140))
        im.alpha_composite(layer)


def blast_sheet():
    im = page("Tác động trên Bến Mây", "Chớp → mảnh → bụi → hố · cùng điểm va chạm và thước đo ở cả hai hàng.", 950)
    names = ["Chớp • 0,00 s", "Mảnh • 0,06 s", "Bụi • 0,16 s", "Hố • 0,35 s"]
    for j in range(2):
        y = 166+j*346
        label(im, (34, y), "Lựu Đạn hiện tại" if not j else "Tên lửa Pow đề xuất", 25, MINT if j else INK, True)
        for i, title in enumerate(names):
            x = 32+i*350
            panel = map_art.crop((0, 442, 326, 638))
            cx, cy = 146, 549
            cut_scene(panel, (cx, cy), 0, 442)
            mannequin(panel, (220, 107), .92, "watch")
            blast(panel, (cx, 107), i, bool(j))
            if i == 0:
                put(panel, rocket if j else shell, (137, 89), 20 if j else 12, -53, True)
            if i == 3:
                circle(panel, (cx, 107), 82, None, MINT, 2)
                circle(panel, (cx, 107), 47, None, GOLD, 2)
                circle(panel, (cx, 107), 3, INK, DARK)
                line(panel, [(cx, 107), (cx-82, 107)], MINT, 1)
                line(panel, [(cx, 107), (cx+47, 107)], GOLD, 1)
                label(panel, (69, 87), "82", 16, MINT, True, stroke=2)
                label(panel, (172, 87), "47", 16, GOLD, True, stroke=2)
            put(im, panel, (x, y+52))
            label(im, (x, y+255), title, 22, bold=True)
    line(im, [(35, 869), (67, 869)], GOLD, 3)
    label(im, (76, 855), "Bán kính hố 47", 20)
    line(im, [(315, 869), (347, 869)], MINT, 3)
    label(im, (356, 855), "Bán kính sát thương 82", 20)
    label(im, (35, 895), "1 đơn vị trận = 1 px mỗi ô · nhân vật ở mép, chân còn trên phần sàn nguyên.", 19, MUTED)
    save(im, "no-ho")


def pow_sheet():
    im = page("Nhịp biến hình Pow", "Thần công chỉ xuất hiện trong nhịp Nộ. Mốc nhả và chạm theo sự kiện của trận.", 1180)
    frames = [
        ("Bật Nộ", "0,00–0,12 s", "back"),
        ("Cất Lựu Đạn", "0,12–0,22 s", "empty"),
        ("Thần công hiện", "0,22–0,38 s", "pow"),
        ("Vác vai giữ lực", "≥ 0 s • theo người chơi", "pow"),
        ("Nhả • giật vai", "0,00–0,12 s sau nhả", "release"),
        ("Tên lửa bay", "0,80 s minh họa • theo quỹ đạo", "fly"),
        ("Chạm • chớp", "0,00–0,06 s sau chạm", "hit"),
        ("Hố • bụi tan", "0,06–0,35 s sau chạm", "crater"),
        ("Trả Lựu Đạn", "0,35–0,50 s sau chạm", "back"),
    ]
    for i, (title, timing, pose) in enumerate(frames):
        x, y = 32+(i%3)*467, 161+(i//3)*329
        box(im, (x, y, x+440, y+305))
        label(im, (x+15, y+12), f"{i+1:02d}   {title}", 24, MINT if i in [3, 4, 5] else INK, True)
        label(im, (x+16, y+44), timing, 18, MUTED)
        panel = map_art.crop((0, 365, 408, 571))
        if pose in {"hit", "crater"}:
            cx, crop_top = 176, 402
            panel = map_art.crop((0, crop_top, 408, crop_top+206))
            cut_scene(panel, (cx, 549), 0, crop_top)
            blast(panel, (cx, 549-crop_top), 0 if pose == "hit" else 2, True)
            mannequin(panel, (250, 549-crop_top), 1.62, "watch")
            label(panel, (16, 14), "Máy quay theo điểm chạm", 14, stroke=2)
        elif pose == "release":
            for f, form in [((76, 183), "throw"), ((288, 183), "pow")]:
                mannequin(panel, f, 1.85, form, recoil=form=="pow")
            flight(panel, (145, 140), 19, reduced=True)
            mouth = weapon_point((288-3*1.85, 183+1.85), MOUTH, 1.85, REF_ANGLE)
            circle(panel, mouth, 5, "#ffcf76", "#f8954e", 2)
            flight(panel, (mouth[0]+19, mouth[1]-19), 24, True, 45)
            label(panel, (23, 26), "Ném thường / Pow cũ", 15, stroke=2)
            label(panel, (228, 26), "Pow đề xuất", 15, GOLD, True, stroke=2)
        else:
            f = (176, 183)
            mannequin(panel, f, 2.45, "pow" if pose == "fly" else pose, 24 if i == 2 else (12 if pose == "fly" else REF_ANGLE))
            if i == 0:
                arc(panel, *local(f, (4, -21), 2.45), 62, 210, 270, GOLD, 3)
            if i == 1:
                arrow(panel, (119, 111), (141, 157), MINT)
            if pose == "fly":
                flight(panel, (310, 48), 43, True, 31)
            if i == 3:
                arrow(panel, (270, 130), (320, 80), GOLD)
        put(im, panel, (x+16, y+83))
    save(im, "pow")


if __name__ == "__main__":
    CONCEPT.mkdir(exist_ok=True)
    weapon_sheet()
    ammo_sheet()
    blast_sheet()
    pow_sheet()
    print("Miệng nòng 45° (đv trận):", weapon_point((0, 0), MOUTH, 1, REF_ANGLE))
