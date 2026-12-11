"""Dựng tờ concept và xuất sprite MB-19 từ cùng dữ liệu tọa độ."""
import argparse
import json
import runpy
import shutil
from functools import lru_cache
from math import atan2, cos, dist, hypot, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[3]
DEC10 = ROOT / "captures/2026-12-10"
MB18 = DEC10 / "mb18-tay-ngan/out"
B2 = MB18 / "b2"
ARMORY = DEC10 / "vu-khi-lu-gach-minotaur/out"
B = ROOT / "art/equipment/body/chuan"
FIT = B / "fit"
A = runpy.run_path(str(MB18 / "a/dung-concept.py"))
K = A["CANVAS_K"]
HOLD_ORIGIN = (137, 177)
H = 33
Q = 16
SHOULDER = (3.5, -5.75)
FAR_SHOULDER = (8.0, -8.25)
RELEASE = (16.45, -8.3)
FIST = 9.65
SLEEVE = 4.62
CLOTH = (210, 140, 70)
SKIN = (224, 160, 96)
BG = "#192c3c"
INK = "#fff0db"
MUTED = "#adc5cd"

# Nắm gần, khuỷu gần, nắm xa, khuỷu xa; tay xa nằm phía sau vật.
POSES = {
    "shot": [
        ("rut-1", 60, (0, -7), (-1.5, -3.0), (8, -5), (6, -4), 0.12, 0),
        ("rut-2", 60, (8, -5.7), (5, -3), (14, -6), (11, -5), 0.62, 0),
        ("rut-3", 60, (15, -5.1), (9, -4.8), (20, -7.5), (14, -7), 1, 0),
        ("ngam", 0, (15, -5.1), (9, -4.8), (20, -7.5), (14, -7), 1, 0),
        ("ban-1", 45, (13.087, -4.588), (7.5, -4.1), (18.087, -6.988), (12.0, -6.3), 1, 0),
        ("ban-2", 45, (13.087, -4.588), (7.5, -4.1), (18.087, -6.988), (12.0, -6.3), 1, 0),
        ("giu", 0, (14.044, -4.844), (8.3, -4.5), (19.044, -7.244), (13.0, -6.8), 1, 0),
        ("thu", 180, (8.8, -9.4), (4.6, -4), (10, -7.9), (8, -4.8), 0.12, 0),
    ],
    "throw": [
        ("rut-1", 75, (-0.4, -6.6), (-1.6, -3.2), (8, -4.5), (6, -4), 0.12, 0),
        ("rut-2", 75, (8.3, -6.7), (5.3, -3.6), (12.8, -4.6), (10, -5), 0.62, -9),
        ("rut-3", 80, (14.9, -7.6), (9, -6.2), (12.5, -3.8), (9.5, -5), 1, 0),
        ("ngam", 0, (14.9, -7.6), (9, -6.2), (12.5, -3.8), (9.5, -5), 1, 0),
        ("lay-da-1", 25, (3.2, -12.7), (-0.7, -6.2), (16, -8), (11, -7), 1, -33),
        ("lay-da-2", 25, (0.2, -15.4), (-1.7, -7), (19.4, -10.1), (13, -7), 1, -55),
        ("nha-1", 40, RELEASE, (9.8, -6.45), (13.3, -4.4), (10, -5.5), -1, 0),
        ("nha-2", 40, RELEASE, (9.8, -6.45), (13.3, -4.4), (10, -5.5), -1, 0),
        ("theo-da", 0, (14.4, -4.0), (9.8, -4.3), (11.8, -5.3), (9.8, -6.4), -1, 0),
        ("thu", 250, (8.8, -9.4), (4.6, -4), (9.1, -7.9), (7, -4.3), 0.12, 0),
    ],
}
BODIES = {
    "mannequin": ("Ma-nơ-canh", None, None, 0),
    "pilot": ("Phi công", "body_hold.png", "hair_side.png", 1),
    "ninja": ("Nhẫn Giả Gió", "body_ninja_hold.png", "hair_ninja_side.png", 4),
    "female": ("Phi công nữ · F2 / T1", "body_hold.png", "hair_female_default_side.png", 5),
}
# Điểm lấy màu trên ảnh giữ dáng, theo hệ ảnh PNG (x, y). Xem bảng màu xuất kèm.
PALETTES = {
    "mannequin": {"cloth": ["#909090", "#767676", "#505050"], "skin": ["#b4b4b4", "#929292", "#545454"]},
    "pilot": {"cloth": ["#17738b", "#0c546c", "#08243b"]},
    "ninja": {"cloth": ["#373655", "#272740", "#0a151f"]},
    "female": {"cloth": ["#17738b", "#0c546c", "#08243b"]},
}


@lru_cache(maxsize=None)
def read(path):
    with Image.open(path) as img:
        return img.convert("RGBA")


