"""Build the R1 Gate A sheets from the fixed V3 layers and measured shirt."""
import json
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

from importlib.machinery import SourceFileLoader

HERE = Path(__file__).resolve().parent
OUT = HERE / "shirt_pilot/concept"
PROJECT = HERE.parents[4]
SOURCE = PROJECT / "captures/2026-12-17/chibi-v2/out"
V3 = SOURCE / "nv0e-v3"
JOINTS = json.loads((SOURCE / "sk1/skeleton-avatar.json").read_text())["sexes"]
CHUAN = PROJECT / "art/equipment/body/chuan"
ART = SourceFileLoader("pilot_art", str(HERE / "ve-ao.py")).load_module()
SIZE = ART.SIZE
SEX = {"nam": ("Nam", "male", (255, 159, 15)), "nu": ("Nữ", "female", (6, 245, 224))}
BROWN = "#362c26"
PAPER = "#f4eee3"
WHITE = "#fffbf4"
MUTED = "#725f50"
NEAREST = Image.Resampling.NEAREST
LANCZOS = Image.Resampling.LANCZOS


def layer(sex, name):
    return Image.open(V3 / f"{name}-{sex}.png").convert("RGBA")


def stack(*layers):
    result = Image.new("RGBA", SIZE)
    for item in layers:
        result.alpha_composite(item)
    return result


def head(sex):
    iris = layer(sex, "mat-trong")
    gray = iris.getchannel("R")
    dye = Image.merge("RGBA", tuple(
        gray.point([round(value * multiplier / 255) for value in range(256)])
        for multiplier in SEX[sex][2]
    ) + (iris.getchannel("A"),))
    return (layer(sex, "dau-tron"), layer(sex, "mieng-ma"), layer(sex, "mat-trang"),
            dye, layer(sex, "mat-sang"), layer(sex, "long-may"))


def wear(sex, shirt):
    return stack(layer(sex, "toc-sau"), shirt, *head(sex), layer(sex, "toc-truoc"))


def font(size, bold=False):
    return ImageFont.truetype("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf", size)


def label(image, xy, content, size=23, color=BROWN, bold=False):
    ImageDraw.Draw(image).text(xy, content, font=font(size, bold), fill=color)


def sheet(width, height, title, subtitle):
    board = Image.new("RGBA", (width, height), PAPER)
    label(board, (32, 25), title, 30, bold=True)
    label(board, (33, 68), subtitle, 17, MUTED)
    return board


