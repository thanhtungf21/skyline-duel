"""Vá NV0e trên bộ cân tay đã duyệt, giữ hệ tọa độ SK1."""
from math import exp, hypot
from pathlib import Path
from runpy import run_path
from shutil import copyfile
from statistics import mean, median

from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent
BASE_DIR = OUT.parent / "nv0e-v2-can-tay"
BASE = run_path(str(OUT.parent / "nv0e-v2" / "dung-nv0e.py"))
BASE["save_palette"].__globals__["OUT"] = OUT
SOURCES = {"nam": "chinh-dien-nam-ao-phong.png", "nu": "chinh-dien-nu.png"}
COLORS = {"nam": (255, 159, 15), "nu": (6, 245, 224)}
CURVE = {"nam": (.43, 225), "nu": (.75, 118)}
# Mép trong nét tròng theo NV0d, mỗi hàng là y, x trái, x phải.
IRIS = {
    "nam": (
        [(512, 532, 532), (516, 522, 540), (522, 514, 545), (530, 508, 551),
         (540, 504, 554), (552, 503, 556), (562, 502, 556), (572, 505, 553),
         (582, 512, 548), (588, 518, 542), (592, 529, 535), (593, 532, 532)],
        [(512, 672, 672), (516, 666, 680), (522, 658, 685), (530, 652, 692),
         (540, 648, 696), (552, 646, 698), (562, 645, 698), (572, 648, 695),
         (582, 653, 689), (588, 659, 682), (592, 669, 673), (593, 672, 672)],
    ),
    "nu": (
        [(507, 533, 533), (511, 522, 536), (517, 515, 543), (525, 507, 550),
         (534, 503, 556), (547, 500, 559), (558, 500, 560), (569, 503, 557),
         (579, 509, 552), (586, 517, 544), (589, 526, 535), (590, 531, 531)],
        [(507, 674, 674), (511, 671, 684), (517, 659, 688), (525, 653, 695),
         (534, 646, 699), (546, 644, 702), (553, 643, 702), (564, 643, 700),
         (575, 647, 694), (584, 654, 688), (588, 661, 681), (590, 670, 675),
         (591, 673, 673)],
    ),
}
PUPIL = {"nam": ((533, 551, 9, 17), (670, 551, 10, 17)),
         "nu": ((533, 551, 12, 19), (670, 551, 12, 19))}


def spline(y, knots, index):
    for j, (left, right) in enumerate(zip(knots, knots[1:])):
        if y <= right[0]:
            before = knots[max(0, j - 1)]
            after = knots[min(len(knots) - 1, j + 2)]
            step = right[0] - left[0]
            t = (y - left[0]) / step
            u, v = left[index], right[index]
            a = (v - before[index]) * step / (right[0] - before[0])
            b = (after[index] - u) * step / (after[0] - left[0])
            return u + (a + (3 * (v - u) - 2 * a - b + (2 * (u - v) + a + b) * t) * t) * t
    return knots[-1][index]


def trace(knots, x, y):
    start, end = knots[0][0], knots[-1][0]
    if not start <= y <= end:
        return False
    return spline(y, knots, 1) <= x <= spline(y, knots, 2)


def coverage(knots, x, y):
    offsets = (-.375, -.125, .125, .375)
    return round(255 * sum(trace(knots, x + u, y + v)
                           for v in offsets for u in offsets) / 16)


def curve(value, gamma, white):
    # Đi qua 0, tăng đều cho tới vai cong và tiến ngang ở vùng sáng.
    u = (max(0, value) / white) ** gamma
    shoulder = .86
    if u > shoulder:
        # Vai bậc hai, nối tiếp tuyến và chạm 250 ở điểm sáng nhất.
        if gamma > .5:
            u = 1 - (1 - shoulder) * exp(-(u - shoulder) / (1 - shoulder))
        else:
            v = min(1, (u - shoulder) / (2 * (1 - shoulder)))
            u = shoulder + (1 - shoulder) * v * (2 - v)
    return min(250, round(u * 250))



def unmix(rgb, color):
    neutral = [255 * v / c for v, c in zip(rgb, color)]
    # Độ sáng sau khi chia theo màu nhân, cân trọng số theo biên độ kênh.
    return sum(v * c * c for v, c in zip(neutral, color)) / sum(c * c for c in color)


