"""SD-11 · MB-22 · NV0b vòng 2: khung xương chính diện S2b (nam, nữ).

S2 vòng 1 sai phần thân trên: vai là đường ngang phẳng rộng 0,95H, thân hình hộp, cổ bị che,
tay là thanh thẳng cắm vào góc vai. Codex vẽ theo nên vai cứng như ma-nơ-canh.

S2b giữ chiều dài S2 (cằm, đáy quần, đế) và đổi thân trên:
- cổ lộ 0,06H; cơ thang dốc từ cổ xuống đầu vai (không còn đường vai ngang);
- vai tròn (cơ delta), tổng bề ngang 0,76H nam, 0,67H nữ;
- thân thon dần: ngực, eo, hông; nữ eo hẹp hơn, hông bằng nam;
- tay hai đốt có khuỷu ngang eo, buông sát người hơi xòe, cổ tay thon, bàn tay có ngón cái;
- mắt theo mặt B: 0,70H từ đỉnh sọ (người dùng chốt 2026-12-17).

Chạy: python3 dung-khung-xuong-v2.py   (chỉ cần Pillow). Ghi vào khung-v2/ cạnh script.
Đơn vị là H = đỉnh sọ tới cằm. Canvas 1200x1800, H = 580 px, sọ y 200, tâm x 600 (như S2).
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
OUT = HERE / "khung-v2"
W, HGT = 1200, 1800
SS = 2  # vẽ gấp đôi rồi thu nhỏ cho mép mượt
H = 580.0
CX = W / 2
SKULL_Y = 200.0
CHIN_Y = SKULL_Y + H

# Mốc dọc dùng chung (theo H, tính từ cằm), giữ chiều dài S2.
COMMON = {"L": 1.25, "co_lo": 0.06, "dau_vai": 0.13, "khop_vai": 0.185, "nach": 0.27,
          "eo": 0.44, "khuyu": 0.41, "co_tay": 0.57, "day_quan": 0.62}

# Bề ngang theo H (nửa bên, tính từ tâm), trừ khi ghi rõ.
BODY = {
    "nam": {"co": 0.095, "co_day": 0.105, "dau_vai": 0.30, "delta_r": 0.075, "nguc": 0.275,
            "eo": 0.25, "hong": 0.265, "tay_tren": 0.125, "tay_duoi": 0.11, "co_tay_rong": 0.092,
            "khuyu_x": 0.37, "co_tay_x": 0.40, "ban_tay_rong": 0.13, "ban_tay_dai": 0.15,
            "chan_rong": 0.20, "goi_rong": 0.17, "de": 0.27},
    "nu": {"co": 0.085, "co_day": 0.095, "dau_vai": 0.265, "delta_r": 0.065, "nguc": 0.245,
           "eo": 0.215, "hong": 0.26, "tay_tren": 0.11, "tay_duoi": 0.10, "co_tay_rong": 0.082,
           "khuyu_x": 0.335, "co_tay_x": 0.36, "ban_tay_rong": 0.12, "ban_tay_dai": 0.14,
           "chan_rong": 0.19, "goi_rong": 0.155, "de": 0.25},
}

# Đầu theo mặt B: mắt 0,70H, tai dưới mắt, má đầy tới 0,72H rồi thon về cằm.
HEAD = {"rong": 0.92, "mat_y": 0.70, "mat_cach": 0.36, "tai_y": 0.76, "tai_rong": 0.12,
        "tai_cao": 0.19, "ham_y": 0.72, "cam_rong": 0.20}

GREY = (150, 150, 158, 255)
GREY_D = (112, 112, 122, 255)
LINE = {"so": (80, 200, 255), "mat": (255, 210, 60), "cam": (255, 90, 90), "co": (255, 90, 160),
        "vai": (255, 140, 40), "eo": (90, 200, 220), "hong": (190, 120, 255), "de": (90, 220, 120)}


def font(size):
    for p in ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def cy(h):
    """y tuyệt đối từ số đo tính từ cằm."""
    return CHIN_Y + h * H


def bezier(p0, p1, p2, p3, n=24):
    pts = []
    for i in range(n + 1):
        t = i / n
        a, b, c, d = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t ** 2, t ** 3
        pts.append((a * p0[0] + b * p1[0] + c * p2[0] + d * p3[0],
                    a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1]))
    return pts


def mirror(right):
    return right + [(2 * CX - x, y) for x, y in reversed(right)]


def head_polygon():
    rx = HEAD["rong"] * H / 2
    jaw = SKULL_Y + HEAD["ham_y"] * H
    ry = jaw - SKULL_Y
    n_exp = 2.4
    top = []
    for i in range(0, 91, 3):
        a = math.radians(i)
        x = rx * (abs(math.cos(a)) ** (2 / n_exp))
        y = ry * (abs(math.sin(a)) ** (2 / n_exp))
        top.append((CX + x, jaw - y))
    top.reverse()
    cw = HEAD["cam_rong"] * H / 2
    jaw_pts = bezier((CX + rx, jaw), (CX + rx, jaw + 0.12 * H), (CX + cw + 0.06 * H, CHIN_Y),
                     (CX, CHIN_Y + 0.005 * H))
    right = top + jaw_pts[1:]
    return right + [(2 * CX - x, y) for x, y in reversed(right[:-1])]


def torso_polygon(b):
    """Cổ đáy → cơ thang dốc → đầu vai → nách → eo → hông → đáy quần, nửa phải rồi đối xứng."""
    c = COMMON
    neck_base = (CX + b["co_day"] * H, cy(c["co_lo"]) - 0.02 * H)
    acrom = (CX + b["dau_vai"] * H, cy(c["dau_vai"]))
    trap = bezier(neck_base, (neck_base[0] + 0.06 * H, cy(c["co_lo"]) + 0.01 * H),
                  (acrom[0] - 0.08 * H, acrom[1] - 0.035 * H), acrom, 16)
    side = bezier((CX + b["nguc"] * H, cy(c["nach"])),
                  (CX + b["nguc"] * H, cy(c["nach"] + 0.08)),
                  (CX + b["eo"] * H, cy(c["eo"] - 0.06)),
                  (CX + b["eo"] * H, cy(c["eo"])), 16)
    hip = bezier((CX + b["eo"] * H, cy(c["eo"])),
                 (CX + b["eo"] * H, cy(c["eo"] + 0.07)),
                 (CX + b["hong"] * H, cy(c["day_quan"] - 0.10)),
                 (CX + b["hong"] * H, cy(c["day_quan"] - 0.05)), 16)
    bottom = bezier((CX + b["hong"] * H, cy(c["day_quan"] - 0.05)),
                    (CX + b["hong"] * H, cy(c["day_quan"])),
                    (CX + b["hong"] * H * 0.5, cy(c["day_quan"] + 0.01)),
                    (CX, cy(c["day_quan"] + 0.01)), 12)
    right = [(CX, neck_base[1])] + trap + [(CX + (b["dau_vai"] - 0.02) * H, cy(c["nach"] - 0.06))] \
        + side + hip[1:] + bottom[1:]
    return right[:-1] + [right[-1]] + [(2 * CX - x, y) for x, y in reversed(right[1:-1])]


def limb(d, p0, p1, w0, w1, fill):
    """Đốt chi thon: hình thang nối hai đầu tròn."""
    ang = math.atan2(p1[1] - p0[1], p1[0] - p0[0])
    nx, ny = -math.sin(ang), math.cos(ang)
    d.polygon([(p0[0] + nx * w0 / 2, p0[1] + ny * w0 / 2), (p1[0] + nx * w1 / 2, p1[1] + ny * w1 / 2),
               (p1[0] - nx * w1 / 2, p1[1] - ny * w1 / 2), (p0[0] - nx * w0 / 2, p0[1] - ny * w0 / 2)],
              fill=fill)
    for p, w in ((p0, w0), (p1, w1)):
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=fill)


def S(pts):
    if isinstance(pts, tuple):
        return (pts[0] * SS, pts[1] * SS)
    return [(x * SS, y * SS) for x, y in pts]


class Pen:
    """ImageDraw với tọa độ 1x, vẽ lên canvas SS lần."""

    def __init__(self, img):
        self.d = ImageDraw.Draw(img)

    def polygon(self, pts, fill):
        self.d.polygon(S(pts), fill=fill)

    def ellipse(self, box, fill):
        self.d.ellipse([v * SS for v in box], fill=fill)

    def rounded_rectangle(self, box, radius, fill):
        self.d.rounded_rectangle([v * SS for v in box], radius=radius * SS, fill=fill)


def build(sex):
    b, c = BODY[sex], COMMON
    big = Image.new("RGBA", (W * SS, HGT * SS), (0, 0, 0, 0))
    d = Pen(big)
    crotch = cy(c["day_quan"])
    sole = cy(c["L"])
    gap = 0.035 * H
    # chân: đùi → gối → cổ chân, đế giày
    for s in (-1, 1):
        x_in = CX + s * gap / 2
        thigh_out = CX + s * b["hong"] * H
        knee_y = crotch + (sole - crotch) * 0.48
        ankle_y = sole - 0.09 * H
        knee_c = CX + s * (gap / 2 + b["goi_rong"] * H / 2 + 0.005 * H)
        ankle_c = CX + s * (gap / 2 + 0.085 * H)
        d.polygon([(x_in, crotch - 0.06 * H), (CX + s * b["hong"] * H * 0.97, crotch - 0.04 * H),
                   (knee_c + s * b["goi_rong"] * H / 2, knee_y),
                   (ankle_c + s * 0.055 * H, ankle_y), (ankle_c - s * 0.055 * H, ankle_y),
                   (knee_c - s * b["goi_rong"] * H / 2, knee_y), (x_in, crotch)], fill=GREY)
        fw = b["de"] * H
        fx = ankle_c + s * 0.03 * H
        d.rounded_rectangle([fx - fw / 2, sole - 0.11 * H, fx + fw / 2, sole], radius=0.05 * H, fill=GREY_D)
    # cổ (sau đầu, lộ 0,06H dưới cằm)
    nw, nb = b["co"] * H, b["co_day"] * H
    d.polygon([(CX - nw, CHIN_Y - 0.15 * H), (CX + nw, CHIN_Y - 0.15 * H),
               (CX + nb, cy(c["co_lo"]) + 0.01 * H), (CX - nb, cy(c["co_lo"]) + 0.01 * H)], fill=GREY_D)
    d.polygon(torso_polygon(b), fill=GREY)
    # tay: khớp vai → khuỷu → cổ tay, cơ delta tròn trùm đầu vai
    for s in (-1, 1):
        sh = (CX + s * (b["dau_vai"] + 0.005) * H, cy(c["khop_vai"]))
        el = (CX + s * b["khuyu_x"] * H, cy(c["khuyu"]))
        wr = (CX + s * b["co_tay_x"] * H, cy(c["co_tay"]))
        limb(d, sh, el, b["tay_tren"] * H, b["tay_duoi"] * H, GREY)
        limb(d, el, wr, b["tay_duoi"] * H, b["co_tay_rong"] * H, GREY)
        r = b["delta_r"] * H
        dc = (CX + s * (b["dau_vai"] + 0.005) * H, cy(c["khop_vai"]) - 0.005 * H)
        d.ellipse([dc[0] - r, dc[1] - r, dc[0] + r, dc[1] + r], fill=GREY)
        # bàn tay: lòng tay hướng vào đùi, ngón cái phía trước
        hw, hl = b["ban_tay_rong"] * H, b["ban_tay_dai"] * H
        hx = wr[0] + s * 0.005 * H
        d.ellipse([hx - hw / 2, wr[1] - 0.02 * H, hx + hw / 2, wr[1] - 0.02 * H + hl], fill=GREY_D)
        tx = hx - s * hw * 0.42
        d.ellipse([tx - 0.03 * H, wr[1] + 0.01 * H, tx + 0.03 * H, wr[1] + 0.085 * H], fill=GREY_D)
    # tai, đầu, tâm mắt
    for s in (-1, 1):
        ex = CX + s * HEAD["rong"] * H / 2
        ey = SKULL_Y + HEAD["tai_y"] * H
        tw, th = HEAD["tai_rong"] * H, HEAD["tai_cao"] * H
        d.ellipse([ex - tw / 2, ey - th / 2, ex + tw / 2, ey + th / 2], fill=GREY_D)
    d.polygon(head_polygon(), fill=GREY)
    my = SKULL_Y + HEAD["mat_y"] * H
    for s in (-1, 1):
        mx = CX + s * HEAD["mat_cach"] * H / 2
        d.ellipse([mx - 6, my - 6, mx + 6, my + 6], fill=GREY_D)
    img = big.resize((W, HGT), Image.LANCZOS)

    delta_out = (b["dau_vai"] + 0.005 + b["delta_r"]) * H
    marks = {"so": SKULL_Y, "mat": my, "cam": CHIN_Y, "co": cy(c["co_lo"]), "vai": cy(c["dau_vai"]),
             "eo": cy(c["eo"]), "hong": crotch, "de": sole}
    so_do = {
        "canvas": [W, HGT], "H_px": H, "tam_x": CX,
        "dinh_so_y": SKULL_Y, "duong_mat_y": round(my, 1), "cam_y": round(CHIN_Y, 1),
        "day_co_y": round(cy(c["co_lo"]), 1), "dau_vai_y": round(cy(c["dau_vai"]), 1),
        "eo_y": round(cy(c["eo"]), 1), "khuyu_y": round(cy(c["khuyu"]), 1),
        "co_tay_y": round(cy(c["co_tay"]), 1), "day_quan_y": round(crotch, 1), "de_y": round(sole, 1),
        "rong_vai_ngoai_px": round(2 * delta_out, 1),
        "rong_dau_vai_px": round(2 * b["dau_vai"] * H, 1),
        "rong_nguc_px": round(2 * b["nguc"] * H, 1), "rong_eo_px": round(2 * b["eo"] * H, 1),
        "rong_hong_px": round(2 * b["hong"] * H, 1), "rong_co_px": round(2 * b["co"] * H, 1),
        "doc_theo_H_tu_cam": COMMON, "ngang_nua_theo_H": b, "dau_theo_H": HEAD,
        "chieu_cao_ca_nguoi_theo_H": round(1 + c["L"], 2),
    }
    return img, marks, so_do


def guide(img, marks, title):
    g = Image.new("RGBA", img.size, (238, 240, 245, 255))
    g.alpha_composite(img)
    d = ImageDraw.Draw(g)
    f = font(24)
    names = {"so": "đỉnh sọ", "mat": "mắt 0,70H", "cam": "cằm", "co": "đáy cổ", "vai": "đầu vai",
             "eo": "eo · khuỷu", "hong": "đáy quần", "de": "đế giày"}
    for k, label in names.items():
        y = marks[k]
        d.line([(60, y), (W - 60, y)], fill=LINE[k] + (255,), width=2)
        d.text((W - 60, y - 30), label, font=f, fill=LINE[k] + (255,), anchor="ra")
    d.line([(90, SKULL_Y), (90, marks["cam"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (SKULL_Y + marks["cam"]) / 2), "1 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.line([(90, marks["cam"]), (90, marks["de"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (marks["cam"] + marks["de"]) / 2), "1,25 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.text((60, 40), title, font=font(40), fill=(30, 30, 40, 255))
    return g


def tint(img, rgb, alpha):
    a = img.getchannel("A").point(lambda v: v * alpha // 255)
    t = Image.new("RGBA", img.size, rgb + (0,))
    t.putalpha(a)
    return t


def main():
    OUT.mkdir(exist_ok=True)
    data, guides, imgs = {}, {}, {}
    for sex, title in (("nam", "S2b · nam"), ("nu", "S2b · nữ")):
        img, marks, so_do = build(sex)
        img.save(OUT / f"khung-xuong-S2b-{sex}.png")
        g = guide(img, marks, title)
        g.save(OUT / f"khung-xuong-S2b-{sex}-guide.png")
        data[sex] = so_do
        guides[sex], imgs[sex] = g, img

    # tờ so sánh: S2 vòng 1 | S2b nam | S2b nữ | Codex vòng 1 chồng lên S2b nam
    tiles = []
    old = HERE / "khung" / "khung-xuong-S2-guide.png"
    if old.exists():
        t = Image.open(old).convert("RGBA")
        ImageDraw.Draw(t).rectangle([40, 30, 700, 100], fill=(238, 240, 245, 255))
        ImageDraw.Draw(t).text((60, 40), "S2 vòng 1 (sai vai)", font=font(40), fill=(180, 40, 40, 255))
        tiles.append(t)
    tiles += [guides["nam"], guides["nu"]]
    codex = HERE.parent / "out" / "nv0b" / "chinh-dien-nam-phong.png"
    if codex.exists():
        t = Image.new("RGBA", (W, HGT), (238, 240, 245, 255))
        cimg = Image.open(codex).convert("RGBA")
        if cimg.size == (W, HGT):
            t.alpha_composite(tint(cimg, (60, 60, 70), 90))
        t.alpha_composite(tint(imgs["nam"], (255, 120, 40), 110))
        ImageDraw.Draw(t).text((60, 40), "Codex v1 (xám) · S2b (cam)", font=font(36), fill=(30, 30, 40, 255))
        tiles.append(t)
    sheet = Image.new("RGBA", (len(tiles) * W // 2, HGT // 2 + 60), (24, 30, 42, 255))
    for i, t in enumerate(tiles):
        sheet.alpha_composite(t.resize((W // 2, HGT // 2), Image.LANCZOS), (i * W // 2, 60))
    ImageDraw.Draw(sheet).text((20, 14), "NV0b vòng 2 · khung S2b: cổ lộ, vai dốc tròn, thân thon, tay có khuỷu",
                               font=font(28), fill=(240, 240, 240, 255))
    sheet.save(OUT / "so-sanh-S2-S2b.png")
    (OUT / "so-do-S2b.json").write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    print("đã ghi", OUT)


if __name__ == "__main__":
    main()
