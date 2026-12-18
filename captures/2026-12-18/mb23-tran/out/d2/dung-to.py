#!/usr/bin/env python3
"""Build the D2 review sheets from Godot PNGs and the approved C0a heads."""

import json
from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent
GODOT = OUT / "godot"
SOURCE = OUT.parent / "d1" / "nguon"
SKELETON = OUT / "skeleton-tran-v2.json"
POSES = ("nam_cho", "bo_a", "bo_b", "nam_cam", "nua", "quy")
LABELS = ("Nằm chờ", "Bò A", "Bò B", "Nằm cầm", "Nửa", "Quỳ")
WEAPONS = {
    "cannon": ("Pháo", "04-nam_cam"),
    "lightning": ("Sấm Sét", "04-nam_cam"),
    "boomerang": ("Boomerang", "05-nua"),
    "brick": ("Lu Gạch", "06-quy"),
}
FONT = ImageFont.truetype("DejaVuSans.ttf", 16)
TITLE = ImageFont.truetype("DejaVuSans-Bold.ttf", 21)
PAPER = "#f5f2e9"
INK = "#282d34"
PAD = 14


def sheet(width, height, title):
    image = Image.new("RGB", (width, height), PAPER)
    draw = ImageDraw.Draw(image)
    draw.text((PAD, 9), title, fill=INK, font=TITLE)
    return image, draw


def capture(stem):
    with Image.open(GODOT / f"{stem}.png") as image:
        return image.convert("RGB")


def pose_sheets():
    for width, height in ((960, 540), (640, 360)):
        row_height = height + 29
        image, draw = sheet(3 * (width + PAD) + PAD, 44 + 6 * row_height + PAD,
                            f"MB-23 D2 · Sáu dáng ở 0,72 · {width} × {height}")
        for row, (pose, label) in enumerate(zip(POSES, LABELS), 1):
            for col, (arena, direction, sublabel) in enumerate((
                ("tau", "", "Tàu Mây"),
                ("den", "", "Đền Đỉnh Gió · P1 phải"),
                ("den", "-quay-trai", "Đền Đỉnh Gió · P1 trái"),
            )):
                x = PAD + col * (width + PAD)
                y = 44 + (row - 1) * row_height
                draw.text((x, y), f"{label} · {sublabel}", fill=INK, font=FONT)
                image.paste(capture(f"{arena}-{row:02d}-{pose}{direction}-{width}"), (x, y + 23))
        image.save(OUT / f"sau-dang-{width}.png", optimize=True)


def crop_at(image, xy, left, top, right, bottom):
    x, y = map(round, xy)
    return image.crop((x - left, y - top, x + right, y + bottom))


def weapon_sheet(entries, frames):
    width = 960
    image, draw = sheet(2 * (width + PAD) + PAD, 45 + 4 * 248,
                        "MB-23 D2 · Vũ khí MB-19/21 · Vàng là nắm rig, lam là nắm dummy")
    for index, (weapon, (label, pose)) in enumerate(WEAPONS.items()):
        fit = entries[f"weapon_{weapon}"]
        y = 46 + index * 248
        for col, (arena, arena_name) in enumerate((("tau", "Tàu Mây"), ("den", "Đền Đỉnh Gió"))):
            x = PAD + col * (width + PAD)
            stem = f"{arena}-{pose}-{weapon}"
            draw.text((x, y), f"{label} · {fit['frame']} · {arena_name}", fill=INK, font=TITLE)
            for seat in range(2):
                direction = (1, -1)[seat]
                row = next(row for row in fit["measurements"]
                           if row["map"] == arena and row["seat"] == seat + 1 and row["facing"] == direction)
                sx = x + seat * 476
                draw.text((sx, y + 32), f"P{seat + 1} · Lệch nắm {row['grip_delta_world']:.2f} / 0,50",
                          fill=INK, font=FONT)
                for mode, offset, caption in (("vu-khi", 0, "Vũ khí"), ("chong", 161, "Chồng 50%")):
                    name = f"{stem}-{mode}-960"
                    point = frames[name][seat]["ground"]
                    full = capture(name)
                    image.paste(crop_at(full, point, 77, 89, 77, 23), (sx + offset, y + 77))
                    draw.text((sx + offset, y + 54), caption, fill=INK, font=FONT)
                name = f"{stem}-chong-960"
                grasp = frames[name][seat]["fixed_fist"]
                closeup = crop_at(capture(name), grasp, 18, 18, 18, 18)
                image.paste(closeup.resize((144, 144), Image.Resampling.NEAREST), (sx + 322, y + 77))
                draw.text((sx + 322, y + 54), "Nắm · 4×", fill=INK, font=FONT)
    image.save(OUT / "vu-khi.png", optimize=True)