def load(path):
    return json.loads(path.read_text())


def dump(path, content):
    path.write_text(json.dumps(content, ensure_ascii=False, indent=2) + "\n")


def hex_color(rgb):
    return "#%02x%02x%02x" % tuple(rgb[:3])


def palette_data():
    palettes = {}
    for key, palette in PALETTES.items():
        cloth_source = FIT / "body_hold.png" if key == "mannequin" else B / BODIES[key][1]
        torso = mannequin_torso()[0] if key == "mannequin" else read(cloth_source).crop((1, 1, 332, 177))
        colors = {rgb[:3] for rgb in torso.getdata() if rgb[3] >= 250}
        cloth = [hex_color(min(colors, key=lambda rgb: (dist(rgb, bytes.fromhex(target[1:])), rgb)))
                 for target in palette["cloth"]]
        face = B / ("head_female_side.png" if key == "female" else "head_side.png")
        skin_points = ((248, 159), (245, 405), (100, 325))
        skin = palette.get("skin", [hex_color(read(face).getpixel(point)) for point in skin_points])
        palettes[key] = {"cloth": cloth, "skin": skin, "cloth_source": str(cloth_source.relative_to(ROOT)),
                         "skin_source": str((cloth_source if key == "mannequin" else face).relative_to(ROOT)),
                         "skin_samples": [] if key == "mannequin" else skin_points}
    return palettes


def mannequin_torso():
    # Atlas de fit có cả đầu trên cùng canvas. Tách theo đúng vùng cầm và mặt nạ đầu.
    fit_cfg = load(FIT / "fit.json")["canvases"]["body_hold"]
    x, y, width, height = map(int, fit_cfg["frames"][0])
    image = read(FIT / fit_cfg["mannequin"]).crop((x, y, x + width, y + height))
    zone = A["MASK"].crop((x, y, x + width, y + height))
    image.putalpha(ImageChops.subtract(image.getchannel("A"), zone))
    # Keep the same three-pixel inset of HOLD_TORSO from HOLD_ORIGIN.
    padded = Image.new("RGBA", (664, 354))
    padded.paste(image, (3, 3))
    return padded, (x-3, y-3)


def frame(image, rect, name, source=None):
    return {"image": image, "rect": list(rect), "file": f"sprite/{name}.png", "source": source}


def bodies():
    output = {}
    config = load(B / "layers.json")["hair"]
    head_scale = (448 - 115) * .29 / (1060 - 366) * 1.35 * .24
    seat = (4 - 2 * .24, (-81 * .75 + 2 + 40 * 81 * .75 / (519 - 271)) * .24)
    for key, (name, torso_file, hair_file, hair_index) in BODIES.items():
        if torso_file is None:
            image, crop = mannequin_torso()
            feet = A["HOLD_FEET"]
            rect = [(crop[0] - feet[0]) * K, (crop[1] - feet[1]) * K, image.width * K, image.height * K]
            head_alpha = A["MASK"]
            head = read(FIT / "body_hold.png").copy()
            head.putalpha(ImageChops.multiply(head_alpha, head.getchannel("A")))
            box = head.getbbox()
            head = head.crop(box)
            head_rect = [(box[0]-feet[0])*K, (box[1]-feet[1])*K, head.width*K, head.height*K]
            head_layer = frame(head, head_rect, "mannequin-head", "art/equipment/body/chuan/fit/body_hold.png")
            torso = frame(image, rect, "mannequin-torso", "art/equipment/body/chuan/fit/body_hold.png")
        else:
            # Preserve texture origin (137,177). Only blank pixels outside HOLD_TORSO are kept.
            sheet = read(B / torso_file)
            image = Image.new("RGBA", (332, 177))
            image.paste(sheet.crop((1, 1, 332, 177)), (1, 1))
            rect = [4+(HOLD_ORIGIN[0]-681)*K, (HOLD_ORIGIN[1]-520)*K, image.width*2*K, image.height*2*K]
            torso = frame(image, rect, key + "-torso", str((B / torso_file).relative_to(ROOT)))
            head_layer = None
        head_file = "head_female_side.png" if key == "female" else "head_side.png"
        def head_part(file, origin):
            pic = read(B / file)
            return frame(pic, (seat[0]+(origin[0]-700)*head_scale, seat[1]+(origin[1]-1060)*head_scale,
                              pic.width*2*head_scale, pic.height*2*head_scale), file[:-4])
        head_layers = [head_layer] if head_layer else [
            head_part(head_file, (217, 242)),
            head_part(hair_file, next(part["side"]["origin"] for part in config.values()
                                      if part["index"] == hair_index)),
        ]
        output[key] = {"name": name, "body": torso, "head": head_layer, "preview_head": head_layers,
                       "hold_origin": list(HOLD_ORIGIN), "hair": hair_index, "female": key == "female"}
    return output


