"""Đo cảnh thử MB-21 B2 và ghép ảnh từ manifest do kịch bản Godot xuất."""
import argparse
import bisect
import json
import math
from functools import lru_cache
from pathlib import Path

from PIL import GifImagePlugin, Image, ImageChops, ImageDraw, ImageFont

PARTS = ("body", "head", "back", "held")
TOLERANCE = .5


@lru_cache(maxsize=140)
def pixels(path):
    with Image.open(path) as source:
        return source.convert("RGBA").getchannel("A").point(lambda a: 255 if a >= 128 else 0)


def mask(case, index, part):
    return pixels(case["dir"] / "mask" / f"{index:04d}-{part}.png")


def screen(case, point):
    view = case["close_view"]
    return tuple((coordinate - offset)*view["zoom"] for coordinate, offset in zip(point, view["origin"]))


def world(case, point):
    view = case["close_view"]
    return tuple(offset+coordinate/view["zoom"] for coordinate, offset in zip(point, view["origin"]))


def transform(shot, point):
    xx, yy, origin = shot["contact"]
    x, y = point[0]*shot["facing"], point[1]
    return tuple(o + a*x + b*y for a, b, o in zip(xx, yy, origin))


def ground(case, x):
    return min((y for left, right, y in case["ground_columns"] if left <= x < right), default=math.inf)


def solid_at(image, point):
    x, y = map(math.floor, point)
    return 0 <= x < image.width and 0 <= y < image.height and image.getpixel((x, y)) > 0


def overlap(a, b):
    return ImageChops.multiply(a, b).histogram()[255]


def result(passed, **values):
    return {"status": "pass" if passed else "fail", **values}


def ground_clearance(case):
    worst = []
    for index in sorted(set(case["probes"]) | set(case["held_probes"])):
        parts = ("held",) if index in case["held_probes"] else ("body", "back", "held")
        for part in parts:
            if part == "held" and not case["shot"]["pow"]:
                continue
            image = mask(case, index, part)
            box = image.getbbox()
            if not box:
                continue
            alpha = image.load()
            bottom = -math.inf
            point = None
            for x in range(box[0], box[2]):
                for y in range(box[3] - 1, box[1] - 1, -1):
                    if not alpha[x, y]:
                        continue
                    at = world(case, (x+.5, y+.5))
                    penetration = at[1] - ground(case, at[0])
                    if penetration > bottom:
                        bottom, point = penetration, at
                    break
            worst.append({"frame": index, "layer": part, "below_ground": round(bottom, 3), "point": point})
    maximum = max(item["below_ground"] for item in worst)
    return result(maximum <= 0, deepest=maximum,
                  failures=[entry for entry in worst if entry["below_ground"] > 0])


def launch(shot, draft):
    expected = [shot["feet"][0]+shot["facing"]*draft["launch_point"][0],
                shot["feet"][1]+draft["launch_point"][1]]
    error = math.dist(expected, shot["launch"])
    return result(error <= TOLERANCE and shot["pow"] == shot["rage_armed"],
                  expected=expected, actual=shot["launch"], error=round(error, 4),
                  visual_fist_distance=round(math.dist(shot["launch"],
                      transform(shot, draft["frames"]["nem_nha_nhom"]["near_fist"])), 4))


def frame_for_ms(case, age):
    target = age + case["release_ms"]
    return max((i for i in case["probes"] if case["frame_data"][i]["ms"] <= target), default=case["probes"][0])


