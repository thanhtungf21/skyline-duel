"""Dựng tờ đo mao/01-vung-toc-phai-lo.png: vùng tóc phải lộ dưới mũ và phần Mào đang che.

Chạy từ gốc repo:  python3 -I captures/2026-12-11/set-chien-si-bo-lac/mao/dung-vung-toc.py [hat_id] [texture_front] [texture_side]
Mặc định đo hat_chieftain theo art/equipment/body/chuan/layers.json.
Đo Mào mới: truyền hai ảnh lớp Mào cùng khung đầu (head_front 1705×1625, head_side 1479×1464),
ví dụ  ... dung-vung-toc.py new mao/out/concept/mao-front.png mao/out/concept/mao-side.png
(đường dẫn ảnh tính từ thư mục mao/). Kết quả in % tóc bị che; đạt khi < 10%.
"""
from pathlib import Path
import glob
import json
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFont

D = Path(__file__).resolve().parent
R = D.parents[3]
C = R / "art/equipment/body/chuan"
L = json.load(open(C / "layers.json"))
FONT = glob.glob("/usr/share/fonts/**/NotoSans-Bold.ttf", recursive=True) + \
    glob.glob("/usr/share/fonts/**/DejaVuSans-Bold.ttf", recursive=True)
F = ImageFont.truetype(FONT[0], 34)
F2 = ImageFont.truetype(FONT[0], 28)


def place(sz, tex, e):
    im = Image.open(C / tex).convert("RGBA").resize(tuple(e["size"]))
    o = Image.new("RGBA", sz, (0, 0, 0, 0))
    o.paste(im, tuple(e["origin"]))
    return o


def hat_layer(view, sz, custom):
    if custom:
        im = Image.open(D / custom[view]).convert("RGBA")
        if im.size != sz:
            raise SystemExit(f"{custom[view]}: cần đúng khung {sz}, đang là {im.size}")
        return im
    e = L["hat"][HAT][view]
    return place(sz, e["texture"], e)


def mask_color(sz, mask, rgba):
    return Image.composite(Image.new("RGBA", sz, rgba), Image.new("RGBA", sz, (0, 0, 0, 0)), mask)


HAT = sys.argv[1] if len(sys.argv) > 1 else "hat_chieftain"
CUSTOM = {"front": sys.argv[2], "side": sys.argv[3]} if len(sys.argv) > 3 else None
OUT = D / ("01-vung-toc-phai-lo.png" if not CUSTOM else f"vung-che-{HAT}.png")

rows = []
for view, head in (("front", "head_front.png"), ("side", "head_side.png")):
    sz = tuple(L["canvas"][view])
    base = Image.open(C / "fit" / head).convert("RGBA")
    u = Image.new("L", sz, 0)
    for v in L["hair"].values():
        if "under_hat" in v[view]:
            u = ImageChops.lighter(u, place(sz, v[view]["under_hat"], v[view]).split()[3])
    req = u.point(lambda p: 255 if p > 40 else 0)
    hat = hat_layer(view, sz, CUSTOM)
    top = req.getbbox()[1]
    a = base.copy()
    a.alpha_composite(mask_color(sz, req, (230, 40, 40, 140)))
    da = ImageDraw.Draw(a)
    for x in range(0, sz[0], 40):
        da.line((x, top, x + 22, top), fill=(20, 110, 240, 255), width=8)
    b = a.copy()
    h = hat.copy()
    h.putalpha(h.split()[3].point(lambda p: int(p * .55)))
    b.alpha_composite(h)
    cov = hat.split()[3].point(lambda p: 255 if p > 40 else 0)
    ov = ImageChops.multiply(req, cov)
    pct = 100 * sum(ov.histogram()[255:]) / sum(req.histogram()[255:])
    c = base.copy()
    c.alpha_composite(mask_color(sz, ov, (255, 0, 180, 200)))
    c.alpha_composite(mask_color(sz, ImageChops.subtract(req, ov), (230, 40, 40, 110)))
    name = "Chính diện" if view == "front" else "Ngang phải"
    rows.append([(a, f"{name} · đỏ = tóc phải lộ"),
                 (b, "Mào hiện tại chồng lên" if not CUSTOM else f"{HAT} chồng lên"),
                 (c, f"Hồng = bị che ({pct:.0f}%)")])
    print(view, "band line y=", top, f"covered={pct:.1f}%")

W, PW, PH = 2400, 780, 780
sheet = Image.new("RGB", (W, 2 * (PH + 70) + 40), (250, 246, 236))
d = ImageDraw.Draw(sheet)
for r, row in enumerate(rows):
    for i, (im, lab) in enumerate(row):
        bg = Image.new("RGBA", im.size, (250, 246, 236, 255))
        bg.alpha_composite(im)
        bg = bg.convert("RGB")
        bg.thumbnail((PW, PH))
        x = i * 800 + 10
        y = r * (PH + 70) + 10
        d.text((x, y), lab, fill=(60, 40, 20), font=F)
        sheet.paste(bg, (x, y + 55))
d.text((10, sheet.height - 40),
       "Vạch xanh đứt = mép trên tóc dưới mũ: mép dưới băng trán mào mới đặt ngay trên vạch này.",
       fill=(20, 80, 180), font=F2)
sheet.save(OUT)
print("ok:", OUT.relative_to(R))
