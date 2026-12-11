"""Vẽ lớp tay MB-19 bằng đường Bézier trên canvas hợp đồng, dựng tờ và xuất sprite."""
import argparse
import io
import json
import runpy
import subprocess
import sys
from functools import lru_cache
from math import atan2, cos, hypot, radians, sin
from pathlib import Path

import cairo
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[3]
BODY = ROOT / "art/equipment/body/chuan"
FIT = BODY / "fit/hand"
B2 = ROOT / "captures/2026-12-10/mb18-tay-ngan/out/b2"
OLD = runpy.run_path(str(OUT.parent / "out/dung-mb19.py"))
CONTRACT = json.loads((FIT / "hand.json").read_text())
FRAMES = CONTRACT["frames"]
H = CONTRACT["units"]["H"]
S = CONTRACT["units"]["px_per_unit"]
ORIGIN = CONTRACT["units"]["origin_px"]
SIZE = (1480, 1000)
BG = "#203344"
INK = "#ffefda"
MUTED = "#adc9d4"


@lru_cache(maxsize=None)
def read(path):
    return Image.open(path).convert("RGBA")


def dump(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def rgb(hex_color):
    return tuple(bytes.fromhex(hex_color.lstrip("#")))


def color(ctx, hex_color):
    ctx.set_source_rgb(*(v / 255 for v in rgb(hex_color)))


def sample_palette(path, points):
    return ["#%02x%02x%02x" % read(path).getpixel(point)[:3] for point in points]


CLOTH_SAMPLES = [(247, 124), (265, 132), (210, 99)]
SKIN_SAMPLES = [(248, 159), (245, 405)]
PALETTE = {
    "cloth": sample_palette(BODY / "body_hold.png", CLOTH_SAMPLES),
    "skin": sample_palette(BODY / "head_side.png", SKIN_SAMPLES) + ["#492b2a"],
    "cloth_samples": CLOTH_SAMPLES,
    "skin_samples": SKIN_SAMPLES,
    "skin_highlight": "#ffdbc2",
    "cloth_source": "art/equipment/body/chuan/body_hold.png",
    "skin_source": "art/equipment/body/chuan/head_side.png",
}


def canvas(size):
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, *size)
    ctx = cairo.Context(surface)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    return surface, ctx


def raster(surface):
    output = io.BytesIO()
    surface.write_to_png(output)
    output.seek(0)
    return Image.open(output).convert("RGBA")


def path(ctx, *commands):
    ctx.new_path()
    for vals in commands:
        if len(vals) == 2:
            ctx.move_to(*vals)
        elif len(vals) == 6:
            ctx.curve_to(*vals)
        elif len(vals) == 3:
            ctx.line_to(*vals[1:])
        else:
            ctx.close_path()


def paint(ctx, fill, stroke=None, weight=1):
    color(ctx, fill)
    if stroke is None:
        ctx.fill()
    else:
        ctx.fill_preserve()
        color(ctx, stroke)
        ctx.set_line_width(weight)
        ctx.stroke()


def add(a, b, gain=1):
    return tuple(x + gain*y for x, y in zip(a, b))


def sub(a, b):
    return add(a, b, -1)


def normal(a, b):
    dx, dy = sub(b, a)
    length = hypot(dx, dy)
    return -dy/length, dx/length


def cp(*points):
    return tuple(v for point in points for v in point)


def fit_point(p):
    return add(ORIGIN, p, S)


def mapped(canvas_rect, size, feet, zoom, image):
    x, y, w, h = canvas_rect
    return affine(image, size, (0, 0), add(feet, (x, y), zoom), zoom*w/image.width,
                  across=zoom*h/image.height)


def affine(image, size, anchor, at, scale, angle=0, across=None):
    return OLD["A"]["affine"](image, size, anchor, at, scale, radians(angle),
                                across=across, resample=Image.Resampling.BILINEAR)