def scale_point(point):
    return tuple(round(value * Q) for value in point)


def bezier(points):
    a, b, c, d = points
    return [tuple((1-t)**3*x + 3*(1-t)**2*t*y + 3*(1-t)*t*t*z + t**3*w for x, y, z, w in zip(a,b,c,d))
            for t in (i/28 for i in range(29))]


def mix(a, b, t):
    return tuple(x+(y-x)*t for x, y in zip(a,b))


def sleeve(image, shoulder, elbow, fist, far):
    direction = atan2(elbow[1]-shoulder[1], elbow[0]-shoulder[0])
    # Open sleeve root extends into the body. Only exposed edges receive a dark stroke.
    # Root stays left of the outer shoulder even in windup when fist moves back.
    root = (shoulder[0]-2.9, shoulder[1]-0.3)
    theta = atan2(fist[1]-elbow[1], fist[0]-elbow[0])
    wrist = (fist[0]-cos(theta)*FIST*.30, fist[1]-sin(theta)*FIST*.30)
    center = bezier((root, mix(shoulder, elbow, .38), mix(elbow, wrist, .25), wrist))
    top, bottom, shadow = [], [], []
    width = (SLEEVE - .84) * (.85 if far else 1)
    for index, center_point in enumerate(center):
        t = index / (len(center)-1)
        previous = center[max(index-1,0)]
        following = center[min(index+1,len(center)-1)]
        tilt = atan2(following[1]-previous[1], following[0]-previous[0])
        # Cap the tangent turn at the root to keep the blend inside the shirt.
        tilt = tilt if index > 3 else direction * max(0, index / 4)
        half = width / 2 + .36 * (1-t)**2
        normal = (sin(tilt), -cos(tilt))
        top.append(tuple(p+n*half for p,n in zip(center_point,normal)))
        bottom.append(tuple(p-n*half for p,n in zip(center_point,normal)))
        shadow.append(tuple(p-n*half*.22 for p,n in zip(center_point,normal)))
    draw = ImageDraw.Draw(image)
    draw.polygon([scale_point(p) for p in top+bottom[::-1]], fill=(140 if far else 210,)*3+(255,))
    draw.polygon([scale_point(p) for p in shadow+bottom[::-1]], fill=(140,140,140,255))
    for line in (top[12:], bottom[10:]):
        draw.line([scale_point(p) for p in line], fill=(70,70,70,255), width=round(.84*Q), joint="curve")
    draw.line([scale_point(p) for p in (top[-1],bottom[-1])], fill=(70,70,70,255), width=Q)
    if not far and fist[0] > shoulder[0]+3:
        # Feather the overlap on the inside of the shirt, where the cloth changes
        # from the painted torso to the new sleeve. Keep the exposed end opaque.
        alpha = image.getchannel("A")
        width, height = image.size
        gradient = Image.new("L", (width, 1), 255)
        first, last = round((root[0]-.2)*Q), round((shoulder[0]+2.3)*Q)
        gradient.paste(0, (0, 0, first, 1))
        for x in range(first, last):
            t = (x-first)/(last-first)
            gradient.putpixel((x,0), round(255*t*t*(3-2*t)))
        image.putalpha(ImageChops.multiply(alpha, gradient.resize((width,height))))


def hand(image, center, diameter, far=False):
    x,y = center
    rx,ry = diameter/2,diameter*.465
    d = ImageDraw.Draw(image)
    d.ellipse((*scale_point((x-rx,y-ry)),*scale_point((x+rx,y+ry))), fill=(96,96,96,255))
    e = .66
    d.ellipse((*scale_point((x-rx+e,y-ry+e)),*scale_point((x+rx-e,y+ry-e))), fill=(160,160,160,255))
    d.ellipse((*scale_point((x-rx+e,y-ry+e)),*scale_point((x+rx-e,y+ry-e-1.5))),
              fill=((160,)*3 if far else (224,)*3)+(255,))


def solid_mask(image):
    mask = Image.new("RGBA",image.size,"white")
    mask.putalpha(image.getchannel("A"))
    return mask


