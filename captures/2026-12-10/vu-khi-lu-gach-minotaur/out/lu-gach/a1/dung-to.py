"""Ghép tờ duyệt Lu Gạch A1 từ ảnh ImageGen và khung thân ném MB-18 P2."""
import importlib.util
import sys
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

OUT = Path(__file__).resolve().parent
P2 = OUT.parents[3] / "mb18-tay-ngan/out/a-p2"
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("mb18_p2", P2 / "dung-p2.py")
p2 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(p2)
a = p2.a

# Cạnh dài nhất theo H. Điểm nắm Pow lấy từ tỉ lệ ảnh đã cắt sát của tờ cũ.
DESIGNS = {
    "a": ("Lu tròn", .72, .77, (.22, .67)),
    "b": ("Lu cao hai quai", .76, .78, (.29, .76)),
    "c": ("Giỏ quai vòng", .73, .78, (.22, .64)),
}
BRICK_RATIO = .30
GAME_ZOOM = 2 / 3
LOWER_POW = 6  # 6 px ở 960×540, tức 4 px ở 640×360.

SLOT = "#31495c"
OCCLUSION = "#ff658c"


@lru_cache
def concept(state, key=None):
    name = "vien-gach.png" if state == "brick" else f"{key}-{state}.png"
    source = a.read(OUT / "nguon" / name)
    # Chroma key chỉ dùng khi ghép tờ concept. Giữ ảnh ImageGen nguyên gốc.
    red, green, blue, alpha = source.split()
    excess = ImageChops.subtract(green, ImageChops.lighter(red, blue))
    mask = excess.point(lambda value: 255 - min(255, max(0, (value - 16) * 8)))
    source.putalpha(ImageChops.multiply(alpha, mask))
    return source.crop(source.getbbox())


def resize(image, length):
    scale = length / max(image.size)
    size = tuple(max(1, round(axis * scale)) for axis in image.size)
    return image.resize(size, Image.Resampling.LANCZOS)


def place_center(page, image, x, y, length):
    image = resize(image, length)
    page.alpha_composite(image, (round(x - image.width / 2), round(y - image.height / 2)))


def slot(page, x, y, size, image, length):
    a.box(page, (x, y, x + size - 1, y + size - 1), SLOT)
    place_center(page, image, x + size / 2, y + size / 2, length)


def span(page, x, y, length, label):
    a.line(page, ((x, y), (x + length, y)), a.GOLD)
    for end in (x, x + length):
        a.line(page, ((end, y - 4), (end, y + 4)), a.GOLD)
    a.text(page, (x + length / 2, y + 8), label, 13, a.GOLD, anchor="ma")


@lru_cache
def pilot(zoom):
    body = a.read(P2 / "than-cam-nem-x4.png")
    if body.size != a.layer_size(zoom):
        body = body.resize(a.layer_size(zoom), Image.Resampling.LANCZOS)
    origin, scale, layers = p2.pilot_head()
    for layer in layers:
        body.alpha_composite(a.on_canvas(layer, body.size, (0, 0), a.point(origin, zoom), scale * zoom))
    return body


