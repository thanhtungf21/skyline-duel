"""Ghép GIF 3 cột V1 45° / V2 60° / V3 90° với Búa Minotaur, từ ảnh cận `frames/<ca>/close/`."""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
COLS = [("v1", "V1 · nhổm 45° (hông)"), ("v2", "V2 · nhổm 60° (gối)"), ("v3", "V3 · quỳ 90° (gối)")]
FONT = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
SMALL = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 16)
SCALE = 0.6
GAP, HEAD = 8, 40


def frames(version, case):
    folder = HERE / version / "frames" / case / "close"
    return sorted(folder.glob("*.png"))


def build(case, title, ms, name):
    columns = [frames(v, case) for v, _ in COLS]
    if not all(columns):
        sys.exit(f"thiếu ảnh {case}: {[len(c) for c in columns]}")
    w0, h0 = Image.open(columns[0][0]).size
    w, h = int(w0 * SCALE), int(h0 * SCALE)
    size = (len(COLS) * w + (len(COLS) + 1) * GAP, HEAD + h + 30 + GAP)
    count = max(len(c) for c in columns)
    out = []
    for i in range(count):
        sheet = Image.new("RGB", size, "#1f3044")
        draw = ImageDraw.Draw(sheet)
        draw.text((GAP, 8), title, font=FONT, fill="#f4efe6")
        for k, ((_, label), paths) in enumerate(zip(COLS, columns)):
            x = GAP + k * (w + GAP)
            frame = Image.open(paths[min(i, len(paths) - 1)]).convert("RGB").resize((w, h), Image.LANCZOS)
            sheet.paste(frame, (x, HEAD))
            draw.text((x + 4, HEAD + h + 6), label, font=SMALL, fill="#ffd27a")
        out.append(sheet.quantize(192, Image.Quantize.MEDIANCUT))
    durations = [ms] * (count - 1) + [900]
    out[0].save(HERE / name, save_all=True, append_images=out[1:], duration=durations, loop=0, optimize=True)
    print(name, count, "khung")


for case, label in [("ghe-0-thuong-45", "Thường"), ("ghe-0-pow-45", "Pow")]:
    build(case, f"Búa Minotaur · {label} · Cầu Vồng ghế 1 · tốc độ thật", 20, f"so-3-goc-{label.lower().replace('ư', 'u').replace('ờ', 'o')}.gif")
    build(case, f"Búa Minotaur · {label} · chậm ×0,5", 40, f"so-3-goc-{label.lower().replace('ư', 'u').replace('ờ', 'o')}-cham.gif")
