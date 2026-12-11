"""Generate the SD-02 gate A boards from ImageGen sources and existing Godot captures."""
from math import atan2, ceil, floor, hypot, pi
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent
CONCEPT = OUT / "concept" / "luot-2"
CAPTURES = OUT.parent.parent / "sanh-chinh-nho"
FONT = Path("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf")
MAGENTA = (255, 0, 255)
INK = (59, 36, 20)
CREAM = (255, 244, 219)
FRAME = 1024
MARGIN = ceil(FRAME * 0.08)
TILE = 46
ICONS = (
    ("person", "Nhân vật", (79, 143, 216), 683),
    ("bag", "Túi", (224, 145, 58), 757),
    ("shop", "Cửa hàng", (217, 87, 74), 831),
    ("forge", "Xưởng", (63, 163, 154), 905),
)

# Measured glyph bounds in the supplied renders. Coordinates are relative to
# the glyph center on x, absolute on y. Split rows near the rounded corners.
GLYPH_REGIONS = {
    960: (
        ((-14, 470, 14, 485), (-14, 485, 14, 499)),
        ((-9, 470, 9, 479), (-16, 479, 16, 499), (-15, 478, 16, 479)),
        ((-16, 470, 16, 499),),
        ((-6, 467, 10, 477), (-18, 477, 16, 499)),
    ),
    640: (
        ((-10, 313, 11, 333),),
        ((-10, 313, 9, 319), (-11, 319, 11, 333)),
        ((-11, 314, 11, 333),),
        ((-6, 312, 8, 318), (-12, 318, 12, 332)),
    ),
}


def caption(board, position, label, size=15, centered=False):
    ImageDraw.Draw(board).text(
        position, label, font=ImageFont.truetype(str(FONT), size),
        fill=INK, anchor="mt" if centered else "lt",
    )