def outer_rim(inner, sex, index):
    # Nét phía mũi ở nam rộng hơn phía trong mống mắt. Vành nữ
    # dùng chính độ dày mực 3–5 px đo từ NV0d.
    left, right = ((5, 5), (4, 6))[index] if sex == "nam" else ((4, 4), (4, 5))[index]
    start, end = inner[0][0], inner[-1][0]
    middle = (start + end) / 2
    return [(y + (y - middle) * 9 / (end - start),
             x0 - left * min(1, (y - start) / 9, (end - y) / 9),
             x1 + right * min(1, (y - start) / 9, (end - y) / 9))
            for y, x0, x1 in inner]



def restore_iris(layers, source, sex):
    result = Image.new("RGBA", BASE["SIZE"])
    eye = layers["mat-trang"]
    color = COLORS[sex]
    glare = layers["mat-sang"].getchannel("A")
    records = []
    for index, (knots, (cx, cy, rx, ry)) in enumerate(zip(IRIS[sex], PUPIL[sex])):
        box = (min(k[1] for k in knots) - 8, knots[0][0] - 4,
               max(k[2] for k in knots) + 9, knots[-1][0] + 7)
        clean = {}
        holes = []
        rim = outer_rim(knots, sex, index)
        for y in range(box[1], box[3]):
            for x in range(box[0], box[2]):
                a = coverage(knots, x, y)
                rim_alpha = coverage(rim, x, y)
                rgb = source.getpixel((x, y))[:3]
                if a:
                    if glare.getpixel((x, y)) > 16 or min(rgb) >= 105:
                        holes.append((x, y, a))
                    else:
                        clean[x, y] = (unmix(rgb, color), a)
                # Mép nền phía mũi của mắt nam là da, trừ nét mực ôm tròng.
                nose_side = (x >= 548 if index == 0 else x <= 652)
                if sex == "nam" and nose_side and 512 <= y <= 593 and not a:
                    old = eye.getpixel((x, y))
                    if max(rgb) <= 59 and rim_alpha:
                        eye.putpixel((x, y), (*rgb, 255))
                    elif not rim_alpha and min(old[:3]) > 120 and min(rgb) > 70:
                        eye.putpixel((x, y), (0, 0, 0, 0))
                if a:
                    eye.putpixel((x, y), (8, 5, 4, 255))
                elif rim_alpha:
                    ink = rgb if max(rgb) <= 53 else (25, 14, 9)
                    weight = 1 if max(rgb) <= 53 else rim_alpha / 255
                    eye.putpixel((x, y), blend_pixel(
                        eye.getpixel((x, y)), (*ink, 255), weight))

        outline = {pt: value for pt, (value, a) in clean.items() if a >= 128}
        for x, y, a in holes:
            nearby = sorted((hypot(x - xx, y - yy), v) for (xx, yy), v in outline.items())[:18]
            weights = [1 / max(1, d) ** 3 for d, _ in nearby]
            clean[x, y] = (sum(w * v for w, (_, v) in zip(weights, nearby)) / sum(weights), a)

        for (x, y), (value, a) in clean.items():
            gray = curve(value, *CURVE[sex])
            rad = hypot((x - cx) / rx, (y - cy) / ry)
            weight = 1 - BASE["smooth"]((rad - .78) / .27)
            gray = round(gray + (min(gray, 39) - gray) * weight)
            # Màu mặc định tái hiện độ sáng NV0d bằng phép nhân và hòa alpha
            # lên đáy trung tính của lớp mắt trắng. Alpha hình học vẫn chặn ngoài nét.
            color_at_gray = [gray * c / 255 for c in color]
            base = (8, 5, 4)
            wanted = [value * c / 255 for c in color]
            delta = [u - v for u, v in zip(color_at_gray, base)]
            energy = sum(v * v for v in delta)
            signal = sum((u - v) * d for u, v, d in zip(wanted, base, delta))
            opacity = max(0, min(1, signal / energy)) if energy else 0
            result.putpixel((x, y), (gray, gray, gray, round(a * opacity)))
            records.append((x, y, gray, a))
    # Bỏ vụn trắng từ khuôn tròng cũ phía sống mũi sau khi gắn viền.
    if sex == "nam":
        for box in ((548, 511, 565, 543), (636, 519, 647, 543)):
            clear(eye, box, lambda x, y: min(eye.getpixel((x, y))[:3]) > 118)
        # Nối nét mí vào viền tròng ở hai góc trong, trên lớp mực cố định.
        joins = (
            ((544, 513, 557, 528), [(545, 514), (549, 514), (552, 517), (554, 521),
                                   (555, 524), (555, 525), (555, 526),
                                   (552, 521), (549, 520), (545, 514)]),
            ((641, 516, 656, 532), [(654, 517), (651, 517), (647, 519), (645, 523),
                                   (644, 525), (644, 527), (643, 529),
                                   (647, 524), (650, 523), (654, 517)]),
        )
        for box, points in joins:
            patch = Image.new("RGBA", eye.size)
            paint_shape(patch, box, points, lambda x, y: (31, 16, 9))
            for y in range(box[1], box[3]):
                for x in range(box[0], box[2]):
                    if not result.getpixel((x, y))[3]:
                        ink = patch.getpixel((x, y))
                        eye.putpixel((x, y), blend_pixel(eye.getpixel((x, y)),
                                                        (*ink[:3], 255), ink[3] / 255))
    else:
        for x, y in ((649, 521), (648, 522), (647, 524), (646, 525)):
            if min(eye.getpixel((x, y))[:3]) > 95:
                eye.putpixel((x, y), (34, 17, 10, 255))
    layers["mat-trong"] = result
    return records