def trace(shot, case):
    trajectory = shot["trajectory"][:]
    if shot["impact"] is not None:
        trajectory.append({"ms": shot["flight_end_ms"], "p": shot["impact"]})
    collisions = {}
    floor_before_30 = None
    farthest = 0.0
    for a, b in zip(trajectory, trajectory[1:]):
        distance = math.dist(a["p"], b["p"])
        count = max(1, math.ceil(distance * 4))
        for step in range(1, count+1):
            fraction = step / count
            at = tuple(start+(end-start)*fraction for start, end in zip(a["p"], b["p"]))
            age = a["ms"]+(b["ms"]-a["ms"])*fraction
            ahead = (at[0]-shot["launch"][0])*shot["facing"]
            farthest = max(farthest, ahead)
            if ahead < 30 and at[1] >= ground(case, at[0]) and floor_before_30 is None:
                floor_before_30 = at
            if ahead > 85:
                continue
            index = frame_for_ms(case, age)
            pixel = screen(case, at)
            for part in PARTS:
                if part not in collisions and solid_at(mask(case, index, part), pixel):
                    collisions[part] = {"world": at, "age_ms": round(age, 3), "sprite_frame": index}
    silhouette_hits = []
    for sample in case["projectile_probes"][str(int(shot["angle"]))]:
        bullet = pixels(case["dir"] / sample["path"])
        index = frame_for_ms(case, sample["ms"])
        parts = {part: overlap(bullet, mask(case, index, part)) for part in PARTS}
        clipped = {part: amount for part, amount in parts.items() if amount}
        if clipped:
            silhouette_hits.append({"age_ms": sample["ms"], "overlap_4x_px": clipped})
    clips_after_release = any(sample["age_ms"] > 0 for sample in silhouette_hits)
    return result(not collisions and not clips_after_release and floor_before_30 is None and farthest >= 30,
                  sprite_center_collisions=collisions, projectile_silhouette_overlap=silhouette_hits,
                  floor_before_30=floor_before_30,
                  forward_distance=round(farthest, 3), impact=shot["impact"])


def impact_comparison(shot):
    """Compare equal-age steps and resulting impacts with both original launch offsets."""
    comparisons = {}
    for name, baseline in shot["baselines"].items():
        old_positions = {sample["ms"]: sample["p"] for sample in baseline["trajectory"]}
        matching = [math.dist(sample["p"], old_positions[sample["ms"]])
                    for sample in shot["trajectory"] if sample["ms"] in old_positions]
        delta = None
        if shot["impact"] is not None and baseline["impact"] is not None:
            delta = [round(a - b, 4) for a, b in zip(shot["impact"], baseline["impact"])]
        comparisons[name] = {
            "impact": baseline["impact"], "impact_delta_world": delta,
            "impact_distance_world": round(math.hypot(*delta), 4) if delta is not None else None,
            "forward_delta_world": delta[0] * shot["facing"] if delta is not None else None,
            "impact_delta_ms": shot["flight_end_ms"] - baseline["flight_end_ms"] if delta is not None else None,
            "max_equal_age_distance_world": round(max(matching), 4),
            "paired_impacts": delta is not None,
        }
    return result(comparisons.keys() == {"v1", "mb19"} and
                  all(row["paired_impacts"] for row in comparisons.values()),
                  seat=shot["seat"], angle=shot["angle"], pow=shot["pow"],
                  impact=shot["impact"], baselines=comparisons)


def transitions(draft):
    timing = draft["timing"]["sections"]
    frames = timing["rut"] + timing["tha"] + [timing["rut"][0]]
    details = []
    for left, right in zip(frames, frames[1:]):
        poses = draft["poses"]
        details.append({"from": left["id"], "to": right["id"],
                        "neck": round(math.dist(poses[left["body"]]["neck"], poses[right["body"]]["neck"]), 4),
                        "grip": round(math.dist(left["grip"], right["grip"]), 4)})
    peaks = {key: max(entry[key] for entry in details) for key in ("neck", "grip")}
    return result(max(peaks.values()) <= 4, max_unit=peaks, transitions=details)


def normalized_head(case, index, draft, image):
    """Sample a head mask in a common space, undoing the pose and the terrain basis."""
    frame = case["frame_data"][index]
    neck = draft["poses"][frame["body"]]["neck"]
    pivot = draft["head_pivot_from_neck"]
    angle = math.radians(frame["tilt_deg"])
    zoom = case["close_view"]["zoom"]

    def to_source(x, y):
        dx, dy = (x-160)/zoom-pivot[0], (y-196)/zoom-pivot[1]
        position = (neck[0] + pivot[0] + dx*math.cos(angle) - dy*math.sin(angle),
                    neck[1] + pivot[1] + dx*math.sin(angle) + dy*math.cos(angle))
        return screen(case, transform(case["shot"], position))

    origin, ux, uy = to_source(0, 0), to_source(1, 0), to_source(0, 1)
    affine = (ux[0]-origin[0], uy[0]-origin[0], origin[0],
              ux[1]-origin[1], uy[1]-origin[1], origin[1])
    return image.transform((320, 240), Image.Transform.AFFINE, affine)


