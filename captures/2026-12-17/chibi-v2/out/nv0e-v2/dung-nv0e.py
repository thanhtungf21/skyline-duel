"""Căn mảng vá vào SK1 và dựng bộ PNG duyệt NV0e vòng 2."""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

OUT = Path(__file__).resolve().parent
OLD = OUT.parent / "nv0e"
NV0D = OUT.parent / "nv0d"
SIZE = (1200, 1800)
ORDER = ("toc-sau", "than-NV0d", "dau-tron", "mieng-ma", "mat-trang",
         "mat-trong", "mat-sang", "long-may", "toc-truoc")
PALETTE = ("FFB836", "18DAC7", "B6734A", "4EA6FF", "BA71FF", "CCCCCC", "2F6FD6")
NAMES = ("Hổ phách", "Mòng két", "Nâu", "Xanh dương", "Tím", "Xám", "Lam NV1")
A128 = [255 if value >= 128 else 0 for value in range(256)]
FONT = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 19)


def rgba(path):
    return Image.open(path).convert("RGBA")


def bounds(mask, y):
    return mask.crop((0, y, mask.width, y + 1)).getbbox()[::2]


def interp(value, knots):
    for (a, u), (b, v) in zip(knots, knots[1:]):
        if value <= b:
            return u + (v - u) * (value - a) / (b - a)
    return knots[-1][1]


def smooth(value):
    value = min(1, max(0, value))
    return value * value * (3 - 2 * value)


def strip(source, y, start, end, left, right):
    """Lấy hàng ảnh từ tọa độ thực, giữ mép bán trong ở hai đầu."""
    scale = (end - start) / (right - left)
    return source.transform(
        (right - left + 8, 1), Image.Transform.AFFINE,
        (scale, 0, start - 4 * scale, 0, 1, y), Image.Resampling.BICUBIC,
    )


def clean_generated(source):
    alpha = source.getchannel("A").point(lambda a: min(255, max(0, round((a - 16) * 255 / 236))))
    source.putalpha(alpha)
    return source


def repair_head(old, source, sex):
    # Căn đường y theo đỉnh sọ, chân tai, dái và cằm. Cổ lấy nguyên từ NV0e.
    knots = ([(200, 121), (500, 414), (529, 438), (635, 548), (702, 614)]
             if sex == "nam" else
             [(200, 122), (500, 416), (543, 458), (635, 548), (701, 610)])
    a_new = source.getchannel("A").point(A128)
    a_old = old.getchannel("A").point(A128)
    head = old.copy()
    width_factor = 1.091 if sex == "nam" else 1.107
    for y in range(200, 695):
        from_y = interp(y, knots)
        y0 = int(from_y)
        x0, x1 = bounds(a_new, y0)
        next_x0, next_x1 = bounds(a_new, y0 + 1)
        x0 += (next_x0 - x0) * (from_y - y0)
        x1 += (next_x1 - x1) * (from_y - y0)
        center = 249 if sex == "nam" else 221
        factor = width_factor + (1.01 - width_factor) * smooth((y - 403) / 112)
        blend_jaw = smooth((y - 645) / 25)
        old_left, old_right = bounds(a_old, y)
        left = round((600 + (x0 - center) * factor) * (1 - blend_jaw) + old_left * blend_jaw)
        right = round((600 + (x1 - center) * factor) * (1 - blend_jaw) + old_right * blend_jaw)
        row = Image.new("RGBA", (old.width, 1))
        row.paste(strip(source, from_y, x0, x1, left, right), (left - 4, 0))
        # Giữ quai hàm và cổ gốc ở đáy, dưới phần sửa vết tóc.
        weight = 1 - smooth((y - 669) / 25)
        if weight < 1:
            row = Image.blend(old.crop((0, y, old.width, y + 1)).convert("RGBa"),
                              row.convert("RGBa"), weight).convert("RGBA")
        head.paste(row, (0, y))
    return head