def concept_layer(name):
    source_name = f"{name}-luot-2" if name in ("shop", "forge") else name
    with Image.open(OUT / "source" / f"{source_name}.png") as raw:
        source = raw.convert("RGB")
    layer = Image.new("RGBA", source.size)
    pixels = []
    for red, green, blue in source.getdata():
        magenta = min(red, blue) - green
        coverage = min(255, max(0, round((187 - magenta) * 255 / 142)))
        pixels.append((red, green, blue, 255) if coverage == 255 else (*INK, coverage))
    layer.putdata(pixels)
    bounds = layer.getbbox()
    assert bounds is not None
    subject = layer.crop(bounds)
    span = FRAME - 2 * MARGIN
    factor = span / max(subject.size)
    subject = subject.resize(tuple(round(side * factor) for side in subject.size),
                             Image.Resampling.LANCZOS)
    square = Image.new("RGBA", (FRAME, FRAME))
    square.paste(subject, ((FRAME - subject.width) // 2, (FRAME - subject.height) // 2))
    return square


def paste_icon(board, layer, x, y, size):
    reduced = layer.resize((size, size), Image.Resampling.LANCZOS)
    board.paste(reduced, (x, y), reduced)


def paste_disc(board, cx, cy, tile_width):
    radius = 0.86 * tile_width / 2
    left, top = floor(cx - radius), floor(cy - radius)
    width, height = ceil(cx + radius) - left, ceil(cy + radius) - top
    supersample = 8
    mask = Image.new("L", (width * supersample, height * supersample))
    bounds = (
        (cx - radius - left) * supersample, (cy - radius - top) * supersample,
        (cx + radius - left) * supersample - 1, (cy + radius - top) * supersample - 1,
    )
    ImageDraw.Draw(mask).ellipse(bounds, fill=round(255 * 0.85))
    mask = mask.resize((width, height), Image.Resampling.BOX)
    spot = (left, top, left + width, top + height)
    board.paste(CREAM, spot, mask)


def icon_sheet(layers):
    sheet = Image.new("RGB", (2048, 2048), MAGENTA)
    for index, layer in enumerate(layers):
        paste_icon(sheet, layer, index % 2 * 1024, index // 2 * 1024, 1024)
    sheet.save(CONCEPT / "01-bon-icon-1024.png")


def size_sheet(layers):
    board = Image.new("RGB", (1120, 760), "#faf5eb")
    for index, ((_, label, color, _), layer) in enumerate(zip(ICONS, layers)):
        x0, y0 = index % 2 * 560, index // 2 * 380
        caption(board, (x0 + 301, y0 + 12), label, 19, centered=True)
        columns = ((135, "Ô màu", color), (301, "Ô có đĩa kem", color),
                   (467, "Nền trắng", "#ffffff"))
        for center, heading, _ in columns:
            caption(board, (x0 + center, y0 + 42), heading, centered=True)
        for size, row_center in ((128, 151), (36, 272), (24, 337)):
            scale = size / 36
            swatch = round(TILE * scale)
            cy = y0 + row_center
            caption(board, (x0 + 5, cy - 7), f"{size} px", size=13)
            for column, (center, _, fill) in enumerate(columns):
                cx = x0 + center
                left, top = cx - swatch // 2, cy - swatch // 2
                board.paste(fill, (left, top, left + swatch, top + swatch))
                if column == 1:
                    paste_disc(board, cx, cy, TILE * scale)
                paste_icon(board, layer, cx - size // 2, cy - size // 2 - round(3 * scale), size)
    board.save(CONCEPT / "02-kich-thuoc-that.png")


def clean_pixel(color, x, y, center_x, scale):
    """Reconstruct the tile highlight only where the old glyph occludes it."""
    count = 0
    for sy in (0.125, 0.375, 0.625, 0.875):
        for sx in (0.125, 0.375, 0.625, 0.875):
            dx = (x + sx - center_x * scale) / scale
            dy = (y + sy - 487 * scale) / scale
            angle = atan2(dy, dx) % (2 * pi)
            if 15.7 <= hypot(dx, dy) <= 18.3 and 1.1 * pi <= angle <= 1.6 * pi:
                count += 1
    return tuple(round(channel + (255 - channel) * 0.45 * count / 16) for channel in color)


def dock_variants(original, layers, width):
    clean = original.copy()
    scale = width / 960
    size = round(36 * scale)
    for (_, _, color, center_x), regions in zip(ICONS, GLYPH_REGIONS[width]):
        x = round(center_x * scale)
        for left, top, right, bottom in regions:
            for iy in range(top, bottom):
                for ix in range(x + left, x + right):
                    clean.putpixel((ix, iy), clean_pixel(color, ix, iy, center_x, scale))
    with_disc = clean.copy()
    for (_, _, _, center_x), layer in zip(ICONS, layers):
        cx = center_x * scale
        paste_disc(with_disc, cx, 487 * scale, TILE * scale)
        left, top = round(cx) - size // 2, round(484 * scale) - size // 2
        for variant in (clean, with_disc):
            paste_icon(variant, layer, left, top, size)
    return (("Godot hiện tại", original), ("Concept không đĩa", clean),
            ("Concept có đĩa kem", with_disc))


def dock_sheet(width, layers):
    path = CAPTURES / f"sanh-hien-tai-{width}.png"
    with Image.open(path) as screenshot:
        original = screenshot.convert("RGB")
    variants = dock_variants(original, layers, width)
    scale = width / 960
    bounds = tuple(round(value * scale) for value in (646, 459, 956, 534))
    crop_width, crop_height = bounds[2] - bounds[0], bounds[3] - bounds[1]
    board = Image.new("RGB", (crop_width * 3 + 80, crop_height + 64), "#faf5eb")
    for index, (label, screen) in enumerate(variants):
        x = 20 + index * (crop_width + 20)
        caption(board, (x, 15), label, 16)
        board.paste(screen.crop(bounds), (x, 41))
    board.save(CONCEPT / f"03-ghep-dock-{width}.png")
    return variants


def comparison_sheet(variants):
    board = Image.new("RGB", (970, 168), "#faf5eb")
    for group, (label, screen) in enumerate((variants[0], variants[2])):
        left = 20 + group * 485
        caption(board, (left, 14), label, 17)
        for index, (_, name, _, x) in enumerate(ICONS):
            crop = screen.crop((x - 23, 464, x + 23, 510))
            spot = left + index * 112
            board.paste(crop.resize((92, 92), Image.Resampling.NEAREST), (spot, 40))
            caption(board, (spot + 46, 140), name, centered=True)
    board.save(CONCEPT / "04-glyph-cu-va-icon-moi.png")


if __name__ == "__main__":
    CONCEPT.mkdir(parents=True, exist_ok=True)
    layers = [concept_layer(name) for name, *_ in ICONS]
    icon_sheet(layers)
    size_sheet(layers)
    variants = dock_sheet(960, layers)
    dock_sheet(640, layers)
    comparison_sheet(variants)