def alpha_edges(image, y, start, stop):
    px = image.load()
    return [x for x in range(start, stop) if px[x, y][3] >= 128]


def row_edges(image, y, start, stop):
    xs = alpha_edges(image, y, start, stop)
    left = xs[0]
    right = next(x for x in range(left, stop) if image.getpixel((x, y))[3] < 128)
    return left - .5, right - .5


def smooth_edge(y, edges, index, radius):
    weights = [exp(-.5 * (j / (radius / 2)) ** 2) for j in range(-radius, radius + 1)]
    return sum(w * edges[y + j][index] for j, w in zip(range(-radius, radius + 1), weights)) / sum(weights)


def fix_arms(image):
    original = image.copy()
    edges = {y: row_edges(original, y, 375, 535) for y in range(873, 1058)}
    for y in range(880, 1051):
        phase = BASE["smooth"]((y - 880) / 16) * BASE["smooth"]((1051 - y) / 18)
        for side, sign in ((0, 1), (1, -1)):
            old_x = edges[y][side]
            new_x = old_x + (smooth_edge(y, edges, side, 7) - old_x) * phase
            for x in range(round(new_x) - 8, round(new_x) + 12):
                dist = sign * (x - new_x)
                if dist > 9 or (dist < -5 and original.getpixel((x, y))[3] == 0):
                    continue
                rgb = []
                for dy in range(-5, 6):
                    # Đọc thẳng góc với mép đã căn để lấy độ dày cùng nét bắp tay.
                    x_sample = round(edges[y + dy][side] + sign * max(.7, dist + .25))
                    rgb.append(original.getpixel((x_sample, y + dy))[:3])
                smooth_rgb = tuple(round(median(row[c] for row in rgb)) for c in range(3))
                a = round(255 * max(0, min(1, dist + .5)))
                old = original.getpixel((x, y))
                f = phase * (1 - BASE["smooth"]((dist - 5) / 4))
                if dist < -.5:
                    # Sườn áo có thể đi sát cánh tay ở trên. Chừa sườn áo.
                    if side == 1 and any(original.getpixel((x + dx, y))[3] > 180 for dx in (3, 5)):
                        continue
                    smooth_rgb = (0, 0, 0)
                pixel = blend_pixel(old, (*smooth_rgb, a), f)
                image.putpixel((x, y), pixel)
                image.putpixel((1199 - x, y), pixel)
    return image


def blend_pixel(old, new, weight):
    a = old[3] * (1 - weight)
    b = new[3] * weight
    if a + b <= .5:
        return (0, 0, 0, 0)
    return (*(round((old[k] * a + new[k] * b) / (a + b)) for k in range(3)), round(a + b))