def head_contact(case, draft):
    details = []
    idle = case["representative"][0]
    reference = normalized_head(case, idle, draft, mask(case, idle, "head"))
    for index in case["probes"]:
        frame = case["frame_data"][index]
        pose = draft["poses"][frame["body"]]
        body, head = (mask(case, index, name) for name in ("body", "head"))
        at = transform(case["shot"], pose["neck"])
        center = screen(case, at)
        neighborhood = tuple(round(value + delta) for value, delta in zip(
            (*center, *center), (-16, -16, 16, 16)))
        contact = overlap(body.crop(neighborhood), head.crop(neighborhood))
        aligned = normalized_head(case, index, draft, head)
        union = ImageChops.lighter(reference, aligned).histogram()[255]
        similarity = overlap(reference, aligned)/max(1, union)
        details.append({"frame": index, "body": frame["body"], "overlap_under_chin_4x_px": contact,
                        "anchor_world": at, "tilt_deg": frame["tilt_deg"], "normalized_iou": round(similarity, 4)})
    return result(all(row["overlap_under_chin_4x_px"] > 0 and abs(row["tilt_deg"]) <= 6
                      and row["normalized_iou"] >= .95 for row in details),
                  frames=details, visual_review="Xem cằm và cổ ở ảnh cận ×4 khi duyệt.")


def inside_box(box, outer):
    return all(a >= b for a, b in zip(box[:2], outer[:2])) and all(
        a <= b for a, b in zip(box[2:], outer[2:]))


def hp_clearance(case):
    rows = []
    for index in case["probes"]:
        if case["frame_data"][index]["body"] != "nhom":
            continue
        hat, bar = (mask(case, index, layer) for layer in ("hat", "hp"))
        hp_box = bar.getbbox()
        hat_box = hat.getbbox()
        # Restrict the signed vertical gap to columns shared by the hat and HP bar.
        over_bar = hat.crop((hp_box[0], 0, hp_box[2], hat.height)).getbbox()
        gap = None
        if over_bar is not None:
            gap = (over_bar[1] - hp_box[3])/case["close_view"]["zoom"]
        rows.append({"frame": index, "gap_world": gap, "overlap_4x_px": overlap(hat, bar),
                     "hat_top_world_y": world(case, (0, hat_box[1]))[1],
                     "hp_bottom_world_y": case["hp_rect"][3]})
    gaps = [row["gap_world"] for row in rows if row["gap_world"] is not None]
    minimum = min(gaps, default=None)
    raise_by = max(0, math.ceil(1-minimum)) if minimum is not None and minimum <= 0 else 0
    return result(bool(rows) and all(row["overlap_4x_px"] == 0 for row in rows)
                  and (minimum is None or minimum > 0),
                  seat=case["shot"]["seat"], min_gap_world=minimum,
                  min_gap_game_px={w: None if minimum is None else round(minimum*w/960, 3)
                                   for w in (960, 640)},
                  raise_hp_world=raise_by, raise_hp_game_px={w: round(raise_by*w/960, 3) for w in (960, 640)},
                  frames=rows)