def slope_sheet(slope, frames):
    image, draw = sheet(4 * 334 + PAD, 46 + 4 * 168,
                        "MB-23 D2 · Đền Đỉnh Gió · A xoay cả thân · B dựng thân thẳng")
    for row, weapon in enumerate(("boomerang", "brick")):
        label, pose = WEAPONS[weapon]
        for mirrored in range(2):
            direction = "-quay-trai" if mirrored else ""
            y = 46 + (row * 2 + mirrored) * 168
            for col, variant in enumerate(("a", "b")):
                stem = f"den-{pose}-{weapon}{direction}-doc-{variant}-960"
                full = capture(stem)
                for seat in range(2):
                    measurement = next(item for item in slope[f"weapon_{weapon}"]
                                       if item["mirrored"] == mirrored and item["variant"] == variant
                                       and item["seat"] == seat + 1)
                    x = PAD + (2 * col + seat) * 334
                    angle = measurement["slope_deg"]
                    facing = "phải" if measurement["facing"] == 1 else "trái"
                    error = measurement["grip_delta_world"]
                    draw.text((x, y), f"{label} · {variant.upper()} · P{seat + 1} {facing} · {angle:.1f}°",
                              fill=INK, font=FONT)
                    draw.text((x, y + 21), f"Lệch nắm {error:.2f} / 0,50", fill=INK, font=FONT)
                    image.paste(crop_at(full, frames[stem][seat]["ground"], 105, 83, 105, 32),
                                (x, y + 41))
    image.save(OUT / "doc.png", optimize=True)


def clip_floor(width, height, depth):
    corners = [(0, 0), (width, 0), (width, height), (0, height)]
    polygon = []
    for start, end in zip(corners, corners[1:] + corners[:1]):
        a, b = depth(*start), depth(*end)
        if a >= 0:
            polygon.append(start)
        if (a > 0 > b) or (a < 0 < b):
            t = a / (a - b)
            polygon.append(tuple(round(c + (d - c) * t, 4) for c, d in zip(start, end)))
    return polygon


def hair_limits(skeleton):
    head_images = {sex: Image.open(SOURCE / f"dau-{sex}-4x.png").convert("RGBA")
                   for sex in ("nam", "nu")}
    image, draw = sheet(6 * 214 + PAD, 46 + 2 * 252 + 24,
                        "MB-23 D2 · Giới hạn tóc D4 · PNG 4× nguyên pixel · Đỏ là alpha dưới vạch")
    scale = skeleton["head"]["scale"]
    sink = skeleton["references"]["ground_sink"]
    limits = {}
    for col, (pose, label) in enumerate(zip(POSES, LABELS)):
        limits[pose] = {}
        assembly = skeleton["poses"][pose]
        neck_y = assembly["joints_H"]["goc_co"][1] * skeleton["H_world"]
        angle = radians(assembly["angles"]["dau"])
        for row, (sex, head) in enumerate(head_images.items()):
            pivot_x, pivot_y = skeleton["head"][sex]["pivot_4x_px"]
            w, h = head.size

            def depth(x, y):
                return neck_y + scale * ((x - pivot_x) * sin(angle) + (y - pivot_y) * cos(angle)) - sink

            polygon = clip_floor(w, h, depth)
            alpha = head.getchannel("A")
            red = Image.new("RGBA", (w, h))
            cut_px = 0.0
            count = 0
            max_depth_world = 0.0
            for y in range(h):
                for x in range(w):
                    below = depth(x + 0.5, y + 0.5)
                    if below > 0 and alpha.getpixel((x, y)) > 0:
                        red.putpixel((x, y), (239, 15, 29, alpha.getpixel((x, y))))
                        count += 1
                        cut_px = max(cut_px, below / (scale * cos(angle)))
                        max_depth_world = max(max_depth_world, below)
            # The contour is the lower half-plane clipped to the 4× PNG rectangle.
            # A pixel must also have alpha to belong to the red region.
            limits[pose][sex] = {"polygon_4x_px": polygon, "alpha_pixels_below": count,
                                 "max_trim_y_4x_px": round(cut_px, 3),
                                 "max_depth_below_limit_world": round(max_depth_world, 3)}
            x, y = PAD + col * 214, 46 + row * 252
            draw.text((x, y), f"{label} · {'Nam' if sex == 'nam' else 'Nữ'}", fill=INK, font=FONT)
            draw.text((x, y + 23), f"Rút tối đa {cut_px:.1f} px", fill=INK, font=FONT)
            shown = Image.alpha_composite(head, red)
            image.paste("#e0e4e8", (x, y + 46, x + w, y + 46 + h))
            image.paste(shown, (x, y + 46), shown)
            if polygon:
                endpoints = [(x + px, y + 46 + py) for px, py in polygon if abs(depth(px, py)) < 0.01]
                if len(endpoints) == 2:
                    draw.line(endpoints, fill="#a3313c", width=1)
    image.save(OUT / "dau-gioi-han-toc.png", optimize=True)
    skeleton["hair_floor_limit"] = {
        "coordinate_space": "C0a prepared PNG 4x, pixel edges, x right, y down",
        "rule": "alpha > 0 with pixel center deeper than ground_contact + ground_sink along local y",
        "ground_sink_world": sink, "poses": limits,
    }


def main():
    skeleton = json.loads(SKELETON.read_text(encoding="utf-8"))
    capture_data = json.loads((GODOT / "so-do-chup.json").read_text(encoding="utf-8"))
    pose_sheets()
    weapon_sheet(skeleton["weapon_fit"], capture_data["frames"])
    slope_sheet(capture_data["slope"], capture_data["frames"])
    hair_limits(skeleton)
    SKELETON.write_text(json.dumps(skeleton, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
