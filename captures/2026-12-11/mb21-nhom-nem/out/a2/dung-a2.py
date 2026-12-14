"""Vẽ concept MB-21 A2. Thêm --export khi A2 đã qua kiểm để xuất sprite B2."""
import copy
import json
import math
import runpy
import subprocess
import sys
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

A = Path(__file__).resolve().parent
OUT = A.parent
ROOT = OUT.parents[3]
B = OUT / "b2"
BODY = ROOT / "art/equipment/body/chuan"
LIVE = BODY / "hand"
FIT = BODY / "fit/hand"
ARSENAL = ROOT / "art/equipment/arsenal"
CONTRACT = json.loads((FIT / "hand.json").read_text())
GAME = json.loads((LIVE / "hand_layer.json").read_text())
CATALOG = json.loads((ROOT / "equipment/catalog.json").read_text())
HAND = next(item["hold"]["hand"] for item in CATALOG["slots"]["weapon"]
            if item["item_id"] == "weapon_brick")
S = CONTRACT["units"]["px_per_unit"]
ORIGIN = (1304, 2480)
SIZE = (2864, 2612)
RECT = (-ORIGIN[0]/S, -ORIGIN[1]/S, SIZE[0]/S, SIZE[1]/S)
# Mốc đầu gối dưới nếp đầu tiên của quần, ngay trước dải cổ ủng.
# Tọa độ ảnh torso.png nguyên bản, tâm pixel theo đơn vị battle.
KNEE_PX = (119, 168.7)
TOE_PX = (12, 168.7)
KNEE, TOE = (
    tuple(GAME["torso_rect"][axis] + coordinate / (S/4)
          for axis, coordinate in enumerate(pixel))
    for pixel in (KNEE_PX, TOE_PX)
)
LAUNCH = (23.5, -16.65)
OLD_NECK = (4, -14.58)
POSES = {
    "nam": {"neck": OLD_NECK, "gan": (3.5, -5.75), "xa": (2, -6.6),
            "back": (-9.75, -13.875), "back_angle": -math.degrees(.25), "head_angle": 0},
    "nua": {"neck": (4.35, -17.83), "gan": (5.0, -13.35), "xa": (4.45, -14.8),
            "back": (-10.1, -15.9), "back_angle": -39, "head_angle": -0.75},
    "nhom": {"neck": (KNEE[0] + (KNEE[1]+21.08)/math.tan(math.radians(59.8)), -21.08),
             "gan": (9.05, -17.1), "xa": (7.2, -18.05),
             "back": (-10.4, -18.2), "back_angle": -60, "head_angle": -1.5},
}
for pose_id in ("nua", "nhom"):
    POSES[pose_id]["knee_axis"] = (KNEE, POSES[pose_id]["neck"])

NEW = {
    "nem_ngam_nua": ("nua", (16, -11.15), (12.4, -11), "down", True, 5),
    "nem_lay_da_1_nhom": ("nhom", (18.0, -14.25), (13.15, -14.9), "forward", True, -22),
    "nem_lay_da_2_nhom": ("nhom", (20.1, -16.65), (14.8, -15.25), "forward", True, -42),
    "nem_nha_nhom": ("nhom", (22.1, -15.7), (15.55, -15), "down", False, 0),
    "nem_theo_da_nhom": ("nhom", (18.7, -13.9), (13.95, -14.1), "down", False, 0),
}
BASE_IDS = {"nem_ngam": "nem_ngam_nua", "nem_lay_da_1": "nem_lay_da_1_nhom",
            "nem_lay_da_2": "nem_lay_da_2_nhom", "nem_nha": "nem_nha_nhom",
            "nem_theo_da": "nem_theo_da_nhom"}
OLD_ART = runpy.run_path(str(A / "net-tay.py"))
FIT_BUILDER = runpy.run_path(str(ROOT / "tools/build_hand_fit.py"))


def point(p):
    return tuple(round(o + c*S) for o, c in zip(ORIGIN, p))


def save_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


@lru_cache(maxsize=None)
def read(path):
    return Image.open(path).convert("RGBA")


def mapped(image, rect, size=SIZE, feet=ORIGIN, zoom=S):
    return OLD_ART["mapped"](rect, size, feet, zoom, image)


def xform(image, anchor, at, scale, angle=0, size=SIZE, feet=ORIGIN, zoom=S):
    return OLD_ART["affine"](image, size, anchor, OLD_ART["add"](feet, at, zoom), zoom*scale, angle)


