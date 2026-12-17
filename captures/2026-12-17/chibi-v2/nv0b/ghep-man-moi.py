"""SD-11 · MB-22 · NV0b: ghép chính diện Set gốc vào các màn ĐANG DÙNG (thay ảnh Sảnh D1 cũ).

Brief NV0b/vòng 2 lỡ chỉ ảnh `screenshots/sd-11/than-chinh-dien/02-sanh-d1-960.png` (Sảnh thẻ D1, đã bị Sảnh bản đồ
đảo thay) và `04-tui-trang-bi-d1-960.png` (Túi D1, đã bị Túi SD-15 thay). Script này ghép lên:

- Thẻ Nhân vật trên Sảnh bản đồ: `screenshots/sd-15/pha-d/01-nhan-vat-960.png`
- Túi SD-15: `screenshots/sd-15/pha-d/03-tui-trang-phuc-960.png`
- Ghế Phòng chờ: `screenshots/sd-02/pha-6-dock-chung/dock-focus-phong-640.png`

Xóa nhân vật cũ bằng cách dựng lại nền đối xứng tròn (lấy màu theo bán kính trên tia trái của vòng), rồi đặt chính diện
mới cùng đế và cùng chiều cao đỉnh đầu tới đế như nhân vật cũ. Ảnh ghép 2D, không phải render Godot.
Chạy: python3 -I ghep-man-moi.py   (Pillow). Ghi vào ghep-man-moi/ cạnh script.
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[3]
OUT = HERE / "ghep-man-moi"
SET = HERE.parent / "out" / "nv0b-v2"

# box xóa, tâm vòng (cx, cy), bán kính tia trái tối thiểu để lấy mẫu, màu đĩa trong, bệ (cx, cy, rx, ry) hoặc None,
# đế và chiều cao nhân vật cũ, tâm x nhân vật
CASES = [
    {"file": "screenshots/sd-15/pha-d/01-nhan-vat-960.png", "slug": "nhan-vat", "title": "Thẻ Nhân vật · Sảnh bản đồ",
     "box": (76, 176, 160, 306), "c": (117.5, 224), "r_min": 44, "x_min": 44, "bg": "#F9F6EB", "fill": "#F4E2BC", "be": (116, 298, 30, 5),
     "sole": 296, "top": 183, "x": 117},
    {"file": "screenshots/sd-15/pha-d/03-tui-trang-phuc-960.png", "slug": "tui", "title": "Túi · Trang phục",
     "box": (150, 136, 272, 316), "c": (210, 252), "r_min": 40, "x_min": 132, "bg": "#FBF3E1", "fill": "#F3E2BC", "be": None,
     "sole": 314, "top": 141, "x": 211},
    {"file": "screenshots/sd-02/pha-6-dock-chung/dock-focus-phong-640.png", "slug": "phong", "title": "Ghế Phòng chờ",
     "box": (48, 146, 110, 241), "c": None, "r_min": 0, "fill": "#FBF3E0", "be": (77, 236, 22, 4),
     "sole": 236, "top": 150, "x": 77},
]


def font(size):
    for p in ("/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def hexrgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) + (255,)


def clean(src, case):
    img = src.copy()
    x0, y0, x1, y1 = case["box"]
    fill = hexrgb(case["fill"])
    px = img.load()
    spx = src.load()
    for y in range(y0, y1):
        for x in range(x0, x1):
            if case["c"] is None:
                px[x, y] = fill
                continue
            cx, cy = case["c"]
            r = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if r < case["r_min"]:
                px[x, y] = fill
            elif cx - r < case["x_min"]:
                px[x, y] = hexrgb(case["bg"])
            else:
                px[x, y] = spx[int(round(cx - r)), int(round(cy))]
    if case["be"]:
        bx, by, rx, ry = case["be"]
        d = ImageDraw.Draw(img)
        d.ellipse([bx - rx - 2, by - ry - 2, bx + rx + 2, by + ry + 2], fill=hexrgb("#152432"))
        d.ellipse([bx - rx, by - ry, bx + rx, by + ry], fill=hexrgb("#5EDBE0"))
        d.ellipse([bx - rx * 0.6, by - ry * 0.55, bx + rx * 0.6, by + ry * 0.3], fill=hexrgb("#8DEBEE"))
    return img


def place(img, art, x, sole, height):
    a = art.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
    crop = art.crop(a.getbbox())
    w = round(crop.width * height / crop.height)
    img.alpha_composite(crop.resize((w, height), Image.LANCZOS), (round(x - w / 2), sole - height))


def sheet(title, pairs, scale):
    w, h = pairs[0][1].size
    W, H = w * scale, h * scale
    can = Image.new("RGBA", (2 * W + 36, H + 132), (17, 28, 40, 255))
    d = ImageDraw.Draw(can)
    d.text((34, 22), title, font=font(30), fill=(255, 205, 120, 255))
    d.text((36, 66), f"Ảnh ghép 2D trên màn đang dùng · {w} × {h} phóng {scale}× · cùng đế và chiều cao nhân vật",
           font=font(16), fill=(190, 200, 210, 255))
    for i, (label, im) in enumerate(pairs):
        x = 12 + i * (W + 12)
        d.text((x, 100), label, font=font(17), fill=(255, 205, 120, 255))
        can.alpha_composite(im.resize((W, H), Image.LANCZOS), (x, 126))
    return can


def zoom(title, rows):
    """Phóng vùng nhân vật để xem mặt và thân ở cỡ thật."""
    tiles = []
    for label, im, box in rows:
        t = im.crop(box)
        k = 360 / t.height
        tiles.append((label, t.resize((round(t.width * k), 360), Image.NEAREST)))
    W = sum(t.width for _, t in tiles) + 24 * (len(tiles) + 1)
    can = Image.new("RGBA", (W, 460), (17, 28, 40, 255))
    d = ImageDraw.Draw(can)
    d.text((24, 16), title, font=font(26), fill=(255, 205, 120, 255))
    x = 24
    for label, t in tiles:
        d.text((x, 58), label, font=font(16), fill=(190, 200, 210, 255))
        can.alpha_composite(t, (x, 86))
        x += t.width + 24
    return can


def main():
    OUT.mkdir(exist_ok=True)
    zooms = []
    for case in CASES:
        src = Image.open(REPO / case["file"]).convert("RGBA")
        for sex in ("nam", "nu"):
            art = Image.open(SET / f"chinh-dien-{sex}.png").convert("RGBA")
            mock = clean(src, case)
            place(mock, art, case["x"], case["sole"], case["sole"] - case["top"])
            scale = 2 if src.width <= 640 else 1
            sheet(f"{case['title']} · {'nam' if sex == 'nam' else 'nữ'}", [("Hiện tại", src), ("Set gốc", mock)],
                  scale).save(OUT / f"ghep-{case['slug']}-{sex}-{src.width}.png")
            x0, y0, x1, y1 = case["box"]
            pad = 8
            zooms.append((f"{case['slug']} · {sex}", mock, (x0 - pad, y0 - pad, x1 + pad, y1 + pad)))
        zooms.insert(len(zooms) - 2, (f"{case['slug']} · hiện tại", src,
                                      (case["box"][0] - 8, case["box"][1] - 8, case["box"][2] + 8, case["box"][3] + 8)))
    zoom("NV0b · nhân vật ở cỡ thật trên màn đang dùng (phóng nguyên điểm ảnh)", zooms).save(OUT / "phong-co-that.png")
    print("đã ghi", OUT)


if __name__ == "__main__":
    main()
