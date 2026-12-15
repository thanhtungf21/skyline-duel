#!/usr/bin/env python3
"""Dây Điện (tên tạm), cổng A bước 1: bố cục phác khối, ba tầng dây, một trụ giữa, đối xứng gương.

Thiết kế gốc: chỉ học cơ chế "sàn dây mỏng trên hư không" từ phân tích docs/design/map-day-dien-phan-tich.md,
không chép toạ độ hay hình. Ghi vào huong-a/: dat.png (trụ và dây khoét được), nen-cung.png (chân trụ và
mảng dây bất hoại ở tầng dưới), chan.json (khoảng x của trụ), bo-cuc.json. Dựng nửa trái rồi lật gương.

  python3 dung-bo-cuc.py [--thick 28]
"""
import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

W, H = 1440, 810
HERE = Path(__file__).parent
MID = W // 2
POLE_OUT = (24, 96)          # trụ ngoài: x 24..96
POLE_MID = (684, MID)        # nửa trụ giữa; lật gương thành 684..756
POLE_OUT_TOP = 160
POLE_MID_TOP = 274
BASE_Y = 730                 # từ đây xuống đáy ảnh, chân trụ bất hoại
TIERS = [200, 390, 580]      # mặt dây ở trụ ngoài; ở trụ giữa thấp hơn CENTER_DROP
CENTER_DROP = 100
# (t, độ võng so với mặt dây ở trụ ngoài): t là vị trí 0..1 từ trụ ngoài đến trụ giữa
PROFILE = [(0.0, 0), (0.2, 80), (0.4, 125), (0.6, 148), (0.78, 150), (0.9, 125), (1.0, 100)]
SAFE_T = (0.45, 0.88)        # mảng dây bất hoại ở tầng dưới
SAFE_THICK = 40
ROCK = (150, 150, 160, 255)
WIRE = (60, 64, 80, 255)
HARD = (120, 126, 150, 255)
LINE = (30, 30, 40, 255)


def dy(t):
    for (t0, v0), (t1, v1) in zip(PROFILE, PROFILE[1:]):
        if t0 <= t <= t1:
            u = (t - t0) / (t1 - t0)
            u = u * u * (3 - 2 * u)   # làm trơn đầu mút
            return v0 + (v1 - v0) * u
    return PROFILE[-1][1]


def wire_top(tier_y, x):
    t = (x - POLE_OUT[1]) / (POLE_MID[0] - POLE_OUT[1])
    return tier_y + dy(min(max(t, 0.0), 1.0))


def half(thick, open_mid=False):
    dat = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hard = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d, h = ImageDraw.Draw(dat), ImageDraw.Draw(hard)
    d.rectangle([POLE_OUT[0], POLE_OUT_TOP, POLE_OUT[1], BASE_Y - 1], fill=ROCK, outline=LINE)
    mid_bottom = TIERS[0] + CENTER_DROP + thick + 6 if open_mid else BASE_Y - 1
    d.rectangle([POLE_MID[0], POLE_MID_TOP, POLE_MID[1], mid_bottom], fill=ROCK, outline=LINE)
    h.rectangle([POLE_OUT[0], BASE_Y, POLE_OUT[1], H - 1], fill=HARD, outline=LINE)
    if not open_mid:
        h.rectangle([POLE_MID[0], BASE_Y, POLE_MID[1], H - 1], fill=HARD, outline=LINE)
    x0, x1 = POLE_OUT[1] - 2, POLE_MID[0] + 2
    for i, ty in enumerate(TIERS):
        reach = MID if (open_mid and i > 0) else x1
        top = [(x, wire_top(ty, x)) for x in range(x0, reach + 1)]
        d.polygon(top + [(x, y + thick) for x, y in reversed(top)], fill=WIRE, outline=LINE)
    # mảng bất hoại ở tầng dưới: dày hơn, thay đoạn dây ở đó
    ty = TIERS[-1]
    xa = int(POLE_OUT[1] + SAFE_T[0] * (POLE_MID[0] - POLE_OUT[1]))
    xb = int(POLE_OUT[1] + SAFE_T[1] * (POLE_MID[0] - POLE_OUT[1]))
    top = [(x, wire_top(ty, x)) for x in range(xa, xb + 1)]
    poly = top + [(x, y + SAFE_THICK) for x, y in reversed(top)]
    clear = Image.new("L", (W, H), 0)
    ImageDraw.Draw(clear).polygon(poly, fill=255)
    dat.paste((0, 0, 0, 0), mask=clear)
    h.polygon(poly, fill=HARD, outline=LINE)
    return dat, hard


def mirror(im):
    left = im.crop((0, 0, MID, H))
    out = im.copy()
    out.paste(ImageOps.mirror(left), (MID, 0))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--thick", type=int, default=28)
    ap.add_argument("--out", default="huong-a")
    ap.add_argument("--open-mid", action="store_true", help="trụ giữa chỉ ở tầng 1, dây tầng 2-3 chạy xuyên giữa")
    a = ap.parse_args()
    out = HERE / a.out
    out.mkdir(exist_ok=True)
    dat, hard = half(a.thick, a.open_mid)
    mirror(dat).save(out / "dat.png")
    mirror(hard).save(out / "nen-cung.png")
    walls = [[POLE_OUT[0] - 4, POLE_OUT[1] + 6], [W - POLE_OUT[1] - 6, W - POLE_OUT[0] + 4],
             [POLE_MID[0] - 6, W - POLE_MID[0] + 6]]
    if a.open_mid:
        walls = walls[:2] + [[POLE_MID[0] - 6, W - POLE_MID[0] + 6]]
    json.dump({"walls": walls}, open(out / "chan.json", "w"))
    meta = {
        "name": a.out,
        "note": f"Ba tầng dây dày {a.thick} px treo giữa trụ ngoài (x 24-96) và trụ giữa (x 684-756), võng 150 px, "
                f"tầng cách nhau 190 px. Mặt dây dưới có mảng bất hoại dày {SAFE_THICK}. Trụ giữa chặn đi bộ, buộc bắn vòng.",
        "spawns": [200, W - 200],
        "tiers": TIERS, "center_drop": CENTER_DROP, "thick": a.thick, "safe": [SAFE_T, SAFE_THICK],
        "poles": {"out": POLE_OUT, "mid": [POLE_MID[0], W - POLE_MID[0]], "out_top": POLE_OUT_TOP, "mid_top": POLE_MID_TOP},
        "gaps": [],
    }
    json.dump(meta, open(out / "bo-cuc.json", "w"), ensure_ascii=False, indent=1)
    print("ok", out)


main()
