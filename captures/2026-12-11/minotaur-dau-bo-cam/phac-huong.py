"""Phác hướng đầu bò cầm tay bằng cắt ghép dau_bo.png đã duyệt (chỉ để chốt hướng, không phải ảnh cuối).
Chạy: python3 -I captures/2026-12-11/minotaur-dau-bo-cam/phac-huong.py
Ra: phac/p1-duoc.png (lửa bốc lên như đuốc), phac/p2-gon.png (lửa thu ngắn sát gáy)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent / "phac"
SRC = Image.open(ROOT / "art/equipment/arsenal/minotaur/dau_bo.png").convert("RGBA")
W, H = SRC.size
CUT = 122  # cột nối gáy bò và lửa
FEATHER = 14


def split():
    head_mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(head_mask).rectangle((CUT, 0, W, H), fill=255)
    head_mask = head_mask.filter(ImageFilter.GaussianBlur(FEATHER / 3))
    head = Image.new("RGBA", (W, H))
    head.paste(SRC, (0, 0), Image.composite(SRC.split()[3], Image.new("L", (W, H)), head_mask))
    flame_mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(flame_mask).rectangle((0, 0, CUT + FEATHER, H), fill=255)
    flame = Image.new("RGBA", (W, H))
    flame.paste(SRC, (0, 0), Image.composite(SRC.split()[3], Image.new("L", (W, H)), flame_mask))
    return head, flame


def compose(flame_t, size=(300, 300), head_at=(40, 150)):
    canvas = Image.new("RGBA", size)
    canvas.alpha_composite(flame_t, (head_at[0] - 0, head_at[1] - 0))
    canvas.alpha_composite(HEAD, head_at)
    return canvas.crop(canvas.getbbox())


HEAD, FLAME = split()
JOINT = (CUT, 70)

# P1 đuốc: lửa quay quanh gáy cho ngọn chỉ lên trên-sau (ngược chiều bay), thu 0,8.
big = Image.new("RGBA", (W * 3, H * 3))
big.alpha_composite(FLAME, (W, H))
pivot = (W + JOINT[0], H + JOINT[1])
torch = big.rotate(-62, center=pivot, resample=Image.BICUBIC)
torch = torch.resize((int(torch.width * 0.8), int(torch.height * 0.8)), Image.LANCZOS)
p = (int(pivot[0] * 0.8), int(pivot[1] * 0.8))
canvas = Image.new("RGBA", (W * 3, H * 3))
canvas.alpha_composite(torch, (W + JOINT[0] - p[0], H + JOINT[1] - p[1]))
canvas.alpha_composite(HEAD, (W, H))
canvas.crop(canvas.getbbox()).save(OUT / "p1-duoc.png")

# P2 gọn: lửa giữ chiều nhưng ép còn 40% chiều dài, ôm sát gáy.
short = FLAME.crop((0, 0, CUT + FEATHER, H))
short = short.resize((int(short.width * 0.4), H), Image.LANCZOS)
canvas = Image.new("RGBA", (W, H))
canvas.alpha_composite(short, (CUT + FEATHER - short.width, 0))
canvas.alpha_composite(HEAD)
canvas.crop(canvas.getbbox()).save(OUT / "p2-gon.png")
print("ok")
