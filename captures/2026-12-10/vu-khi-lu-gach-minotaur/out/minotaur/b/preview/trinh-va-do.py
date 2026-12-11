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


def alpha(name):
    with Image.open(MASK / f"{name}.png") as image:
        return image.getchannel("A")


def measure():
    result = []
    for size, scale in SAMPLES:
        for seat, (direction, _) in enumerate(DIRECTIONS):
            prefix = f"{size}-{seat}"
            head = alpha(f"{prefix}-dau")
            for pose in ("deo", "rut", "bua", "pow"):
                mask = alpha(f"{prefix}-{pose}")
                counts = [ImageChops.multiply(*(im.point(lambda n: 255 if n >= level else 0)
                                                for im in (head, mask))).histogram()[-1]
                          for level in (1, 128)]
                launch_alpha = ""
                if pose in ("bua", "pow", "rut"):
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
    for block, (kind, direction) in enumerate((("bua", "phai"), ("bua", "trai"),
                                               ("pow", "phai"), ("pow", "trai"))):
        lengths = []
        for deg in range(360):
            x, y = (deg % 40)*24, (block*9 + deg//40)*24
            bounds = grid.crop((x, y, x+24, y+24)).getbbox()
            assert bounds and all(0 < edge < 24 for edge in bounds), (kind, direction, deg, bounds)
            lengths.append(min(bounds[2]-bounds[0], bounds[3]-bounds[1]))
        assert min(lengths) >= 8 and max(lengths) < 24
        flights.append((kind, direction, min(lengths), max(lengths)))
    with (OUT / "do-dan-640.csv").open("w", newline="") as out:
        table = csv.writer(out)
        table.writerow(("dan", "huong", "canh_ngan_nho_nhat_px", "canh_ngan_lon_nhat_px"))
        table.writerows(flights)

    for seat in (0, 1):
        for variant, radius in (("thuong", 20), ("pow", 16), ("lightning", 24)):
            probe = RULES["ca_do"][f"{seat}-{variant}"]
            assert (probe["ho"], probe["sat_thuong"], probe["do_sau_hinh_thang"]) == (radius, 82, 0)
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
        a.text(image, (20, 23), f"Hố {blast['ho']:g} px", 16, GOLD, True, stroke=2)
        a.text(image, (20, 49), f"Sát thương {blast['sat_thuong']:g} px", 16, CYAN, True, stroke=2)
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


def crater_tile(key, size=(235, 179)):
    image = annotate(key, 960)
    blast = META[key]["va_cham"]
    x, y = field_pixel(META[key], blast["tam"], 960)
    w, h = size
    left = min(max(0, round(x-w/2)), image.width-w)
    top = min(max(0, round(y-h/2)), image.height-h)
    return image.crop((left, top, left+w, top+h))


def craters():
    page = new("Búa Minotaur A · Đối chiếu va chạm và hố",
               "Bến Mây · Vàng: bán kính hố · Lam: bán kính sát thương 82 px · Crop 1:1", 1280, 586)
    for row, (direction, heading) in enumerate(DIRECTIONS):
        cases = (("thuong-ho-ban-kinh", "Thường · 20 px"), ("pow-ho-ban-kinh", "Pow · 16 px"),
                 ("lightning-ho-ban-kinh", "Sấm Sét · 24 px"), ("pow-manh", "Pow · lõi và tia"),
                 ("lightning-chop", "Sấm Sét · nổ thường"))
        for col, (case, title) in enumerate(cases):
            at = (24+col*248, 125+row*231)
            page.alpha_composite(crater_tile(f"{direction}-{case}"), at)
            a.text(page, (at[0], at[1]-23), f"{title} · {heading.lower()}", 14, bold=True)
    save(page, OUT / "04-ho.png")


def details():
    page = new("Búa Minotaur A · Các mốc P2",
               "Crop Godot 960×540 · Tím: khoen đeo   Lam: tay nắm   Lục: điểm nhả", 1264, 586)
    for row, (direction, heading) in enumerate(DIRECTIONS):
        a.text(page, (24, 99+row*237), heading, 17, GOLD, True)
        cases = (("thuong-nghi", "Đeo lưng"), ("thuong-rut", "Vừa rút"),
                 ("thuong-giu", "Cầm búa"), ("pow-giu", "Cầm đầu bò lửa"))
        for col, (case, label) in enumerate(cases):
            entry = META[f"{direction}-{case}"]
            source = a.read(OUT / entry["khung"]["960"])
            feet = field_pixel(entry, entry["chan"], 960)
            w, h, zoom = 96, 60, 3
            left = round(feet[0] - w/2 + 7*entry["huong"])
            top = round(feet[1] - h + 10)
            tile = source.crop((left, top, left+w, top+h)).resize((w*zoom, h*zoom), Image.Resampling.NEAREST)
            coords = MOC["p2"]
            markers = [(coords["eo"], PURPLE)] if col == 0 else [
                (coords["tay"]["rut" if col == 1 else "giu"], CYAN), (coords["nha"], MINT)]
            for (x, y), color in markers:
                x = (feet[0] + x*entry["huong"] - left)*zoom
                y = (feet[1] + y - top)*zoom
                ImageDraw.Draw(tile).ellipse((x-4, y-4, x+4, y+4), outline=color, width=2)
            dest = (24+col*306, 125+row*237)
            page.alpha_composite(tile, dest)
            a.text(page, (dest[0], dest[1]+184), label, 16, bold=True)
    save(page, OUT / "05-moc-cam.png")


def quick_review():
    page = new("Búa Minotaur · Bản nháp B", "Dáng A · Khung Godot gốc 640×360 · Hai hướng", 1320, 1130)
    cases = (("phai-thuong-giu", "Giữ lực · thường"), ("trai-pow-nha", "Nhả Pow · chém tím"))
    for col, (key, label) in enumerate(cases):
        x = 16+col*650
        a.text(page, (x, 92), label, 19, GOLD, True)
        page.alpha_composite(annotate(key, 640), (x, 119))
    a.text(page, (16, 506), "Nhịp chính · Crop 960×540 phóng lớn", 20, GOLD, True)
    cases = (
        ("phai-thuong-bo-b", "Bò với búa đeo"), ("phai-thuong-rut", "Vừa rút"),
        ("phai-thuong-vung", "Vung búa"), ("trai-pow-gio", "Giơ cao"),
        ("trai-pow-hoa-cuoi", "Búa hóa lửa"), ("trai-pow-chem", "Vệt chém"),
        ("phai-thuong-bay", "Búa xoay"), ("phai-st-bay", "+ST"),
        ("trai-x3-bay", "Ba nhánh ×3"), ("trai-pow-bay", "Một đầu bò Pow"),
        ("phai-pow-bui", "Tia tím-hồng"), ("trai-pow-ho", "Hố Pow"),
    )
    for i, (case, label) in enumerate(cases):
        x, y = 16+216*(i%6), 541+172*(i//6)
        page.alpha_composite(thumbnail(case), (x, y))
        a.text(page, (x, y+142), label, 14, bold=True)
    for i, (key, label) in enumerate((
        ("thuong", "Thường · 20 px"), ("pow", "Pow · 16 px"), ("lightning", "Sấm Sét · 24 px"),
    )):
        x = 16+i*247
        page.alpha_composite(crater_tile(f"phai-{key}-ho-ban-kinh"), (x, 916))
        a.text(page, (x, 1102), label, 14, bold=True)
    a.text(page, (770, 925), "Các hố tròn cùng tỉ lệ", 21, GOLD, True)
    a.text(page, (770, 968), "Vàng · bán kính hố", 16, GOLD)
    a.text(page, (770, 999), "Lam · bán kính sát thương 82 px", 16, CYAN)
    a.text(page, (770, 1051), "Đạn 640×360 · cạnh ngắn ≥ 8 px", 16, a.MUTED)
    save(page, OUT / "minotaur-b-dang.png")


def indices():
    lines = ["# Khung Godot Búa Minotaur B", "",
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
    sequence("Búa Minotaur A · Thường", "Ảnh Godot 960×540, crop vùng thao tác · Sprite và đạn thật",
             "01-thuong.png", (
                 (("thuong-nghi", "Đeo lưng"), ("thuong-bo-a", "Bò · A"), ("thuong-bo-b", "Bò · B"),
                  ("thuong-rut", "Vừa rút"), ("thuong-vung", "Vung qua vai"), ("thuong-giu", "Giữ lực")),
                 (("thuong-nha", "Nhả"), ("thuong-bay", "Bay"), ("thuong-chop", "Chớp"),
                  ("thuong-manh", "Mảnh"), ("thuong-bui", "Bụi"), ("thuong-tan", "Khói tan"), ("thuong-ho", "Hố")),
             ))
    sequence("Búa Minotaur A · Pow", "Ảnh Godot 960×540, crop vùng thao tác · Một đầu bò lửa từ lúc nhả đến va chạm",
             "02-pow.png", (
                 (("pow-rut", "Vừa rút"), ("pow-gio", "Giơ cao"), ("pow-hoa-dau", "Bắt đầu tan"),
                  ("pow-hoa-cuoi", "Đầu bò lửa hiện dần"), ("pow-giu", "Giữ lực"),
                  ("pow-nha", "Nhả"), ("pow-chem", "Vệt chém tím")),
                 (("pow-bay", "Bay theo tiếp tuyến"), ("pow-chop", "Chớp lõi"), ("pow-manh", "Lõi và tia"),
                  ("pow-bui", "Tia tím-hồng"),
                  ("pow-tan", "Khói tan"), ("pow-ho", "Hố")),
             ))
    sequence("Búa Minotaur A · Biến thể", "Crop ảnh Godot 960×540 · +1/+2 cắt theo từng lần nhả, ×3 cùng một khung",
             "03-bien-the.png", (
                 (("st-bay", "+ST"), ("x3-bay", "×3"), ("giam-thuong-bay", "Búa · giảm chuyển động"),
                  ("giam-pow-bay", "Pow · giảm chuyển động")),
                 (("plus-1-nha-1", "+1 · lượt 1"), ("plus-1-nha-2", "+1 · lượt 2"),
                  ("plus-2-nha-1", "+2 · lượt 1"), ("plus-2-nha-2", "+2 · lượt 2"),
                  ("plus-2-nha-3", "+2 · lượt 3")),
             ))
    craters()
    details()
    quick_review()
    indices()
    print(f"Đã kiểm {len(META)*2} ảnh viewport và tạo 6 tờ duyệt.")


if __name__ == "__main__":
    main()
