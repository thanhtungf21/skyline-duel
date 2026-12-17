"""SD-11 · MB-22 · NV0b: dựng ba phương án khung xương chính diện cho chibi v2.

Claude dựng số đo và ma-nơ-canh xám bằng script; Codex vẽ nhân vật đè lên.
Chạy: python3 dung-khung-xuong.py   (chỉ cần Pillow). Ghi vào thư mục khung/ cạnh script.

Đơn vị là H = đỉnh sọ tới cằm. Canvas 1200x1800, H = 580 px cho cả ba phương án để so cùng cỡ đầu.
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent / "khung"
W, HGT = 1200, 1800
H = 580.0
CX = W / 2
SKULL_Y = 200.0  # mũ và tóc được vẽ lên trên tới khoảng y 80

# Số đo theo H. L = cằm tới đế. Mỗi phương án chia L thành cổ, thân (vai tới đáy quần), chân.
OPTIONS = {
    "S1": {"ten": "Gần hiện tại", "L": 0.95, "co": 0.06, "than": 0.42, "vai": 0.85, "hong": 0.66,
           "tay": 0.42, "nam": 0.15, "chan_rong": 0.19, "de": 0.26},
    "S2": {"ten": "Đề xuất", "L": 1.25, "co": 0.10, "than": 0.52, "vai": 0.95, "hong": 0.70,
           "tay": 0.52, "nam": 0.16, "chan_rong": 0.20, "de": 0.27},
    "S3": {"ten": "Thiếu niên", "L": 1.55, "co": 0.13, "than": 0.62, "vai": 1.00, "hong": 0.72,
           "tay": 0.62, "nam": 0.16, "chan_rong": 0.20, "de": 0.28},
}
# Đầu dùng chung: mặt thiếu niên như chân dung NV0, cằm thon hơn ma-nơ-canh cũ.
HEAD = {"rong": 0.92, "mat_y": 0.60, "mat_cach": 0.36, "may_y": 0.42, "tai_y": 0.62,
        "tai_rong": 0.13, "tai_cao": 0.21, "ham_y": 0.64, "cam_rong": 0.16}

GREY = (150, 150, 158, 255)
GREY_D = (112, 112, 122, 255)
LINE = {"so": (80, 200, 255), "cam": (255, 90, 90), "mat": (255, 210, 60), "vai": (255, 140, 40),
        "hong": (190, 120, 255), "de": (90, 220, 120), "co": (255, 90, 160)}


def font(size):
    for p in ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def y_of(h):
    return SKULL_Y + h * H


def head_polygon():
    """Sọ tròn đầy (siêu elip) phía trên đường hàm, dưới đường hàm thon về cằm."""
    import math
    rx = HEAD["rong"] * H / 2
    jaw = y_of(HEAD["ham_y"])
    ry = jaw - SKULL_Y
    n_exp = 2.4  # > 2: đỉnh sọ phẳng tròn hơn elip, không nhọn
    right_top = []
    for i in range(0, 91, 3):
        a = math.radians(i)
        c, s_ = math.cos(a), math.sin(a)
        x = rx * (abs(c) ** (2 / n_exp))
        y = ry * (abs(s_) ** (2 / n_exp))
        right_top.append((CX + x, jaw - y))
    right_top.reverse()  # từ đỉnh xuống hàm
    chin_y = y_of(1.0)
    cw = HEAD["cam_rong"] * H / 2
    jaw_pts = []
    n = 24
    for i in range(1, n + 1):
        t = i / n
        x = CX + cw + (rx - cw) * (1 - t ** 1.8)
        y = jaw + (chin_y - jaw) * (1 - (1 - t) ** 1.6)
        jaw_pts.append((x, y))
    right = right_top + jaw_pts + [(CX, chin_y + 0.008 * H)]
    left = [(2 * CX - x, y) for x, y in reversed(right[:-1])]
    return right + left


def build(key, o):
    img = Image.new("RGBA", (W, HGT), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    chin = y_of(1.0)
    sh_y = chin + o["co"] * H
    crotch = sh_y + o["than"] * H
    sole = chin + o["L"] * H
    vai = o["vai"] * H / 2
    hong = o["hong"] * H / 2
    leg_w = o["chan_rong"] * H
    gap = 0.04 * H

    # chân
    for s in (-1, 1):
        x0 = CX + s * gap / 2
        x1 = CX + s * (gap / 2 + leg_w)
        d.polygon([(x0, crotch - 0.05 * H), (CX + s * hong * 0.92, crotch - 0.12 * H),
                   (x1 + s * 0.01 * H, sole - 0.10 * H), (x0, sole - 0.10 * H)], fill=GREY)
        # đế giày
        fx = CX + s * (gap / 2 + leg_w / 2)
        fw = o["de"] * H
        d.rounded_rectangle([fx - fw / 2 + s * 0.02 * H, sole - 0.12 * H, fx + fw / 2 + s * 0.02 * H, sole],
                            radius=0.05 * H, fill=GREY_D)
    # thân
    d.polygon([(CX - vai, sh_y + 0.04 * H), (CX - vai * 0.92, sh_y), (CX + vai * 0.92, sh_y),
               (CX + vai, sh_y + 0.04 * H), (CX + hong, crotch - 0.02 * H), (CX + hong * 0.9, crotch + 0.02 * H),
               (CX - hong * 0.9, crotch + 0.02 * H), (CX - hong, crotch - 0.02 * H)], fill=GREY)
    # tay: từ vai, buông hơi xòe
    arm_w = 0.15 * H
    for s in (-1, 1):
        top = (CX + s * (vai - arm_w * 0.45), sh_y + 0.06 * H)
        wrist = (CX + s * (vai + 0.05 * H), sh_y + o["tay"] * H)
        d.line([top, wrist], fill=GREY, width=int(arm_w))
        d.ellipse([top[0] - arm_w / 2, top[1] - arm_w / 2, top[0] + arm_w / 2, top[1] + arm_w / 2], fill=GREY)
        r = o["nam"] * H / 2
        d.ellipse([wrist[0] - r, wrist[1] - r * 0.6, wrist[0] + r, wrist[1] + r * 1.4], fill=GREY_D)
    # cổ
    nw = 0.22 * H / 2
    d.rectangle([CX - nw, chin - 0.12 * H, CX + nw, sh_y + 0.03 * H], fill=GREY_D)
    # tai
    for s in (-1, 1):
        ex = CX + s * HEAD["rong"] * H / 2
        ey = y_of(HEAD["tai_y"])
        tw, th = HEAD["tai_rong"] * H, HEAD["tai_cao"] * H
        d.ellipse([ex - tw / 2, ey - th / 2, ex + tw / 2, ey + th / 2], fill=GREY_D)
    d.polygon(head_polygon(), fill=GREY)
    # mắt: chỉ đánh dấu tâm, không vẽ mắt
    my = y_of(HEAD["mat_y"])
    for s in (-1, 1):
        mx = CX + s * HEAD["mat_cach"] * H / 2
        d.ellipse([mx - 6, my - 6, mx + 6, my + 6], fill=GREY_D)

    marks = {
        "so": SKULL_Y, "mat": my, "cam": chin, "co": chin + 0.0, "vai": sh_y,
        "hong": crotch, "de": sole,
    }
    so_do = {
        "canvas": [W, HGT], "H_px": H, "tam_x": CX,
        "dinh_so_y": SKULL_Y, "duong_mat_y": round(my, 1), "cam_y": round(chin, 1),
        "vai_y": round(sh_y, 1), "day_quan_y": round(crotch, 1), "de_y": round(sole, 1),
        "rong_vai_px": round(o["vai"] * H, 1), "rong_hong_px": round(o["hong"] * H, 1),
        "theo_H": {k: o[k] for k in ("L", "co", "than", "vai", "hong", "tay", "nam", "chan_rong", "de")},
        "dau_theo_H": HEAD,
        "chieu_cao_ca_nguoi_theo_H": round(1 + o["L"], 2),
    }
    return img, marks, so_do


def guide(img, marks, key, o):
    g = Image.new("RGBA", img.size, (238, 240, 245, 255))
    g.alpha_composite(img)
    d = ImageDraw.Draw(g)
    f = font(26)
    names = {"so": "đỉnh sọ", "mat": "đường mắt", "cam": "cằm", "vai": "vai", "hong": "đáy quần", "de": "đế giày"}
    for k, label in names.items():
        y = marks[k]
        d.line([(60, y), (W - 60, y)], fill=LINE[k] + (255,), width=3)
        d.text((W - 60, y - 34), label, font=f, fill=LINE[k] + (255,), anchor="ra")
    # thước H bên trái
    d.line([(90, SKULL_Y), (90, marks["cam"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (SKULL_Y + marks["cam"]) / 2), "1 H", font=f, fill=(40, 40, 50, 255), anchor="lm")
    d.line([(90, marks["cam"]), (90, marks["de"])], fill=(40, 40, 50, 255), width=4)
    d.text((104, (marks["cam"] + marks["de"]) / 2), f"{o['L']:.2f} H".replace(".", ","), font=f,
           fill=(40, 40, 50, 255), anchor="lm")
    d.text((60, 40), f"{key} · {o['ten']}", font=font(40), fill=(30, 30, 40, 255))
    return g


def main():
    OUT.mkdir(exist_ok=True)
    data = {}
    tiles = []
    for key, o in OPTIONS.items():
        img, marks, so_do = build(key, o)
        img.save(OUT / f"khung-xuong-{key}.png")
        g = guide(img, marks, key, o)
        g.save(OUT / f"khung-xuong-{key}-guide.png")
        data[key] = so_do
        tiles.append(g)
    # tờ so sánh, thêm khung hiện tại (D1.3) quy về cùng H
    sheet = Image.new("RGBA", (W * 4 // 2, HGT // 2 + 60), (24, 30, 42, 255))
    repo = Path(__file__).resolve().parents[4]
    cur = repo / "art/equipment/body/chuan/body_front.png"  # lớp thân trong game, thu 1/2
    head = repo / "art/equipment/body/chuan/fit/head_front.png"
    if cur.exists():
        base = Image.new("RGBA", (1705, 2150), (238, 240, 245, 255))
        body = Image.open(cur).convert("RGBA")
        body = body.resize((body.width * 2, body.height * 2), Image.LANCZOS)
        base.alpha_composite(body, (544, 1092))  # FRONT_BODY_ORIGIN, TEXTURE_SCALE 2
        if head.exists():
            base.alpha_composite(Image.open(head).convert("RGBA"), (0, 0))
        k = H / 813.0  # H hiện tại 813 px, sọ y 409
        base = base.resize((round(1705 * k), round(2150 * k)), Image.LANCZOS)
        cur_tile = Image.new("RGBA", (W, HGT), (238, 240, 245, 255))
        cur_tile.alpha_composite(base, (round(CX - 852 * k), round(SKULL_Y - 409 * k)))
        ImageDraw.Draw(cur_tile).text((60, 40), "Hiện tại · D1.3", font=font(40), fill=(30, 30, 40, 255))
        tiles = [cur_tile] + tiles
    for i, t in enumerate(tiles):
        sheet.alpha_composite(t.resize((W // 2, HGT // 2), Image.LANCZOS), (i * W // 2, 60))
    ImageDraw.Draw(sheet).text((20, 14), "NV0b · khung xương chính diện, cùng H", font=font(30),
                               fill=(240, 240, 240, 255))
    sheet.save(OUT / "so-sanh-khung-xuong.png")
    (OUT / "so-do.json").write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    print("đã ghi", OUT)


if __name__ == "__main__":
    main()
