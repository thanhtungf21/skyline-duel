"""Dựng tài sản nháp và bảng thử cổng B bằng Pillow. Ảnh trận do Godot xuất."""
import csv
import json
import runpy
import sys
from math import atan2, floor, radians, sqrt
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

OUT = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
P2 = runpy.run_path(str(OUT.parent / "a-p2/dung-p2.py"))
A = P2["a"]
K = A.CANVAS_K
T1 = P2["T1"]
FIT_DATA = json.loads((A.FIT / "fit.json").read_text())
FIT = FIT_DATA["canvases"]
DRAFT = OUT / "sprite"
PALETTES = {
    "mannequin": ("#505050", "#909090", "#767676", "#b0b0b0", "#b4b4b4", "#898989", "#a7a7a7", "#828282", "#d3d3d3"),
    "pilot": ("#08243b", "#17738b", "#0c546c", "#3194a7", "#f9e4ba", "#d6b88e", "#f8b795", "#d3896b", "#ffcfad"),
    "ninja": ("#0a151f", "#373655", "#272740", "#54526d", "#f7ddba", "#cda780", "#f8b795", "#d3896b", "#ffcfad"),
}
SOURCES = {"mannequin": None, "pilot": "body", "ninja": "body_ninja"}
THROW_CHOICES = {
    # P2's projectile artwork is reused as the source for each size comparison.
    "dart": (1.5, (25, 31), 0),
    "brick": (2, (15, 22), 0),
    "medicine": (2, (30, 31), 0),
    "arsenal": (2, (15, 37), 0),
    "fruit": (2, (15, 37), 0),
}


def pair(value):
    return [round(v, 6) for v in value]


def rect_at(origin, size, feet, scale):
    return [
        *(round(v * scale, 6) for v in A.delta(origin, feet)),
        *(round(v * scale, 6) for v in size),
    ]


def write_texture(name, image, origin, feet, k):
    # Keep the atlas crop origin for all three character sheets. Empty margin
    # to the right is reserved for the new hand.
    image.save(DRAFT / (name + ".png"))
    return {"file": "sprite/" + name + ".png", "rect": rect_at(origin, image.size, feet, k)}


def png_box(mask):
    bounds = mask.getbbox()
    if bounds is None:
        raise ValueError("Mặt nạ trống")
    return bounds


