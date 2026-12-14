"""Đo cảnh thử MB-21 và ghép ảnh từ manifest do kịch bản Godot xuất."""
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
    old = shot["baseline"]
    differences = [math.dist(new["p"], baseline["p"])
                   for new, baseline in zip(shot["trajectory"], old["trajectory"])
                   if new["ms"] == baseline["ms"]]
    impact_delta = [a-b for a, b in zip(shot["impact"], old["impact"])] if (
        shot["impact"] is not None and old["impact"] is not None) else None
    clips_after_release = any(sample["age_ms"] > 0 for sample in silhouette_hits)
    return result(not collisions and not clips_after_release and floor_before_30 is None and farthest >= 30,
                  sprite_center_collisions=collisions, projectile_silhouette_overlap=silhouette_hits,
                  floor_before_30=floor_before_30,
                  forward_distance=round(farthest, 3), trajectory_delta_world=round(max(differences), 4),
                  impact=shot["impact"], baseline_impact=old["impact"], impact_delta_world=impact_delta)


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


def head_contact(case, draft):
    details = []
    for index in case["probes"]:
        frame = case["frame_data"][index]
        pose = draft["poses"][frame["body"]]
        body, head = (mask(case, index, name) for name in ("body", "head"))
        at = transform(case["shot"], pose["neck"])
        center = screen(case, at)
        neighborhood = tuple(round(value + delta) for value, delta in zip(
            (*center, *center), (-16, -16, 16, 16)))
        contact = overlap(body.crop(neighborhood), head.crop(neighborhood))
        details.append({"frame": index, "body": frame["body"], "overlap_4x_px": contact,
                        "anchor_world": at, "tilt_deg": pose["head_angle"]})
    return result(all(row["overlap_4x_px"] > 0 and abs(row["tilt_deg"]) <= 6 for row in details),
                  frames=details)


def inside_box(box, outer):
    return all(a >= b for a, b in zip(box[:2], outer[:2])) and all(
        a <= b for a, b in zip(box[2:], outer[2:]))


def readability(case, draft):
    details = []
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
        details.append({"frame": index, "pose": frame["body"], "world_bounds": coords,
                        "inside_view": inside_box(coords, window), "gauge_overlap_4x_px": shade,
                        "badge_overlap_4x_px": badge})
    chest = draft["poses"]["nhom"]["chest_axis"]
    span = math.dist(*chest)
    chest_angle = math.degrees(math.atan2(chest[0][1]-chest[1][1], chest[1][0]-chest[0][0]))
    delta = draft["poses"]["nam"]["neck"][1] - draft["poses"]["nhom"]["neck"][1]
    acceptable = all(row["inside_view"] and row["gauge_overlap_4x_px"] == 0
                     and row["badge_overlap_4x_px"] == 0 for row in details)
    return result(acceptable and abs(chest_angle-45) <= 3,
                  chest_angle_deg=chest_angle, frames=details,
                  by_view_width={width: {"head_rise_px": round(delta*width/960, 2),
                                        "chest_axis_px": round(span*width/960, 2)} for width in (960, 640)},
                  visual_confirmation=["đọc rõ dáng nhổm", "áo ôm dưới cằm ở cận ×4"])


def mirrored(point, shot):
    return (point[0]-shot["feet"][0])*shot["facing"], point[1]-shot["feet"][1]


def foot_extrema(case, index):
    body = mask(case, index, "body")
    box = body.getbbox()
    deepest = -math.inf
    rear = math.inf
    for y in range(box[1], box[3]):
        for x in range(box[0], box[2]):
            if body.getpixel((x, y)) == 0:
                continue
            lx, ly = mirrored(world(case, (x+.5, y+.5)), case["shot"])
            if lx < -8.75:
                rear = min(rear, lx)
                deepest = max(deepest, ly)
    return rear, deepest


def mirror(left, right):
    errors = {"launch": math.dist(*(mirrored(case["shot"]["launch"], case["shot"]) for case in (left, right))),
              "head": 0., "foot": 0.}
    for first, second in zip(left["representative"], right["representative"], strict=True):
        head_edges = []
        for case, index in ((left, first), (right, second)):
            box = mask(case, index, "head").getbbox()
            landmarks = [mirrored(world(case, p), case["shot"]) for p in (box[:2], box[2:])]
            head_edges.append([coord for axis in zip(*landmarks) for coord in sorted(axis)])
        errors["head"] = max(errors["head"], *(abs(a-b) for a, b in zip(*head_edges)))
        feet = (foot_extrema(left, first), foot_extrema(right, second))
        errors["foot"] = max(errors["foot"], *(abs(a-b) for a, b in zip(*feet)))
    return result(max(errors.values()) <= TOLERANCE, errors_world=errors)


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
    shots = {(row["seat"], row["angle"], row["pow"]): row for row in manifest["shots"]}
    cases = {}
    for row in manifest["captures"]:
        shot = next(shot for shot in shots.values() if shot["id"] == row["id"])
        case = {**row, "shot": shot, "dir": output / "frames" / row["id"]}
        case["probes"] = sorted(case["probes"])
        cases[shot["seat"], shot["pow"]] = case
    if len(shots) != 12 or len(cases) != 4:
        raise ValueError("Cần hai ghế × ba góc × hai chế độ và bốn bộ ảnh 45°.")
    data = {"schema": "MB-21", "source": "MatchRules + PNG Godot",
            "1_launch": {}, "2_flight": {}, "3_ground": {}, "4_motion": transitions(draft),
            "5_head": {}, "6_readability": {}, "7_mirror": {}}
    for key, shot in shots.items():
        case = cases[key[0], key[2]]
        data["1_launch"][shot["id"]] = launch(shot, draft)
        data["2_flight"][shot["id"]] = trace(shot, case)
    for case in cases.values():
        name = case["id"]
        data["3_ground"][name] = ground_clearance(case)
        data["5_head"][name] = head_contact(case, draft)
        data["6_readability"][name] = readability(case, draft)
    for mode, label in ((False, "thuong"), (True, "pow")):
        data["7_mirror"][label] = mirror(cases[0, mode], cases[1, mode])
    sections = [value if "status" in value else value.values()
                for key, value in data.items() if key[:1].isdigit()]
    failed = any(row["status"] != "pass" for section in sections
                 for row in ([section] if isinstance(section, dict) else section))
    data["status"] = "fail" if failed else "measured"
    (output / "do.json").write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    if media:
        for case in cases.values():
            output_media(case, output)
    return failed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True, help="Thư mục B sau khi chạy Godot.")
    parser.add_argument("--skip-media", action="store_true", help="Chỉ đo và ghi do.json.")
    args = parser.parse_args()
    try:
        return int(run(args.out, not args.skip_media))
    except (OSError, KeyError, ValueError) as error:
        parser.exit(2, f"MB-21: {error}\n")


if __name__ == "__main__":
    raise SystemExit(main())