def arms():
    result = {}
    for action, poses in POSES.items():
        rows = []
        for phase, ms, fist, elbow, far_fist, far_elbow, travel, swivel in poses:
            layers = {}
            # Draw at a positive offset and keep tightly cropped, exact rects.
            offset = (24, 32)
            at = lambda point: tuple(a+b for a,b in zip(offset,point))
            new = lambda: Image.new("RGBA", (56*Q,42*Q))
            for side,start,bend,end in (("far",FAR_SHOULDER,far_elbow,far_fist),
                                         ("near",SHOULDER,elbow,fist)):
                cloth, palm = new(), new()
                sleeve(cloth,at(start),at(bend),at(end), side == "far")
                hand(palm,at(end),FIST if side == "near" else 7.0, side == "far")
                layers[side+"_cloth"] = cloth
                layers[side+"_skin"] = palm
            fingers = new()
            fx,fy = at(fist)
            if travel >= 0:
                # One thin crescent, clipped inside the fist so it reads as a single nắm.
                ImageDraw.Draw(fingers).arc((*scale_point((fx-3.1,fy-3.2)),*scale_point((fx+3.3,fy+3.1))),
                                             307, 393, fill=(160,160,160,255), width=round(.58*Q))
            layers["fingers"] = fingers
            layers["fist_mask"] = solid_mask(layers["near_skin"])
            specs = {}
            for name,im in layers.items():
                box = im.getbbox()
                if box is None:
                    continue
                rect = (box[0]/Q-offset[0],box[1]/Q-offset[1],(box[2]-box[0])/Q,(box[3]-box[1])/Q)
                specs[name] = frame(im.crop(box),rect,f"{action}-{phase}-{name}")
            rows.append({"id": phase, "ms": ms, "grip": fist, "shoulder": SHOULDER, "elbow": elbow,
                         "far_shoulder": FAR_SHOULDER, "far_elbow": far_elbow, "far_grip": far_fist,
                         "release": RELEASE if phase.startswith("nha-") else None,
                         "travel": travel, "swivel": swivel, "layers": specs})
        result[action] = rows
    return result


def weapon_image(path, name, grip, length, angle):
    image = read(path)
    return {"file": f"sprite/{name}.png", "image": image, "path": path,
            "source": str(path.relative_to(ROOT)), "grip": grip,
            "image_size": list(image.size), "scale": length / max(image.size), "angle": angle}


def rotate(point, degrees):
    angle = radians(degrees)
    x,y = point
    return x*cos(angle)-y*sin(angle), x*sin(angle)+y*cos(angle)


def attachment(sprite, grip, turn):
    return tuple(a+b for a,b in zip(grip, rotate(
        tuple((a-b)*sprite["scale"] for a,b in zip(sprite["tip"], sprite["grip"])), turn)))


def weapons():
    old = load(B2 / "than-cam.json")["weapons"]
    boom = load(B2 / "boomerang/than-cam.json")["weapons"]
    items = {}
    for key, weapon in old.items():
        image = read(B2 / weapon["file"])
        held = weapon_image(B2 / weapon["file"], key, weapon["grip"], max(image.size)*weapon["scale"], -weapon["angle"])
        is_shot = key != "cannon"
        if is_shot:
            tip = weapon["tip"]
            if key == "grenade":
                # Place the launch just outside the bevel and filtered alpha edge.
                tip = [tip[0]+1.25/held["scale"],tip[1]]
            held["tip"] = tip
        items[key] = {"name": weapon["name"], "action": "shot" if is_shot else "throw", "main": held}
    cannon_shot = ROOT / "art/equipment/arsenal/shots/cannon.png"
    items["cannon"]["projectile"] = weapon_image(cannon_shot, "cannon-dan",
                                                 tuple(a*b for a,b in zip(read(cannon_shot).size,(.683,.504))), 25, 0)
    for key, weapon in boom.items():
        path = B2 / "boomerang" / weapon["file"]
        held = weapon_image(path, key, weapon["grip"], max(read(path).size)*weapon["scale"], -weapon["angle"])
        projectile = held | {"scale": (26.07 if key.endswith("-pow") else 24.42) / max(read(path).size),
                             "grip": [side/2 for side in read(path).size]}
        items[key] = {"name": weapon["name"], "action": "throw", "main": held, "projectile": projectile,
                      "approved": "captures/2026-12-10/vu-khi-boomerang/out/a2/boomerang-pow.png"}
    items["boomerang-pow"]["folded"] = items["boomerang"]["main"]
    for key, subdir, base, pow_name, angle in (
            ("brick", "lu-gach", "gach", "lu-pow", -20),
            ("minotaur", "minotaur", "bua", "dau-bo-pow", -23)):
        directory = ARMORY / subdir / "b/sprites"
        props = load(directory / "moc.json")
        for ext, stem, name, angle_delta in (("", base, "Lu Gạch" if key=="brick" else "Búa Minotaur", 0),
                                             ("-pow", pow_name, "Lu Gạch Pow" if key=="brick" else "Búa Minotaur Pow", 15)):
            path = directory / (stem+".png")
            if key == "brick":
                carry = weapon_image(directory / "lu-deo.png", "brick-lu-deo", props["lu-deo"]["neo"],
                                     props["lu-deo"]["canh_dai"], 20)
            else:
                carry = weapon_image(directory / "bua-deo.png", "minotaur-deo", props["bua-deo"]["neo"],
                                     props["bua-deo"]["canh_dai"], -12)
            entry = props[stem]
            items[key+ext] = {"name": name, "action": "throw", "approved": str(directory.parent.relative_to(ROOT)),
                              "main": weapon_image(path, key+ext, entry["nam"], entry["canh_dai_cam"], angle+angle_delta),
                              "projectile": weapon_image(path, key+ext, entry["xoay"], entry["canh_dai_bay"], 0),
                              "carry": carry}
    for key in ("minotaur", "minotaur-pow"):
        items[key]["windup"] = [-27, -46]
    for key in ("boomerang", "boomerang-pow"):
        items[key]["windup"] = [-42, -29]
    for key, item in items.items():
        if item["action"] == "shot":
            recoil_frame = POSES["shot"][4]
            item["launch_point"] = attachment(item["main"], recoil_frame[2], item["main"]["angle"])
            item["aim_muzzle"] = attachment(item["main"], POSES["shot"][3][2], item["main"]["angle"])
        else:
            item["launch_point"] = RELEASE
    return items


