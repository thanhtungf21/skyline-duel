#!/usr/bin/env python3
"""Tờ so phác, tờ lớp và mô phỏng tĩnh viền hố của cổng A."""
from math import hypot
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from ghep_lop import A, LAYERS, MASK, OUT
from dung_to_b import font
from do_hinh import report

W, H = 1440, 810
PAPER = "#f6f1e8"
INK = "#342d47"
SAMPLE = 38
BOX = (2 * SAMPLE + 1, 2 * SAMPLE + 1)


def crater(shape):
    """Mặt nạ hình học và chất liệu viền theo hướng đi vào phần đất còn lại."""
    cut = Image.new("L", BOX)
    mask = cut.load()
    for y in range(BOX[1]):
        for x in range(BOX[0]):
            dx, dy = x - SAMPLE, y - SAMPLE
            if shape == "tron":
                inside = hypot(dx, dy) <= 28
            else:
                depth = 24 * max(0, min(1, (28 - abs(dx)) / 7))
                inside = abs(dx) < 28 and -8 <= dy < -8 + depth
            mask[x, y] = 255 if inside else 0

    outside = [cut.filter(ImageFilter.MaxFilter(k)) for k in (3, 7, 11, 15)]
    rim = Image.new("RGBA", BOX)
    rng = random.Random(9)
    palette = [(34, 25, 39, 255), (66, 33, 42, 249), (143, 63, 40, 225), (107, 57, 48, 125)]
    for y in range(BOX[1]):
        for x in range(BOX[0]):
            if mask[x, y]:
                continue
            for dilated, color in zip(outside, palette):
                if dilated.getpixel((x, y)):
                    vary = rng.randrange(-12, 13)
                    rim.putpixel((x, y), tuple(max(0, min(255, c + vary)) for c in color[:3]) + (color[3],))
                    break
    rim.save(OUT / ("vien-ho.png" if shape == "tron" else "vien-ho-thang.png"))
    return cut, rim


def cut_patch(earth, x, y, tool):
    mask, rim = tool
    offset = (x - SAMPLE, y - SAMPLE)
    area = (*offset, offset[0] + BOX[0], offset[1] + BOX[1])
    paint = earth.crop(area)
    solid = ImageChops.subtract(paint.getchannel("A"), mask)
    paint.putalpha(solid)
    edge = rim.copy()
    edge.putalpha(ImageChops.multiply(edge.getchannel("A"), solid))
    paint.alpha_composite(edge)
    earth.paste(paint, offset)


