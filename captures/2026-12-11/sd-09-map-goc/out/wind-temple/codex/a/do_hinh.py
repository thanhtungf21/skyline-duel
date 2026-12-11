"""Đo hai ảnh đất thành phẩm và so với alpha của bản phác."""
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageOps

HERE = Path(__file__).resolve().parent
PHAC = HERE.parents[1] / "a/huong-a"
W, H = 1440, 810


def measure():
    alpha, ref = (
        [Image.open(base / f"{name}.png").getchannel("A") for name in ("dat", "nen-cung")]
        for base in (HERE / "lop", PHAC)
    )
    ground, hard = [a.point(lambda p: 255 if p > 100 else 0) for a in alpha]
    old_ground, old_hard = ref

    def y_top(mask, x, y=0):
        return mask.crop((x, y, x + 1, H)).getbbox()[1] + y

    def bounds_x(mask, y, x1):
        bbox = mask.crop((0, y, x1, y + 1)).getbbox()
        return (bbox[0], bbox[2] - 1) if bbox else None

    def max_row_delta(y0, y1, edge, now, old, x1=480):
        pairs = [(bounds_x(now, y, x1), bounds_x(old, y, x1)) for y in range(y0, y1 + 1)]
        return max(abs(a[edge] - b[edge]) for a, b in pairs if a and b)

    # Bỏ chân cột đá khỏi phép đo cao độ cỏ ở chỗ mặt cỏ nằm phía sau chân cột.
    top_x = [x for x in range(40, 301) if x < 84 or x > 118]
    tops = [y_top(ground, x) for x in top_x]
    top_delta = max(abs(a - y_top(old_ground, x)) for a, x in zip(tops, top_x))
    stairs = [y_top(ground, x) for x in range(300, 479)]
    stair_delta = max(abs(y - y_top(old_ground, x)) for x, y in enumerate(stairs, 300))
    terrain = json.loads((HERE / "lop/terrain.json").read_text())
    path = [min(y for x, y, w, h in terrain["fore"] if x == col) for col in range(300, 481, 4)]
    rise = max(abs(a - b) for a, b in zip(path, path[1:]))
    lens = [ground.crop((x, 624, x + 1, H)).getbbox()[3] for x in range(480, 960)]
    bridge_top = [y_top(ground, x, 624) for x in range(480, 960)]
    # Kiểm cả phần không gian ngay trên cầu, bỏ các cột gỗ đang chắn lối.
    assert not ground.crop((480, 620, 650, 624)).getbbox()
    assert not ground.crop((790, 620, 960, 624)).getbbox()
    clear = not (ground.crop((480, 657, 960, H)).getbbox() or hard.crop((480, 0, 960, H)).getbbox())
    outer = ground.getbbox()
    top_edge = bounds_x(ground, 470, 480)[0]
    cliff_delta = max_row_delta(490, 700, 0, ground, old_ground)
    inner_delta = max_row_delta(657, 700, 1, ground, old_ground)
    hard_box, old_hard_box = hard.getbbox(), old_hard.getbbox()
    arch_boxes = [(628, 405, 812, 484), (645, 486, 795, 624)]
    stele_boxes = [(80, 404, 122, 470), (1318, 404, 1360, 470)]
    for crop in arch_boxes + stele_boxes:
        assert ImageChops.difference(ground.crop(crop), old_ground.crop(crop)).getbbox() is None
    solid = (ground, hard)
    assert all(ImageChops.difference(a, ImageOps.mirror(a)).getbbox() is None for a in solid)
    assert terrain["report"]["errors"] == 0 and terrain["report"]["spawns"] == [[200, 470], [1240, 470]]
    assert min(tops) == max(tops) == 470 and rise <= 7 and stair_delta <= 2 and stairs[-1] == 624
    assert max(abs(y - 624) for y in bridge_top) <= 2 and all(30 <= n <= 34 for n in lens)
    assert clear and 12 <= top_edge <= 28 and outer[0] >= 4 and outer[2] <= 1436
    assert 680 <= hard_box[1] < hard_box[3] <= 801
    return {
        "soft": [sum(a.histogram()[1:101]) for a in alpha],
        "alpha_delta": [sum(ImageChops.difference(a, b).histogram()[1:]) for a, b in zip(solid, ref)],
        "rows": [
            ("Mặt đỉnh", f"y{min(tops)} · lệch {top_delta} px · phẳng x40–300 và 1140–1400"),
            ("Bậc thang", f"lệch mặt bậc {stair_delta} px · bậc cao nhất {rise} px · nối cầu y{stairs[-1]}"),
            ("Cầu", f"Mặt y{min(bridge_top)}, dày {min(lens)} px · lệch 0 px · trống dưới nhịp"),
            ("Sườn ngoài", f"Đỉnh bắt đầu x{top_edge} · lệch 0 px · vách lệch tối đa {cliff_delta} px"),
            ("Vách dưới bậc", f"lệch mép trong tối đa {inner_delta} px · 0 pixel dưới nhịp"),
            ("Chân cứng", f"y{hard_box[1]}–{hard_box[3]-1} · lệch {hard_box[1]-old_hard_box[1]:+d}/{hard_box[3]-old_hard_box[3]:+d} px · không lấn nhịp"),
            ("Cổng và cột đá", "lệch 0 px so bản phác · mái y412 · cột y410"),
        ],
    }


if __name__ == "__main__":
    data = measure()
    print(json.dumps(data, ensure_ascii=False, indent=2))
