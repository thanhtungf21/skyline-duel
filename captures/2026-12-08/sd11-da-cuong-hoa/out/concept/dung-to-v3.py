from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
REFS = HERE.parent.parent / "ref"
FONTS = Path("/usr/share/fonts/truetype/dejavu")
INK, MUTED = "#203935", "#47635d"
PAPER, HUD = "#faf4e6", "#183c37"
CENTERS = (330, 542, 754, 966, 1178)


def text(at, label, size=18, *, bold=False, color=INK, anchor="lm"):
    font = ImageFont.truetype(str(FONTS / ("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf")), size)
    draw.text(at, label, font=font, fill=color, anchor=anchor)


def row_cells(path, frames):
    strip = Image.open(path).convert("RGBA")
    cells = []
    for index in range(frames):
        left = round(strip.width * index / frames)
        right = round(strip.width * (index + 1) / frames)
        frame = strip.crop((left, 0, right, strip.height))
        box = frame.getchannel("A").point(lambda alpha: 255 if alpha >= 32 else 0).getbbox()
        assert box and box[0] > 0 and box[2] < frame.width, (index, box)
        cells.append(frame.crop(box))
    return cells


def put(image, center, size, resample=Image.Resampling.LANCZOS):
    factor = size / max(image.size)
    image = image.resize((round(image.width * factor), round(image.height * factor)), resample)
    board.alpha_composite(image, (center[0] - image.width // 2, center[1] - image.height // 2))


board = Image.new("RGBA", (1304, 817), "#fffdf8")
draw = ImageDraw.Draw(board)
previous_concept = row_cells(HERE / "nguyen-ban-imagegen-v2.png", 5)
revised_gems = row_cells(HERE / "nguyen-ban-imagegen-v3-c4-c5.png", 2)
stones = previous_concept[:3] + revised_gems
old_stones = row_cells(HERE / "doi-chieu-s-stone.png", 5)

text((32, 44), "Bộ đá cường hóa", 32, bold=True)
text((1272, 44), "SD-11 · Cổng A · Lượt 3", 19, bold=True, color=MUTED, anchor="rm")
draw.line((32, 76, 1272, 76), fill="#ded8c9")

for x, name in zip(CENTERS, ("Trắng bạc", "Xanh dương", "Đỏ hồng", "Vàng hổ phách", "Cầu vồng")):
    tier = CENTERS.index(x) + 1
    text((x, 110), f"C{tier} · {name}", 17, bold=True, anchor="mm")

rows = (
    (232, "192 px", "Chi tiết", None),
    (374, "56 px", "", None),
    (429, "32 px", "", None),
    (482, "19 px", "Nền HUD", HUD),
    (536, "19 px", "Nền Túi", PAPER),
)
for y, label, subtitle, color in rows:
    if color:
        draw.rounded_rectangle((24, y - 23, 1280, y + 23), radius=7, fill=color)
    elif y != 232:
        draw.line((32, y - 30, 1272, y - 30), fill="#ebe4d6")
    foreground = "#eff8ed" if color == HUD else INK
    text((40, y - 8 if subtitle else y), label, 17, bold=True, color=foreground)
    if subtitle:
        text((40, y + 11), subtitle, 13, color=foreground)
    for x, stone in zip(CENTERS, stones):
        put(stone, (x, y), int(label.split()[0]))

draw.line((32, 577, 1272, 577), fill="#ded8c9")
text((40, 615), "C4–C5 lượt 2", 16, bold=True)
text((40, 635), "56 px", 13, color=MUTED)
for x, stone in zip(CENTERS[3:], previous_concept[3:]):
    put(stone, (x, 625), 56)
draw.line((32, 660, 1272, 660), fill="#ebe4d6")
text((40, 696), "Skyline hiện tại", 16, bold=True)
text((40, 716), "Godot · S.stone", 13, color=MUTED)
text((40, 762), "gunny-online", 16, bold=True)
text((40, 782), "Icon tham chiếu", 13, color=MUTED)
for index, x in enumerate(CENTERS):
    put(old_stones[index], (x, 704), 46)
    original = Image.open(REFS / f"craft-material-{index}.png").convert("RGBA")
    put(original, (x, 769), 46, Image.Resampling.NEAREST)

board.convert("RGB").save(HERE / "cong-a-bo-da-cuong-hoa-v3.png", optimize=True)
