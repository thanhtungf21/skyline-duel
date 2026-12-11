"""Đo ảnh viewport Godot, ghi số và xếp ảnh chụp thành tờ duyệt."""
import csv
import json
from math import floor
from pathlib import Path
from runpy import run_path

from PIL import Image, ImageChops, ImageDraw

OUT = Path(__file__).resolve().parents[1]
A2 = run_path(str(OUT.parent / "a2/dung-to.py"))
a, p2 = A2["a"], A2["p2"]
META = json.loads((OUT / "preview/khung.json").read_text())
RULES = json.loads((OUT / "preview/luat.json").read_text())
MOC = json.loads((OUT / "sprites/moc.json").read_text())
DUYET = OUT / "duyet"
MASK = OUT / "preview/mat-na"
DIRECTIONS = (("phai", "Quay phải"), ("trai", "Quay trái"))
SIZE = (960, 640)
SAMPLES = (("960", 1.), ("640", 2/3), ("x4", 4.))
CYAN = "#75eafe"
GOLD = "#ffd180"
PURPLE = "#c8b8ff"
MINT = "#adf2b2"
COLORS = (PURPLE, CYAN, GOLD, MINT)


def alpha(name):
    with Image.open(MASK / f"{name}.png") as image:
        return image.getchannel("A")