def weapon_pose(item, pose):
    travel = pose["travel"]
    if travel < 0:
        return None
    sprite = item["main"]
    phase = pose["id"]
    if "folded" in item and phase in ("rut-1","rut-2","rut-3","ngam","thu"):
        sprite = item["folded"]
    if travel < .5 and "carry" in item:
        sprite = item["carry"]
    grip = mix((-12, -14), pose["grip"], travel)
    windup = pose["swivel"]
    if phase.startswith("lay-da"):
        windup = item.get("windup", [windup, windup])[int(phase[-1])-1]
    angle = (-70)*(1-travel)+sprite["angle"]*travel+windup
    return sprite, grip, angle


def fx_art():
    effects = {}
    temp = (40, 39)
    for key in ("swing-1", "swing-2", "flash-1", "flash-2", "flash-pow-1", "flash-pow-2",
                "grenade-1", "grenade-2", "grenade-pow-1", "grenade-pow-2", "pow-halo"):
        im = Image.new("RGBA", (72*Q, 72*Q))
        draw = ImageDraw.Draw(im)
        def poly(points, fill, width):
            draw.line([scale_point(tuple(a+b for a,b in zip(temp,p))) for p in points],
                      fill=fill,width=max(1,round(width*Q)),joint="curve")
        first = not key.endswith("-2")
        if key.startswith("swing"):
            decay = 1 if first else .44
            for index in range(3):
                y = 1+index*1.6
                points = bezier(((-20,-13+y),(-17,-22+y),(-1,-18+y),(3+index,-3+y)))
                poly(points,(238,249,255,int((175-index*36)*decay)),1.18-index*.17)
        elif key == "pow-halo":
            for radius,alpha in ((8,38),(6.3,95),(5.7,150)):
                x,y = temp
                draw.ellipse((*scale_point((x-radius,y-radius)), *scale_point((x+radius,y+radius))),
                             outline=(255,198,75,alpha),width=round(.65*Q))
            for points in [[(-6,-4),(-8,-6)], [(4,-6),(4,-9)], [(6,4),(8,5)]]:
                poly(points,(255,235,162,200),1)
        else:
            powder = key.startswith("grenade")
            tint = (255,174,90) if powder else (92,218,255)
            for spread in ([-.68,0,.68] if "pow" in key else [0]):
                reach = (12.0 if first else 7.8) * (1-abs(spread)*.26)
                offset = 9*spread
                coords = [(0,0),(reach*.28,-1.5+offset*.2),(reach*.43,1+offset*.48),
                           (reach*.72,.35+offset*.75),(reach,-2+offset)]
                poly(coords,tint+((190 if first else 110),),2.5)
                poly(coords,(255,249,226 if powder else 255,230 if first else 142),1.05)
        box = im.getbbox()
        effects[key] = frame(im.crop(box),(box[0]/Q-temp[0],box[1]/Q-temp[1],
                                         (box[2]-box[0])/Q,(box[3]-box[1])/Q),key)
    slash_path = ARMORY / "minotaur/b/sprites/vet-chem.png"
    slash = read(slash_path)
    meta = load(slash_path.parent / "moc.json")["vet-chem"]
    x,y = meta["neo"]
    # Scale down for the hand-level motion ribbon. Pixel art is reused as-is.
    size = 0.17
    effects["minotaur-slash"] = frame(slash, (-x*size,-y*size,slash.width*size,slash.height*size),
                                    "minotaur-slash",str(slash_path.relative_to(ROOT)))
    return effects


