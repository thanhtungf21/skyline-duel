#!/usr/bin/env python3
"""Đoàn Tàu Mây cổng A bước 1: dựng tờ trình ba hướng bố cục.

Đọc huong-*/dat.png, nen-cung.png, terrain.json, bo-cuc.json, do-luot.json. Ghi:
  huong-*/tong-quan.png   sân 1440 x 810: khối, va chạm, khe, điểm đứng, quỹ đạo mẫu, đường đi bộ
  01-ba-huong.png         ba hướng xếp dọc ở 50% kèm số đo
  07-so-1026.png          ba mặt nạ mới cạnh mặt nạ 1026, cùng tỉ lệ 1:1 thu 40%
Chữ và số vẽ bằng script.
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).parent
ROOT = HERE.parents[5]
FONT = str(ROOT / "art/fonts/Baloo2-Variable.ttf")
W, H = 1440, 810
DIRS = ["huong-a", "huong-b", "huong-c"]
TITLES = {"huong-a": "Hướng A · Toa hàng giữa", "huong-b": "Hướng B · Toa hai tầng", "huong-c": "Hướng C · Thung lũng toa"}
PATH_COLORS = {"trúng": (40, 170, 90), "chắn": (230, 120, 30), "khe": (210, 40, 60)}


def font(size):
    return ImageFont.truetype(FONT, size)


def sky():
    im = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(im)
    for y in range(H):
        t = y / H
        d.line([(0, y), (W, y)], fill=(int(150 + 90 * t), int(196 + 50 * t), int(246 + 6 * t)))
    return im


def label(d, xy, text, size=20, fill=(30, 30, 50), bg=(255, 255, 255, 215), anchor="la"):
    f = font(size)
    box = d.textbbox(xy, text, font=f, anchor=anchor)
    d.rounded_rectangle([box[0] - 5, box[1] - 3, box[2] + 5, box[3] + 3], 5, fill=bg)
    d.text(xy, text, font=f, fill=fill, anchor=anchor)


def tong_quan(name):
    folder = HERE / name
    terrain = json.load(open(folder / "terrain.json"))
    layout = json.load(open(folder / "bo-cuc.json"))
    m = json.load(open(folder / "do-luot.json"))
    im = sky().convert("RGBA")
    im.alpha_composite(Image.open(folder / "nen-cung.png"))
    im.alpha_composite(Image.open(folder / "dat.png"))
    over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    # viền va chạm sinh từ ảnh: mỗi đoạn cột vẽ mép trên
    for x, y, cw, ch in terrain["fore"]:
        d.line([(x, y), (x + cw, y)], fill=(255, 210, 60, 255), width=2)
    for x, y, cw, ch in terrain["dead"]:
        d.line([(x, y), (x + cw, y)], fill=(90, 110, 160, 255), width=2)
    for x, gw in terrain["report"]["gaps"]:
        if 0 < x and x + gw < W:
            d.rectangle([x, 560, x + gw, H - 1], fill=(220, 40, 60, 50))
            label(d, (x + gw / 2, H - 30), f"khe {gw}", 16, fill=(160, 20, 40), anchor="ma")
    for p in m["paths"]:
        pts = [tuple(q) for q in p["points"]]
        color = PATH_COLORS[p["label"]] + (255,)
        if p["seat"] == 0:
            d.line(pts, fill=color, width=3)
        else:
            for i in range(0, len(pts) - 1, 2):
                d.line([pts[i], pts[i + 1]], fill=color, width=3)
    for wk in m["walk"]:
        trail = [tuple(q) for q in wk["trail"]]
        if len(trail) > 1:
            d.line([(x, y + 6) for x, y in trail], fill=(255, 255, 255, 230), width=3)
        if wk["blocked"]:
            bx, by = wk["blocked"]
            d.ellipse([bx - 7, by - 7, bx + 7, by + 7], outline=(255, 0, 0, 255), width=3)
    for i, (sx, sy) in enumerate(m["spawns"]):
        d.rounded_rectangle([sx - 14, sy - 42, sx + 14, sy], 8, fill=(255, 255, 255, 235), outline=(40, 40, 70, 255), width=2)
        label(d, (sx, sy - 52), f"P{i + 1} ({int(sx)}; {int(sy)})", 16, anchor="mb")
    im.alpha_composite(over)
    d = ImageDraw.Draw(im)
    label(d, (16, 12), TITLES[name], 30)
    label(d, (16, 56), layout["note"][:118], 16)
    if len(layout["note"]) > 118:
        label(d, (16, 80), layout["note"][118:], 16)
    sh = m["shots"]
    diff = max(abs(sh[w][0][a]["best"] - sh[w][1][a]["best"]) for w in sh for a in sh[w][0]
               if sh[w][0][a]["hits"] and sh[w][1][a]["hits"])
    rows = [
        f"Va chạm sinh từ ảnh: {terrain['report']['rects_fore']} + {terrain['report']['rects_dead']} Rect2 · lỗi công cụ: {terrain['report']['errors']}",
        f"Lực trúng 45°: {sh['0.0'][0]['45']['best']}% gió 0 · {sh['4.0'][0]['45']['best']}% gió xuôi 4 · {sh['-4.0'][0]['45']['best']}% gió ngược 4 · lệch hai phía tối đa {diff}%",
        "Đi bộ P1 → giữa: " + f"tới x={int(m['walk'][0]['to'][0])}, {m["walk"][0]["stamina_spent"]} px = {m["walk"][0]["stamina_spent"] / 240:.1f} lượt thể lực 240" + (" (chặn có ý)" if m['walk'][0]['blocked'] else ""),
        "Khoét r28 ở sàn nối: " + " · ".join(("RƠI" if c["fallen"] else "giữ") + f" ({c['label']})" for c in m["craters"]),
    ]
    for i, row in enumerate(rows):
        label(d, (16, 112 + i * 28), row, 17)
    leg = [("trúng thẳng", "trúng"), ("chạm giữa", "chắn"), ("thiếu lực rơi khe", "khe")]
    x = W - 470
    for text, key in leg:
        d.line([(x, 24), (x + 30, 24)], fill=PATH_COLORS[key], width=4)
        label(d, (x + 36, 14), text, 15)
        x += 150
    label(d, (W - 470, 44), "liền: P1 · đứt: P2 · vòng đỏ: chỗ đi bộ dừng", 15)
    im.convert("RGB").save(folder / "tong-quan.png")
    return im.convert("RGB")


def main():
    sheets = [tong_quan(n) for n in DIRS]
    half = [s.resize((W // 2, H // 2), Image.LANCZOS) for s in sheets]
    out = Image.new("RGB", (W // 2 * 2 + 30, (H // 2 + 20) * 2 + 60), (246, 244, 238))
    d = ImageDraw.Draw(out)
    d.text((16, 10), "Đoàn Tàu Mây · cổng A bước 1 · ba hướng bố cục phác khối (chưa tô) · sân 1440 × 810", font=font(26), fill=(30, 30, 50))
    for i, im in enumerate(half):
        out.paste(im, (10 + (i % 2) * (W // 2 + 10), 50 + (i // 2) * (H // 2 + 20)))
    notes = [
        "Chung: P1 x=200, P2 x=1240, cùng độ cao.",
        "Khe nối toa 20–24 px thông xuống hư không.",
        "Sàn nối mỗi đầu toa dày 16 px, nhô 36 px.",
        "Đệm mây dưới bánh là phần bất hoại.",
        "Mọi va chạm sinh từ alpha của dat.png",
        "và nen-cung.png bằng alpha_to_terrain.py.",
        "Số đo: MatchRules thật, gió 0 và ±4.",
    ]
    for i, t in enumerate(notes):
        d.text((W // 2 + 30, 50 + H // 2 + 30 + i * 34), t, font=font(22), fill=(40, 40, 60))
    out.save(HERE / "01-ba-huong.png")

    # Tờ 7: so với mặt nạ 1026 (chỉ để kiểm bố cục khác nhau, không dùng làm tham chiếu khi vẽ).
    ref = Image.open(ROOT / "captures/2026-12-11/ddtank-map-thu/1026-1x-mask.png").convert("L")
    scale = 0.4
    ref_s = ref.resize((int(ref.width * scale), int(ref.height * scale)))
    masks = []
    for n in DIRS:
        a = Image.open(HERE / n / "dat.png").getchannel("A")
        b = Image.open(HERE / n / "nen-cung.png").getchannel("A")
        m = Image.new("L", (W, H), 0)
        m.paste(255, mask=a.point(lambda v: 255 if v > 100 else 0))
        m.paste(160, mask=b.point(lambda v: 255 if v > 100 else 0))
        masks.append(m.resize((int(W * scale), int(H * scale))))
    cw = ref_s.width + 40 + masks[0].width
    chh = max(ref_s.height, masks[0].height * 3 + 60) + 90
    cmp_im = Image.new("L", (cw + 20, chh), 235)
    d = ImageDraw.Draw(cmp_im)
    d.text((10, 8), "Tờ 7 · Mặt nạ va chạm, cùng tỉ lệ 1:1 thu 40%. Trái: DDTank41 map 1026 (2430 × 1134), chỉ để kiểm. Phải: ba hướng Đoàn Tàu Mây (1440 × 810).", font=font(18), fill=20)
    cmp_im.paste(ref_s, (10, 60))
    for i, m in enumerate(masks):
        y = 60 + i * (m.height + 30)
        cmp_im.paste(m, (ref_s.width + 40, y))
        d.text((ref_s.width + 44, y + 2), TITLES[DIRS[i]], font=font(16), fill=255)
    cmp_im.convert("RGB").save(HERE / "07-so-1026.png")
    print("ok")


if __name__ == "__main__":
    main()
