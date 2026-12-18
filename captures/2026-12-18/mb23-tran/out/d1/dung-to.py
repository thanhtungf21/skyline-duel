"""Dựng tờ D1 từ PNG và tọa độ viewport do kịch bản Godot xuất."""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent
GODOT = OUT / "godot"
POSES = ["nam_cho", "bo_a", "bo_b", "nam_cam", "nua", "quy"]
LABELS = ["Nằm chờ", "Bò A", "Bò B", "Nằm cầm (Pháo)", "Nửa", "Quỳ (Lu Gạch)"]
LEVELS = ["060", "072", "085"]
BACKGROUND = "#f3eee3"
INK = "#222b2f"


def font(size, bold=False):
    weight = "-Bold" if bold else ""
    return ImageFont.truetype(f"DejaVuSans{weight}.ttf", size)


def label(image, xy, value, size=22, bold=False, color=INK):
    ImageDraw.Draw(image).text(xy, value, font=font(size, bold), fill=color)


def sheet(width, height, title):
    image = Image.new("RGB", (width, height), BACKGROUND)
    label(image, (20, 13), title, 28, True)
    return image


def shot(map_id, level, index, size, variant=""):
    return f"{map_id}-k{level}-{index + 1:02d}-{POSES[index]}{variant}-{size}"


def frame(name):
    with Image.open(GODOT / f"{name}.png") as image:
        return image.convert("RGB")


def crop(image, box, factor=3):
    piece = image.crop(tuple(round(value) for value in box))
    return piece.resize((piece.width * factor, piece.height * factor), Image.Resampling.NEAREST)


def detail(image, seat, size):
    x, y = seat["ground"]
    scale = size / 960
    half_width = round(55 * scale)
    height = round(85 * scale)
    bottom = round(10 * scale)
    x, y = round(x), round(y)
    return crop(image, (x - half_width, y - height, x + half_width, y + bottom))


def body_sizes(size, frames):
    height = size * 9 // 16
    row = height + 350
    columns = size + 12
    result = sheet(columns * 4 + 28, row * 3 + 56, f"Đoàn Tàu Mây · Ba mức thân · {size} × {height}")
    for row_index, level in enumerate(LEVELS):
        names = [shot("tau", level, i, size, "-sach") for i in [0, 1, 5]]
        names.append(f"tau-hien-tai-{size}")
        titles = [f"k = 0,{level[1:]} · {LABELS[i]}" for i in [0, 1, 5]] + ["Rig hiện hành"]
        for column, (name, title) in enumerate(zip(names, titles)):
            image = frame(name)
            x, y = 20 + column * columns, 56 + row_index * row
            label(result, (x, y), title, 20, True)
            result.paste(image, (x, y + 30))
            for seat, marker in enumerate(frames[name]):
                zoom = detail(image, marker, size)
                offset = seat * (zoom.width + 12)
                label(result, (x + offset, y + 37 + height), f"P{seat + 1} · 3×", 15)
                result.paste(zoom, (x + offset, y + 58 + height))
    result.save(OUT / f"ba-muc-{size}.png")


def six_poses(level, size):
    height = size * 9 // 16
    row = height + 38
    result = sheet(2 * size + 52, 62 + row * 6, f"Đền Đỉnh Gió · k = 0,{level[1:]} · {size} × {height}")
    for index, title in enumerate(LABELS):
        for column, suffix in enumerate(["", "-quay-trai"]):
            direction = ["P1 quay phải", "P1 quay trái"][column]
            x, y = 20 + column * (size + 12), 54 + index * row
            name = shot("den", level, index, size, suffix)
            label(result, (x, y), f"{title} · {direction}", 20, True)
            result.paste(frame(name), (x, y + 29))
    result.save(OUT / f"sau-dang-k{level}-{size}.png")


def head_and_hp(image, seat, size):
    left, top, right, bottom = seat["head"]
    badge_x, badge_y = seat["badge"]
    scale = size / 960
    return crop(image, (min(left, badge_x - 26 * scale) - 2,
                        min(top, badge_y + 13 * scale) - 3,
                        max(right, badge_x + 26 * scale) + 2,
                        max(bottom, badge_y + 17 * scale) + 3))


def health_and_swap(frames):
    health = sheet(1690, 940, "Khoảng hở đầu và dải máu · Đoàn Tàu Mây · Phóng 3×")
    for row, level in enumerate(LEVELS):
        for column, (size, pose) in enumerate([(960, 4), (960, 5), (640, 4), (640, 5)]):
            x, y = 20 + column * 415, 62 + row * 289
            name = shot("tau", level, pose, size, "-sach")
            label(health, (x, y), f"k 0,{level[1:]} · {LABELS[pose]} · {size}", 17, True)
            image = frame(name)
            for seat, marker in enumerate(frames[name]):
                zoom = head_and_hp(image, marker, size)
                offset = seat * 207
                label(health, (x + offset, y + 27), f"P{seat + 1}", 15)
                health.paste(zoom, (x + offset, y + 48))
    health.save(OUT / "dai-mau.png")

    swapped = sheet(1628, 56 + 575 * 6, "Đảo ghế · Tàu Mây · k = 0,72 · P1 nữ, P2 nam")
    for index in range(len(POSES)):
        for x, size in [(20, 960), (992, 640)]:
            y = 58 + index * 575
            name = shot("tau", "072", index, size, "-doi-ghe-sach")
            label(swapped, (x, y), f"{LABELS[index]} · {size}", 20, True)
            swapped.paste(frame(name), (x, y + 30))
    swapped.save(OUT / "doi-ghe.png")


def head_anchors():
    source = OUT / "nguon"
    data = json.loads((source / "neo.json").read_text())
    result = sheet(1020, 420, "Đầu ngang C0a · Mốc đo và điểm neo")
    for x, (sex, anchor) in zip([20, 525], data.items()):
        title = "Nam" if sex == "nam" else "Nữ"
        label(result, (x, 57), f"{title} · Neo C0a {tuple(anchor['anchor'])}", 20, True)
        image = Image.open(source / f"dau-{sex}-4x.png").convert("RGBA")
        y = 98
        result.paste(image, (x, y), image)
        drawing = ImageDraw.Draw(result)
        for name, source_y in [("Đỉnh sọ", anchor["crown"]), ("Cằm", anchor["chin"])]:
            line_y = y + (source_y - anchor["crop"][1]) * anchor["scale"]
            drawing.line((x, line_y, x + 155, line_y), fill="#24767d", width=1)
            label(result, (x + 160, line_y - 9), name, 15)
        px, py = anchor["pivot"]
        drawing.ellipse((x + px - 4, y + py - 4, x + px + 4, y + py + 4),
                        fill="#ffd158", outline="#282024", width=1)
        label(result, (x, 324), "4× · H = 132 px", 18)
        for offset, height in [(275, 33), (384, 22)]:
            scale = height / 132
            thumb = image.resize((round(image.width * scale), round(image.height * scale)),
                                 Image.Resampling.NEAREST)
            result.paste(thumb, (x + offset, y + 16), thumb)
            label(result, (x + offset, y + 92), f"H = {height} px", 15)
    result.save(OUT / "dau-neo.png")


if __name__ == "__main__":
    frames = json.loads((GODOT / "so-do-chup.json").read_text())["frames"]
    for width in (960, 640):
        body_sizes(width, frames)
        for body_level in LEVELS:
            six_poses(body_level, width)
    health_and_swap(frames)
    head_anchors()
