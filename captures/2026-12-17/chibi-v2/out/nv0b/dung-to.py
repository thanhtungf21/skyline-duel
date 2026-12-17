"""Dựng ảnh duyệt NV0b từ ảnh nguồn và mốc đọc tay. Python 3 + Pillow."""
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
BODY = ROOT / "art/equipment/body/chuan"
FIT = BODY / "fit"
PILOT = ROOT / "art/equipment/outfit_male_pilot_battle.png"
GUIDE = OUT.parents[1] / "nv0b/khung/khung-xuong-S2.png"
HUD = ROOT / "captures/2026-12-17/art-gunny-mobi/out/c0c/hud-dai-V25c.png"
SCREEN = ROOT / "screenshots"
LANCZOS = Image.Resampling.LANCZOS
BG, PANEL, INK, SOFT, GOLD, AQUA = "#111f2d", "#20354a", "#f3f6fa", "#aec3d4", "#ffce76", "#77e2db"
VARIANTS = {"nam-phong": "Nam · áo phông", "nam-ba-lo": "Nam · áo ba lỗ", "nu": "Nữ · áo phông"}
PALETTE = {
    "Da": "#F9BF9F", "Bóng da": "#D98980", "Má": "#EE8D91", "Tóc": "#874530",
    "Tròng nam": "#C5761B", "Tròng nữ": "#208982", "Kem": "#FFF1D6", "Viền nam": "#278986",
    "Viền nữ": "#E6786F", "Quần": "#245B63", "Váy": "#28777A", "Giày": "#286469",
    "Đế": "#EFDAB6", "Đai": "#784935", "Vàng": "#DFAA43",
    "Nét da": "#6B3A2E", "Nét tóc": "#4F271E", "Nét kem": "#86664D",
    "Nét vải/giày": "#163842", "Nét san hô": "#8B453F", "Nét vàng": "#79501F",
}
FRONT_MARKS = {"sọ": (None, 200), "mắt": (600, 548), "cằm": (600, 780),
               "vai": (None, 838), "rộng vai": (551,), "đáy quần": (None, 1140),
               "đế": (None, 1505), "cổ": (58,)}
SIDE_MARKS = {"sọ": (None, 366), "mắt": (922, 790), "cằm": (None, 1098),
              "cổ": (700, 1060), "tai": (605, 862)}


def rgba(path):
    return Image.open(path).convert("RGBA")


def save(art, name):
    art.save(OUT / (name + ".png"), optimize=True)


def read(name):
    path = OUT / (name + ".png")
    return rgba(path) if path.exists() else None


def source(name):
    return rgba(OUT / "nguon" / (name + ".png"))


def bounds(art, threshold=128):
    return art.getchannel("A").point(lambda a: 255 if a >= threshold else 0).getbbox()


def write(art, xy, label, px=22, color=INK, bold=False):
    weight = "Bold" if bold else "Regular"
    font = ImageFont.truetype(f"/usr/share/fonts/truetype/noto/NotoSans-{weight}.ttf", px)
    ImageDraw.Draw(art).text(xy, label, font=font, fill=color)


def board(size, title, subtitle):
    art = Image.new("RGBA", size, BG)
    write(art, (34, 16), title, 34, GOLD, True)
    write(art, (36, 65), subtitle, 17, SOFT)
    return art


