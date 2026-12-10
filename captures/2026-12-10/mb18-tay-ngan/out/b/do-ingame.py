"""Đo từ các lớp PNG do Godot xuất. Dữ liệu thiếu hoặc tiêu chí lỗi trả mã khác 0."""
import argparse
import csv
import json
from itertools import pairwise
from math import ceil, dist, floor
from pathlib import Path

from PIL import Image, ImageChops

HERE = Path(__file__).resolve().parent
HIDDEN_GUIDE = {"dan-bay", "het-tran", "ra-khoi-khung"}


def passes(folder, entry):
    result = {}
    for layer, name in entry["passes"].items():
        with Image.open(folder / name) as png:
            if "A" not in png.getbands():
                raise ValueError(f"{name}: cần lớp RGBA trong suốt")
            result[layer] = png.copy()
    if len({im.size for im in result.values()}) != 1:
        raise ValueError("Kích thước các lớp Godot khác nhau")
    return result


def region(image, box):
    x, y, width, height = box
    if x < 0 or y < 0 or x + width > image.width or y + height > image.height:
        raise ValueError(f"Vùng đo {box} nằm ngoài ảnh {image.size}")
    return image.crop((x, y, x + width, y + height))


def alpha(image):
    return image.getchannel("A")


def intersection(a, b):
    bins = ImageChops.darker(alpha(a), alpha(b)).histogram()
    return sum(bins[1:])


def area(image):
    return sum(alpha(image).histogram()[1:])


def different(a, b):
    if a.size != b.size:
        raise ValueError(f"Ô so góc khác kích thước: {a.size}, {b.size}")
    diff = ImageChops.difference(a, b)
    # Compare visible color and opacity. Transparent RGB padding is irrelevant.
    red, green, blue, a_diff = diff.split()
    rgb_diff = ImageChops.lighter(red, ImageChops.lighter(green, blue))
    visible = ImageChops.lighter(alpha(a), alpha(b))
    return sum(ImageChops.lighter(a_diff, ImageChops.darker(rgb_diff, visible)).histogram()[1:])


def pivot(image, box):
    mask = alpha(region(image, box))
    weighted_x = weighted_y = weight = 0
    for y in range(mask.height):
        for x in range(mask.width):
            value = mask.getpixel((x, y))
            weighted_x += (x + 0.5) * value
            weighted_y += (y + 0.5) * value
            weight += value
    if weight == 0:
        raise ValueError(f"Không có dấu mốc Godot ở {box}")
    return box[0] + weighted_x / weight, box[1] + weighted_y / weight


def path_samples(points):
    for step, (start, end) in enumerate(pairwise(points), start=1):
        samples = max(ceil(dist(start, end) * 4), 1)
        for index in range(1, samples + 1):
            fraction = index / samples
            yield step, tuple(x + (y - x) * fraction for x, y in zip(start, end))


def path_contacts(points, weapon, ground_y):
    mask = alpha(weapon)
    gun_pixels = set()
    reentry_pixels = set()
    ground_steps = set()
    exited = False
    last_initial = 0.0
    for step, point in path_samples(points):
        x, y = map(floor, point)
        in_gun = 0 <= x < mask.width and 0 <= y < mask.height and mask.getpixel((x, y)) > 0
        if in_gun:
            gun_pixels.add((x, y))
            if exited:
                reentry_pixels.add((x, y))
            else:
                last_initial = dist(points[0], point)
        else:
            exited = True
        if point[1] >= ground_y:
            ground_steps.add(step)
    return len(gun_pixels), len(reentry_pixels), len(ground_steps), last_initial


def save_csv(folder, name, entries):
    if not entries:
        raise ValueError(f"{name}: không có dòng đo")
    with (folder / name).open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, entries[0].keys())
        writer.writeheader()
        writer.writerows(entries)


def normalized_rect(cell):
    # The 640 grid is a 2/3 native render. Choose equal extent and a consistent
    # integer offset from the recorded feet for all three adjacent angles.
    x, y = (floor(coord + 1e-5) for coord in cell["feet"])
    return [x - 48, y - 37, 96, 44]


def measure_matrix(folder, matrix):
    head, guide, poses = [], [], []
    for page in matrix:
        image = passes(folder, page)
        for row in page["rows"]:
            meta = {key: row[key] for key in ("costume", "weapon", "facing", "grid")}
            reference = None
            for cell in row["cells"]:
                box = cell["rect"]
                shot = region(image["weapon"], box)
                zone = region(image["head"], box)
                if not area(shot) or not area(zone):
                    raise ValueError(f"Lớp vũ khí/vùng đầu trống: {meta}")
                head.append(meta | {"angle": cell["angle"], "weapon_px": area(shot),
                                    "zone_px": area(zone), "head_overlap_px": intersection(shot, zone)})
                if "actor" not in image:
                    continue
                actor = region(image["actor"], box)
                gauge = region(image["gauge"], box)
                palm = region(image["palm"], box)
                if not all(map(area, [actor, gauge, palm])):
                    raise ValueError(f"Lớp nhân vật, bàn tay hoặc thước trống: {meta}")
                guide.append(meta | {"angle": cell["angle"], "gauge_px": area(gauge),
                                      "actor_overlap_px": intersection(gauge, actor)})
                compare_box = normalized_rect(cell) if row["grid"] == 640 else box
                if row["grid"] == 640:
                    gx, gy = (floor(coord + 1e-5) for coord in cell["feet"])
                    left = -33 if row["facing"] > 0 else -71
                    compare_gauge = region(image["gauge"], [gx + left, gy - 56, 104, 62])
                else:
                    compare_gauge = gauge
                current = (region(image["actor"], compare_box), region(image["weapon"], compare_box), compare_gauge)
                if reference is None:
                    reference = current
                poses.append(meta | {"angle": cell["angle"],
                                      "actor_changed_px_vs_15": different(current[0], reference[0]),
                                      "weapon_changed_px_vs_15": different(current[1], reference[1]),
                                      "palm_weapon_overlap_px": intersection(palm, shot),
                                      "gauge_changed_px_vs_15": different(current[2], reference[2])})
    return head, guide, poses