def smooth_jaw(head):
    source = head.copy()
    edges = {y: (alpha_edges(source, y, 440, 600)[0] - .5,) for y in range(640, 692)}
    for y in range(647, 685):
        old = edges[y][0]
        phase = BASE["smooth"]((y - 647) / 7) * BASE["smooth"]((685 - y) / 8)
        new = old + (smooth_edge(y, edges, 0, 7) - old) * phase
        shift = old - new
        for x in range(round(new) - 5, round(new) + 16):
            relative = x + shift * (1 - BASE["smooth"]((x - new - 8) / 7))
            lo = int(relative)
            head.putpixel((x, y), blend_pixel(source.getpixel((lo, y)),
                                               source.getpixel((lo + 1, y)), relative - lo))


def clear(image, box, predicate):
    for y in range(box[1], box[3]):
        for x in range(box[0], box[2]):
            if predicate(x, y):
                image.putpixel((x, y), (0, 0, 0, 0))


def svg_path(points):
    path = [points[0]]
    for a, b, c in zip(points[1::3], points[2::3], points[3::3]):
        start = path[-1]
        for step in range(1, 21):
            t = step / 20
            u = 1 - t
            path.append(tuple(u ** 3 * start[i] + 3 * u * u * t * a[i] +
                              3 * u * t * t * b[i] + t ** 3 * c[i] for i in (0, 1)))
    return path


def paint_shape(image, box, points, paint):
    s = 8
    w, h = box[2] - box[0], box[3] - box[1]
    coverage = Image.new("L", (w * s, h * s))
    ImageDraw.Draw(coverage).polygon([((x - box[0]) * s, (y - box[1]) * s)
                                      for x, y in svg_path(points)], fill=255)
    mask = coverage.resize((w, h), Image.Resampling.BOX)
    patch = Image.new("RGBA", (w, h))
    for y in range(h):
        for x in range(w):
            a = mask.getpixel((x, y))
            if a:
                patch.putpixel((x, y), (*paint(x + box[0], y + box[1]), a))
    image.alpha_composite(patch, box[:2])


def fix_brows(brows, eye):
    clear(brows, (449, 459, 579, 509), lambda x, y: True)
    clear(brows, (635, 457, 752, 508), lambda x, y: True)
    clear(eye, (475, 463, 575, 498), lambda x, y: True)
    clear(eye, (632, 463, 745, 505), lambda x, y: y < 497 or x < 662)
    left = [(471, 489), (503, 466), (533, 466), (559, 495),
            (563, 499), (564, 504), (560, 502), (534, 488), (502, 477), (474, 492),
            (470, 494), (468, 492), (471, 489)]
    right = [(646, 491), (672, 467), (703, 464), (728, 484),
             (731, 486), (733, 490), (729, 489), (699, 478), (675, 480), (649, 494),
             (646, 496), (644, 494), (646, 491)]
    left_fill = [(479, 486), (507, 470), (532, 473), (553, 491),
                 (532, 483), (504, 479), (479, 486)]
    right_fill = [(652, 489), (676, 472), (701, 470), (723, 484),
                  (699, 477), (676, 478), (652, 489)]

    def paint(x, y):
        light = max(0, 1 - abs(x - (509 if x < 600 else 686)) / 55)
        return (round(90 + 37 * light), round(47 + 25 * light), round(31 + 16 * light))

    for box, outer, inner in (((462, 461, 569, 508), left, left_fill),
                               ((639, 459, 738, 501), right, right_fill)):
        paint_shape(brows, box, outer, lambda x, y: (51, 25, 15))
        paint_shape(brows, box, inner, paint)


def fix_male_lash(eye):
    clear(eye, (550, 516, 586, 534), lambda x, y:
          (x > 553 + .65 * (y - 516) and y < 529) or x >= 570)


def fix_female_face(layers):
    eye = layers["mat-trang"]
    clear(eye, (445, 497, 458, 550), lambda x, y: x < 450 + max(0, y - 513) * .2)
    clear(eye, (447, 500, 454, 513), lambda x, y: True)
    clear(eye, (734, 505, 755, 557),
          lambda x, y: x > (748 - max(0, y - 520) * .43) or (y >= 531 and x > 742 - .30 * (y - 531)))
    clear(eye, (732, 537, 746, 557), lambda x, y: x > 739 - (y - 537) * .28)
    blush = layers["mieng-ma"]
    for y in range(591, 625):
        for x in range(706, 738):
            old = blush.getpixel((x, y))
            reflected = blush.getpixel((1203 - x, y))
            blend = BASE["smooth"]((x - 706) / 10)
            blush.putpixel((x, y), blend_pixel(old, reflected, blend))
    # Giữ cung tai và nét chân tai từ lớp đầu gốc, chỉ dọn hạt alpha đơn lẻ.
    head = layers["dau-tron"]
    a = head.getchannel("A")
    for box in ((395, 537, 473, 640), (728, 538, 792, 644)):
        for y in range(box[1], box[3]):
            for x in range(box[0], box[2]):
                if a.getpixel((x, y)) and a.crop((x - 1, y - 1, x + 2, y + 2)).histogram()[0] >= 7:
                    head.putpixel((x, y), (0, 0, 0, 0))