def effect_placements(key, weapon, pose, pow_mode):
    phase, grip = pose["id"], pose["grip"]
    if phase.startswith("ban-"):
        fx = "grenade" if key=="grenade" else "flash"
        return [(fx+("-pow" if pow_mode else "")+phase[-2:], weapon["launch_point"])]
    if phase.startswith("nha-"):
        return [("swing"+phase[-2:], RELEASE)] + ([("minotaur-slash", RELEASE)] if key.startswith("minotaur") else [])
    if phase.startswith("lay-da") and pow_mode:
        return [("pow-halo",grip)]
    return []


@lru_cache(maxsize=None)
def colorize(image_bytes, size, codes, colors):
    image = Image.frombytes("RGBA",size,image_bytes)
    table = dict(zip(codes,[tuple(bytes.fromhex(color[1:])) for color in colors]))
    image.putdata([table.get(r,(r,g,b))+(a,) if a else (0,0,0,0)
                   for r,g,b,a in image.getdata()])
    return image


def styled(image, kind, palette):
    codes = CLOTH if kind.endswith("cloth") else SKIN
    colors = tuple(palette["cloth"] if kind.endswith("cloth") else palette["skin"])
    return colorize(image.tobytes(), image.size, codes, colors)


def rendered(layer, size, feet, z, pic=None, offset=(0,0), sample=Image.Resampling.BILINEAR):
    pic = layer["image"] if pic is None else pic
    x,y,w,h = layer["rect"]
    transformed = pic.resize((max(1,round(w*z)),max(1,round(h*z))),sample)
    full = Image.new("RGBA",size)
    full.alpha_composite(transformed, (round(feet[0]+(x+offset[0])*z),round(feet[1]+(y+offset[1])*z)))
    return full


def render_weapon(sprite, grip, angle, size, feet, z):
    at = tuple(f+p*z for f,p in zip(feet,grip))
    return A["affine"](sprite["image"],size,sprite["grip"],at,sprite["scale"]*z,radians(angle),
                       resample=Image.Resampling.BILINEAR)


def assembly(data, costume, key, pose, size, feet, z=1, facing=1, pow_mode=False, weapons_on=True):
    body = data["bodies"][costume]
    weapon = data["weapons"].get(key)
    layers = pose["layers"]
    palette = data["palettes"][costume]
    anchor = feet if facing == 1 else (size[0]-feet[0],feet[1])
    canvas = rendered(body["body"],size,anchor,z)
    def add_layer(name):
        if name in layers:
            shape = layers[name]
            canvas.alpha_composite(rendered(shape,size,anchor,z,styled(shape["image"],name,palette)))
    for name in ("far_cloth","far_skin"):
        add_layer(name)
    windup = weapon and pose["id"].startswith("lay-da")
    if windup:
        for head in body["preview_head"]:
            canvas.alpha_composite(rendered(head,size,anchor,z))
    placed = weapon_pose(weapon,pose) if weapon else None
    if placed and weapons_on:
        canvas.alpha_composite(render_weapon(*placed,size,anchor,z))
    for name in ("near_cloth","near_skin","fingers"):
        add_layer(name)
    if not windup:
        for head in body["preview_head"]:
            canvas.alpha_composite(rendered(head,size,anchor,z))
    if weapon and weapons_on:
        for fx,offset in effect_placements(key,weapon,pose,pow_mode):
            canvas.alpha_composite(rendered(data["effects"][fx],size,anchor,z,offset=offset))
        if pose["id"].startswith("nha-"):
            x,y = RELEASE
            projectile = weapon["projectile"]
            if key == "cannon" and pow_mode:
                projectile = projectile | {"scale": projectile["scale"]*1.4}
            i = int(pose["id"][-1])
            canvas.alpha_composite(render_weapon(projectile,(x+4+i*5,y-i*7), -24+i*15,size,anchor,z))
    return canvas if facing == 1 else ImageOps.mirror(canvas)


@lru_cache(maxsize=None)
def font(size):
    return ImageFont.truetype(str(ROOT/"art/fonts/Baloo2-Variable.ttf"),size)


def label(im, at, value, size=20, color=INK, anchor=None):
    ImageDraw.Draw(im).text(at,value,font=font(size),fill=color,anchor=anchor)


def sheet(width,height,title,subtitle):
    im = Image.new("RGB",(width,height),BG)
    label(im, (28,18),title,34)
    label(im,(28,61),subtitle,19,MUTED)
    return im


def card(im, x,y,w,h,fill="#243c4c"):
    ImageDraw.Draw(im).rounded_rectangle((x,y,x+w,y+h),radius=10,fill=fill)


def paste(im, tile, at):
    im.paste(tile,at,tile if tile.mode == "RGBA" else None)


def aim(data, key):
    return data["frames"][data["weapons"][key]["action"]][3]


