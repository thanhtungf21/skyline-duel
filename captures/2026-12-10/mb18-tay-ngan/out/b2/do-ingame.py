"""Đo từ các lớp PNG do Godot xuất. Dữ liệu thiếu hoặc tiêu chí lỗi trả mã khác 0."""
import argparse
import csv
import json
from itertools import pairwise, product
from math import ceil, cos, dist, floor, isclose, radians, sin
from pathlib import Path

from PIL import Image, ImageChops

HERE = Path(__file__).resolve().parent
HIDDEN_GUIDE = {"dan-bay", "het-tran", "ra-khoi-khung"}
HUD_CASES = HIDDEN_GUIDE | {"luot-minh", "xem-doi-thu", "mep-phai", "mep-trai", "gan-hp",
                           "tich-luc", "giua-plus-1", "giua-plus-2"}
COSTUMES = ("mannequin", "pilot", "ninja")
WEAPONS = ("cannon", "grenade", "lightning")
AIMS = (15, 45, 78)
FACING = (-1, 1)
GRIDS = (640, 960)
MATRIX_KEYS = ("costume", "weapon", "facing", "grid", "angle")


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
        # Split the segment at pixel edges. A midpoint in each interval
        # catches even a brief crossing into a pixel immediately after origin.
        fractions = {0.0, 1.0}
        for a, b in zip(start, end):
            delta = b - a
            if delta:
                fractions.update((edge - a) / delta for edge in range(floor(min(a, b)) + 1, ceil(max(a, b))))
        for lower, upper in pairwise(sorted(fractions)):
            fraction = (lower + upper) / 2
            yield step, tuple(x + (y - x) * fraction for x, y in zip(start, end))
        yield step, end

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


def lip_gap(mask, point, angle, facing, scale):
    # Read the occupied pixel back along the barrel axis, independently
    # of the two marker passes. Quantization is reported in render pixels.
    turn = radians(angle)
    for index in range(ceil(8 * scale * 16) + 1):
        length = index / 16
        x = floor(point[0] - length * cos(turn) * facing)
        y = floor(point[1] + length * sin(turn))
        if 0 <= x < mask.width and 0 <= y < mask.height and mask.getpixel((x, y)) > 0:
            return round(length, 3)
    return ""


def save_csv(folder, name, entries):
    if not entries:
        raise ValueError(f"{name}: không có dòng đo")
    with (folder / name).open("w", encoding="utf-8", newline="") as file:
        writer = csv.DictWriter(file, entries[0].keys())
        writer.writeheader()
        writer.writerows(entries)


def measure_matrix(folder, matrix):
    head, guide, poses, references = [], [], [], {}
    for page in matrix:
        images = passes(folder, page)
        for row in page["rows"]:
            key = tuple(row[name] for name in MATRIX_KEYS[:-1])
            meta = dict(zip(MATRIX_KEYS[:-1], key))
            for cell in row["cells"]:
                layers = {name: region(image, cell["rect"]) for name, image in images.items()}
                actor, shot, zone, palm = (layers[name] for name in ("actor", "weapon", "head", "palm"))
                if not all(map(area, (actor, shot, zone, palm))):
                    raise ValueError(f"Lớp nhân vật, vũ khí, vùng đầu hoặc bàn tay trống ở {meta}")
                info = meta | {"angle": cell["angle"]}
                head.append(info | {"weapon_px": area(shot), "zone_px": area(zone),
                                    "head_overlap_px": intersection(shot, zone)})
                gauge = layers.get("gauge")
                if gauge is not None:
                    if not area(gauge):
                        raise ValueError(f"Lớp thước trống ở {info}")
                    guide.append(info | {"gauge_px": area(gauge),
                                         "actor_overlap_px": intersection(gauge, actor)})
                if cell["angle"] == 15:
                    references[key] = (cell["rect"], actor.copy(), shot.copy(), gauge)
                rect, actor_15, weapon_15, gauge_15 = references[key]
                if cell["rect"] != rect:
                    raise ValueError(f"Ô so góc đổi tọa độ ở {info}")
                poses.append(info | {"actor_changed_px_vs_15": different(actor, actor_15),
                                     "weapon_changed_px_vs_15": different(shot, weapon_15),
                                     "palm_weapon_overlap_px": intersection(palm, shot),
                                     "gauge_changed_px_vs_15": different(gauge, gauge_15) if gauge is not None else ""})
    return head, guide, poses


