"""Dựng sprite B2 và đo sơ bộ bằng Pillow. Chạy từ bất kỳ thư mục nào."""

import json
import runpy
import shutil
from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

OUT = Path(__file__).resolve().parent
B1 = OUT.parent / "b"
SOURCE = runpy.run_path(str(B1 / "dung-nhap.py"))
A, K = SOURCE["A"], SOURCE["K"]
P2, FIT = SOURCE["P2"], SOURCE["FIT"]
WEAPONS = {"cannon": 2.05, "grenade": 4.30, "lightning": 2.30}
POWERS = {15: .59, 45: .26, 78: .26}
DRAFT = OUT / "sprite"
RIG_FIT = A.WEAPON_FIT


def read(frame):
    with Image.open(OUT / frame["file"]) as image:
        return image.convert("RGBA")


def write(name, image, rect):
    path = f"sprite/{name}.png"
    image.save(OUT / path)
    return {"file": path, "rect": rect}


def curve(start, control1, control2, end):
    return [
        tuple(round((1-t)**3 * a + 3*(1-t)**2*t*b + 3*(1-t)*t*t*c + t**3*d)
              for a, b, c, d in zip(start, control1, control2, end))
        for t in (i / 24 for i in range(25))
    ]


def sleeve_cutout(costume, pose, frame):
    # Repaint the sleeve over the original torso. The open edge is on the
    # shoulder interior, so only the exposed silhouette receives an outline.
    original = read(frame)
    torso = SOURCE["fit_source"](costume, "body_hold")
    frame_x, frame_y, frame_w, frame_h = map(int, FIT["body_hold"]["frames"][0])
    full = Image.new("RGBA", torso.size)
    torso_box = (frame_x, frame_y, frame_x + frame_w, frame_y + frame_h)
    full.paste(torso.crop(torso_box), torso_box[:2])
    if costume == "mannequin":
        full.putalpha(ImageChops.subtract(full.getchannel("A"), A.MASK))

    origin_x, origin_y = frame["fit_origin"]
    crop = (origin_x, origin_y, origin_x + original.width, origin_y + original.height)
    outline, cloth, shade, light = SOURCE["PALETTES"][costume][:4]
    _, _, wrist, fist = A.joints(SOURCE["T1"], A.MANNEQUIN_SHOULDER, P2["fist"](
        "cannon" if pose == "gun" else "dart"))
    wx, wy = (round(v) for v in A.move(A.HOLD_FEET, wrist, 1 / K))
    fold = 1008 if pose == "gun" else 1025
    top = curve((522, 943), (600, 934), (646, 967), (709, fold - 61))
    top += curve(top[-1], (758, fold - 62), (wx - 32, wy - 48), (wx + 29, wy - 48))
    bottom = curve((wx + 29, wy + 50), (wx - 56, wy + 57), (750, fold + 30), (703, fold + 31))
    bottom += curve(bottom[-1], (650, fold + 28), (620, 1043), (564, 1031))

    sleeve = Image.new("RGBA", full.size)
    draw = ImageDraw.Draw(sleeve)
    draw.polygon(top + bottom, fill=cloth)
    shade_edge = curve((530, 993), (610, 985), (647, fold - 1), (704, fold + 7))
    shade_edge += curve(shade_edge[-1], (751, fold + 12), (wx - 39, wy + 23), (wx + 29, wy + 20))
    draw.polygon(shade_edge + bottom, fill=shade)
    draw.line(top[9:] + bottom[:-12], fill=outline, width=16, joint="curve")
    draw.line(curve((591, 953), (626, 951), (647, 961), (674, fold - 47)),
              fill=light, width=8)
    draw.line(curve((683, fold - 16), (685, fold - 2), (699, fold + 7), (713, fold + 11)),
              fill=shade, width=10)

    # Taper the new paint into the old shoulder. Protect badge, collar, and
    # neck, while removing the dark ring anywhere the new sleeve leaves it.
    paint = Image.new("L", full.size)
    ImageDraw.Draw(paint).polygon([(521, 990), (557, 966), (611, 966), (633, 944),
                                  (657, 930), (895, 826), (960, 1100), (535, 1095)], fill=255)
    paint = paint.filter(ImageFilter.GaussianBlur(13))
    # Outside the underlying torso the new silhouette needs an opaque edge.
    painted_alpha = ImageChops.multiply(sleeve.getchannel("A"), paint)
    sleeve.putalpha(painted_alpha)
    full.alpha_composite(sleeve)
    # Preserve the B1 cuff and hand, including their exact position and pixels.
    cuff_end = Image.new("L", full.size)
    ImageDraw.Draw(cuff_end).polygon([(wx - 10, wy - 62), (1010, 810), (1010, 1126),
                                     (wx - 25, wy + 70)], fill=255)
    cuff_alpha = cuff_end.crop(crop)
    revised = Image.composite(original, full.crop(crop), cuff_alpha)
    revised.save(OUT / frame["file"])
    # B1 wrote grayscale. Godot loads that PNG with an opaque alpha
    # channel, so explicitly move luminance into alpha for the palm pass.
    with Image.open(OUT / frame["palm"]["file"]) as source:
        palm = source.convert("L")
    mask_image(palm).save(OUT / frame["palm"]["file"])
    model_feet = tuple(v - u for v, u in zip(A.HOLD_FEET, (origin_x, origin_y)))
    frame.update(SOURCE["measure_palm"](palm, (0, 0), model_feet, K))