def joint_art(size, feet, k, palette, shoulder, fist, *, far=False):
    outline, cloth, shade, light, cuff, cuff_shade, skin, skin_shade, skin_light = palette
    _, elbow, wrist, fist = A.joints(T1, shoulder, fist)
    layer = Image.new("RGBA", size)
    palm = Image.new("L", size)
    fingers = Image.new("RGBA", size)
    draw = ImageDraw.Draw(layer)

    def px(v):
        return tuple(round(x) for x in A.move(feet, v, 1 / k))

    def limb(points, color, width):
        points = list(map(px, points))
        width = round(width / k)
        draw.line(points, fill=color, width=width, joint="curve")
        for x, y in points:
            r = width / 2
            draw.ellipse((x - r, y - r, x + r, y + r), fill=color)

    # Draw a continuous sleeve along the T1 joints. The inner shadow follows
    # the underside and the crease ends before the cuff.
    end = A.move(wrist, A.delta(fist, wrist), 0.16)
    width = 4.2 if far else 5.1
    limb((shoulder, elbow, end), outline, width)
    limb((shoulder, elbow, end), shade, width - 0.78)
    edge = tuple(A.move(point, (0, -0.38)) for point in (shoulder, elbow, end))
    limb(edge, cloth, width - 1.5)
    draw.line([px(A.move(shoulder, (0.4, -1.3))), px(A.move(elbow, (0, -1.15)))],
              light, width=max(1, round(.38 / k)))
    draw.line([px(A.move(elbow, (-.45, .25))), px(A.move(elbow, (.3, 1.45)))],
              shade, width=max(1, round(.42 / k)))

    turn = atan2(*reversed(A.delta(fist, wrist)))

    def hand_point(v):
        return px(A.move(fist, A.rotated(v, turn), T1.diameter / 6.88))

    def poly(canvas, points, fill):
        canvas.polygon([hand_point(p) for p in points], fill=fill)

    def trace(canvas, points, color, width=.28):
        canvas.line([hand_point(p) for p in points], fill=color, width=max(1, round(width / k)), joint="curve")

    poly(draw, [(-4.4, -1.9), (-2.8, -2.2), (-2.4, 2.1), (-4.2, 2.0)], outline)
    poly(draw, [(-4, -1.52), (-3.0, -1.76), (-2.8, 1.65), (-3.9, 1.6)], cuff_shade)
    poly(draw, [(-4, -1.52), (-3.0, -1.76), (-2.9, .75), (-3.9, .87)], cuff)

    # Closed hand with a rounded thumb on top and curled fingers toward the
    # grip. The independent silhouette is also the measurement source.
    shape = [(-3.2, -1.55), (-2.5, -2.42), (-1.05, -3.08), (.75, -3.38),
             (2.15, -2.85), (3.05, -1.92), (3.4, -.7), (3.24, .34), (3.37, 1.11),
             (2.92, 2.0), (2.86, 2.51), (1.82, 3.24), (.6, 3.5), (-.72, 3.16),
             (-2.05, 2.46), (-2.86, 1.65), (-3.36, .48)]
    poly(ImageDraw.Draw(palm), shape, 255)
    poly(draw, shape, outline)
    inner = [(x * .88, y * .87) for x, y in shape]
    poly(draw, inner, skin_shade)
    poly(draw, [(x * .86, y * .74 - .36) for x, y in shape], skin)
    trace(draw, [(-1.7, -1.7), (-.65, -2.35), (.65, -2.55), (1.46, -2.18)], skin_light)
    trace(draw, [(.95, -.6), (2.15, -.14), (2.9, .5)], skin_shade)
    trace(draw, [(.79, .72), (2.05, 1.2), (2.65, 1.7)], skin_shade)
    trace(draw, [(.52, 1.83), (1.55, 2.2), (2.03, 2.69)], skin_shade)

    # The thumb and two curled fingertips sit in front of the weapon,
    # exposing more surface than drawing the entire glove in front.
    over = ImageDraw.Draw(fingers)
    poly(over, [(-2.8, -1.48), (-2.05, -2.44), (-.9, -2.82), (.42, -2.47),
                (1.05, -1.54), (.62, -.76), (-.6, -.65), (-1.5, -.99)], outline)
    poly(over, [(-2.32, -1.49), (-1.87, -2.1), (-.92, -2.53), (.23, -2.16),
                (.68, -1.55), (.45, -1.08), (-.57, -.96), (-1.38, -1.3)], skin)
    poly(over, [(-1.56, 1.15), (-.48, .77), (.86, 1.06), (2.55, 1.79), (2.43, 2.47),
                (1.61, 3.06), (.48, 3.16), (-.54, 2.91), (-1.47, 2.24)], outline)
    poly(over, [(-1.24, 1.42), (-.48, 1.12), (.74, 1.38), (2.22, 1.96), (2.11, 2.31),
                (1.49, 2.72), (.48, 2.85), (-.44, 2.62), (-1.18, 2.06)], skin)
    trace(over, [(.24, 1.69), (.93, 1.97), (1.56, 2.44)], skin_shade)
    return layer, palm, fingers


def fit_source(costume, pose):
    config = FIT[pose]
    size = tuple(config["size"])
    if costume == "mannequin":
        return A.read(A.FIT / config["mannequin"]).copy()
    stem = SOURCES[costume]
    suffix = "hold" if pose == "body_hold" else "ground"
    sheet = A.read(A.BODY / (stem + "_" + suffix + ".png"))
    sheet = sheet.resize((sheet.width * 2, sheet.height * 2), Image.Resampling.NEAREST)
    origin = A.delta(FIT_DATA["sheets"][suffix]["origin"], config["sheet_offset"])
    canvas = Image.new("RGBA", size)
    canvas.alpha_composite(sheet, tuple(map(int, origin)))
    if suffix == "ground":
        x, y, w, h = map(int, config["frames"][0])
        frame = canvas.crop((x, y, x + w, y + h))
        canvas = Image.new("RGBA", size)
        canvas.paste(frame, (x, y))
    return canvas


def measure_palm(mask, origin, feet, k):
    left, top, right, bottom = png_box(mask)
    center = ((left + right) / 2, (top + bottom) / 2)
    return {
        "fist_in_texture": pair(A.delta(center, origin)),
        "fist_from_feet": pair(A.move((0, 0), A.delta(center, feet), k)),
        "palm_rect_in_texture": [left - origin[0], top - origin[1], right - left, bottom - top],
    }


