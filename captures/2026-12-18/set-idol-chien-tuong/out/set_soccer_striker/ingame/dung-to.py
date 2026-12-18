"""Dựng thước đo Phòng và crop 3× HUD từ ảnh viewport Godot."""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
geometry = json.loads((HERE / "toa-do-render.json").read_text())
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
INK = "#19334b"
BLUE = "#217b94"
PAPER = "#f1f5f8"


def label(draw, point, text, size=17, fill=INK):
    draw.text(point, text, font=ImageFont.truetype(FONT, size), fill=fill)


def room_sheet():
    shot = Image.open(HERE / "phong-960.png").convert("RGB")
    left, top, right, bottom = 32, 125, 525, 350
    crop = shot.crop((left, top, right, bottom))
    board = Image.new("RGB", (crop.width + 48, crop.height + 114), PAPER)
    dx, dy = 24, 60
    board.paste(crop, (dx, dy))
    draw = ImageDraw.Draw(board)
    label(draw, (24, 14), "Cỡ đầu trên Phòng 960 × 540", 22)
    label(draw, (24, 40), "Ảnh gốc 1× · lấy mốc sọ dưới tóc tới cằm", 14)
    for key, title, bounds in (
        ("set", "Cầu Thủ", (248, 746)),
        ("nam", "Nam mặc định", (225, 728)),
        ("nu", "Nữ mặc định", (225, 726)),
    ):
        row = geometry[f"phong-{key}"]
        fx, fy = row["feet"]
        scale = row["px_per_source_px"]
        y_sole = round(dy + fy - top)
        pos_x = round(dx + fx - left)
        draw.line((pos_x - 66, y_sole, pos_x + 66, y_sole), fill=BLUE, width=1)
        x = pos_x + 34
        head_top, head_bottom = (dy + fy - top + (y - 1560) * scale for y in bounds)
        draw.line((x, head_top, x, head_bottom), fill=BLUE, width=2)
        for y in (head_top, head_bottom):
            draw.line((x - 7, y, x + 5, y), fill=BLUE, width=2)
        label(draw, (pos_x - 57, dy + crop.height + 8), title, 14)
        size = (bounds[1] - bounds[0]) * scale
        label(draw, (pos_x - 57, dy + crop.height + 27), f"{size:.1f} px · đế y{fy:.1f}", 13, BLUE)
    board.save(HERE / "phong-do-dau-960.png")


def hud_sheet():
    shot = Image.open(HERE / "hud-chan-dung-960.png").convert("RGB")
    board = Image.new("RGB", (456, 228), PAPER)
    draw = ImageDraw.Draw(board)
    label(draw, (20, 12), "Chân dung P1 · HUD 960 × 540", 22)
    for key, title, x in (
        ("hud-dang-ban", "Đang bắn · 38 × 43", 20),
        ("hud", "Cạnh thanh máu · 44 × 50", 225),
    ):
        px, py, w, h = (round(n) for n in geometry[key])
        crop = shot.crop((px, py, px + w, py + h))
        board.paste(crop.resize((3 * w, 3 * h), Image.Resampling.NEAREST), (x, 63))
        label(draw, (x, 41), title + " · 3×", 14)
    board.save(HERE / "hud-chan-dung-crop-3x.png")


room_sheet()
hud_sheet()