def measure_prone(folder, pages):
    result = []
    for page in pages:
        images = passes(folder, page)
        for entry in page["entries"]:
            layers = {name: region(image, entry["rect"]) for name, image in images.items()}
            if not all(map(area, layers.values())):
                raise ValueError(f"Lớp dáng nằm trống ở {entry}")
            weapon = layers["weapon"]
            uncovered = ImageChops.multiply(alpha(weapon), ImageChops.invert(alpha(layers["prone-body"])))
            result.append({k: entry[k] for k in MATRIX_KEYS[:-1]} | {
                "weapon_px": area(weapon), "weapon_visible_px": sum(uncovered.histogram()[1:]),
                "head_zone_overlap_px": intersection(weapon, layers["head"]),
                "visible_head_overlap_px": intersection(weapon, layers["prone-head"]),
                "near_palm_overlap_px": intersection(weapon, layers["near"]),
                "far_palm_overlap_px": intersection(weapon, layers["far"]),
            })
    return result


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
            contacts, reentry, ground, initial = path_contacts(points, image["weapon"], entry["feet"][1])
            offset = entry["grid"] / 960
            result.append({k: entry[k] for k in ("weapon", "costume", "facing", "grid", "angle", "power")} | {
                "height_960_px": round((feet[1] - game_point[1]) / offset, 3),
                "height_render_px": round(feet[1] - game_point[1], 3),
                "tip_error_render_px": round(dist(game_point, visible_tip), 5),
                "lip_gap_render_px": lip_gap(alpha(image["weapon"]), points[0],
                                               entry["barrel_angle"], entry["facing"], offset),
                "path_origin_error_render_px": round(dist(game_point, points[0]), 3),
                # A rasterized circle centroid is quantized. The analytic
                # origin and ground are exported directly from the fixture.
                "path_origin_confirmed": all(isclose(a, b, rel_tol=0, abs_tol=0.0001)
                                             for a, b in zip(entry["origin"], points[0])) and
                                         dist(game_point, points[0]) < 0.5,
                "path_weapon_px_after_origin": contacts, "path_weapon_reentry_px": reentry,
                "initial_lip_contact_960_px": round(initial / offset, 3),
                "ground_steps": ground,
            })
    return result


def verify_cases(head, gauge, poses, hud, launch, prone):
    expected_poses = set(product(COSTUMES, WEAPONS, FACING, (*GRIDS, 3840), AIMS))
    groups = [
        ("vùng đầu 960/640/×4", head, expected_poses, MATRIX_KEYS),
        ("thước ma trận", gauge, set(product(COSTUMES, WEAPONS, FACING, GRIDS, AIMS)), MATRIX_KEYS),
        ("dáng cố định", poses, expected_poses, MATRIX_KEYS),
        ("HUD", hud, set(product(HUD_CASES, GRIDS)), ("scenario", "grid")),
        ("đường bay", launch, set(product(WEAPONS, FACING, GRIDS, AIMS)), ("weapon", "facing", "grid", "angle")),
        ("dáng nằm", prone, set(product(COSTUMES, WEAPONS, FACING, GRIDS)), MATRIX_KEYS[:-1]),
    ]
    for label, rows, expected, keys in groups:
        actual = {tuple(row[key] for key in keys) for row in rows}
        if actual != expected or len(rows) != len(expected):
            raise ValueError(f"{label} cần {len(expected)} ca duy nhất. Có {len(rows)} dòng, "
                             f"thiếu {sorted(expected - actual)}, thừa {sorted(actual - expected)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=HERE, help="Thư mục cổng B chứa godot/manifest.json")
    out = parser.parse_args().out
    folder = out / "godot"
    manifest = json.loads((folder / "manifest.json").read_text())
    head, gauge, poses = measure_matrix(folder, manifest["matrix"])
    hud = measure_hud(folder, manifest["hud"])
    launch = measure_launch(folder, manifest["launch"])
    prone = measure_prone(folder, manifest["prone"])
    verify_cases(head, gauge, poses, hud, launch, prone)
    for name, rows in (("chong-vung-dau-godot.csv", head), ("thuoc-chong-silhouette-godot.csv", gauge),
                       ("dang-co-dinh-godot.csv", poses), ("thuoc-trang-thai-godot.csv", hud),
                       ("mieng-nong-godot.csv", launch), ("vu-khi-lung-godot.csv", prone)):
        save_csv(out, name, rows)
    failures = {
        "vùng đầu": sum(row["head_overlap_px"] != 0 for row in head),
        "thước chồng silhouette": sum(row["actor_overlap_px"] != 0 for row in gauge),
        "tay/vũ khí đổi theo góc hoặc lòng tay rời vũ khí": sum(
            bool(row["actor_changed_px_vs_15"] or row["weapon_changed_px_vs_15"]
                 or not row["palm_weapon_overlap_px"]
                 or (row["grid"] != 3840 and row["angle"] != 15 and not row["gauge_changed_px_vs_15"]))
            for row in poses),
        "HUD": sum(bool(row["actor_overlap_px"] or row["hp_overlap_px"]
                        or not all(row[key] for key in ("guide_visible_ok", "dock_enabled_ok", "phase_fixture_ok"))) for row in hud),
        "miệng nòng và đường bay": sum(
            bool(row["tip_error_render_px"] or not row["path_origin_confirmed"]
                 or row["path_weapon_px_after_origin"] or row["ground_steps"]) for row in launch),
        "vũ khí lưng khuất hoặc chồng vùng đầu/nắm tay": sum(
            not row["weapon_visible_px"] or any(row[key] for key in ("head_zone_overlap_px", "visible_head_overlap_px",
                                                                     "near_palm_overlap_px", "far_palm_overlap_px"))
            for row in prone),
    }
    for check, failed in failures.items():
        print(f"{check}: {failed} ca cần xem")
    return int(any(failures.values()))


if __name__ == "__main__":
    raise SystemExit(main())
