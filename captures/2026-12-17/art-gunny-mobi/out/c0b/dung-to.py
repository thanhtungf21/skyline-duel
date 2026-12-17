"""Compose the C0b previews from Skyline assets and the existing C0 Godot capture."""

import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
C0 = OUT.with_name("c0")
ART = ROOT / "art"
MAP = ART / "lobby_map"
CAPTURE = C0 / "sanh-hien-tai-960.png"
RESAMPLE = Image.Resampling.LANCZOS
FRAME = (960, 540)
PATCH = (60, 80, 620, 480)
NAMES = {"arena": "cong-trinh-sandau", "forge": "cong-trinh-xuongren"}
HUD_CROPS = [(0, 11, 76, 82), (456, 7, 600, 47), (883, 92, 951, 163),
             (717, 455, 872, 534), (6, 469, 193, 529)]
LABELS = [(480, 79, 568, 113), (181, 132, 289, 164), (150, 386, 268, 421),
          (328, 433, 426, 472), (549, 268, 695, 304), (116, 90, 299, 128),
          (706, 84, 862, 117), (489, 439, 674, 470), (690, 394, 813, 429)]
CONFIG = json.loads((ROOT / "ui/lobby_map.json").read_text())


def load(path):
    with Image.open(path) as image:
        return image.convert("RGBA")


def trim(image):
    bounds = image.getchannel("A").point(lambda a: 255 if a >= 48 else 0).getbbox()
    return image.crop(bounds)


def title(draw, pos, value, size, color="#FFEDCF"):
    font = ImageFont.truetype(str(ART / "fonts/Baloo2-Variable.ttf"), size)
    font.set_variation_by_axes([700])
    draw.text(pos, value, font=font, fill=color, anchor="lt")


def place(board, image, center, limit):
    picture = ImageOps.contain(image, limit, RESAMPLE)
    board.alpha_composite(picture, (center[0] - picture.width // 2,
                                   center[1] - picture.height // 2))


def current_hud(screenshot):
    strip = Image.new("RGBA", (1536, 384))
    for bounds, x in zip(HUD_CROPS, (126, 398, 660, 970, 1300)):
        place(strip, screenshot.crop(bounds), (x, 192), (290, 220))
    strip.save(OUT / "hud-dai-hien-tai.png")
    return strip


def building(entry):
    key = entry["id"]
    original = load(MAP / f"{key}.png")
    x, y, width, height = map(int, entry["layer_rect"])
    sprite = original.resize((width * 3, height * 3), RESAMPLE)
    if key in NAMES:
        left, top, right, bottom = sprite.getchannel("A").getbbox()
        replacement = trim(load(OUT / f"{NAMES[key]}-V25.png"))
        sprite = Image.new("RGBA", sprite.size)
        # Match the current painted footprint inside layer_rect, as in C0.
        sprite.alpha_composite(replacement.resize((right-left, bottom-top), RESAMPLE), (left, top))
    elif key not in {"arena", "practice", "forge", "market"}:
        gray = ImageOps.grayscale(sprite).convert("RGB")
        blend = Image.blend(gray, sprite.convert("RGB"), CONFIG["locked_saturation"])
        blend = blend.point(lambda v: round(v * (1 - CONFIG["locked_darken"])))
        blend.putalpha(sprite.getchannel("A"))
        sprite = blend
    return sprite, (x, y)


def foreground_from_capture(screenshot, original):
    """Reuse the C0 Godot label colors and keep visible parts of the dock."""
    foreground = Image.new("RGBA", FRAME)
    ink = (59, 36, 20)
    for bounds in LABELS:
        snippet = screenshot.crop(bounds)
        rgb = list(snippet.convert("RGB").getdata())
        core = Image.new("L", snippet.size)
        core.putdata([255 if sum(abs(v - i) for v, i in zip(pixel, ink)) < 11 else 0
                      for pixel in rgb])
        support = core.filter(ImageFilter.MaxFilter(7))
        closed = support.filter(ImageFilter.MinFilter(5))
        mask = [min(255, max(0, 315 - 4 * sum(abs(v - i) for v, i in zip(pixel, ink))))
                if near else 0 for pixel, near in zip(rgb, support.getdata())]
        for n, (pixel, near, matched) in enumerate(zip(rgb, support.getdata(), mask)):
            r, g, b = pixel
            if near and ((r > 220 and g > 207 and b > 171) or
                         (r > 225 and g > 175 and 52 < b < 160)):
                mask[n] = 255
            elif near and matched < 255 and r >= g >= b and r < 118:
                mask[n] = max(matched, 128)
        alpha = Image.new("L", snippet.size)
        alpha.putdata([max(value, interior) for value, interior in zip(mask, closed.getdata())])
        snippet.putalpha(alpha)
        foreground.alpha_composite(snippet, bounds[:2])

    bounds = (497, 463, 622, 487)
    dock = screenshot.crop(bounds)
    background = original.crop(bounds)
    alpha = Image.new("L", dock.size)
    alpha.putdata([max(0, min(255, (sum(abs(a - b) for a, b in zip(src, ref)) - 21) * 13))
                   for src, ref in zip(dock.convert("RGB").getdata(), background.convert("RGB").getdata())])
    dock.putalpha(alpha)
    foreground.alpha_composite(dock, bounds[:2])
    # The C0 snapshot has an open tooltip crossing the right edge of PATCH.
    # Preserve the complete pill instead of leaving the right half in the base.
    bounds = (558, 305, 650, 331)
    hint = screenshot.crop(bounds)
    mask = Image.new("L", hint.size)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, hint.width-1, hint.height-1), 9, fill=255)
    hint.putalpha(mask)
    foreground.alpha_composite(hint, bounds[:2])
    return foreground