def readability(case, draft):
    details = []
    tops = {}
    for index in case["representative"]:
        frame = case["frame_data"][index]
        figure = mask(case, index, "figure")
        box = figure.getbbox()
        if box is None:
            raise ValueError(f"{case['id']}, frame {index}: empty figure")
        coords = world(case, box[:2]) + world(case, box[2:])
        view = case["actual_view"]
        window = (*view["origin"], *[a+b for a, b in zip(view["origin"], view["size"])])
        gauge = case["dir"] / "mask" / f"{index:04d}-gauge.png"
        shade = overlap(figure, pixels(gauge)) if gauge.exists() else 0
        badge = overlap(figure, mask(case, index, "badge"))
        actor = ImageChops.lighter(mask(case, index, "body"), mask(case, index, "head")).getbbox()
        actor_bounds = world(case, actor[:2]) + world(case, actor[2:])
        tops.setdefault(frame["body"], world(case, (0, mask(case, index, "hat").getbbox()[1]))[1])
        details.append({"frame": index, "pose": frame["body"], "world_bounds": coords,
                        "inside_view": inside_box(coords, window),
                        "inside_selection_bounds": inside_box(actor_bounds, case["selection_bounds"]),
                        "gauge_overlap_4x_px": shade, "badge_overlap_4x_px": badge})
    knee, neck = draft["knee"], draft["poses"]["nhom"]["neck"]
    angle = math.degrees(math.atan2(knee[1]-neck[1], neck[0]-knee[0]))
    rise = tops["nam"] - tops["nhom"]
    acceptable = all(row["inside_view"] and row["inside_selection_bounds"]
                     and row["gauge_overlap_4x_px"] == 0 for row in details)
    return result(acceptable and abs(angle-60) <= 3 and rise >= 6,
                  knee_angle_deg=angle, frames=details, selection_bounds=case["selection_bounds"],
                  by_view_width={width: {"hat_rise_px": round(rise*width/960, 2)}
                                 for width in (960, 640)},
                  visual_review="Xem độ đọc ở ảnh 960 và 640. Chồng thanh HP báo riêng ở mục 8.")


def mirrored(point, shot):
    return (point[0]-shot["feet"][0])*shot["facing"], point[1]-shot["feet"][1]


def pose_space(point, shot):
    xx, yy, origin = shot["contact"]
    dx, dy = (p-q for p, q in zip(point, origin))
    determinant = xx[0]*yy[1] - xx[1]*yy[0]
    return (shot["facing"]*(yy[1]*dx - yy[0]*dy)/determinant,
            (-xx[1]*dx + xx[0]*dy)/determinant)


def pose_bounds(case, index, part, behind=None):
    image = mask(case, index, part)
    box = image.getbbox()
    alpha = image.load()
    left, top, right, bottom = math.inf, math.inf, -math.inf, -math.inf
    for y in range(box[1], box[3]):
        for x in range(box[0], box[2]):
            if not alpha[x, y]:
                continue
            lx, ly = pose_space(world(case, (x+.5, y+.5)), case["shot"])
            if behind is None or lx < behind:
                left, top, right, bottom = min(left, lx), min(top, ly), max(right, lx), max(bottom, ly)
    return left, top, right, bottom


def mirror(left, right, draft):
    errors = {"launch": math.dist(*(mirrored(case["shot"]["launch"], case["shot"]) for case in (left, right))),
              "head": 0., "foot": 0.}
    for first, second in zip(left["representative"], right["representative"], strict=True):
        for key, layer, behind in (("head", "head", None), ("foot", "body", draft["knee"][0])):
            bounds = (pose_bounds(left, first, layer, behind), pose_bounds(right, second, layer, behind))
            error = max(abs(a-b) for a, b in zip(*bounds))
            errors[key] = max(errors[key], error)
    return result(max(errors.values()) <= TOLERANCE, errors_world=errors,
                  basis="Bỏ phép xoay theo dốc ở từng ghế trước khi đối xứng đầu và chân.")


def open_frame(path):
    with Image.open(path) as img:
        return img.convert("RGB")


def write_gif(frames, output, duration):
    """Keep an image descriptor for every sample, including repeated poses."""
    stream = iter(frames)
    first = next(stream).quantize()
    header, _ = GifImagePlugin.getheader(first, info={"loop": 0, "optimize": False})
    with output.open("wb") as file:
        file.writelines(header)
        file.writelines(GifImagePlugin.getdata(first, duration=duration))
        for image in stream:
            file.writelines(GifImagePlugin.getdata(image.quantize(), duration=duration,
                        include_color_table=True))
        file.write(b";")


def make_gif(paths, output, duration):
    write_gif((open_frame(path) for path in paths), output, duration)


