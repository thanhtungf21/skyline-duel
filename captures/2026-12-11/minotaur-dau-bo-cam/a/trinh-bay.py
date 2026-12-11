"""Dựng tờ duyệt A và đo vùng da mặt bị che từ các ảnh Godot."""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
BG = "#142333"
PANEL = "#203649"
INK = "#f5e9d8"
MUTED = "#b7c9d6"
ACCENT = "#ffc27b"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
NAMES = ["Ảnh bay", "P1 · Đuốc", "P2 · Gọn", "P3 · Cán búa hóa bò"]
STEPS = ["Ngắm", "Lấy đà 1", "Lấy đà 2", "Nhả 1"]
OUTFITS = ["Phi công nam", "Nhẫn Giả Gió"]


def label(pen, x, y, value, size=14, color=INK, anchor="la"):
    pen.text((x, y), value, font=ImageFont.truetype(FONT, size), fill=color, anchor=anchor)


def thumbnail(sprite, length):
    factor = length / max(sprite.size)
    size = tuple(max(1, round(side * factor)) for side in sprite.size)
    return sprite.resize(size, Image.Resampling.LANCZOS)


def place(sheet, sprite, x, y):
    sheet.alpha_composite(sprite, (x - sprite.width // 2, y - sprite.height // 2))


def concept(specs):
    fly = ROOT / "art/equipment/arsenal/minotaur/dau_bo.png"
    sprites = [Image.open(fly).convert("RGBA")]
    sprites.extend(Image.open(HERE / spec["file"]).convert("RGBA") for spec in specs)
    sheet = Image.new("RGBA", (960, 490), BG)
    pen = ImageDraw.Draw(sheet)
    label(pen, 28, 22, "Búa Minotaur · Đầu bò Pow cầm tay", 25)
    label(pen, 28, 56, "SD-11 · MB-19   /   Cổng A", 14, MUTED)
    notes = ["Đuôi lửa theo hướng bay", "Lửa đứng, nắm lõi hồng", "Quầng sát gáy, nắm lõi hồng", "Lửa đứng, nắm cán da"]
    for i, (name, note, sprite) in enumerate(zip(NAMES, notes, sprites)):
        left = 24 + i * 230
        x = left + 111
        pen.rounded_rectangle((left, 91, left + 222, 466), 12, fill=PANEL)
        label(pen, x, 109, name, 16, ACCENT, "ma")
        label(pen, x, 136, note, 12, MUTED, "ma")
        large = thumbnail(sprite, 178)
        place(sheet, large, x, 245)
        if i:
            gx, gy = specs[i - 1]["grip"]
            px = x - large.width // 2 + round(gx * large.width / sprite.width)
            py = 245 - large.height // 2 + round(gy * large.height / sprite.height)
            pen.ellipse((px - 4, py - 4, px + 4, py + 4), outline="#9ef5e9", width=1)
            pen.point((px, py), fill="#9ef5e9")
        pen.line((left + 16, 348, left + 206, 348), fill="#42596a")
        length = 26.4 if i == 0 else specs[i - 1]["length"]
        label(pen, x, 362, f"Cạnh dài {length:g} đv trận", 12, MUTED, "ma")
        for offset, width in [(-51, 960), (51, 640)]:
            px = round(length * width / 960)
            place(sheet, thumbnail(sprite, px), x + offset, 409)
            label(pen, x + offset, 430, f"{width} · {px} px", 11, INK, "ma")
    sheet.convert("RGB").save(HERE / "dau-bo-cam-huong.png")


def draw_strip(raw, mode):
    ratio = raw.width / 960
    sheet = Image.new("RGBA", raw.size, BG)
    pen = ImageDraw.Draw(sheet)

    def line(x, y, value, size=14, color=INK, anchor="la"):
        label(pen, round(x * ratio), round(y * ratio), value, round(size * ratio), color, anchor)

    def box(bounds, color):
        pen.rectangle(tuple(round(value * ratio) for value in bounds), fill=color)

    title = "Góc xoay hiện tại" if mode == "xoay" else "Thử giữ đầu bò thẳng đứng khi lấy đà"
    line(18, 13, f"{title} · {raw.width}×{raw.height}", 23)
    line(18, 44, "Ngắm còn cầm búa ở mốc 0,17 s. Nhả 1 dùng cùng đạn Pow cho mọi hướng.", 14, MUTED)
    for outfit, name in enumerate(OUTFITS):
        group_x = 177 + 400 * outfit
        line(group_x + 150, 69, name, 16, ACCENT, "ma")
        for step, caption in enumerate(STEPS):
            line(group_x + 100 * step, 94, caption, 14, INK, "ma")
    for row, name in enumerate(["Đang dùng", *NAMES[1:]]):
        y = 178 + 75 * row
        for col in range(8):
            x = 177 + 100 * col
            box((x - 45, y - 65, x + 47, y + 6), PANEL)
        if row == 3:
            line(18, y - 32, "P3 · Cán búa", 14, ACCENT)
            line(18, y - 12, "hóa bò", 14, ACCENT)
        else:
            line(18, y - 29, name, 14, ACCENT if row else INK)
    sheet.alpha_composite(raw.crop((0, 0, raw.width, round(392 * ratio))), (0, round(14 * ratio)))
    line(18, 428, "Ảnh Godot ở cỡ chơi · mốc 0,170 / 0,245 / 0,600 s khi giữ lực và 0,010 s sau khi thả.", 13, MUTED)
    line(18, 451, "Đạn ở Nhả 1 được đặt cùng một vị trí đối chiếu, theo hướng ngắm 45°.", 13, MUTED)
    return sheet


def skin(pixel):
    red, green, blue, alpha = pixel
    return alpha >= 245 and red >= 168 and red - green >= 13 and green - blue >= 13 and green >= 103


def measure(raw):
    """Đếm pixel da còn nhìn thấy ở ảnh mốc rồi bị sprite thay màu."""
    ratio = raw.width / 960
    results = {}
    for row, name in enumerate(NAMES):
        results[name] = {}
        for outfit, outfit_name in enumerate(OUTFITS):
            numbers = []
            for step in (1, 2):
                x = 177 + 100 * (outfit * 4 + step)
                feet = 154 + 75 * row
                baseline_offset = round(300 * ratio)
                offset = round(75 * row * ratio)
                covered = mask = 0
                for dx in range(round((x - 22) * ratio), round((x + 20) * ratio)):
                    for dy in range(round(106 * ratio), round(137 * ratio)):
                        baseline = raw.getpixel((dx, dy + baseline_offset))
                        if skin(baseline):
                            mask += 1
                            candidate = raw.getpixel((dx, dy + offset))
                            covered += int(max(abs(a - b) for a, b in zip(candidate, baseline)) >= 24)
                assert mask, (name, outfit_name, step, feet)
                numbers.append({"covered": covered, "skin": mask})
            results[name][outfit_name] = numbers
    return results


def main():
    specs = json.loads((HERE / "moc.json").read_text())
    concept(specs)
    results = {}
    for mode in ["xoay", "upright"]:
        results[mode] = {}
        combined = Image.new("RGBA", (960, 924), BG)
        for width in [960, 640]:
            raw = Image.open(HERE / f"raw-{width}-{mode}.png").convert("RGBA")
            results[mode][str(width)] = measure(raw)
            strip = draw_strip(raw, mode)
            strip.convert("RGB").save(HERE / f"tay-{width}-{mode}.png")
            combined.alpha_composite(strip, ((960 - width) // 2, 0 if width == 960 else 552))
        suffix = "" if mode == "xoay" else "-dung"
        combined.convert("RGB").save(HERE / f"dau-bo-cam-tay{suffix}.png")
    (HERE / "che-mat.json").write_text(json.dumps(results, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