def measure():
    result = []
    for size, scale in SAMPLES:
        for seat, (direction, _) in enumerate(DIRECTIONS):
            prefix = f"{size}-{seat}"
            head = alpha(f"{prefix}-dau")
            for pose in ("deo", "gach", "pow"):
                mask = alpha(f"{prefix}-{pose}")
                counts = [ImageChops.multiply(*(im.point(lambda n: 255 if n >= level else 0)
                                                for im in (head, mask))).histogram()[-1]
                          for level in (1, 128)]
                launch_alpha = ""
                if pose == "pow":
                    x, y = MOC["p2"]["nha"]
                    facing = 1 if seat == 0 else -1
                    launch_alpha = mask.getpixel((floor(160+x*scale*facing), floor(193+y*scale)))
                    assert launch_alpha < 128, (size, seat, launch_alpha)
                result.append((size, direction, pose, *counts, launch_alpha))
    with (OUT / "do-vung-dau.csv").open("w", newline="") as out:
        table = csv.writer(out)
        table.writerow(("co", "huong", "tu_the", "alpha_lon_hon_0_px", "alpha_tu_128_px", "alpha_o_diem_nha"))
        table.writerows(result)

    grid = alpha("dan-640").point(lambda n: 255 if n >= 128 else 0)
    flights = []
    for block, (kind, direction) in enumerate((("gach", "phai"), ("gach", "trai"),
                                               ("lu-pow", "phai"), ("lu-pow", "trai"))):
        lengths = []
        for deg in range(360):
            x, y = (deg % 40)*24, (block*9 + deg//40)*24
            bounds = grid.crop((x, y, x+24, y+24)).getbbox()
            lengths.append(max(bounds[2]-bounds[0], bounds[3]-bounds[1]))
        assert min(lengths) >= 8 and max(lengths) < 24
        flights.append((kind, direction, min(lengths), max(lengths)))
    with (OUT / "do-dan-640.csv").open("w", newline="") as out:
        table = csv.writer(out)
        table.writerow(("dan", "huong", "canh_dai_nho_nhat_px", "canh_dai_lon_nhat_px"))
        table.writerows(flights)

    for seat in (0, 1):
        for variant in ("thuong", "pow"):
            probe = RULES["ca_do"][f"{seat}-{variant}"]
            assert (probe["ho"], probe["sat_thuong"]) == (32., 82.)
        pow_shot = RULES["loat"][f"{seat}-pow"]
        assert pow_shot["dan_dong_thoi"] == len(pow_shot["phat"]) == len(pow_shot["va_cham"]) == 1
    for record in META.values():
        for width, path in record["khung"].items():
            with Image.open(OUT / path) as image:
                assert image.size == (int(width), int(width)*9//16)
    print("Vùng đầu:", result, "\nCỡ đạn:", flights)


def field_pixel(entry, at, width):
    z = width / 960
    return tuple((value - origin)*z for value, origin in zip(at, entry["goc_nhin"]))


def annotate(key, width):
    entry = META[key]
    image = a.read(OUT / entry["khung"][str(width)])
    z = width / 960
    feet = field_pixel(entry, entry["chan"], width)
    if entry["thuoc"]:
        gauge = p2.aim_guide(image.size, feet, entry["huong"], entry["goc"], z,
                             "Cung có kim", True, tuple(MOC["p2"]["nha"]))
        image.alpha_composite(gauge)
    if "-ho-ban-kinh" in key:
        draw = ImageDraw.Draw(image)
        blast = entry["va_cham"]
        x, y = field_pixel(entry, blast["tam"], width)
        for radius, color in ((blast["ho"], GOLD), (blast["sat_thuong"], CYAN)):
            r = radius * z
            draw.ellipse((x-r, y-r, x+r, y+r), outline=color, width=max(1, round(z*1.8)))
        draw.line((x-4*z, y, x+4*z, y), fill="#ffffff")
        draw.line((x, y-4*z, x, y+4*z), fill="#ffffff")
        a.text(image, (20, 23), "Hố 32 px", 16, GOLD, True, stroke=2)
        a.text(image, (20, 49), "Sát thương 82 px", 16, CYAN, True, stroke=2)
    return image


def save(image, path):
    image.convert("RGB").save(path, optimize=True)


def new(title, subtitle, width, height):
    image = Image.new("RGBA", (width, height), a.BG)
    a.title(image, title, subtitle)
    return image


def thumbnail(key, size=(204, 138), shooter=False):
    entry = META[key]
    image = annotate(key, 960)
    focus = entry["chan"] if shooter else entry.get("tam", entry["chan"])
    if shooter or (not entry["dan"] and "va_cham" not in entry):
        focus = (focus[0] + 8*entry["huong"], focus[1]-20)
    cx, cy = field_pixel(entry, focus, 960)
    w, h = size[0]/1.55, size[1]/1.55
    left = max(0, min(image.width-w, cx-w/2))
    top = max(0, min(image.height-h, cy-h/2))
    return image.crop((round(left), round(top), round(left+w), round(top+h))).resize(size, Image.Resampling.LANCZOS)


def sequence(title, subtitle, filename, sections):
    per_row = max(len(cases) for cases in sections)
    width = 48+per_row*216-12
    page = new(title, subtitle, width, 105+len(sections)*2*194)
    y = 96
    for cases in sections:
        for direction, heading in DIRECTIONS:
            a.text(page, (24, y), heading, 16, a.GOLD, True)
            for index, (name, label) in enumerate(cases):
                x = 24 + index*216
                page.alpha_composite(thumbnail(f"{direction}-{name}", shooter=label == "Đeo lại"), (x, y+25))
                a.text(page, (x, y+169), label, 13 if len(label) > 22 else 15, a.INK, True)
            y += 194
    save(page, OUT / filename)


def craters():
    page = new("Lu Gạch A · Hố và sát thương",
               "Bến Mây · Vàng 32 px, lam 82 px · Crop 1:1 từ ảnh Godot 960×540", 1130, 624)
    for row, (direction, heading) in enumerate(DIRECTIONS):
        for col, (kind, title) in enumerate((("thuong", "Thường"), ("pow", "Pow"))):
            key = f"{direction}-{kind}-ho-ban-kinh"
            scene = annotate(key, 960)
            entry = META[key]
            x, y = field_pixel(entry, entry["va_cham"]["tam"], 960)
            left = min(max(0, round(x)-255), 450)
            top = min(max(0, round(y)-108), 324)
            tile = scene.crop((left, top, left+510, top+216))
            at = (24+col*555, 124+row*244)
            page.alpha_composite(tile, at)
            a.text(page, (at[0], at[1]-23), f"{title} · {heading}", 16, bold=True)
    save(page, OUT / "04-ho.png")


def details():
    page = new("Lu Gạch A · Điểm tiếp xúc P2",
               "Crop ảnh Godot 960×540 · Tím: neo đeo   Lam: tay nắm   Vàng: tay đỡ   Lục: điểm nhả",
               1160, 666)
    for row, (direction, heading) in enumerate(DIRECTIONS):
        a.text(page, (24, 104+row*268), heading, 17, GOLD, True)
        for col, (case, label) in enumerate((("thuong-nghi", "Đeo lưng"), ("thuong-giu", "Cầm gạch"),
                                             ("pow-giu", "Ôm lu Pow"))):
            key = f"{direction}-{case}"
            entry = META[key]
            source = a.read(OUT / entry["khung"]["960"])
            feet = field_pixel(entry, entry["chan"], 960)
            w, h, zoom = 108, 62, 3.25
            left = round(feet[0] - w/2 + 7*entry["huong"])
            top = round(feet[1] - h + 10)
            tile = source.crop((left, top, left+w, top+h))
            tile = tile.resize((round(w*zoom), round(h*zoom)), Image.Resampling.NEAREST)
            coords = MOC["p2"]
            markers = [(coords["eo"], PURPLE)] if col == 0 else [(coords["tay"]["giu"], CYAN), (coords["nha"], MINT)]
            if col == 2:
                markers.append((coords["tay_do"], GOLD))
            for (x, y), color in markers:
                x = (feet[0] + x*entry["huong"] - left)*zoom
                y = (feet[1] + y - top)*zoom
                ImageDraw.Draw(tile).ellipse((x-3, y-3, x+3, y+3), outline=color, width=2)
            dest = (24+col*378, 132+row*268)
            page.alpha_composite(tile, dest)
            a.text(page, (dest[0], dest[1]+208), label, 16, bold=True)
    save(page, OUT / "05-moc-cam.png")


def indices():
    lines = ["# Khung Godot Lu Gạch B", "",
             "Ảnh viewport nguyên cỡ. Tên cột là chiều rộng ảnh, hai ảnh cùng góc nhìn.", ""]
    for direction, heading in DIRECTIONS:
        lines.extend((f"## {heading}", "",
                      "| Tư thế / phát | 960×540 | 640×360 |", "| --- | --- | --- |"))
        for key, entry in META.items():
            if key.startswith(direction):
                label = key[len(direction)+1:]
                paths = [entry["khung"][str(width)] for width in SIZE]
                lines.append(f"| {label} | [960]({paths[0]}) | [640]({paths[1]}) |")
        lines.append("")
    (OUT / "KHUNG-GODOT.md").write_text("\n".join(lines) + "\n")


def main():
    DUYET.mkdir(exist_ok=True)
    measure()
    for key in META:
        if META[key]["thuoc"] or key.endswith("ho-ban-kinh"):
            for width in SIZE:
                save(annotate(key, width), DUYET / f"{key}-{width}.png")
    sequence("Lu Gạch A · Thường", "Ảnh Godot 960×540, crop vùng thao tác · Sprite và đạn thật",
             "01-thuong.png", (
                 (("thuong-nghi", "Đeo lưng"), ("thuong-bo-a", "Bò · A"), ("thuong-bo-b", "Bò · B"),
                  ("thuong-rut", "Rút"), ("thuong-giu", "Giữ lực")),
                 (("thuong-nha", "Nhả"), ("thuong-bay", "Bay"), ("thuong-chop", "Chớp"),
                  ("thuong-manh", "Mảnh"), ("thuong-bui", "Bụi"), ("thuong-tan", "Khói tan"), ("thuong-ho", "Hố")),
             ))
    sequence("Lu Gạch A · Pow", "Ảnh Godot 960×540, crop vùng thao tác · Một lu từ lúc nhả đến va chạm",
             "02-pow.png", (
                 (("pow-go", "Gỡ lu"), ("pow-rung", "Rung và nóng lên"), ("pow-giu", "Ôm giữ lực"),
                  ("pow-nha", "Nhả"), ("pow-bay", "Bay")),
                 (("pow-chop", "Chớp"), ("pow-manh", "Lu vỡ và gạch văng"), ("pow-bui", "Bụi"),
                  ("pow-tan", "Khói tan"), ("pow-ho", "Hố"), ("pow-ho", "Đeo lại")),
             ))
    sequence("Lu Gạch A · Biến thể", "Crop ảnh Godot 960×540 · +1/+2 cắt theo từng lần nhả, ×3 cùng một khung",
             "03-bien-the.png", (
                 (("st-bay", "+ST"), ("x3-bay", "×3"), ("giam-thuong-bay", "Gạch · giảm chuyển động"),
                  ("giam-pow-bay", "Lu · giảm chuyển động")),
                 (("plus-1-nha-1", "+1 · lượt 1"), ("plus-1-nha-2", "+1 · lượt 2"),
                  ("plus-2-nha-1", "+2 · lượt 1"), ("plus-2-nha-2", "+2 · lượt 2"),
                  ("plus-2-nha-3", "+2 · lượt 3")),
             ))
    craters()
    details()
    indices()
    print(f"Đã kiểm {len(META)*2} ảnh viewport và tạo 5 tờ duyệt.")


if __name__ == "__main__":
    main()