def checker(size):
    plate = Image.new("RGBA", size, "#eae7e0")
    d = ImageDraw.Draw(plate)
    for y in range(0, size[1], 12):
        for x in range(12 * ((y // 12) % 2), size[0], 24):
            d.rectangle((x, y, x + 11, y + 11), fill="#c9c4c4")
    return plate


def compare():
    sketch = Image.open(A.parents[1] / "a/mau-b/san-nhan-vat.png").convert("RGB")
    concept = Image.open(A / "00-concept.png").convert("RGBA")
    first = Image.open(A / "lan-1/00-concept.png").convert("RGB")
    second = Image.open(A / "lan-2/00-concept.png").convert("RGB")
    tandem = Image.new("RGB", (W * 3, H))
    pen = ImageDraw.Draw(tandem)
    for i, pic in enumerate((first, second, concept.convert("RGB"))):
        tandem.paste(pic, (W * i, 0))
        pen.rounded_rectangle((W * i + 16, 15, W * i + 104, 52), 8, fill=PAPER)
        pen.text((W * i + 27, 16), f"Lần {i + 1}", fill=INK, font=font(23))
    tandem.save(A / "01-lan-1-va-lan-2.png")
    detail(second, concept)

    over = concept.copy()
    for name, color in (("dat", "#65ffb8"), ("nen-cung", "#7be5ff")):
        before = Image.open(MASK / f"{name}.png").getchannel("A")
        outline = ImageChops.subtract(before, before.filter(ImageFilter.MinFilter(3)))
        over.paste(color, mask=outline)
    sheet = Image.new("RGB", (1464, 1318), PAPER)
    d = ImageDraw.Draw(sheet)
    d.text((12, 9), "01 · So tranh lần 3 với bản phác hướng B", fill=INK, font=font(28))
    for i, (name, pic) in enumerate((("Bản phác đã chốt", sketch), ("Tranh lần 3", concept))):
        x = 12 + i * 726
        d.text((x, 52), name, fill=INK, font=font(19))
        sheet.paste(pic.resize((714, 402), Image.Resampling.LANCZOS), (x, 82))
    d.text((12, 495), "Viền khuôn chồng trên tranh ở 1:1 · xanh lục: đất · lam: đệm bất hoại", fill=INK, font=font(19))
    sheet.paste(over.crop((0, 400, W, H)), (12, 524))
    d.text((12, 941), "Số đo từ ảnh đã tách và cột va chạm vừa sinh", fill=INK, font=font(22))
    for i, row in enumerate([["Mục", "Số đo", "Độ lệch và giới hạn"]] + report()):
        y = 976 + 27 * i
        if i % 2 == 0:
            d.rectangle((12, y, 1452, y + 26), fill="#ebe4d8")
        for x, text in zip((22, 369, 1055), row):
            d.text((x, y + 1), text, fill=INK, font=font(17))
    sheet.save(A / "01-so-phac.png")


def detail(second, third):
    sheet = Image.new("RGB", (1176, 442), PAPER)
    pen = ImageDraw.Draw(sheet)
    pen.text((12, 7), "01 · Kính toa xanh và đáy đệm mây · phóng 3×", fill=INK, font=font(26))
    for i, (pic, caption) in enumerate(((second, "Lần 2"), (third, "Lần 3"))):
        x = 12 + i * 584
        pen.text((x, 49), caption, fill=INK, font=font(20))
        for crop, y in (((346, 620, 532, 679), 78), ((346, 724, 532, 779), 265)):
            part = pic.crop(crop)
            sheet.paste(part.resize((part.width * 3, part.height * 3), Image.Resampling.NEAREST), (x, y))
    sheet.save(A / "01-chi-tiet-3x.png")


def layers_and_holes():
    title = {
        "troi": "Trời", "canh-xa": "Cảnh xa", "nen-cung": "Đệm mây · bất hoại",
        "dat": "Đất · khoét được", "trang-tri": "Khói và gió", "may-gan": "Mây gần",
    }
    sheet = Image.new("RGB", (1464, 1290), PAPER)
    d = ImageDraw.Draw(sheet)
    d.text((12, 8), "02 · Lớp PNG và thử viền hố", fill=INK, font=font(29))
    for i, name in enumerate(LAYERS):
        x, y = 12 + (i % 3) * 484, 52 + (i // 3) * 304
        d.text((x, y), title[name], fill=INK, font=font(19))
        im = Image.open(OUT / f"{name}.png").convert("RGBA").resize((472, 266), Image.Resampling.LANCZOS)
        tile = checker(im.size)
        tile.alpha_composite(im)
        sheet.paste(tile, (x, y + 27))

    round_tool, trapezoid_tool = crater("tron"), crater("thang")
    cases = [
        ("Toa 2 · r28 trên nóc", 418, 610, round_tool),
        ("Toa 2 · r28 xuyên sàn nối", 332, 610, round_tool),
        ("Toa giữa · r28 trên dốc trái", 648, 546, round_tool),
        ("Toa giữa · Lu Gạch trên dốc phải", 802, 556, trapezoid_tool),
    ]
    d.text((12, 670), "Xóa alpha đất rồi đặt viền cháy trên pixel còn lại", fill=INK, font=font(23))
    for i, (caption, x, y, tool) in enumerate(cases):
        earth = Image.open(OUT / "dat.png").convert("RGBA")
        cut_patch(earth, x, y, tool)
        box = (x - 86, y - 37, x + 86, y + 63)
        comp = Image.open(OUT / "troi.png").convert("RGBA").crop(box)
        for name in ("canh-xa", "nen-cung"):
            comp.alpha_composite(Image.open(OUT / f"{name}.png").convert("RGBA").crop(box))
        comp.alpha_composite(earth.crop(box))
        dest = (12 + 362 * i, 738)
        d.text((dest[0], 709), caption, fill=INK, font=font(18))
        sheet.paste(comp.resize((344, 200), Image.Resampling.NEAREST), dest)
    d.text((12, 959), "Viền r28 và viền thang · 56 px miệng, 42 px đáy, sâu 24 px · phóng 3×", fill=INK, font=font(19))
    for i, (_, rim) in enumerate((round_tool, trapezoid_tool)):
        tile = checker((231, 231))
        tile.alpha_composite(rim.resize(tile.size, Image.Resampling.NEAREST))
        sheet.paste(tile, (12 + 242 * i, 993))
    sheet.crop((0, 0, 1464, 1236)).save(A / "02-lop.png")


if __name__ == "__main__":
    compare()
    layers_and_holes()