def put(art, item, box, trim=False):
    x, y, w, h = box
    if item is None:
        write(art, (x + 8, y + h // 2 - 12), "Chưa có mẫu", 16, SOFT)
        return
    if trim:
        item = item.crop(bounds(item, 35))
    item = ImageOps.contain(item, (w, h), LANCZOS)
    art.alpha_composite(item, (x + (w - item.width) // 2, y + (h - item.height) // 2))


def label_card(art, box, caption, item, trim=False):
    x, y, w, h = box
    ImageDraw.Draw(art).rounded_rectangle((x, y, x + w, y + h), 12, fill=PANEL)
    write(art, (x + 12, y + 7), caption, 17, GOLD, True)
    put(art, item, (x + 6, y + 32, w - 12, h - 38), trim)


def transform(art, size, scale, dx, dy):
    """Áp dụng một hệ số đồng nhất và tịnh tiến lên toàn tranh."""
    return art.transform(size, Image.Transform.AFFINE,
                         (1 / scale, 0, -dx / scale, 0, 1 / scale, -dy / scale),
                         Image.Resampling.BICUBIC)


def align(name, spec):
    source_name = spec.get("input", name)
    art = source(source_name)
    size = tuple(spec["canvas"])
    scale = spec["scale"]
    dx, dy = spec["shift"]
    if scale > 1:
        raise ValueError(f"{name}: nguồn thiếu mật độ ({scale:.3f}×)")
    aligned = transform(art, size, scale, dx, dy)
    save(aligned, name)
    marks = {}
    for label, point in spec.get("marks", {}).items():
        if point is None:
            marks[label] = None
        elif len(point) == 1:
            marks[label] = [round(point[0] * scale, 2)]
        else:
            x, y = point
            marks[label] = [round(x * scale + dx, 2) if x is not None else None,
                            round(y * scale + dy, 2)]
    standard, height = (FRONT_MARKS, 580) if size == (1200, 1800) else (SIDE_MARKS, 732)
    delta = {}
    for label, target in standard.items():
        value = marks.get(label)
        if value is None:
            delta[label] = None
            continue
        px = [round(a - b, 2) if a is not None and b is not None else None
              for a, b in zip(value, target)]
        delta[label] = {"px": px, "H": [round(n / height, 4) if n is not None else None for n in px]}
    return {"source": source_name, "source_size": art.size, "canvas": size, "scale": scale, "shift": (dx, dy),
            "reference_H": height, "bbox_alpha_128": bounds(aligned), "marks": marks, "delta": delta}


def ratio(art):
    """Tỉ lệ V < 0,10 trên tập alpha ≥ 128, max(R,G,B)/255."""
    red, green, blue, alpha = art.split()
    value = ImageChops.lighter(ImageChops.lighter(red, green), blue)
    dark = value.point(lambda v: 255 if v <= 25 else 0)
    mask = alpha.point(lambda a: 255 if a >= 128 else 0)
    count = mask.histogram()[255]
    return round(100 * ImageChops.multiply(dark, mask).histogram()[255] / count, 3) if count else None


def overview():
    for sex, variants in (("nam", ["nam-phong", "nam-ba-lo"]), ("nu", ["nu"])):
        can = board((1920, 1080), f"NV0b · Set gốc {'nam' if sex == 'nam' else 'nữ'}",
                    "SD-11 · MB-22    /    Cổng A    /    Mặt B    /    Chính diện S2")
        for index, variant in enumerate(variants):
            x = 34 + index * 523
            avatar_width = 225 if sex == "nam" else 310
            front_width = 266 if sex == "nam" else 310
            label_card(can, (x, 105, avatar_width, 280), VARIANTS[variant], read("chan-dung-" + variant), True)
            label_card(can, (x + avatar_width + 13, 105, front_width, 427), "Chính diện S2", read("chinh-dien-" + variant), True)
        x = 1080 if sex == "nam" else 680
        bald_width = 242 if sex == "nam" else 310
        side_width = 250 if sex == "nam" else 425
        side_x = x + bald_width + 14
        label_card(can, (x, 105, bald_width, 427), "Chính diện trọc", read("chinh-dien-tron-" + sex), True)
        label_card(can, (side_x, 105, side_width, 256), "Đầu ngang · tóc", read("dau-ngang-" + sex), True)
        label_card(can, (side_x + side_width + 14, 105, side_width, 256), "Đầu ngang · trọc", read("dau-ngang-tron-" + sex), True)
        label_card(can, (side_x, 371, 2*side_width+14, 161), "Thường · chớp · khóc · buồn", read("bieu-cam-" + sex))
        for index, variant in enumerate(variants):
            pose_width = 916 if sex == "nam" else 1852
            label_card(can, (34 + index * 936, 548, pose_width, 285),
                       VARIANTS[variant] + "  ·  Quỳ / bò A / bò B / nằm cầm", read("dang-tran-" + variant))
        draw = ImageDraw.Draw(can)
        write(can, (36, 855), "Bảng màu mục tiêu", 20, GOLD, True)
        for index, (caption, color) in enumerate(PALETTE.items()):
            x, y = 36 + index % 11 * 168, 895 + index // 11 * 69
            draw.rounded_rectangle((x, y, x + 42, y + 42), 7, fill=color)
            write(can, (x + 50, y - 1), caption, 15)
            write(can, (x + 50, y + 21), color, 14, SOFT)
        save(can, "set-goc" if sex == "nam" else "set-goc-nu")


def avatar_frame(art, size):
    frame = rgba(HUD).crop((0, 79, 225, 304))
    slot = Image.new("RGBA", frame.size)
    put(slot, art, (12, 15, 199, 200), True)
    mask = Image.new("L", frame.size)
    d = ImageDraw.Draw(mask)
    d.ellipse((31, 29, 193, 197), fill=255)
    d.polygon([(0, 158), (27, 146), (71, 158), (77, 188), (36, 225), (0, 225)], fill=0)
    slot.putalpha(ImageChops.multiply(slot.getchannel("A"), mask))
    frame.alpha_composite(slot)
    return frame.resize((size, size), LANCZOS)


def avatar_sheet():
    can = board((1050, 337), "Chân dung trong khung V25c", "Khung bên trái dải HUD  •  152 px và 76 px")
    for index, (variant, caption) in enumerate(VARIANTS.items()):
        x = 34 + index * 335
        write(can, (x + 10, 105), caption, 18, GOLD, True)
        art = read("chan-dung-" + variant)
        if art is not None:
            can.alpha_composite(avatar_frame(art, 152), (x, 137))
            can.alpha_composite(avatar_frame(art, 76), (x + 172, 175))
            write(can, (x + 44, 292), "152 px", 16, SOFT)
            write(can, (x + 185, 255), "76 px", 16, SOFT)
    save(can, "khung-avatar")


def compare_screen(original, test, width, name, caption):
    height = round(original.height * width / original.width)
    board_art = board((2 * width + 36, height + 132), caption, f"Ảnh ghép 2D · mỗi khung {width} × {height} · cùng chiều cao nhân vật")
    for index, (label, image) in enumerate((("Hiện tại", original), ("Set gốc", test))):
        x = 12 + index * (width + 12)
        write(board_art, (x, 103), label, 17, GOLD, True)
        board_art.alpha_composite(image.resize((width, height), LANCZOS), (x, 126))
    save(board_art, name)


def place_at_height(background, art, x, sole, height):
    crop = art.crop(bounds(art, 128))
    width = round(crop.width * height / crop.height)
    background.alpha_composite(crop.resize((width, height), LANCZOS),
                               (round(x - width / 2), sole - height))


def front_screens():
    male = read("chinh-dien-nam-phong")
    if male is None:
        return
    cases = [
        ("02-sanh-d1-960.png", "sanh", "Sảnh", (96, 145, 213, 339), 153, 338, 192,
         (153, 294, 79), "#234559", "#F3F4E9", "#B2D2C5"),
        ("04-tui-trang-bi-d1-960.png", "tui", "Túi trang bị", (146, 124, 256, 298), 200, 298, 173,
         (200, 235, 64), "#DBEDE2", "#F5F6EC", "#C7DDD0"),
    ]
    for file, slug, title, area, x, sole, height, circle, bg, inside, ring in cases:
        original = rgba(SCREEN / "sd-11/than-chinh-dien" / file)
        mock = original.copy()
        fill = Image.new("RGBA", mock.size, bg)
        cx, cy, radius = circle
        draw = ImageDraw.Draw(fill)
        draw.ellipse((cx-radius, cy-radius, cx+radius, cy+radius), fill=inside, outline=ring, width=3)
        mock.paste(fill.crop(area), area)
        if slug == "tui":
            # Rìa dưới nền Túi được che bởi ô vũ khí trong ảnh gốc.
            mock.paste(original.crop((146, 298, 256, 302)), (146, 298))
        place_at_height(mock, male, x, sole, height)
        compare_screen(original, mock, 960, f"ghep-{slug}-960", title + " · nam áo phông")
        if slug == "sanh":
            compare_screen(original, mock, 640, "ghep-sanh-640", title + " · nam áo phông")


def compare_layers():
    data = json.loads((BODY / "layers.json").read_text())
    for category, output, keys, portrait_keys in (
        ("glasses", "thu-kinh", (None, "glasses_round", "glasses_lam"), ("Không kính", "Kính tròn", "Kính lam")),
        ("hat", "thu-mu-phi-cong", (None, "hat_aviator"), ("Đầu gốc", "Mũ Phi công")),
    ):
        head_names = [f"dau-ngang-tron-{sex}" for sex in ("nam", "nu")]
        if category == "hat":
            head_names = ["dau-ngang-nam", "dau-ngang-tron-nam", "dau-ngang-nu", "dau-ngang-tron-nu"]
        rows = 2
        cols = len(keys) * (2 if category == "hat" else 1)
        can = board((34 + 346 * cols, 785),
                    "Thử kính model B" if category == "glasses" else "Thử mũ Phi công",
                    "Lớp hiện tại dùng nguyên origin và scale trong layers.json")
        for index, name in enumerate(head_names):
            head = read(name)
            if head is None:
                continue
            row = index // 2 if category == "hat" else index
            column_offset = index % 2 * 2 if category == "hat" else 0
            char = ("Nam" if name.endswith("-nam") else "Nữ") + (" trọc" if "-tron-" in name else " có tóc")
            for column, (key, label) in enumerate(zip(keys, portrait_keys)):
                view = head.copy()
                if key is not None:
                    item = data[category][key]["side"]
                    patch = rgba(BODY / item["texture"])
                    view.alpha_composite(patch.resize(tuple(item["size"]), LANCZOS), tuple(item["origin"]))
                crop = (450, 560, 1170, 1080) if category == "glasses" else (180, 205, 1265, 1270)
                label_card(can, (22 + 346 * (column + column_offset), 104 + row * 331, 330, 315),
                           char + " · " + label, view.crop(crop))
        save(can, output)


def cross(draw, xy, color):
    x, y = xy
    draw.line((x - 13, y, x + 13, y), fill=color, width=4)
    draw.line((x, y - 13, x, y + 13), fill=color, width=4)


def fmt_delta(row):
    if row is None:
        return "—"
    px, h = [], []
    for value, fraction in zip(row["px"], row["H"]):
        if value is not None:
            px.append(f"{value:+.0f}")
            h.append(f"{fraction:+.3f}")
    return f"{'/'.join(px)} px  ·  {'/'.join(h)}H"


def overlays(report):
    available = list(report.items())
    can = board((1650, 102 + ((len(available) + 3) // 4) * 540 + 300),
                "Chồng khung · S2 và đầu ngang",
                "Ma-nơ-canh ở dưới · concept alpha 50% · xanh chuẩn · vàng mẫu · Δ x/y hoặc Δ kích thước")
    for i, (name, data) in enumerate(available):
        x, y = 20 + i % 4 * 410, 108 + i // 4 * 540
        ref = rgba(GUIDE if name.startswith("chinh-dien") else FIT / "head_side.png")
        model = read(name)
        if model is None:
            continue
        layered = Image.new("RGBA", ref.size, "#294059")
        layered.alpha_composite(ref)
        model.putalpha(model.getchannel("A").point(lambda a: a // 2))
        layered.alpha_composite(model)
        draw = ImageDraw.Draw(layered)
        standard = FRONT_MARKS if name.startswith("chinh-dien") else SIDE_MARKS
        for key, target in standard.items():
            if len(target) == 1:
                continue
            rx, ry = target
            if rx is None:
                draw.line((layered.width * .15, ry, layered.width * .85, ry), fill=AQUA, width=3)
            else:
                cross(draw, (rx, ry), AQUA)
            actual = data["marks"].get(key)
            if actual and actual[0] is not None:
                cross(draw, actual, GOLD)
            elif actual:
                draw.line((layered.width * .20, actual[1], layered.width * .80, actual[1]), fill=GOLD, width=3)
        label_card(can, (x, y, 390, 345), name, layered)
        for j, (key, entry) in enumerate(data["delta"].items()):
            write(can, (x + 5, y + 354 + j * 22), f"{key}: {fmt_delta(entry)}", 14)
    y = 102 + ((len(available) + 3) // 4) * 540
    for i, key in enumerate(("body_ground_0", "body_ground_1", "body_ground_2", "body_hold")):
        label_card(can, (20 + i * 410, y + 27, 390, 223), f"Fit · {key}",
                   rgba(FIT / f"{key}.png"), True)
    write(can, (30, y + 263), "Fit trận ở hệ tọa độ rig riêng. Xem chong-khung-tran.png và phương pháp trong ghi chú.", 17, SOFT)
    save(can, "chong-khung")


def expression_sheet(sex):
    names = [f"dau-ngang-tron-{sex}"] + [f"{state}-{sex}" for state in ("chop", "khoc", "buon")]
    if read(names[0]) is None:
        return
    can = Image.new("RGBA", (4 * 395, 419))
    for index, (name, caption) in enumerate(zip(names, ("Thường", "Chớp mắt", "Khóc", "Buồn"))):
        art = read(name)
        view = art.crop((320, 280, 1170, 1180)) if art is not None else None
        put(can, view, (index * 395, 0, 395, 381))
        write(can, (index * 395 + 20, 390), caption, 20, "#9baec1", True)
    save(can, "bieu-cam-" + sex)


def battles(specs):
    results = {}
    for variant, spec in specs.items():
        raw = source("dang-tran-" + variant)
        sheet = Image.new("RGBA", (2172, 724))
        poses = []
        for i, pose in enumerate(spec):
            view = raw.crop(tuple(pose["crop"]))
            if variant == "nam-ba-lo":
                view.putalpha(view.getchannel("A").point(lambda a: a if a >= 48 else 0))
            scale = pose["scale"]
            dx, dy = pose["shift"]
            if scale > 1:
                raise ValueError(f"{variant}: dáng {i+1} thiếu mật độ ({scale:.3f}×)")
            part = transform(view, sheet.size, scale, dx, dy)
            sheet.alpha_composite(part)
            bbox = bounds(part)
            ref_box = pose["ref_bbox"]
            axis_delta = [a-b for a,b in zip(bbox, ref_box)]
            shift_x = dx - pose["crop"][0] * scale
            marks = {name: [round(point[0]*scale + shift_x), round(point[1]*scale + dy)]
                     for name, point in pose["moc_nguon"].items()}
            marks["đường sàn y"] = bbox[3] - 1
            measurements = {"bbox_alpha_128": bbox, "gan_den_pct": ratio(part), **pose,
                            "moc_atlas": marks, "delta_bbox_px": axis_delta,
                            "delta_bbox_H": [round(d / 732, 4) for d in axis_delta]}
            if variant == "nu":
                measurements["vay_so_atlas"] = skirt_overlap(part, pose["vung_vay_nguon"], shift_x, dy)
            poses.append(measurements)
            if i == 0:
                save(part.crop(bounds(part, 35)), "quy-" + variant)
        save(sheet, "dang-tran-" + variant)
        results[variant] = poses
    return results


def skirt_overlap(pose, polygon, dx, dy):
    """Đo proxy trên atlas Phi công: pixel mòng két trong vùng váy đọc tay."""
    mask = Image.new("L", pose.size)
    ImageDraw.Draw(mask).polygon([(x+dx, y+dy) for x,y in polygon], fill=255)
    old_alpha = rgba(PILOT).getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    expanded = old_alpha.filter(ImageFilter.MaxFilter(5))
    x0, y0, x1, y1 = mask.getbbox()
    outside = total = 0
    for x in range(x0, x1):
        for y in range(y0, y1):
            if not mask.getpixel((x, y)):
                continue
            r, g, b, a = pose.getpixel((x, y))
            if a >= 128 and min(g, b) - r >= 7:
                total += 1
                outside += not expanded.getpixel((x, y))
    return {"so_px_vung_mong_ket": total, "ngoai_bien_atlas_no_2px": outside,
            "phan_tram_ngoai": round(100*outside/total, 3) if total else None}


def battle_overlay(atlas):
    if not atlas:
        return
    old = rgba(PILOT)
    can = board((1470, 1320), "Chồng dáng · Atlas Phi công",
                "Phi công ở dưới · lớp mới alpha 50% · căn tâm X hộp bao và đường sàn từng dáng")
    for i, (variant, poses) in enumerate(atlas.items()):
        art = read("dang-tran-" + variant)
        art.putalpha(art.getchannel("A").point(lambda a: a//2))
        view = old.copy()
        view.alpha_composite(art)
        draw = ImageDraw.Draw(view)
        for pose in poses:
            end = pose["moc_atlas"]["đường sàn y"]
            x1, _, x2, _ = pose["ref_bbox"]
            draw.line((x1, end, x2, end), fill=AQUA, width=3)
            cross(draw, pose["moc_atlas"]["mắt"], GOLD)
        label_card(can, (32, 107+i*399, 1400, 383), VARIANTS[variant], view)
    save(can, "chong-khung-tran")


def battle_screens():
    male, female = read("quy-nam-phong"), read("quy-nu")
    if male is None or female is None:
        return
    import runpy
    nv0 = runpy.run_path(str(OUT.parent / "nv0/dung-to.py"))
    original = rgba(SCREEN / "sd-02/phong-va-tran/02-tran-cau-vong-960.png")
    mock = nv0["bare_reference"]()
    place_at_height(mock, male, 222, 316, 50)
    # Ảnh đích chỉ thấy P1. Lấy ảnh P2 ở ảnh Cầu Vồng mở màn của NV0
    # rồi đặt P2 gốc và P2 concept ở cùng vị trí đế trong hai ảnh ghép.
    sole = 261
    old_p2 = nv0["old_p2"]()
    old_height = 42
    place_at_height(original, old_p2, 772, sole, old_height)
    place_at_height(mock, ImageOps.mirror(female), 772, sole, old_height)
    for width in (960, 640):
        compare_screen(original, mock, width, f"ghep-tran-{width}", "Cầu Vồng · nam áo phông và nữ")


def main():
    for variant in VARIANTS:
        name = "chan-dung-" + variant
        if (OUT / "nguon" / (name + ".png")).exists():
            art = source(name)
            if min(art.size) < 1024:
                raise ValueError(f"{name}: nguồn nhỏ hơn 1024 px")
            save(ImageOps.contain(art, (1024, 1024), LANCZOS), name)
    measurements = OUT / "moc-nguon.json"
    specs = json.loads(measurements.read_text()) if measurements.exists() else {}
    report = {name: align(name, spec) for name, spec in specs.get("mau", {}).items()}
    atlas = battles(specs.get("tran", {}))
    battle_overlay(atlas)
    for sex in ("nam", "nu"):
        expression_sheet(sex)
    overview()
    avatar_sheet()
    overlays({name: data for name, data in report.items()
              if name.startswith(("chinh-dien-", "dau-ngang-"))})
    compare_layers()
    front_screens()
    battle_screens()
    (OUT / "so-do-set.json").write_text(json.dumps(
        {"mau": report, "tran": atlas}, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
