"""Dựng tờ duyệt NV0b vòng 2. Chạy python3 dung-to.py từ checkout Skyline Duel."""
import json
import runpy
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageOps

OUT = Path(__file__).resolve().parent
ROUND1 = OUT.parent / "nv0b"
GUIDES = OUT.parents[1] / "nv0b/khung-v2"
G = ("nam", "nu")
LABEL = {"nam": "Nam", "nu": "Nữ"}
POSES = ("Quỳ chờ", "Bò A", "Bò B", "Nằm cầm")

previous = runpy.run_path(str(ROUND1 / "dung-to.py"))
rgba, bounds, board, label_card, write, transform, cross = (
    previous[key] for key in ("rgba", "bounds", "board", "label_card", "write", "transform", "cross")
)
FIT, PILOT, GOLD, AQUA, SOFT, PALETTE, SIDE = (
    previous[key] for key in ("FIT", "PILOT", "GOLD", "AQUA", "SOFT", "PALETTE", "SIDE_MARKS")
)


def save(image, name):
    image.save(OUT / f"{name}.png", optimize=True)


def read(name):
    path = OUT / f"{name}.png"
    return rgba(path) if path.exists() else None


def raw(name):
    return rgba(OUT / "nguon" / f"{name}.png")


def dump(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


def front_targets(s):
    d = json.loads((GUIDES / "so-do-S2b.json").read_text())[s]
    half = d["ngang_nua_theo_H"]
    marks = {"sọ": (None, 200), "mắt": (600, 606), "cằm": (600, 780),
             "đáy cổ": (600, d["day_co_y"]), "đáy quần": (None, d["day_quan_y"]),
             "đế": (None, 1505), "eo": (None, d["eo_y"])}
    for side, sign in (("T", -1), ("P", 1)):
        for label, stop, y in (
            ("mỏm vai", d["rong_dau_vai_px"] / 2, d["dau_vai_y"]),
            ("mép delta", d["rong_vai_ngoai_px"] / 2, 780 + (.185 - .005) * 580),
            ("khuỷu", half["khuyu_x"] * 580, d["khuyu_y"]),
            ("cổ tay", half["co_tay_x"] * 580, d["co_tay_y"]),
        ):
            marks[f"{label} {side}"] = (600 + sign * stop, y)
    return marks


def front_fit(points, targets):
    # Căn bằng một hệ số chung, tối thiểu hóa RMS theo dọc trên các mốc nhìn được.
    pairs = [(points[key][1], targets[key][1]) for key in ("mắt", "cằm", "đáy cổ", "eo", "đế")]
    if points.get("sọ") is not None:
        pairs.append((points["sọ"][1], targets["sọ"][1]))
    source_mid, target_mid = [sum(col) / len(col) for col in zip(*pairs)]
    scale = (sum((a - source_mid) * (b - target_mid) for a, b in pairs) /
             sum((a - source_mid) ** 2 for a, _ in pairs))
    return scale, 600 - scale * points["mắt"][0], target_mid - scale * source_mid


def measurements(points, target, h, scale=1, dx=0, dy=0):
    marks = {key: [round(x * scale + dx, 1) if x is not None else None,
                   round(y * scale + dy, 1) if y is not None else None]
             for key, point in points.items() if point is not None for x, y in (point,)}
    delta = {}
    for key, goal in target.items():
        if key not in marks:
            delta[key] = None
            continue
        px = [round(a - b, 1) if a is not None and b is not None else None
              for a, b in zip(marks[key], goal)]
        delta[key] = {"px": px, "H": [round(n / h, 4) if n is not None else None for n in px]}
    return {"H_px": h, "scale": scale, "shift": [dx, dy], "mốc": marks, "chuẩn": target, "Δ": delta}


def fronts(config):
    results = {}
    for name, spec in config.items():
        targets = front_targets(name.rsplit("-", 1)[-1])
        marks = spec["mốc"]
        scale, dx, dy = front_fit(marks, targets)
        art = transform(raw(spec["nguồn"]), (1200, 1800), scale, dx, dy)
        save(art, name)
        results[name] = measurements(marks, targets, 580, scale, dx, dy) | {"nguồn": spec["nguồn"]}
    return results


def heads(config):
    results = {}
    for s in G:
        name = "dau-ngang-tron-" + s
        spec = config[s]
        points = spec["mốc"] | {"cổ": [700, 1060]}
        head = read(name)
        results[name] = measurements(points, SIDE, 732) | {
            "gốc cổ vòng 1": spec["cổ vòng 1"], "alpha tại gốc cổ": head.getpixel((700, 1060))[3]}
        hair_name = f"dau-ngang-{s}"
        if "tóc" not in spec:
            continue
        hair = spec["tóc"]
        scale, dx, dy = hair["căn"]
        layer = raw(f"r3-{s}")
        # Paintover tách riêng theo đường bao của tóc đọc từ lượt ImageGen.
        mask = Image.new("L", layer.size)
        ImageDraw.Draw(mask).polygon(list(map(tuple, hair["đa giác"])), fill=255)
        if "loại" in hair:
            ImageDraw.Draw(mask).polygon(list(map(tuple, hair["loại"])), fill=0)
        alpha = ImageChops.multiply(mask.filter(ImageFilter.GaussianBlur(1.3)), layer.getchannel("A"))
        layer.putalpha(alpha)
        layer = transform(layer, head.size, scale, dx, dy)
        if "mặt giữ nguyên" in hair:
            face = Image.new("L", head.size)
            for region in hair["mặt giữ nguyên"]:
                ImageDraw.Draw(face).polygon(list(map(tuple, region)), fill=255)
            protected = ImageChops.multiply(face.filter(ImageFilter.GaussianBlur(2)),
                                            head.getchannel("A").point(lambda a: 255 if a >= 128 else 0))
            layer.putalpha(ImageChops.subtract(layer.getchannel("A"), protected))
        head.alpha_composite(layer)
        save(head, hair_name)
        results[hair_name] = measurements(points, SIDE, 732) | {"căn lớp tóc": hair["căn"]}
    return results


def overlay(report):
    out = board((1920, 1400), "NV0b vòng 2 · Chồng khung S2b và đầu ngang",
                "Concept 50% alpha  ·  Xanh: mốc chuẩn  ·  Vàng: mốc đo  ·  Δ x/y hoặc Δy")
    names = [f"{kind}-{s}" for kind in ("chinh-dien", "chinh-dien-tron", "dau-ngang", "dau-ngang-tron") for s in G]
    for i, name in enumerate(names):
        x, y = 18 + (i % 4) * 475, 99 + (i // 4) * 647
        dat = report.get(name)
        item = None
        if dat:
            ref = rgba(GUIDES / f"khung-xuong-S2b-{name.rsplit('-', 1)[-1]}.png" if i < 4 else FIT / "head_side.png")
            item = Image.new("RGBA", ref.size, "#294059")
            item.alpha_composite(ref)
            art = read(name)
            art.putalpha(art.getchannel("A").point(lambda v: v // 2))
            item.alpha_composite(art)
            draw = ImageDraw.Draw(item)
            for key, (tx, ty) in dat["chuẩn"].items():
                for point, color in (((tx, ty), AQUA), (dat["mốc"].get(key), GOLD)):
                    if point is None:
                        continue
                    px, py = point
                    if px is None:
                        left, right = (100, 1100) if color == AQUA else (170, 1030)
                        draw.line((left, py, right, py), fill=color, width=3)
                    else:
                        cross(draw, point, color)
        label_card(out, (x, y, 453, 420), name, item)
        if dat:
            for j, (key, value) in enumerate(dat["Δ"].items()):
                column, row = divmod(j, 8)
                delta = previous["fmt_delta"](value)
                write(out, (x + 4 + 224*column, y + 423 + 24*row), f"{key}  {delta}", 12, SOFT)
    save(out, "chong-khung")


def shoulders():
    out = board((1570, 620), "So vai và cổ · S2 và S2b",
                "Vòng 1 bên trái, vòng 2 bên phải theo từng giới · mỗi cặp cùng tỉ lệ canvas")
    names = ("chinh-dien-nam-phong", "chinh-dien-nam", "chinh-dien-nu", "chinh-dien-nu")
    for i, name in enumerate(names):
        path = (ROUND1 if i % 2 == 0 else OUT) / f"{name}.png"
        image = rgba(path).crop((312, 740, 888, 1060)) if path.exists() else None
        label_card(out, (22 + i * 387, 108, 366, 426),
                   f"{'Nam' if i < 2 else 'Nữ'} · Vòng {1 + i % 2}", image)
    save(out, "so-vai")


def overview():
    out = board((1920, 1080), "NV0b vòng 2 · Set gốc Skyline Duel",
                "SD-11 · MB-22   /   Cổng A   /   Mặt B   /   Chính diện S2b")
    for i, s in enumerate(G):
        y = 99 + i * 393
        entries = [(f"chan-dung-{'nam-phong' if s == 'nam' else s}", "Chân dung", 152),
                   (f"chinh-dien-{s}", "Chính diện", 178), (f"chinh-dien-tron-{s}", "Chính diện trọc", 177),
                   (f"dau-ngang-{s}", "Đầu ngang", 178), (f"dau-ngang-tron-{s}", "Đầu ngang trọc", 184)]
        x = 26
        write(out, (x, y), LABEL[s], 25, GOLD, True)
        for name, caption, w in entries:
            label_card(out, (x, y + 40, w, 274), caption, read(name), True)
            x += w + 9
        label_card(out, (x, y + 40, 977, 135), "Thường · Chớp · Khóc · Buồn", read(f"bieu-cam-{s}"))
        label_card(out, (x, y + 181, 977, 183), "Quỳ chờ · Bò A · Bò B · Nằm cầm", read(f"dang-tran-{s}"), True)
    for i, (label, color) in enumerate(PALETTE.items()):
        x, y = 28 + i % 11 * 172, 907 + i // 11 * 68
        ImageDraw.Draw(out).rounded_rectangle((x, y, x + 36, y + 36), radius=5, fill=color)
        write(out, (x + 45, y - 4), label, 14)
        write(out, (x + 45, y + 17), color, 13, SOFT)
    save(out, "set-goc")


def reuse_screens():
    env = previous["read"].__globals__
    env.update(OUT=OUT, save=save, read=lambda n: read({"chinh-dien-nam-phong": "chinh-dien-nam",
                                                       "quy-nam-phong": "quy-nam"}.get(n, n)))
    previous["front_screens"]()
    previous["battle_screens"]()


def expressions(spec):
    for state, data in spec.items():
        original = read("dau-ngang-tron-nam")
        patch = transform(raw(f"r4-{state}"), original.size, *data["căn"])
        mask = Image.new("L", original.size)
        for points in data["vùng"]:
            ImageDraw.Draw(mask).polygon(list(map(tuple, points)), fill=255)
        patch.putalpha(ImageChops.multiply(mask.filter(ImageFilter.GaussianBlur(8)), patch.getchannel("A")))
        original.alpha_composite(patch)
        save(original, f"{state}-nam")
    old = rgba(ROUND1 / "bieu-cam-nam.png")
    out = Image.new("RGBA", (1580, 419))
    out.paste(old.crop((0, 0, 790, 419)), (0, 0))
    for i, (state, text) in enumerate((("khoc", "Khóc"), ("buon", "Buồn")), start=2):
        face = read(f"{state}-nam")
        if face is not None:
            face = face.crop((320, 280, 1170, 1180))
        previous["put"](out, face, (i * 395, 0, 395, 381))
        write(out, (i * 395 + 20, 390), text, 20, "#9baec1", True)
    save(out, "bieu-cam-nam")


def skirt_mask(body, polygon):
    region = Image.new("L", body.size)
    ImageDraw.Draw(region).polygon(list(map(tuple, polygon)), fill=255)
    box = region.getbbox()
    pixels = body.crop(box)
    mask = Image.new("L", pixels.size)
    mask.putdata([255 if inside and a and min(g, b) - r >= 7 else 0
                  for inside, (r, g, b, a) in zip(region.crop(box).getdata(), pixels.getdata())])
    result = Image.new("L", body.size)
    result.paste(mask, box[:2])
    return result


def battles(spec):
    pilot = rgba(PILOT)
    solid = pilot.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    expanded = solid.filter(ImageFilter.MaxFilter(5))
    results, views = {}, {}
    for s in G:
        head = read(f"dau-ngang-{s}")
        if head is None or s not in spec:
            continue
        sheet = Image.new("RGBA", pilot.size)
        removed = Image.new("L", pilot.size)
        results[s] = []
        image = raw(f"r5-{s}")
        for i, entry in enumerate(spec[s]):
            x0, x1, source_neck, polygon = entry
            cropped = image.crop((x0, 0, x1, image.height))
            box = bounds(cropped)
            bx0, bx1, floor, target_left, target_right = (
                (0, 360, 581, 65, 324), (370, 910, 581, 388, 884),
                (925, 1550, 582, 957, 1521), (1560, 2172, 581, 1596, 2103)
            )[i]
            scale = (target_right - target_left) / (box[2] - box[0])
            dx = target_left - scale * box[0]
            dy = floor - scale * (box[3] - 1)
            body = transform(cropped, pilot.size, scale, dx, dy)
            placement = (dx + scale * (source_neck[0] - x0), dy + scale * source_neck[1])
            misses, initial, total = None, None, None
            if polygon:
                points = [(dx + scale * (x - x0), dy + scale * y) for x, y in polygon]
                candidate = skirt_mask(body, points)
                outside = ImageChops.subtract(candidate, expanded)
                initial = ImageChops.multiply(outside, body.getchannel("A")).point(
                    lambda a: 255 if a >= 128 else 0).histogram()[255]
                removed = ImageChops.lighter(removed, outside)
                body.putalpha(ImageChops.subtract(body.getchannel("A"), outside))
                checked = skirt_mask(body, points)
                total = ImageChops.multiply(checked, body.getchannel("A")).point(
                    lambda a: 255 if a >= 128 else 0).histogram()[255]
                misses = ImageChops.subtract(checked, expanded).histogram()[255]
            body_box = bounds(body)
            ref_box = bounds(pilot.crop((bx0, 0, bx1, pilot.height)))
            ref_box = (ref_box[0] + bx0, ref_box[1], ref_box[2] + bx0, ref_box[3])
            hscale = .258 if i == 0 else .245
            body.alpha_composite(transform(head, pilot.size, hscale,
                                           placement[0] - hscale * 700, placement[1] - hscale * 1060))
            a = body.getchannel("A")
            outside_count = ImageChops.subtract(a.point(lambda v: 255 if v >= 128 else 0), expanded).histogram()[255]
            result = {"dáng": POSES[i], "gốc cổ atlas": [round(v, 1) for v in placement],
                      "căn thân": [scale, dx, dy], "tỉ lệ đầu R3": hscale,
                      "mốc đế Δy": body_box[3] - ref_box[3],
                      "V < 0,10 (%)": previous["ratio"](body), "pixel váy đếm": total,
                      "pixel váy vượt trước cắt": initial, "pixel váy vượt sau cắt": misses,
                      "pixel toàn dáng vượt atlas": outside_count, "bbox": bounds(body)}
            results[s].append(result)
            if i == 0:
                save(body.crop(bounds(body, 35)), f"quy-{s}")
            sheet.alpha_composite(body)
        save(sheet, f"dang-tran-{s}")
        sheet.putalpha(sheet.getchannel("A").point(lambda x: x // 2))
        view = pilot.copy()
        view.alpha_composite(sheet)
        highlight = Image.new("RGBA", pilot.size, "#ff453e")
        highlight.putalpha(removed.point(lambda x: x * 3 // 4))
        view.alpha_composite(highlight)
        draw = ImageDraw.Draw(view)
        for pose in results[s]:
            cross(draw, pose["gốc cổ atlas"], AQUA)
        views[s] = view
    canvas = board((1540, 1010), "Dáng trận · Chồng atlas Phi công",
                   "Concept 50%  ·  Xanh: gốc cổ  ·  Đỏ: vùng váy vượt atlas trước khi giới hạn alpha")
    for i, s in enumerate(G):
        y = 104 + i * 390
        label_card(canvas, (22, y, 1496, 370), LABEL[s], views.get(s))
    for i, key in enumerate(("body_ground_0", "body_ground_1", "body_ground_2", "body_hold")):
        label_card(canvas, (22 + i * 380, 866, 360, 134), f"Fit · {key}", rgba(FIT / f"{key}.png"), True)
    save(canvas, "chong-khung-tran")
    return results


def main():
    config = json.loads((OUT / "moc-nguon.json").read_text())
    report = fronts(config["chính diện"]) | heads(config["đầu ngang"])
    expressions(config.get("biểu cảm", {}))
    battle = battles(config.get("trận", {}))
    overlay(report)
    shoulders()
    overview()
    reuse_screens()
    dump(OUT / "so-do-set.json", {"mẫu": report, "trận": battle})


if __name__ == "__main__":
    main()