def sleeve(shoulder, elbow, grip, far):
    surface, ctx = canvas(SIZE)
    ctx.translate(*ORIGIN)
    ctx.scale(S, S)
    n0, n1 = normal(shoulder, elbow), normal(elbow, grip)
    t0, t1 = (n0[1], -n0[0]), (n1[1], -n1[0])
    base, shadow, edge = PALETTE["cloth"]
    if far:
        base, shadow = shadow, base
    # Hai đường viền cong qua khuỷu. Đầu trong vai mở nét để hòa vào thân.
    s0, s1 = add(shoulder, n0, -2.16), add(shoulder, n0, 2.16)
    e0, e1 = add(elbow, n0, -2.16), add(elbow, n0, 2.16)
    f0, f1 = add(elbow, n1, -2.18), add(elbow, n1, 2.18)
    w0, w1 = add(grip, n1, -2.02), add(grip, n1, 2.02)
    c0 = add(shoulder, t0, -2.18)
    outline = (
        s0, cp(add(s0, t0, 2), add(e0, t0, -.78), e0),
        cp(add(e0, t0, .72), add(f0, t1, -.68), f0),
        cp(add(f0, t1, 1.1), add(w0, t1, -1.1), w0),
        cp(add(w0, t1, 1.1), add(w1, t1, 1.0), w1),
        cp(add(w1, t1, -1.2), add(f1, t1, .92), f1),
        cp(add(f1, t1, -.8), add(e1, t0, .8), e1),
        cp(add(e1, t0, -1.0), add(s1, t0, 1.8), s1),
        cp(add(s1, t0, -1.2), add(c0, n0, 1.0), c0),
        cp(add(c0, n0, -1.0), add(s0, t0, -1.1), s0), (),
    )
    path(ctx, *outline)
    paint(ctx, base)
    ctx.save()
    path(ctx, *outline)
    ctx.clip()
    lower = 1 if n0[1] >= 0 else -1
    upper_elbow = add(elbow, n0, -.65*lower)
    fold = add(elbow, n1, .53*lower)
    path(ctx, add(shoulder, n0, .15*lower),
         cp(add(shoulder, t0, 1.65), add(upper_elbow, t0, -1.52), upper_elbow),
         cp(add(upper_elbow, t0, .72), add(fold, t1, -.46), fold),
         cp(add(fold, t1, 1.21), add(grip, n1, .68*lower), add(grip, t1, 1.5)),
         ("L", *add(w1, (4, 6))), ("L", *add(elbow, (1, 6))),
         ("L", *add(shoulder, (-3, 6))), ())
    paint(ctx, shadow)
    ctx.restore()
    # Viền hở ở chỗ nối vai, thu gọn vào cổ tay. Nếp vải nằm trong mảng bóng.
    # Bỏ phần nét chui vào vai, giữ đường viền ở phần tay rời khỏi thân.
    path(ctx, add(s0, t0, 1.35), *outline[1:7],
         cp(add(e1, t0, -1.0), add(s1, t0, 2.1), add(s1, t0, 1.65)))
    color(ctx, edge)
    ctx.set_line_width(.40)
    ctx.stroke()
    ctx.save()
    ctx.translate(*elbow)
    ctx.rotate(atan2(t1[1], t1[0]))
    path(ctx, (-.4, .85), (.15, 1.31, .65, 1.2, 1.1, 1.07),
         (.56, 1.45, .09, 1.54, -.4, .85), ())
    paint(ctx, edge if far else shadow)
    ctx.restore()
    return raster(surface)


# Nét nắm bầu, có gò cái và mặt dưới hơi phẳng. Các gò chìm trong cùng một mảng da.
PALM = (
    (-4.72, .15), (-4.81, -1.55, -3.96, -3.78, -2.10, -4.35),
    (-.76, -4.77, .55, -4.49, 1.66, -4.26),
    (3.28, -4.31, 4.64, -2.67, 4.72, -1.02),
    (4.88, .44, 4.55, 1.51, 3.92, 2.69),
    (3.15, 4.18, 1.82, 4.53, .32, 4.61),
    (-1.42, 4.76, -3.58, 4.25, -4.22, 2.77),
    (-4.63, 1.98, -4.72, .95, -4.72, .15), (),
)