def actor(key, state, zoom, facing=1, marks=False, lower=0):
    _, pack_ratio, pow_ratio, pow_grip = DESIGNS[key]
    size = a.layer_size(zoom)
    fist = p2.fist("brick")
    body = pilot(zoom).copy()
    if state == "brick":
        pack = concept("thuong", key)
        carry = a.on_canvas(pack, size, (pack.width * .61, pack.height * .68),
                            a.point((-13, -12), zoom), a.H * pack_ratio * zoom / max(pack.size))
        body = Image.alpha_composite(carry, body)
        image, ratio, grip_fraction = concept("brick"), BRICK_RATIO, (.34, .70)
    else:
        image, ratio, grip_fraction = concept("pow", key), pow_ratio, pow_grip

    scale = a.H * ratio / max(image.size)
    gx, gy = (fraction * axis for fraction, axis in zip(grip_fraction, image.size))
    # Hạ vật bằng cách đổi điểm tiếp xúc trên sprite, giữ nguyên tâm nắm P2.
    held = a.on_canvas(image, size, (gx, gy - lower / scale),
                       a.point(fist, zoom), scale * zoom)

    # Giữ nếp tay của khung liền và đưa ngón tay lên trên điểm tiếp xúc.
    hand_mask = Image.new("L", size)
    x, y = a.point(fist, zoom)
    radius = 3.1 * zoom
    ImageDraw.Draw(hand_mask).ellipse((x - radius, y - radius, x + radius, y + radius), fill=255)
    fingers = body.copy()
    fingers.putalpha(ImageChops.multiply(body.getchannel("A"), hand_mask))
    body.alpha_composite(held)
    body.alpha_composite(fingers)
    overlap = a.count_overlap(held, a.head_mask(zoom))

    if marks:
        covered = ImageChops.multiply(a.head_mask(zoom), held.getchannel("A").point(lambda n: 255 if n else 0))
        tint = Image.new("RGBA", size, OCCLUSION)
        tint.putalpha(covered.point(lambda n: n * 2 // 3))
        body.alpha_composite(tint)
        draw = ImageDraw.Draw(body)
        r = max(1.5, zoom * .85)
        draw.ellipse((x-r, y-r, x+r, y+r), outline=a.CYAN, width=max(1, round(zoom / 2)))
        x, y = a.point(p2.launch("brick"), zoom)
        draw.ellipse((x-r, y-r, x+r, y+r), outline=a.GREEN, width=max(1, round(zoom / 2)))

    return (ImageOps.mirror(body) if facing == -1 else body), overlap


def silhouette(image):
    shadow = Image.new("RGBA", image.size, "#13222d")
    shadow.putalpha(image.getchannel("A").point(lambda n: 255 if n >= 128 else 0))
    return shadow


def comparison():
    page = Image.new("RGBA", (1232, 1000), a.BG)
    a.title(page, "Lu Gạch · A1 Chọn dáng",
            "SD-11 / MB-18 P2   ·   Một viên gạch ném thường   ·   Một bao đầy gạch ném Pow")
    for i, (key, (name, pack_ratio, pow_ratio, _)) in enumerate(DESIGNS.items()):
        x = 24 + 398 * i
        a.box(page, (x, 96, x + 386, 716))
        a.text(page, (x + 16, 112), f"{key.upper()}   {name}", 22, a.GOLD, True)
        samples = (
            ("Đeo lưng", concept("thuong", key), pack_ratio),
            ("Ném thường", concept("brick"), BRICK_RATIO),
            ("Ném Pow", concept("pow", key), pow_ratio),
        )
        for j, (label, image, ratio) in enumerate(samples):
            center = x + 70 + 123 * j
            a.text(page, (center, 156), label, 16, bold=True, anchor="ma")
            length = 144 * ratio
            place_center(page, image, center, 244, length)
            span(page, center - length / 2, 319, length, f"{ratio:.2f} H".replace(".", ","))

        pack = samples[0][1]
        slot(page, x + 18, 390, 104, pack, 104 * pack_ratio)
        slot(page, x + 46, 530, 48, pack, 48 * pack_ratio)
        a.text(page, (x + 70, 502), "Ô 104 px", 13, a.MUTED, anchor="ma")
        a.text(page, (x + 70, 586), "Ô 48 px", 13, a.MUTED, anchor="ma")

        for j, state in enumerate(("brick", "pow"), 1):
            center = x + 70 + 123 * j
            for yy, label in ((382, "P2 · góc 0°"), (549, "Mặt nạ vùng đầu")):
                a.text(page, (center, yy), label, 13, a.MUTED, anchor="ma")
            for yy, marks in ((535, False), (677, True)):
                rendered, _ = actor(key, state, 2.5, marks=marks)
                a.place_actor(page, rendered, (center - 23, yy), 2.5)
            overlap = actor(key, state, GAME_ZOOM)[1]
            a.text(page, (center, 691), f"{overlap} px² ở 640×360", 13, a.MUTED, anchor="ma")

    a.text(page, (24, 737), "Đối chiếu cỡ nhỏ", 20, a.GOLD, True)
    a.text(page, (24, 767), "H = 33 px ở 960×540   ·   Phi Tiêu 25 px   ·   Lựu Đạn 28 px", 14, a.MUTED)
    reference = [("Phi Tiêu", a.read(a.ARSENAL / "dart.png"), p2.ITEMS["dart"]["carry_size"]),
                 ("Lựu Đạn", a.read(a.ARSENAL / "grenade.png"), p2.ITEMS["grenade"]["carry_size"]),
                 ("Gạch", concept("brick"), a.H * BRICK_RATIO)]
    for key, (_, pack_ratio, pow_ratio, _) in DESIGNS.items():
        reference.extend(((f"{key.upper()} · Đeo", concept("thuong", key), a.H * pack_ratio),
                          (f"{key.upper()} · Pow", concept("pow", key), a.H * pow_ratio)))
    for i, (label, image, size) in enumerate(reference):
        center = 257 + i * 108
        a.text(page, (center, 800), label, 14, bold=True, anchor="ma")
        small = resize(image, 20)
        for y, sample, length in (
            (839, image, size * 20 / p2.ITEMS["grenade"]["carry_size"]),
            (891, small, 20),
            (943, silhouette(small), 20),
        ):
            a.box(page, (center - 28, y - 18, center + 28, y + 18), "#d6d6c7")
            place_center(page, sample, center, y, length)
    a.text(page, (24, 832), "Cùng tỉ lệ · Lựu Đạn 20 px", 14, a.MUTED)
    a.text(page, (24, 884), "Mỗi hình · 20 px", 14, a.MUTED)
    a.text(page, (24, 936), "Hình bóng · 20 px", 14, a.MUTED)
    page.convert("RGB").save(OUT / "brick-dang.png", optimize=True)


def preview(key):
    name = DESIGNS[key][0]
    page = p2.stage(GAME_ZOOM, platforms=False)
    a.text(page, (22, 18), f"{key.upper()} · {name}", 23, bold=True, stroke=2)
    a.text(page, (22, 49), "Bến Mây · 640×360 · Khung cầm ném P2", 14, stroke=2)
    poses = (
        (83, "Đeo bao, cầm gạch", "brick", False, 0),
        (239, "Ôm bao Pow", "pow", False, 0),
        (392, "Pow · che đầu", "pow", True, 0),
        (541, "Pow · hạ 4 px", "pow", True, LOWER_POW),
    )
    for x, label, state, marks, lower in poses:
        feet = (x, 275)
        rendered, overlap = actor(key, state, GAME_ZOOM, marks=marks, lower=lower)
        a.place_actor(page, rendered, feet, GAME_ZOOM)
        if not marks:
            angle = 25 if state == "brick" else 65
            page.alpha_composite(p2.aim_guide(page.size, feet, 1, angle, GAME_ZOOM,
                                             "Cung có kim", True, p2.launch("brick")))
        a.text(page, (x, 284), label, 13, bold=True, anchor="ma")
        if marks:
            a.text(page, (x, 305), f"{overlap} px²", 13, a.MUTED, anchor="ma")
    a.text(page, (320, 334), "Lam · tâm nắm    Lục · điểm nhả    Hồng · vùng đầu bị che",
           13, a.MUTED, anchor="ma")
    page.convert("RGB").save(OUT / f"brick-640-{key}.png", optimize=True)


if __name__ == "__main__":
    comparison()
    for key in DESIGNS:
        preview(key)
        print(key, "thường / Pow / Pow hạ 4 px:",
              actor(key, "brick", GAME_ZOOM)[1],
              actor(key, "pow", GAME_ZOOM)[1],
              actor(key, "pow", GAME_ZOOM, lower=LOWER_POW)[1])
