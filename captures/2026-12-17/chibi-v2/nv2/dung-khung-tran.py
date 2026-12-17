"""SD-11 · MB-22 · NV2: skeleton trận T3 rút gọn (T3r), dựng từ tỉ lệ NV0d rồi rút cho vừa luật trận (2026-12-17).

Người dùng chốt: thân trận **rút gọn** (giữ đầu, rút thân và chân khoảng 0,6 lần NV0d, tay theo hợp đồng MB-19) để vừa
hitbox 28 × 42 và các mốc đang có, không đổi luật. Giữ **nằm chờ**: 6 dáng.

Người dùng bác concept dáng trận NV0b vòng 2 (bố cục người tệ, méo, không cân đối) và cả T2 đo từ concept đó.
T3 lấy **độ dài xương và bề dày chi** của NV0d (mốc dọc A1, bề ngang `so-do-A1.json` đã khớp NV0d), rồi Claude tự
tạo dáng nhìn ngang quay phải bằng động học thuận. Đầu là đầu ngang trọc mặt B (`out/nv0b-v2/dau-ngang-tron-nam.png`)
đặt tại gốc cổ (700, 1060), cùng H với thân.

Mỗi dáng: góc tuyệt đối từng xương (độ, 0 = sang phải, 90 = xuống), rồi hạ cả hình cho điểm thấp nhất chạm sàn.
Ma-nơ-canh xám: chi xa tô tối, vẽ trước; thân, đầu; chi gần tô sáng, vẽ sau.

Chạy: python3 -I dung-khung-tran.py   (Pillow). Ghi vào khung/ cạnh script.
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
OUT = HERE / "khung"
ROOT = HERE.parent
HEAD_IMG = ROOT / "out" / "nv0b-v2" / "dau-ngang-tron-nam.png"
NV0D = ROOT / "out" / "nv0d" / "chinh-dien-nam-ao-phong.png"
HEAD_NECK, HEAD_H = (700, 1060), 732.0

# Xương T3 đầy đủ theo NV0d (H = 500 px: cổ 750, vai 810, khuỷu 965, cổ tay 1115, hông 1100, gối 1295, cổ chân 1450).
L_NV0D = {"co": 0.10, "than": 0.70, "dui": 0.39, "cang_chan": 0.31, "ban_chan": 0.36}
K = 0.6  # hệ số rút thân, cổ, chân cho trận
# T3r: thân, cổ, chân = NV0d × K; tay theo hợp đồng MB-19 (bắp 0,19H, cẳng 0,21H, nắm 0,29H, tay áo 0,14H).
L = {"co": 0.06, "than": 0.42, "vai": 0.07, "bap_tay": 0.19, "cang_tay": 0.21, "ban_tay": 0.24,
     "dui": 0.24, "cang_chan": 0.19, "ban_chan": 0.26}
# Bề dày (đường kính) theo H, đầu và cuối xương. Rút ít hơn chiều dài để chi chắc, kiểu chibi trận.
W = {"than": (0.36, 0.38), "co": (0.14, 0.14), "bap_tay": (0.14, 0.13), "cang_tay": (0.13, 0.12),
     "dui": (0.22, 0.17), "cang_chan": (0.16, 0.12)}
NAM = 0.29  # đường kính nắm tay (MB-19)
GIAY = (0.30, 0.16)  # dài, cao giày
HITBOX_H = 42 / 33  # trần hitbox theo H (FIGHTER_SIZE 28 × 42, H = 33 đv)

# Dáng: góc tuyệt đối (độ). "than" là hướng hông → đáy cổ, "co" là hướng đáy cổ → gốc cổ, "dau" là độ nghiêng đầu
# so với thẳng đứng (dương = cúi cằm). Đầu không xoay theo thân: nằm sấp thì cổ ngửa lên, mặt vẫn nhìn tới.
# tay: (bắp tay, cẳng tay, bàn tay); chan: (đùi, cẳng chân, bàn chân).
POSES = {
    "nam_cho": {"ten": "1 · Nằm chờ (chống cằm)", "than": -6, "co": -40, "dau": 0,
                "tay_g": (60, -80, -70), "tay_x": (66, -75, -70),
                "chan_g": (133, 230, 150), "chan_x": (135, 180, 160)},
    "bo_a": {"ten": "2 · Bò A", "than": -8, "co": -45, "dau": 0,
             "tay_g": (35, 15, 10), "tay_x": (100, 10, 0),
             "chan_g": (100, 185, 160), "chan_x": (150, 200, 150)},
    "bo_b": {"ten": "3 · Bò B", "than": -8, "co": -45, "dau": 0,
             "tay_g": (100, 10, 0), "tay_x": (35, 15, 10),
             "chan_g": (150, 200, 150), "chan_x": (100, 185, 160)},
    "nam_cam": {"ten": "4 · Nằm cầm (thân không tay)", "than": -6, "co": -45, "dau": -4,
                "tay_g": (95, -20, -10), "tay_x": (100, -25, -10),
                "chan_g": (130, 180, 160), "chan_x": (132, 182, 160)},
    "nua": {"ten": "5 · Nửa (ném, lấy đà)", "than": -50, "co": -75, "dau": 0,
            "tay_g": (-150, -110, -90), "tay_x": (70, 20, 20),
            "chan_g": (130, 180, 180), "chan_x": (136, 182, 180)},
    "quy": {"ten": "6 · Quỳ (ném)", "than": -88, "co": -90, "dau": 0,
            "tay_g": (-160, -120, -100), "tay_x": (75, 30, 30),
            "chan_g": (90, 180, 180), "chan_x": (94, 180, 180)},
}
# Tay vẽ liền thân ở dáng 1–3. Dáng 4–6 thân không tay, tay là lớp MB-19 (tay trên tờ chỉ để thấy vị trí).
TAY_LIEN = {"nam_cho", "bo_a", "bo_b"}
ORDER = ["nam_cho", "bo_a", "bo_b", "nam_cam", "nua", "quy"]

GREY_N = (178, 180, 188, 255)
GREY_F = (118, 120, 130, 255)
LINE = (40, 40, 48, 255)
BONE = (255, 150, 40, 255)
BONE_F = (90, 170, 255, 255)


def font(size):
    for p in ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def step(p, ang, ln):
    r = math.radians(ang)
    return (p[0] + ln * math.cos(r), p[1] + ln * math.sin(r))


def fk(pose):
    """Khớp theo H, gốc tại hông (0, 0)."""
    k = {"hong": (0.0, 0.0)}
    k["co"] = step(k["hong"], pose["than"], L["than"])
    k["goc_co"] = step(k["co"], pose["co"], L["co"])
    perp = pose["than"] + 90  # vai thấp hơn đáy cổ, dọc theo thân
    for s in ("g", "x"):
        a1, a2, a3 = pose[f"tay_{s}"]
        k[f"vai_{s}"] = step(k["co"], perp, L["vai"])
        k[f"khuyu_{s}"] = step(k[f"vai_{s}"], a1, L["bap_tay"])
        k[f"co_tay_{s}"] = step(k[f"khuyu_{s}"], a2, L["cang_tay"])
        k[f"nam_{s}"] = step(k[f"co_tay_{s}"], a3, L["ban_tay"] * 0.5)
        b1, b2, b3 = pose[f"chan_{s}"]
        k[f"goi_{s}"] = step(k["hong"], b1, L["dui"])
        k[f"co_chan_{s}"] = step(k[f"goi_{s}"], b2, L["cang_chan"])
        k[f"mui_{s}"] = step(k[f"co_chan_{s}"], b3, L["ban_chan"])
    return k


def capsule(d, a, b, wa, wb, fill):
    ang = math.atan2(b[1] - a[1], b[0] - a[0]) + math.pi / 2
    ca, sa = math.cos(ang), math.sin(ang)
    poly = [(a[0] + ca * wa / 2, a[1] + sa * wa / 2), (b[0] + ca * wb / 2, b[1] + sa * wb / 2),
            (b[0] - ca * wb / 2, b[1] - sa * wb / 2), (a[0] - ca * wa / 2, a[1] - sa * wa / 2)]
    for p, w in ((a, wa), (b, wb)):
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=fill, outline=LINE, width=2)
    d.polygon(poly, fill=fill)
    d.line([poly[0], poly[1]], fill=LINE, width=2)
    d.line([poly[2], poly[3]], fill=LINE, width=2)


class Figure:
    def __init__(self, key, h):
        self.key, self.h = key, h
        self.pose = POSES[key]
        self.k = {n: (v[0] * h, v[1] * h) for n, v in fk(self.pose).items()}

    def bottom(self):
        """Điểm thấp nhất gồm bề dày chi và giày."""
        h, k = self.h, self.k
        lows = [k["hong"][1] + W["than"][0] * h / 2, k["co"][1] + W["than"][1] * h / 2]
        for s in ("g", "x"):
            lows += [k[f"goi_{s}"][1] + W["dui"][1] * h / 2, k[f"co_chan_{s}"][1] + GIAY[1] * h / 2,
                     k[f"mui_{s}"][1] + GIAY[1] * h * 0.4, k[f"nam_{s}"][1] + NAM * h / 2,
                     k[f"khuyu_{s}"][1] + W["bap_tay"][1] * h / 2]
        return max(lows)

    def draw(self, img, ox, ground, head, bones=True):
        h = self.h
        dy = ground - self.bottom()
        P = {n: (v[0] + ox, v[1] + dy) for n, v in self.k.items()}
        d = ImageDraw.Draw(img)

        def leg(s, fill):
            capsule(d, P["hong"], P[f"goi_{s}"], *[w * h for w in W["dui"]], fill)
            capsule(d, P[f"goi_{s}"], P[f"co_chan_{s}"], *[w * h for w in W["cang_chan"]], fill)
            a, b = P[f"co_chan_{s}"], P[f"mui_{s}"]
            tip = (a[0] + (b[0] - a[0]) * 0.8, a[1] + (b[1] - a[1]) * 0.8)
            capsule(d, a, tip, GIAY[1] * h, GIAY[1] * h * 0.8, fill)

        def arm(s, fill):
            capsule(d, P[f"vai_{s}"], P[f"khuyu_{s}"], *[w * h for w in W["bap_tay"]], fill)
            capsule(d, P[f"khuyu_{s}"], P[f"co_tay_{s}"], *[w * h for w in W["cang_tay"]], fill)
            c, r = P[f"nam_{s}"], NAM * h / 2
            d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], fill=fill, outline=LINE, width=2)

        arm("x", GREY_F)
        leg("x", GREY_F)
        capsule(d, P["hong"], P["co"], *[w * h for w in W["than"]], GREY_N)
        capsule(d, P["co"], P["goc_co"], *[w * h for w in W["co"]], GREY_N)
        # Đầu ngang trọc: gốc cổ (700, 1060) trùng khớp goc_co, nghiêng theo cổ.
        sc = h / HEAD_H
        hi = head.resize((int(head.width * sc), int(head.height * sc)), Image.LANCZOS)
        tilt = self.pose["dau"]
        nx, ny = HEAD_NECK[0] * sc, HEAD_NECK[1] * sc
        if abs(tilt) > 0.5:
            hi = hi.rotate(-tilt, resample=Image.BICUBIC, center=(nx, ny))
        img.alpha_composite(hi, (int(P["goc_co"][0] - nx), int(P["goc_co"][1] - ny)))
        leg("g", GREY_N)
        arm("g", GREY_N)
        if bones:
            seq = [("hong", "co"), ("co", "goc_co")]
            for s in ("x", "g"):
                seq += [("co", f"vai_{s}"), (f"vai_{s}", f"khuyu_{s}"), (f"khuyu_{s}", f"co_tay_{s}"),
                        (f"co_tay_{s}", f"nam_{s}"), ("hong", f"goi_{s}"), (f"goi_{s}", f"co_chan_{s}"),
                        (f"co_chan_{s}", f"mui_{s}")]
            for a, b in seq:
                col = BONE_F if a.endswith("_x") or b.endswith("_x") else BONE
                d.line([P[a], P[b]], fill=col, width=3)
            for p in P.values():
                d.ellipse([p[0] - 4, p[1] - 4, p[0] + 4, p[1] + 4], fill=(255, 255, 255, 255), outline=LINE)
        return P


def ceiling(d, x0, x1, ground, h):
    y = ground - HITBOX_H * h
    for x in range(int(x0), int(x1), 18):
        d.line([(x, y), (x + 9, y)], fill=(255, 90, 90, 220), width=2)
    return y


def check(fig, h):
    """Đỉnh đầu và gốc cổ so với sàn, theo H."""
    dy = -fig.bottom()
    neck = fig.k["goc_co"][1] + dy
    sc = h / HEAD_H
    crown = neck + (366 - HEAD_NECK[1]) * sc
    return round(-neck / h, 2), round(-crown / h, 2)


def sheet():
    h = 150
    head = Image.open(HEAD_IMG).convert("RGBA")
    cols, cell_w, cell_h, rows = 4, 620, 430, 2
    img = Image.new("RGBA", (cols * cell_w + 40, rows * cell_h + 200), (24, 30, 42, 255))
    d = ImageDraw.Draw(img)
    f, fs, fx = font(32), font(22), font(18)
    d.text((24, 14), "NV2 · Skeleton trận T3r: đầu giữ nguyên, thân và chân 0,6 × NV0d, tay theo MB-19",
           font=f, fill=(255, 214, 120))
    joints, checks = {}, {}
    for i, key in enumerate(ORDER):
        r, c = divmod(i, cols)
        x0, y0 = 20 + c * cell_w, 80 + r * cell_h
        d.rounded_rectangle([x0, y0, x0 + cell_w - 20, y0 + cell_h - 20], 14, fill=(32, 40, 56, 255))
        ground = y0 + cell_h - 70
        d.line([(x0 + 10, ground), (x0 + cell_w - 30, ground)], fill=(90, 220, 120, 200), width=2)
        ceiling(d, x0 + 10, x0 + cell_w - 30, ground, h)
        fig = Figure(key, h)
        xs = [v[0] for v in fig.k.values()]
        ox = x0 + (cell_w - 20) / 2 - (min(xs) + max(xs)) / 2
        P = fig.draw(img, ox, ground, head)
        d = ImageDraw.Draw(img)
        neck, crown = check(fig, h)
        checks[key] = {"goc_co_H": neck, "dinh_dau_H": crown}
        tag = "tay liền thân" if key in TAY_LIEN else "thân không tay, tay MB-19"
        d.text((x0 + 16, y0 + 10), POSES[key]["ten"], font=fs, fill=(255, 214, 120))
        d.text((x0 + 16, y0 + 40), f"{tag} · đỉnh đầu {crown:.2f}H · gốc cổ {neck:.2f}H", font=fx,
               fill=(200, 208, 220))
        joints[key] = {n: [round((p[0] - P["hong"][0]) / h, 3), round((p[1] - ground) / h, 3)] for n, p in P.items()}
    # Ô đối chiếu: NV0d cùng H.
    x0, y0 = 20 + 2 * cell_w, 80 + cell_h
    d.rounded_rectangle([x0, y0, x0 + 2 * cell_w - 20, y0 + cell_h - 20], 14, fill=(32, 40, 56, 255))
    av = Image.open(NV0D).convert("RGBA")
    sc = h * 0.62 / 500.0
    a2 = av.resize((int(av.width * sc), int(av.height * sc)), Image.LANCZOS)
    ground = y0 + cell_h - 70
    img.alpha_composite(a2, (int(x0 + 150 - 600 * sc), int(ground - 1560 * sc)))
    d = ImageDraw.Draw(img)
    d.text((x0 + 16, y0 + 10), "Đối chiếu: avatar NV0d (thu nhỏ)", font=fs, fill=(255, 214, 120))
    notes = [
        "Xương T3r theo H (H = đỉnh sọ tới cằm):",
        "thân 0,42 · cổ 0,06 · đùi 0,24 · cẳng chân 0,19 · giày 0,30",
        "bắp tay 0,19 · cẳng tay 0,21 · nắm 0,29 · tay áo 0,14 (MB-19)",
        "Vạch đỏ đứt: trần hitbox 42 đv = 1,27H. Vạch xanh: sàn.",
        "MB-21: gốc cổ quỳ 0,75H, nửa 0,62H tính từ gối.",
        "Cam: tay chân gần · Lam: tay chân xa.",
    ]
    for j, t in enumerate(notes):
        d.text((x0 + 320, y0 + 60 + j * 32), t, font=fs if j == 0 else fx, fill=(220, 226, 236))
    return img, joints, checks


def guides(head):
    """Mỗi dáng một khung vẽ cho Codex: ma-nơ-canh (không xương) và bản có khớp, H = 300 px, sàn y 700."""
    h, size, ground = 300, (1400, 800), 700
    out = {}
    for key in ORDER:
        fig = Figure(key, h)
        xs = [v[0] for v in fig.k.values()]
        ox = size[0] / 2 - (min(xs) + max(xs)) / 2
        for bones, suffix in ((False, ""), (True, "-guide")):
            img = Image.new("RGBA", size, (0, 0, 0, 0) if not bones else (40, 44, 54, 255))
            P = fig.draw(img, ox, ground, head, bones=bones)
            if bones:
                d = ImageDraw.Draw(img)
                d.line([(0, ground), (size[0], ground)], fill=(90, 220, 120, 255), width=2)
                ceiling(d, 0, size[0], ground, h)
                fs = font(18)
                for n, pt in P.items():
                    d.text((pt[0] + 6, pt[1] - 22), n, font=fs, fill=(255, 255, 255, 255))
            img.save(OUT / f"khung-tran-{key}{suffix}.png")
        out[key] = {n: [round(v[0], 1), round(v[1], 1)] for n, v in P.items()}
    return out


def main():
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob("t3-*.png"):
        old.unlink()
    img, joints, checks = sheet()
    img.convert("RGB").save(OUT / "t3r-dang-tran.png")
    head = Image.open(HEAD_IMG).convert("RGBA")
    px = guides(head)
    data = {"don_vi": "H = đỉnh sọ tới cằm; tọa độ theo H, gốc x tại hông, gốc y tại sàn, y xuống, quay phải",
            "he_so_rut": K, "xuong_nv0d": L_NV0D, "xuong": L, "be_day": W, "nam_tay": NAM, "giay": GIAY,
            "tran_hitbox_H": round(HITBOX_H, 3), "kiem": checks,
            "dang": {k: {kk: vv for kk, vv in v.items() if kk != "ten"} for k, v in POSES.items()},
            "khop_H": joints,
            "khung_ve": {"kich_thuoc": [1400, 800], "H_px": 300, "san_y": 700, "khop_px": px}}
    (OUT / "so-do-T3r.json").write_text(json.dumps(data, ensure_ascii=False, indent=1))
    print(json.dumps(checks, ensure_ascii=False))


if __name__ == "__main__":
    main()
