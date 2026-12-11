"""Tách sprite A2 và các lớp thân P2 dùng riêng cho bản nháp Godot."""
import json
from pathlib import Path
from runpy import run_path

from PIL import Image, ImageChops

OUT = Path(__file__).resolve().parents[1]
A2 = run_path(str(OUT.parent / "a2/dung-to.py"))
a, a1, p2 = (A2[key] for key in ("a", "a1", "p2"))
SPRITES = OUT / "sprites"
LAYERS = OUT / "preview/lop"
ZOOM = 4
HANDS = {
    "nghi": A2["REST_HAND"],
    "rut": (-6, -15),
    "chuyen": (-.25, -13.5),
    "giu": A2["FIST"],
    "nha": (16, -12.5),
}


def save(image, root, name):
    image.save(root / f"{name}.png", optimize=True)


def clean_key(image):
    # Giữ mặt nạ đã duyệt, bỏ RGB xanh của nền còn dính trong viền trước khi Godot lấy mipmap.
    red, green, blue, alpha = image.split()
    green = ImageChops.darker(green, ImageChops.lighter(red, blue))
    return Image.merge("RGBA", (red, green, blue, alpha))


def pixel_anchor(sprite, fraction):
    return [size * pos for size, pos in zip(sprite.size, fraction)]


def main():
    SPRITES.mkdir(exist_ok=True)
    LAYERS.mkdir(exist_ok=True)
    pack, brick, pow_jar = (clean_key(A2[key]) for key in ("PACK", "BRICK", "POW"))
    for name, sprite in (("lu-deo", pack), ("gach", brick), ("lu-pow", pow_jar)):
        save(sprite, SPRITES, name)
    icon = Image.new("RGBA", (48, 48))
    a1.place_center(icon, pack, 24, 24, 48 * .72)
    save(icon, SPRITES, "icon-48")

    # Bảng vệt lấy màu và ba mức sáng từ vệt A2. Khi chạy, Godot co giãn và xoay theo tiếp tuyến.
    trail = Image.new("RGBA", (96, 8))
    for x in range(trail.width):
        t = x / (trail.width - 1)
        color = (255, 196, 132) if t >= .60 else (255, 138, 83) if t >= .25 else (142, 82, 62)
        thickness = 1 + round(3 * t)
        for y in range(4 - thickness, 4 + thickness):
            trail.putpixel((x, y), (*color, round(255 * min(1, 2.5 * t))))
    save(trail, SPRITES, "vet-bay")

    for variant in ("thuong", "pow"):
        frames = A2["effect_frames"](variant == "pow")
        for index, frame in enumerate(frames):
            if index == 3:
                red, green, blue, alpha = frame.split()
                green = ImageChops.darker(green, red.point(lambda n: n * 83 // 100))
                frame = Image.merge("RGBA", (red, green, blue, alpha.point(lambda n: n * 60 // 100)))
            save(clean_key(frame), SPRITES, f"no-{variant}-{index}")

    for key, hand in HANDS.items():
        body = A2["body_at"](hand, ZOOM)
        save(body, LAYERS, f"than-{key}")
        save(A2["hand_only"](body, hand, ZOOM), LAYERS, f"tay-{key}")
    upper, fore = A2["moved_arm"](A2["SUPPORT"], ZOOM, far=True)
    save(Image.alpha_composite(upper, fore), LAYERS, "tay-do-sau")
    save(A2["hand_only"](fore, A2["SUPPORT"], ZOOM), LAYERS, "tay-do-truoc")
    mask = a.head_mask(ZOOM)
    Image.merge("RGBA", (mask, mask, mask, mask)).save(LAYERS / "vung-dau.png")

    jar_scale = A2["AIR_POW"] / max(pow_jar.size)
    jar_grip = pixel_anchor(pow_jar, (.38, A2["POW_GRIP"][1]))
    support = a.move(jar_grip, a.delta(A2["SUPPORT"], A2["FIST"]), 1 / jar_scale)
    data = {
        "toa_do": "px; sprite goc trai tren, P2 goc chan, truc Y huong xuong",
        "p2": {"chan_lop": a.FEET, "ty_le_lop": ZOOM, "tay": HANDS, "tay_do": A2["SUPPORT"],
               "eo": A2["STOW"], "eo_bo": (-13, -11), "nha": A2["LAUNCH"]},
        "lu-deo": {"canh_dai": .72 * a.H, "neo": pixel_anchor(pack, A2["PACK_ANCHOR"])},
        "gach": {"canh_dai_cam": .30 * a.H, "canh_dai_bay": A2["AIR_BRICK"],
                 "nam": pixel_anchor(brick, A2["BRICK_GRIP"]),
                 "xoay": [axis / 2 for axis in brick.size], "vong_giay": 2, "goc_sprite": 20},
        "lu-pow": {"canh_dai_cam": A2["AIR_POW"], "canh_dai_bay": A2["AIR_POW"],
                   "nam": jar_grip, "do": support, "xoay": [axis / 2 for axis in pow_jar.size], "vong_giay": 1},
        "nhip": {"rut": .16, "go": .12, "rung": .25,
                 "no_thuong": [0, .08, .17, .31, .46], "no_pow": [0, .14, .25, .42, .60]},
    }
    (SPRITES / "moc.json").write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    main()