def blank():
    return Image.new("RGBA", SIZE)


def layer(name):
    return read(A / name)


def thorax(name, resting):
    # Continuous hand-drawn contours from the ground contact to the collar.
    # The taper matches the old trouser contour only at the boundary of the pinned calf.
    surface, ctx = OLD_ART["canvas"](SIZE)
    ctx.translate(*ORIGIN)
    ctx.scale(S, S)
    path, paint = OLD_ART["path"], OLD_ART["paint"]
    if name == "nua":
        silhouette = (
            (-11.0, -7.8), (-9.2, -7.8, -7.3, -9.25, -5.65, -10.8),
            (-2.6, -13.9, 1.15, -18.8, 4.1, -19.66),
            (6.55, -20.35, 9.28, -18.55, 9.92, -16.35),
            (11.05, -12.15, 7.6, -8.0, 4.15, -5.3),
            (0.6, -2.9, -3.05, -.83, -6.1, -.31), (-8.4, .13, -9.7, .06, -11, .07), ())
        highlight = (
            (-11, -7.8), (-7.5, -7.75, -6.0, -11.5, -2.45, -14.3),
            (0.65, -17.1, 3.7, -19.0, 6.9, -18.9), (9.25, -17.45, 8.5, -13.2, 6.45, -10.35),
            (4.2, -7.45, .45, -4.7, -3.45, -3.55), (-6.2, -2.7, -8.5, -2.7, -11, -2.6), ())
        pocket = (-3.25, -6.4, -32)
    else:
        silhouette = (
            (-11.0, -7.8), (-9.2, -7.9, -8.3, -10.7, -7.3, -12.5),
            (-5.05, -16.7, -2.9, -20.8, .8, -22.55),
            (2.55, -23.4, 5.35, -22.2, 7.25, -21.2),
            (9.4, -20.35, 11.05, -19.1, 11.45, -16.9),
            (11.85, -14.2, 9.65, -12.0, 7.55, -9.75),
            (4.1, -5.8, .6, -4.7, -2.1, -2.5),
            (-5.0, -.16, -8.4, .09, -11, .07), ())
        highlight = (
            (-11, -7.8), (-8.4, -7.8, -8.2, -13.7, -4.4, -17.6),
            (-1.8, -21.1, .9, -22.85, 4.1, -22.35),
            (7.55, -21.85, 9.1, -19.0, 8.7, -16.8),
            (8.04, -12.05, 3.35, -9.85, -.55, -7.1),
            (-3.9, -4.7, -6.45, -2.05, -11, -2.6), ())
        pocket = (-4.2, -9.15, -52)
    path(ctx, *silhouette)
    paint(ctx, "#07627b")
    ctx.save()
    path(ctx, *silhouette)
    ctx.clip()
    path(ctx, *highlight)
    paint(ctx, "#1b798f")
    ctx.restore()
    path(ctx, *silhouette[:-1])
    OLD_ART["color"](ctx, "#021f3c")
    ctx.set_line_width(.49)
    ctx.stroke()
    # Embroidered pocket and brass button in the tilted fabric plane.
    x, y, rotation = pocket
    ctx.translate(x, y)
    ctx.rotate(math.radians(rotation))
    path(ctx, (-2.35, -1.65), (-2.35, -2.25, -2.05, -2.45, -1.5, -2.45),
         ("L", 1.62, -2.45), (2.14, -2.45, 2.42, -2.14, 2.42, -1.62),
         ("L", 2.42, 1.38), (2.42, 1.96, 2.11, 2.2, 1.6, 2.2),
         ("L", -1.57, 2.2), (-2.18, 2.2, -2.37, 1.92, -2.37, 1.43), ())
    paint(ctx, "#22829a", "#021f3c", .48)
    ctx.arc(.35, .05, .77, 0, math.tau)
    paint(ctx, "#efad2b", "#123249", .27)
    ctx.arc(.12, -.19, .32, 0, math.tau)
    paint(ctx, "#ffdd61")

    art = OLD_ART["raster"](surface)
    left, right = point(KNEE)[0], point((KNEE[0]+1.25, 0))[0]
    ramp = Image.new("L", (SIZE[0], 1))
    ramp.putdata([round(255 * smooth((x-left)/(right-left))) for x in range(SIZE[0])])
    result = Image.composite(art, resting, ramp.resize(SIZE))
    result.save(A / f"than/pilot-{name}.png")
    # Cloth colors only. Brass, boot bands and skin are kept when tinting the fabric.
    mask = Image.new("L", SIZE)
    bbox = result.getbbox()
    sub = result.crop(bbox)
    mask_part = Image.new("L", sub.size)
    mask_part.putdata([a if b > r*1.25 and g >= r else 0 for r, g, b, a in sub.getdata()])
    mask.paste(mask_part, bbox[:2])
    mask.save(A / f"than/pilot-{name}-vai.png")
    return result