def ratio(data):
    old = load(B2/"than-cam.json")["bodies"]["mannequin"]["gun"]
    old_body = frame(read(B2/old["file"]),old["rect"],"old")
    old_palm = frame(read(B2/old["palm"]["file"]),old["rect"],"old-palm")
    man = data["bodies"]["mannequin"]
    im = sheet(850,490,"MB-19 · Tỉ lệ tay","Cùng H = 33 px ở bản 960×540. Nhân vật phóng ×4.")
    feet = (125,236)
    size = (245,244)
    base = rendered(old_body,size,feet,4)
    for head in man["preview_head"]:
        base.alpha_composite(rendered(head,size,feet,4))
    current = assembly(data,"mannequin","lightning",aim(data,"lightning"),size,feet,4,weapons_on=False)
    ref_path = ROOT/"tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png"
    # Ground sheet is 13 columns × 3 rows, each 114×95. Frame 21 = fixed aim.
    ref_alpha = read(ref_path).crop((8*114,95,9*114,190)).getchannel("A")
    ref_alpha = ref_alpha.crop(ref_alpha.getbbox())
    ref = rendered(frame(solid_mask(Image.merge("RGBA",(ref_alpha,ref_alpha,ref_alpha,ref_alpha))),
                         (-18,-ref_alpha.height*33/35,ref_alpha.width*33/35,ref_alpha.height*33/35),"ref"),size,feet,4)
    old_dist = dist(SHOULDER,old["fist_from_feet"])
    old_diameter = old["palm_rect_in_texture"][2]*old["rect"][2]/old_palm["image"].width
    column = round((10-old["rect"][0])*old_body["image"].width/old["rect"][2])
    alpha_column = old_body["image"].getchannel("A").crop((column,0,column+1,old_body["image"].height))
    old_width = sum(pixel>=128 for pixel in alpha_column.getdata())*old["rect"][3]/old_body["image"].height
    records = (
        ("T1 · MB-18",base,old_dist,old_diameter,old_width),
        ("Tay đè · MB-19",current,dist(SHOULDER,POSES["shot"][3][2]),FIST,SLEEVE),
        ("Hình bóng DDTank 4.1",ref,11.55,9.9,4.29),
    )
    for i,(name, image, reach, fist, width) in enumerate(records):
        x=26+i*270
        card(im,x,99,250,375)
        label(im,(x+125,111),name,21,anchor="mt")
        paste(im,image,(x,130))
        label(im,(x+12,385),f"Vai → nắm  {reach:.2f} px · {reach/H:.3f} H",17,MUTED)
        label(im,(x+12,410),f"Nắm  {fist:.2f} px · {fist/H:.3f} H",17,MUTED)
        label(im,(x+12,435),f"Cẳng tay  {width:.2f} px · {width/H:.3f} H" if width else "Cẳng tay mảnh · tờ T1",17,MUTED)
    im.save(OUT/"a/01-ti-le.png")


def arm_sheet(data):
    im = sheet(1390,524,"MB-19 · Khung tay đè","Tay xa và tay gần dùng chung. Vải ba sắc xám, nắm hiện theo bảng màu da.")
    for j,action in enumerate(("shot","throw")):
        label(im,(24,113+j*200),"Bắn" if action=="shot" else "Ném",23)
        for i,pose in enumerate(data["frames"][action]):
            x,y = 108+i*126,103+j*202
            card(im,x,y,118,186)
            label(im,(x+59,y+7),pose["id"],17,anchor="mt")
            for row, side in enumerate(("far","near")):
                to = (43,40)
                tile = Image.new("RGBA",(115,69))
                for suffix in ("cloth","skin","fingers"):
                    name = "fingers" if suffix=="fingers" else side+"_"+suffix
                    if name not in pose["layers"] or (suffix=="fingers" and side=="far"):
                        continue
                    layer = pose["layers"][name]
                    img = layer["image"] if suffix=="cloth" else styled(layer["image"],name,data["palettes"]["pilot"])
                    tile.alpha_composite(rendered(layer,tile.size,to,3,img))
                paste(im,tile,(x,y+19+row*70))
            label(im,(x+59,y+167),f'{pose["ms"]} ms' if pose["ms"] else "giữ",14,MUTED,anchor="mt")
    im.save(OUT/"a/02-khung-tay.png")


def composite_sheet(data):
    keys = ["lightning","cannon","grenade","brick","boomerang","minotaur","boomerang-pow"]
    im = sheet(1850,938,"MB-19 · Dáng ngắm trên bốn bộ","Hướng phải và trái ở khung ngắm. Mốc nắm nhất quán theo cơ chế.")
    for i,key in enumerate(keys):
        x = 137+i*242
        label(im,(x+117,106),data["weapons"][key]["name"],19,anchor="mt")
        for j,costume in enumerate(BODIES):
            y = 138+j*196
            if not i:
                label(im,(18,y+70),["Ma-nơ-canh","Phi công","Nhẫn Giả Gió","Nữ · F2/T1"][j],18)
            card(im,x,y,232,180)
            for facing, fx in ((-1,75),(1,157)):
                tile = assembly(data,costume,key,aim(data,key),(232,165),(fx,131),1.7,facing,pow_mode=key.endswith("-pow"))
                paste(im,tile,(x,y))
    im.save(OUT/"a/03-ghep.png")


