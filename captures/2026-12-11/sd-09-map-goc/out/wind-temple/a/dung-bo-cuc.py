#!/usr/bin/env python3
"""Đền Đỉnh Gió, cổng A bước 1: bố cục phác khối đề xuất (chưa tô), đối xứng gương.

Ghi vào huong-a/: dat.png (đá khoét được: mỏm núi, bậc thang, cầu đá, cổng vòm, cột),
nen-cung.png (chân núi bất hoại), chan.json (khoảng x có ý chặn đi bộ), bo-cuc.json.
Dựng nửa trái rồi lật gương để hai phía trùng từng pixel. Alpha là va chạm; màu chỉ để đọc khối.

  python3 dung-bo-cuc.py
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

W, H = 1440, 810
HERE = Path(__file__).parent
TOP = 470          # mặt mỏm núi, chỗ đứng
STEP_W, STEP_H, STEPS = 8, 7, 22
STAIR_X0 = 300
STAIR_X1 = STAIR_X0 + STEP_W * STEPS   # 476
FLOOR = TOP + STEP_H * STEPS            # 624: mặt cầu đá và sàn đền
BRIDGE_THICK = 32
ROCK = (178, 160, 140, 255)
STONE = (214, 200, 176, 255)
PILLAR = (196, 150, 110, 255)
HARD = (120, 126, 150, 255)
LINE = (60, 50, 70, 255)


def half():
    dat = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    hard = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d, h = ImageDraw.Draw(dat), ImageDraw.Draw(hard)
    # mỏm trái: mặt phẳng x 20..300, sườn trái vát, bậc thang xuống tới cầu
    body = [(20, TOP), (STAIR_X0, TOP)]
    for k in range(STEPS):
        x = STAIR_X0 + k * STEP_W
        y = TOP + (k + 1) * STEP_H
        body += [(x, y), (x + STEP_W, y)]
    body += [(STAIR_X1, FLOOR + BRIDGE_THICK), (430, 700), (70, 700), (36, 600)]
    d.polygon(body, fill=ROCK, outline=LINE)
    # chân núi bất hoại: khối đá treo, đáy nhọn
    h.polygon([(66, 696), (436, 696), (380, 760), (260, 796), (140, 772)], fill=HARD, outline=LINE)
    # cầu đá nửa trái tới giữa sân
    d.rectangle([STAIR_X1 - 2, FLOOR, W // 2, FLOOR + BRIDGE_THICK - 1], fill=STONE, outline=LINE)
    # cột đá sau lưng P1
    d.rounded_rectangle([84, 410, 118, TOP + 2], 5, fill=PILLAR, outline=LINE)
    # cổng vòm giữa: chân trái, nửa xà, nửa mái
    d.rectangle([650, 484, 682, FLOOR + 1], fill=PILLAR, outline=LINE)
    d.rectangle([636, 448, W // 2, 484], fill=PILLAR, outline=LINE)
    d.polygon([(628, 448), (W // 2, 412), (W // 2, 448)], fill=PILLAR, outline=LINE)
    return dat, hard


def mirror(im):
    left = im.crop((0, 0, W // 2, H))
    out = im.copy()
    out.paste(ImageOps.mirror(left), (W // 2, 0))
    return out


def main():
    out = HERE / "huong-a"
    out.mkdir(exist_ok=True)
    dat, hard = half()
    mirror(dat).save(out / "dat.png")
    mirror(hard).save(out / "nen-cung.png")
    walls = [[80, 122], [W - 122, W - 80], [624, W - 624]]
    json.dump({"walls": walls}, open(out / "chan.json", "w"))
    meta = {
        "name": "huong-a",
        "note": "Hai mỏm núi nổi y=470, bậc thang 22 bậc (8 × 7 px) xuống cầu đá y=624 dày 32. "
                "Cổng vòm giữa chặn đi bộ và đạn thẳng (có ý); khoét chân cột mở đường. "
                "Một hố r28 trên cầu chưa thủng, hai hố chồng thì rơi; chân núi bất hoại.",
        "spawns": [200, 1240],
        "top": TOP, "floor": FLOOR, "bridge": [STAIR_X1, W - STAIR_X1], "bridge_thick": BRIDGE_THICK,
        "stairs": [[STAIR_X0, STAIR_X1], [W - STAIR_X1, W - STAIR_X0]], "step": [STEP_W, STEP_H],
        "arch": {"pillars": [[650, 682], [W - 682, W - 650]], "lintel": [636, W - 636, 448, 484], "roof_top": 412},
        "columns": [[84, 118, 410], [W - 118, W - 84, 410]],
        "gaps": [],
    }
    json.dump(meta, open(out / "bo-cuc.json", "w"), ensure_ascii=False, indent=1)
    print("ok", out)


main()