def smooth(value):
    t = min(1, max(0, value))
    return t*t*(3-2*t)


HEAD_SCALE = (448-115)*.29/(1060-366)*1.35*.24
HEAD_SEAT = (3.52, (-60.75 + 2 + 40*60.75/248)*.24)


def head(pose, size=SIZE, feet=ORIGIN, zoom=S):
    delta = OLD_ART["sub"](pose["neck"], OLD_NECK)
    at = OLD_ART["add"](HEAD_SEAT, delta)
    image = Image.new("RGBA", size)
    for filename in ("head_side.png", "hair_side_under_hat.png", "hat_side.png"):
        image.alpha_composite(xform(read(BODY / filename), (241.5, 409), at, HEAD_SCALE*2,
                                    pose["head_angle"], size, feet, zoom))
    return image


def mark(draw, center, tint, radius=5):
    x, y = center
    draw.line((x-radius, y, x+radius, y), fill=tint, width=2)
    draw.line((x, y-radius, x, y+radius), fill=tint, width=2)


def man(name, torso):
    pose = POSES[name]
    face = head(pose)
    grey = ImageOps.grayscale(torso).convert("RGBA")
    grey.putalpha(torso.getchannel("A"))
    grey.alpha_composite(face)
    grey.save(A / f"man/{name}.png")
    regions = Image.new("RGBA", SIZE)
    head_area = face.getchannel("A").point(lambda v: v*110//255)
    regions.paste((118, 163, 235, 255), (0, 0, *SIZE), head_area)
    draw = ImageDraw.Draw(regions)
    draw.line([point(p) for p in pose["knee_axis"]], fill="#ffd886", width=7)
    draw.line([point((-22, 0)), point((32, 0))], fill="#c18060", width=5)
    for key, c in (("neck", "#fdffff"), ("gan", "#8de4e0"), ("xa", "#67b4ff"), ("back", "#ffcb73")):
        mark(draw, point(pose[key]), c, 22)
    mark(draw, point(KNEE), "#e79fce", 22)
    mark(draw, point(TOE), "#e79fce", 18)
    regions.save(A / f"man/{name}-vung.png")
    # Rigid illustration guide used only as an overlay for comparison.
    base = read(FIT / "mannequin.png")
    old_origin = CONTRACT["units"]["origin_px"]
    guide = xform(base, OLD_ART["add"](old_origin, KNEE, S), KNEE, 1/S,
                  -(knee_angle(pose) - knee_angle({"knee_axis": (KNEE, OLD_NECK)})))
    pinned = mapped(read(LIVE / "pilot/torso.png"), GAME["torso_rect"])
    guide.paste(pinned.crop((0, 0, point(KNEE)[0], SIZE[1])), (0, 0))
    guide.save(A / f"man/{name}-dan.png")
    return grey


def knee_angle(pose):
    start, end = pose["knee_axis"]
    return math.degrees(math.atan2(start[1]-end[1], end[0]-start[0]))


def arms(spec):
    # Reuse the MB-19 painted Bézier strokes and independent joint bands on the larger canvas.
    for function in (OLD_ART["sleeve"], FIT_BUILDER["kinds_for"]):
        function.__globals__.update(SIZE=SIZE, ORIGIN=ORIGIN)
    definitions = {}
    for name, (pose_id, near, far, bend, fingers, swivel) in NEW.items():
        pose = POSES[pose_id]
        FIT_BUILDER["kinds_for"].__globals__.update(NEAR_SHOULDER=pose["gan"], FAR_SHOULDER=pose["xa"])
        kinds, zones = FIT_BUILDER["kinds_for"](name, (near, far, bend, fingers, "", 0))
        for filename, mask in zones.items():
            mask.save(A / filename)
        for kind, entry in kinds.items():
            entry["canvas"] = pose_id
            spec["kinds"][kind] = entry

        layer_rects = {}
        elbows = {}
        for side, grip in (("xa", far), ("gan", near)):
            shoulder = pose[side]
            elbow = FIT_BUILDER["elbow"](shoulder, grip, bend)
            elbows[side] = elbow
            cloth = OLD_ART["sleeve"](shoulder, elbow, grip, side == "xa")
            palm = OLD_ART["palm"](grip, side == "xa", not fingers)
            arm = Image.alpha_composite(cloth, palm)
            fabric = ImageChops.multiply(cloth.getchannel("A"), ImageChops.invert(palm.getchannel("A")))
            stem = f"{name}-{side}"
            arm.save(A / f"khung/{stem}.png")
            fabric.save(A / f"khung/{stem}-vai.png")
            layer_rects[side] = stem
        if fingers:
            stem = f"{name}-ngon"
            OLD_ART["palm"](near, False, False, lip=True).save(A / f"khung/{stem}.png")
            layer_rects["ngon"] = stem
        definitions[name] = {"body": pose_id, "near_fist": near, "far_fist": far, "fingers": fingers,
                             "near_elbow": elbows["gan"], "far_elbow": elbows["xa"],
                             "elbow_side": bend, "swivel": swivel, "layers": layer_rects}
    return definitions


def timing(frames):
    sections = {"rut": [], "tha": []}
    for index, runtime in enumerate(GAME["strips"]["throw"]):
        old_id = runtime["id"]
        name = BASE_IDS.get(old_id, old_id)
        if index == 8:
            # The original 125 ms of return is shared between half-rise and draw.
            sections["tha"].append({**runtime, "id": "nem_ngam_nua", "body": "nua",
                                     "grip": frames["nem_ngam_nua"]["near_fist"], "ms": 60.0,
                                     "travel": -1, "held_return": False})
            runtime = {**runtime, "ms": 65.0}
        definition = frames.get(name, {})
        entry = {**runtime, "id": name, "source": old_id, "body": definition.get("body", "nam"),
                 "grip": definition.get("near_fist", runtime["grip"]),
                 "swivel": definition.get("swivel", runtime["swivel"])}
        sections["rut" if index < 5 else "tha"].append(entry)
    sections["tha"][2]["ms"] = 50.0  # Giữ theo đà tới hết pha nhả 0,13 s của BattleAvatar.
    assert sum(row["ms"] for row in sections["rut"]) == 280
    assert sum(row["ms"] for row in sections["tha"]) == 380
    return {"fps": 50, "idle_ms": 300, "charge_ms": 640, "strike_ms": 130,
            "return_ms": 250, "fire_delay_ms": 0, "sections": sections}


@lru_cache(maxsize=128)
def part_image(filename, rect, size, feet, zoom):
    return mapped(read(filename), rect, size, feet, zoom)


def layer_image(filename, size, feet, zoom):
    pic = layer(filename)
    bbox = pic.getbbox()
    rect = ((bbox[0]-ORIGIN[0])/S, (bbox[1]-ORIGIN[1])/S, (bbox[2]-bbox[0])/S, (bbox[3]-bbox[1])/S)
    return mapped(pic.crop(bbox), rect, size, feet, zoom)


def back(pose, size, feet, zoom):
    return xform(read(ARSENAL / "brick.png"), (88.5, 118.8), pose["back"], .11,
                 pose["back_angle"], size, feet, zoom)


def held(entry, pow_mode, size, feet, zoom, travel):
    item = HAND["held_pow" if pow_mode else "held"]
    at = OLD_ART["add"](HAND["back_mount"], OLD_ART["sub"](entry["grip"], HAND["back_mount"]), travel)
    angle = HAND["angle"]*travel + entry["swivel"]
    return xform(read(ROOT / item["texture"].removeprefix("res://")), item["grip"], at, item["scale"],
                 angle, size, feet, zoom)


def render(entry, size, feet, zoom, facing, pow_mode, frames, travel=None, v1=False):
    output = Image.new("RGBA", size)
    feet = feet if facing == 1 else (size[0]-feet[0], feet[1])
    pose = (V1_SPEC["poses"] if v1 else POSES)[entry["body"]]
    name = entry["id"]
    if not pow_mode or name == "chong_cam":
        output.alpha_composite(back(pose, size, feet, zoom))

    def arm(side):
        if name in frames:
            if side not in frames[name]["layers"]:
                return None
            stem = f"khung/{name}-{side}.png"
            return v1_layer(stem, size, feet, zoom) if v1 else layer_image(stem, size, feet, zoom)
        rect = GAME["frames"][name]["layers"].get(side)
        return part_image(LIVE / f"pilot/{name}-{side}.png", tuple(rect), size, feet, zoom) if rect else None

    output.alpha_composite(arm("xa"))
    if entry["body"] == "nam":
        output.alpha_composite(part_image(LIVE / "pilot/torso.png", tuple(GAME["torso_rect"]), size, feet, zoom))
    else:
        stem = f"than/pilot-{entry['body']}.png"
        output.alpha_composite((v1_layer if v1 else layer_image)(stem, size, feet, zoom))
    travel = entry["travel"] if travel is None else travel
    if name != "chong_cam" and travel >= 0 and entry.get("show_held", True):
        if pow_mode and entry["body"] != "nam":
            halo = GAME["effects"]["pow-halo"]
            rect = (*OLD_ART["add"](halo[:2], entry["grip"]), *halo[2:])
            output.alpha_composite(part_image(LIVE / "fx/pow-halo.png", rect, size, feet, zoom))
        output.alpha_composite(held(entry, pow_mode, size, feet, zoom, travel))
    output.alpha_composite(arm("gan"))
    fingers = arm("ngon")
    if fingers is not None and travel >= .92 and entry.get("show_held", True):
        output.alpha_composite(fingers)
    if entry["effect"].startswith("swing"):
        rect = GAME["effects"][entry["effect"]]
        rect = (*OLD_ART["add"](rect[:2], LAUNCH), *rect[2:])
        output.alpha_composite(part_image(LIVE / f"fx/{entry['effect']}.png", rect, size, feet, zoom))
    output.alpha_composite(head(pose, size, feet, zoom))
    return output if facing == 1 else ImageOps.mirror(output)


def select(nhip, ms):
    idle, charge = nhip["idle_ms"], nhip["charge_ms"]
    if ms < idle:
        return nhip["sections"]["rut"][0]
    elapsed = ms-idle
    if elapsed < charge:
        entry = frame_at(nhip["sections"]["rut"][1:], elapsed)
        return {**entry, "travel": min(1, elapsed/230)}
    entry = frame_at(nhip["sections"]["tha"], elapsed-charge)
    return {**entry, "show_held": False}


def frame_at(entries, ms):
    for entry in entries:
        ms -= entry["ms"]
        if ms < 0:
            return entry
    return entries[-1]


def caption(draw, label, pos, px=17):
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", px)
    draw.text(pos, label, font=font, fill="#f9f2de")


V1 = OUT / "a"
V1_SPEC = json.loads((V1 / "de-xuat-fit.json").read_text())


def v1_layer(stem, size, feet, zoom):
    return mapped(read(V1 / stem), V1_SPEC["units"]["rect"], size, feet, zoom)


def sheets(frames, nhip):
    bg = "#203344"
    idle, draw, aim, wind1, wind2 = nhip["sections"]["rut"]
    release, _, follow, half, rest, _ = nhip["sections"]["tha"]
    comp = Image.new("RGBA", (1260, 746), bg)
    old_wind = V1_SPEC["strips"]["nem"]["timeline"]["sections"]["rut"][-1]
    columns = ((idle, "Nằm", False), (aim, "V2 Nửa", False),
               (old_wind, "V1 Nhổm 45°", True), (wind2, "V2 Nhổm ~60°", False))
    for row, (zoom, side) in enumerate(((4, 1), (4, -1), (1, 1), (1, -1))):
        tall = 260 if zoom == 4 else 90
        top = row*270 if zoom == 4 else 540+(row-2)*100
        caption(ImageDraw.Draw(comp), f"{'×4' if zoom == 4 else '960×540'} · {'Phải' if side == 1 else 'Trái'}",
                (10, top+5), 15)
        for col, (entry, label, v1) in enumerate(columns):
            origin = (124, tall-10)
            tile = render(entry, (270, tall), origin, zoom, side, False, frames, v1=v1)
            d = ImageDraw.Draw(tile)
            d.line((5, origin[1], 265, origin[1]), fill="#5c7b89")
            for launch, color in ((GAME["throw_release"], "#ffbf7a"), (LAUNCH, "#88e5d0")):
                mark(d, (origin[0]+side*launch[0]*zoom, origin[1]+launch[1]*zoom), color)
            comp.alpha_composite(tile, (138+col*278, top))
            caption(ImageDraw.Draw(comp), label, (140+col*278, top+5), 15)
    comp.save(A / "01-ghep.png")

    entries = (idle, draw, aim, wind1, wind2, release, follow, half, rest, idle)
    names = ("Nằm", "Rút", "Ngắm", "Lấy đà 1", "Lấy đà 2", "Nhả", "Theo đà", "Thu 1", "Thu 2", "Nằm")
    side_width, height = 156, 144
    board = Image.new("RGBA", (side_width*len(names), height*2+48), bg)
    for pow_mode in (False, True):
        y = pow_mode*height+44
        caption(ImageDraw.Draw(board), "Pow" if pow_mode else "Thường", (7, y-7), 15)
        for index, entry in enumerate(entries):
            x = side_width*index
            if not pow_mode:
                caption(ImageDraw.Draw(board), names[index], (x+7, 9), 14)
            origin = (64, 117)
            tile = render({**entry, "show_held": index < 5}, (side_width, height-12),
                          origin, 2, 1, pow_mode, frames, .5 if index == 1 else None)
            board.alpha_composite(tile, (x, y))
    board.save(A / "02-nhip-lu-gach.png")
    gif = []
    for ms in range(0, nhip["idle_ms"]+nhip["charge_ms"]+560, 20):
        image = Image.new("RGBA", (282, 404), bg)
        for row, pow_mode in enumerate((False, True)):
            tile = render(select(nhip, ms), (282, 174), (110, 163), 3, 1, pow_mode, frames)
            image.alpha_composite(tile, (0, row*200+22))
            caption(ImageDraw.Draw(image), "Pow" if pow_mode else "Thường", (8, row*200+4))
        gif.append(image.convert("RGB"))
    writer = runpy.run_path(str(OUT / "b/do-ingame.py"))["write_gif"]
    writer(gif, A / "02-nhip-lu-gach.gif", 20)


def main():
    for path in (A / "man", A / "than", A / "khung", A / "zones", A / "kiem"):
        path.mkdir(parents=True, exist_ok=True)
    resting = mapped(read(LIVE / "pilot/torso.png"), GAME["torso_rect"])
    spec = {k: copy.deepcopy(v) for k, v in CONTRACT.items() if k not in ("kinds", "canvases", "frames")}
    spec.update(about="SD-11 MB-21 · đề xuất fit cho Phi công / Lu Gạch",
                knee=KNEE, toe=TOE, knee_source_px=KNEE_PX, toe_source_px=TOE_PX,
                poses=POSES, launch=LAUNCH, kinds={}, canvases={})
    spec["units"].update(origin_px=ORIGIN, rect=RECT)
    for name in ("nua", "nhom"):
        torso = thorax(name, resting)
        man(name, torso)
        spec["canvases"][name] = {"size": SIZE, "mannequin": f"man/{name}.png"}
        spec["kinds"][f"body_pilot_{name}"] = {
            "canvas": name, "frames": [[0, 0, *SIZE]],
            "points": {"vai": point(POSES[name]["gan"]), "cổ": point(POSES[name]["neck"]),
                       "gối": point(KNEE)}, "point_radius": {"cổ": round(.9*S)},
            "sole": {"y": ORIGIN[1], "frame": 0, "tolerance": round(.5*S)}}
    frames = arms(spec)
    spec["frames"] = frames
    spec["strips"]["nem"]["launch"] = LAUNCH
    nhip = timing(frames)
    spec["strips"]["nem"]["timeline"] = nhip
    save_json(A / "de-xuat-fit.json", spec)
    save_json(A / "nhip.json", nhip)
    sheets(frames, nhip)
    check(spec, resting)
    if "--export" in sys.argv:
        export(spec, nhip)


def check(spec, resting):
    checks = []
    failures = []
    for kind in spec["kinds"]:
        is_body = kind.startswith("body_")
        stem = kind.removeprefix("body_" if is_body else "hand_").rsplit("_", 1)
        stem = "-".join(stem)
        infile = A / ("than" if is_body else "khung") / f"{stem}.png"
        result = subprocess.run([sys.executable, str(ROOT / "tools/fit_check.py"),
                                 str(infile.relative_to(ROOT)), "--fit", str(A / "de-xuat-fit.json"),
                                 "--kind", kind, "--preview", str(A / f"kiem/{stem}.png")],
                                cwd=ROOT, text=True, capture_output=True, check=True)
        checks.append(result.stdout.rstrip())
        if "FAIL" in result.stdout or "WARN" in result.stdout:
            failures.append(stem)
        cover = [line for line in result.stdout.splitlines() if "INFO covers" in line]
        if any(int(line.split()[-1].rstrip("%")) < 98 for line in cover):
            failures.append(stem + " · độ phủ")
    output = "# Kiểm MB-21 · Cổng A2\n\n```text\n" + "\n".join(checks) + "\n```\n"
    output += "\n| Kiểm | Nửa | Nhổm |\n| --- | --- | --- |\n"
    measured = {}
    rear = (0, 0, point(KNEE)[0], SIZE[1])
    for name in ("nua", "nhom"):
        torso = layer(f"than/pilot-{name}.png")
        pose = POSES[name]
        jar = back(pose, SIZE, ORIGIN, S)
        pre = resting.crop(rear)
        post = torso.crop(rear)
        difference = ImageChops.difference(pre, post)
        # Difference in any channel, including RGB under fully opaque pixels.
        channels = difference.split()
        changed = channels[0]
        for channel in channels[1:]:
            changed = ImageChops.lighter(changed, channel)
        share = 100*(changed.width*changed.height-changed.histogram()[0])/max(1, sum(pre.getchannel("A").histogram()[128:]))
        measured[name] = [f"{knee_angle(pose):.2f}°", f"{OLD_NECK[1]-pose['neck'][1]:.2f}",
                          f"{pose['neck'][0]-OLD_NECK[0]:.2f}", f"{share:.2f}%",
                          f"{(solid_bottom(torso)-ORIGIN[1])/S:.2f}",
                          f"{(solid_bottom(jar)-ORIGIN[1])/S:.2f}"]
    terms = ("Góc gối → gốc cổ", "Gốc đầu nâng", "Gốc đầu tiến", "Pixel chân sai khác",
             "Y thấp nhất của thân", "Y thấp nhất của lu lưng")
    for term, left, right in zip(terms, measured["nua"], measured["nhom"]):
        output += f"| {term} | {left} | {right} |\n"
    output += f"\nMốc nhả {LAUNCH}; cách nắm {math.dist(LAUNCH, NEW['nem_nha_nhom'][1]):.2f} đơn vị. "
    output += f"Thân nằm có y đáy {(solid_bottom(resting)-ORIGIN[1])/S:.2f}; "
    output += f"lu lưng ở dáng nằm có y đáy {(solid_bottom(back(POSES['nam'], SIZE, ORIGIN, S))-ORIGIN[1])/S:.2f}.\n"
    output += f"\nMốc gối ảnh thân nằm {KNEE_PX} px → ({KNEE[0]:.2f}, {KNEE[1]:.2f}); "
    output += f"mũi ủng {TOE_PX} px → ({TOE[0]:.2f}, {TOE[1]:.2f}). "
    output += "Gối đặt ở cạnh trước dải cổ ủng; thân mới nối vào đường bao quần tại đây.\n"
    output += (f"\n**Ngoại lệ góc nửa.** Góc đo {knee_angle(POSES['nua']):.2f}° giữ độ nâng 3,25. "
               f"Với gối cố định và cổ tiến tối đa 4 (x tối đa 8), kể cả mức nâng thấp nhất 3, "
               f"góc nhỏ nhất là {math.degrees(math.atan2(KNEE[1]+17.58, 8-KNEE[0])):.2f}°. "
               f"Muốn đạt 33° với cổ đã nâng 3, cần x ≥ {KNEE[0]+(KNEE[1]+17.58)/math.tan(math.radians(33)):.2f}. "
               "Giữ điểm tì, độ nâng và độ dời ngang theo ưu tiên của brief.\n")
    resolution, feet = (150, 86), (60, 66)
    tops = {name: head(POSES[name], resolution, feet, 1).getchannel("A")
            .point(lambda value: 255 if value >= 128 else 0).getbbox()[1] for name in POSES}
    rise = tops["nam"] - tops["nhom"]
    output += f"\nĐỉnh mũ ở cỡ 960 cao thêm **{rise} px** (alpha ≥ 128, mặt sàn ngang).\n"
    peak, half = POSES["nhom"], POSES["nua"]
    if not (57 <= knee_angle(peak) <= 63 and 6 <= OLD_NECK[1]-peak["neck"][1] <= 7
            and 3 <= OLD_NECK[1]-half["neck"][1] <= 4 and rise >= 6
            and all(-2 <= pose["neck"][0]-OLD_NECK[0] <= 4 for pose in (peak, half))
            and abs(KNEE[1]) <= .5 and abs(TOE[1]) <= .5
            and LAUNCH[0] >= 18 and -26 <= LAUNCH[1] <= -14
            and math.dist(LAUNCH, NEW["nem_nha_nhom"][1]) <= 2):
        failures.append("mốc hình học")
    for row in measured.values():
        if float(row[3].rstrip("%")) > 2 or max(map(float, row[4:])) > .5:
            failures.append("chân giữ nguyên / sàn")
    output += "\n| Khung | Nắm rộng tại 640×360 | Gạch chạm nắm | Lu Pow chạm nắm |\n| --- | ---: | ---: | ---: |\n"
    for name, (pose_id, grip, _, _, fingers, swivel) in NEW.items():
        size, feet, zoom = (120, 100), (46, 84), 2/3
        palm = OLD_ART["palm"](grip, False, not fingers)
        alpha = mapped(palm, RECT, size, feet, zoom).getchannel("A").point(lambda v: 255 if v >= 128 else 0)
        box = alpha.getbbox()
        width = box[2]-box[0]
        row = {"grip": grip, "swivel": swivel}
        areas = []
        for mode in (False, True):
            held_alpha = held(row, mode, size, feet, zoom, 1).getchannel("A").point(lambda v: 255 if v >= 128 else 0)
            right = ImageChops.multiply(alpha, held_alpha).histogram()[255]
            left = ImageChops.multiply(ImageOps.mirror(alpha), ImageOps.mirror(held_alpha)).histogram()[255]
            areas.append(min(left, right))
        output += f"| `{name}` | {width} px | {areas[0] if fingers else '—'} px | {areas[1] if fingers else '—'} px |\n"
        if width < 6 or (fingers and min(areas) == 0):
            failures.append(name + " · nắm 640")
    output += "\nTiếp xúc là số pixel alpha chung tại tay cầm, lấy giá trị nhỏ nhất sau khi lật cả hai hướng. "
    output += "Khung nhả và theo đà dùng nắm rỗng.\n"
    output += ("\nRà tờ ghép ×4 ở hai hướng: viền ngoài chạy liền qua gối và hông, "
               "tay áo lên từ vai, cằm phủ cổ ở cả ba thân. "
               "Lu đọc được ở cỡ 960 và nằm sau đầu, mặt thoáng cả hai khung lấy đà Thường/Pow. "
               "Đường chấm cam là mốc MB-19, dấu xanh là mốc V2.\n")
    if failures:
        output += "\n**Điểm trượt** " + ", ".join(failures) + "\n"
    (A / "KIEM-A.md").write_text(output)
    if failures:
        raise ValueError("Cổng A: " + ", ".join(failures))
    print("\n".join(checks), flush=True)


def solid_bottom(image):
    return image.getchannel("A").point(lambda value: 255 if value >= 128 else 0).getbbox()[3]


def export(spec, nhip):
    data = {"units": spec["units"], "poses": POSES, "knee": KNEE, "toe": TOE, "launch_point": LAUNCH,
            "v1_launch": V1_SPEC["launch"],
            "head_pivot_from_neck": OLD_ART["sub"](HEAD_SEAT, OLD_NECK),
            "old_launch": GAME["throw_release"], "palette": {**OLD_ART["PALETTE"],
                "pilot_pocket": ["#22829a", "#efad2b", "#ffdd61"]}, "frames": {},
            "torso": {}, "timing": nhip}
    (B / "sprite").mkdir(parents=True, exist_ok=True)
    records = [(f"than/pilot-{p}", data["torso"], p) for p in ("nua", "nhom")]
    for name, frame in spec["frames"].items():
        data["frames"][name] = {**frame, "layers": {}}
        records.extend((f"khung/{stem}", data["frames"][name]["layers"], side)
                       for side, stem in frame["layers"].items())
    for source, target, key in records:
        pic = layer(source + ".png")
        left, top, right, bottom = pic.getbbox()
        # Keep all sprite files on the same half-resolution pixel grid.
        bbox = (left//2*2, top//2*2, (right+1)//2*2, (bottom+1)//2*2)
        tile_size = ((bbox[2]-bbox[0])//2, (bbox[3]-bbox[1])//2)
        name = Path(source).name
        filename = name + ".png"
        pic.crop(bbox).resize(tile_size, Image.Resampling.LANCZOS).save(B / "sprite" / filename)
        record = {"file": filename,
                  "rect": [(bbox[0]-ORIGIN[0])/S, (bbox[1]-ORIGIN[1])/S, *[n*2/S for n in tile_size]]}
        mask = A / (source + "-vai.png")
        if mask.is_file():
            record["fabric"] = name + "-vai.png"
            Image.open(mask).crop(bbox).resize(tile_size, Image.Resampling.LANCZOS).save(B / "sprite" / record["fabric"])
        target[key] = record
    save_json(B / "nhom.json", data)


if __name__ == "__main__":
    main()