def mask_image(mask):
    result = Image.new("RGBA", mask.size, "white")
    result.putalpha(mask)
    return result


def prone_masks(data):
    config = FIT["body_ground_0"]
    scale = 81 * .75 * .24 / (519 - 271)
    feet = (config["neck"][0] - 4 / scale, 855)
    zone = Image.open(A.FIT / config["head_zone"]).convert("L")
    rect = SOURCE["rect_at"]((0, 0), zone.size, feet, scale)
    data["prone_zone"] = write("prone-head-zone", mask_image(zone), rect)
    for costume, poses in data["bodies"].items():
        frame = poses["prone"]
        palette = SOURCE["PALETTES"][costume]
        if costume == "mannequin":
            # The fit mannequin is a separate head over the ground torso.
            # Read its head from the full source, outside the cropped frame.
            original = A.read(A.FIT / config["mannequin"]).copy()
            original.putalpha(ImageChops.multiply(original.getchannel("A"), zone))
            frame["head"] = write("mannequin-prone-head", original, rect)
            frame["fit_origin"] = [0, 0]
            body = read(frame)
            body.putalpha(ImageChops.subtract(body.getchannel("A"), original.getchannel("A")))
            body.save(OUT / frame["file"])
        for name, start, end in (("far", (418, 705), (579, 713)), ("near", (348, 709), (499, 713))):
            shoulder, fist = [tuple(v * scale for v in A.delta(point, feet)) for point in (start, end)]
            _, mask, _ = SOURCE["joint_art"](zone.size, feet, scale, palette, shoulder, fist, far=name == "far")
            frame[name]["mask"] = write(f"{costume}-prone-{name}", mask_image(mask), rect)

    # Keep the game's back mount, angle, sprite size and flip. Bake the part
    # hidden by the head into the preview layer so it stays clear of the zone.
    # This is the 16× raster of the fit zone, expanded for texture filtering.
    zoom = 16
    origin = (40, 48)
    size = (640, 800)
    at = tuple(v * zoom for v in origin)
    clip = A.affine(zone, size, feet, at, scale * zoom, resample=Image.Resampling.NEAREST)
    ninja_clip = clip.copy()
    # Trace the rear contour of Ninja hair from the B1 Godot sheet. Its
    # silhouette reaches behind the bald fit zone around the weapon mount.
    hair = [(-16, -35), (-17, -31), (-17, -26), (-16, -23), (-14, -20),
            (-13, -18), (-11, -16), (-8, -14), (-6, -11), (2, -10), (2, -35)]
    ImageDraw.Draw(ninja_clip).polygon([A.move(at, point, zoom) for point in hair], fill=255)
    clips = {"base": clip.filter(ImageFilter.MaxFilter(49)),
             "ninja": ninja_clip.filter(ImageFilter.MaxFilter(49))}
    for key, weapon in data["weapons"].items():
        fit = RIG_FIT[key]
        mount = A.move((-13 * .75 - 1.5, -18.5 * .75 - 1.9), fit["mount_shift"])
        sprite = read(weapon)
        visual_scale = fit.get("size", 28) / max(sprite.size)
        flipped = fit.get("carry_flip", False)
        if flipped:
            sprite = ImageOps.flip(sprite)
        anchor = (sprite.width * .5, sprite.height * (.45 if flipped else .55))
        layer = A.affine(sprite, size, anchor, A.move(at, mount, zoom), visual_scale * zoom,
                         fit["mount_turn"], resample=Image.Resampling.BILINEAR)
        weapon["back"] = {}
        for name, mask in clips.items():
            clipped = layer.copy()
            clipped.putalpha(ImageChops.subtract(layer.getchannel("A"), mask))
            left, top, right, bottom = clipped.getchannel("A").getbbox()
            weapon["back"][name] = write(f"weapon-{key}-back-{name}", clipped.crop((left, top, right, bottom)),
                                        [left / zoom - origin[0], top / zoom - origin[1],
                                         (right - left) / zoom, (bottom - top) / zoom])
        weapon["back_mount"] = list(mount)
        weapon["back_angle_rad"] = fit["mount_turn"]