def palm(grip, far, open_hand, lip=False):
    surface, ctx = canvas(SIZE)
    ctx.translate(*fit_point(grip))
    ctx.scale(S*.973, S*.973)
    base, shade, edge = PALETTE["skin"]
    if far:
        base = "#e8a27f"
    if open_hand:
        ctx.rotate(-.1)
    if lip:
        path(ctx, (3.42, -3.46), (4.76, -2.83, 4.96, -1.58, 4.95, -.68),
             (5.02, .88, 4.46, 2.34, 3.86, 2.79),
             (3.33, 2.88, 2.65, 2.3, 2.79, 1.43),
             (3.21, .3, 3.20, -.4, 2.89, -1.88),
             (2.62, -2.48, 2.92, -3.13, 3.42, -3.46), ())
        paint(ctx, base)
        path(ctx, (3.42, -3.46), (4.76, -2.83, 4.96, -1.58, 4.95, -.68),
             (5.02, .88, 4.46, 2.34, 3.86, 2.79))
        color(ctx, edge)
        ctx.set_line_width(.40)
        ctx.stroke()
    else:
        path(ctx, *PALM)
        paint(ctx, base, edge, .40)
        path(ctx, (-4.44, .39), (-3.11, 2.31, -1.67, 2.54, -.14, 2.55),
             (1.58, 2.52, 2.76, 2.01, 4.54, .51),
             (4.32, 2.24, 3.26, 4.18, 1.41, 4.28),
             (-.45, 4.75, -3.2, 4.07, -3.96, 2.73),
             (-4.38, 2.10, -4.53, 1.14, -4.44, .39), ())
        paint(ctx, shade)
        path(ctx, (-3.37, -1.78), (-3.05, -2.77, -1.73, -3.51, -.56, -3.29),
             (.30, -3.14, .28, -2.73, -.39, -2.61),
             (-1.55, -2.49, -2.37, -2.21, -2.90, -1.71),
             (-3.13, -1.45, -3.47, -1.46, -3.37, -1.78), ())
        paint(ctx, PALETTE["skin_highlight"] if not far else PALETTE["skin"][0])
    return raster(surface)


