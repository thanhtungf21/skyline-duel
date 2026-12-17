"""Build the SD-02 C0 comparison and two play-size composites with Pillow."""

import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
LANCZOS = Image.Resampling.LANCZOS
FONT = ROOT / "art/fonts/Baloo2-Variable.ttf"
SOURCE = ROOT / "art/lobby_map"
CAPTURE = OUT / "sanh-hien-tai-960.png"
BUILDINGS = {"arena": "cong-trinh-sandau", "forge": "cong-trinh-xuongren"}
LEVELS = ("V1", "V2", "V3")
PALETTES = {
    "V1": ("#412A23", "#087F7B", "#C46E91", "#D68235", "#CA9B45", "#F1DEAA"),
    "V2": ("#3B254D", "#239E99", "#8953CC", "#E47B31", "#DFAA43", "#F7E5BC"),
    "V3": ("#362048", "#06C6BA", "#AB39D8", "#FC7A21", "#FFC04D", "#FFEAC2"),
}


def load(path):
    return Image.open(path).convert("RGBA")


def visible_box(im, threshold=20):
    return im.getchannel("A").point(lambda a: 255 if a >= threshold else 0).getbbox()


def label(draw, pos, value, size, fill="#F3E8D7", weight=600):
    face = ImageFont.truetype(str(FONT), size)
    face.set_variation_by_axes([weight])
    draw.text(pos, value, font=face, fill=fill, anchor="lt")


def fit(im, size):
    copy = im.copy()
    copy.thumbnail(size, LANCZOS)
    return copy


