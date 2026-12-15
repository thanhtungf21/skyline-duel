"""Build SD-02 concept review sheets from the four ImageGen sources and Godot plates."""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path(__file__).resolve().parent
REPO = OUT.parents[3]
DEST = OUT / "concept"
BASE = OUT / "base"
CONCEPTS = (
    ("quest", "Nhiệm vụ"),
    ("friends", "Bạn bè"),
    ("event", "Sự kiện"),
    ("ranking", "Xếp hạng"),
)
DOCK = ("person", "bag", "shop", "forge")
CAPTIONS = ("Nhân vật", "Túi", "Cửa hàng", "Xưởng")
MAGENTA = "#ff00ff"
INK = "#3b2414"
PAPER = "#f8f2e8"
MUTED = "#715845"


def caption(image, point, text, size=17, anchor="ma", fill=INK):
    font = ImageFont.truetype("DejaVuSans.ttf", size)
    ImageDraw.Draw(image).text(point, text, font=font, anchor=anchor, fill=fill)


def center_overlay(canvas, image, x, y):
    canvas.alpha_composite(image, (round(x - image.width / 2), round(y - image.height / 2)))


def normalize(name):
    source = "event-trai" if name == "event" else name
    photo = Image.open(OUT / "source" / f"{source}.png").convert("RGB")
    # The generated backdrop varies slightly around chroma magenta. Mask both the
    # border and interior holes using the distance from the sampled backdrop color.
    key = photo.getpixel((0, 0))

    def coverage(pixel):
        r, g, b = pixel
        if g < 65 and min(r - g, b - g) > 65 and abs(r - b) < 68:
            distance = max(abs(c - k) for c, k in zip(pixel, key))
            return round(255 * max(0, min(1, (distance - 38) / 93)))
        return 255

    alpha = Image.new("L", photo.size)
    alpha.putdata([coverage(pixel) for pixel in photo.getdata()])
    solid = alpha.point(lambda value: 255 if value >= 192 else 0)
    bbox = solid.getbbox()
    assert bbox, name
    # Trim the key-colored transition pixels. Preserve the original brown ink
    # and let premultiplied Lanczos filtering anti-alias the reduced preview.
    matte = solid.filter(ImageFilter.MinFilter(3))
    photo.putalpha(matte)
    art = photo.crop(bbox)
    art = art.resize(tuple(round(side * 860 / max(art.size)) for side in art.size),
                     Image.Resampling.LANCZOS)
    tile = Image.new("RGBA", (1024, 1024))
    center_overlay(tile, art, 512, 512)
    bounds = tile.getchannel("A").getbbox()
    assert all(value >= 82 for value in (bounds[0], bounds[1], 1024 - bounds[2], 1024 - bounds[3]))
    return tile


def grayscale(art):
    grey = art.convert("RGB").convert("L", (0.299 * 0.8, 0.587 * 0.8, 0.114 * 0.8, 0))
    return Image.merge("RGBA", (grey, grey, grey, art.getchannel("A")))


def resized(image, size):
    return image.resize((size, size), Image.Resampling.LANCZOS)


def icon(canvas, art, lock, x, y, size, locked):
    center_overlay(canvas, resized(grayscale(art) if locked else art, size), x, y)
    if locked:
        lock_size = round(size * (0.34 if size == 128 else 0.425))
        center_overlay(canvas, resized(lock, lock_size), x + size * 0.335, y - size * 0.335)


def save(image, filename):
    image.convert("RGB").save(DEST / filename, optimize=True)