def repair_female_shirt(old, source):
    a_new = source.getchannel("A").point(A128)
    a_old = old.getchannel("A").point(A128)
    body = old.copy()
    mirror = old.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    # Vai và bo phải lấy chi tiết từ tay áo trái, với đường nối tránh huy hiệu.
    for y in range(715, 948):
        seam = interp(y, [(715, 635), (737, 665), (776, 705), (834, 710),
                          (855, 700), (871, 699), (890, 707), (947, 722)])
        mask = Image.new("L", (1200, 1))
        mask.putdata([round(255 * smooth((x - seam + 7) / 14)) for x in range(1200)])
        row = Image.composite(mirror.crop((0, y, 1200, y + 1)),
                              old.crop((0, y, 1200, y + 1)), mask)
        body.paste(row, (0, y))

    # Chỉ thay các đoạn cánh tay bị vệt tóc hoặc hở mép, giữ nguyên sườn áo
    # và vùng váy. Mảng vá ImageGen cung cấp đường viền theo đúng mặt chính diện.
    for y in range(920, 1035):
        from_y = interp(y, [(920, 377), (948, 407), (1005, 467), (1034, 512)])
        alpha_row = a_new.crop((0, round(from_y), source.width, round(from_y) + 1))
        transitions = [0] + list(alpha_row.getdata()) + [0]
        edges = [i for i in range(len(transitions) - 1) if transitions[i] != transitions[i + 1]]
        left = round(interp(y, [(920, 420), (949, 410), (975, 401), (1005, 395), (1034, 391)]))
        left_inner = round(interp(y, [(920, 483), (949, 470), (975, 461), (1005, 458), (1034, 448)]))
        right = round(interp(y, [(920, 779), (949, 789), (975, 798), (1005, 807), (1034, 810)]))
        right_inner = round(interp(y, [(920, 717), (949, 729), (975, 739), (1005, 744), (1034, 754)]))
        for x0, x1, a, b in ((left, left_inner, edges[0], edges[1]),
                             (right_inner, right, edges[-2], edges[-1])):
            patch_left = min(x0 - 15, 387 if x0 < 500 else 721)
            patch_right = max(x1 + 14, 489 if x0 < 500 else 824)
            original = body.crop((patch_left, y, patch_right, y + 1))
            patch = Image.new("RGBA", original.size)
            patch.paste(strip(source, from_y, a, b, x0, x1), (x0 - patch_left - 4, 0))
            weight = smooth((y - 920) / 23) * (1 - smooth((y - 1006) / 28))
            row = Image.blend(original.convert("RGBa"), patch.convert("RGBa"), weight).convert("RGBA")
            body.paste(row, (patch_left, y))

        # Khôi phục toàn bộ phần áo liên thông chứa trục x600 ở hàng y.
        # Mép giữa áo và khe tay lấy từ bản duyệt, kể cả viền bán trong.
        old_alpha = list(a_old.crop((0, y, 1200, y + 1)).getdata())
        shirt_left = next(x for x in range(600, 0, -1) if old_alpha[x] == 0) - 1
        shirt_right = next(x for x in range(600, 1200) if old_alpha[x] == 0) + 2
        body.paste(old.crop((shirt_left, y, shirt_right, y + 1)), (shirt_left, y))
    return body


def cover_crown(hair, head):
    # Bù chỗ vòm mới lộ giữa các lọn ở đỉnh. Tách vùng trán có da lộ chủ ý.
    box = (395, 197, 805, 277)
    front = hair.crop(box)
    outline = head.getchannel("A").crop(box).filter(ImageFilter.MaxFilter(5))
    solid = head.getchannel("A").crop(box).filter(ImageFilter.MaxFilter(3))
    fill = Image.new("RGBA", front.size)
    for y in range(front.height):
        row = [front.getpixel((x, y)) for x in range(front.width)]
        covered = [x for x, pixel in enumerate(row) if pixel[3] >= 248]
        if not covered:
            continue
        for x, pixel in enumerate(row):
            a = outline.getpixel((x, y))
            if a < 8 or pixel[3] >= 248:
                continue
            nearest = min(covered, key=lambda pos: abs(pos - x))
            side = 1 if nearest >= x else -1
            ink_weight = solid.getpixel((x, y)) / 255
            sample = row[min(front.width - 1, max(0, nearest + side * 4))]
            ink = (62, 34, 25)
            rgb = tuple(round(ink[k] + (sample[k] - ink[k]) * ink_weight) for k in range(3))
            fill.putpixel((x, y), (*rgb, a))
    fill.alpha_composite(front)
    result = hair.copy()
    result.paste(fill, box[:2])
    return result


