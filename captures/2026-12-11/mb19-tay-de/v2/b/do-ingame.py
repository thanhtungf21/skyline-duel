"""Đo cổng B MB-19 từ các lượt vẽ PNG của Godot.

Dùng mặt nạ cùng phép vẽ với tờ xem. Kiểm tổng số ca và bước bay trong manifest.
"""
import argparse
import csv
import json
from itertools import pairwise, product
from math import ceil, dist, floor, isclose
from pathlib import Path

from PIL import Image, ImageChops

HERE = Path(__file__).resolve().parent
OUTFITS = ("pilot",)
WEAPONS = ("cannon", "lightning")
SHOTS = {"lightning"}
GRIDS = (960, 640)
FACING = (-1, 1)
ANGLES = (15, 45, 78)
H = 33
TOL = .02


def load_passes(folder, page, names):
    passes = {}
    for name in names:
        with Image.open(folder / page["passes"][name]) as image:
            if image.mode != "RGBA":
                raise ValueError(f"Lượt vẽ {name} phải có alpha.")
            passes[name] = image.copy()
    if len({pic.size for pic in passes.values()}) != 1:
        raise ValueError("Kích thước các lượt vẽ của một tờ khác nhau.")
    return passes


def area(mask):
    return sum(mask.histogram()[1:])


def threshold(alpha, minimum=128):
    return alpha.point(lambda value: 255 if value >= minimum else 0)


def overlap(first, second, minimum=1):
    return area(ImageChops.darker(threshold(first, minimum), threshold(second, minimum)))


def pixels_changed(first, second):
    diff = ImageChops.difference(first, second).split()
    visible = ImageChops.lighter(first.getchannel("A"), second.getchannel("A"))
    rgb = ImageChops.lighter(ImageChops.lighter(diff[0], diff[1]), diff[2])
    return area(ImageChops.lighter(diff[3], ImageChops.darker(visible, rgb)))


def pivot(image, rect):
    mask = image.crop(rect).getchannel("A")
    sx = sy = weight = 0
    for y in range(mask.height):
        for x in range(mask.width):
            a = mask.getpixel((x, y))
            sx += (x + .5) * a
            sy += (y + .5) * a
            weight += a
    if not weight:
        raise ValueError(f"Thiếu mốc ở {rect}.")
    return rect[0] + sx / weight, rect[1] + sy / weight


def path_samples(points):
    for index, (start, end) in enumerate(pairwise(points), 1):
        # Kiểm các khoảng giữa hai mép pixel, gồm cả đoạn ngay sau mốc phóng.
        fractions = {0.0, 1.0}
        for a, b in zip(start, end):
            if a != b:
                fractions.update((edge-a)/(b-a)
                                 for edge in range(floor(min(a,b))+1, ceil(max(a,b))))
        for lower, upper in pairwise(sorted(fractions)):
            t = (lower+upper)/2
            yield index, tuple(a+(b-a)*t for a,b in zip(start,end))
        yield index, end