def bodies():
    result = {}
    hold_origin = tuple(A.delta(FIT_DATA["sheets"]["hold"]["origin"], FIT["body_hold"]["sheet_offset"]))
    for costume, palette in PALETTES.items():
        source = fit_source(costume, "body_hold")
        # Retain the first torso frame, including the shoulder decoration.
        # Keep the mannequin head on the fit preview; the render composes heads separately.
        cut = (int(hold_origin[0]), int(hold_origin[1]), 1010, 1126)
        frame = tuple(map(int, FIT["body_hold"]["frames"][0]))
        torso_box = (frame[0], frame[1], frame[0] + frame[2], frame[1] + frame[3])
        torso = Image.new("RGBA", source.size)
        torso.paste(source.crop(torso_box), torso_box[:2])
        if costume == "mannequin":
            torso.putalpha(ImageChops.subtract(torso.getchannel("A"), A.MASK))
        entry = {}
        for pose, key in (("gun", "cannon"), ("throw", "dart")):
            sleeve, palm, fingers = joint_art(source.size, A.HOLD_FEET, K, palette,
                                               A.MANNEQUIN_SHOULDER, P2["fist"](key))
            # The upper contour and badge/collar of the old shoulder win at
            # the seam. Only the near sleeve emerges forward from this seam.
            protect = Image.new("L", source.size)
            ImageDraw.Draw(protect).polygon([(0, 0), (780, 0), (780, 898), (590, 935),
                                              (575, 967), (552, 993), (0, 993)], fill=255)
            protect = ImageChops.multiply(protect, torso.getchannel("A"))
            sleeve.putalpha(ImageChops.subtract(sleeve.getchannel("A"), protect))
            body = Image.alpha_composite(torso, sleeve)
            name = f"{costume}-{pose}"
            info = write_texture(name, body.crop(cut), hold_origin, A.HOLD_FEET, K)
            info["fingers"] = write_texture(name + "-fingers", fingers.crop(cut), hold_origin, A.HOLD_FEET, K)
            info["palm"] = write_texture(name + "-palm", palm.crop(cut), hold_origin, A.HOLD_FEET, K)
            info.update(measure_palm(palm, hold_origin, A.HOLD_FEET, K))
            info["crop_origin"] = FIT_DATA["sheets"]["hold"]["origin"]
            info["fit_origin"] = hold_origin
            if costume == "mannequin":
                head = source.copy()
                head.putalpha(ImageChops.multiply(source.getchannel("A"), A.MASK))
                info["head"] = write_texture("mannequin-hold-head", head, (0, 0), A.HOLD_FEET, K)
            entry[pose] = info
        entry["prone"] = prone(costume, palette)
        result[costume] = entry
    return result


def prone(costume, palette):
    source = fit_source(costume, "body_ground_0")
    config = FIT["body_ground_0"]
    ground_k = 81 * .75 * .24 / (519 - 271)
    feet = (config["neck"][0] - 4 / ground_k, 855)
    zone = Image.open(A.FIT / config["head_zone"]).convert("L")
    # Trace the old hands and sleeves from the first ground frame, leaving
    # the boot, trousers, badge and collar. The neckline is masked separately.
    erase = Image.new("L", source.size)
    ImageDraw.Draw(erase).polygon([(344, 900), (344, 788), (366, 758), (397, 741),
                                  (426, 760), (454, 728), (456, 693), (475, 685),
                                  (534, 724), (760, 737), (759, 900)], fill=255)
    erase = ImageChops.subtract(erase, zone) if costume == "mannequin" else erase
    source.putalpha(ImageChops.subtract(source.getchannel("A"), erase))
    entry = {}
    for name, start, end in (
        ("far", (418, 705), (579, 713)), ("near", (348, 709), (499, 713))
    ):
        shoulder, fist = [tuple(x * ground_k for x in A.delta(v, feet)) for v in (start, end)]
        layer, palm, _ = joint_art(source.size, feet, ground_k, palette, shoulder, fist, far=name == "far")
        source.alpha_composite(layer)
        entry[name] = measure_palm(palm, (0, 0), feet, ground_k)
    if costume == "mannequin":
        original = A.read(A.FIT / config["mannequin"]).copy()
        original.putalpha(ImageChops.multiply(original.getchannel("A"), zone))
        source.alpha_composite(original)
    entry.update(write_texture(costume + "-prone", source, (0, 0), feet, ground_k))
    return entry