def flight(origin, angle, power):
    """Chép công thức bước bay hiện hành để kiểm sơ bộ trước lượt Godot."""
    x, y = origin
    vx = int(cos(radians(angle)) * 2000 * power)
    vy = int(-sin(radians(angle)) * 2000 * power)
    yield x, y
    for _ in range(20):
        vx += -vx * .2 * .04
        vy += (700 - vy * .2) * .04
        x += vx * .04
        y += vy * .04
        yield x, y


def launch_checks(weapons):
    measure = runpy.run_path(str(OUT / "do-ingame.py"))
    rows = []
    for key, data in weapons.items():
        image = read(data)
        turn = -radians(data["angle"])
        for zoom in (1, 2/3, 4, 12):
            for facing in (1, -1):
                feet = (60, 60)
                size = (round(120 * zoom), round(64 * zoom))
                pivot = A.move(feet, data["fist"])
                weapon = A.affine(image.getchannel("A"), size, data["grip"], tuple(v*zoom for v in pivot),
                                  data["scale"]*zoom, turn, resample=Image.Resampling.BILINEAR)
                if facing == -1:
                    weapon = ImageOps.mirror(weapon)
                for angle, power in POWERS.items():
                    points = [((feet[0] + facing*x)*zoom, (feet[1]+y)*zoom)
                              for x, y in flight(data["muzzle"], angle, power)]
                    contact, reentry, ground, _ = measure["path_contacts"](points, mask_image(weapon), feet[1]*zoom)
                    rows.append({"weapon": key, "facing": facing, "scale": round(zoom, 4), "angle": angle,
                                 "power": power, "weapon_px": contact, "reentry_px": reentry, "ground_steps": ground,
                                 "lip_gap_render_px": measure["lip_gap"](weapon, points[0], data["angle"], facing, zoom)})
    measure["save_csv"](OUT, "tia-ra-nong-nhap.csv", rows)
    if any(row["weapon_px"] or row["ground_steps"] for row in rows):
        print("Có tia còn chạm trong thử nghiệm Pillow. Xem tia-ra-nong-nhap.csv.")