def composites(screenshot, terrain):
    left, top, right, bottom = PATCH
    size = (right-left, bottom-top)
    original = load(ART / "lobby_map.webp").resize(FRAME, RESAMPLE)
    ground = terrain.resize((size[0]*3, size[1]*3), RESAMPLE)
    for entry in CONFIG["buildings"]:
        sprite, (x, y) = building(entry)
        if x < right and y < bottom and x*3+sprite.width > left*3 and y*3+sprite.height > top*3:
            ground.alpha_composite(sprite, ((x-left)*3, (y-top)*3))
    ground = ground.resize(size, RESAMPLE)
    # Feather the crop boundary into the current sky and backdrop.
    alpha = Image.new("L", size)
    alpha.putdata([round(255 * min(1, x / 11, (size[0]-1-x) / 11, y / 11, (size[1]-1-y) / 11))
                   for y in range(size[1]) for x in range(size[0])])
    ground.putalpha(alpha)
    for with_labels, stem in [(False, "ghep-nen-V25-khong-nhan"), (True, "ghep-nen-V25")]:
        frame = screenshot.copy()
        frame.alpha_composite(ground, PATCH[:2])
        if with_labels:
            overlay = foreground_from_capture(screenshot, original)
            frame.alpha_composite(overlay.crop(PATCH), PATCH[:2])
        for width in (960, 640):
            frame.resize((width, width * 9 // 16), RESAMPLE).convert("RGB").save(OUT / f"{stem}-{width}.png")


def comparison(hud, old_terrain, terrain):
    sheet = Image.new("RGBA", (1920, 1080), "#182934")
    draw = ImageDraw.Draw(sheet)
    title(draw, (40, 29), "SD-02 · C0b · Sảnh V2.5", 54)
    title(draw, (41, 88), "Cổng A · công trình, khung và nền đảo", 28, "#BED4CC")
    ref = load(ROOT / "tham-chieu/sd-02/03-gunny-sanh-mobile.jpg")
    place(sheet, ref, (1750, 94), (244, 137))
    title(draw, (1633, 166), "tham chiếu phong cách", 20, "#BED4CC")
    for value, x in zip(("Sân Đấu", "Xưởng Rèn", "HUD", "Nền đảo"), (205, 484, 790, 1450)):
        title(draw, (x, 161), value, 30)
    rows = [
        ("Hiện tại", load(MAP/"arena.png"), load(MAP/"forge.png"), hud, old_terrain),
        ("V2", load(C0/"cong-trinh-sandau-V2.png"), load(C0/"cong-trinh-xuongren-V2.png"),
         load(C0/"hud-dai-V2.png"), old_terrain),
        ("V2.5", load(OUT/"cong-trinh-sandau-V25.png"), load(OUT/"cong-trinh-xuongren-V25.png"),
         load(OUT/"hud-dai-V25.png"), terrain),
    ]
    for row, (name, arena, forge, strip, land) in enumerate(rows):
        y = 204 + row * 280
        draw.rounded_rectangle((25, y, 1895, y+267), 16, fill="#243B48")
        title(draw, (44, y+113), name, 32)
        place(sheet, trim(arena), (287, y+130), (258, 233))
        place(sheet, trim(forge), (556, y+130), (244, 233))
        place(sheet, trim(strip), (1030, y+129), (654, 195))
        place(sheet, land, (1611, y+123), (380, 229))
        caption = ("Vùng cắt gốc" if row == 0 else
                   "V2 dùng nền hiện tại" if row == 1 else "Mẫu nền V2.5")
        title(draw, (1458, y+241), caption, 19, "#BED4CC")
    sheet.convert("RGB").save(OUT / "to-so-sanh-V25.png")


def character_check():
    sheet = Image.new("RGBA", (3160, 1140), "#203743")
    draw = ImageDraw.Draw(sheet)
    title(draw, (30, 24), "Kiểm nhân vật phi công", 54)
    title(draw, (32, 83), "Cùng lượng phóng 6× cho sprite và Sân Đấu · sprite 21 → 126 px", 32, "#BED4CC")
    pose = load(ART / "equipment/outfit_male_pilot_battle.png").crop((0, 0, 360, 724))
    head = trim(pose.crop((63, 92, 340, 340)))
    pose = trim(pose)
    avatar = trim(load(OUT / "hud-dai-V25.png").crop((0, 0, 240, 384)))
    draw.rounded_rectangle((2810, 132, 3130, 1108), 16, fill="#182A33")
    title(draw, (2832, 159), "Avatar V2.5", 35)
    place(sheet, avatar, (2970, 335), (267, 267))
    place(sheet, head, (2970, 327), (174, 174))
    original = load(MAP/"arena.png")
    box = original.resize((204*6, 160*6), RESAMPLE).getchannel("A").getbbox()
    width, height = box[2]-box[0], box[3]-box[1]
    for x, (name, image) in zip((30, 1420), (
        ("V2.5", load(OUT/"cong-trinh-sandau-V25.png")), ("Hiện tại", original),
    )):
        draw.rounded_rectangle((x, 132, x+1370, 1108), 16, fill="#182A33")
        title(draw, (x+24, 154), name, 34)
        sheet.alpha_composite(trim(image).resize((width,height), RESAMPLE), (x+16, 1090-height))
        place(sheet, pose, (x+1303, 1027), (150, 126))
    sheet.convert("RGB").save(OUT / "kiem-nhan-vat.png")


def main():
    screenshot = load(CAPTURE)
    terrain = load(OUT / "nen-dao-V25.png")
    original = load(OUT / "bo-cuc.png").resize(terrain.size, RESAMPLE)
    original.convert("RGB").save(OUT / "nen-dao-hien-tai.png")
    hud = current_hud(screenshot)
    comparison(hud, original, terrain)
    composites(screenshot, terrain)
    character_check()


if __name__ == "__main__":
    main()
