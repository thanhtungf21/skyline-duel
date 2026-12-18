"""Compare the two Godot Bag captures at native size and show a 2× crop."""
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
before = Image.open(HERE / "tui-truoc-640.png").convert("RGB")
after = Image.open(HERE / "tui-sau-640.png").convert("RGB")
assert before.size == after.size == (640, 360)
crop = (157, 106, 241, 198)
assert ImageChops.difference(before.crop(crop), after.crop(crop)).getbbox()
board = Image.new("RGB", (1360, 721), "#f4eee3")
draw = ImageDraw.Draw(board)
draw.text((32, 25), "Tay đua và Kính râm trong Túi", fill="#362c26",
          font=ImageFont.truetype("DejaVuSans-Bold.ttf", 30))
draw.text((33, 68), "R0 cổng B · Godot 640 × 360 · Chi tiết bên dưới phóng 2 lần bằng nearest",
          fill="#725f50", font=ImageFont.truetype("DejaVuSans.ttf", 17))
for x, title, frame in ((32, "Trước", before), (688, "Sau", after)):
    draw.text((x, 103), title, fill="#362c26", font=ImageFont.truetype("DejaVuSans-Bold.ttf", 19))
    board.paste(frame, (x, 135))
    detail = frame.crop(crop).resize((168, 184), Image.Resampling.NEAREST)
    board.paste(detail, (x + 236, 511))
board.save(HERE / "so-tui-640.png")
