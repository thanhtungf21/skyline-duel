"""Key the green background and lay out the approval images at shared atlas coordinates."""
from pathlib import Path
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
SIZE = (2172, 724)
COLUMNS = (0, 357, 920, 1558, 2172)
POSES = ("Quỳ / ngồi", "Bò", "Bò thấp", "Nằm bắn")
BG = (24, 35, 49, 255)
TILE = (39, 54, 67, 255)
TEXT = "#f0f4f6"
ACCENT = "#ffcc85"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"

# Contact areas on the pilot source. Both rows show exactly the same atlas rectangle.
CONTACTS = (
    (93, 322, 323, 533),
    (580, 416, 885, 584),
    (1189, 422, 1527, 585),
    (1826, 440, 2111, 580),
)


def key(source):
    raw = Image.open(source).convert("RGB")
    if raw.size != SIZE:
        raise ValueError(f"Expected atlas size {SIZE}, got {raw.size}")
    pixels = bytearray()
    for red, green, blue in raw.getdata():
        strongest = max(red, blue)
        excess = green - strongest
        if excess >= 178:
            pixels.extend((0, 0, 0, 0))
        elif green > 2 * strongest + 8 and excess > 20:
            alpha = 1.0 - excess / 249.0
            pixels.extend((
                min(255, round(red / alpha)),
                min(255, round(strongest / alpha)),
                min(255, round(blue / alpha)),
                round(alpha * 255),
            ))
        else:
            pixels.extend((red, green, blue, 255))
    return Image.frombytes("RGBA", SIZE, bytes(pixels))


def title(draw, xy, label, size=24, color=TEXT):
    draw.text(xy, label, font=ImageFont.truetype(FONT, size), fill=color, anchor="lt")


def overview(pilot, proposal):
    sheet = Image.new("RGBA", (1632, 940), BG)
    draw = ImageDraw.Draw(sheet)
    title(draw, (28, 20), "Áo Tù trưởng Cuồng Nộ", 30)
    positions = (84, 516)
    visible = (6, 95, 2156, 603)
    for top, label, image in zip(positions, ("Phi công", "Tù trưởng"), (pilot, proposal)):
        title(draw, (28, top), label, color=ACCENT)
        width = 1576
        sprite = image.crop(visible).resize((width, 373), Image.Resampling.LANCZOS)
        draw.rectangle((28, top + 36, 28 + width, top + 413), fill=TILE)
        for boundary in COLUMNS[1:-1]:
            x = 28 + round((boundary - visible[0]) * width / (visible[2] - visible[0]))
            draw.line((x, top + 36, x, top + 412), fill="#577184")
        sheet.alpha_composite(sprite, (28, top + 36))
    sheet.convert("RGB").save(OUT / "so-sanh-bon-tu-the.png")


def contacts(pilot, proposal):
    sheet = Image.new("RGBA", (1584, 655), BG)
    draw = ImageDraw.Draw(sheet)
    title(draw, (24, 20), "Cổ, vai và khớp tay", 30)
    for index, (pose, crop) in enumerate(zip(POSES, CONTACTS)):
        left = 24 + index * 392
        title(draw, (left, 68), pose, color=ACCENT)
        for top, name, image in ((113, "Phi công", pilot), (383, "Tù trưởng", proposal)):
            title(draw, (left, top), name, 18)
            part = image.crop(crop).resize(
                (round((crop[2] - crop[0]) * 1.08), round((crop[3] - crop[1]) * 1.08)),
                Image.Resampling.LANCZOS,
            )
            draw.rectangle((left, top + 27, left + 359, top + 257), fill=TILE)
            sheet.alpha_composite(part, (left + (360 - part.width) // 2,
                                          top + 27 + (230 - part.height) // 2))
    sheet.convert("RGB").save(OUT / "chi-tiet-co-vai-tay.png")


def overlay(pilot, proposal):
    sheet = Image.new("RGBA", SIZE, BG)
    for image, tint in ((pilot, "#5ac9ff"), (proposal, "#ffb05e")):
        color = Image.new("RGBA", SIZE, tint)
        mask = image.getchannel("A").point(lambda alpha: round(alpha * 0.53))
        color.putalpha(mask)
        sheet = Image.alpha_composite(sheet, color)
    draw = ImageDraw.Draw(sheet)
    draw.line((0, 579, SIZE[0], 579), fill="#d3d4ce", width=1)
    title(draw, (30, 20), "Chồng atlas 1:1", 30)
    title(draw, (30, 63), "Phi công", color="#5ac9ff")
    title(draw, (170, 63), "Tù trưởng", color="#ffb05e")
    for x, name in zip((65, 387, 956, 1596), POSES):
        title(draw, (x, 606), name)
    sheet.convert("RGB").save(OUT / "chong-atlas.png")


def main():
    pilot = Image.open(ROOT / "art/equipment/outfit_male_pilot_battle.png").convert("RGBA")
    proposal = key(Path(sys.argv[1]))
    alpha = proposal.getchannel("A")
    for left, right in zip(COLUMNS, COLUMNS[1:]):
        bounds = alpha.crop((left, 0, right, SIZE[1])).getbbox()
        if not bounds or bounds[0] == 0 or bounds[2] == right - left:
            raise ValueError(f"Sprite crosses its column at x={left}–{right}: {bounds}")
        print((left + bounds[0], bounds[1], left + bounds[2], bounds[3]))
    proposal.save(OUT / "shirt-chieftain-battle.png")
    overview(pilot, proposal)
    contacts(pilot, proposal)
    overlay(pilot, proposal)


if __name__ == "__main__":
    main()