def measure_pose(image, grip, scale, angle, fist, facing, zoom):
    layer = A.on_canvas(image, A.layer_size(zoom), grip, A.point(fist, zoom),
                        scale * zoom, -radians(angle))
    mask = A.head_mask(zoom)
    if facing < 0:
        layer, mask = ImageOps.mirror(layer), ImageOps.mirror(mask)
    x0, y0, x1, y1 = png_box(layer.getchannel("A"))
    return A.count_overlap(layer, mask), (x1 - x0) / zoom, (y1 - y0) / zoom, round(y1 / zoom - A.FEET[1], 4)


def trials(writer, key, trial, image, grip, scale, angle, tip):
    fist = P2["fist"](key)
    muzzle = A.move(fist, A.rotated(A.delta(tip, grip), -radians(angle)), scale) if tip else (31, -17)
    clear = True
    for facing in (1, -1):
        for zoom in (1, 4):
            head, width, height, floor = measure_pose(image, grip, scale, angle, fist, facing, zoom)
            writer.writerow([key, trial, angle, *pair(grip), facing, zoom, head, width, height, floor,
                             *pair((muzzle[0] * facing, muzzle[1]))])
            clear &= head == 0
    return clear, pair(muzzle)


def collision_bounds(image, grip, scale, angle, fist):
    # Use a conservative bound for screen-edge and HP avoidance in the
    # capture preview. Godot renders independent alpha passes for measurement.
    bbox = png_box(image.getchannel("A"))
    points = [
        A.move(fist, A.rotated(A.delta((x, y), grip), -radians(angle)), scale)
        for x in (bbox[0], bbox[2]) for y in (bbox[1], bbox[3])
    ]
    left, right = min(p[0] for p in points), max(p[0] for p in points)
    top, bottom = min(p[1] for p in points), max(p[1] for p in points)
    return pair((left, top, right - left, bottom - top))


def weapons():
    result = {}
    with (OUT / "thu-hinh-hoc.csv").open("w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["weapon", "trial", "fixed_angle", "grip_u", "grip_v", "facing", "grid",
                         "head_px", "width_at_960", "height_at_960", "bottom_below_feet_at_960",
                         "muzzle_x_at_960", "muzzle_y_at_960"])
        for key in P2["LABEL"]:
            image, grip, scale, tip = P2["sprite"](key)
            angle = P2["POSE"][key]
            if not P2["is_gun"](key):
                tip = None
            if key == "cannon":
                successes = {}
                for trial_angle in (8, 9, 10):
                    for back, down in ((0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 1), (1, 2), (2, 2)):
                        # Offset of the whole gun in its unrotated local frame.
                        candidate = A.move(grip, (back, -down), 1 / scale)
                        label = f"back={back},down={down}"
                        clear, _ = trials(writer, key, label, image, candidate, scale, trial_angle, tip)
                        successes[(trial_angle, back, down)] = clear
                if successes[(9, 0, 1)]:
                    angle = 9
                    grip = A.move(grip, (0, -1), 1 / scale)
            if key in THROW_CHOICES:
                for factor in (1, 1.5, 2):
                    trials(writer, key, f"A-grip x{factor}", image, grip, scale * factor, angle, tip)
                factor, grip, angle = THROW_CHOICES[key]
                scale *= factor
            clear, muzzle = trials(writer, key, "selected", image, grip, scale, angle, tip)
            if not clear:
                raise ValueError(f"{key}: dáng chọn chồng vùng đầu")
            image.save(DRAFT / f"weapon-{key}.png")
            result[key] = {"name": P2["LABEL"][key], "file": f"sprite/weapon-{key}.png",
                           "angle": angle, "grip": pair(grip), "scale": scale, "muzzle": muzzle,
                           "fist": pair(P2["fist"](key)), "gun": P2["is_gun"](key),
                           "bounds": collision_bounds(image, grip, scale, angle, P2["fist"](key))}
            if tip:
                result[key]["tip"] = pair(tip)
    return result