def draft_overlaps(data):
    # The fit zones are rasterized separately from the sprites, as in the
    # capture. The live outfit heads and guide still need the Godot pass.
    measure = runpy.run_path(str(OUT / "do-ingame.py"))
    rows = []
    for zoom in (2/3, 1, 4):
        size = (round(120 * zoom), round(84 * zoom))
        feet = (60 * zoom, 72 * zoom)

        def frame_mask(frame, *, nearest=False):
            x, y, w, h = frame["rect"]
            mask = read(frame).getchannel("A")
            return A.affine(mask, size, (0, 0), A.move(feet, (x, y), zoom), w / mask.width * zoom,
                            across=h / mask.height * zoom,
                            resample=Image.Resampling.NEAREST if nearest else Image.Resampling.BILINEAR)

        hold_zone = frame_mask(data["head_zone"], nearest=True)
        prone_zone = frame_mask(data["prone_zone"], nearest=True)
        for costume, poses in data["bodies"].items():
            near = frame_mask(poses["prone"]["near"]["mask"])
            far = frame_mask(poses["prone"]["far"]["mask"])
            body = frame_mask(poses["prone"])
            for key, weapon in data["weapons"].items():
                palm = frame_mask(poses["gun"]["palm"])
                image = read(weapon).getchannel("A")
                held = A.affine(image, size, weapon["grip"], A.move(feet, weapon["fist"], zoom),
                                weapon["scale"] * zoom, -radians(weapon["angle"]),
                                resample=Image.Resampling.BILINEAR)
                back = frame_mask(weapon["back"]["ninja" if costume == "ninja" else "base"])
                for facing in (-1, 1):
                    layers = (hold_zone, held, palm, back, prone_zone, near, far, body)
                    if facing < 0:
                        layers = tuple(ImageOps.mirror(layer) for layer in layers)
                    hz, h, p, b, pz, n, f, torso = map(mask_image, layers)
                    overlap = measure["intersection"]
                    rows.append({"costume": costume, "weapon": key, "facing": facing, "grid": round(960 * zoom),
                                 "held_head_px": overlap(hz, h), "held_palm_px": overlap(p, h),
                                 "back_head_px": overlap(b, pz), "back_near_px": overlap(b, n),
                                 "back_far_px": overlap(b, f),
                                 "back_visible_px": sum(ImageChops.multiply(
                                     b.getchannel("A"), ImageChops.invert(torso.getchannel("A"))).histogram()[1:])})
    measure["save_csv"](OUT, "chong-alpha-nhap.csv", rows)


def main():
    DRAFT.mkdir(exist_ok=True)
    data = json.loads((B1 / "than-cam.json").read_text())
    data["weapons"] = {key: data["weapons"][key] for key in WEAPONS}
    for frame in [data["head_zone"], *data["weapons"].values()]:
        shutil.copyfile(B1 / frame["file"], OUT / frame["file"])
    for key, weapon in data["weapons"].items():
        distance = WEAPONS[key]
        turn = -radians(weapon["angle"])
        weapon["muzzle_b1"] = weapon["muzzle"]
        weapon["muzzle"] = SOURCE["pair"](A.move(weapon["muzzle"], (cos(turn), sin(turn)), distance))
        weapon["tip"] = SOURCE["pair"](A.move(weapon["tip"], (1, 0), distance / weapon["scale"]))
    for costume, poses in data["bodies"].items():
        for pose, frame in poses.items():
            for layer in [frame, *(frame[k] for k in ("head", "fingers", "palm") if k in frame)]:
                shutil.copyfile(B1 / layer["file"], OUT / layer["file"])
            if pose != "prone":
                sleeve_cutout(costume, pose, frame)
    prone_masks(data)
    (OUT / "than-cam.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    # Reuse the B1 contact sheet layout with the B2 output path.
    sheet = SOURCE["body_sheet"]
    sheet.__globals__["OUT"] = OUT
    sheet(data["bodies"])
    launch_checks(data["weapons"])
    draft_overlaps(data)


if __name__ == "__main__":
    main()
