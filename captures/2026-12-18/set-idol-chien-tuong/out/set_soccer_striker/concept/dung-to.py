"""Tách nền hai phác ImageGen và xuất các tờ Cổng A của Set Cầu Thủ."""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

OUT = Path(__file__).resolve().parent
CAPTURES = OUT.parents[4]
DEFAULT = CAPTURES / "2026-12-17/chibi-v2/out/nv0e-v3/ghep-lai-nam.png"
IDOL = OUT.parents[1] / "set_stage_idol/concept/ghep-nu.png"
SIZE = (1200, 1800)
GROUND = 1560
SCALE = 1.175
INK = "#162a41"
MUTED = "#4d6276"
PANEL = "#e6edf3"
WHITE = "#f7f9fc"
ACCENT = "#165b9a"
FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")


def font(size, bold=False):
    filename = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(str(FONT_DIR / filename), size)


def alpha_mask(sprite):
    return sprite.getchannel("A").point(lambda value: 255 if value >= 128 else 0)


def key(path):
    original = Image.open(path).convert("RGB")
    sprite = Image.new("RGBA", original.size)
    pixels = []
    for red, green, blue in original.getdata():
        excess = green - max(red, blue)
        if excess <= 4:
            pixels.append((red, green, blue, 255))
            continue
        if excess >= 230:
            pixels.append((0, 0, 0, 0))
            continue
        alpha = 1 - excess / 235
        # Remove the backing color from partially covered edge pixels.
        pixels.append((min(255, round(red / alpha)), max(red, blue),
                       min(255, round(blue / alpha)), round(alpha * 255)))
    sprite.putdata(pixels)
    # Keep antialiasing close to the silhouette and discard faint backing noise.
    alpha = ImageChops.multiply(sprite.getchannel("A"),
                                alpha_mask(sprite).filter(ImageFilter.MaxFilter(5)))
    sprite.putalpha(alpha)
    return sprite


def place(path, head, trim_outline=0):
    sprite = key(path)
    scaled = sprite.resize(tuple(round(value * SCALE) for value in sprite.size),
                           Image.Resampling.LANCZOS)
    if trim_outline:
        alpha = scaled.getchannel("A").filter(ImageFilter.MinFilter(2 * trim_outline + 1))
        scaled.putalpha(alpha)
    # Lanczos can leave a few colored ringing pixels just off the silhouette.
    alpha = ImageChops.multiply(scaled.getchannel("A"),
                                alpha_mask(scaled).filter(ImageFilter.MaxFilter(5)))
    red, green, blue, _ = scaled.split()
    green = ImageChops.darker(green, ImageChops.lighter(red, blue))
    scaled = Image.merge("RGBA", (red, green, blue, alpha))
    x0, _, x1, y1 = alpha_mask(scaled).getbbox()
    dx, dy = (SIZE[0] - x0 - x1) // 2, GROUND + 1 - y1
    canvas = Image.new("RGBA", SIZE)
    canvas.paste(scaled, (dx, dy))
    left, top, right, bottom = alpha_mask(canvas).getbbox()
    assert 20 <= left and right - 1 <= 1180 and 20 <= top and bottom - 1 == GROUND
    # Approximate anatomical crown and jaw under the hair and headband.
    head_box = tuple(round(value * SCALE) + (dx if i % 2 == 0 else dy)
                     for i, value in enumerate(head))
    return canvas, head_box


def normalize_reference(path):
    source = Image.open(path).convert("RGBA")
    assert source.size == SIZE
    layer = Image.new("RGBA", SIZE)
    layer.paste(source, (0, GROUND + 1 - alpha_mask(source).getbbox()[3]))
    return layer


def heading(draw, title, detail):
    draw.text((42, 33), title, font=font(36, True), fill=INK)
    draw.text((44, 83), detail, font=font(17), fill=MUTED)