def body_sheet(data):
    page = Image.new("RGB", (1170, 645), "#9da7b3")
    titles = {"mannequin": "Ma-nơ-canh", "pilot": "Phi công", "ninja": "Nhẫn Giả Gió"}
    poses = {"gun": "Cầm súng", "throw": "Cầm vật ném", "prone": "Nằm chống cằm"}
    for column, (costume, frames) in enumerate(data.items()):
        for row, (pose, entry) in enumerate(frames.items()):
            image = Image.open(OUT / entry["file"]).convert("RGBA")
            if "head" in entry:
                head = Image.open(OUT / entry["head"]["file"]).convert("RGBA")
                head.alpha_composite(image, tuple(map(int, entry["fit_origin"])))
                image = head
            image = image.crop(png_box(image.getchannel("A")))
            k = K if pose != "prone" else 81 * .75 * .24 / (519 - 271)
            image = image.resize(tuple(round(v * k * 3.5) for v in image.size), Image.Resampling.LANCZOS)
            x, y = 24 + column * 380, 16 + row * 210
            ImageDraw.Draw(page).text((x, y), titles[costume] + " · " + poses[pose],
                                      fill="#17263c", font=A.font(21, True))
            page.paste(image, (x, y + 187 - image.height), image)
    page.save(OUT / "doi-chieu-tay.png")


def throw_sheet(weapons):
    # Source art only. These columns make the proposed size legible without
    # pretending to be game screenshots.
    page = Image.new("RGB", (870, 390), "#223648")
    draw = ImageDraw.Draw(page)
    columns = (259, 399, 539, 689, 799)
    for x, label in zip(columns, ("A ×1", "A ×1,5", "A ×2", "Chọn 960", "Chọn 640")):
        draw.text((x, 18), label, fill="#fff4da", font=A.font(17, True), anchor="ma")
    for index, key in enumerate(THROW_CHOICES):
        image, grip, k, _ = P2["sprite"](key)
        pose = weapons[key]
        y = 76 + index * 64
        draw.text((24, y), pose["name"], fill="#fff4da", font=A.font(18, True), anchor="lm")
        for x, scale in zip(columns[:3], (1, 1.5, 2)):
            sample = A.on_canvas(image, (130, 62), grip, (46, 31), k * scale * 3)
            page.paste(sample, (x - 65, y - 31), sample)
        for x, scale in zip(columns[3:], (1, 2 / 3)):
            sample = A.on_canvas(image, (68, 32), pose["grip"], (18, 16),
                                 pose["scale"] * scale, -radians(pose["angle"]))
            page.paste(sample, (x - 34, y - 16), sample)
    page.save(OUT / "co-vat-nem.png")


def muzzle_preflight(weapons):
    # Sample eight world pixels along the 45° exit ray on a finer image grid.
    # This warns of an enclosed lip before Godot. The acceptance check is the
    # real 20-step flight on the native Godot raster.
    zoom = 12
    with (OUT / "tia-ra-nong-nhap.csv").open("w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(["weapon", "muzzle_x", "height_at_960", "ray_solid_length_at_960"])
        for key, pose in weapons.items():
            if not pose["gun"]:
                continue
            image, *_ = P2["sprite"](key)
            layer = A.on_canvas(image, A.layer_size(zoom), pose["grip"], A.point(pose["fist"], zoom),
                                pose["scale"] * zoom, -radians(pose["angle"]))
            alpha = layer.getchannel("A")
            x, y = A.point(pose["muzzle"], zoom)
            solid = sum(alpha.getpixel((floor(x + i / sqrt(2)), floor(y - i / sqrt(2)))) > 0
                        for i in range(1, 8 * zoom + 1))
            writer.writerow([key, pose["muzzle"][0], -pose["muzzle"][1], round(solid / zoom, 4)])


def main():
    DRAFT.mkdir(exist_ok=True)
    data = {"bodies": bodies(), "weapons": weapons()}
    body_sheet(data["bodies"])
    throw_sheet(data["weapons"])
    muzzle_preflight(data["weapons"])
    zone = Image.new("RGBA", A.MASK.size, "white")
    zone.putalpha(A.MASK)
    zone.save(DRAFT / "hold-head-zone.png")
    data["head_zone"] = {"file": "sprite/hold-head-zone.png",
                         "rect": rect_at((0, 0), A.MASK.size, A.HOLD_FEET, K)}
    (OUT / "than-cam.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
