"""Dựng tờ cổng A theo bố cục ghép của C0b."""

import importlib.util
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent
C0B = OUT.with_name("c0b")
C0 = OUT.with_name("c0")

spec = importlib.util.spec_from_file_location("c0b_sheet", C0B / "dung-to.py")
c0b = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c0b)

load, trim, title, place = c0b.load, c0b.trim, c0b.title, c0b.place
RESAMPLE = c0b.RESAMPLE
NAMES = ("cong-trinh-sandau", "cong-trinh-xuongren", "hud-dai")


def preview_building(entry):
    key = entry["id"]
    if key not in c0b.NAMES:
        return c0b.building(entry)
    x, y, width, height = map(int, entry["layer_rect"])
    current = load(c0b.MAP / f"{key}.png").resize((width * 3, height * 3), RESAMPLE)
    left, top, right, bottom = current.getchannel("A").getbbox()
    sprite = Image.new("RGBA", current.size)
    asset = trim(load(OUT / f"{c0b.NAMES[key]}-V25c.png"))
    sprite.alpha_composite(asset.resize((right - left, bottom - top), RESAMPLE), (left, top))
    return sprite, (x, y)


def composites():
    left, top, right, bottom = c0b.PATCH
    width, height = right - left, bottom - top
    terrain = load(C0B / "nen-dao-V25.png").resize((width * 3, height * 3), RESAMPLE)
    for entry in c0b.CONFIG["buildings"]:
        sprite, (x, y) = preview_building(entry)
        if x < right and y < bottom and x * 3 + sprite.width > left * 3 and y * 3 + sprite.height > top * 3:
            terrain.alpha_composite(sprite, ((x - left) * 3, (y - top) * 3))
    terrain = terrain.resize((width, height), RESAMPLE)
    alpha = Image.new("L", (width, height))
    alpha.putdata([round(255 * min(1, x / 11, (width - 1 - x) / 11, y / 11, (height - 1 - y) / 11))
                   for y in range(height) for x in range(width)])
    terrain.putalpha(alpha)
    frame = load(c0b.CAPTURE)
    old_map = load(c0b.ART / "lobby_map.webp").resize(c0b.FRAME, RESAMPLE)
    labels = c0b.foreground_from_capture(frame, old_map)
    frame.alpha_composite(terrain, (left, top))
    frame.alpha_composite(labels.crop(c0b.PATCH), (left, top))
    for width in (960, 640):
        frame.resize((width, width * 9 // 16), RESAMPLE).convert("RGB").save(OUT / f"ghep-V25c-{width}.png")


def comparison():
    sheet = Image.new("RGBA", (1920, 1080), "#182934")
    draw = ImageDraw.Draw(sheet)
    title(draw, (40, 30), "SD-02 · C0c · Viền và vàng", 52)
    title(draw, (40, 95), "Cổng A · Đối chiếu ở cùng tỉ lệ", 26, "#BED4CC")
    for name, x in zip(("Sân Đấu", "Xưởng Rèn", "HUD", "Vùng cắt 640×360"), (195, 473, 785, 1510)):
        title(draw, (x, 153), name, 28)
    rows = (
        ("V2", C0, "V2", C0 / "sanh-ghep-V2-640.png"),
        ("V2.5", C0B, "V25", C0B / "ghep-nen-V25-640.png"),
        ("V25c", OUT, "V25c", OUT / "ghep-V25c-640.png"),
    )
    for index, (label, folder, suffix, screenshot) in enumerate(rows):
        y = 197 + index * 290
        draw.rounded_rectangle((26, y, 1894, y + 270), 14, fill="#243B48")
        title(draw, (47, y + 115), label, 31)
        for name, center, limit in zip(NAMES, (273, 555, 1065), ((260, 235), (255, 235), (725, 205))):
            place(sheet, trim(load(folder / f"{name}-{suffix}.png")), (center, y + 135), limit)
        crop = load(screenshot).crop((75, 52, 384, 278))
        sheet.alpha_composite(crop, (1503, y + 22))
    sheet.convert("RGB").save(OUT / "to-so-sanh-V25c.png")


def line_check():
    sheet = Image.new("RGBA", (2040, 835), "#203743")
    draw = ImageDraw.Draw(sheet)
    title(draw, (28, 22), "Kiểm nét · nhìn ở 640×360, phóng 6×", 42)
    title(draw, (28, 73), "Cùng tỉ lệ hiển thị cho hai bản Sân Đấu và nhân vật", 24, "#BED4CC")
    bounds = (251, 63, 388, 174)
    for x, label, file in (
        (26, "Sân Đấu V2.5", C0B / "ghep-nen-V25-640.png"),
        (872, "Sân Đấu V25c", OUT / "ghep-V25c-640.png"),
    ):
        title(draw, (x, 116), label, 29)
        crop = load(file).crop(bounds)
        enlarged = crop.resize((crop.width * 6, crop.height * 6), Image.Resampling.NEAREST)
        sheet.alpha_composite(enlarged, (x, 147))
    draw.rounded_rectangle((1715, 147, 2007, 797), 14, fill="#182A33")
    concept = OUT.parents[2] / "chibi-v2/out/nv0/chinh-dien-nam.png"
    if concept.exists():
        title(draw, (1732, 173), "Concept NV0", 29)
        pose = trim(load(concept))
        place(sheet, pose, (1860, 351), (239, 275))
    else:
        title(draw, (1732, 173), "Phi công hiện tại", 27)
        title(draw, (1732, 213), "Chưa có concept NV0", 20, "#BED4CC")
        pose = trim(load(c0b.ART / "equipment/outfit_male_pilot_battle.png").crop((0, 0, 360, 724)))
    width = round(pose.width * 21 / pose.height)
    enlarged = pose.resize((width, 21), RESAMPLE).resize((width * 6, 126), Image.Resampling.NEAREST)
    sheet.alpha_composite(enlarged, (1860 - enlarged.width // 2, 512))
    title(draw, (1760, 654), "21 px → 126 px", 21, "#BED4CC")
    sheet.convert("RGB").save(OUT / "kiem-net.png")


def hud_stretch_check():
    strip = load(OUT / "hud-dai-V25c.png")
    sheet = Image.new("RGBA", (1110, 720), "#182934")
    draw = ImageDraw.Draw(sheet)
    title(draw, (24, 21), "HUD V25c · thử kéo ngang", 44)
    title(draw, (24, 82), "Cỡ nguồn", 26)
    title(draw, (459, 82), "Giữa rộng thêm 160 px · cùng chiều cao", 26)
    for row, (name, left, right, middle_left, middle_right) in enumerate((
        ("Ví", 245, 616, 441, 458),
        ("Dock", 821, 1143, 981, 984),
        ("Nút chính", 1153, 1536, 1334, 1349),
    )):
        y = 121 + row * 196
        title(draw, (24, y), name, 22, "#BED4CC")
        top, bottom = 107, 289
        box = (left, top, right, bottom)
        sheet.alpha_composite(strip.crop(box), (24, y + 10))
        left_cap = strip.crop((left, top, middle_left, bottom))
        center = strip.crop((middle_left, top, middle_right, bottom))
        right_cap = strip.crop((middle_right, top, right, bottom))
        center = center.resize((center.width + 160, center.height), RESAMPLE)
        sheet.alpha_composite(left_cap, (459, y + 10))
        sheet.alpha_composite(center, (459 + left_cap.width, y + 10))
        sheet.alpha_composite(right_cap, (459 + left_cap.width + center.width, y + 10))
    sheet.convert("RGB").save(OUT / "kiem-hud-keo-ngang.png")


if __name__ == "__main__":
    composites()
    comparison()
    line_check()
    hud_stretch_check()
