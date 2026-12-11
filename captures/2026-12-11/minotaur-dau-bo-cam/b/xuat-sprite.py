"""Cổng B: thu P1 (đã duyệt 2026-12-11) về mật độ ảnh bay dau_bo.png (~0,111 đv trận/px).
Chạy: python3 -I captures/2026-12-11/minotaur-dau-bo-cam/b/xuat-sprite.py
Ra: b/dau_bo_cam.png và b/moc.json (grip px, scale)."""
import json
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
SRC = HERE.parent / "a" / "p1.png"
LENGTH = 24.0          # cạnh dài, đơn vị trận (cổng A)
DENSITY = 26.4 / 237   # đv trận/px của dau_bo.png
GRIP = (391, 894)      # tâm lõi hồng trong p1.png (a/moc.json)

im = Image.open(SRC).convert("RGBA")
box = im.getbbox()
im = im.crop(box)
grip = (GRIP[0] - box[0], GRIP[1] - box[1])
target = round(LENGTH / DENSITY)
k = target / max(im.size)
out = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
out.save(HERE / "dau_bo_cam.png", optimize=True)
scale = LENGTH / max(out.size)
moc = {"texture": "res://art/equipment/arsenal/minotaur/dau_bo_cam.png", "size": list(out.size),
       "grip": [round(grip[0] * k, 1), round(grip[1] * k, 1)], "scale": round(scale, 5)}
(HERE / "moc.json").write_text(json.dumps(moc, ensure_ascii=False, indent=1) + "\n")
print(moc)
