"""Xuất sprite A2 và lớp thân Phi công riêng cho cảnh B."""
import json
from pathlib import Path
from runpy import run_path

from PIL import Image, ImageChops

OUT = Path(__file__).resolve().parents[1]
A2 = run_path(str(OUT.parent / "a2/dung-to.py"))
a, a1, layout = (A2[name] for name in ("a", "a1", "layout"))
SPRITES = OUT / "sprites"
LAYERS = OUT / "preview/lop"
ZOOM = 4
HANDS = {
    "nghi": (9, -16),
    "rut": a1.FIST,
    "vung": A2["SWING"],
    "gio": A2["RAISE"],
    "giu": a1.FIST,
    "nha": (16, -12.5),
}


def save(image, root, name):
    image.save(root / f"{name}.png", optimize=True)


def clean_key(image):
    red, green, blue, alpha = image.split()
    # Chỉ khử phần xanh nhô lên so với đỏ và lam ở viền bán trong suốt.
    edge = alpha.point(lambda n: 255 if n < 255 else 0)
    unclipped = ImageChops.lighter(red, blue)
    green = Image.composite(ImageChops.darker(green, unclipped), green, edge)
    return Image.merge("RGBA", (red, green, blue, alpha))


def anchor(sprite, fraction):
    return [dim * pos for dim, pos in zip(sprite.size, fraction)]


def trails():
    for name, colors in (
        ("thuong", ((118, 102, 131), (197, 189, 207))),
        ("pow", ((101, 36, 119), (231, 73, 131))),
    ):
        trail = Image.new("RGBA", (96, 8))
        for x in range(trail.width):
            progress = x / 95
            color = colors[progress >= .37]
            thickness = 1 + round(progress * 3)
            alpha = round(255 * min(1, 2.5 * progress))
            for y in range(4-thickness, 4+thickness):
                trail.putpixel((x, y), (*color, alpha))
        save(trail, SPRITES, f"vet-bay-{name}")


def main():
    SPRITES.mkdir(parents=True, exist_ok=True)
    LAYERS.mkdir(parents=True, exist_ok=True)
    pack = clean_key(a1.pack_art("a"))
    normal, pow_sprite = (clean_key(A2["ART"][state]) for state in ("thuong", "pow"))
    for filename, sprite in (("bua-deo", pack), ("bua", normal), ("dau-bo-pow", pow_sprite)):
        save(sprite, SPRITES, filename)
    icon = Image.new("RGBA", (48, 48))
    a1.brick.place_center(icon, normal, 24, 24, 39)
    save(icon, SPRITES, "icon-48")
    trails()
    cut = Image.new("RGBA", (240, 120))
    cut_origin = (120, 96)
    A2["slash"](cut, cut_origin, 4)
    cut_box = cut.getbbox()
    save(cut.crop(cut_box), SPRITES, "vet-chem")

    for state in ("thuong", "pow"):
        for index, frame in enumerate(A2["effect_frames"](state)):
            if index == 3:
                frame = frame.copy()
                frame.putalpha(frame.getchannel("A").point(lambda n: n * 58 // 100))
            save(clean_key(frame), SPRITES, f"no-{state}-{index}")

    for pose, hand in HANDS.items():
        body = layout.body_at(hand, ZOOM).copy()
        fore = body
        if pose in ("vung", "gio"):
            _, fore = layout.moved_arm(hand, ZOOM)
            body.alpha_composite(fore)
        save(body, LAYERS, f"than-{pose}")
        save(layout.hand_only(fore, hand, ZOOM), LAYERS, f"tay-{pose}")
    mask = a.head_mask(ZOOM)
    save(Image.merge("RGBA", (mask, mask, mask, mask)), LAYERS, "vung-dau")

    sizes = A2["SIZE"]
    design = A2["DESIGN"]
    data = {
        "toa_do": "px; sprite goc trai tren, P2 goc chan, truc Y huong xuong",
        "p2": {"chan_lop": a.FEET, "ty_le_lop": ZOOM, "tay": HANDS,
               "eo": a1.PACK, "eo_bo": (-13, -12), "nha": a1.RELEASE,
               "nghieng_deo": a1.PACK_TURN, "nghieng_rut": a1.DRAW_TURN},
        "bua-deo": {"canh_dai": sizes["thuong"], "neo": anchor(pack, design.grip), "kich_thuoc": pack.size},
        "bua": {"canh_dai_cam": sizes["thuong"], "canh_dai_bay": sizes["thuong"],
                "nam": anchor(normal, design.grip), "xoay": [dim / 2 for dim in normal.size],
                "kich_thuoc": normal.size, "vong_giay": 2},
        "dau-bo-pow": {"canh_dai_cam": sizes["pow"], "canh_dai_bay": sizes["pow"],
                       "nam": anchor(pow_sprite, design.pow_grip), "xoay": [dim / 2 for dim in pow_sprite.size],
                       "kich_thuoc": pow_sprite.size, "vong_giay": 0},
        "vet-chem": {"neo": [cut_origin[0]-cut_box[0], cut_origin[1]-cut_box[1]], "ty_le": .25},
        "nhip": {"rut": .14, "vung": .12, "gio": .12, "hoa": .25, "chem": .12,
                 "no_thuong": [0, .08, .18, .32, .46], "no_pow": [0, .12, .20, .42, .58]},
        "combat": {"id": "minotaur", "angles": [15, 65], "damage": 230, "crater": 20,
                   "shots": 1, "pierce": 0, "pow": 1.5, "pow_crater": .8},
        "attributes": {"attack": 25, "defence": 145, "agility": 145, "luck": 145},
        "delay_p8_tham_chieu": 5,
    }
    (SPRITES / "moc.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
