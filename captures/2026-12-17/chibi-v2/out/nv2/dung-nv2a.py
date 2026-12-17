"""Dựng concept NV2a từ mốc SK1/T3r. Chạy bằng Python 3 và Pillow."""
import importlib.util
import json
import sys
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parent.parent
SK1 = json.loads((OUT.parent / "sk1/skeleton-tran.json").read_text())["T3r_body_reference"]
SOURCE = (OUT.parent / "sk1" / SK1["source"]).resolve()
T3R = json.loads(SOURCE.read_text())
GRID = T3R["khung_ve"]
SIZE = tuple(GRID["kich_thuoc"])
H, FLOOR = GRID["H_px"], GRID["san_y"]
SCALE = 2
BICUBIC = Image.Resampling.BICUBIC
LANCZOS = Image.Resampling.LANCZOS
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("t3r_guide", SOURCE.parent.parent / "dung-khung-tran.py")
guide_script = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guide_script)
NAMES = {"nam_cho": "Nằm chờ", "bo_a": "Bò A", "bo_b": "Bò B",
         "nam_cam": "Nằm cầm", "nua": "Nửa", "quy": "Quỳ"}
WITH_ARMS = tuple(NAMES)[:3]
SKIN = ("#F9BF9F", "#D98980", "#6B3A2E", "#FFDAC4")
SKIN_FAR = ("#D9957D", "#AB655F", "#6B3A2E", "#E9AA90")
SHIRT = ("#FFF1D6", "#DBC1A1", "#86664D", "#FFF9EB")
SHIRT_FAR = ("#D8BE9E", "#B99A81", "#74583E", "#E9D1B2")
SHORTS = ("#245B63", "#1C4752", "#163842", "#39737B")
SKIRT = ("#28777A", "#225D64", "#163842", "#418C8C")
SHOE = ("#286469", "#1A4C55", "#163842", "#4A8181")
SHOE_FAR = ("#224D54", "#173941", "#163842", "#3A666B")