def compose_sheet(case, output):
    snapshots = [
        ("Rút", "nem_rut", False), ("Ngắm", "nem_ngam_nua", False),
        ("Lấy đà 1", "nem_lay_da_1_nhom", False), ("Lấy đà 2", "nem_lay_da_2_nhom", False),
        ("Nhả", "nem_nha_nhom", True), ("Theo đà", "nem_theo_da_nhom", True),
        ("Thu 1", "nem_ngam_nua", True), ("Thu 2", "nem_rut", True),
    ]
    font = ImageFont.truetype("DejaVuSans.ttf", 17)
    tile_width, tile_height = 340, 204
    sheet = Image.new("RGB", (4*tile_width, 2*tile_height), "#203344")
    draw = ImageDraw.Draw(sheet)
    for column, (label, pose, returned) in enumerate(snapshots):
        index = next(i for i, row in enumerate(case["frame_data"])
                     if row["id"] == pose and (row["ms"] >= case["release_ms"]) == returned)
        tile = open_frame(case["dir"] / "close" / f"{index:04d}.png")
        tile.thumbnail((tile_width-10, tile_height-30), Image.Resampling.LANCZOS)
        x, y = column % 4 * tile_width, column // 4 * tile_height
        sheet.paste(tile, (x+(tile_width-tile.width)//2, y+26))
        draw.text((x+10, y+4), label, font=font, fill="#fff4da")
    sheet.save(output)


def output_media(case, output):
    target = output / "gif"
    target.mkdir(exist_ok=True)
    frame_count = len(case["frame_data"])
    for view, duration in (("960", 20), ("640", 20), ("close", 40)):
        paths = (case["dir"] / view / f"{index:04d}.png" for index in range(frame_count))
        make_gif(paths, target / f"{case['id']}-{view}.gif", duration)
    compose_sheet(case, target / f"{case['id']}-8-nhip.png")


def run(output, media=True):
    manifest = json.loads((output / "manifest.json").read_text())
    draft = json.loads((output / "nhom.json").read_text())
    if manifest.get("version") != "MB-21-B2":
        raise ValueError("Cần manifest từ kịch bản MB-21 B2.")
    shots = {(row["seat"], row["angle"], row["pow"]): row for row in manifest["shots"]}
    cases = {}
    for row in manifest["captures"]:
        shot = next(shot for shot in shots.values() if shot["id"] == row["id"])
        case = {**row, "shot": shot, "dir": output / "frames" / row["id"]}
        case["probes"] = sorted(case["probes"])
        cases[shot["seat"], shot["pow"]] = case
    expected = {(seat, angle, pow_mode) for seat in range(2) for angle in (20, 45, 70)
                for pow_mode in (False, True)}
    if shots.keys() != expected or len(cases) != 4:
        raise ValueError("Cần hai ghế × ba góc × hai chế độ và bốn bộ ảnh 45°.")
    data = {"schema": "MB-21-B2", "source": "MatchRules + PNG Godot",
            "1_launch": {}, "2_flight": {}, "3_ground": {}, "4_motion": transitions(draft),
            "5_head": {}, "6_readability": {}, "7_mirror": {}, "8_hp_clearance": {},
            "9_impact_delta": {}}
    for key, shot in shots.items():
        case = cases[key[0], key[2]]
        data["1_launch"][shot["id"]] = launch(shot, draft)
        data["2_flight"][shot["id"]] = trace(shot, case)
        data["9_impact_delta"][shot["id"]] = impact_comparison(shot)
    for case in cases.values():
        name = case["id"]
        data["3_ground"][name] = ground_clearance(case)
        data["5_head"][name] = head_contact(case, draft)
        data["6_readability"][name] = readability(case, draft)
        data["8_hp_clearance"][name] = hp_clearance(case)
    for mode, label in ((False, "thuong"), (True, "pow")):
        data["7_mirror"][label] = mirror(cases[0, mode], cases[1, mode], draft)
    sections = (section for key, section in data.items() if key[:1].isdigit())
    failed = any(row["status"] != "pass" for section in sections
                 for row in ([section] if "status" in section else section.values()))
    data["status"] = "fail" if failed else "measured"
    (output / "do.json").write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    if media:
        for case in cases.values():
            output_media(case, output)
    return failed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True, help="Thư mục B2 sau khi chạy Godot.")
    parser.add_argument("--skip-media", action="store_true", help="Chỉ đo và ghi do.json.")
    args = parser.parse_args()
    try:
        return int(run(args.out, not args.skip_media))
    except (OSError, KeyError, ValueError) as error:
        parser.exit(2, f"MB-21 B2: {error}\n")


if __name__ == "__main__":
    raise SystemExit(main())