def brighten_iris(iris, sex):
    old_mid = 102 if sex == "nam" else 92
    curve = [(0, 0), (28, 31), (42, 40), (old_mid, 192), (205, 240), (255, 250)]
    lum = iris.getchannel("R").point([round(interp(v, curve)) for v in range(256)])
    pupils = ((532, 552), (667, 553)) if sex == "nam" else ((532, 551), (670, 550))
    rx, ry = (10, 17) if sex == "nam" else (13, 19)
    for cx, cy in pupils:
        for y in range(cy - ry, cy + ry + 1):
            for x in range(cx - rx, cx + rx + 1):
                radius = (((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2) ** .5
                blend = 1 - smooth((radius - .72) / .28)
                current = lum.getpixel((x, y))
                lum.putpixel((x, y), round(current + (min(current, 31) - current) * blend))
    return Image.merge("RGBA", (lum, lum, lum, iris.getchannel("A")))


def fit_default(iris, source, glare):
    # Fit vùng tròng nhìn thấy, bỏ phản quang và đuôi tối của đồng tử.
    box = iris.getbbox()
    samples = [(g, pixel[:3])
               for (g, _, _, a), pixel, h in zip(iris.crop(box).getdata(),
                                                source.crop(box).getdata(),
                                                glare.getchannel("A").crop(box).getdata())
               if a >= 245 and h <= 24 and g >= 100]
    den = sum(g * g for g, _ in samples)
    # Lấy RGB theo nguồn NV0d, dùng trần 255 như phép nhân trong Godot.
    return tuple(min(255, round(255 * sum(g * rgb[k] for g, rgb in samples) / den))
                 for k in range(3))


def tint(iris, rgb):
    gray = iris.getchannel("R")
    return Image.merge("RGBA", tuple(gray.point([round(v * k / 255) for v in range(256)])
                                     for k in rgb) + (iris.getchannel("A"),))


def composite(layers, color, hair=True):
    result = Image.new("RGBA", SIZE)
    for name in ORDER:
        if not hair and name.startswith("toc-"):
            continue
        layer = tint(layers[name], color) if name == "mat-trong" else layers[name]
        result.alpha_composite(layer)
    return result


def checker(size, cell=28):
    bg = Image.new("RGBA", size, "#eeeeee")
    draw = ImageDraw.Draw(bg)
    for y in range(0, bg.height, cell):
        for x in range((y // cell % 2) * cell, bg.width, cell * 2):
            draw.rectangle((x, y, x + cell - 1, y + cell - 1), fill="#d8d8d8")
    return bg


def opaque_on(image, color="white"):
    bg = Image.new("RGBA", image.size, color)
    bg.alpha_composite(image)
    return bg.convert("RGB")


def save_palette(layers, sex):
    box = (405, 437, 795, 653)
    w, h = 252, 145
    sheet = Image.new("RGB", (7 * w, h + 47), "#f3e5d7")
    draw = ImageDraw.Draw(sheet)
    for index, (tag, name) in enumerate(zip(PALETTE, NAMES)):
        rgb = bytes.fromhex(tag)
        face = composite(layers, rgb, hair=False).crop(box)
        bg = checker(face.size)
        bg.alpha_composite(face)
        sheet.paste(bg.resize((w, h), Image.Resampling.LANCZOS).convert("RGB"), (index * w, 0))
        draw.text((index * w + 14, h + 8), f"{name}  #{tag}", fill="#39291f", font=FONT)
    sheet.save(OUT / f"thu-mau-mat-{sex}.png")


def diff_stats(original, result):
    channels = ImageChops.difference(opaque_on(result), opaque_on(original)).split()
    diff = ImageChops.lighter(ImageChops.lighter(channels[0], channels[1]), channels[2])
    report = []
    for level in (10, 40):
        mask = diff.point(lambda v: 255 if v >= level else 0)
        report.append((level, mask.histogram()[255], mask.getbbox()))
    return report


def pairs_sheet(source, redo, bald, sex):
    box = (295, 170, 905, 1235)
    w, h = 340, 594
    sheet = Image.new("RGB", (3 * w, h + 39), "#f3e5d7")
    draw = ImageDraw.Draw(sheet)
    for i, (label, layer) in enumerate(zip(("NV0d", "NV0e vòng 2", "NV0e vòng 2 · Ẩn Tóc"),
                                           (source, redo, bald))):
        crop = layer.crop(box)
        bg = checker(crop.size)
        bg.alpha_composite(crop)
        sheet.paste(bg.resize((w, h), Image.Resampling.LANCZOS).convert("RGB"), (i * w, 0))
        draw.text((i * w + 10, h + 7), label, fill="#39291f", font=FONT)
    sheet.save(OUT / f"so-ghep-{sex}.png")


def main():
    generated = rgba(OUT / "nguon-va.png")
    for sex, file_name, box in (
            ("nam", "chinh-dien-nam-ao-phong.png", (70, 0, 540, 819)),
            ("nu", "chinh-dien-nu.png", (690, 0, 1130, 819))):
        source = rgba(NV0D / file_name)
        layers = {key: rgba(OLD / f"{key}-{sex}.png") for key in ORDER}
        old_iris = layers["mat-trong"]
        layers["dau-tron"] = repair_head(layers["dau-tron"], clean_generated(generated.crop(box)), sex)
        if sex == "nu":
            layers["than-NV0d"] = repair_female_shirt(
                layers["than-NV0d"], clean_generated(generated.crop((1240, 0, 1890, 819))))
        layers["toc-truoc"] = cover_crown(layers["toc-truoc"], layers["dau-tron"])
        layers["mat-trong"] = brighten_iris(old_iris, sex)
        color = fit_default(layers["mat-trong"], source, layers["mat-sang"])
        for key, layer in layers.items():
            layer.save(OUT / f"{key}-{sex}.png")

        # Tải lại từng PNG xuất ra. Ảnh NV0d chỉ dùng đối chiếu.
        layers = {key: rgba(OUT / f"{key}-{sex}.png") for key in ORDER}
        result = composite(layers, color)
        result.save(OUT / f"ghep-lai-{sex}.png")
        bald = composite(layers, color, hair=False)
        crop = bald.crop((310, 179, 890, 1230))
        bg = checker(crop.size)
        bg.alpha_composite(crop)
        bg.resize((bg.width * 2, bg.height * 2), Image.Resampling.NEAREST).convert("RGB").save(
            OUT / f"troc-khong-toc-{sex}.png")
        save_palette(layers, sex)
        pairs_sheet(source, result, bald, sex)

        mask = layers["dau-tron"].getchannel("A").point(A128)
        widths = {y: bounds(mask, y)[1] - bounds(mask, y)[0] for y in range(200, 501)}
        iris = layers["mat-trong"]
        values = sorted(g for g, _, _, a in iris.crop(iris.getbbox()).getdata() if a >= 128)
        center = [tuple(half / 2 for half in (l + r - 1, t + b - 1))
                  for l, t, r, b in (iris.getchannel("A").point(A128).crop(box).getbbox()
                                     for box in ((0, 0, 600, 1800), (600, 0, 1200, 1800)))]
        center[1] = (center[1][0] + 600, center[1][1])
        print(sex, "sọ", [widths[y] for y in (260, 300, 350)], "rộng nhất",
              max(widths.values()), "y", max(widths, key=widths.get), "tâm tròng", center)
        print(sex, "xám", values[len(values) // 2], values[int(len(values) * .9)], max(values),
              "màu nhân", bytes(color).hex().upper(), "RGB khác", diff_stats(source, result))


if __name__ == "__main__":
    main()