def fix_hair(hair, body):
    original = hair.copy()
    joins = (
        ((389, 922, 426, 1001), [(389, 930), (396, 939.5), (402, 945.5), (409, 949),
                                (416, 948), (425, 944)]),
        ((773, 918, 815, 974), [(773, 927), (780, 936), (788, 941), (796, 941),
                               (802, 935), (808, 925), (814, 919)]),
    )
    for (x0, y0, x1, y1), curve in joins:
        for x in range(x0, x1):
            edge = spline(x, curve, 1)
            for y in range(y0, y1):
                d = edge - y
                old = original.getpixel((x, y))
                if d > 5 and old[3] >= 245:
                    continue
                # Màu lấy từ phần đặc trên cùng lọn, tối dần ở viền ngoài.
                sample = original.getpixel((x, round(edge) - 8))
                if sample[3] < 200:
                    sample = original.getpixel((x, round(edge) - 19))
                if sample[3] < 200:
                    sample = original.getpixel((x, y0 - 12))
                f = BASE["smooth"]((d + 1) / 5)
                ink = (55, 27, 17)
                rgb = tuple(round(a + (b - a) * f) for a, b in zip(ink, sample[:3]))
                alpha = round(255 * max(0, min(1, d + .5)))
                if d >= 0 and old[3] >= 240:
                    rgb = tuple(round(a + (b - a) * (1 - BASE["smooth"]((d - 3) / 2)))
                                for a, b in zip(old[:3], rgb))
                hair.putpixel((x, y), (*rgb, alpha) if alpha else (0, 0, 0, 0))

    # Mép lọn trong sát tay và nếp tóc gần sườn có hạt nền sáng từ lần cắt cũ.
    for x0, y0, x1, y1 in ((473, 918, 506, 995), (692, 918, 730, 1001)):
        for y in range(y0, y1):
            for x in range(x0, x1):
                px = hair.getpixel((x, y))
                arm = max(body.getpixel((x + dx, y))[3] for dx in (-3, 0, 3))
                is_gray = px[0] - px[1] < 16 and min(px[:3]) > 47
                if is_gray or (arm > 175 and px[3] < 240 and y < 941):
                    samples = [original.getpixel((x + dx, y + dy))
                               for dy in (-4, -2, 0, 2, 4) for dx in (-4, -2, 0, 2, 4)]
                    colors = [rgb for rgb in samples if rgb[3] >= 245 and rgb[0] - rgb[1] > 19]
                    if colors:
                        hair.putpixel((x, y), (*[round(median(c)) for c in list(zip(*colors))[:3]], 255))
    return hair


def percentile(values, p):
    values = sorted(values)
    return values[round((len(values) - 1) * p)]


def measurements(records, sex, layers, source, result):
    glare = layers["mat-sang"].getchannel("A")
    gray = [v for _, _, v, a in records if a >= 128]
    middle = median(gray)
    print(sex, "tròng median/p90/max:", middle, percentile(gray, .9), max(gray))
    assert 170 <= middle <= 190 and max(gray) == 250
    for points in IRIS[sex]:
        top, bottom = points[0][0], points[-1][0]
        a = [v for x, y, v, alpha in records if alpha == 255 and
             points[0][1] - 45 < x < points[0][1] + 45 and y < top + (bottom - top) / 3]
        b = [v for x, y, v, alpha in records if alpha == 255 and
             points[0][1] - 45 < x < points[0][1] + 45 and y > bottom - (bottom - top) / 3]
        span = mean(b) - mean(a)
        print("trên/dưới/chênh", *(round(n, 1) for n in (mean(a), mean(b), span)))
        assert span >= 60
    color = COLORS[sex]
    sample = [tuple(abs(a - b) for a, b in zip(result.getpixel((x, y))[:3], source.getpixel((x, y))[:3]))
              for x, y, _, alpha in records if alpha >= 128 and glare.getpixel((x, y)) <= 16
              and min(source.getpixel((x, y))[:3]) < 105]
    per_pixel = [mean(row) for row in sample]
    assert mean(per_pixel) <= 12 and percentile(per_pixel, .9) <= 30
    for vals in (per_pixel, [n for row in sample for n in row], [max(row) for row in sample]):
        print("RGB n/mean/p90", len(vals), round(mean(vals), 2), round(percentile(vals, .9), 2))
    print("ghep-lai so NV0d", BASE["diff_stats"](source, result))


