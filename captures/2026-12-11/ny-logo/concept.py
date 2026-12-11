"""Cổng A: thay logo "NY" (thương hiệu thật) trên mũ hat_cloud_cap, mặt chính diện.

  venv/bin/python concept.py   (chạy từ gốc repo)

Bước: xóa logo (pixel sáng quanh logo tô lại bằng màu vải gần nhất), vẽ 3 phương án logo trắng
bằng script (vẽ ×4 rồi thu nhỏ để có khử răng cưa), ghép lên đầu chính diện theo layers.json.
Mặt nghiêng không thấy logo nên giữ nguyên.
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage as ndi

ROOT = Path(".")
ART = ROOT / "art/equipment/body/chuan"
OUT = ROOT / "captures/2026-12-11/ny-logo"
WHITE = (249, 249, 251, 255)
CX, CY = 189, 86  # tâm logo cũ (px ảnh gốc)
SS = 4

hat = np.array(Image.open(ART / "hat_ny_front.png").convert("RGBA")).astype(np.float64)
rgb, alpha = hat[..., :3], hat[..., 3]

# 1. xóa logo: pixel trong hộp logo sáng hơn vải (kể cả viền khử răng cưa), nở 2 px
box = np.zeros(alpha.shape, bool)
box[40:132, 144:234] = True
lum = rgb.mean(-1)
line = lum < 40  # nét tối: đường may, viền vành, giữ nguyên
logo = box & (lum > 60) & (alpha > 0)
logo = ndi.binary_dilation(logo, iterations=1) & box & ~line
# nguồn màu tô: chỉ vải (không logo, không nét tối)
source = ~logo & ~line & (alpha > 128)
_, (iy, ix) = ndi.distance_transform_edt(~source, return_indices=True)
filled = rgb[iy, ix]
blur = np.stack([ndi.gaussian_filter(filled[..., c], 1.0) for c in range(3)], -1)
rgb2 = np.where(logo[..., None], blur, rgb)
blank = Image.fromarray(np.dstack([rgb2, alpha]).clip(0, 255).astype(np.uint8), "RGBA")
blank.save(OUT / "hat_ny_front_blank.png")

font = ImageFont.truetype(str(ROOT / "art/fonts/Baloo2-Variable.ttf"), 64 * SS)
try:
    font.set_variation_by_axes([800])
except Exception:
    pass


def stamp(draw_fn):
    """Vẽ logo trắng ở ×SS quanh tâm, thu nhỏ, đặt lên mũ đã xóa logo."""
    size = 96
    big = Image.new("L", (size * SS, size * SS), 0)
    draw_fn(ImageDraw.Draw(big), size * SS)
    mask = big.resize((size, size), Image.LANCZOS)
    layer = Image.new("RGBA", (size, size), WHITE)
    layer.putalpha(mask)
    out = blank.copy()
    # chỉ trong vùng mũ đục
    tmp = Image.new("RGBA", out.size, (0, 0, 0, 0))
    tmp.paste(layer, (CX - size // 2, CY - size // 2))
    a = np.minimum(np.array(tmp)[..., 3], alpha.astype(np.uint8))
    tmp.putalpha(Image.fromarray(a))
    out.alpha_composite(tmp)
    return out


def cloud(d, s):
    # đám mây ba vòm, đáy phẳng: hợp id hat_cloud_cap
    u = s / 96
    for cx, cy, r in [(24, 56, 15), (44, 40, 22), (66, 46, 18), (78, 60, 12)]:
        d.ellipse([(cx - r) * u, (cy - r) * u, (cx + r) * u, (cy + r) * u], fill=255)
    d.rounded_rectangle([10 * u, 52 * u, 90 * u, 72 * u], radius=10 * u, fill=255)


def monogram(d, s):
    # chữ "SD" (Skyline Duel) đậm, đặt thẳng, không lồng chữ
    d.text((s / 2, s / 2 + 4 * SS), "SD", font=font, fill=255, anchor="mm")


def star(d, s):
    # ngôi sao năm cánh trong vòng tròn
    u = s / 96
    d.ellipse([12 * u, 12 * u, 84 * u, 84 * u], outline=255, width=int(6 * u))
    pts = []
    for i in range(10):
        r = (28 if i % 2 == 0 else 12) * u
        t = np.pi / 2 + i * np.pi / 5
        pts.append((48 * u + r * np.cos(t), 49 * u - r * np.sin(t)))
    d.polygon(pts, fill=255)


options = {"A-may": cloud, "B-SD": monogram, "C-sao": star}
for name, fn in options.items():
    stamp(fn).save(OUT / f"hat_ny_front_{name}.png")

# 2. ghép lên đầu chính diện theo layers.json (canvas / 2 = độ phân giải ảnh)
layers = json.loads((ART / "layers.json").read_text())
hair = layers["hair"]["hair_short"]["front"]
hat_entry = layers["hat"]["hat_ny"]["front"]
W, H = (v // 2 for v in layers["canvas"]["front"])


def on_head(hat_img):
    c = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    head = Image.open(ART / "head_front.png").convert("RGBA")
    c.alpha_composite(head, (hair["origin"][0] // 2, hair["origin"][1] // 2))
    c.alpha_composite(Image.open(ART / hair["under_hat"]).convert("RGBA"), (hair["origin"][0] // 2, hair["origin"][1] // 2))
    c.alpha_composite(hat_img, (hat_entry["origin"][0] // 2, hat_entry["origin"][1] // 2))
    return c.crop(c.getbbox())


tiles = [("Hiện tại (NY)", Image.open(ART / "hat_ny_front.png").convert("RGBA"))]
tiles += [(label, Image.open(OUT / f"hat_ny_front_{n}.png")) for n, label in
          [("A-may", "A · Mây"), ("B-SD", "B · SD"), ("C-sao", "C · Sao")]]
heads = [(label, on_head(img)) for label, img in tiles]
tw = max(h.width for _, h in heads)
th = max(h.height for _, h in heads)
small = 40  # cỡ đầu trong trận ở 1080p ≈ 462/5.54 ≈ 83 px rộng; lấy theo tỉ lệ
lab_font = ImageFont.truetype(str(ROOT / "art/fonts/Baloo2-Variable.ttf"), 28)
sheet = Image.new("RGBA", (len(heads) * (tw + 20) + 20, th + 290), (205, 210, 218, 255))
d = ImageDraw.Draw(sheet)
for i, (label, h) in enumerate(heads):
    x = 20 + i * (tw + 20)
    sheet.alpha_composite(h, (x + (tw - h.width) // 2, 50))
    d.text((x + tw // 2, 25), label, font=lab_font, fill=(20, 30, 50), anchor="mm")
    # cỡ trận 1080p: chia tỉ lệ texel 5.54
    g = h.resize((round(h.width / 5.54), round(h.height / 5.54)), Image.LANCZOS)
    sheet.alpha_composite(g, (x + (tw - g.width) // 2, th + 70))
    g2 = g.resize((g.width * 2, g.height * 2), Image.NEAREST)
    sheet.alpha_composite(g2, (x + tw // 2 + 30, th + 70))
d.text((20, th + 270), "Dưới: cỡ trận 1080p (1:5,54) và phóng ×2", font=lab_font, fill=(20, 30, 50), anchor="ls")
sheet.save(OUT / "concept-logo-ny.png")
print("ok", sheet.size)