def timeline(data, keys, path, title, fold=False):
    width = 1560 if data["weapons"][keys[0][0]]["action"] == "throw" else 1295
    im = sheet(width,587 if fold else 477,title,
               "Nhịp đầu theo thời lượng khung. Ngắm, đạn bay được minh họa bằng một khung giữ.")
    animations = []
    for row,(key,pow_mode) in enumerate(keys):
        weapon = data["weapons"][key]
        seq = data["frames"][weapon["action"]]
        frames = []
        y = 114+row*(111 if fold else 171)
        label(im,(22,y-13),weapon["name"] + (" · Pow" if pow_mode and not key.endswith("-pow") else ""),19)
        for i,pose in enumerate(seq):
            x = 208+i*133
            card(im,x,y-8,128,101 if fold else 145)
            scale = 1.55 if fold else 1.7
            costume = "ninja" if fold and row > 1 else "pilot"
            tile = assembly(data,costume,key,pose,(128,113),(48,83),scale,pow_mode=pow_mode)
            paste(im,tile,(x,y-5))
            label(im,(x+64,y+(86 if fold else 111)),pose["id"],16,anchor="mt")
            if not fold:
                label(im,(x+64,y+132),f'{pose["ms"]} ms' if pose["ms"] else "giữ",14,MUTED,anchor="mt")
            gif = sheet(530,240,title.split("·")[-1].strip(),"")
            label(gif,(20,173),pose["id"],24)
            label(gif,(20,204),"Pow" if pow_mode else "Thường",17,MUTED)
            paste(gif,assembly(data,costume,key,pose,(390,210),(165,161),3.3,pow_mode=pow_mode),(124,12))
            frames.append((gif,pose["ms"] or (760 if pose["id"]=="ngam" else 330)))
        animations.extend(frames)
    im.save(path.with_suffix(".png"))
    if not fold:
        first,*other = [frame for frame,_ in animations]
        first.save(path.with_suffix(".gif"), save_all=True,append_images=other,loop=0,
                   duration=[duration for _,duration in animations],disposal=2)


def concept(data):
    (OUT/"a").mkdir(parents=True, exist_ok=True)
    ratio(data)
    arm_sheet(data)
    composite_sheet(data)
    timeline(data,[("cannon",False),("cannon",True)],OUT/"a/04-nhip-phao","MB-19 · Pháo · Rút, lấy đà, ném")
    timeline(data,[("lightning",False),("lightning",True)],OUT/"a/05-nhip-sam-set","MB-19 · Sấm Sét · Rút, giật, chớp nòng")
    timeline(data,[("boomerang",False),("boomerang-pow",True),("minotaur",False),("minotaur-pow",True)],
             OUT/"a/06-boomerang-minotaur","MB-19 · Boomerang bung cánh và Minotaur giơ búa",True)
    dump(OUT/"a/khung-tay.json",{"H":H,"units":"px ở 960×540; gốc chân; Y đi xuống; quay phải",
                               "shoulder":SHOULDER,"throw_release":RELEASE,"fist":FIST,"forearm":SLEEVE,
                               "frames":serializable(data["frames"])})
    dump(OUT/"a/bang-mau.json",data["palettes"])


def serializable(value):
    if isinstance(value, dict):
        return {key:serializable(val) for key,val in value.items() if key not in ("image","path","preview_head")}
    if isinstance(value, list):
        return [serializable(val) for val in value]
    return value


def export(data):
    dest = OUT/"b"
    (dest/"sprite").mkdir(parents=True, exist_ok=True)
    written = set()
    def write(value):
        if isinstance(value, dict):
            if "image" in value:
                if value["file"] not in written:
                    path = dest/value["file"]
                    if "path" in value:
                        shutil.copyfile(value["path"],path)
                    else:
                        value["image"].save(path)
                    written.add(value["file"])
                return
            for key,val in value.items():
                if key != "preview_head":
                    write(val)
        elif isinstance(value,list):
            for val in value:
                write(val)
    write(data)
    dump(dest/"than-tay.json",serializable(data))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage",choices=("a","b"))
    stage = parser.parse_args().stage
    data = {"h":H,"fist":FIST,"forearm":SLEEVE,"throw_release":RELEASE,
            "bodies":bodies(),"frames":arms(),"palettes":palette_data(),"weapons":weapons(),"effects":fx_art()}
    if stage == "a":
        concept(data)
    else:
        export(data)


if __name__ == "__main__":
    main()
