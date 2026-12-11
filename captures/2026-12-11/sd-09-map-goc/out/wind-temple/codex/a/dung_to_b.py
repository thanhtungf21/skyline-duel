#!/usr/bin/env python3
"""Dựng tờ đo 02–06 bằng ảnh cổng A và số liệu sinh từ chính ảnh."""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).parent
ROOT = HERE.parents[6]
FONT = str(ROOT / "art/fonts/Baloo2-Variable.ttf")
MAU, OUT = HERE / "lop", HERE
W, H = 1440, 810
PATH_COLORS = {"trúng": (40, 170, 90), "chắn": (230, 120, 30), "khe": (210, 40, 60)}


def font(size):
    return ImageFont.truetype(FONT, size)


def label(d, xy, text, size=18, fill=(30, 30, 50), bg=(255, 255, 255, 220), anchor="la"):
    f = font(size)
    box = d.textbbox(xy, text, font=f, anchor=anchor)
    d.rounded_rectangle([box[0] - 5, box[1] - 3, box[2] + 5, box[3] + 3], 5, fill=bg)
    d.text(xy, text, font=f, fill=fill, anchor=anchor)


def title(im, text, sub=""):
    d = ImageDraw.Draw(im)
    label(d, (14, 10), text, 28)
    if sub:
        label(d, (14, 52), sub, 16)