def measure_matrix(folder, pages):
    results = []
    for page in pages:
        passes_by_angle = {
            angle: load_passes(folder, {"passes": page["angles"][str(angle)]},
                               ("actor", "weapon", "palm", "head", "gauge"))
            for angle in ANGLES
        }
        references = {}
        for entry in sorted(page["entries"], key=lambda cell: cell["angle"]):
            key = tuple(entry[name] for name in ("grid", "weapon", "costume", "facing"))
            grid, weapon, outfit, facing = key
            angle = entry["angle"]
            passes = passes_by_angle[angle]
            if passes["actor"].size != (grid, grid*9//16):
                raise ValueError(f"Ảnh ngắm sai kích thước ở {key}.")
            layers = {name: image.crop(entry["rect"]) for name,image in passes.items()}
            alpha = {name: image.getchannel("A") for name,image in layers.items()}
            if any(not mask.getbbox() for mask in alpha.values()):
                raise ValueError(f"Lượt vẽ ngắm trống ở {key}, {angle}°.")
            if angle == 15:
                references[key] = layers
            reference = references[key]
            left, _, right, _ = threshold(alpha["palm"]).getbbox()
            grip = tuple(value - entry["rect"][index % 2]
                         for index, value in enumerate(entry["grip_rect"]))
            row = {"grid": grid, "weapon": weapon, "costume": outfit, "facing": facing, "angle": angle,
                   "actor_changed_px": pixels_changed(layers["actor"], reference["actor"]),
                   "weapon_changed_px": pixels_changed(layers["weapon"], reference["weapon"]),
                   "needle_changed_px": pixels_changed(layers["gauge"], reference["gauge"]),
                   "palm_weapon_px": overlap(alpha["palm"].crop(grip), alpha["weapon"].crop(grip), 128),
                   "gauge_actor_px": overlap(alpha["gauge"], alpha["actor"]),
                   "head_weapon_px_reference": overlap(alpha["head"], alpha["weapon"]),
                   "fist_width_px": right-left}
            row["fail"] = bool(row["actor_changed_px"] or row["weapon_changed_px"] or row["gauge_actor_px"]
                               or not row["palm_weapon_px"] or (angle != 15 and not row["needle_changed_px"])
                               or (grid == 640 and row["fist_width_px"] < 6))
            results.append(row)
    return results


def measure_proportions(folder, pages):
    results = []
    for page in pages:
        masks = load_passes(folder, page, ("palm", "shoulder", "sleeve"))
        for entry in page["entries"]:
            rect, zoom, phase = entry["rect"],entry["zoom"],entry["phase"]
            palm = threshold(masks["palm"].crop(rect).getchannel("A"))
            bounds = palm.getbbox()
            if bounds is None:
                raise ValueError(f"Thiếu mặt nạ nắm trong ca {phase}.")
            l,t,r,b = bounds
            center = (rect[0]+(l+r)/2,rect[1]+(t+b)/2)
            shoulder = pivot(masks["shoulder"],rect)
            reach = dist(center,shoulder)/zoom/H
            width = (r-l)/zoom/H
            feet = entry["feet"]
            elbow, grip = entry["elbow"], entry["grip"]
            length = dist(elbow, grip)
            tangent = tuple((b-a)/length for a, b in zip(elbow, grip))
            normal = (-tangent[1], tangent[0])
            section = tuple(f + zoom*(a + 1.03*d) for f, a, d in zip(feet, elbow, tangent))
            sleeve = masks["sleeve"].getchannel("A")
            offsets = [i/4 for i in range(-zoom*4*4, zoom*4*4+1)]
            thickness = sum(sleeve.getpixel(tuple(floor(a + t*d) for a, d in zip(section, normal))) >= 128
                            for t in offsets) / 4 / zoom / H
            is_aim = phase != "release"
            fail = abs(reach-(.35 if is_aim else .40)) > TOL or not .28 <= width <= .30
            if is_aim:
                fail = fail or not .12 <= thickness <= .16
            results.append({"phase": phase, "reach_h": round(reach,4), "fist_h": round(width,4),
                            "forearm_h": round(thickness,4) if is_aim else "", "fail": fail})
    return results


def measure_launch(folder, pages, data):
    results = []
    for page in pages:
        passes = load_passes(folder, page, ("weapon", "muzzle"))
        mask = passes["weapon"].getchannel("A")
        for entry in page["entries"]:
            grid, key, angle = entry["grid"],entry["weapon"],entry["angle"]
            points, feet, facing = entry["path"],entry["feet"],entry["facing"]
            if mask.size != (grid,grid*9//16) or len(points) != 21:
                raise ValueError(f"Đường bay sai kích thước hoặc thiếu bước: {key}, {angle}°.")
            action = "shot" if key in SHOTS else "throw"
            if entry["action"] != action:
                raise ValueError(f"Cơ chế sai trong manifest: {key}.")
            zoom = grid / 960
            launch = data["weapons"][key]["launch_point"] if action == "shot" else data["throw_release"]
            expected = (feet[0]+launch[0]*zoom*facing,feet[1]+launch[1]*zoom)
            marker = pivot(passes["muzzle"],entry["marker_rect"])
            origin_ok = all(isclose(a,b,abs_tol=.0002) for a,b in zip(expected,points[0]))
            origin_ok = origin_ok and dist(points[0],marker) < .75
            origin_ok = origin_ok and dist(points[0],entry["origin"]) < .0002
            held = area(mask.crop(entry["held_rect"]))
            hits, ground, clipped = set(),set(),set()
            for step, point in path_samples(points):
                x,y = map(floor,point)
                if not (0 <= x < mask.width and 0 <= y < mask.height):
                    clipped.add(step)
                elif mask.getpixel((x,y)) > 0:
                    hits.add((x,y))
                if point[1] >= feet[1]:
                    ground.add(step)
            row = {"grid": grid, "weapon": key, "facing": facing, "angle": angle, "action": action,
                   "power": entry["power"], "marker_error_px": round(dist(points[0],marker),4),
                   "origin_ok": origin_ok, "held_weapon_px": held, "weapon_px_after_launch": len(hits),
                   "ground_steps": len(ground), "clipped_steps": len(clipped)}
            row["fail"] = bool(not origin_ok or bool(held) != (action=="shot") or hits or ground or clipped)
            results.append(row)
    return results


def verify_cases(label, rows, columns, expected):
    expected = set(expected)
    actual = {tuple(row[key] for key in columns) for row in rows}
    if actual != expected or len(rows) != len(expected):
        raise ValueError(f"{label}: có {len(rows)} dòng, cần {len(expected)} ca duy nhất. "
                         f"Thiếu {sorted(expected-actual)}, dư {sorted(actual-expected)}.")


def verify_sheets(folder, manifest):
    timelines = {f"nhip-{grid}-{outfit}-{side}-{mode}.png"
                 for grid,outfit,side,mode in product(GRIDS,OUTFITS,("trai","phai"),("thuong","pow"))}
    details = {f"cho-cam-x4-{grid}-{key}.png" for grid,key in product(GRIDS,WEAPONS)}
    for label, entries in (("timeline", timelines), ("detail", details)):
        if set(manifest[label]) != entries or len(manifest[label]) != len(entries):
            raise ValueError(f"Thiếu tờ {label} trong manifest.")
    names = timelines | details | {page["file"] for page in manifest["matrix"]+manifest["launch"]}
    for name in names:
        grid = 640 if "-640-" in name else 960
        with Image.open(folder/name) as image:
            if image.size != (grid,grid*9//16):
                raise ValueError(f"Tờ {name} sai kích thước.")
            image.verify()


def save_csv(out, name, rows):
    with (out/name).open("w",encoding="utf-8",newline="") as target:
        writer = csv.DictWriter(target,rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out",type=Path,default=HERE)
    out = parser.parse_args().out
    folder = out/"godot"
    if not (folder/"manifest.json").is_file():
        parser.error(f"Thiếu {folder/'manifest.json'}. Chạy kịch bản chụp MB-19 trước.")
    manifest = json.loads((folder/"manifest.json").read_text())
    data = json.loads((out/"than-tay.json").read_text())
    poses = measure_matrix(folder,manifest["matrix"])
    flight = measure_launch(folder,manifest["launch"],data)
    proportions = measure_proportions(folder,manifest["proportion"])
    verify_cases("Dáng ngắm",poses,("grid","weapon","costume","facing","angle"),
                 product(GRIDS,WEAPONS,OUTFITS,FACING,ANGLES))
    verify_cases("Đường bay",flight,("grid","weapon","facing","angle"),product(GRIDS,WEAPONS,FACING,ANGLES))
    verify_cases("Tỉ lệ tay",proportions,("phase",),[(key,) for key in ("shot","throw","release")])
    verify_sheets(folder,manifest)
    failures = 0
    for name, rows in (("dang-ngam",poses),("duong-bay",flight),("ti-le-tay",proportions)):
        save_csv(out,name+".csv",rows)
        failed = sum(row["fail"] for row in rows)
        failures += failed
        print(f"{name}: {len(rows)} ca, {failed} lỗi")
    print("Vùng đầu chỉ để tham khảo. Xem cột head_weapon_px_reference trong dang-ngam.csv.")
    return int(bool(failures))


if __name__ == "__main__":
    raise SystemExit(main())
