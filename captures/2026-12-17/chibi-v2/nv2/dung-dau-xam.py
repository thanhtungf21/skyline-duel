"""Đầu xám theo concept trận B, ghép lên 12 thân NV2a để duyệt tỉ lệ (thay đầu tạm NV0b v2).

Hình đầu đo từ concept `out/nv0/dang-tran-nam-B.png` dáng quỳ chờ (SK1: sọ (193,142), cằm (249,340),
tròng (265,277), cổ (230,347), H = 198 px), chuẩn hóa theo H, gốc tại cổ. Đầu vẽ trên khung đầu ngang
1479 × 1464, H = 732, cổ (700, 1060) như `face_side_reference` để ghép cùng cách với khung T3r.
Chạy: python3 -I dung-dau-xam.py
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = HERE / "dau-concept"
OUT.mkdir(exist_ok=True)
T3R = json.loads((HERE / "khung" / "so-do-T3r.json").read_text())
KHOP = T3R["khung_ve"]["khop_px"]
H_BUILD = T3R["khung_ve"]["H_px"]  # 300
SAN_Y = T3R["khung_ve"]["san_y"]  # 700
TILT = {"nam_cho": 0, "bo_a": 0, "bo_b": 0, "nam_cam": -4, "nua": 0, "quy": 0}
POSES = ["nam_cho", "bo_a", "bo_b", "nam_cam", "nua", "quy"]
TEN = {"nam_cho": "Nằm chờ", "bo_a": "Bò A", "bo_b": "Bò B", "nam_cam": "Nằm cầm", "nua": "Nửa", "quy": "Quỳ"}

CANVAS, H, NECK = (1479, 1464), 732.0, (700, 1060)
SS = 2  # siêu lấy mẫu

# Đường bao đầu theo H, gốc tại cổ, y xuống, quay phải (đo từ concept quỳ chờ).
OUTLINE = [(-0.18, -1.035), (0.02, -1.00), (0.18, -0.93), (0.29, -0.79), (0.34, -0.64), (0.37, -0.47),
           (0.38, -0.33), (0.36, -0.22), (0.30, -0.12), (0.20, -0.05), (0.09, -0.02), (-0.06, -0.01),
           (-0.25, -0.06), (-0.43, -0.15), (-0.57, -0.29), (-0.65, -0.46), (-0.65, -0.63), (-0.58, -0.80),
           (-0.45, -0.93), (-0.32, -1.00)]
EYE = (0.18, -0.354)
GREY, SHADE, LINE, MARK = (138, 142, 150, 255), (112, 116, 124, 255), (46, 49, 56, 255), (40, 43, 50, 255)


def catmull(pts, n=16):
    out = []
    m = len(pts)
    for i in range(m):
        p0, p1, p2, p3 = pts[i - 1], pts[i], pts[(i + 1) % m], pts[(i + 2) % m]
        for t in (j / n for j in range(n)):
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * (2 * p1[k] + (-p0[k] + p2[k]) * t + (2 * p0[k] - 5 * p1[k] + 4 * p2[k] - p3[k]) * t2
                                    + (-p0[k] + 3 * p1[k] - 3 * p2[k] + p3[k]) * t3) for k in (0, 1)))
    return out


def head_image():
    w, h = CANVAS[0] * SS, CANVAS[1] * SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    def P(x, y):
        return ((NECK[0] + x * H) * SS, (NECK[1] + y * H) * SS)

    lw = int(14 * SS)
    # Cuống cổ ngắn chui xuống thân (thân NV2a có da chồng 16 px dựng).
    c = P(-0.08, 0.03)
    r = 0.12 * H * SS
    d.ellipse([c[0] - r, c[1] - r * 0.7, c[0] + r, c[1] + r * 0.7], fill=SHADE)
    shape = [P(*p) for p in catmull(OUTLINE)]
    d.polygon(shape, fill=GREY)
    d.line(shape + [shape[0]], fill=LINE, width=lw, joint="curve")
    # Tai.
    e = P(-0.20, -0.30)
    ew, eh = 0.065 * H * SS, 0.10 * H * SS
    d.ellipse([e[0] - ew, e[1] - eh, e[0] + ew, e[1] + eh], fill=SHADE)
    d.arc([e[0] - ew, e[1] - eh, e[0] + ew, e[1] + eh], 200, 520, fill=LINE, width=int(8 * SS))
    # Mắt, mày, miệng: chỉ để đọc hướng nhìn.
    m = P(*EYE)
    d.ellipse([m[0] - 0.06 * H * SS, m[1] - 0.10 * H * SS, m[0] + 0.06 * H * SS, m[1] + 0.10 * H * SS], fill=MARK)
    b0, b1 = P(0.10, -0.50), P(0.28, -0.52)
    d.line([b0, b1], fill=MARK, width=int(12 * SS))
    k0, k1 = P(0.22, -0.15), P(0.29, -0.16)
    d.line([k0, k1], fill=MARK, width=int(9 * SS))
    return img.resize(CANVAS, Image.LANCZOS)


def place(body, head, pose):
    sc = H_BUILD / H
    hi = head.resize((round(head.width * sc), round(head.height * sc)), Image.LANCZOS)
    nx, ny = NECK[0] * sc, NECK[1] * sc
    if TILT[pose]:
        hi = hi.rotate(-TILT[pose], resample=Image.BICUBIC, center=(nx, ny))
    gx, gy = KHOP[pose]["goc_co"]
    out = body.copy()
    out.alpha_composite(hi, (round(gx - nx), round(gy - ny)))
    return out


def font(size):
    for f in ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if Path(f).exists():
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()


def main():
    head = head_image()
    head.save(OUT / "dau-xam.png")
    s = H_BUILD / 33.002  # px dựng mỗi đơn vị trận
    stats, ghep = {}, {}
    for p in POSES:
        for g in ("nam", "nu"):
            body = Image.open(ROOT / "out" / "nv2" / f"than-{p}-{g}.png").convert("RGBA")
            im = place(body, head, p)
            im.save(OUT / f"ghep-{p}-{g}.png")
            ghep[(p, g)] = im
            bb = im.getchannel("A").point(lambda a: 255 if a >= 128 else 0).getbbox()
            hx = KHOP[p]["hong"][0]
            stats[f"{p}-{g}"] = {"x_dv": [round((bb[0] - hx) / s, 1), round((bb[2] - hx) / s, 1)],
                                 "cao_dv": round((SAN_Y - bb[1]) / s, 1),
                                 "vuot_tran_dv": round(max(0, (SAN_Y - bb[1]) / s - 42), 1)}
    (OUT / "so-do.json").write_text(json.dumps(stats, ensure_ascii=False, indent=1))

    # Tờ duyệt: 6 dáng × 2 giới, hitbox gốc tại hông.
    W, HH = 70, 68
    cw = 420
    f = cw / (W * s)
    chh = int(HH * s * f) + 34
    sheet = Image.new("RGBA", (cw * 6, chh * 2 + 70), (24, 30, 42, 255))
    d = ImageDraw.Draw(sheet)
    d.text((14, 12), "NV2a + đầu xám theo concept trận B (thay đầu tạm NV0b v2)", font=font(26), fill=(255, 224, 150))
    d.text((14, 44), "Đỏ: hitbox 28 × 42 gốc tại hông · vàng: trần 42 · xanh: sàn · lưới 10 đơn vị trận",
           font=font(17), fill=(200, 206, 220))
    for i, p in enumerate(POSES):
        hx = KHOP[p]["hong"][0]
        for j, g in enumerate(("nam", "nu")):
            x0, y0 = hx - 30 * s, SAN_Y - (HH - 4) * s
            im = ghep[(p, g)].crop((int(x0), int(y0), int(x0 + W * s), int(y0 + HH * s)))
            im = im.resize((cw, int(HH * s * f)), Image.LANCZOS)
            cell = Image.new("RGBA", (cw, chh), (38, 46, 62, 255))
            dd = ImageDraw.Draw(cell)
            gx, gy = 30 * s * f, (HH - 4) * s * f + 30
            for v in range(-60, 1, 10):
                dd.line([0, gy + v * s * f, cw, gy + v * s * f], fill=(55, 64, 82))
            cell.alpha_composite(im, (0, 30))
            dd.rectangle([gx - 14 * s * f, gy - 42 * s * f, gx + 14 * s * f, gy], outline=(255, 70, 70), width=2)
            dd.line([0, gy, cw, gy], fill=(80, 200, 255), width=2)
            dd.line([0, gy - 42 * s * f, cw, gy - 42 * s * f], fill=(255, 210, 60), width=1)
            st = stats[f"{p}-{g}"]
            dd.text((8, 6), f"{TEN[p]} · {'Nam' if g == 'nam' else 'Nữ'} · cao {st['cao_dv']}", font=font(17),
                    fill=(240, 240, 240))
            sheet.alpha_composite(cell, (i * cw, 70 + j * chh))
    sheet.convert("RGB").save(OUT / "to-dau-xam.png")

    # Cỡ chơi 1× ở 960 × 540 (H 33 px) và 640 × 360 (H 22 px).
    row = Image.new("RGBA", (1100, 260), (30, 38, 52, 255))
    d = ImageDraw.Draw(row)
    for r, (hpx, lab) in enumerate(((33, "960×540"), (22, "640×360"))):
        k = hpx / H_BUILD
        y = 110 + r * 130
        d.text((10, y - 40), lab, font=font(16), fill=(220, 220, 220))
        d.line([100, y, 1090, y], fill=(120, 140, 150))
        for i, p in enumerate(POSES):
            for j, g in enumerate(("nam", "nu")):
                im = ghep[(p, g)]
                sm = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
                ox = 110 + i * 165 + j * 72 - round(KHOP[p]["hong"][0] * k) + 20
                row.alpha_composite(sm, (ox, y - round(SAN_Y * k)))
    row.convert("RGB").save(OUT / "co-choi-dau-xam.png")
    print(json.dumps(stats, ensure_ascii=False))


if __name__ == "__main__":
    main()
