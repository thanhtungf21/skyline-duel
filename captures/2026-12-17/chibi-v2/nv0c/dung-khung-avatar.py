"""SD-11 · MB-22 · NV0c: skeleton chính diện avatar A1, dựng từ hai bản phác NV0c đã duyệt (2026-12-17).

Nguồn: out/nv0c/phac-chinh-dien-{nam,nu}.png (1200 × 1800, sọ y 200, cằm y 700, H = 500 px).
Người dùng duyệt cả hai bản và giao Claude chuẩn hóa chiều cao: bản nữ cao hơn nam 0,10H (đế 1,82H so với 1,72H),
nhưng nam và nữ dùng chung một thân (MB-6). A1 lấy **mốc dọc của bản nam cho cả hai giới**. Nữ chỉ khác bề ngang.

Thân trong bản phác mặc bomber phồng và quần túi rộng. A1 là thân dưới lớp đồ mỏng (áo phông, short, váy): bề ngang
đo trên bản phác rồi trừ độ phồng của vải. Khớp xương (vai, khuỷu, cổ tay, hông, gối, cổ chân) giữ đúng vị trí trên
bản phác.

Skeleton này chỉ cho avatar chính diện. Thân trong trận xử lý sau.

Chạy: python3 -I dung-khung-avatar.py   (Pillow). Ghi vào khung/ cạnh script.
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
OUT = HERE / "khung"
SRC = HERE.parent / "out" / "nv0c"
W, HGT = 1200, 1800
SS = 2
H = 500.0
CX = W / 2
SKULL_Y = 200.0
CHIN_Y = SKULL_Y + H

# Mốc dọc theo H tính từ cằm, đo trên bản phác nam (dùng chung cho nữ).
DOC = {"day_co": 0.10, "mom_vai": 0.19, "nach": 0.38, "nguc": 0.30, "khuyu": 0.53, "eo": 0.62, "hong": 0.80,
       "co_tay": 0.83, "dau_ngon": 1.06, "day_quan": 0.88, "goi": 1.19, "co_chan": 1.50, "de": 1.72}

# Nửa bề ngang theo H, thân dưới lớp đồ mỏng. Khớp x đo trên bản phác.
NGANG = {
    "nam": {"co": 0.08, "mom_vai_x": 0.30, "vai_ngoai": 0.37, "nguc": 0.25, "eo": 0.22, "hong": 0.27,
            "khuyu_x": 0.40, "co_tay_x": 0.42, "tay_tren": 0.15, "cang_tay": 0.12, "co_tay": 0.085,
            "ban_tay_rong": 0.13, "hong_x": 0.135, "goi_x": 0.16, "co_chan_x": 0.175,
            "dui": 0.28, "goi": 0.19, "bap_chan": 0.19, "co_chan": 0.11, "ban_chan_rong": 0.23},
    "nu": {"co": 0.07, "mom_vai_x": 0.28, "vai_ngoai": 0.345, "nguc": 0.23, "eo": 0.19, "hong": 0.28,
           "khuyu_x": 0.38, "co_tay_x": 0.41, "tay_tren": 0.13, "cang_tay": 0.105, "co_tay": 0.075,
           "ban_tay_rong": 0.12, "hong_x": 0.135, "goi_x": 0.155, "co_chan_x": 0.17,
           "dui": 0.28, "goi": 0.18, "bap_chan": 0.18, "co_chan": 0.10, "ban_chan_rong": 0.21},
}

# Đầu mặt B, đo trên bản phác (vùng da dưới mũ).
HEAD = {"rong": 0.86, "ma_y": 0.72, "cam_rong": 0.28, "mat_y": 0.70, "mat_cach": 0.35, "tai_y": 0.72,
        "tai_rong": 0.10, "tai_cao": 0.17}

GREY = (150, 150, 158, 255)
GREY_D = (112, 112, 122, 255)
BONE = (220, 60, 60, 255)
JOINT = (255, 255, 255, 255)
LINE = {"so": (80, 200, 255), "mat": (255, 210, 60), "cam": (255, 90, 90), "vai": (255, 140, 40),
        "eo": (90, 200, 220), "day_quan": (190, 120, 255), "goi": (120, 160, 255), "de": (90, 220, 120)}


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


class Pen:
    def __init__(self, img):
        self.d = ImageDraw.Draw(img)

    def polygon(self, pts, fill):
        self.d.polygon([(x * SS, y * SS) for x, y in pts], fill=fill)

    def ellipse(self, box, fill):
        self.d.ellipse([v * SS for v in box], fill=fill)

    def rounded_rectangle(self, box, radius, fill):
        self.d.rounded_rectangle([v * SS for v in box], radius=radius * SS, fill=fill)


def joints(sex):
    """Khớp xương, nửa phải (x > CX) rồi lật. Trả về dict tên → (x, y)."""
    n = NGANG[sex]
    j = {"dinh_so": (CX, SKULL_Y), "tam_dau": (CX, SKULL_Y + 0.5 * H), "cam": (CX, CHIN_Y),
         "day_co": (CX, cy(DOC["day_co"])), "nguc": (CX, cy(DOC["nguc"])), "eo": (CX, cy(DOC["eo"])),
         "chau": (CX, cy(DOC["hong"]))}
    for s, side in ((1, "phai"), (-1, "trai")):
        j[f"vai_{side}"] = (CX + s * n["mom_vai_x"] * H, cy(DOC["mom_vai"]) + 0.03 * H)
        j[f"khuyu_{side}"] = (CX + s * n["khuyu_x"] * H, cy(DOC["khuyu"]))
        j[f"co_tay_{side}"] = (CX + s * n["co_tay_x"] * H, cy(DOC["co_tay"]))
        j[f"dau_ngon_{side}"] = (CX + s * (n["co_tay_x"] - 0.01) * H, cy(DOC["dau_ngon"]))
        j[f"hong_{side}"] = (CX + s * n["hong_x"] * H, cy(DOC["hong"]))
        j[f"goi_{side}"] = (CX + s * n["goi_x"] * H, cy(DOC["goi"]))
        j[f"co_chan_{side}"] = (CX + s * n["co_chan_x"] * H, cy(DOC["co_chan"]))
        j[f"mui_chan_{side}"] = (CX + s * (n["co_chan_x"] + 0.03) * H, cy(DOC["de"]) - 0.02 * H)
    return j


BONES = [("dinh_so", "tam_dau"), ("tam_dau", "cam"), ("cam", "day_co"), ("day_co", "nguc"), ("nguc", "eo"),
         ("eo", "chau")]
for _s in ("phai", "trai"):
    BONES += [("day_co", f"vai_{_s}"), (f"vai_{_s}", f"khuyu_{_s}"), (f"khuyu_{_s}", f"co_tay_{_s}"),
              (f"co_tay_{_s}", f"dau_ngon_{_s}"), ("chau", f"hong_{_s}"), (f"hong_{_s}", f"goi_{_s}"),
              (f"goi_{_s}", f"co_chan_{_s}"), (f"co_chan_{_s}", f"mui_chan_{_s}")]


def head_polygon():
    rx = HEAD["rong"] * H / 2
    cheek = SKULL_Y + HEAD["ma_y"] * H
    top = []
    for i in range(0, 91, 3):
        a = math.radians(90 - i)
        top.append((CX + rx * math.cos(a) ** 0.75, cheek - (cheek - SKULL_Y) * math.sin(a) ** 0.8))
    cw = HEAD["cam_rong"] * H / 2
    jaw = bezier((CX + rx, cheek), (CX + rx, cheek + 0.14 * H), (CX + cw + 0.06 * H, CHIN_Y), (CX, CHIN_Y), 20)
    right = top + jaw[1:]
    return right + [(2 * CX - x, y) for x, y in reversed(right[:-1])]


def torso_polygon(n):
    """Cổ → dốc cơ thang liền → đầu vai tròn → nách → ngực → eo → hông → đáy quần. Không góc vai."""
    neck = (CX + n["co"] * H, cy(DOC["day_co"]) - 0.02 * H)
    acro = (CX + n["mom_vai_x"] * H, cy(DOC["mom_vai"]))
    delt = (CX + n["vai_ngoai"] * H, cy(DOC["mom_vai"]) + 0.09 * H)
    slope = bezier(neck, (neck[0] + 0.08 * H, neck[1] + 0.02 * H), (acro[0] - 0.08 * H, acro[1] - 0.03 * H), acro, 18)
    cap = bezier(acro, (acro[0] + 0.05 * H, acro[1] + 0.0 * H), (delt[0], delt[1] - 0.05 * H), delt, 12)
    pit = (CX + n["nguc"] * H, cy(DOC["nach"]))
    under = bezier(delt, (delt[0] - 0.01 * H, delt[1] + 0.06 * H), (pit[0] + 0.03 * H, pit[1] - 0.04 * H), pit, 10)
    side = bezier(pit, (pit[0], pit[1] + 0.08 * H), (CX + n["eo"] * H, cy(DOC["eo"] - 0.08)),
                  (CX + n["eo"] * H, cy(DOC["eo"])), 12)
    hip = bezier((CX + n["eo"] * H, cy(DOC["eo"])), (CX + n["eo"] * H, cy(DOC["eo"] + 0.08)),
                 (CX + n["hong"] * H, cy(DOC["hong"] - 0.05)), (CX + n["hong"] * H, cy(DOC["hong"])), 12)
    leg_out = CX + (n["hong_x"] + n["dui"] / 2) * H
    crotch = bezier((CX + n["hong"] * H, cy(DOC["hong"])), (leg_out, cy(DOC["hong"] + 0.04)),
                    (leg_out - 0.02 * H, cy(DOC["day_quan"] + 0.04)), (leg_out - 0.04 * H, cy(DOC["day_quan"] + 0.08)), 8)
    crotch += [(CX + 0.02 * H, cy(DOC["day_quan"]) + 0.01 * H)]
    right = [(CX, neck[1])] + slope + cap[1:] + under[1:] + side[1:] + hip[1:] + crotch[1:-1]
    return right + [(2 * CX - x, y) for x, y in reversed(right)]


def limb(d, p0, p1, w0, w1, fill=GREY, cap0=True):
    ang = math.atan2(p1[1] - p0[1], p1[0] - p0[0])
    nx, ny = -math.sin(ang), math.cos(ang)
    d.polygon([(p0[0] + nx * w0 / 2, p0[1] + ny * w0 / 2), (p1[0] + nx * w1 / 2, p1[1] + ny * w1 / 2),
               (p1[0] - nx * w1 / 2, p1[1] - ny * w1 / 2), (p0[0] - nx * w0 / 2, p0[1] - ny * w0 / 2)], fill)
    for p, w in (((p0, w0), (p1, w1)) if cap0 else ((p1, w1),)):
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill)


def build(sex):
    n, j = NGANG[sex], joints(sex)
    big = Image.new("RGBA", (W * SS, HGT * SS), (0, 0, 0, 0))
    d = Pen(big)
    # chân: đùi → gối → bắp → cổ chân, bàn chân chếch nhẹ ra ngoài
    for side, s in (("phai", 1), ("trai", -1)):
        hip, knee, ank = j[f"hong_{side}"], j[f"goi_{side}"], j[f"co_chan_{side}"]
        limb(d, (hip[0], hip[1] - 0.04 * H), knee, n["dui"] * H, n["goi"] * H, cap0=False)
        calf = (knee[0] + s * 0.005 * H, knee[1] + 0.10 * H)
        limb(d, knee, calf, n["goi"] * H, n["bap_chan"] * H)
        limb(d, calf, ank, n["bap_chan"] * H, n["co_chan"] * H)
        fw = n["ban_chan_rong"] * H
        fx = ank[0] + s * 0.02 * H
        sole = cy(DOC["de"])
        cw = n["co_chan"] * H
        d.rounded_rectangle([ank[0] - cw * 0.6, ank[1] - 0.02 * H, ank[0] + cw * 0.6, sole - 0.05 * H], cw * 0.4, GREY_D)
        d.ellipse([fx - fw / 2, sole - 0.13 * H, fx + fw / 2, sole], GREY_D)
    # cổ
    d.polygon([(CX - n["co"] * H, CHIN_Y - 0.12 * H), (CX + n["co"] * H, CHIN_Y - 0.12 * H),
               (CX + n["co"] * H * 1.1, cy(DOC["day_co"])), (CX - n["co"] * H * 1.1, cy(DOC["day_co"]))], GREY_D)
    d.polygon(torso_polygon(n), GREY)
    # tay: hai đốt, khuỷu hơi cong ra ngoài, bàn tay thả, lòng hướng vào đùi
    for side, s in (("phai", 1), ("trai", -1)):
        sh, el, wr, tip = j[f"vai_{side}"], j[f"khuyu_{side}"], j[f"co_tay_{side}"], j[f"dau_ngon_{side}"]
        limb(d, sh, el, n["tay_tren"] * H, n["cang_tay"] * H)
        limb(d, el, wr, n["cang_tay"] * H, n["co_tay"] * 2 * H)
        hw = n["ban_tay_rong"] * H
        d.ellipse([wr[0] - hw / 2, wr[1] - 0.01 * H, wr[0] + hw / 2, wr[1] + 0.15 * H], GREY_D)
        d.ellipse([wr[0] - hw * 0.42, wr[1] + 0.06 * H, wr[0] + hw * 0.42, tip[1]], GREY_D)
        # ngón cái phía trước, hướng vào thân
        tx = wr[0] - s * hw * 0.45
        d.ellipse([tx - 0.03 * H, wr[1] + 0.03 * H, tx + 0.03 * H, wr[1] + 0.12 * H], GREY_D)
    # tai, đầu, mắt
    for s in (-1, 1):
        ex, ey = CX + s * HEAD["rong"] * H / 2, SKULL_Y + HEAD["tai_y"] * H
        tw, th = HEAD["tai_rong"] * H, HEAD["tai_cao"] * H
        d.ellipse([ex - tw / 2, ey - th / 2, ex + tw / 2, ey + th / 2], GREY_D)
    d.polygon(head_polygon(), GREY)
    my = SKULL_Y + HEAD["mat_y"] * H
    for s in (-1, 1):
        mx = CX + s * HEAD["mat_cach"] * H / 2
        d.ellipse([mx - 0.02 * H, my - 0.035 * H, mx + 0.02 * H, my + 0.035 * H], GREY_D)
    img = big.resize((W, HGT), Image.LANCZOS)
    return img, j


def draw_bones(img, j):
    g = img.copy()
    d = ImageDraw.Draw(g)
    for a, b in BONES:
        d.line([j[a], j[b]], fill=BONE, width=5)
    for p in j.values():
        d.ellipse([p[0] - 8, p[1] - 8, p[0] + 8, p[1] + 8], fill=JOINT, outline=BONE, width=3)
    return g


def marks():
    return {"so": SKULL_Y, "mat": SKULL_Y + HEAD["mat_y"] * H, "cam": CHIN_Y, "vai": cy(DOC["mom_vai"]),
            "eo": cy(DOC["eo"]), "day_quan": cy(DOC["day_quan"]), "goi": cy(DOC["goi"]), "de": cy(DOC["de"])}


def guide(img, title):
    g = Image.new("RGBA", img.size, (238, 240, 245, 255))
    g.alpha_composite(img)
    d = ImageDraw.Draw(g)
    f = font(24)
    names = {"so": "đỉnh sọ", "mat": "mắt 0,70H", "cam": "cằm", "vai": "mỏm vai 0,19H", "eo": "eo 0,62H",
             "day_quan": "đáy quần 0,88H", "goi": "gối 1,19H", "de": "đế 1,72H"}
    m = marks()
    for k, label in names.items():
        d.line([(60, m[k]), (W - 60, m[k])], fill=LINE[k] + (255,), width=2)
        d.text((W - 60, m[k] - 30), label, font=f, fill=LINE[k] + (255,), anchor="ra")
    d.line([(90, SKULL_Y), (90, CHIN_Y)], fill=(40, 40, 50, 255), width=4)
    d.text((104, (SKULL_Y + CHIN_Y) / 2), "1 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.line([(90, CHIN_Y), (90, m["de"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (CHIN_Y + m["de"]) / 2), "1,72 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.text((60, 40), title, font=font(40), fill=(30, 30, 40, 255))
    return g


def overlay(sex, skel):
    """Bản phác mờ dưới, skeleton viền đỏ trên: kiểm khớp nằm đúng trong đồ."""
    t = Image.new("RGBA", (W, HGT), (238, 240, 245, 255))
    src = SRC / f"phac-chinh-dien-{sex}.png"
    if src.exists():
        p = Image.open(src).convert("RGBA")
        p.putalpha(p.getchannel("A").point(lambda v: v * 120 // 255))
        t.alpha_composite(p)
    sk = skel.copy()
    sk.putalpha(sk.getchannel("A").point(lambda v: v * 150 // 255))
    t.alpha_composite(sk)
    return t


def main():
    OUT.mkdir(exist_ok=True)
    data, sheet_tiles = {}, []
    for sex, label in (("nam", "nam"), ("nu", "nữ")):
        img, j = build(sex)
        img.save(OUT / f"khung-avatar-A1-{sex}.png")
        bones = draw_bones(img, j)
        bones.save(OUT / f"khung-avatar-A1-{sex}-xuong.png")
        guide(bones, f"A1 · {label}").save(OUT / f"khung-avatar-A1-{sex}-guide.png")
        ov = draw_bones(overlay(sex, img), j)
        ImageDraw.Draw(ov).text((60, 40), f"A1 trên bản phác {label}", font=font(40), fill=(30, 30, 40, 255))
        ov.save(OUT / f"khung-avatar-A1-{sex}-chong-phac.png")
        sheet_tiles += [ov, guide(bones, f"A1 · {label}")]
        data[sex] = {"canvas": [W, HGT], "H_px": H, "tam_x": CX, "so_y": SKULL_Y, "cam_y": CHIN_Y,
                     "moc_y_px": {k: round(v, 1) for k, v in marks().items()},
                     "doc_theo_H_tu_cam": DOC, "ngang_nua_theo_H": NGANG[sex], "dau_theo_H": HEAD,
                     "khop_px": {k: [round(v[0], 1), round(v[1], 1)] for k, v in j.items()}}
    sw, sh = W // 2, HGT // 2
    sheet = Image.new("RGBA", (len(sheet_tiles) * sw, sh + 60), (24, 30, 42, 255))
    for i, t in enumerate(sheet_tiles):
        sheet.alpha_composite(t.resize((sw, sh), Image.LANCZOS), (i * sw, 60))
    ImageDraw.Draw(sheet).text(
        (20, 14), "Skeleton avatar A1 · từ bản phác NV0c đã duyệt · nam nữ chung mốc dọc (đế 1,72H) · thân dưới đồ mỏng",
        font=font(26), fill=(240, 240, 240, 255))
    sheet.save(OUT / "so-sanh-A1.png")
    (OUT / "so-do-A1.json").write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    print("đã ghi", OUT)


if __name__ == "__main__":
    main()
