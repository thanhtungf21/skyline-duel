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
POSES = ("nam_cho", "bo_a", "bo_b", "quy_ban", "quy_nem", "quy_nha")
LOW = ("quy_ban_thap", "quy_nem_thap", "quy_nha_thap")
LABELS = ("Nằm chờ", "Bò A", "Bò B", "Quỳ bắn", "Quỳ ném", "Quỳ nhả")
WEAPONS = {
    "lightning": ("Sấm Sét", "04-quy_ban"),
    "brick": ("Lu Gạch", "05-quy_nem"),
    "cannon": ("Pháo", "05-quy_nem"),
    "boomerang": ("Boomerang", "05-quy_nem"),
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
        image, draw = sheet(3 * (width + PAD) + PAD, 44 + 9 * row_height + PAD,
                            f"MB-23 D2 vòng 3 · Năm dáng, khung nhả và biến thể thấp ở 0,72 · {width} × {height}")
        for row, (pose, label) in enumerate(zip(POSES + LOW,
                                                         LABELS + tuple(f"{name} thấp" for name in LABELS[3:])), 1):
            for col, (arena, direction, sublabel) in enumerate((
                ("tau", "", "Tàu Mây"),
                ("den", "", "Đền Đỉnh Gió · P1 phải"),
                ("den", "-quay-trai", "Đền Đỉnh Gió · P1 trái"),
            )):
                x = PAD + col * (width + PAD)
                y = 44 + (row - 1) * row_height
                draw.text((x, y), f"{label} · {sublabel}", fill=INK, font=FONT)
                image.paste(capture(f"{arena}-{POSES.index(pose.removesuffix('_thap')) + 1:02d}-{pose}{direction}-{width}"), (x, y + 23))
        image.save(OUT / f"nam-dang-{width}.png", optimize=True)


def crop_at(image, xy, left, top, right, bottom):
    x, y = map(round, xy)
    return image.crop((x - left, y - top, x + right, y + bottom))


def weapon_sheet(entries, frames):
    cases = [(weapon, pose, False) for weapon, (_, pose) in WEAPONS.items()]
    cases += [(weapon, "06-quy_nha", True) for weapon in WEAPONS if weapon != "lightning"]
    cases += [(weapon, pose + "_thap", release) for weapon, pose, release in cases
              if weapon in ("lightning", "brick")]
    width, row_height = 960, 252
    image, draw = sheet(2 * (width + PAD) + PAD, 45 + len(cases) * row_height,
                        "D2 vòng 3 · Nắm rig vàng · Nắm dummy lam · Điểm phóng đỏ · Tay xa lục")
    for index, (weapon, pose, release) in enumerate(cases):
        fit = entries[f"weapon_{weapon}"]
        y = 46 + index * row_height
        for col, (arena, arena_name) in enumerate((("tau", "Tàu Mây"), ("den", "Đền Đỉnh Gió"))):
            x = PAD + col * (width + PAD)
            stem = f"{arena}-{pose}-{weapon}"
            label = WEAPONS[weapon][0]
            phase = "Nhả" if release else "Niệm lực"
            if pose.endswith("_thap"):
                phase += " thấp"
            draw.text((x, y), f"{label} · {phase} · {arena_name}", fill=INK, font=TITLE)
            for seat, direction in enumerate((1, -1)):
                row = next(row for row in fit["measurements"]
                           if row["map"] == arena and row["seat"] == seat + 1 and row["facing"] == direction)
                if pose.endswith("_thap"):
                    row = row["low_variant"]
                if release:
                    r = row["release"]
                    values = (f"Nắm Δ {r['rig_release_fist_delta_world']:.2f}"
                              f" · Điểm nhả Δ {r['release_delta_world']:.2f}")
                else:
                    kind = "Nòng" if weapon == "lightning" else "Tâm vật"
                    values = f"Nắm Δ {row['grip_delta_world']:.2f} · {kind} Δ {row['art_to_muzzle_world']:.2f}"
                sx = x + seat * 476
                draw.text((sx, y + 32), f"P{seat + 1} · {values}", fill=INK, font=FONT)
                for mode, offset, caption in (("vu-khi", 0, "Vũ khí"), ("chong", 161, "Chồng 50%")):
                    name = f"{stem}-{mode}-960"
                    point = frames[name][seat]["ground"]
                    image.paste(crop_at(capture(name), point, 77, 89, 77, 23), (sx + offset, y + 77))
                    draw.text((sx + offset, y + 54), caption, fill=INK, font=FONT)
                name = f"{stem}-chong-960"
                grasp = frames[name][seat]["nam_g"]
                closeup = crop_at(capture(name), grasp, 18, 18, 18, 18)
                image.paste(closeup.resize((144, 144), Image.Resampling.NEAREST), (sx + 322, y + 77))
                draw.text((sx + 322, y + 54), "Nắm dummy · 4×", fill=INK, font=FONT)
    image.save(OUT / "vu-khi.png", optimize=True)


def slope_sheet(slope, frames):
    column_width, row_height = 250, 174
    image, draw = sheet(4 * column_width + PAD, 68 + 4 * row_height,
                        "D2 vòng 3 · Đền Đỉnh Gió · Xoay cả thân theo dốc")
    draw.text((PAD, 38), "Độ sâu y lớn nhất trên đường bao đến bậc va chạm cùng x. Âm hở, dương lún.", fill=INK, font=FONT)
    for row, (weapon, pose) in enumerate((("lightning", "04-quy_ban"), ("brick", "05-quy_nem"),
                                           ("lightning", "04-quy_ban_thap"), ("brick", "05-quy_nem_thap"))):
        key = pose[3:]
        y = 68 + row * row_height
        for mirrored in range(2):
            direction = "-quay-trai" if mirrored else ""
            stem = f"den-{pose}-{weapon}{direction}-doc-a-960"
            full = capture(stem)
            for seat in range(2):
                facing = 1 if seat == mirrored else -1
                measurement = next(item for item in slope[key]
                                   if item["facing"] == facing and item["seat"] == seat + 1)
                x = PAD + (2 * mirrored + seat) * column_width
                angle = measurement["slope_deg"]
                orientation = "phải" if facing == 1 else "trái"
                label = "Bắn" if weapon == "lightning" else "Ném"
                if key.endswith("_thap"):
                    label += " thấp"
                draw.text((x, y), f"{label} · P{seat + 1} {orientation} · {angle:.2f}°",
                          fill=INK, font=FONT)
                support = measurement["feet_contacts"]
                shoe = support["giay_g"]["terrain_depth_world"]
                knee = support["goi_x"]["terrain_depth_world"]
                draw.text((x, y + 21), f"Giày {shoe:+.2f} · Gối {knee:+.2f}", fill=INK, font=FONT)
                image.paste(crop_at(full, frames[stem][seat]["ground"], 105, 89, 105, 32),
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
    image, draw = sheet(6 * 214 + PAD, 46 + 4 * 268 + 24,
                        "MB-23 D2 vòng 3 · Giới hạn tóc D4 · PNG 4× nguyên pixel · Đỏ là alpha dưới vạch")
    scale = skeleton["head"]["scale"]
    sink = skeleton["references"]["ground_sink"]
    limits = {}
    labels = LABELS + tuple(f"{name} thấp" for name in LABELS[3:])
    all_poses = skeleton["poses"] | skeleton["low_variant"]
    for index, (pose, label) in enumerate(zip(POSES + LOW, labels)):
        col = index % 6
        limits[pose] = {}
        assembly = all_poses[pose]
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
            x, y = PAD + col * 214, 46 + (index // 6 * 2 + row) * 268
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


def arm_zoom(skeleton, recorded):
    tile_w, tile_h = 360, 324
    image, draw = sheet(2 * tile_w + PAD, 54 + 6 * tile_h,
                        "D2 vòng 3 · Tay trong trận · Tàu Mây, ảnh sạch 960 phóng 3×")
    poses = skeleton["poses"] | skeleton["low_variant"]
    brick = skeleton["weapon_fit"]["weapon_brick"]["measurements"]
    for row, pose in enumerate(POSES[3:] + LOW):
        short = pose.removesuffix("_thap")
        index = POSES.index(short)
        stem = f"tau-{index + 1:02d}-{pose}-sach-960"
        label = LABELS[index] + (" thấp" if pose.endswith("_thap") else "")
        for seat in range(2):
            x, y = PAD + seat * tile_w, 54 + row * tile_h
            draw.text((x, y), f"P{seat + 1} {'nam' if seat == 0 else 'nữ'} · {label}", fill=INK, font=TITLE)
            center = recorded["frames"][stem][seat]["ground"]
            crop = crop_at(capture(stem), center, 56, 79, 60, 10)
            image.paste(crop.resize((crop.width * 3, crop.height * 3), Image.Resampling.NEAREST), (x, y + 28))
            if short == "quy_ban":
                shot = recorded["shot_checks"][pose][seat]
                note = (f"Dọc {shot['along_world']:.2f} · lệch trục {shot['axis_distance_world']:.2f}"
                        f" · miệng {shot['mouth_overlap_world2']:.2f} đv²")
            elif short == "quy_nem":
                trial = recorded["windup_trials"][pose][2 * seat]
                note = f"Tay lộ {trial['selected_percent']:.1f}% · nâng khuỷu {trial['raised']:.1f}%"
            else:
                entry = next(r for r in brick if r["map"] == "tau" and r["seat"] == seat + 1)
                if pose.endswith("_thap"):
                    entry = entry["low_variant"]
                gap = entry["release"]["rig_release_fist_delta_world"]
                area = poses[pose]["near_forearm_fist_over_trunk_world2"]
                note = f"Tay đè thân {area:.2f} đv² · nắm nhả lệch {gap:.2f}"
            draw.text((x, y + 299), note, fill=INK, font=FONT)
    image.save(OUT / "tay-zoom.png", optimize=True)


def yes(value):
    return "Đạt" if value else "Chưa đạt"


def coord(values):
    return " / ".join(f"{v:.2f}" for v in values) if values is not None else "Ra ngoài sân"


def facing(row):
    return "Phải" if row["facing"] > 0 else "Trái"


def tab(out, heading, columns):
    if heading:
        out.extend(("", heading))
    out.extend(("", "| " + " | ".join(columns) + " |",
                "| " + " | ".join(["---"] * len(columns)) + " |"))


def line(out, *cells):
    out.append("| " + " | ".join(str(value) for value in cells) + " |")


def shot_ok(row):
    return (row["along_world"] >= 0.3 * row["held_length_world"]
            and row["axis_distance_world"] <= 2
            and row["mouth_overlap_world2"] == 0
            and row["support_on_alpha"]
            and row["chin_y_local"] <= row["near_y_local"] <= row["chest_y_local"]
            and row["near_forward_world"] > 0
            and min(row["elbow_below_reach_world"]) > 0
            and max(row["forearm_trunk_world2"]) <= 0.01)


def rollup(skeleton, recorded):
    poses = skeleton["poses"] | skeleton["low_variant"]
    fits = skeleton["weapon_fit"]
    wind = recorded["windup_trials"]
    shots = recorded["shot_checks"]
    slopes = recorded["slope"]
    all_rows = [r for fit in fits.values() for r in fit["measurements"]]
    release_rows = [r for r in all_rows if "release" in r]
    slope_rows = [(key, r) for key, rows in slopes.items() for r in rows]

    def release_gap(key):
        return max((r["low_variant"] if key.endswith("_thap") else r)["release"]["rig_release_fist_delta_world"]
                   for r in release_rows)

    def release_ok(key):
        return poses[key]["near_forearm_fist_over_trunk_world2"] <= 10 and release_gap(key) <= 0.5

    def depths(row):
        return [row["feet_contacts"][part]["terrain_depth_world"] for part in ("giay_g", "goi_x")]

    def slope_ok(row):
        return all(-1 <= depth <= 2 for depth in depths(row))

    out = [
        "# SD-11 · MB-23 · Tờ trình D2 vòng 3",
        "",
        "Bản nháp skeleton trận 0,72 trên nhánh ǀsd-11/mb23-dummyǀ. Tờ trình dừng tại D2 để duyệt.",
        "",
        "[960×540](nam-dang-960.png) · [640×360](nam-dang-640.png) · [Vũ khí](vu-khi.png) · "
        "[Tay 3×](tay-zoom.png) · [Dốc](doc.png) · [Giới hạn tóc](dau-gioi-han-toc.png) · "
        "[Skeleton](skeleton-tran-v2.json) · [Số đo Godot](godot/so-do-chup.json)",
        "",
        "## 1. Góc và thay đổi từ vòng 2",
        "",
        "Góc tuyệt đối tính từ +x, theo chiều kim đồng hồ ở hướng phải. Góc tay lần lượt là bắp, cẳng, nắm. "
        "Góc chân lần lượt là đùi, cẳng, bàn chân.",
    ]
    tab(out, "### Góc vòng 3", ["Dáng", "Thân", "Cổ", "Đầu", "Tay gần", "Tay xa", "Chân gần", "Chân xa"])
    for key in POSES + LOW:
        a = poses[key]["angles"]
        line(out, key, a["than"], a["co"], a["dau"], *[coord(a[k]) for k in ("tay_g", "tay_x", "chan_g", "chan_x")])
    tab(out, "### Góc đã sửa", ["Dáng", "Khớp", "Vòng 2", "Vòng 3"])
    fmt = lambda data: coord(data) if isinstance(data, list) else f"{data:.2f}"
    for c in skeleton["changed_from_D2_R2"]:
        line(out, c["pose"], c["field"], fmt(c["old"]), fmt(c["new"]))
    out.extend(("", "Tay gần vẽ trên đầu riêng ở dáng gồng ném theo "
                "ǀlayers_back_to_front.pose_overrides.quy_nemǀ, áp dụng cho cả hai mức hông. "
                "Vật ném có thể che mặt theo Q10. Khớp cổ, đầu C0a và các độ dài lấy từ D2 vòng 2."))
    tab(out, "### Độ dài các đốt", ["Đốt", "H", "Nguồn"])
    for key, v in skeleton["lengths_H"].items():
        line(out, key, f"{v:.4f}", skeleton["length_sources"][key])

    checks = [
        ("2.1 · Tay ném lộ ≥ 50%", all(r["selected_percent"] >= 50 for rows in wind.values() for r in rows)),
        ("2.2 · Tay đỡ nòng, tay cò và vùng miệng", all(shot_ok(r) for rows in shots.values() for r in rows)),
        ("2.3 · Tay nhả giao thân ≤ 10 đv² và nắm lệch ≤ 0,5", all(release_ok(k) for k in ("quy_nha", "quy_nha_thap"))),
        ("2.4 · Giày gần và gối xa trên dốc P1", all(slope_ok(r) for _, r in slope_rows if r["seat"] == 1)),
        ("2.5 · Tờ dốc dùng cùng số đo với bảng", True),
        ("2.6 · Nắm ném sau và trên vai, khuỷu trên vai", all(r["passes_windup"] for rows in wind.values() for r in rows)),
    ]
    tab(out, "## 2. Nghiệm thu", ["Mục", "Kết quả"])
    for label, ok in checks:
        line(out, label, yes(ok))
    out.extend(("", "### Tay ném",
                "",
                "Tỉ lệ lộ đo trên hợp cẳng tay và nắm, trừ phần alpha bị đầu che trên lưới 8 mẫu/đơn vị. "
                "Cách A nâng khuỷu và vẽ đầu trên tay. Cách B vẽ tay gần trên đầu. "
                "Ảnh sạch ǀ*-thu-a-sach-960.pngǀ trong ǀgodot/ǀ là đối chứng A. "
                "Các Δ tính trong hệ quay phải. Khi quay trái Δx màn hình đảo dấu. Δy âm là cao hơn vai."))
    tab(out, "", ["Dáng", "Ghế", "Hướng", "A lộ", "B lộ", "Δx nắm–vai", "Δy nắm–vai", "Δy khuỷu–vai", "2.6"])
    for key, rows in wind.items():
        for r in rows:
            line(out, key, f"P{r['seat']}", facing(r), f"{r['raised']:.2f}%", f"{r['overlay_drawn_percent']:.2f}%",
                 f"{r['fist_dx_unmirrored']:+.2f}", f"{r['fist_dy']:+.2f}", f"{r['elbow_dy']:+.2f}",
                 yes(r["passes_windup"]))

    out.extend(("", "### Tay giữ Sấm Sét", "",
                "Độ dài held là chiều rộng ảnh đã nhân tỉ lệ. Trục đi từ nắm cò tới flash đầu nòng. "
                "Diện tích giao tính trên texel alpha phần dưới đường mũi của đầu C0a "
                "(nam từ y = 114, nữ từ y = 112 trên PNG 4×) khi alpha súng cùng vị trí cũng khác 0. "
                "Vị trí nắm cò nằm giữa ngang ngực (trung điểm cổ thân–hông) và neo dưới cằm. "
                "Số dương ở cột khuỷu cho biết khuỷu thấp hơn đường vai–nắm. "
                "Các phép đo giữ độ lớn khi lật hoặc xoay cả dáng. Giao ở mép khuỷu dưới 0,01 đv² tính là tiếp xúc mép."))
    tab(out, "", ["Dáng", "Ghế", "Held", "Dọc trục", "Lệch trục", "Tay xa trên alpha", "Miệng đv²",
                  "Y tay cò (cằm → ngực)", "Khuỷu dưới đường gần / xa", "Cẳng tay giao thân gần / xa đv²"])
    for key, rows in shots.items():
        for seat, r in enumerate(rows, 1):
            line(out, key, f"P{seat}", f"{r['held_length_world']:.2f}", f"{r['along_world']:.2f}",
                 f"{r['axis_distance_world']:.2f}", yes(r["support_on_alpha"]), f"{r['mouth_overlap_world2']:.2f}",
                 f"{r['near_y_local']:.2f} ({r['chin_y_local']:.2f} → {r['chest_y_local']:.2f})",
                 coord(r["elbow_below_reach_world"]), " / ".join(f"{v:.4f}" for v in r["forearm_trunk_world2"]))

    out.extend(("", "### Điểm tì trên dốc", "",
                "Cả bảng và ǀdoc.pngǀ dùng độ sâu y lớn nhất trên đường bao khối đến đỉnh bậc va chạm cùng x. "
                "Cạnh đường bao được chia tại biên bậc. Âm là hở, dương là lún. "
                "Giày gần lấy ǀgiay_gǀ, gối xa lấy đầu gối của khối đùi xa ǀgoi_xǀ. Ngưỡng P1 là −1,00 tới +2,00."))
    tab(out, "", ["Dáng", "Ghế", "Hướng", "Dốc °", "Dời pháp tuyến", "Giày gần", "Gối xa", "Kiểm"])
    for key, r in slope_rows:
        shoe, knee = depths(r)
        line(out, key, f"P{r['seat']}", facing(r), f"{r['slope_deg']:.2f}", f"{r['normal_shift']:+.2f}",
             f"{shoe:+.2f}", f"{knee:+.2f}", yes(slope_ok(r)))

    out.extend(("", "## 3. Quyết định chờ", "", "### Điểm phóng Sấm Sét", "",
                "Tọa độ theo ǀlaunch_pointǀ của MatchRules. Gốc tại chân luật, x về trước, y xuống. "
                "Đề xuất lấy tâm hình bao các điểm flash quy về hệ này. "
                "Mỗi ca mô phỏng một phát thường 45°, lực 50%, gió 0, P1 x = 273 quay phải, P2 x = 420 trên Tàu Mây. "
                "Kịch bản tạo MatchRules mới và chạy ǀfire()ǀ cùng ǀadvance_shot()ǀ tới va chạm hoặc hết lượt bay."))
    tab(out, "", ["Hông", "Hiện hành", "Đề xuất", "Dịch x / y", "Độ dịch", "Lệch flash cũ tối đa",
                  "Lệch flash mới tối đa", "Điểm rơi cũ → mới"])
    muzzle = skeleton["muzzle_check"]
    main, low = muzzle["proposed_launch_point"], muzzle["proposed_launch_point_low"]
    for label, v, error in (("Chính", main, muzzle["max_world"]), ("Thấp", low, muzzle["max_low_world"])):
        line(out, label, coord(v["current"]), coord(v["proposed"]), coord(v["shift"]),
             f"{v['shift_length_world']:.2f}", f"{error:.2f}", f"{v['max_error_world']:.2f}",
             f"{coord(v['before']['impact'])} → {coord(v['after']['impact'])}")
    out.extend(("", f"Ở dạng giá trị ghi trong catalog, hiện hành là {coord(main['current_catalog'])}. "
                f"Đề xuất hông chính là {coord(main['proposed_catalog'])} và hông thấp là {coord(low['proposed_catalog'])}. "
                "Economy cộng GROUND_SINK 2,00 vào trục y trước khi cấp điểm phóng cho MatchRules."))
    tab(out, "### Lệch flash sau khi dùng điểm đề xuất", ["Sân", "Ghế", "Hướng", "Hông chính / thấp"])
    for r, low_row in zip(main["errors"], low["errors"]):
        line(out, r["map"], f"P{r['seat']}", facing(r), coord([r["world"], low_row["world"]]))

    out.extend(("", "### Hông chính và hông thấp", "",
                "Chiều cao lấy hình bao thân và đầu. Phần vượt tính từ trần hitbox y = −42 tính từ đường tì. "
                "Diện tích đè là giao hình bao thân với hợp cẳng tay và nắm từng bên."))
    tab(out, "", ["Dáng", "Mức hông", "Cao nam / nữ", "Vượt trần nam / nữ", "Đè thân gần / xa đv²", "Kiểm"])
    for key in POSES + LOW:
        r = poses[key]
        if key in wind:
            verdict = "2.1 · " + yes(all(w["selected_percent"] >= 50 for w in wind[key]))
        elif key in shots:
            verdict = "2.2 · " + yes(all(shot_ok(w) for w in shots[key]))
        elif key.startswith("quy_nha"):
            verdict = f"2.3 · {yes(release_ok(key))} · Nắm lệch {release_gap(key):.2f}"
        else:
            verdict = "Dáng dùng chung"
        line(out, key, "Thấp" if key in LOW else "Chính" if key.startswith("quy") else "Chung",
             coord([r["bounds"][sex]["height_world"] for sex in ("nam", "nu")]),
             coord([r["bounds"][sex]["above_hitbox_world"] for sex in ("nam", "nu")]),
             coord([r["near_forearm_fist_over_trunk_world2"], r["far_forearm_fist_over_trunk_world2"]]), verdict)
    out.extend(("", "### Q9(a) trên dốc", "", "P1 xoay cả thân theo dốc 38,07° trong [tờ dốc](doc.png). "
                "Dốc dùng độ dời pháp tuyến với bộ góc của dáng phẳng. "
                "Duyệt điểm phóng, mức hông và phương án xoay trên dốc trước D3."))

    out.extend(("", "## 4. Nắm khung và kiểm luật", "",
                f"ǀmuzzle_at()ǀ trước/sau **{sum(r['muzzle_before'] == r['muzzle_after'] for r in all_rows)}/{len(all_rows)}**. "
                f"ǀfixed_pose()ǀ **{sum(r['fixed_pose_equal'] for r in all_rows)}/{len(all_rows)}**. "
                "Hai phép kiểm lấy rig hiện hành làm mốc, theo từng sân, ghế, hướng và vũ khí. "
                "Nắm đề xuất lưu trong skeleton. Mỗi ô dùng đồ starter của ghế và thay vũ khí. "
                "Cột art đo flash với Sấm Sét và tâm vật cầm với món ném. Các cột nhả so với nắm rig "
                "ǀnem_nha_nhomǀ và với ǀHandLayer.throw_release()ǀ."))
    tab(out, "", ["Món", "Sân · Ghế · Hướng", "Khung ngắm", "Nắm gồng Δ chính / thấp",
                  "Art Δ chính / thấp", "Nhả Δ nắm chính / thấp", "Nhả Δ mốc chính / thấp"])
    for key, fit in fits.items():
        for r in fit["measurements"]:
            low_row = r["low_variant"]
            pair = lambda k: coord([r[k], low_row[k]])
            rel = ["—", "—"] if "release" not in r else [
                coord([r["release"][k], low_row["release"][k]])
                for k in ("rig_release_fist_delta_world", "release_delta_world")]
            line(out, WEAPONS[key.removeprefix("weapon_")][0],
                 f"{r['map']} · P{r['seat']} · {facing(r)}", r["frame"],
                 pair("grip_delta_world"), pair("art_to_muzzle_world"), *rel)

    tab(out, "## 5. Giới hạn tóc D4", ["Dáng", "Rút tối đa nam / nữ trên PNG 4×"])
    for key in POSES + LOW:
        limits = skeleton["hair_floor_limit"]["poses"][key]
        line(out, key, coord([limits[sex]["max_trim_y_4x_px"] for sex in ("nam", "nu")]))
    out.extend(("", "Vùng đỏ gồm texel alpha nằm dưới đường tì cộng 2 đơn vị trên dáng phẳng.",
                "", "## 6. Tệp bàn giao", "",
                "- ǀtools/captures/sd11_mb23_dummy.gdǀ dựng, đo và chụp dummy.",
                "- ǀout/d2-r3/ǀ gồm sáu tờ ảnh, skeleton, script dựng tờ, tờ trình và ảnh Godot gốc.",
                "- Dòng D2 trong ǀdocs/plan/sd-11-mb23-nhan-vat-tran.mdǀ và ǀdocs/STATUS.mdǀ.",
                "", "ǀcheck_archive_refs.pyǀ sạch. ǀui_smoke_battle.gdǀ báo ba kiểm tra HUD "
                "đạo cụ ở dòng 139, 141 và 149. Cả ba cũng báo trên worktree đích trước khi áp vòng 3."))
    (OUT / "GHI-CHU-D2-R3.md").write_text("\n".join(out).replace("ǀ", chr(96)) + "\n", encoding="utf-8")


def main():
    skeleton = json.loads(SKELETON.read_text(encoding="utf-8"))
    recorded = json.loads((GODOT / "so-do-chup.json").read_text(encoding="utf-8"))
    pose_sheets()
    weapon_sheet(skeleton["weapon_fit"], recorded["frames"])
    slope_sheet(recorded["slope"], recorded["frames"])
    hair_limits(skeleton)
    arm_zoom(skeleton, recorded)
    rollup(skeleton, recorded)
    SKELETON.write_text(json.dumps(skeleton, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