def lineup(file, title, detail, entries):
    col, margin, gap = 408, 40, 20
    board = Image.new("RGB", (2 * margin + col * len(entries) + gap * (len(entries) - 1), 816), WHITE)
    draw = ImageDraw.Draw(board)
    heading(draw, title, detail)
    for index, (name, note, sprite) in enumerate(entries):
        x = margin + index * (col + gap)
        draw.rounded_rectangle((x, 120, x + col, 724), radius=18, fill=PANEL)
        draw.line((x + 22, 120 + round((GROUND + 0.5) * 0.33),
                   x + col - 22, 120 + round((GROUND + 0.5) * 0.33)), fill="#9eb2c4", width=1)
        preview = sprite.resize((396, 594), Image.Resampling.LANCZOS)
        board.paste(preview, (x + 6, 120), preview)
        draw.text((x + col // 2, 745), name, anchor="mt", font=font(22, True), fill=INK)
        draw.text((x + col // 2, 775), note, anchor="mt", font=font(15), fill=MUTED)
    board.save(OUT / file)


def boundary_sheet(sprite, standard, head, standard_head):
    board = Image.new("RGB", (1280, 1080), WHITE)
    draw = ImageDraw.Draw(board)
    heading(draw, "Biên alpha và cỡ đầu", "Mặt nạ alpha ≥ 128 · tọa độ theo canvas 1200 × 1800")
    entries = ((28, sprite, head, "Cầu Thủ · Chạm bóng"),
               (654, standard, standard_head, "Bộ nam mặc định · NV0e V3"))
    for x, layer, box, name in entries:
        y = 130
        draw.rectangle((x, y, x + 599, y + 899), fill=PANEL)
        half_mask = alpha_mask(layer).resize((600, 900), Image.Resampling.NEAREST)
        board.paste("#283c51", (x, y, x + 600, y + 900), half_mask)
        draw.rectangle((x + 10, y + 10, x + 590, y + 790), outline=ACCENT, width=2)
        draw.line((x + 10, y + 780, x + 590, y + 780), fill="#b54d17", width=2)
        draw.text((x + 15, y + 24), "x20–1180 · y20–1580", font=font(14), fill=ACCENT)
        draw.text((x + 15, y + 748), "y1560", font=font(14, True), fill="#97370b")
        l, t, r, b = box
        draw.rectangle((x + l / 2, y + t / 2, x + r / 2, y + b / 2),
                       outline="#30c8dc", width=3)
        draw.text((x + 18, y + 833), name, font=font(22, True), fill=INK)
        draw.text((x + 18, y + 868), f"Sọ tới cằm: {r - l} × {b - t} px", font=font(16), fill=MUTED)
    board.save(OUT / "bien.png")


def thumbnail_sheet(entries):
    board = Image.new("RGB", (960, 530), WHITE)
    draw = ImageDraw.Draw(board)
    heading(draw, "Độ đọc khi thu nhỏ", "Nearest · mỗi avatar hiển thị đúng số pixel sau thu")
    for y, divisor, viewport in ((130, 12, "960 × 540"), (324, 18, "640 × 360")):
        w, h = (round(value / divisor) for value in SIZE)
        draw.text((44, y + 48), viewport, font=font(19, True), fill=INK)
        draw.text((44, y + 78), f"Tỉ lệ 1/{divisor}", font=font(15), fill=MUTED)
        for index, (label, sprite) in enumerate(entries):
            cx = 300 + 178 * index
            draw.rounded_rectangle((cx - 73, y, cx + 73, y + 150), radius=10, fill=PANEL)
            preview = sprite.resize((w, h), Image.Resampling.NEAREST)
            target = (cx - w // 2, y + 132 - round(1560 * h / 1800))
            board.paste(preview, target, preview)
            draw.text((cx, y + 158), label, anchor="mt", font=font(16), fill=INK)
    board.save(OUT / "thu-nho.png")


def main():
    contact, head = place(OUT / "phac-imagegen.png", (259, 210, 620, 634),
                          trim_outline=1)
    windup, windup_head = place(OUT / "phac-imagegen-lay-da.png", (391, 245, 761, 669),
                               trim_outline=2)
    default = normalize_reference(DEFAULT)
    idol = normalize_reference(IDOL)
    contact.save(OUT / "set.png")
    lineup("dang.png", "Set Cầu Thủ", "Cổng A · Hai thời điểm của cú sút",
           (("1 · Chạm bóng", "Chân sút duỗi, mũi giày chạm bóng", contact),
            ("2 · Lấy đà", "Chân sút gập cao sau thân", windup)))
    lineup("so-voi-bo-mac-dinh.png", "Cùng tỉ lệ avatar", "Cùng đường đế y1560 · Không cân theo đỉnh tóc",
           (("Cầu Thủ", "1 · Chạm bóng", contact),
            ("Nam mặc định", "NV0e V3", default),
            ("Idol Sân Khấu", "Cầm micro · Đã duyệt", idol)))
    boundary_sheet(contact, default, head, (392, 201, 808, 701))
    thumbnail_sheet((("1 · Chạm bóng", contact), ("2 · Lấy đà", windup),
                     ("Nam mặc định", default), ("Idol Sân Khấu", idol)))
    for name, layer, box in (("Chạm bóng", contact, head), ("Lấy đà", windup, windup_head)):
        print(name, "bounds", alpha_mask(layer).getbbox(), "head", box,
              "size", (box[2] - box[0], box[3] - box[1]))


if __name__ == "__main__":
    main()