def main():
    OUT.mkdir(exist_ok=True)
    base = Image.open(OUT / "00-concept.png").convert("RGBA")
    terrain = json.load(open(MAU / "terrain.json"))
    rep = terrain["report"]
    ref = json.loads((HERE.parents[1] / "a/huong-a/terrain.json").read_text())
    m = json.load(open(MAU / "do-luot.json"))

    # 02 · va chạm sinh từ ảnh
    im = base.copy()
    over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    for x, y, cw, ch in terrain["fore"]:
        d.rectangle([x, y, x + cw - 1, y + ch - 1], fill=(255, 170, 40, 70))
        d.line([(x, y), (x + cw, y)], fill=(255, 200, 40, 255), width=2)
    for x, y, cw, ch in terrain["dead"]:
        d.rectangle([x, y, x + cw - 1, y + ch - 1], fill=(70, 90, 170, 90))
    for x, gw in rep["gaps"]:
        if 0 < x and x + gw < W:
            d.rectangle([x, 500, x + gw, H - 1], fill=(220, 40, 60, 60))
            label(d, (x + gw / 2, 760), f"khe {gw}", 15, fill=(160, 20, 40), anchor="ma")
    for (sx, sy) in rep["spawns"]:
        d.line([(sx, sy - 96), (sx, sy)], fill=(20, 20, 40, 255), width=2)
        label(d, (sx, sy - 100), f"điểm đứng ({int(sx)}; {int(sy)})", 15, anchor="mb")
    for x, y, txt in [(155, 487, "mỏm y470"), (1285, 487, "mỏm y470"), (720, 640, "cầu 32 px"),
                      (366, 563, "bậc 8 × 7"), (1074, 563, "bậc 8 × 7"), (101, 399, "cột y410"), (1339, 399, "cột y410")]:
        label(d, (x, y), txt, 14, anchor="mm")
    im.alpha_composite(over)
    title(im, "02 · Va chạm sinh từ ảnh (alpha_to_terrain.py)",
          f"Cam: khoét được ({rep['rects_fore']} Rect2) · xanh: bất hoại ({rep['rects_dead']} Rect2) · đỏ: khe thông hư không · cột 4 px · bậc lớn nhất trên đường đi ≤ 7 px")
    im.convert("RGB").save(OUT / "02-va-cham.png")

    # 03 · báo lỗi công cụ
    im = Image.new("RGB", (900, 420), (246, 244, 238))
    d = ImageDraw.Draw(im)
    d.text((20, 14), "03 · Báo lỗi alpha_to_terrain.py trên ảnh màu", font=font(28), fill=(30, 30, 50))
    rows = [
        ("Bậc > 7 px trên đường đi (ngoài chan.json)", len(rep["steps_over_7"])),
        ("Khe hẹp hơn 20 px", len(rep["narrow_gaps"])),
        ("Đảo đất trôi nổi", len(rep["floating"])),
        ("Đảo nhỏ đã bỏ do mép lem", rep["cleaned_islands"]),
        ("Lỗ nhỏ đã lấp", rep["filled_holes"]),
        ("Rect2 khoét được / bất hoại", f"{rep['rects_fore']} / {rep['rects_dead']}"),
        ("Khe (x; rộng)", " · ".join(f"{x};{g}" for x, g in rep["gaps"] if 0 < x < W - g)),
        ("Vật chắn có ý (chan.json)", "hai cột đá và cổng đền"),
        ("So fore/dead với bản phác", "giống hệt" if all(terrain[k] == ref[k] for k in ("fore", "dead")) else "có lệch"),
    ]
    for i, (k, v) in enumerate(rows):
        d.text((24, 70 + i * 36), k, font=font(20), fill=(50, 50, 70))
        d.text((520, 70 + i * 36), str(v), font=font(20), fill=(20, 120, 60) if v in (0, "giống hệt") else (40, 40, 60))
    im.save(OUT / "03-loi.png")

    # 04 · cỡ chơi: khung camera 960 x 540 ở P1, giữa, P2 và bản 640 x 360, cùng minimap 1/10
    views = [("P1", 0), ("giữa sân", 240), ("P2", 480)]
    rgb = base.convert("RGB")
    sheet = Image.new("RGB", (1820, 3 * 560 + 65), (246, 244, 238))
    d = ImageDraw.Draw(sheet)
    d.text((14, 8), "04 · Cỡ chơi: khung camera 960 × 540 (trái) và cùng khung ở 640 × 360 (phải), minimap 1/10 = 144 × 81", font=font(24), fill=(30, 30, 50))
    for i, (name, x0) in enumerate(views):
        y = 50 + i * 560
        crop = rgb.crop((x0, H - 540, x0 + 960, H))
        small = crop.resize((640, 360), Image.LANCZOS)
        sheet.paste(crop, (10, y))
        sheet.paste(small, (990, y + 40))
        tag = ("p1", "giua", "p2")[i]
        crop.save(OUT / f"04-{tag}-960.png")
        small.save(OUT / f"04-{tag}-640.png")
        label(d, (20, y + 8), f"Camera {name}", 20)
        mini = Image.new("RGB", (144, 81), (156, 196, 230))
        md = ImageDraw.Draw(mini)
        for x, gy, cw, ch in terrain["fore"] + terrain["dead"]:
            md.rectangle([x // 10, gy // 10, (x + cw - 1) // 10, (gy + ch - 1) // 10], fill=(90, 70, 60))
        md.rectangle([x0 // 10, (H - 540) // 10, (x0 + 960) // 10 - 1, 80], outline=(255, 244, 218))
        for sx, sy in rep["spawns"]:
            md.ellipse((sx / 10 - 2, sy / 10 - 4, sx / 10 + 2, sy / 10), fill=(255, 198, 108))
        sheet.paste(mini, (1650, y + 40))
        d.text((1650, y + 128), "minimap 144 × 81", font=font(16), fill=(40, 40, 60))
    sheet.save(OUT / "04-co-choi.png")

    # 05 · lượt bắn và đi bộ (MatchRules thật)
    im = base.copy()
    over = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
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
        d.line([(x, y + 4) for x, y in trail], fill=(255, 255, 255, 240), width=4)
        if wk["blocked"]:
            bx, by = wk["blocked"]
            d.ellipse([bx - 7, by - 7, bx + 7, by + 7], outline=(255, 0, 0, 255), width=3)
    im.alpha_composite(over)
    d = ImageDraw.Draw(im)
    sh = m["shots"]
    diff = max(abs(sh[w][0][a]["best"] - sh[w][1][a]["best"]) for w in sh for a in sh[w][0]
               if sh[w][0][a]["hits"] and sh[w][1][a]["hits"])
    samples = {p["label"]: p["percent"] for p in m["paths"] if p["seat"] == 0}
    title(im, "05 · Lượt bắn và đi bộ (MatchRules thật, gió 0)",
          f"45° · xanh: trúng {samples.get('trúng')}% · cam: chạm cổng {samples.get('chắn')}% · đỏ: thiếu lực, chạm bậc {samples.get('khe')}% · nét liền P1, nét đứt P2 · trắng: đi bộ")
    axes = [a for a, shot in sh["0.0"][0].items() if shot["hits"]]
    powers = [sh[key][0]["45"]["best"] for key in ("0.0", "4.0", "-4.0")]
    walks = " · ".join(
        f"P{w['seat'] + 1} tới ({w['to'][0]:.0f}; {w['to'][1]:.0f}), tốn {w['stamina_spent']:.0f} thể lực"
        for w in m["walk"]
    )
    falls = " · ".join("rơi" if c["fallen"] else "đứng lại" for c in m["craters"])
    rows = [
        f"45°: {powers[0]}% gió 0 · {powers[1]}% gió xuôi 4 · {powers[2]}% gió ngược 4. "
        f"Góc trúng thẳng ở gió 0: {axes[0]}–{axes[-1]}°. Lệch tối đa {diff} điểm %.",
        walks,
        f"Hố cầu đơn / cầu kép / chân cột / mỏm: {falls}.",
    ]
    for i, row in enumerate(rows):
        label(d, (14, 96 + i * 30), row, 16)
    im.convert("RGB").save(OUT / "05-luot-ban.png")

    # 06 · Thẻ sảnh từ bản ghép lớp, lấy trọn chân núi.
    art = Image.open(OUT / "ghep.png").convert("RGB")
    card = art.crop((0, 80, 1440, 810)).resize((296, 150), Image.LANCZOS)
    cd = ImageDraw.Draw(card, "RGBA")
    cd.rounded_rectangle((8, 8, 150, 34), 6, fill=(34, 53, 65, 228))
    cd.text((16, 10), "Đền Đỉnh Gió", font=font(17), fill=(255, 245, 220))
    card.save(OUT / "06-the-sanh-296.png")
    sheet = Image.new("RGB", (920, 370), (246, 244, 238))
    d = ImageDraw.Draw(sheet)
    d.text((14, 8), "06 · Thẻ chọn sân", font=font(24), fill=(30, 30, 50))
    d.text((14, 37), "296 × 150", font=font(17), fill=(30, 30, 50))
    d.text((324, 37), "Phóng 2×", font=font(17), fill=(30, 30, 50))
    sheet.paste(card, (14, 60))
    sheet.paste(card.resize((592, 300), Image.Resampling.NEAREST), (324, 60))
    sheet.save(OUT / "06-the-sanh.png")


if __name__ == "__main__":
    main()
