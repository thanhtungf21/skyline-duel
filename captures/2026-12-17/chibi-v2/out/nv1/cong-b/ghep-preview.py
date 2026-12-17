"""Build isolated NV1 preview layers in the SK1 avatar coordinate system."""

import json
from pathlib import Path

from PIL import Image, ImageChops


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
BASE = ROOT / "nv0e-v3"
ANCHORS = json.loads((ROOT / "sk1" / "skeleton-avatar.json").read_text())["sexes"]
SIZE = (1200, 1800)
SAMPLE = Image.Resampling.LANCZOS


def read(path):
    return Image.open(path).convert("RGBA")


def page():
    return Image.new("RGBA", SIZE)


def isolate(sheet, region):
    layer = sheet.crop(region)
    # Use solid pixels to locate each object while retaining the antialiased edge.
    bounds = layer.getchannel("A").point(lambda value: 255 if value >= 128 else 0).getbbox()
    if bounds is None:
        raise ValueError(f"Empty sprite in {region}")
    x0, y0, x1, y1 = bounds
    bounds = (max(x0 - 2, 0), max(y0 - 2, 0), min(x1 + 2, layer.width), min(y1 + 2, layer.height))
    box = (region[0] + bounds[0], region[1] + bounds[1])
    return layer.crop(bounds), box


def place(image, size, position):
    layer = page()
    layer.alpha_composite(image.resize(tuple(map(round, size)), SAMPLE), tuple(map(round, position)))
    return layer


def anchored(layer, source_origin, source_anchor, target_anchor, scale):
    x = target_anchor[0] - (source_anchor[0] - source_origin[0]) * scale
    y = target_anchor[1] - (source_anchor[1] - source_origin[1]) * scale
    return place(layer, (layer.width * scale, layer.height * scale), (x, y))


def tint(gray, color):
    result = ImageChops.multiply(gray.convert("RGB"), Image.new("RGB", SIZE, color))
    result.putalpha(gray.getchannel("A"))
    return result


def split_front_hair(image):
    # Transfer the side locks behind the raised arms over a short transition near the ears.
    front = image.copy()
    back = image.copy()
    mask = Image.linear_gradient("L").resize((1, 48), SAMPLE).resize((SIZE[0], 48))
    transfer = Image.new("L", SIZE)
    transfer.paste(mask, (0, 620))
    transfer.paste(255, (0, 668, SIZE[0], SIZE[1]))
    alpha = image.getchannel("A")
    front.putalpha(ImageChops.multiply(alpha, ImageChops.invert(transfer)))
    back.putalpha(ImageChops.multiply(alpha, transfer))
    return front, back


def compose(*layers):
    output = page()
    for layer in layers:
        output.alpha_composite(layer)
    return output


def save(image, name):
    bounds = image.getchannel("A").getbbox()
    if bounds is None or min(bounds[0], bounds[1], SIZE[0] - bounds[2], SIZE[1] - bounds[3]) < 40:
        raise ValueError(f"{name} does not clear the avatar canvas edge: {bounds}")
    image.save(HERE / f"{name}.png")
    print(name, bounds)


def default_layer(sex, name):
    return read(BASE / f"{name}-{sex}.png")


def main():
    clothing = read(HERE / "nguon-ao.png")
    props = read(HERE / "nguon-phu-kien.png")
    rider, rider_origin = isolate(clothing, (45, 180, 742, 980))
    cheer, cheer_origin = isolate(clothing, (772, 115, 1500, 975))
    hair, _ = isolate(props, (20, 60, 526, 490))
    glasses, _ = isolate(props, (540, 245, 1005, 450))
    helmet, _ = isolate(props, (1030, 50, 1517, 562))
    smile, _ = isolate(props, (130, 680, 428, 915))
    star, _ = isolate(props, (639, 645, 910, 913))
    heart, _ = isolate(props, (1130, 660, 1425, 925))
    man = ANCHORS["nam"]["head_anchors_px"]
    woman = ANCHORS["nu"]["head_anchors_px"]

    jacket = anchored(rider, rider_origin, (416, 242), (man["co"][0], man["co"][1] - 43), 1.22)
    uniform = anchored(cheer, cheer_origin, (1125, 325), (woman["co"][0], woman["co"][1] - 44), 1.32)
    undercut = place(hair, (520, 365), (338, 175))
    shade_width = 388
    shades = place(glasses, (shade_width, 115), (man["cau_kinh"][0] - shade_width / 2, man["cau_kinh"][1] - 62))
    fullface = place(helmet, (485, 535), (man["so"][0] - 242.5, man["so"][1] - 22))
    cheeks = default_layer("nu", "mieng-ma")
    cheeks.paste((0, 0, 0, 0), (558, 613, 647, 648))
    cheer_face = compose(
        cheeks,
        place(smile, (87, 64), (woman["mieng"][0] - 43.5, woman["mieng"][1] - 20)),
        place(star, (39, 39), (483, 591)),
        place(heart, (42, 38), (681, 590)),
    )
    blue_eyes = tint(default_layer("nu", "mat-trong"), "#2F6FD6")
    hair_source = read(HERE / "nguon-toc-sau-nu.png")
    fall, _ = isolate(hair_source, (180, 650, 850, 1350))
    back_hair = place(fall, (540, 555), (330, 442))
    front_hair, strands = split_front_hair(default_layer("nu", "toc-truoc"))
    for name, layer in {
        "ao-tay-dua-nam": jacket,
        "ao-co-dong-vien-nu": uniform,
        "toc-undercut-truoc": undercut,
        "kinh-ram-nam": shades,
        "non-fullface": fullface,
        "mat-co-dong-vien": cheer_face,
        "mat-xanh-lam": blue_eyes,
        "toc-sau-nu-ban-nhap": compose(back_hair, strands),
        "toc-truoc-nu-ban-nhap": front_hair,
    }.items():
        save(layer, name)

    save(compose(
        jacket, default_layer("nam", "dau-tron"), default_layer("nam", "mieng-ma"),
        default_layer("nam", "mat-trang"), tint(default_layer("nam", "mat-trong"), "#FF9F0F"),
        default_layer("nam", "mat-sang"), default_layer("nam", "long-may"), shades, undercut
    ), "nam-kinh")
    save(compose(jacket, fullface), "nam-mu")
    save(compose(
        back_hair, strands, uniform, default_layer("nu", "dau-tron"), cheer_face,
        default_layer("nu", "mat-trang"), blue_eyes, default_layer("nu", "mat-sang"),
        default_layer("nu", "long-may"), front_hair
    ), "nu")
    female_clothes = default_layer("nu", "than-NV0d")
    female_head = default_layer("nu", "dau-tron")
    female_features = compose(
        default_layer("nu", "mieng-ma"), default_layer("nu", "mat-trang"),
        tint(default_layer("nu", "mat-trong"), "#06F5E0"),
        default_layer("nu", "mat-sang"), default_layer("nu", "long-may"),
    )
    save(compose(female_clothes, fullface), "thu-cheo-mu")
    save(compose(
        back_hair, female_clothes, female_head, female_features, shades, strands, front_hair,
    ), "thu-cheo-kinh")
    save(compose(female_clothes, female_head, female_features, undercut), "thu-cheo-toc")


if __name__ == "__main__":
    main()
