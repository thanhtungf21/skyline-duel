"""Đo ảnh viewport Godot của Phi Tiêu B, ghi số và xếp ảnh chụp thành tờ duyệt."""
import csv
import json
from functools import lru_cache
from math import floor
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parents[1]
META = json.loads((OUT / "preview/khung.json").read_text())
RULES = json.loads((OUT / "preview/luat.json").read_text())
MOC = json.loads((OUT / "sprites/moc.json").read_text())
MASK = OUT / "preview/mat-na"
DIRECTIONS = (("phai", "Quay phải"), ("trai", "Quay trái"))
SAMPLES = (("960", 1.0), ("640", 2 / 3), ("x4", 4.0))
BG, INK, MUTED, GOLD, CYAN, MINT, PURPLE = "#142331", "#f4f5f2", "#b8ccd4", "#ffe1a1", "#75eafe", "#adf2b2", "#c8b8ff"


@lru_cache
def font(size, bold=False):
    return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/DejaVuSans{'-Bold' if bold else ''}.ttf", size)


def text(im, at, value, size=15, color=INK, bold=False):
    ImageDraw.Draw(im).text(at, value, fill=color, font=font(size, bold))


def read(path):
    return Image.open(path).convert("RGBA")


def alpha(name):
    return Image.open(MASK / f"{name}.png").getchannel("A")


