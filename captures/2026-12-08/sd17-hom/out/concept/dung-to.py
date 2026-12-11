from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
DAY = HERE.parents[2]
FONTS = Path("/usr/share/fonts/truetype/dejavu")
INK = "#342419"
MUTED = "#745944"
LINE = "#e4d7c3"
PAGE = "#fffcf5"
CREAM = "#f6e9cb"
PAPER_EDGE = "#b98d55"
WOOD = "#4a2a14"
STAGE = "#381e0b"

board = Image.new("RGBA", (1456, 958), PAGE)
draw = ImageDraw.Draw(board)
directions = (
    ("A", "Rương khí cầu", (274, 474)),
    ("B", "Hộp quà nơ", (684, 884)),
    ("C", "Hòm hải tặc trời", (1094, 1294)),
)


@lru_cache
def font(size, bold):
    file = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(str(FONTS / file), size)


def label(x, y, value, size=15, *, bold=False, color=INK, anchor="lm"):
    draw.text((x, y), value, fill=color, font=font(size, bold), anchor=anchor)


def trim(source):
    box = source.getchannel("A").point(lambda alpha: 255 if alpha >= 32 else 0).getbbox()
    assert box, "Empty artwork"
    return source.crop(box)


def load_pair(letter):
    strip = Image.open(HERE / f"nguyen-ban-{letter}.png").convert("RGBA")
    middle = strip.width // 2
    gutter = strip.getchannel("A").crop((middle - 24, 0, middle + 24, strip.height))
    assert gutter.getextrema()[1] < 32, f"Artwork crosses gutter {letter}"
    return tuple(trim(strip.crop((left, 0, right, strip.height)))
                 for left, right in ((0, middle), (middle, strip.width)))


def resized(source, scale):
    return source.resize(
        (max(1, round(source.width * scale)), max(1, round(source.height * scale))),
        Image.Resampling.LANCZOS,
    )


def artwork(source, x, top):
    board.alpha_composite(source, (x - source.width // 2, top))


def show_pair(pair, centers, mid_y, size):
    # Scale both states together so the body stays the same size as the lid rises.
    scale = size / max(max(source.size) for source in pair)
    close, opened = (resized(source, scale) for source in pair)
    baseline = mid_y + max(close.height, opened.height) // 2
    artwork(close, centers[0], baseline - close.height)
    artwork(opened, centers[1], baseline - opened.height)


def paper_or_wood(y, height, fill):
    draw.rounded_rectangle(
        (30, y, 1425, y + height - 1), radius=11, fill=fill,
        outline=PAPER_EDGE if fill == CREAM else WOOD,
    )


def comparison_row(captions):
    label(42, 824, "Đối chiếu", 17, bold=True)
    label(42, 869, "56 px", 14, bold=True)
    label(42, 921, "18 px", 14, bold=True)
    draw.line((178, 901, 1412, 901), fill=LINE)
    for (name, source), x in zip(captions, (374, 784, 1194)):
        label(x, 824, name, 16, bold=True, anchor="mm")
        for size, y in ((56, 869), (18, 921)):
            fitted = resized(source, size / max(source.size))
            artwork(fitted, x, y - fitted.height // 2)


def compare_sources():
    placeholder = Image.open(HERE / "tham-chieu-o-hoi.png").convert("RGBA")
    mask = Image.new("L", placeholder.size)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, 83, 73), radius=12, fill=255)
    placeholder.putalpha(mask)

    charm_path = DAY / "sd11-bua/out/concept/cong-a-bua-v2.png"
    charm = Image.open(charm_path).convert("RGBA").crop((186, 135, 351, 334))
    background = charm.getpixel((0, 0))[:3]
    alpha = Image.new("L", charm.size)
    alpha.putdata([
        min(255, 10 * max(0, max(abs(channel - bg) for channel, bg in zip(pixel, background)) - 3))
        for pixel in charm.getdata()
    ])
    charm.putalpha(alpha)

    live_stone_path = DAY / "sd11-da-cuong-hoa/out/concept/doi-chieu-s-stone.png"
    stones = Image.open(live_stone_path).convert("RGBA")
    live_c1 = stones.crop((0, 0, stones.width // 5, stones.height))
    return (
        ('Ô “?” hiện tại', trim(placeholder)),
        ("Bùa may 15%", trim(charm)),
        ("Đá cường hóa C1 · hiện tại", trim(live_c1)),
    )


label(31, 37, "Hòm may mắn", 35, bold=True)
label(1425, 37, "SD-17 · Cổng A", 18, bold=True, color=MUTED, anchor="rm")
draw.line((30, 64, 1425, 64), fill=LINE)

pairs = [load_pair(letter) for letter, _, _ in directions]
for (letter, name, centers), pair in zip(directions, pairs):
    middle = sum(centers) // 2
    label(middle, 91, f"{letter} · {name}", 21, bold=True, anchor="mm")
    for x, state in zip(centers, ("Đóng", "Mở")):
        label(x, 121, state, 15, color=MUTED, anchor="mm")
    show_pair(pair, centers, 233, 192)

label(42, 226, "192 px", 17, bold=True)
label(42, 248, "Chi tiết", 13, color=MUTED)

draw.rounded_rectangle((30, 341, 1425, 500), radius=11, fill=STAGE, outline=PAPER_EDGE)
label(42, 412, "130 px", 17, bold=True, color=CREAM)
label(42, 435, "Sân khấu", 13, color=CREAM)
for (_, _, centers), pair in zip(directions, pairs):
    for x in centers:
        for radius, fill in ((62, "#5a3112"), (44, "#7a4218")):
            y = 428
            draw.ellipse((x - radius, y - radius, x + radius - 1, y + radius - 1), fill=fill)
    show_pair(pair, centers, 420, 130)

size_rows = ((62, 56, "Thẻ lưới"), (46, 32, "Giỏ / kết quả"), (29, 18, "Dòng tỉ lệ"))
for top, fill, ground, color in (
    (511, CREAM, "Nền giấy", INK),
    (659, WOOD, "Nền gỗ", CREAM),
):
    paper_or_wood(top, sum(height for height, _, _ in size_rows) + 6, fill)
    y = top + 3
    for height, size, context in size_rows:
        mid_y = y + height // 2
        label(42, mid_y - (7 if size != 18 else 0), f"{size} px", 14, bold=True, color=color)
        if size != 18:
            label(42, mid_y + 10, f"{ground} · {context}", 11, color=color)
        else:
            label(98, mid_y, context, 11, color=color)
        for (_, _, centers), pair in zip(directions, pairs):
            show_pair(pair, centers, mid_y, size)
        y += height

comparison_row(compare_sources())
board.convert("RGB").save(HERE / "cong-a-hom.png", optimize=True)
