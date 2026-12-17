"""Cân hai vai và hai tay trên neo giữa x600 của SK1."""
from pathlib import Path
from runpy import run_path
from shutil import copyfile

from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent
PREVIOUS = OUT.parent / "nv0e-v2"
BASE = run_path(str(PREVIOUS / "dung-nv0e.py"))
COLORS = {"nam": "DB8B1B", "nu": "07968A"}
ORDER = BASE["ORDER"]
interp = BASE["interp"]
smooth = BASE["smooth"]
strip = BASE["strip"]
rgba = BASE["rgba"]


def smooth_female_arm(body):
    """Dọn mép cánh tay trái dùng làm mẫu và gai ở hai sườn áo."""
    alpha = body.getchannel("A").point(BASE["A128"])
    edges = {}
    for y in range(901, 1056):
        line = alpha.crop((0, y, 490, y + 1))
        left = line.getbbox()[0]
        right = next(x for x in range(left, 490) if line.getpixel((x, 0)) == 0)
        edges[y] = (left, right)

    clean = body.copy()
    rendered = BASE["clean_generated"](rgba(OUT / "nguon-can-tay.png").crop((460, 700, 619, 839)))
    rendered_alpha = rendered.getchannel("A").point(BASE["A128"])
    rgb = [rendered.getchannel(channel).point(lambda v, d=delta: min(255, v + d))
           for channel, delta in (("R", 5), ("G", 6), ("B", 6))]
    rendered = Image.merge("RGBA", (*rgb, rendered.getchannel("A")))
    for y in range(910, 1047):
        left, right = edges[y]
        ease = smooth((y - 910) / 18) * smooth((1047 - y) / 19)
        # Dùng hàng lân cận làm trơn đường bao trước khi phản chiếu.
        neighbors = range(y - 9, y + 10)
        weights = [10 - abs(offset - y) for offset in neighbors]
        filtered = [sum(w * edges[yy][i] for yy, w in zip(neighbors, weights)) / sum(weights)
                    for i in range(2)]
        lo = round(left + (filtered[0] - left) * ease)
        hi = round(right + (filtered[1] - right) * ease)
        x0 = min(left, lo) - 5
        x1 = max(right, hi) + 4
        row = interp(y, [(910, 17), (970, 58), (1046, 129)])
        lo_gen, hi_gen = BASE["bounds"](rendered_alpha, round(row))
        repair = Image.new("RGBA", (x1 - x0, 1))
        repair.paste(strip(rendered, row, lo_gen, hi_gen, lo, hi), (lo - x0 - 4, 0))
        original = body.crop((x0, y, x1, y + 1))
        repair = Image.blend(original.convert("RGBa"), repair.convert("RGBa"), ease).convert("RGBA")
        clean.paste(repair, (x0, y))

    # Ở hai mép sườn, bỏ gai ngắn do đường cắt tóc trên bản cũ.
    for box in ((482, 945, 526, 999), (673, 945, 720, 999)):
        crop = clean.crop(box)
        filtered = crop.convert("RGBa").filter(ImageFilter.MedianFilter(5)).convert("RGBA")
        mask = Image.new("L", crop.size)
        mask.putdata([round(255 * smooth(min(x, y, crop.width - 1 - x, crop.height - 1 - y) / 7))
                      for y in range(crop.height) for x in range(crop.width)])
        clean.paste(Image.composite(filtered, crop, mask), box[:2])
    return clean


def balance_arms(body, sex):
    source = smooth_female_arm(body) if sex == "nu" else body
    reflected = source.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    final = source.copy()
    # Đường nối đi sát mép ngực, chừa huy hiệu và chuyển vào khe tay.
    seam = [(725, 654), (746, 674), (774, 704), (809, 713),
            (835, 709), (867, 705), (892, 714), (927, 730),
            (980, 742), (1060, 752), (1118, 766), (1143, 773),
            (1174, 775), (1210, 765), (1236, 763)]
    if sex == "nam":
        seam = [(725, 657), (746, 680), (773, 704), (810, 709),
                (856, 708), (893, 713), (912, 729), (965, 740),
                (1040, 746), (1120, 751), (1236, 750)]
    for y in range(725, 1236):
        center = round(interp(y, seam))
        # Ở khe trong suốt chỉ cần đổi bên; phần vải sát vai chuyển mềm.
        fade = 12 if y < 889 else 4
        left = center - fade
        original = source.crop((left, y, 875, y + 1))
        mirror = reflected.crop((left, y, 875, y + 1))
        mask = Image.new("L", mirror.size)
        mask.putdata([round(255 * smooth(x / (2 * fade))) for x in range(mask.width)])
        final.paste(Image.composite(mirror, original, mask), (left, y))
    return final


def review(before, after, sex):
    box = (337, 715, 863, 1242)
    left, top, right, bottom = box
    w, h = right - left, bottom - top
    sheet = Image.new("RGB", (w * 2, h + 40), "#f3e5d7")
    draw = ImageDraw.Draw(sheet)
    for i, (layer, name) in enumerate(((before, "NV0e vòng 2"), (after, "Sau khi cân tay"))):
        bg = BASE["checker"]((w, h))
        bg.alpha_composite(layer.crop(box))
        sheet.paste(bg.convert("RGB"), (i * w, 0))
        for y in (810, 855, 970, 1124, 1229):
            start = i * w
            # Chừa thân áo giữa để đọc rõ các phần đang so ngang.
            for x0, x1 in ((start, start + 108), (start + w - 108, start + w)):
                draw.line((x0, y - top, x1, y - top), fill="#48918d", width=1)
        draw.text((i * w + 12, h + 8), name, fill="#39291f", font=BASE["FONT"])
    sheet.save(OUT / f"so-tay-truoc-sau-{sex}.png")


def main():
    for sex, color in COLORS.items():
        layers = {k: rgba(PREVIOUS / f"{k}-{sex}.png") for k in ORDER}
        before = BASE["composite"](layers, bytes.fromhex(color), hair=False)
        old_body = layers["than-NV0d"]
        layers["than-NV0d"] = balance_arms(old_body, sex)
        for name in ORDER:
            target = OUT / f"{name}-{sex}.png"
            if name == "than-NV0d":
                layers[name].save(target)
            else:
                copyfile(PREVIOUS / target.name, target)
        copyfile(PREVIOUS / f"thu-mau-mat-{sex}.png", OUT / f"thu-mau-mat-{sex}.png")

        layers = {k: rgba(OUT / f"{k}-{sex}.png") for k in ORDER}
        after = BASE["composite"](layers, bytes.fromhex(color), hair=False)
        BASE["composite"](layers, bytes.fromhex(color)).save(OUT / f"ghep-lai-{sex}.png")
        after.save(OUT / f"troc-khong-toc-{sex}.png")
        review(before, after, sex)
        a = layers["than-NV0d"].getchannel("A").point(BASE["A128"])
        mirror = a.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        for y in (785, 835, 855, 930, 970, 1105, 1124, 1210):
            box = (777 if y >= 930 else 723, y, 860, y + 1)
            assert ImageChops.difference(a.crop(box), mirror.crop(box)).getbbox() is None, (sex, y)
        for box in ((0, 0, 1200, 725), (530, 725, 648, 1236), (0, 1236, 1200, 1800)):
            assert layers["than-NV0d"].crop(box).tobytes() == old_body.crop(box).tobytes()
        print(sex, "khớp đường bao ngoài ở 8 lát cắt, giữ trục thân và đế")


if __name__ == "__main__":
    raise SystemExit("Script lưu từ vòng 2. Dùng dung-nv0e-v3.py để dựng bộ vòng 3.")