def paste_at_center(dst, im, center):
    dst.alpha_composite(im, (center[0] - im.width // 2, center[1] - im.height // 2))


def rounded(draw, rect, fill, edge="#364858"):
    draw.rounded_rectangle(rect, 12, fill=fill, outline=edge, width=1)


def chibi():
    sheet = load(ROOT / "art/equipment/outfit_male_pilot_battle.png")
    pose = sheet.crop((0, 0, 360, sheet.height))
    pose = pose.crop(visible_box(pose))
    # Map brief §2 gives the hypothetical scenery chibi a height below 4% of 540.
    return fit(pose, (28, 21))


def palette_board():
    out = Image.new("RGB", (1260, 566), "#19242D")
    draw = ImageDraw.Draw(out)
    label(draw, (40, 32), "Bảng màu đề xuất", 45, weight=800)
    label(draw, (43, 84), "SD-02  /  C0", 24, "#ACC4CB")
    names = ("Viền", "Xanh ngọc", "Tím / hồng", "Cam", "Kim loại vàng", "Kem")
    for row, ver in enumerate(LEVELS):
        y = 138 + row * 134
        label(draw, (43, y + 28), ver, 28, "#F3CC7D", 800)
        for col, (name, color) in enumerate(zip(names, PALETTES[ver])):
            x = 115 + col * 184
            label(draw, (x, y), name, 21)
            rounded(draw, (x, y + 29, x + 166, y + 81), color)
            label(draw, (x + 2, y + 87), color, 22, "#BCD0D3")
    out.save(OUT / "bang-mau.png")


def baseline_hud(board, screenshot, center_y):
    crops = (
        (0, 11, 76, 82),       # Avatar and level badge.
        (456, 7, 600, 47),     # First wallet chip.
        (883, 92, 951, 163),   # Right side event and label.
        (717, 455, 872, 534),  # Xưởng and the locked Nhiệm vụ tile.
        (6, 469, 193, 529),    # Main action.
    )
    positions = (944, 1065, 1187, 1320, 1520)
    for bounds, x in zip(crops, positions):
        sample = fit(screenshot.crop(bounds), (190, 88))
        paste_at_center(board, sample, (x, center_y))


def comparison_board():
    board = Image.new("RGBA", (1920, 1080), "#19242D")
    draw = ImageDraw.Draw(board)
    screenshot = load(CAPTURE)
    pilot = chibi()
    label(draw, (32, 25), "Sảnh Skyline Duel", 55, weight=800)
    label(draw, (36, 90), "SD-02  /  C0   ·   So sánh phong cách", 25, "#ACC4CB")
    for x, name in ((230, "Sân Đấu"), (543, "Xưởng Rèn"), (853, "Dải khung HUD")):
        label(draw, (x, 126), name, 24, weight=800)

    rows = (
        ("Hiện tại", "Godot  ·  960 × 540"),
        ("V1", "Nâng nhẹ"),
        ("V2", "Đề xuất"),
        ("V3", "Đậm nhất"),
    )
    for index, (ver, note) in enumerate(rows):
        y = 164 + index * 219
        accent = "#F3CC7D" if ver == "V2" else "#C4DADD"
        label(draw, (34, y + 58), ver, 34, accent, 800)
        label(draw, (36, y + 103), note, 17, "#ACC4CB")
        for x, w in ((220, 302), (533, 299), (843, 788)):
            rounded(draw, (x, y, x + w, y + 203), "#23333E",
                    "#B59255" if ver == "V2" else "#364858")
        for index, (building, name) in enumerate(BUILDINGS.items()):
            im = load(SOURCE / f"{building}.png") if ver == "Hiện tại" else load(OUT / f"{name}-{ver}.png")
            im = im.crop(visible_box(im))
            dimensions = (195, 151) if index == 0 else (157, 143)
            im = im.resize(dimensions, LANCZOS)
            x = (359, 675)[index]
            board.alpha_composite(im, (x - im.width // 2, y + 180 - im.height))
            board.alpha_composite(pilot, ((493, 805)[index] - pilot.width, y + 180 - pilot.height))
        if ver == "Hiện tại":
            baseline_hud(board, screenshot, y + 91)
        else:
            strip = load(OUT / f"hud-dai-{ver}.png")
            strip = fit(strip.crop(visible_box(strip)), (737, 135))
            paste_at_center(board, strip, (1237, y + 90))
        board.alpha_composite(pilot, (1591 - pilot.width, y + 180 - pilot.height))

    rounded(draw, (1645, 164, 1887, 418), "#23333E")
    ref = load(ROOT / "tham-chieu/sd-02/03-gunny-sanh-mobile.jpg")
    paste_at_center(board, fit(ref, (222, 136)), (1766, 245))
    label(draw, (1657, 321), "tham chiếu phong cách", 20, "#F3CC7D", 800)
    label(draw, (1657, 352), "Gunny Mobi", 19, "#BCD0D3")
    label(draw, (1657, 457), "Nhân vật đối chiếu", 22, weight=800)
    for i, line in enumerate(("Sprite gốc, cao 21 px", "ở khung 960 × 540.", "Cỡ mẫu cảnh Sảnh", "theo brief bố cục.")):
        label(draw, (1657, 491 + i * 25), line, 19, "#BCD0D3")
    label(draw, (1657, 664), "Mẫu HUD", 22, weight=800)
    for i, line in enumerate(("Avatar · ví · cột phải", "· dock 2 ô · nút chính.", "Các mẫu concept", "dùng mặt khung trống.")):
        label(draw, (1657, 698 + i * 25), line, 19, "#BCD0D3")

    board.convert("RGB").save(OUT / "to-so-sanh.png")


def local_fill(region, mask):
    """Approximate background under the old sprite by sampling the nearest edges."""
    src = region.convert("RGB")
    pixels = src.load()
    alpha = mask.load()
    result = src.copy()
    dst = result.load()
    width, height = src.size
    for y in range(height):
        for x in range(width):
            if not alpha[x, y]:
                continue
            samples = []
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                distance = 1
                while 0 <= nx < width and 0 <= ny < height:
                    if not alpha[nx, ny]:
                        samples.append((pixels[nx, ny], distance ** -3))
                        break
                    nx, ny = nx + dx, ny + dy
                    distance += 1
            if samples:
                total = sum(weight for _, weight in samples)
                dst[x, y] = tuple(round(sum(rgb[c] * w for rgb, w in samples) / total) for c in range(3))
    return Image.composite(result.filter(ImageFilter.GaussianBlur(1.1)).convert("RGBA"), region,
                           mask.filter(ImageFilter.GaussianBlur(0.65)))


def mockup(level):
    screenshot = load(CAPTURE)
    entries = json.loads((ROOT / "ui/lobby_map.json").read_text())["buildings"]
    for entry in entries:
        identity = entry["id"]
        if identity not in BUILDINGS:
            continue
        x, y, w, h = map(int, entry["layer_rect"])
        original = load(SOURCE / f"{identity}.png").resize((w, h), LANCZOS)
        patch_margin = 7
        bounds = (x - patch_margin, y - patch_margin, x + w + patch_margin, y + h + patch_margin)
        region = screenshot.crop(bounds)
        alpha_mask = Image.new("L", region.size)
        alpha_mask.paste(original.getchannel("A").point(lambda value: 255 if value >= 28 else 0),
                         (patch_margin, patch_margin))
        alpha_mask = alpha_mask.filter(ImageFilter.MaxFilter(5))
        # Protect labels directly adjacent to the replacements.
        draw = ImageDraw.Draw(alpha_mask)
        if identity == "arena":
            draw.rectangle((0, 0, region.width, 105 - bounds[1]), fill=0)
        if identity == "forge":
            draw.rectangle((0, 394 - bounds[1], region.width, region.height), fill=0)
        cleaned = local_fill(region, alpha_mask)
        sprite = load(OUT / f"{BUILDINGS[identity]}-{level}.png")
        sprite = sprite.crop(visible_box(sprite))
        left, top, right, bottom = visible_box(original)
        sprite = sprite.resize((right - left, bottom - top), LANCZOS)
        cleaned.alpha_composite(sprite, (patch_margin + left, patch_margin + top))
        screenshot.paste(cleaned, bounds[:2])
    sizes = ((960, 540), (640, 360)) if level == "V2" else ((640, 360),)
    for width, height in sizes:
        screenshot.resize((width, height), LANCZOS).convert("RGB").save(OUT / f"sanh-ghep-{level}-{width}.png")


if __name__ == "__main__":
    palette_board()
    comparison_board()
    for level in LEVELS:
        mockup(level)