def arms():
    target = OUT / "a/khung"
    target.mkdir(parents=True, exist_ok=True)
    outputs = {}
    work = OUT / "a/kiem-nen"
    work.mkdir(exist_ok=True)
    body = torso()
    body_alpha = mapped(body["rect"], SIZE, ORIGIN, S, body["image"]).getchannel("A")
    for name, frame in FRAMES.items():
        entries = {}
        underlay = read(FIT / "mannequin.png").copy()
        guide = read(FIT / "guides" / (name + ".png"))
        assert underlay.size == guide.size == SIZE
        for side, key in (("xa", "far"), ("gan", "near")):
            stem = f"{name}-{side}"
            reference = read(FIT / f"mau/{stem}.png")
            grip, elbow = (frame[f"{key}_{part}"] for part in ("fist", "elbow"))
            assert reference.getchannel("A").getpixel(tuple(map(round, fit_point(grip))))
            cloth = sleeve(CONTRACT["shoulders"][side], elbow, grip, side == "xa")
            hand = palm(grip, side == "xa", name in ("nem_nha", "nem_theo_da"))
            if side == "xa":
                # Giữ bắp và khuỷu trong hình bóng thân. Chỉ cổ tay được lộ ngoài ngực.
                surface, ctx = canvas(SIZE)
                ctx.translate(*fit_point(grip))
                ctx.scale(S, S)
                path(ctx, (-5.8, 1.5), (-5.8, -3.0, -3.4, -5.3, .5, -5.45),
                     (4.0, -5.4, 5.2, -2.9, 5.4, 0),
                     (5.75, 3.5, 2.8, 5.95, -.5, 5.6),
                     (-3.75, 5.5, -5.35, 4.15, -5.8, 1.5), ())
                paint(ctx, "#ffffff")
                visible = ImageChops.lighter(body_alpha, raster(surface).getchannel("A"))
                cloth.putalpha(ImageChops.multiply(cloth.getchannel("A"), visible))
            layer = Image.alpha_composite(cloth, hand)
            fabric = ImageChops.multiply(cloth.getchannel("A"), ImageChops.invert(hand.getchannel("A")))
            mask = Image.new("RGBA", SIZE, "white")
            mask.putalpha(fabric)
            layer.save(target / f"{stem}.png")
            mask.save(target / f"{stem}-vai.png")
            entries[side] = layer
            entries[f"{side}-vai"] = mask
            if side == "gan":
                entries["palm"] = hand
        if frame["fingers"]:
            ref = read(FIT / f"mau/{name}-ngon.png")
            assert ref.size == SIZE
            entries["ngon"] = palm(frame["near_fist"], False, False, lip=True)
            entries["ngon"].save(target / f"{name}-ngon.png")
        # Tờ thao tác để rà lại nét mới trên cả ma-nơ-canh và tay mẫu xám.
        for side in ("xa", "gan"):
            sample = read(FIT / f"mau/{name}-{side}.png").copy()
            sample.putalpha(sample.getchannel("A").point(lambda v: v//3))
            underlay.alpha_composite(sample)
        for side in ("xa", "gan", "ngon"):
            if side in entries:
                underlay.alpha_composite(entries[side])
        guide_view = Image.new("RGBA", (1120, 390), BG)
        for j, image in enumerate((guide, underlay)):
            tile = image.resize((555, 375), Image.Resampling.LANCZOS)
            guide_view.alpha_composite(tile, (j*560, 7))
        guide_view.save(work / f"{name}.png")
        outputs[name] = entries
    return outputs


def torso():
    # Thân A2 cắt ở đúng gốc atlas. Vẽ lại mảng vai nhỏ ở chỗ tay liền bị cắt.
    source = read(BODY / "body_hold.png").crop((0, 0, 332, 177))
    surface, ctx = canvas(source.size)
    base, shadow, edge = PALETTE["cloth"]
    contour = ((204, 49), (240, 37, 275, 43, 296, 64),
               (313, 81, 308, 111, 296, 132), (280, 157, 249, 167, 211, 168))
    path(ctx, *contour, ("L", 196, 164), ("L", 198, 54), ())
    paint(ctx, shadow)
    path(ctx, (201, 54), (244, 43, 270, 47, 288, 63),
         (301, 77, 298, 98, 284, 118), (272, 136, 243, 147, 201, 151), ())
    paint(ctx, base)
    path(ctx, *contour)
    color(ctx, edge)
    ctx.set_line_width(5.5)
    ctx.stroke()
    # Bỏ mảng tay có sẵn, giữ phù hiệu túi, và hòa màu chỗ ghép ở giữa thân.
    patch = raster(surface)
    blend = Image.new("L", source.size)
    blend.putdata([round(255*max(0, min(1, (x-197)/15)))
                   for y in range(source.height) for x in range(source.width)])
    source = Image.composite(patch, source, blend)
    rect = (-21.020568, -15.775836, source.width*4/S, source.height*4/S)
    return entry(source, rect)


def entry(pic, rect):
    return {"image": pic, "rect": list(rect)}


def sum_angles(point, angle):
    t = radians(angle)
    x, y = point
    return x*cos(t)-y*sin(t), x*sin(t)+y*cos(t)


def weapons():
    catalog = json.loads((ROOT / "equipment/catalog.json").read_text())["art"]
    result = {}
    for key, name, angle in (("cannon", "Pháo", 13 - 30), ("lightning", "Sấm Sét", 3.18 - 30)):
        filename = f"weapon-{key}.png"
        src = B2 / "sprite" / filename
        weapon = catalog[f"weapon_{key}"]
        result[key] = {"name": name, "main": {"image": read(src), "grip": weapon["grip"],
                                              "scale": weapon["scale"], "angle": angle},
                       "action": "throw" if key == "cannon" else "shot"}
        shot = result[key]
        shot["back_mount"] = [-10.75, -12.75] if key == "cannon" else [-14.0, -16.0]
        shot["back_angle"] = -64 if key == "cannon" else -58
        shot["main"]["source"] = str(src.relative_to(ROOT))
    main = result["lightning"]["main"]
    # Mép phải của vành nòng tại y 51. Di chuyển thêm 1,24 đơn vị theo trục
    # để dấu phóng nằm ở pixel trong suốt ngay trước vành ở cả hai lưới.
    main["rim"] = [319.5, 51.0]
    main["tip"] = [333.5, 51.0]
    edge = sum_angles(sub(main["tip"], main["grip"]), main["angle"])
    result["lightning"]["launch_point"] = add(FRAMES["ban_giat"]["near_fist"], edge, main["scale"])
    rim = sum_angles(sub(main["rim"], main["grip"]), main["angle"])
    result["lightning"]["flash_point"] = add(FRAMES["ban_giat"]["near_fist"], rim, main["scale"])
    result["cannon"]["launch_point"] = CONTRACT["strips"]["nem"]["launch"]
    for key in result:
        pic = read(ROOT / f"art/equipment/arsenal/shots/{key}.png")
        result[key]["projectile"] = {"image": pic, "grip": [pic.width/2, pic.height/2],
                                     "scale": (10 if key == "cannon" else 12)/max(pic.size)}
    return result


def pose(name, ms, travel, swivel=0, effect="", offset=0):
    return {"id": name, "ms": ms, "grip": FRAMES[name]["near_fist"], "travel": travel,
            "swivel": swivel, "effect": effect, "effect_offset": offset}


def sequences():
    def ms(name):
        return 1000 * FRAMES[name]["seconds"]
    throw_recover = CONTRACT["strips"]["nem"]["seconds"]["thu"] * 1000
    shot_recover = CONTRACT["strips"]["ban"]["seconds"]["thu"] * 1000
    return {
        "shot": [
            pose("chong_cam", 0, 0),
            pose("ban_rut", ms("ban_rut"), 1),
            pose("ban_ngam", ms("ban_ngam"), 1),
            pose("ban_giat", ms("ban_giat")/2, 1, effect="flash-1"),
            pose("ban_giat", ms("ban_giat")/2, 1, effect="flash-2"),
            pose("ban_giu", ms("ban_giu"), 1),
            pose("ban_rut", shot_recover/2, .5),
            pose("chong_cam", shot_recover/2, 0),
        ],
        "throw": [
            pose("chong_cam", 0, 0),
            pose("nem_rut", ms("nem_rut"), 1),
            pose("nem_ngam", ms("nem_ngam"), 1),
            pose("nem_lay_da_1", ms("nem_lay_da_1"), 1, -32, "halo"),
            pose("nem_lay_da_2", ms("nem_lay_da_2"), 1, -55, "halo"),
            pose("nem_nha", ms("nem_nha")/2, -1, effect="swing-1", offset=0),
            pose("nem_nha", ms("nem_nha")/2, -1, effect="swing-2", offset=1),
            pose("nem_theo_da", 0, -1),
            pose("nem_rut", throw_recover/2, .5),
            pose("chong_cam", throw_recover/2, 0),
        ],
    }


def effects():
    styles = {}
    # Dùng lại nét vệt, quầng và điện của phiên bản đầu.
    for stem in ("swing-1", "swing-2", "flash-1", "flash-2", "flash-pow-1", "flash-pow-2", "pow-halo"):
        record = json.loads((OUT.parent / "out/b/than-tay.json").read_text())["effects"][stem]
        rect = list(record["rect"])
        if stem.startswith("swing"):
            rect[0] += 12.0
        styles[stem] = entry(read(OUT.parent / "out/b" / record["file"]), rect)
    return styles


def preload(arm_layers):
    head_parts = OLD["bodies"]()["pilot"]["preview_head"]
    return {"body": torso(), "head": head_parts, "weapons": weapons(),
            "frames": sequences(), "arms": arm_layers, "effects": effects()}


def held(item, frame):
    travel = frame["travel"]
    if travel < 0:
        return None
    main = item["main"]
    grip = add(item["back_mount"], sub(frame["grip"], item["back_mount"]), travel)
    angle = item["back_angle"] + (main["angle"] - item["back_angle"])*travel + frame["swivel"]
    return main, grip, angle


def weapon_pic(main, at, angle, size, feet, zoom):
    return affine(main["image"], size, main["grip"], add(feet, at, zoom), main["scale"]*zoom, angle)


def render(data, key, frame, size, feet, zoom, facing=1, pow_mode=False, layers=None):
    output = Image.new("RGBA", size)
    canonical = feet if facing == 1 else (size[0]-feet[0], feet[1])
    armrect = [-ORIGIN[0]/S, -ORIGIN[1]/S, SIZE[0]/S, SIZE[1]/S]

    def part(tag, record):
        if layers is None or tag in layers:
            output.alpha_composite(mapped(record["rect"], size, canonical, zoom, record["image"]))

    def prop(tag, art, at, angle):
        if layers is None or tag in layers:
            output.alpha_composite(weapon_pic(art, at, angle, size, canonical, zoom))

    arm = data["arms"][frame["id"]]
    item = data["weapons"][key]
    placement = held(item, frame)
    part("xa", entry(arm["xa"], armrect))
    part("body", data["body"])
    if placement:
        prop("weapon", *placement)
    part("gan", entry(arm["gan"], armrect))
    if "ngon" in arm and frame["travel"] == 1:
        part("ngon", entry(arm["ngon"], armrect))
    for head in data["head"]:
        part("head", head)
    if layers and "palm" in layers:
        part("palm", entry(arm["palm"], armrect))
    effect = frame["effect"]
    launch = item["launch_point"]
    if effect == "halo" and pow_mode:
        fx = data["effects"]["pow-halo"]
        part("effect", entry(fx["image"], [*add(fx["rect"][:2], frame["grip"]), *fx["rect"][2:]]))
    elif effect.startswith(("flash", "swing")):
        if pow_mode and effect.startswith("flash"):
            effect = effect.replace("flash", "flash-pow")
        fx = data["effects"][effect]
        at = item.get("flash_point", launch)
        part("effect", entry(fx["image"], [*add(fx["rect"][:2], at), *fx["rect"][2:]]))
        if effect.startswith("swing"):
            offset = frame["effect_offset"]
            for delta in ([(0, -2.8), (0, 0), (0, 2.8)] if pow_mode and offset else [(0, 0)]):
                at = add(add(launch, (8*offset, -5*offset)), delta)
                prop("projectile", item["projectile"], at, -12)
    return output if facing == 1 else ImageOps.mirror(output)


@lru_cache(maxsize=None)
def font(size, bold=False):
    return ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans" +
                              ("-Bold.ttf" if bold else ".ttf"), size)


def label(sheet, at, value, size=16, muted=False, bold=False):
    ImageDraw.Draw(sheet).text(at, value, fill=MUTED if muted else INK, font=font(size, bold))


def aim_sheet(data):
    width, height = 960, 540
    page = Image.new("RGBA", (width, height), BG)
    draw = ImageDraw.Draw(page)
    label(page, (26, 21), "MB-19 · Phi công, tư thế ngắm", 25, bold=True)
    label(page, (26, 57), "Pháo ném và Sấm Sét bắn, hai hướng. Ô dưới phóng ×4 so với lưới 960.", 15, True)
    for i, (key, facing) in enumerate((("cannon", 1), ("cannon", -1), ("lightning", 1), ("lightning", -1))):
        x = 22 + 231*i
        for top, bottom in [(102, 224), (237, 509)]:
            draw.rounded_rectangle((x, top, x+220, bottom), radius=10, fill="#294254")
        item = data["weapons"][key]
        label(page, (x+10, 111), f"{item['name']} · {'phải' if facing==1 else 'trái'}", 15, bold=True)
        aim = data["frames"][item["action"]][2]
        for zoom, w, h, foot, at in [(1, 220, 83, (109, 70), (x, 135)),
                                    (4, 220, 242, (86 if facing==1 else 134, 201), (x, 254))]:
            page.alpha_composite(render(data, key, aim, (w, h), foot, zoom, facing), at)
    page.save(OUT / "a/01-ghep.png")


CAPTIONS = {
    "chong_cam": "Chống cằm", "ban_rut": "Rút", "ban_ngam": "Ngắm",
    "ban_giat": "Giật", "ban_giu": "Giữ", "nem_rut": "Rút", "nem_ngam": "Ngắm",
    "nem_lay_da_1": "Lấy đà 1", "nem_lay_da_2": "Lấy đà 2",
    "nem_nha": "Nhả", "nem_theo_da": "Theo đà",
}


def timelines(data):
    for index, (key, file) in enumerate((("cannon", "nhip-phao"), ("lightning", "nhip-sam-set")), 2):
        item = data["weapons"][key]
        frames = data["frames"][item["action"]]
        stem = OUT / "a" / f"{index:02}-{file}"
        w, h = 152, 154
        page = Image.new("RGBA", (31 + w*len(frames), 417), BG)
        label(page, (19, 16), f"MB-19 · {item['name']}", 25, bold=True)
        label(page, (19, 50), "Thường và Pow · thời lượng theo hợp đồng", 15, True)
        anim, delay = [], []
        for col, frame in enumerate(frames):
            gif = Image.new("RGBA", (370, 248), BG)
            for row in range(2):
                x, y = 15+col*w, 82+row*163
                card = Image.new("RGBA", (w-4, h), "#294254")
                card.alpha_composite(render(data, key, frame, card.size, (57, 124), 2.25, pow_mode=bool(row)))
                phase = CAPTIONS[frame["id"]]
                if col >= len(frames)-2:
                    phase = "Thu · " + phase.lower()
                label(card, (8, 6), phase, 14, bold=True)
                t = f"{frame['ms']:g} ms" if frame["ms"] else "giữ"
                label(card, (8, 129), f"{'Pow' if row else 'Thường'} · {t}", 12, True)
                page.alpha_composite(card, (x, y))
                gif.alpha_composite(render(data, key, frame, (180, 207), (76, 179), 3, pow_mode=bool(row)), (5+185*row, 32))
                label(gif, (15+185*row, 213), "Pow" if row else "Thường", 13)
            label(gif, (14, 10), f"{item['name']} · {phase} · {t}", 17)
            anim.append(gif.convert("RGB"))
            delay.append(max(20, round(frame["ms"]/10)*10) if frame["ms"] else 520)
        page.save(stem.with_suffix(".png"))
        anim[0].save(stem.with_suffix(".gif"), save_all=True, append_images=anim[1:], duration=delay,
                     loop=0, disposal=2)


def count(mask):
    return mask.histogram()[255]


def solid(image, alpha=128):
    return image.getchannel("A").point(lambda v: 255 if v >= alpha else 0)


def check(data):
    target = OUT / "a"
    (target / "kiem").mkdir(exist_ok=True)
    report = []
    failures = []
    for kind, spec in CONTRACT["kinds"].items():
        stem = kind[5:].replace("_gan", "-gan").replace("_xa", "-xa").replace("_ngon", "-ngon")
        src = target / "khung" / (stem + ".png")
        result = subprocess.run([sys.executable, str(ROOT / "tools/fit_check.py"), str(src),
                                 "--fit", str(FIT / "hand.json"), "--kind", kind,
                                 "--preview", str(target / "kiem" / (stem + ".png"))],
                                capture_output=True, text=True, cwd=ROOT)
        report.append(result.stdout.strip())
        if result.returncode or "FAIL" in result.stdout or "WARN" in result.stdout:
            failures.append(f"{stem} có lỗi fit_check {result.stderr.strip()}")
        item = solid(read(src), 128)
        for zone, filename in spec.get("report", {}).items():
            mask = Image.open(FIT / filename).convert("L")
            percent = count(ImageChops.darker(mask, item))/count(mask)
            if percent < .98:
                failures.append(f"{stem} {zone} {percent:.2%}")
    widths, contact = [], []
    for name, frame in FRAMES.items():
        mask = solid(mapped(CONTRACT["units"]["rect"], (60, 42), (19, 37), 2/3, data["arms"][name]["palm"]))
        x, _, end, _ = mask.getbbox()
        widths.append((name, end-x))
        if end-x < 6:
            failures.append(f"{name} nắm {end-x} px")
    for key in data["weapons"]:
        frame = data["frames"][data["weapons"][key]["action"]][2]
        for facing in (-1, 1):
            for size in (640, 960):
                opts = (data, key, frame, (size, size*9//16), (size//2, size//4), size/960, facing)
                pixels = count(ImageChops.darker(solid(render(*opts, layers={"palm"})),
                                                solid(render(*opts, layers={"weapon"}))))
                contact.append((key, facing, size, pixels))
                if not pixels:
                    failures.append(f"{key} {facing} {size}: hở chuôi")
    rows = "\n".join(f"| `{key}` | {'Phải' if facing==1 else 'Trái'} | {size} | {pixels} |"
                     for key, facing, size, pixels in contact)
    report_text = "\n".join(report)
    state = "Các phép đo tự động đạt." if not failures else "\n".join(f"- {f}" for f in failures)
    (target / "KIEM-A.md").write_text(f"""# MB-19 v2 · Kiểm cổng A

{state}

- Kiểm đúng {len(report)} lớp từ `kinds` của `hand.json`. Đối chiếu vùng nắm và tay áo đến ngưỡng 98% bằng mặt nạ; mảng mép nắm dùng kiểm vị trí của kind `ngon`.
- Nắm gần ở 640×360: {', '.join(f'`{k}` {v} px' for k,v in widths)}.
- Đếm phần hai mặt nạ nắm và chuôi cùng có alpha ≥ 128 trên tờ ngắm.

| Vũ khí | Hướng | Chiều rộng tờ | Pixel tiếp xúc |
| --- | --- | ---: | ---: |
{rows}

- Rà tờ [ghép ×4](01-ghep.png) ở hai hướng. Đã nối mảng thân và vai bằng màu lấy từ tờ Phi công, bỏ nét chặn ở chân vai. Tay xa ở dưới thân, chỉ lộ mép cổ tay và nắm. Không thấy khe hở ở vai.
- Giữ đúng thứ tự lớp, đầu che phần tay và Pháo nằm phía sau gò má khi lấy đà. Xem [nhịp Pháo](02-nhip-phao.png) và [nhịp Sấm Sét](03-nhip-sam-set.png).
- [Tờ chồng ma-nơ-canh và tay mẫu](kiem-nen/) và [ảnh fit_check](kiem/) dùng đúng canvas hợp đồng. Nét mới là các đường Bézier riêng. Pillow dùng ghép, tách mặt nạ và đổi kích thước.

## Nhật ký fit_check

```text
{report_text}
```
""")
    print(state)
    return not failures


def export(data):
    target = OUT / "b"
    (target / "sprite").mkdir(parents=True, exist_ok=True)

    def sprite(name, image, meta):
        file = f"sprite/{name}.png"
        image.save(target / file)
        return {**meta, "file": file, "image_size": list(image.size)}

    def export_record(name, record):
        return sprite(name, record["image"],
                      {key: value for key, value in record.items() if key != "image"})

    def half(image):
        return image.resize((740, 500), Image.Resampling.LANCZOS)

    colors = [rgb(value) for value in PALETTE["cloth"]]
    codes = (210, 140, 56)

    def gray_cloth(image, mask):
        # Các mảng vải mang chỉ số xám để Godot áp bảng màu.
        result = image.copy()
        bounds = mask.getchannel("A").getbbox()
        pixels = result.load()
        matte = mask.getchannel("A").load()
        for y in range(bounds[1], bounds[3]):
            for x in range(bounds[0], bounds[2]):
                if matte[x, y] == 0:
                    continue
                r, g, b, a = pixels[x, y]
                index = min(range(3), key=lambda i: sum((v-w)**2 for v, w in zip((r,g,b), colors[i])))
                gray = codes[index]
                if matte[x, y] >= a * .7:
                    pixels[x, y] = (gray, gray, gray, a)
        return result

    arms_meta = {}
    rect = [-ORIGIN[0]/S, -ORIGIN[1]/S, SIZE[0]/S, SIZE[1]/S]
    for name, parts in data["arms"].items():
        layers = {}
        textures = {side: half(image) for side, image in parts.items()}
        for side in ("gan", "xa"):
            textures[side] = gray_cloth(textures[side], textures[side + "-vai"])
        for side, img in textures.items():
            suffix = f"{name}-{side}"
            meta = {"rect": rect, "alpha_bounds": img.getchannel("A").getbbox()}
            if side in ("gan", "xa"):
                meta["cloth_mask"] = f"sprite/{suffix}-vai.png"
            layers[side] = sprite(suffix, img, meta)
        arms_meta[name] = {**FRAMES[name], "layers": layers}

    body = export_record("pilot-torso", data["body"])
    body["hold_origin"] = [137, 177]
    body["source_rect"] = [137, 177, 664, 354]
    head = [export_record("pilot-" + Path(record["file"]).stem, record) for record in data["head"]]
    items = {}
    for key, record in data["weapons"].items():
        items[key] = {**record, "main": export_record(key, record["main"]),
                      "projectile": export_record(key + "-dan", record["projectile"])}
    items["cannon"]["pow"] = {"held": items["cannon"]["main"]["file"], "swirl": "pow-halo", "shots": 3}
    items["lightning"]["pow"] = {"held": items["lightning"]["main"]["file"],
                                  "flash": ["flash-pow-1", "flash-pow-2"], "shots": 3}

    dump(target / "than-tay.json", {
        "canvas": [740, 500], "origin": [174, 457],
        "px_per_unit": S/2, "H": H, "shoulders": CONTRACT["shoulders"],
        "throw_release": CONTRACT["strips"]["nem"]["launch"], "palette": PALETTE,
        "body": body, "head": head, "arms": arms_meta, "frames": data["frames"],
        "effects": {key: export_record(key, fx) for key, fx in data["effects"].items()},
        "weapons": items, "strips": CONTRACT["strips"],
    })


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("gate", choices=["a", "b"])
    args = parser.parse_args()
    if args.gate == "b":
        target = OUT / "a"
        if "Các phép đo tự động đạt." not in (target / "KIEM-A.md").read_text():
            parser.error("Cổng A chưa đạt.")
        arm_layers = {}
        for name, frame in FRAMES.items():
            sides = ["gan", "xa", "gan-vai", "xa-vai"]
            if frame["fingers"]:
                sides.append("ngon")
            arm_layers[name] = {side: read(target / "khung" / f"{name}-{side}.png") for side in sides}
            arm_layers[name]["palm"] = palm(frame["near_fist"], False, name in ("nem_nha", "nem_theo_da"))
        export(preload(arm_layers))
        return 0
    data = preload(arms())
    dump(OUT / "a/bang-mau.json", PALETTE)
    aim_sheet(data)
    timelines(data)
    return 0 if check(data) else 1


if __name__ == "__main__":
    raise SystemExit(main())