def arm_sheet(before, after):
    boxes = ((375, 868, 523, 1061), (677, 868, 825, 1061))
    w, h = 296, 386
    sheet = Image.new("RGB", (4 * w, h + 34), "#f3e5d7")
    draw = ImageDraw.Draw(sheet)
    for i, (box, side) in enumerate(zip(boxes, ("trái ảnh", "phải ảnh"))):
        for j, (image, label) in enumerate(((before, "V2 cân tay"), (after, "V3"))):
            x = (2 * i + j) * w
            crop = image.crop(box)
            bg = BASE["checker"](crop.size)
            bg.alpha_composite(crop)
            sheet.paste(bg.resize((w, h), Image.Resampling.NEAREST).convert("RGB"), (x, 0))
            draw.text((x + 10, h + 5), f"{label} · {side}", fill="#39291f", font=BASE["FONT"])
    sheet.save(OUT / "so-tay-truoc-sau-nu.png")


def main():
    for sex, source_name in SOURCES.items():
        source = BASE["rgba"](OUT.parent / "nv0d" / source_name)
        layers = {key: BASE["rgba"](BASE_DIR / f"{key}-{sex}.png") for key in BASE["ORDER"]}
        before = {key: layer.copy() for key, layer in layers.items()}
        if sex == "nam":
            fix_brows(layers["long-may"], layers["mat-trang"])
            fix_male_lash(layers["mat-trang"])
            smooth_jaw(layers["dau-tron"])
        else:
            fix_female_face(layers)
            fix_arms(layers["than-NV0d"])
            fix_hair(layers["toc-sau"], layers["than-NV0d"])
        records = restore_iris(layers, source, sex)
        for key, layer in layers.items():
            name = f"{key}-{sex}.png"
            diff = ImageChops.difference(before[key], layer).getbbox(alpha_only=False)
            if diff:
                print(sex, key, diff)
                layer.save(OUT / name)
            else:
                copyfile(BASE_DIR / name, OUT / name)
        layers = {key: BASE["rgba"](OUT / f"{key}-{sex}.png") for key in BASE["ORDER"]}
        result = BASE["composite"](layers, COLORS[sex])
        result.save(OUT / f"ghep-lai-{sex}.png")
        bald = BASE["composite"](layers, COLORS[sex], hair=False)
        crop = bald.crop((310, 179, 890, 1230))
        bg = BASE["checker"](crop.size)
        bg.alpha_composite(crop)
        bg.resize((bg.width * 2, bg.height * 2), Image.Resampling.NEAREST).convert("RGB").save(
            OUT / f"troc-khong-toc-{sex}.png")
        palette_fn = BASE["save_palette"]
        palette = list(BASE["PALETTE"])
        palette[0 if sex == "nam" else 1] = bytes(COLORS[sex]).hex().upper()
        palette_fn.__globals__["PALETTE"] = palette
        palette_fn(layers, sex)
        if sex == "nu":
            arm_sheet(BASE["composite"](before, (7, 150, 138)), result)
        measurements(records, sex, layers, source, result)
        skull = layers["dau-tron"].getchannel("A").point(BASE["A128"])
        assert skull.crop((0, 0, 1200, 501)).tobytes() == before["dau-tron"].getchannel("A").point(BASE["A128"]).crop((0, 0, 1200, 501)).tobytes()
        spans = {y: BASE["bounds"](skull, y) for y in range(200, 501)}
        widths = {y: hi - lo for y, (lo, hi) in spans.items()}
        widest = max(widths, key=widths.get)
        print("sọ", [widths[y] for y in (260, 300, 350)], widths[widest], widest)


if __name__ == "__main__":
    main()