def mix(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def frame(a, b):
    """Tọa độ dọc xương u và vuông góc v, đơn vị px."""
    width = math.dist(a, b)
    dx, dy = ((b[0] - a[0]) / width, (b[1] - a[1]) / width)
    return lambda u, v: (a[0] + dx * u - dy * v, a[1] + dy * u + dx * v)


class Brush:
    def __init__(self):
        self.image = Image.new("RGBA", tuple(n * SCALE for n in SIZE))
        self.draw = ImageDraw.Draw(self.image)

    def path(self, transform, commands, fill=None, ink=None, width=4):
        points = [commands[0]]
        for command in commands[1:]:
            if len(command) == 2:
                points.append(command)
                continue
            a, b, c = points[-1], command[:2], command[2:4]
            d = command[4:]
            for t in (i / 12 for i in range(1, 13)):
                points.append(mix(mix(mix(a, b, t), mix(b, c, t), t),
                                  mix(mix(b, c, t), mix(c, d, t), t), t))
        pixels = [tuple(round(x * SCALE) for x in transform(*p)) for p in points]
        if fill:
            self.draw.polygon(pixels, fill)
        if ink:
            self.draw.line(pixels + ([pixels[0]] if fill else []), ink, round(width * SCALE), joint="curve")

    def capsule(self, a, b, diam_a, diam_b, palette, edge=7):
        base, shadow, ink, light = palette
        f, length = frame(a, b), math.dist(a, b)
        r, s = diam_a / 2, diam_b / 2
        self.path(f, [(0, -r), (length, -s), (length+s*1.33, -s, length+s*1.33, s, length, s),
                      (0, r), (-r*1.33, r, -r*1.33, -r, 0, -r)], base, ink, edge)
        self.path(f, [(0, r-4), (length, s-4), (length+s*.65, s-4, length+s*.8, 1, length+s*.65, -2),
                      (length*.80, s*.41, length*.42, r*.17, 0, r*.43),
                      (-r*.55, r*.24, -r*.7, r*.28, -r*.65, r*.52),
                      (-r*.40, r*.85, -r*.19, r-4, 0, r-4)], shadow)
        if length > 22:
            self.path(f, [(length*.10, -r*.63),
                          (length*.29, -r*.76, length*.47, -s*.62, length*.66, -s*.59)],
                      ink=light, width=4)

    def matte(self):
        result = self.image.resize(SIZE, LANCZOS)
        result.paste((0, 0, 0, 0), (0, FLOOR+1, SIZE[0], SIZE[1]))
        return result


def leg(p, side, female, far):
    hip, knee, ankle, toe = (p[key+"_"+side] if key != "hong" else p[key]
                              for key in ("hong", "goi", "co_chan", "mui"))
    b = Brush()
    skin = SKIN_FAR if far else SKIN
    # Draw the shin first, so the continuous exposed knee joins inside its contour.
    b.capsule(knee, ankle, 51, 36, skin)
    b.capsule(hip, mix(hip, knee, .90), 61, 42, skin)
    # Leave the knee visible. The fitted liner extends below the pleated hem.
    short_end = mix(hip, knee, .82 if female else .83)
    dark = ("#214F58", "#183E48", "#163842", "#2C646B") if far else (SKIRT if female else SHORTS)
    f = frame(hip, knee)
    end = math.dist(hip, short_end)
    b.path(f, [(-15,-26), (3,-34, 21,-30, end,-24), (end+7,-14,end+8,12,end+1,25),
               (end*.68,28,2,32,-16,27), (-35,18,-35,-18,-15,-26)], dark[0], dark[2], 7)
    b.path(f, [(-9,16),(12,22,end*.52,22,end,14),(end-2,19,end-2,21,end-4,22),
               (end*.67,26,4,29,-13,24)], dark[1])
    b.path(f, [(end-8,-21), (end-4,-8,end-3,13,end-8,24)], ink=dark[3], width=3)
    shoe = Brush()
    shoe_f = frame(ankle, toe)
    length = math.dist(ankle, toe)
    # Orient the outsole toward the ground in all six T3r foot frames.
    def foot(u, v):
        return shoe_f(u, -v)
    shell = [(-11, -16), (-2,-25, 12,-25, 23,-18),
             (37,-8, length-31,-18, length-16,-14),
             (length+6,-13, length+7,16, length-13,21),
             (length-30,26, 13,30, -8,23), (-22,18,-24,-4,-11,-16)]
    color = SHOE_FAR if far else SHOE
    shoe.path(foot, shell, color[0], color[2], 7)
    shoe.path(foot, [(-17,10), (4,18, 22,17, 38,15),
                     (length-24,14,length-8,11,length+1,7),
                     (length+2,14,length-4,19,length-13,21),
                     (length-30,26,13,30,-8,23), (-14,21,-19,17,-17,10)],
              "#C9AD90" if far else "#EFDAB6", color[2], 4)
    shoe.path(foot, [(18,-17),(27,-10),(34,-6),(51,-10),(46,-15),(28,-16)], color[3])
    for u in (24, 35, 46):
        shoe.path(foot, [(u,-13), (u+4,-14,u+7,-10,u+8,-5)],
                  ink="#E6786F" if female else "#FFF1D6", width=4)
    b.image.alpha_composite(shoe.image)
    return b.image, shoe.matte()


def arm(p, side, female, far):
    shoulder, elbow, wrist, fist = (p[key+"_"+side] for key in ("vai", "khuyu", "co_tay", "nam"))
    b = Brush()
    skin = SKIN_FAR if far else SKIN
    shift = 2 if female else 0
    b.capsule(shoulder, elbow, 37-shift, 35-shift, skin)
    b.capsule(elbow, wrist, 35-shift, 32-shift, skin)
    f = frame(wrist, fist)
    w = math.dist(wrist, fist)
    r = 40-shift
    b.path(f, [(-6,-19), (4,-30,w-17,-r,w+8,-r),
               (w+30,-r,w+38,-17,w+37,0), (w+37,23,w+23,r,w+2,r-2),
               (w-16,r-3,w-26,30,w-30,22), (-9,22,-9,20,-6,18)],
           skin[0], skin[2], 7)
    b.path(f, [(w-23,20),(w+4,28,w+23,18,w+34,4),
               (w+30,26,w+16,34,w+2,34),(w-12,35,w-19,27,w-23,20)], skin[1])
    return b


def accent(female, far=False):
    if female:
        return "#B75D57" if far else "#E6786F"
    return "#216D6B" if far else "#278986"


def sleeve(p, side, female, far, detached):
    shoulder, elbow = (p[key+"_"+side] for key in ("vai", "khuyu"))
    f = frame(shoulder, elbow)
    b = Brush()
    cream, shadow, ink, light = SHIRT_FAR if far else SHIRT
    # Detached art ends at the sleeve opening, leaving MB-19's full arm available.
    end = 27 if detached else 36
    b.path(f, [(-15,-20), (-3,-29,12,-28,end,-21),
               (end+6,-11,end+6,11,end,22), (9,24,-4,26,-13,18),
               (-21,9,-22,-8,-15,-20)], cream, ink, 7)
    b.path(f, [(1,15),(15,14,22,5,end,5),(end+2,10,end+1,17,end-2,19),
               (14,23,5,23,1,15)], shadow)
    b.path(f, [(end-7,-22),(end+3,-21,end+6,-15,end+5,-2),
               (end+6,10,end+3,22,end,22),(end-7,22),
               (end-5,14,end-4,-10,end-7,-22)], accent(female, far), ink, 4)
    b.path(f, [(-7,-15),(1,-19,10,-19,16,-16)], ink=light, width=4)
    return b


def torso(p, female):
    hip, neck = p["hong"], p["co"]
    f = frame(hip, neck)
    n = math.dist(hip, neck)
    b = Brush()
    # Skin bridge extends through the neck pivot into the overlap with the head.
    neck_tip = mix(neck, p["goc_co"], 1.9)
    b.capsule(neck, neck_tip, 44, 41, SKIN)
    b.path(f, [(-25,-37), (-38,-25,-39,18,-26,36),
               (-16,48,6,47,22,46),(24,-41),(3,-46,-11,-44,-25,-37)],
           "#28777A" if female else "#245B63", "#163842", 7)
    if female:
        # The near hem follows the thigh, while the waist follows the torso.
        skirt = frame(hip, p["goi_g"])
        b.path(skirt, [(-22,-38),(-9,-46,0,-39,11,-35),
                       (18,-33,31,-30,43,-27),(52,-15,51,12,42,27),
                       (24,39,2,42,-18,36),(-28,20,-29,-20,-22,-38)],
               SKIRT[0], SKIRT[2], 7)
        for y in (-22, -2, 17):
            b.path(skirt, [(-17,y),(4,y-4,26,y+4,44,y+3),
                           (34,y+8,9,y+3,-17,y+3)], SKIRT[1])
            b.path(skirt, [(-9,y-3),(6,y-6,24,y,41,y)], ink=SKIRT[3], width=3)
    else:
        b.path(f, [(12,-45),(22,-44),(21,43),(10,46),(12,20,9,-22,12,-45)], "#784935", "#442D25", 5)
        b.path(f, [(9,22),(23,22),(23,38),(9,38)], "#DFAA43", "#744820", 4)
        b.path(f, [(14,27),(19,27),(19,33),(14,33)], "#573621")
    b.path(f, [(23,-44), (48,-52,84,-60,n-17,-52),
               (n+5,-52,n+24,-38,n+25,-16),
               (n+39,7,n+19,41,n-7,47),(91,59,56,48,23,45),
               (16,30,17,-28,23,-44)], SHIRT[0], SHIRT[2], 7)
    b.path(f, [(23,17),(43,31,73,37,90,25),(109,17,n+1,19,n+10,13),
               (n+9,26,n-4,38,n-14,40),(84,51,56,44,24,41),
               (22,33,22,25,23,17)], SHIRT[1])
    b.path(f, [(34,-34),(60,-47,80,-45,98,-43),(79,-34,60,-31,37,-30)], SHIRT[3])
    b.path(f, [(30,3),(52,5,65,12,74,17),(55,18,41,15,30,11)], SHIRT[1])
    b.path(f, [(n-5,-39),(n+6,-30,n+1,20,n-5,38),
               (n+5,36,n+19,9,n+17,-7),(n+16,-21,n+7,-35,n-5,-39)],
           accent(female), SHIRT[2], 4)
    return b


def badge(p, female):
    # Gold wings sewn on the side of the chest, oriented along the shirt.
    f = frame(p["hong"], p["co"])
    b = Brush()
    b.path(f, [(84,-21),(89,-33,98,-32,93,-18),(101,-8,100,2,88,-2),
               (87,-5,83,-9,83,-14),(80,-16,81,-20,84,-21)],
           "#DFAA43", "#785023", 4)
    b.path(f, [(89,-25),(88,-17),(94,-9)], ink="#FFE69B", width=3)
    return b


def threshold(image):
    return image.getchannel("A").point(lambda a: 255 if a >= 128 else 0)


def bottom_near(mask, point, dx=12, dy=55):
    x, y = map(round, point)
    bounds = mask.crop((x-dx, y, x+dx+1, y+dy)).getbbox()
    return None if not bounds else FLOOR - y - bounds[3] + 1


def guide_body(pose, points):
    mask = Image.new("RGBA", SIZE)
    d = ImageDraw.Draw(mask)
    fill = "#FFFFFF"

    def capsule(a, b, wa, wb):
        guide_script.capsule(d, a, b, wa, wb, fill)

    def named(a, b, bone):
        wa, wb = T3R["be_day"][bone]
        capsule(points[a], points[b], H*wa, H*wb)

    named("hong", "co", "than")
    named("co", "goc_co", "co")
    for side in ("g", "x"):
        hip, knee, ankle, toe, shoulder, elbow, wrist, fist = (
            points[k + "_" + side] if k != "hong" else points[k]
            for k in ("hong", "goi", "co_chan", "mui", "vai", "khuyu", "co_tay", "nam"))
        capsule(hip, knee, .22*H, .17*H)
        capsule(knee, ankle, .16*H, .12*H)
        capsule(ankle, mix(ankle, toe, .8), .16*H, .128*H)
        if pose in WITH_ARMS:
            capsule(shoulder, elbow, .14*H, .13*H)
            capsule(elbow, wrist, .13*H, .12*H)
            x, y = fist
            r = T3R["nam_tay"] * H / 2
            d.ellipse((x-r,y-r,x+r,y+r), fill=fill)
        else:
            capsule(shoulder, mix(shoulder, elbow, 27 / math.dist(shoulder, elbow)), .14*H, .13*H)
    return threshold(mask)


def mask_delta(actual, guide, radius):
    if not radius:
        return ImageChops.subtract(actual, guide).getbbox()
    grown = ImageOps.expand(guide, border=radius)
    for axis in (0, 1):
        covered = 0
        while covered < radius:
            step = min(covered*2+1, radius-covered)
            dx, dy = (step, 0) if axis == 0 else (0, step)
            grown = ImageChops.lighter(grown, ImageChops.lighter(
                ImageChops.offset(grown, dx, dy), ImageChops.offset(grown, -dx, -dy)))
            covered += step
    grown = grown.crop((radius, radius, grown.width-radius, grown.height-radius))
    return ImageChops.subtract(actual, grown).getbbox()


def extent(actual, guide):
    # The square-neighborhood distance allows an exact pixel audit with Pillow.
    low, high = 0, 64
    assert mask_delta(actual, guide, high) is None
    while low < high:
        mid = (low + high)//2
        if mask_delta(actual, guide, mid):
            low = mid+1
        else:
            high = mid
    return low


def measure_outline(mask, pose, sex):
    points = GRID["khop_px"][pose]
    ref = guide_body(pose, points)
    box = (420, 385, 1010, 704)
    actual, ref = mask.crop(box), ref.crop(box)
    # Exclude the artificial bridge that extends inside the head for motion.
    x, y = points["goc_co"]
    for layer in (actual, ref):
        ImageDraw.Draw(layer).ellipse((x-box[0]-25,y-box[1]-42,x-box[0]+25,y-box[1]),
                                      fill=0)
    cover = threshold(head_at(pose, sex)).crop(box)
    visible_actual = ImageChops.subtract(actual, cover)
    visible_ref = ImageChops.subtract(ref, cover)
    return (extent(actual, ref), extent(ref, actual),
            extent(visible_actual, visible_ref), extent(visible_ref, visible_actual))


def build(pose, sex):
    p = GRID["khop_px"][pose]
    female = sex == "nu"
    with_arms = pose in WITH_ARMS
    body = Brush()
    measurements = {}
    for side in ("x", "g"):
        limb, shoe = leg(p, side, female, side == "x")
        measurements["giày "+side] = FLOOR - shoe.getchannel("A").point(lambda a: 255 if a >= 128 else 0).getbbox()[3] + 1
        leg_brush = Brush()
        leg_brush.image = limb
        measurements["gối "+side] = bottom_near(threshold(leg_brush.matte()), p["goi_"+side])
        arm_brush = arm(p, side, female, side == "x") if with_arms else None
        if arm_brush:
            mask = threshold(arm_brush.matte())
            for label, anchor in (("khuỷu", "khuyu"), ("nắm", "nam")):
                measurements[label+" "+side] = bottom_near(mask, p[anchor+"_"+side])
        if side == "g":
            body.image.alpha_composite(limb)
            body.image.alpha_composite(torso(p, female).image)
            body.image.alpha_composite(badge(p, female).image)
        else:
            if arm_brush:
                body.image.alpha_composite(arm_brush.image)
            body.image.alpha_composite(limb)
        if side == "g" and arm_brush:
            body.image.alpha_composite(arm_brush.image)
        body.image.alpha_composite(sleeve(p, side, female, side == "x", not with_arms).image)
    return body.matte(), measurements


def head_at(pose, sex):
    p = GRID["khop_px"][pose]["goc_co"]
    head = Image.open(OUT.parent / "nv0b-v2" / f"dau-ngang-{sex}.png").convert("RGBA")
    scale = H / 732
    head = head.resize(tuple(round(x * scale) for x in head.size), LANCZOS)
    nx, ny = 700*scale, 1060*scale
    tilt = T3R["dang"][pose]["dau"]
    if tilt:
        head = head.rotate(-tilt, BICUBIC, center=(nx, ny))
    layer = Image.new("RGBA", SIZE)
    layer.alpha_composite(head, (round(p[0]-nx), round(p[1]-ny)))
    return layer


def font(size, bold=False):
    weight = "-Bold" if bold else ""
    return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{weight}.ttf", size)


def panel(image, width, bg):
    w = 640
    crop = image.crop((390, 126, 1030, 720))
    crop = crop.resize((width, round(crop.height * width / w)), LANCZOS)
    sheet = Image.new("RGBA", crop.size, bg)
    sheet.alpha_composite(crop)
    return sheet


def labels(sheet, title, sub):
    draw = ImageDraw.Draw(sheet)
    draw.text((24, 13), title, font=font(26, True), fill="#FFF1D6")
    draw.text((24, 49), sub, font=font(15), fill="#BBCAD3")


def sheets(bodies, composites):
    for overlay in (False, True):
        sheet = Image.new("RGBA", (1480, 1072), "#171D29")
        labels(sheet, "NV2a · Đồ nền trên T3r" if not overlay else "NV2a · Chồng khung T3r",
               "Nam trên · Nữ dưới · Sáu dáng quay phải" if not overlay else
               "Guide trên thân ở 50% · Lam: chi xa · Cam: chi gần · Lục: sàn · Đỏ: trần hitbox")
        draw = ImageDraw.Draw(sheet)
        for i, (pose, name) in enumerate(NAMES.items()):
            guide = Image.open(SOURCE.parent / f"khung-tran-{pose}-guide.png").convert("RGBA")
            for j, sex in enumerate(("nam","nu")):
                x, y = 20+(i%3)*485, 85+(i//3)*491+j*228
                draw.rounded_rectangle((x, y, x+468, y+221), 13, fill="#272F3F")
                if overlay:
                    base = Image.new("RGBA", SIZE, "#272F3F")
                    base.alpha_composite(bodies[pose,sex])
                    art = Image.blend(base, guide, .5)
                else:
                    art = composites[pose,sex]
                sheet.alpha_composite(panel(art, 215, "#272F3F"), (x+128, y+21))
                draw.text((x+12, y+7), f"{name} · {'Nam' if sex == 'nam' else 'Nữ'}",
                          font=font(17, True), fill="#FFF1D6")
        sheet.convert("RGB").save(OUT / ("chong-khung.png" if overlay else "tong-quan.png"))

    sheet = Image.new("RGBA", (1120, 552), "#171D29")
    labels(sheet, "NV2a · Cỡ chơi 1×", "H sọ–cằm 33 px ở 960×540 · 22 px ở 640×360 · nền phẳng sáng và tối")
    draw = ImageDraw.Draw(sheet)
    for i, name in enumerate(NAMES.values()):
        draw.text((205+i*147, 82), name, font=font(15, True), fill="#FFF1D6", anchor="mm")
    for row, (head_px, bg, fg) in enumerate(((33, "#283748", "#C9D9CB"), (33, "#DCE9D1", "#587859"),
                                            (22, "#283748", "#C9D9CB"), (22, "#DCE9D1", "#587859"))):
        y = 104+row*107
        draw.rounded_rectangle((20,y,1100,y+95), 10, fill=bg)
        draw.text((34,y+27), "960×540" if head_px == 33 else "640×360", font=font(16,True), fill=fg)
        draw.text((34,y+52), "Nam / Nữ", font=font(13), fill=fg)
        draw.line((139,y+76,1086,y+76), fill=fg, width=1)
        for i, pose in enumerate(NAMES):
            for j, sex in enumerate(("nam","nu")):
                art = composites[pose,sex]
                area = art.getbbox()
                art = art.crop((area[0], area[1], area[2], FLOOR+1))
                art = art.resize(tuple(round(n*head_px/H) for n in art.size), LANCZOS)
                sheet.alpha_composite(art, (176+i*147+j*59-art.width//2, y+77-art.height))
    sheet.convert("RGB").save(OUT / "co-choi.png")


def main():
    assert SK1["pose_angles_deg"] == T3R["dang"], "SK1 và khung T3r khác góc"
    assert SK1["lengths_H"] == T3R["xuong"], "SK1 và khung T3r khác chiều dài"
    bodies, composites, report = {}, {}, {}
    for pose in NAMES:
        for sex in ("nam","nu"):
            body, ground = build(pose, sex)
            assert body.size == SIZE and body.mode == "RGBA"
            mask = body.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
            bounds = mask.getbbox()
            assert bounds[3] <= FLOOR+1
            body.save(OUT / f"than-{pose}-{sex}.png")
            composite = Image.alpha_composite(body, head_at(pose, sex))
            if pose == "nam_cho":
                # Fists and forearms rest in front of the lower face.
                for side in ("x","g"):
                    front = arm(GRID["khop_px"][pose], side, sex=="nu", side=="x").matte()
                    # Keep only the fist and the forearm portion in the overlap.
                    layer = Image.new("RGBA", SIZE)
                    layer.paste(front.crop((800, 510, 935, 610)), (800, 510))
                    composite.alpha_composite(layer)
            composite.save(OUT / f"ghep-{pose}-{sex}.png")
            bodies[pose,sex] = body
            composites[pose,sex] = composite
            outer, inner, visible_outer, visible_inner = measure_outline(mask, pose, sex)
            report[f"{pose}-{sex}"] = {
                "bounds_px": bounds, "floor_gap_px": FLOOR-bounds[3]+1,
                "contacts_px": ground, "ceiling_over_px": max(0, round(FLOOR - 42/33*H - bounds[1])),
                "outline_over_px": outer, "outline_under_px": inner,
                "visible_outline_over_px": visible_outer, "visible_outline_under_px": visible_inner}

    sheets(bodies, composites)
    (OUT / "so-do-kiem.json").write_text(json.dumps(report, ensure_ascii=False, indent=2)+"\n")


if __name__ == "__main__":
    main()
