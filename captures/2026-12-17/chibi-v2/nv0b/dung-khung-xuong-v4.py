"""SD-11 · MB-22 · NV0b: khung xương chính diện T1, theo thân Phi công 2D trong trận (outfit_male_pilot_battle.png).

P1 (theo chính diện NV0, chibi 0,70H) người dùng bác: mốc đúng là thân Phi công trong trận, cân đối, không chibi.
Đo trên atlas: dáng quỳ H khoảng 193 px (sọ y 140, cằm y 333), cằm tới eo khoảng 0,66H, cổ lộ ngắn; dáng nằm cằm tới đế
khoảng 1,6–1,7H. Vai là một dốc mềm phủ cổ áo, nhập liền vào tay, không có góc.

(Ghi chú cũ của P1 bên dưới giữ để đối chiếu.)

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
OUT = HERE / "khung-v4"
W, HGT = 1200, 1600
SS = 2
H = 500.0
CX = W / 2
SKULL_Y = 150.0
CHIN_Y = SKULL_Y + H

# Mốc dọc theo H tính từ cằm (đo trên Phi công NV0).
DOC = {"co": 0.07, "vai": 0.21, "nach": 0.34, "khuyu": 0.56, "co_tay": 0.80, "nam_tay": 0.88, "eo": 0.62,
       "day_quan": 0.82, "goi": 1.20, "co_chan": 1.50, "de": 1.60}

# Nửa bề ngang theo H.
NGANG = {
    "nam": {"co": 0.10, "co_ao": 0.14, "vai": 0.385, "nguc": 0.31, "eo": 0.26, "hong": 0.29,
            "tay_tren": 0.15, "tay_duoi": 0.12, "khop_vai_x": 0.31, "khuyu_x": 0.385, "co_tay_x": 0.405,
            "nam_tay_r": 0.075, "chan": 0.13, "khe_chan": 0.015, "giay": 0.12},
    "nu": {"co": 0.09, "co_ao": 0.13, "vai": 0.345, "nguc": 0.28, "eo": 0.225, "hong": 0.285,
           "tay_tren": 0.13, "tay_duoi": 0.105, "khop_vai_x": 0.275, "khuyu_x": 0.345, "co_tay_x": 0.365,
           "nam_tay_r": 0.068, "chan": 0.12, "khe_chan": 0.02, "giay": 0.11},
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
    # vai tròn rủ: một đường cong liền từ chân cổ qua đầu vai xuống mép ngoài cánh tay, không có góc
    slope = bezier(neck, (neck[0] + 0.10 * H, neck[1] + 0.02 * H), (sh[0] - 0.02 * H, sh[1] - 0.15 * H), sh, 24)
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
        knee = cy(DOC["goi"])
        kc = CX + s * (n["khe_chan"] + n["chan"] * 0.95) * H
        ac = CX + s * (n["khe_chan"] + n["chan"] * 0.85) * H
        d.polygon([(xi, crotch - 0.05 * H), (CX + s * n["hong"] * H, crotch - 0.10 * H),
                   (kc + s * n["chan"] * 0.85 * H, knee), (ac + s * n["chan"] * 0.6 * H, ankle),
                   (ac - s * n["chan"] * 0.6 * H, ankle), (kc - s * n["chan"] * 0.85 * H, knee), (xi, crotch)], fill=GREY)
        gx = CX + s * (n["khe_chan"] + n["chan"]) * H + s * 0.01 * H
        g = n["giay"] * H
        gx = ac + s * 0.02 * H
        d.rounded_rectangle([gx - g, ankle - 0.02 * H, gx + g, sole], radius=0.045 * H, fill=GREY_D)
    # cổ ngắn sau đầu
    d.polygon([(CX - n["co"] * H, CHIN_Y - 0.12 * H), (CX + n["co"] * H, CHIN_Y - 0.12 * H),
               (CX + n["co"] * H, cy(DOC["co"]) + 0.02 * H), (CX - n["co"] * H, cy(DOC["co"]) + 0.02 * H)], fill=GREY_D)
    d.polygon(body_polygon(n), fill=GREY)
    # tay: một đốt chéo ra ngoài, nối liền dốc vai, nắm tay tròn
    for s in (-1, 1):
        sh = (CX + s * n["khop_vai_x"] * H, cy(DOC["vai"]) - 0.01 * H)
        el = (CX + s * n["khuyu_x"] * H, cy(DOC["khuyu"]))
        wr = (CX + s * n["co_tay_x"] * H, cy(DOC["co_tay"]))
        limb(d, sh, el, n["tay_tren"] * H, n["tay_duoi"] * H)
        limb(d, el, wr, n["tay_duoi"] * H, n["tay_duoi"] * 0.8 * H)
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
    for y in range(int(cy(0.15)), int(cy(0.95))):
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
             "hong": "đáy quần 0,82H", "de": "đế 1,60H"}
    for k, label in names.items():
        y = marks[k]
        d.line([(60, y), (W - 60, y)], fill=LINE[k] + (255,), width=2)
        d.text((W - 60, y - 30), label, font=f, fill=LINE[k] + (255,), anchor="ra")
    d.line([(90, SKULL_Y), (90, marks["cam"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (SKULL_Y + marks["cam"]) / 2), "1 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.line([(90, marks["cam"]), (90, marks["de"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (marks["cam"] + marks["de"]) / 2), "1,60 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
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
    for sex, title in (("nam", "T1 · nam"), ("nu", "T1 · nữ")):
        img, marks, so_do = build(sex)
        img.save(OUT / f"khung-xuong-T1-{sex}.png")
        g = guide(img, marks, title)
        g.save(OUT / f"khung-xuong-T1-{sex}-guide.png")
        data[sex] = so_do
        tiles.append((sex, img, g))
    # tờ so sánh: Phi công trong trận (quỳ, nằm) cùng H | P2 nam | P2 nữ | S2b (bỏ) | P1 (bỏ)
    sheet_tiles = []
    atlas = HERE.parents[3] / "art/equipment/outfit_male_pilot_battle.png"
    if atlas.exists():
        src = Image.open(atlas).convert("RGBA")
        k = H / 193.0
        t = Image.new("RGBA", (W, HGT), (238, 240, 245, 255))
        kneel = src.crop((40, 90, 360, 600))
        kneel = kneel.resize((round(kneel.width * k), round(kneel.height * k)), Image.LANCZOS)
        t.alpha_composite(kneel, (round(CX - kneel.width / 2), round(CHIN_Y - (333 - 90) * k)))
        dd = ImageDraw.Draw(t)
        for key, col in (("so", "so"), ("cam", "cam"), ("eo", "tay")):
            y = SKULL_Y if key == "so" else (CHIN_Y if key == "cam" else cy(DOC["eo"]))
            dd.line([(40, y), (W - 40, y)], fill=LINE[col] + (255,), width=2)
        dd.text((60, 40), "Phi công trong trận (mốc)", font=font(40), fill=(30, 30, 40, 255))
        dd.text((60, HGT - 90), "quỳ, cùng H · đường: sọ, cằm, eo 0,62H · dáng nằm: cằm→đế ~1,69H", font=font(26), fill=(60, 60, 70, 255))
        sheet_tiles.append(t)
    sheet_tiles += [tiles[0][2], tiles[1][2]]
    sw, sh = W // 2, HGT // 2
    sheet = Image.new("RGBA", (len(sheet_tiles) * sw, sh + 60), (24, 30, 42, 255))
    for i, t in enumerate(sheet_tiles):
        sheet.alpha_composite(t.resize((sw, sh), Image.LANCZOS), (i * sw, 60))
    ImageDraw.Draw(sheet).text((20, 14), "Khung T1 theo thân Phi công trong trận · cùng H · cằm tới đế 1,60H, vai dốc liền vào tay",
                               font=font(26), fill=(240, 240, 240, 255))
    sheet.save(OUT / "so-sanh-T1.png")
    (OUT / "so-do-T1.json").write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    print("đã ghi", OUT, {k: v["rong_ca_tay_theo_H"] for k, v in data.items()})


if __name__ == "__main__":
    main()