def panel(image, at, size, title, art=None, view=None):
    x, y = at
    w, h = size
    ImageDraw.Draw(image).rounded_rectangle((x, y, x + w, y + h), 16, fill=WHITE, outline="#dbcebc")
    label(image, (x + 16, y + 13), title, 19, bold=True)
    if art is not None:
        cropped = art.crop(view) if view else art
        cropped.thumbnail((w - 24, h - 50), LANCZOS)
        image.alpha_composite(cropped, (x + (w - cropped.width) // 2, y + 40))


def alpha(image):
    return image.getchannel("A").point(lambda a: 255 if a >= 128 else 0)


def count(mask, area):
    return mask.crop(area).histogram()[255]


def geometry(sex, shirt):
    allowed = (20, 716, 1180, 1740)
    head_box = (310, 175, 890, 726)
    neck_box = (542, 716, 658, 754)
    mask = alpha(shirt)
    box = mask.getbbox()
    assert box[3] == 1561
    assert mask.histogram()[255] == count(mask, allowed)
    assert count(mask, head_box) == count(mask, (542, 716, 658, 726))
    assert mask.getpixel((600, 751)) == 255
    hidden = ImageChops.multiply(mask, alpha(layer(sex, "dau-tron")))
    y0, y1 = hidden.crop((599, 716, 601, 754)).getbbox()[1::2]
    assert y1 - y0 >= 18
    print(sex, "bbox", box, "cổ khuất", y1-y0, "px", "ngoại lệ vùng đầu", count(mask, head_box), "px")

    diagram = Image.new("RGBA", SIZE, WHITE)
    for area, fill in ((allowed, "#e6f0e8"), (head_box, "#f4ded6")):
        ImageDraw.Draw(diagram).rectangle(area, fill=fill)
    diagram.alpha_composite(Image.composite(Image.new("RGBA", SIZE, "#327379"),
                                            Image.new("RGBA", SIZE), mask))
    draw = ImageDraw.Draw(diagram)
    for area, ink in ((allowed, "#397950"), (head_box, "#ad5445"), (neck_box, "#a5722d")):
        draw.rectangle(area, outline=ink, width=5)
    draw.line((20, 1560, 1180, 1560), fill="#397950", width=4)
    joints = JOINTS[sex]["joints_px"]
    for side in ("trai", "phai"):
        for limb in (("vai", "khuyu", "co_tay"), ("hong", "goi", "co_chan")):
            points = [tuple(joints[f"{name}_{side}"]) for name in limb]
            draw.line(points, fill="#f7d59c", width=5)
            for x, y in points:
                assert mask.getpixel((x, y)) == 255
                draw.ellipse((x-8, y-8, x+8, y+8), fill="#f7d59c", outline=BROWN, width=2)
            print(sex, side, limb, [round(math.dist(a, b), 1) for a, b in zip(points, points[1:])])
    x, y = joints["co"]
    draw.line((x-22, y, x+22, y), fill="#ffc362", width=5)
    draw.line((x, y-22, x, y+22), fill="#ffc362", width=5)
    label(diagram, (35, 730), "Hộp Áo", 28, "#326648", True)
    label(diagram, (328, 194), "Vùng đầu", 30, "#8d4032", True)
    label(diagram, (680, 702), "Ổ cổ (600, 751)", 23, "#875a20", True)
    draw.line((669, 730, 652, 739), fill="#a5722d", width=3)
    label(diagram, (36, 1571), "Đế y1560", 27, "#326648", True)
    return diagram


def outfit_with_hat(shirt):
    # Render the existing widest hat by the A2 mapping, moving its head origin
    # back 25 px to source V3. Padding keeps the full feathers visible.
    known_hats = json.loads((CHUAN / "layers.json").read_text())["hat"]
    hat_id, entry = max(known_hats.items(), key=lambda pair: pair[1]["front"]["size"][0])
    front = entry["front"]
    x, y = front["origin"]
    w, h = front["size"]
    sx, sy = 422 / 893, 503 / 813
    hat = Image.open(CHUAN / front["texture"]).convert("RGBA")
    hat = hat.resize((round(w * sx), round(h * sy)), LANCZOS)
    pad = 120
    image = Image.new("RGBA", (1200, 1800 + pad))
    image.alpha_composite(wear("nu", shirt), (0, pad))
    image.alpha_composite(hat, (round(389 + (x-406)*sx), pad + round(200 + (y-406)*sy)))
    print(hat_id, hat.size)
    return image


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    shirts = {sex: ART.render(sex) for sex in SEX}
    avatars = {sex: wear(sex, shirt) for sex, shirt in shirts.items()}
    for sex, art in avatars.items():
        # Check against the same separate V3 source layers with the default shirt.
        baseline = wear(sex, layer(sex, "than-NV0d"))
        assert art.crop((0, 0, 1200, 716)).tobytes() == baseline.crop((0, 0, 1200, 716)).tobytes()
        art.save(OUT / f"ghep-{sex}.png")

    comparison = sheet(976, 801, "Áo Phi công", "SD-11 · MB-22 · R1 cổng A   /   Cùng tỉ lệ và mốc đế")
    for i, (sex, (name, gender, _)) in enumerate(SEX.items()):
        old = Image.open(HERE / f"ao-cu-{gender}.png").convert("RGBA")
        x = 32 + i * 464
        label(comparison, (x, 105), name, 20, bold=True)
        panel(comparison, (x, 139), (218, 631), "Hiện hành · A2", old, (285, 120, 915, 1590))
        panel(comparison, (x + 230, 139), (218, 631), "Đề xuất · V3", avatars[sex], (285, 120, 915, 1590))
    comparison.save(OUT / "so-cu-moi.png")

    fit = sheet(970, 760, "Phối Áo Phi công", "Tóc dài NV0e V3 · Mào Tù Trưởng hiện hành")
    panel(fit, (32, 108), (442, 620), "Tóc dài nữ", avatars["nu"], (245, -58, 955, 1580))
    panel(fit, (494, 108), (442, 620), "Tóc dài nữ + Mào Tù Trưởng", outfit_with_hat(shirts["nu"]),
          (245, 62, 955, 1700))
    fit.save(OUT / "phoi.png")

    boxes = sheet(992, 882, "Hộp Áo và neo NV0e", "Mặt nạ alpha ≥128 · Xanh lá: hộp Áo · Đỏ: vùng đầu · Vàng: ổ cổ và khớp")
    for i, sex in enumerate(SEX):
        panel(boxes, (32 + i * 473, 103), (452, 748), SEX[sex][0], geometry(sex, shirts[sex]),
              (0, 160, 1200, 1745))
    boxes.save(OUT / "hop-va-neo.png")

    small = sheet(720, 381, "Áo Phi công ở cỡ hiển thị", "Lấy mẫu nearest trên canvas V3")
    for i, (name, ratio) in enumerate((("960 × 540 · 1/12", 12), ("640 × 360 · 1/18", 18))):
        x = 32 + i * 334
        panel(small, (x, 107), (319, 240), name)
        for j, sex in enumerate(SEX):
            art = avatars[sex].resize(tuple(round(dimension / ratio) for dimension in SIZE), NEAREST)
            small.alpha_composite(art, (x + 88 + j * 141 - art.width // 2, 150))
            label(small, (x + 68 + j * 141, 307), SEX[sex][0], 17)
    small.save(OUT / "thu-nho.png")

    # Diagnostic art stays local to Gate A and is never exported to game.
    for sex, shirt in shirts.items():
        shirt.save(OUT / f"mat-na-nguon-{sex}.png")


if __name__ == "__main__":
    main()