def measure():
    rows = []
    for size, scale in SAMPLES:
        for seat, (direction, _) in enumerate(DIRECTIONS):
            head = alpha(f"{size}-{seat}-dau")
            for pose in ("deo", "kunai", "pow"):
                mask = alpha(f"{size}-{seat}-{pose}")
                counts = [ImageChops.multiply(*(im.point(lambda n, lv=level: 255 if n >= lv else 0) for im in (head, mask))).histogram()[-1]
                          for level in (1, 128)]
                launch = ""
                if pose in ("kunai", "pow"):
                    x, y = MOC["p2"]["nha"]
                    facing = 1 if seat == 0 else -1
                    launch = mask.getpixel((floor(160 + x * scale * facing), floor(193 + y * scale)))
                rows.append((size, direction, pose, *counts, launch))
    with (OUT / "do-vung-dau.csv").open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(("co", "huong", "tu_the", "alpha_lon_hon_0_px", "alpha_tu_128_px", "alpha_o_diem_nha"))
        w.writerows(rows)
    for seat in (0, 1):
        for variant in ("thuong", "pow"):
            probe = RULES["ca_do"][f"{seat}-{variant}"]
            assert (probe["ho"], probe["sat_thuong"]) == (18.0, 82.0), probe
        shot = RULES["loat"][f"{seat}-pow"]
        assert shot["dan_dong_thoi"] == len(shot["phat"]) == len(shot["va_cham"]) == 1
    for record in META.values():
        for width, path in record["khung"].items():
            with Image.open(OUT / path) as image:
                assert image.size == (int(width), int(width) * 9 // 16), path
    return rows


def field_pixel(entry, at, width):
    z = width / 960
    return tuple((v - o) * z for v, o in zip(at, entry["goc_nhin"]))


def annotate(key, width):
    entry = META[key]
    image = read(OUT / entry["khung"][str(width)])
    if key.endswith("ho-ban-kinh"):
        z = width / 960
        draw = ImageDraw.Draw(image)
        blast = entry["va_cham"]
        x, y = field_pixel(entry, blast["tam"], width)
        for radius, color in ((blast["ho"], GOLD), (blast["sat_thuong"], CYAN)):
            r = radius * z
            draw.ellipse((x - r, y - r, x + r, y + r), outline=color, width=max(1, round(z * 1.8)))
        text(image, (20, 20), "Hố 18 px", 16, GOLD, True)
        text(image, (20, 44), "Sát thương 82 px", 16, CYAN, True)
    return image


def thumb(key, size=(280, 168), shooter=False, zoom=1.9):
    entry = META[key]
    image = annotate(key, 960)
    focus = entry["chan"] if shooter else entry.get("tam", entry["chan"])
    if shooter or (not entry["dan"] and "va_cham" not in entry):
        focus = (focus[0] + 10 * entry["huong"], focus[1] - 18)
    cx, cy = field_pixel(entry, focus, 960)
    w, h = size[0] / zoom, size[1] / zoom
    left = max(0, min(image.width - w, cx - w / 2))
    top = max(0, min(image.height - h, cy - h / 2))
    return image.crop((round(left), round(top), round(left + w), round(top + h))).resize(size, Image.Resampling.LANCZOS)


def sequence(title, subtitle, filename, sections, cell=(280, 168)):
    per_row = max(len(s) for s in sections)
    width = 48 + per_row * (cell[0] + 12)
    page = Image.new("RGBA", (width, 110 + len(sections) * 2 * (cell[1] + 54)), BG)
    text(page, (24, 16), title, 30, INK, True)
    text(page, (24, 60), subtitle, 15, MUTED)
    y = 96
    for cases in sections:
        for direction, heading in DIRECTIONS:
            text(page, (24, y), heading, 16, GOLD, True)
            for i, (name, label, near) in enumerate(cases):
                x = 24 + i * (cell[0] + 12)
                page.alpha_composite(thumb(f"{direction}-{name}", cell, shooter=near), (x, y + 26))
                text(page, (x, y + 30 + cell[1]), label, 15, INK, True)
            y += cell[1] + 54
    page.convert("RGB").save(OUT / filename, optimize=True)


def craters():
    page = Image.new("RGBA", (1150, 640), BG)
    text(page, (24, 16), "Phi Tiêu B · Hố và sát thương", 30, INK, True)
    text(page, (24, 60), "Bến Mây · vàng 18 px, lam 82 px · crop 1:1 từ ảnh Godot 960×540", 15, MUTED)
    for row, (direction, heading) in enumerate(DIRECTIONS):
        for col, (kind, title) in enumerate((("thuong", "Thường"), ("pow", "Pow"))):
            key = f"{direction}-{kind}-ho-ban-kinh"
            scene = annotate(key, 960)
            entry = META[key]
            x, y = field_pixel(entry, entry["va_cham"]["tam"], 960)
            left = min(max(0, round(x) - 255), 450)
            top = min(max(0, round(y) - 108), 324)
            at = (24 + col * 565, 120 + row * 250)
            page.alpha_composite(scene.crop((left, top, left + 540, top + 216)), at)
            text(page, (at[0], at[1] - 24), f"{title} · {heading}", 16, INK, True)
    page.convert("RGB").save(OUT / "03-ho.png", optimize=True)


def details():
    page = Image.new("RGBA", (1160, 700), BG)
    text(page, (24, 16), "Phi Tiêu B · Điểm tiếp xúc P2", 30, INK, True)
    text(page, (24, 60), "Crop ảnh Godot 960×540 · tím: điểm đeo · lam: tay nắm · lục: điểm nhả", 15, MUTED)
    cases = (("thuong-nghi", "Đeo lưng"), ("thuong-giu", "Cầm kunai"), ("pow-giu", "Cầm shuriken"))
    for row, (direction, heading) in enumerate(DIRECTIONS):
        text(page, (24, 100 + row * 290), heading, 17, GOLD, True)
        for col, (case, label) in enumerate(cases):
            key = f"{direction}-{case}"
            entry = META[key]
            src = read(OUT / entry["khung"]["960"])
            feet = field_pixel(entry, entry["chan"], 960)
            w, h, zoom = 108, 70, 3.25
            left, top = round(feet[0] - w / 2 + 7 * entry["huong"]), round(feet[1] - h + 10)
            tile = src.crop((left, top, left + w, top + h)).resize((round(w * zoom), round(h * zoom)), Image.Resampling.NEAREST)
            marks = [(MOC["p2"]["eo"], PURPLE)] if col == 0 else [(MOC["p2"]["tay"]["giu"], CYAN), (MOC["p2"]["nha"], MINT)]
            for (x, y), color in marks:
                px = (feet[0] + x * entry["huong"] - left) * zoom
                py = (feet[1] + y - top) * zoom
                ImageDraw.Draw(tile).ellipse((px - 4, py - 4, px + 4, py + 4), outline=color, width=2)
            dest = (24 + col * 378, 130 + row * 290)
            page.alpha_composite(tile, dest)
            text(page, (dest[0], dest[1] + 232), label, 16, INK, True)
    page.convert("RGB").save(OUT / "04-moc-cam.png", optimize=True)


def small_640():
    keys = [("thuong-bay", "Kunai bay"), ("pow-bay", "Shuriken bay"), ("thuong-manh", "Vết V"), ("pow-manh", "Vết X")]
    page2 = Image.new("RGBA", (1180, 110 + 2 * 4 * 0 + 2 * 220 + 40), BG)
    text(page2, (24, 16), "Phi Tiêu B · Cỡ chơi 640×360", 30, INK, True)
    text(page2, (24, 60), "Mỗi ô: crop 160×90 của ảnh Godot 640×360, phóng ×2 (cùng điểm ảnh). Hàng trên quay phải, hàng dưới quay trái.", 15, MUTED)
    for r, (direction, heading) in enumerate(DIRECTIONS):
        for c, (key, label) in enumerate(keys):
            entry = META[f"{direction}-{key}"]
            src = read(OUT / entry["khung"]["640"])
            cx, cy = field_pixel(entry, entry.get("tam", entry["chan"]), 640)
            left = max(0, min(src.width - 140, round(cx) - 70))
            top = max(0, min(src.height - 90, round(cy) - 45))
            tile = src.crop((left, top, left + 140, top + 90)).resize((280, 180), Image.Resampling.NEAREST)
            page2.alpha_composite(tile, (24 + c * 292, 110 + r * 220))
            text(page2, (24 + c * 292, 110 + r * 220 + 184), f"{label} · {heading.split()[-1]}", 14, INK, True)
    page2.convert("RGB").save(OUT / "05-cod-640.png", optimize=True)


def index():
    lines = ["# Khung Godot Phi Tiêu B", "", "Ảnh viewport nguyên cỡ, hai ảnh cùng góc nhìn.", ""]
    for direction, heading in DIRECTIONS:
        lines += [f"## {heading}", "", "| Tư thế / phát | 960×540 | 640×360 |", "| --- | --- | --- |"]
        for key, entry in META.items():
            if key.startswith(direction):
                lines.append(f"| {key[len(direction) + 1:]} | [960]({entry['khung']['960']}) | [640]({entry['khung']['640']}) |")
        lines.append("")
    (OUT / "KHUNG-GODOT.md").write_text("\n".join(lines) + "\n")


def main():
    rows = measure()
    sequence("Phi Tiêu B · Thường · kunai", "Ảnh Godot 960×540, crop vùng thao tác · sprite, vệt và chạm thật",
             "01-thuong.png", (
                 (("thuong-nghi", "Đeo lưng", True), ("thuong-bo-a", "Bò · A", True), ("thuong-bo-b", "Bò · B", True),
                  ("thuong-rut", "Rút kunai", True), ("thuong-giu", "Giữ lực", True)),
                 (("thuong-nha", "Nhả + xẹt", False), ("thuong-bay", "Bay", False), ("thuong-chop", "Chớp", False),
                  ("thuong-manh", "Vết chém V", False), ("thuong-bui", "Bụi", False), ("thuong-tan", "Khói tan", False),
                  ("thuong-ho", "Hố", False)),
             ))
    sequence("Phi Tiêu B · Pow · shuriken", "Ảnh Godot 960×540, crop vùng thao tác · một shuriken từ lúc gỡ đến va chạm",
             "02-pow.png", (
                 (("pow-go-a", "Gỡ khỏi lưng", True), ("pow-go-b", "Đưa ra trước", True), ("pow-rung", "Xoay chậm trên tay", True),
                  ("pow-giu", "Giữ lực", True), ("pow-nha", "Nhả + xẹt", False)),
                 (("pow-bay", "Bay xoay", False), ("pow-chop", "Chớp", False), ("pow-manh", "Vết chém X", False),
                  ("pow-bui", "Bụi", False), ("pow-tan", "Khói tan", False), ("pow-ho", "Hố", False)),
             ))
    craters()
    details()
    small_640()
    index()
    print(f"Đã đo {len(rows)} ca, kiểm {len(META) * 2} ảnh viewport, tạo 5 tờ duyệt.")
    for r in rows:
        print(r)


if __name__ == "__main__":
    main()