def measure_hud(folder, cases):
    result = []
    for case in cases:
        image = passes(folder, case)
        expected = case["scenario"] not in HIDDEN_GUIDE
        dock_expected = case["scenario"] not in {"dan-bay", "het-tran"}
        rounds = {"giua-plus-1": 1, "giua-plus-2": 2}.get(case["scenario"], 0)
        gauge = image["gauge"]
        px = area(gauge)
        result.append({k: case[k] for k in ("scenario", "grid", "owns_turn", "rounds_left", "flights")} | {
            "gauge_px": px, "guide_visible_ok": expected == bool(px) == case["guide_expected"],
            "dock_enabled_ok": bool(case["dock_enabled"]) == dock_expected,
            "phase_fixture_ok": case["rounds_left"] == rounds and case["flights"] == int(case["scenario"] == "dan-bay"),
            "actor_overlap_px": intersection(gauge, image["actor"]),
            "hp_overlap_px": intersection(gauge, image["hp"]),
            "shift_x": case["shift"][0], "shift_y": case["shift"][1],
        })
    return result


def measure_launch(folder, examples):
    result = []
    for page in examples:
        image = passes(folder, page)
        for entry in page["entries"]:
            box = entry["region"]
            game_point = pivot(image["muzzle"], box)
            visible_tip = pivot(image["mouth"], box)
            feet = pivot(image["feet"], box)
            points = entry["path"]
            if len(points) != 21:
                raise ValueError("Đường bay phải có đúng 20 bước sau mốc phóng")
            contacts, reentry, ground, initial = path_contacts(points, image["weapon"], feet[1])
            offset = entry["grid"] / 960
            result.append({k: entry[k] for k in ("weapon", "costume", "facing", "grid")} | {
                "height_960_px": round((feet[1] - game_point[1]) / offset, 3),
                "height_render_px": round(feet[1] - game_point[1], 3),
                "tip_error_render_px": round(dist(game_point, visible_tip), 5),
                "path_origin_error_render_px": round(dist(game_point, points[0]), 3),
                "path_weapon_px_after_origin": contacts, "path_weapon_reentry_px": reentry,
                "initial_lip_contact_960_px": round(initial / offset, 3),
                "ground_steps": ground,
            })
    return result


def verify_counts(head, gauge, poses, hud, launch):
    groups = [
        ("vùng đầu 960/640/×4", head, 448, ("costume", "weapon", "facing", "grid", "angle")),
        ("thước ma trận", gauge, 384, ("costume", "weapon", "facing", "grid", "angle")),
        ("dáng cố định", poses, 384, ("costume", "weapon", "facing", "grid", "angle")),
        ("HUD", hud, 22, ("scenario", "grid")),
        ("đường bay", launch, 32, ("weapon", "facing", "grid")),
    ]
    for label, rows, expected, keys in groups:
        if len(rows) != expected or len({tuple(row[key] for key in keys) for row in rows}) != expected:
            raise ValueError(f"{label}: cần {expected} ca duy nhất, có {len(rows)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=HERE, help="Thư mục cổng B chứa godot/manifest.json")
    out = parser.parse_args().out
    folder = out / "godot"
    manifest = json.loads((folder / "manifest.json").read_text())
    head, gauge, poses = measure_matrix(folder, manifest["matrix"])
    hud = measure_hud(folder, manifest["hud"])
    launch = measure_launch(folder, manifest["launch"])
    verify_counts(head, gauge, poses, hud, launch)
    for name, rows in (("chong-vung-dau-godot.csv", head), ("thuoc-chong-silhouette-godot.csv", gauge),
                       ("dang-co-dinh-godot.csv", poses), ("thuoc-trang-thai-godot.csv", hud),
                       ("mieng-nong-godot.csv", launch)):
        save_csv(out, name, rows)
    failures = {
        "vùng đầu": sum(row["head_overlap_px"] != 0 for row in head),
        "thước chồng silhouette": sum(row["actor_overlap_px"] != 0 for row in gauge),
        "tay/vũ khí đổi theo góc hoặc lòng tay rời vũ khí": sum(
            bool(row["actor_changed_px_vs_15"] or row["weapon_changed_px_vs_15"]
                 or not row["palm_weapon_overlap_px"]
                 or (row["angle"] != 15 and not row["gauge_changed_px_vs_15"])) for row in poses),
        "HUD": sum(bool(row["actor_overlap_px"] or row["hp_overlap_px"]
                        or not all(row[key] for key in ("guide_visible_ok", "dock_enabled_ok", "phase_fixture_ok"))) for row in hud),
        "miệng nòng và đường bay": sum(
            bool(row["tip_error_render_px"] or row["path_weapon_px_after_origin"] or row["ground_steps"]) for row in launch),
    }
    for check, failed in failures.items():
        print(f"{check}: {failed} ca cần xem")
    return int(any(failures.values()))


if __name__ == "__main__":
    raise SystemExit(main())
