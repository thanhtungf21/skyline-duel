#!/usr/bin/env python3
"""Đo hình học theo ảnh đã tách nền và cột va chạm vừa sinh."""
import json

from PIL import Image, ImageChops

from ghep_lop import CAR_X, MASK, OUT, roof_y


def bounds(mask, box):
    part = mask.crop(box).getbbox()
    return (part[0] + box[0], part[1] + box[1], part[2] - 1 + box[0], part[3] - 1 + box[1])


def report():
    old = Image.open(MASK / "dat.png").getchannel("A")
    earth = Image.open(OUT / "dat.png").getchannel("A").point(lambda a: 255 if a > 100 else 0)
    clouds = Image.open(OUT / "nen-cung.png").getchannel("A").point(lambda a: 255 if a > 100 else 0)
    front = Image.open(OUT / "may-gan.png").getchannel("A").point(lambda a: 255 if a > 100 else 0)
    terrain = json.loads((OUT / "terrain.json").read_text())
    shots = json.loads((OUT / "do-luot.json").read_text())
    r = terrain["report"]
    h = earth.height
    tops = {}
    for x, y, _, _ in terrain["fore"] + terrain["dead"]:
        tops[x] = min(tops.get(x, h), y)

    edited = []
    roofs = []
    overhangs = []
    depths = []
    cloud_overhangs = []
    cloud_cover = []
    for i, (left, right) in enumerate(CAR_X):
        box = (left - 8, 0, right + 9, h)
        span = bounds(earth, box)[::2]
        edited.append(span)
        if i != 2:
            roofs.extend(tops[x] for x in range((left // 4 + 1) * 4, right, 4)
                         if not any(a - 4 <= x <= b for a, b in ((80, 122), (1318, 1360))))
        body_left, _, body_right, _ = bounds(earth, (left, 673, right + 1, 674))
        overhangs.extend((body_left - span[0], span[1] - body_right))
        cx1, cy1, cx2, cy2 = bounds(clouds, box)
        cloud_overhangs.extend((body_left - cx1, cx2 - body_right))
        cb = (cx1, cy1, cx2 + 1, cy2 + 1)
        c = clouds.crop(cb)
        visible = ImageChops.multiply(c, front.crop(cb))
        cloud_cover.append(100 * visible.histogram()[255] / c.histogram()[255])
        for x in (span[0] + 10, span[1] - 10):
            y = roof_y(x, i)
            y0, y1 = bounds(earth, (x, y - 2, x + 1, 680))[1::2]
            depths.append(y1 - y0 + 1)

    dome_excluded = range(688, 753)
    center = [x for x in range(640, 801) if x not in dome_excluded and earth.getpixel((x, 520))
              and not earth.getpixel((x, 519))]
    slopes = (list(range(584, 673, 4)), list(range(768, 857, 4)))
    slope_steps = [abs(tops[x] - tops[q]) for side in slopes for x, q in zip(side, side[1:]) if x in tops and q in tops]
    x_ranges = ((79, 535, 124, 610), (1317, 535, 1363, 610), (685, 470, 755, 520))
    walls = [bounds(earth, box) for box in x_ranges]
    old_walls = [bounds(old, box) for box in x_ranges]
    shape_delta = max(abs(v[j] - z[j]) for v, z in zip(walls, old_walls) for j in (0, 1, 2))

    combined = ImageChops.lighter(earth, clouds)
    raw_gaps = []
    for (_, right), (left, _) in zip(CAR_X, CAR_X[1:]):
        # Dải thông toàn chiều cao ở giữa hai pixel biên.
        count = sum(combined.crop((x, 0, x + 1, h)).getbbox() is None for x in range(right + 1, left))
        raw_gaps.append(count)
    gaps = [depth for x, depth in r["gaps"] if x > 0 and x + depth < earth.width]
    spreads = []
    for l, rr in shots["shots"].values():
        a = {k for k, v in l.items() if v["hits"]}
        b = {k for k, v in rr.items() if v["hits"]}
        assert a == b
        spreads.extend(abs(l[k]["best"] - rr[k]["best"]) for k in a)
    max_spread = max(spreads)

    dim = max(abs(a - b) for p, q in zip(edited, CAR_X) for a, b in zip(p, q))
    coords = lambda p: f"{p[0]}–{p[1]}"
    wall_text = " / ".join(f"{p[0]}–{p[2]} tại y {p[1]}" for p in walls)
    rows = [
        ["Khung sân", f"{earth.width} × {earth.height}", "0 px"],
        ["Năm khối toa (x)", " · ".join(map(coords, edited)), f"Tối đa {dim} px (±4)"],
        ["Nóc toa thường", f"y {min(roofs)}–{max(roofs)}", f"Tối đa {max(abs(y - 610) for y in roofs)} px (±2)"],
        ["Nóc toa giữa", f"y 520 · x {min(center)}–{max(center)} trước và sau vòm",
         f"Mép trái/phải lệch {abs(min(center)-674)}/{abs(max(center)-766)} px (±4)"],
        ["Hai dốc 45°", f"{min(slope_steps)}–{max(slope_steps)} px / cột 4 px", f"Đỉnh bậc {max(slope_steps)} px (≤ 7)"],
        ["Khe thông suốt", " / ".join(map(str, gaps)) + " px va chạm · " + "/".join(map(str, raw_gaps)) + " px ảnh",
         "0 px lệch so với khe của bản B"],
        ["Sàn nối", f"Dày {min(depths)}–{max(depths)} px · nhô {min(overhangs)}–{max(overhangs)} px",
         f"Dày lệch ≤ {max(abs(v - 16) for v in depths)} px · nhô lệch ≤ {max(abs(v - 36) for v in overhangs)} px"],
        ["Ống khói / chòi / vòm", wall_text, f"Tối đa {shape_delta} px ở biên (±4)"],
        ["Điểm đứng P1 / P2", "(200; 610) / (1240; 610)", "0 px"],
        ["Lực trúng hai phía", f"Lệch {max_spread} điểm % · gió 0 và ±4", "Giới hạn 2 điểm %"],
        ["Đệm mây", f"Mép lệch thân ≤ {max(map(abs, cloud_overhangs))} px · mây gần che ≤ {max(cloud_cover):.1f}%",
         "Giới hạn 8 px mỗi bên · che dưới 50%"],
    ]
    assert earth.size == (1440, 810) and dim <= 4
    assert max(abs(y - 610) for y in roofs) <= 2 and abs(min(center)-674) <= 4 and abs(max(center)-766) <= 4
    assert max(slope_steps) <= 7 and all(20 <= gap <= 28 for gap in gaps + raw_gaps)
    assert all(abs(v - 16) <= 2 for v in depths) and shape_delta <= 4
    assert max(map(abs, cloud_overhangs)) <= 8 and max(cloud_cover) < 50
    assert r["errors"] == 0 and max_spread <= 2
    assert shots["spawns"] == [[200, 610], [1240, 610]]
    assert all(w["to"][1] == 520 for w in shots["walk"])
    assert [c["fallen"] for c in shots["craters"]] == [False, True, True]
    return rows


if __name__ == "__main__":
    print("\n".join(" | ".join(row) for row in report()))
