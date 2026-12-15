"""Cổng A, Bước 1 độ nét map: tờ so sánh hiện tại / goc / min / sac trên hai map, cỡ 1080p và phóng 3×.

Trời, cảnh xa phóng bilinear 2× như GPU (giữ 1×). Ba lớp đất (nen-cung, dat, trang-tri) qua
tools/upscale_map_layers.py. Chạy từ gốc repo bằng python của venv có numpy, opencv, pillow.
"""
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "tools"))
import upscale_map_layers as up  # noqa: E402

OUT = Path(__file__).resolve().parent
GROUND = ["nen-cung", "dat", "trang-tri"]
BACK = ["troi", "canh-xa"]
# (map, tên, khung theo đơn vị sân x, y, w, h, khung phóng 3× trong khung đó)
CROPS = [
    ("skytrain", "tau-p1", (100, 500, 240, 150), (60, 95, 80, 50)),
    ("skytrain", "tau-nha", (590, 440, 240, 150), (60, 30, 80, 50)),
    ("wind-temple", "den-mai", (540, 370, 240, 150), (110, 55, 80, 50)),
    ("wind-temple", "den-p1", (100, 380, 240, 150), (60, 75, 80, 50)),
]
COLUMNS = ["hien-tai", "goc", "min", "sac"]
LABELS = {"hien-tai": "Hiện tại (GPU phóng 2×)", "goc": "goc: Lanczos + sắc",
          "min": "min: mịn + sắc vừa", "sac": "sac: mịn + sắc mạnh"}


def bilinear2(arr):
    h, w = arr.shape[:2]
    a = arr[..., 3:4]
    pre = np.concatenate([arr[..., :3] * a, a], axis=2)
    big = cv2.resize(pre, (w * 2, h * 2), interpolation=cv2.INTER_LINEAR)
    rgb = np.divide(big[..., :3], big[..., 3:4], out=np.zeros_like(big[..., :3]), where=big[..., 3:4] > 1e-4)
    return np.concatenate([rgb, big[..., 3:4]], axis=2)


def over(dst, src):
    a = src[..., 3:4]
    out = dst.copy()
    out[..., :3] = src[..., :3] * a + dst[..., :3] * (1 - a)
    out[..., 3:4] = a + dst[..., 3:4] * (1 - a)
    return out


def render(map_id, box, column, cache):
    x, y, w, h = box
    pad = 8
    region = (x - pad, y - pad, w + 2 * pad, h + 2 * pad)
    canvas = None
    for name in BACK + GROUND:
        layer = up.load(str(ROOT / "art/maps" / map_id / f"{name}.png"))
        rx, ry, rw, rh = region
        part = layer[ry:ry + rh, rx:rx + rw]
        if name in GROUND and column != "hien-tai":
            key = (map_id, name, region, column)
            if key not in cache:
                cache[key] = up.upscale(part, up.PRESETS[column])
            big = cache[key]
        else:
            big = bilinear2(part)
        canvas = big if canvas is None else over(canvas, big)
    canvas = canvas[pad * 2:pad * 2 + h * 2, pad * 2:pad * 2 + w * 2]
    return Image.fromarray((np.clip(canvas, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").convert("RGB")


def main():
    font = ImageFont.truetype(str(ROOT / "art/fonts" / next(p.name for p in (ROOT / "art/fonts").glob("*.ttf"))), 22)
    cache = {}
    for map_id, tag, box, zoom in CROPS:
        cells = [render(map_id, box, c, cache) for c in COLUMNS]
        cw, ch = cells[0].size
        zx, zy, zw, zh = zoom
        zooms = [c.crop((zx * 2, zy * 2, (zx + zw) * 2, (zy + zh) * 2)).resize((zw * 6, zh * 6), Image.NEAREST)
                 for c in cells]
        gap, head = 12, 40
        sheet = Image.new("RGB", (len(cells) * (cw + gap) + gap, head + ch + gap + zooms[0].height + gap), "#20262e")
        draw = ImageDraw.Draw(sheet)
        for i, (cell, z) in enumerate(zip(cells, zooms)):
            left = gap + i * (cw + gap)
            draw.text((left, 8), LABELS[COLUMNS[i]], fill="#f2efe6", font=font)
            sheet.paste(cell, (left, head))
            draw.rectangle((left + zx * 2, head + zy * 2, left + (zx + zw) * 2, head + (zy + zh) * 2), outline="#ffd24a")
            sheet.paste(z.resize((cw, int(z.height * cw / z.width)), Image.NEAREST) if z.width > cw else z,
                        (left, head + ch + gap))
        path = OUT / f"{tag}.png"
        sheet.save(path)
        print(path)


if __name__ == "__main__":
    main()
