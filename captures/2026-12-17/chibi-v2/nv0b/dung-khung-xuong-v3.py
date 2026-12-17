"""SD-11 · MB-22 · NV0b: khung xương chính diện P1, theo body size của concept Phi công NV0.

Người dùng (2026-12-17): không duyệt S2, S2b. Vai các bản avatar cứng, vuông góc, bất cân đối; chính diện Phi công NV0
(`out/nv0/chinh-dien-nam.png`) và thân trong trận còn ổn hơn. Làm lại ma-nơ-canh theo body size đó.

Số đo đo trên `out/nv0/chinh-dien-nam.png` (H = 559 px, sọ y 603, cằm y 1162, đế y 1554), quy theo H tính từ cằm:
- cằm tới đế 0,70H (D1.3 trong game 0,69H);
- không có góc vai: viền đi một dốc liền từ cổ áo (rộng 0,48H ở 0,05H) xuống tới tay (rộng 0,69H ở 0,26H);
- tay ngắn buông chéo ra ngoài, nắm tay rộng 0,15H, nằm ở 0,33–0,40H;
- thân giữa hai tay 0,37–0,40H, đáy quần 0,45H, mỗi chân 0,19H, giày 0,23H rộng từ 0,59H tới đế.

Chạy: python3 -I dung-khung-xuong-v3.py   (Pillow). Ghi vào khung-v3/ cạnh script.
Canvas 1200 × 1500, tâm x 600, H = 580 px, sọ y 200, cằm y 780.
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
OUT = HERE / "khung-v3"
W, HGT = 1200, 1500
SS = 2
H = 580.0
CX = W / 2
SKULL_Y = 200.0
CHIN_Y = SKULL_Y + H

# Mốc dọc theo H tính từ cằm (đo trên Phi công NV0).
DOC = {"co": 0.03, "vai": 0.10, "nach": 0.20, "co_tay": 0.30, "nam_tay": 0.365, "eo": 0.32,
       "day_quan": 0.45, "co_chan": 0.60, "de": 0.70}

# Nửa bề ngang theo H.
NGANG = {
    "nam": {"co": 0.085, "co_ao": 0.13, "vai": 0.245, "nguc": 0.20, "eo": 0.19, "hong": 0.20,
            "tay_tren": 0.12, "tay_duoi": 0.105, "khop_vai_x": 0.215, "co_tay_x": 0.275,
            "nam_tay_r": 0.072, "chan": 0.095, "khe_chan": 0.008, "giay": 0.115},
    "nu": {"co": 0.078, "co_ao": 0.12, "vai": 0.225, "nguc": 0.185, "eo": 0.17, "hong": 0.195,
           "tay_tren": 0.11, "tay_duoi": 0.095, "khop_vai_x": 0.20, "co_tay_x": 0.26,
           "nam_tay_r": 0.066, "chan": 0.088, "khe_chan": 0.010, "giay": 0.105},
}

# Đầu mặt B: mắt 0,70H (đã chốt), tai dưới mắt. Vòm sọ rộng, tròn đầy (sửa lỗi đầu hình trứng của S2b).
HEAD = {"rong": 0.94, "mat_y": 0.70, "mat_cach": 0.36, "tai_y": 0.74, "tai_rong": 0.12, "tai_cao": 0.19,
        "ma_y": 0.74, "cam_rong": 0.26}

GREY = (150, 150, 158, 255)
GREY_D = (112, 112, 122, 255)
LINE = {"so": (80, 200, 255), "mat": (255, 210, 60), "cam": (255, 90, 90), "vai": (255, 140, 40),
        "tay": (90, 200, 220), "hong": (190, 120, 255), "de": (90, 220, 120)}


def font(size):
    for p in ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def cy(h):
    return CHIN_Y + h * H


def bezier(p0, p1, p2, p3, n=24):
    out = []
    for i in range(n + 1):
        t = i / n
        a, b, c, d = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t ** 2, t ** 3
        out.append((a * p0[0] + b * p1[0] + c * p2[0] + d * p3[0], a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1]))
    return out


def sym(right):
    """Nửa phải từ trên xuống → đa giác đủ (đối xứng qua CX)."""
    return right + [(2 * CX - x, y) for x, y in reversed(right)]


def head_polygon():
    """Vòm sọ tròn đầy (gần nửa hình tròn), má đầy tới 0,74H rồi bo về cằm tròn."""
    rx = HEAD["rong"] * H / 2
    cheek = SKULL_Y + HEAD["ma_y"] * H
    top = []
    for i in range(0, 91, 3):
        a = math.radians(90 - i)
        top.append((CX + rx * math.cos(a) ** 0.85, cheek - (cheek - SKULL_Y) * math.sin(a) ** 1.0))
    cw = HEAD["cam_rong"] * H / 2
    jaw = bezier((CX + rx, cheek), (CX + rx, cheek + 0.13 * H), (CX + cw + 0.05 * H, CHIN_Y), (CX, CHIN_Y), 20)
    right = top + jaw[1:]
    return right + [(2 * CX - x, y) for x, y in reversed(right[:-1])]


def body_polygon(n):
    """Thân không tay: cổ áo → dốc vai liền (không góc) → nách → eo → hông → đáy quần."""
    neck = (CX + n["co"] * H, cy(0.0))
    sh = (CX + n["vai"] * H, cy(DOC["vai"]) + 0.05 * H)
    # dốc liền khoảng 35° từ chân cổ xuống tay, không có đoạn vai nằm ngang
    slope = bezier(neck, (neck[0] + 0.05 * H, neck[1] + 0.03 * H), (sh[0] - 0.05 * H, sh[1] - 0.06 * H), sh, 18)
    side = bezier(sh, (sh[0] + 0.01 * H, cy(DOC["nach"])), (CX + n["eo"] * H, cy(DOC["eo"] - 0.06)),
                  (CX + n["eo"] * H, cy(DOC["eo"])), 14)
    hip = bezier((CX + n["eo"] * H, cy(DOC["eo"])), (CX + n["eo"] * H, cy(DOC["eo"] + 0.05)),
                 (CX + n["hong"] * H, cy(DOC["day_quan"] - 0.07)), (CX + n["hong"] * H, cy(DOC["day_quan"] - 0.02)), 12)
    bottom = bezier((CX + n["hong"] * H, cy(DOC["day_quan"] - 0.02)), (CX + n["hong"] * H, cy(DOC["day_quan"] + 0.01)),
                    (CX + 0.05 * H, cy(DOC["day_quan"] + 0.01)), (CX, cy(DOC["day_quan"])), 10)
    right = [(CX, neck[1])] + slope + side[1:] + hip[1:] + bottom[1:-1]
    return sym(right)


def limb(d, p0, p1, w0, w1):
    ang = math.atan2(p1[1] - p0[1], p1[0] - p0[0])
    nx, ny = -math.sin(ang), math.cos(ang)
    d.polygon([(p0[0] + nx * w0 / 2, p0[1] + ny * w0 / 2), (p1[0] + nx * w1 / 2, p1[1] + ny * w1 / 2),
               (p1[0] - nx * w1 / 2, p1[1] - ny * w1 / 2), (p0[0] - nx * w0 / 2, p0[1] - ny * w0 / 2)], fill=GREY)
    for p, w in ((p0, w0), (p1, w1)):
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=GREY)


class Pen:
    def __init__(self, img):
        self.d = ImageDraw.Draw(img)

    def polygon(self, pts, fill):
        self.d.polygon([(x * SS, y * SS) for x, y in pts], fill=fill)

    def ellipse(self, box, fill):
        self.d.ellipse([v * SS for v in box], fill=fill)

    def rounded_rectangle(self, box, radius, fill):
        self.d.rounded_rectangle([v * SS for v in box], radius=radius * SS, fill=fill)


def build(sex):
    n = NGANG[sex]
    big = Image.new("RGBA", (W * SS, HGT * SS), (0, 0, 0, 0))
    d = Pen(big)
    crotch, ankle, sole = cy(DOC["day_quan"]), cy(DOC["co_chan"]), cy(DOC["de"])
    # chân ngắn, thẳng, sát nhau
    for s in (-1, 1):
        xi = CX + s * n["khe_chan"] * H
        xo = CX + s * (n["khe_chan"] + 2 * n["chan"]) * H
        d.polygon([(xi, crotch - 0.03 * H), (CX + s * n["hong"] * H, crotch - 0.04 * H), (xo, ankle),
                   (xi + s * 0.005 * H, ankle)], fill=GREY)
        gx = CX + s * (n["khe_chan"] + n["chan"]) * H + s * 0.01 * H
        g = n["giay"] * H
        d.rounded_rectangle([gx - g, ankle - 0.02 * H, gx + g, sole], radius=0.045 * H, fill=GREY_D)
    # cổ ngắn sau đầu
    d.polygon([(CX - n["co"] * H, CHIN_Y - 0.12 * H), (CX + n["co"] * H, CHIN_Y - 0.12 * H),
               (CX + n["co"] * H, cy(DOC["co"]) + 0.02 * H), (CX - n["co"] * H, cy(DOC["co"]) + 0.02 * H)], fill=GREY_D)
    d.polygon(body_polygon(n), fill=GREY)
    # tay: một đốt chéo ra ngoài, nối liền dốc vai, nắm tay tròn
    for s in (-1, 1):
        sh = (CX + s * n["khop_vai_x"] * H, cy(DOC["vai"]) + 0.075 * H)
        wr = (CX + s * n["co_tay_x"] * H, cy(DOC["co_tay"]))
        limb(d, sh, wr, n["tay_tren"] * H, n["tay_duoi"] * H)
        r = n["nam_tay_r"] * H
        fx, fy = wr[0] + s * 0.008 * H, cy(DOC["nam_tay"])
        d.ellipse([fx - r, fy - r, fx + r, fy + r], fill=GREY_D)
    for s in (-1, 1):
        ex, ey = CX + s * HEAD["rong"] * H / 2, SKULL_Y + HEAD["tai_y"] * H
        tw, th = HEAD["tai_rong"] * H, HEAD["tai_cao"] * H
        d.ellipse([ex - tw / 2, ey - th / 2, ex + tw / 2, ey + th / 2], fill=GREY_D)
    d.polygon(head_polygon(), fill=GREY)
    my = SKULL_Y + HEAD["mat_y"] * H
    for s in (-1, 1):
        mx = CX + s * HEAD["mat_cach"] * H / 2
        d.ellipse([mx - 6, my - 6, mx + 6, my + 6], fill=GREY_D)
    img = big.resize((W, HGT), Image.LANCZOS)
    marks = {"so": SKULL_Y, "mat": my, "cam": CHIN_Y, "vai": cy(DOC["vai"]), "tay": cy(DOC["nam_tay"]),
             "hong": crotch, "de": sole}
    a = img.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
    widest = 0
    for y in range(int(cy(0.15)), int(cy(0.42))):
        row = a.crop((0, y, W, y + 1)).getbbox()
        if row:
            widest = max(widest, row[2] - row[0])
    so_do = {"canvas": [W, HGT], "H_px": H, "tam_x": CX, "moc_y": {k: round(v, 1) for k, v in marks.items()},
             "rong_ca_tay_px": widest, "rong_ca_tay_theo_H": round(widest / H, 3),
             "doc_theo_H_tu_cam": DOC, "ngang_nua_theo_H": n, "dau_theo_H": HEAD}
    return img, marks, so_do


def guide(img, marks, title):
    g = Image.new("RGBA", img.size, (238, 240, 245, 255))
    g.alpha_composite(img)
    d = ImageDraw.Draw(g)
    f = font(24)
    names = {"so": "đỉnh sọ", "mat": "mắt 0,70H", "cam": "cằm", "vai": "vai (dốc liền)", "tay": "nắm tay",
             "hong": "đáy quần 0,45H", "de": "đế 0,70H"}
    for k, label in names.items():
        y = marks[k]
        d.line([(60, y), (W - 60, y)], fill=LINE[k] + (255,), width=2)
        d.text((W - 60, y - 30), label, font=f, fill=LINE[k] + (255,), anchor="ra")
    d.line([(90, SKULL_Y), (90, marks["cam"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (SKULL_Y + marks["cam"]) / 2), "1 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.line([(90, marks["cam"]), (90, marks["de"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (marks["cam"] + marks["de"]) / 2), "0,70 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.text((60, 40), title, font=font(40), fill=(30, 30, 40, 255))
    return g


def tint(img, rgb, alpha):
    t = Image.new("RGBA", img.size, rgb + (0,))
    t.putalpha(img.getchannel("A").point(lambda v: v * alpha // 255))
    return t


def nv0_aligned(sex):
    """Phi công NV0 quy về H = 580, neo cằm vào (600, 780). Mốc NV0 nam: sọ 603, cằm 1162, tâm x 852."""
    p = HERE.parent / "out" / "nv0" / f"chinh-dien-{sex}.png"
    if not p.exists() or sex != "nam":
        return None
    src = Image.open(p).convert("RGBA")
    k = H / 559.0
    src = src.resize((round(src.width * k), round(src.height * k)), Image.LANCZOS)
    can = Image.new("RGBA", (W, HGT))
    can.alpha_composite(src, (round(CX - 852 * k), round(CHIN_Y - 1162 * k)))
    return can


def main():
    OUT.mkdir(exist_ok=True)
    data, tiles = {}, []
    for sex, title in (("nam", "P1 · nam"), ("nu", "P1 · nữ")):
        img, marks, so_do = build(sex)
        img.save(OUT / f"khung-xuong-P1-{sex}.png")
        g = guide(img, marks, title)
        g.save(OUT / f"khung-xuong-P1-{sex}-guide.png")
        data[sex] = so_do
        tiles.append((sex, img, g))
    # tờ so sánh: NV0 Phi công | P1 nam | P1 nữ | NV0 chồng P1 | S2b (bỏ) cùng H
    sheet_tiles = []
    nv0 = nv0_aligned("nam")
    if nv0 is not None:
        t = Image.new("RGBA", (W, HGT), (238, 240, 245, 255))
        t.alpha_composite(nv0)
        ImageDraw.Draw(t).text((60, 40), "Phi công NV0 (mốc)", font=font(40), fill=(30, 30, 40, 255))
        sheet_tiles.append(t)
    sheet_tiles += [tiles[0][2], tiles[1][2]]
    if nv0 is not None:
        t = Image.new("RGBA", (W, HGT), (238, 240, 245, 255))
        t.alpha_composite(tint(tiles[0][1], (255, 120, 40), 120))
        t.alpha_composite(tint(nv0, (40, 60, 90), 110))
        ImageDraw.Draw(t).text((60, 40), "NV0 (xanh) chồng P1 (cam)", font=font(36), fill=(30, 30, 40, 255))
        sheet_tiles.append(t)
    s2b = HERE / "khung-v2" / "khung-xuong-S2b-nam.png"
    if s2b.exists():
        t = Image.new("RGBA", (W, HGT), (238, 240, 245, 255))
        t.alpha_composite(Image.open(s2b).convert("RGBA").crop((0, 0, W, HGT)))
        ImageDraw.Draw(t).text((60, 40), "S2b (không duyệt)", font=font(40), fill=(180, 40, 40, 255))
        sheet_tiles.append(t)
    sw, sh = W // 2, HGT // 2
    sheet = Image.new("RGBA", (len(sheet_tiles) * sw, sh + 60), (24, 30, 42, 255))
    for i, t in enumerate(sheet_tiles):
        sheet.alpha_composite(t.resize((sw, sh), Image.LANCZOS), (i * sw, 60))
    ImageDraw.Draw(sheet).text((20, 14), "Khung P1 theo body Phi công NV0 · cùng H · cằm tới đế 0,70H, vai dốc liền vào tay",
                               font=font(26), fill=(240, 240, 240, 255))
    sheet.save(OUT / "so-sanh-P1.png")
    (OUT / "so-do-P1.json").write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    print("đã ghi", OUT, {k: v["rong_ca_tay_theo_H"] for k, v in data.items()})


if __name__ == "__main__":
    main()
