#!/usr/bin/env python3
"""Cổng B: tờ duyệt ghép từ ảnh Godot trong ingame/chup (cột phải và dock, ba trạng thái, hai cỡ)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

D = Path(__file__).resolve().parent / "ingame"
C = D / "chup"
FONT = ImageFont.truetype("DejaVuSans.ttf", 14)
INK = "#3b2414"


def crop(name, box960, w, zoom):
    s = w / 960
    im = Image.open(C / f"{name}.png").convert("RGB")
    box = tuple(round(v * s) for v in box960)
    part = im.crop(box)
    return part.resize((round(part.width * zoom), round(part.height * zoom)), Image.LANCZOS)


def sheet(rows, title, out):
    pad, gap = 16, 10
    width = max(sum(p.width for _, p in r[1]) + gap * (len(r[1]) - 1) for r in rows) + pad * 2
    height = sum(max(p.height for _, p in r[1]) + 44 for r in rows) + 50
    img = Image.new("RGB", (width, height), "#f8f2e8")
    d = ImageDraw.Draw(img)
    d.text((pad, 14), title, font=ImageFont.truetype("DejaVuSans.ttf", 18), fill=INK)
    y = 50
    for label, parts in rows:
        d.text((pad, y), label, font=FONT, fill=INK)
        x = pad
        for cap, p in parts:
            d.text((x, y + 18), cap, font=FONT, fill="#715845")
            img.paste(p, (x, y + 38))
            x += p.width + gap
        y += max(p.height for _, p in parts) + 44
    img.save(D / out, optimize=True)


SIDE = (860, 84, 960, 236)
DOCK = (490, 448, 960, 540)
for w, zoom in ((960, 2), (640, 3)):
    sheet([
        ("Cột phải Sảnh · phương án A icon trần", [
            ("khóa", crop(f"sanh-{w}-1-khoa", SIDE, w, zoom)),
            ("rê Sự kiện", crop(f"sanh-{w}-2-re-su-kien", (780, 84, 960, 236), w, zoom)),
            ("rê Xếp hạng", crop(f"sanh-{w}-2-re-xep-hang", (780, 84, 960, 236), w, zoom)),
            ("mở", crop(f"sanh-{w}-4-mo", SIDE, w, zoom)),
        ]),
        ("Dock Sảnh", [
            ("khóa", crop(f"sanh-{w}-1-khoa", DOCK, w, zoom * 0.5)),
            ("focus Nhiệm vụ", crop(f"sanh-{w}-3-focus-nhiem-vu", (490, 430, 960, 540), w, zoom * 0.5)),
            ("mở", crop(f"sanh-{w}-4-mo", DOCK, w, zoom * 0.5)),
        ]),
        ("Dock Phòng chờ và trang Túi (dock 0,85)", [
            ("Phòng chờ khóa", crop(f"phong-{w}-1-khoa", (0, 430, 500, 520), w, zoom * 0.5)),
            ("Phòng chờ mở", crop(f"phong-{w}-4-mo", (0, 430, 500, 520), w, zoom * 0.5)),
            ("trang Túi khóa", crop(f"trang-tui-{w}-khoa", (0, 440, 960, 540), w, zoom * 0.33)),
        ]),
    ], f"SD-02 · Cổng B · {w}×{w * 9 // 16} · Godot, phóng {zoom}×", f"01-cong-b-{w}.png")
