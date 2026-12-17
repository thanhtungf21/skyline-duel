"""Compare two neck joins on the existing NV1 preview layers."""

import argparse
import runpy
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


HERE = Path(__file__).resolve().parent
BUILD = runpy.run_path(str(HERE / "ghep-preview.py"))
OUT = HERE / "mau-khop-co"
SIZE = BUILD["SIZE"]
SAMPLE = BUILD["SAMPLE"]
read = BUILD["read"]
compose = BUILD["compose"]

# Lower edge of the painted chin, excluding the upright neck from the old head layer.
JAW = {
    "nam": ((535, 687), (550, 694), (560, 698), (575, 701), (591, 703),
            (611, 703), (629, 701), (642, 699), (654, 693), (670, 687)),
    "nu": ((535, 685), (550, 693), (560, 696), (575, 699), (591, 701),
           (611, 701), (629, 698), (642, 696), (654, 691), (670, 685)),
}
CHOICES = {"a": (18, 25), "b": (32, 40)}  # neck extension, downward movement of the head group


def load(name):
    return read(HERE / f"{name}.png")


def chin_only(sex):
    head = BUILD["default_layer"](sex, "dau-tron")
    edge = JAW[sex]
    cut = ImageDraw.Draw(head)
    cut.polygon((*edge, (edge[-1][0], SIZE[1]), (edge[0][0], SIZE[1])), fill=(0, 0, 0, 0))
    return head


def extend_neck(body, extra):
    # Stretch the top of the neck into the head, keeping the base of the neck and collar fixed.
    region = (548, 703, 654, 728)
    top = body.crop(region).resize((region[2] - region[0], region[3] - region[1] + extra), SAMPLE)
    result = body.copy()
    result.paste((0, 0, 0, 0), region)
    extension = Image.new("RGBA", SIZE)
    extension.paste(top, (region[0], region[1] - extra))
    return compose(result, extension)


def move(image, down):
    shifted = Image.new("RGBA", SIZE)
    shifted.alpha_composite(image, (0, down))
    return shifted


def render_variant(extra, down):
    base_layer = BUILD["default_layer"]
    tint = BUILD["tint"]
    man_head = compose(
        chin_only("nam"), base_layer("nam", "mieng-ma"), base_layer("nam", "mat-trang"),
        tint(base_layer("nam", "mat-trong"), "#FF9F0F"), base_layer("nam", "mat-sang"),
        base_layer("nam", "long-may"), load("kinh-ram-nam"), load("toc-undercut-truoc"),
    )
    woman_head = compose(
        chin_only("nu"), load("mat-co-dong-vien"), base_layer("nu", "mat-trang"), load("mat-xanh-lam"),
        base_layer("nu", "mat-sang"), base_layer("nu", "long-may"), load("toc-truoc-nu-ban-nhap"),
    )
    hair_back = load("toc-sau-nu-ban-nhap")
    jacket = extend_neck(load("ao-tay-dua-nam"), extra)
    uniform = extend_neck(load("ao-co-dong-vien-nu"), extra)
    return {
        "nam-kinh": compose(jacket, move(man_head, down)),
        "nam-mu": compose(jacket, move(load("non-fullface"), down)),
        "nu": compose(hair_back, uniform, move(woman_head, down)),
        "ao-tay-dua-nam": jacket,
        "ao-co-dong-vien-nu": uniform,
    }


def comparison(samples, crop, filename):
    width, height = 435, round(435 * (crop[3] - crop[1]) / (crop[2] - crop[0]))
    gap = 16
    header = 67
    backgrounds = ("#f3ebe1", "#fbf3e9", "#fbf3e9")
    titles = ("Bản trước", "A · Chồng vừa", "B · Chồng sâu")
    font = ImageFont.truetype("DejaVuSans.ttf", 22)
    font_small = ImageFont.truetype("DejaVuSans.ttf", 17)
    board = Image.new("RGBA", (3 * width + 4 * gap, 2 * height + header + 2 * gap + 36), "#f4eee6")
    draw = ImageDraw.Draw(board)
    for column, (key, title) in enumerate(zip(("before", "a", "b"), titles)):
        x = gap + column * (width + gap)
        draw.text((x + 10, 15), title, font=font, fill="#3b2c24")
        for row, sex in enumerate(("nam", "nu")):
            y = header + row * (height + gap + 18)
            tile = Image.new("RGBA", (width, height), backgrounds[column])
            tile.alpha_composite(samples[key][sex].crop(crop).resize((width, height), SAMPLE))
            board.alpha_composite(tile, (x, y))
            draw.text((x + 10, y - 23), "Tay đua nam" if sex == "nam" else "Cổ động viên nữ",
                      font=font_small, fill="#5b473a")
    board.convert("RGB").save(OUT / filename)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--render-a", action="store_true", help="export the selected look for Godot")
    args = parser.parse_args()
    if args.render_a:
        selected = HERE / "huong-a"
        selected.mkdir(exist_ok=True)
        for name, image in render_variant(*CHOICES["a"]).items():
            image.save(selected / f"{name}.png")
        return

    OUT.mkdir(exist_ok=True)
    samples = {"before": {"nam": load("nam-kinh"), "nu": load("nu")}}
    for key, (extra, down) in CHOICES.items():
        variant = render_variant(extra, down)
        figures = {"nam": variant["nam-kinh"], "nu": variant["nu"]}
        samples[key] = figures
        for sex, figure in figures.items():
            figure.save(OUT / f"{sex}-{key}.png")
    comparison(samples, (365, 428, 835, 830), "so-khop-co-gan.png")
    comparison(samples, (145, 165, 1045, 1595), "so-ca-dang.png")


if __name__ == "__main__":
    main()