def overview(art):
    sheet = Image.new("RGBA", (2080, 2160), PAPER)
    for i, (name, title) in enumerate(CONCEPTS):
        x = 12 + (i % 2) * 1032
        y = 44 + (i // 2) * 1072
        caption(sheet, (x + 512, y - 32), title, 24)
        tile = Image.new("RGBA", (1024, 1024), MAGENTA)
        tile.alpha_composite(art[name])
        sheet.paste(tile, (x, y))
    save(sheet, "01-bon-icon-1024.png")


def size_sheet(art, lock, background, label, filename):
    sheet = Image.new("RGBA", (1152, 614), PAPER)
    caption(sheet, (24, 18), f"SD-02 · Icon Sảnh ở cỡ thật · {label}", 23, "la")
    for i, (name, title) in enumerate(CONCEPTS):
        x = 30 + i * 276
        caption(sheet, (x + 138, 60), title, 19)
        for locked in (False, True):
            left = x + 136 * locked
            cx = left + 68
            caption(sheet, (cx, 91), "Xám khóa" if locked else "Màu", 15)
            sizes = (128, 46, 31, 39, 26) if i < 2 else (128, 40, 27)
            for edge, y, height in zip(sizes, (117, 285, 373, 449, 534), (146, 65, 52, 63, 50)):
                area = background.crop((0, 0, 134, height))
                sheet.alpha_composite(area, (left, y))
                icon(sheet, art[name], lock, cx, y + height // 2, edge, locked)
                caption(sheet, (cx, y + height + 3), f"{edge} px", 13, fill=MUTED)
    save(sheet, filename)


def bare_shadow(canvas, x, y, scale):
    layer = Image.new("RGBA", (38, 16))
    ImageDraw.Draw(layer).ellipse((5, 4, 33, 12), fill=(32, 23, 19, 90))
    layer = layer.filter(ImageFilter.GaussianBlur(2.3))
    layer = layer.resize((round(38 * scale), round(16 * scale)), Image.Resampling.LANCZOS)
    center_overlay(canvas, layer, x, y)


def dock_icons(screen, art, lock, scale, first_new_x, y):
    for name, x in (("quest", first_new_x), ("friends", first_new_x + 74)):
        center_overlay(screen, resized(grayscale(art[name]), round(46 * scale)), x * scale, y * scale)
        center_overlay(screen, resized(lock, round(19 * scale)), (x + 17) * scale, (y - 14) * scale)


def lobby_mockups(art, lock, width):
    scale = width / 960
    results = {}
    for variant in ("tran", "tron"):
        screen = Image.open(BASE / f"{variant}-{width}.png").convert("RGBA")
        assert screen.size == (width, round(540 * scale))
        dock_icons(screen, art, lock, scale, 831, 485)
        for name, y in (("event", 116), ("ranking", 184)):
            x = 918 * scale
            size = round(40 * scale)
            if variant == "tran":
                bare_shadow(screen, x, (y + 17) * scale, scale)
            center_overlay(screen, resized(grayscale(art[name]), size), x, y * scale)
            center_overlay(screen, resized(lock, round(18 * scale)),
                           x + 16 * scale, (y - 15) * scale)
        save(screen, f"03-{width}-{variant}.png")
        results[variant] = screen

    room = Image.open(BASE / f"phong-{width}.png").convert("RGBA")
    dock_icons(room, art, lock, scale, 359, 465)
    save(room, f"03-{width}-phong-cho.png")

    current = Image.open(BASE / f"hien-tai-{width}.png").convert("RGBA")
    dock_box = tuple(round(v * scale) for v in (490, 455, 960, 540))
    room_box = tuple(round(v * scale) for v in (18, 438, 482, 516))
    side_box = tuple(round(v * scale) for v in (862, 79, 960, 230))
    dock = results["tran"].crop(dock_box)
    room_dock = room.crop(room_box)
    strips = current.crop(side_box), results["tran"].crop(side_box), results["tron"].crop(side_box)
    side_height = strips[0].height
    sheet = Image.new("RGBA", (max(dock.width + 32, 432), side_height + dock.height + room_dock.height + 164), PAPER)
    caption(sheet, (16, 12), f"{width}×{current.height} · Cắt ở 100%", 21, "la")
    for i, (label, crop) in enumerate(zip(("Hiện tại", "A · Icon trần", "B · Huy hiệu tròn"), strips)):
        x = round(sheet.width * (i + 0.5) / 3)
        caption(sheet, (x, 56), label, 15)
        sheet.alpha_composite(crop, (x - crop.width // 2, 82))
    y = 94 + side_height
    caption(sheet, (16, y), "Dock sáu ô · Sảnh", 15, "la")
    sheet.alpha_composite(dock, (16, y + 24))
    y += dock.height + 34
    caption(sheet, (16, y), "Dock sáu ô · Phòng chờ", 15, "la")
    sheet.alpha_composite(room_dock, (16, y + 24))
    save(sheet, f"04-doi-chieu-{width}.png")


def comparison(art, current, lock):
    sheet = Image.new("RGBA", (1040, 162), PAPER)
    for group, heading in enumerate(("Hình tạm hiện tại", "Minh họa khóa", "Dock hiện tại · màu")):
        x = 16 + group * 338
        caption(sheet, (x, 12), heading, 18, "la")
        ImageDraw.Draw(sheet).rounded_rectangle((x, 42, x + 324, 145), radius=8, fill="#e9ddca")
        for i, (name, title) in enumerate(CONCEPTS):
            cx = x + 42 + i * 80
            if group == 0:
                old_x, old_y = ((831, 485), (905, 485), (918, 116), (918, 184))[i]
                crop = current.crop((old_x - 25, old_y - 25, old_x + 29, old_y + 22))
                center_overlay(sheet, crop, cx, 81)
            elif group == 1:
                icon(sheet, art[name], lock, cx, 81, (46 if i < 2 else 40), True)
            else:
                dock_art = Image.open(REPO / "art" / "ui" / "dock" / f"dock_{DOCK[i]}.png").convert("RGBA")
                center_overlay(sheet, resized(dock_art, 46), cx, 81)
                title = CAPTIONS[i]
            caption(sheet, (cx, 118), title, 14)
    save(sheet, "05-icon-cu-moi-dock.png")


def main():
    DEST.mkdir(exist_ok=True)
    art = {name: normalize(name) for name, _ in CONCEPTS}
    hud = Image.open(BASE / "hud.png").convert("RGBA")
    lock = grayscale(hud.crop((12, 4, 68, 60)))
    scene = Image.open(BASE / "hien-tai-960.png").convert("RGBA")
    overview(art)
    size_sheet(art, lock, Image.new("RGBA", (134, 146), "white"), "Nền trắng", "02-co-that-nen-trang.png")
    size_sheet(art, lock, scene.crop((135, 166, 269, 312)), "Nền đảo", "02-co-that-nen-dao.png")
    for width in (960, 640):
        lobby_mockups(art, lock, width)
    comparison(art, scene, lock)


if __name__ == "__main__":
    main()
