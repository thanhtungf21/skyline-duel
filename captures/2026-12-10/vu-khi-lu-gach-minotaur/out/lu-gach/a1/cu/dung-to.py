"""Ghép tờ duyệt Lu Gạch A1 từ ảnh ImageGen và khung thân ném MB-18 P2."""
import importlib.util
import sys
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

OUT = Path(__file__).resolve().parent
P2 = OUT.parents[4] / "mb18-tay-ngan/out/a-p2"
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("mb18_p2", P2 / "dung-p2.py")
p2 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(p2)
a = p2.a

# Tỉ lệ cạnh lớn nhất theo H, điểm nắm từ góc tờ hình đã cắt sát.
DESIGNS = {
    "a": ("Lu tròn", "Khối gạch nêm", (.72, .77), ((.27, .71), (.22, .67))),
    "b": ("Lu cao có quai", "Lõi lò vỡ", (.76, .78), ((.24, .75), (.29, .76))),
    "c": ("Giỏ gạch quai xách", "Khối gạch ba chấu", (.73, .78), ((.28, .69), (.22, .64))),
}
STATES = ("thuong", "pow")
SLOT = "#31495c"
OCCLUSION = "#ff658c"


@lru_cache
def concept(key, state):
    source = a.read(OUT / "nguon" / f"{key}-{state}.png")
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


def actor(key, state, zoom, facing=1, marks=False, combat=False):
    state_index = STATES.index(state)
    _, _, ratios, anchors = DESIGNS[key]
    image = concept(key, state)
    grip = tuple(fraction * axis for fraction, axis in zip(anchors[state_index], image.size))
    fist = p2.fist("brick")
    size = a.layer_size(zoom)
    held = a.on_canvas(image, size, grip, a.point(fist, zoom),
                       a.H * ratios[state_index] * zoom / max(image.size))
    if combat and state == "thuong":
        carry = a.on_canvas(image, size, (image.width * .61, image.height * .68),
                            a.point((-13, -12), zoom), a.H * ratios[0] * zoom / max(image.size))
        body = Image.alpha_composite(carry, pilot(zoom))
        brick, anchor, scale = p2.payload("brick")
        held = a.on_canvas(brick, size, anchor, a.point(fist, zoom), scale * zoom)
    else:
        body = pilot(zoom).copy()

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


def comparison():
    page = Image.new("RGBA", (1232, 1110), a.BG)
    a.title(page, "Lu Gạch · A1 Chọn dáng",
            "SD-11 / MB-18 P2  ·  Mỗi cột so dạng Thường với vật ném Pow")
    for i, (key, (name, pow_name, ratios, _)) in enumerate(DESIGNS.items()):
        x = 24 + 398 * i
        a.box(page, (x, 96, x + 386, 918))
        a.text(page, (x + 16, 110), f"{key.upper()}   {name}", 22, a.GOLD, True)
        for j, state in enumerate(STATES):
            center = x + 101 + 184 * j
            image = concept(key, state)
            label = "Thường" if j == 0 else "Pow"
            a.text(page, (center, 153), label, 18, bold=True, anchor="ma")
            a.text(page, (center, 181), name if j == 0 else pow_name, 14, a.MUTED, anchor="ma")
            place_center(page, image, center, 277, 174 * ratios[j])
            length = 174 * ratios[j]
            span(page, center - length / 2, 361, length, f"{ratios[j]:.2f} H".replace(".", ","))
            slot(page, center - 62, 414, 124, image, 118 * ratios[j])
            slot(page, center - 24, 552, 48, image, 48 * ratios[j])
            a.text(page, (center, 607), "Ô 48 px", 13, a.MUTED, anchor="ma")
            small = resize(image, 20)
            alpha = small.getchannel("A").point(lambda n: 255 if n >= 128 else 0)
            shadow = Image.new("RGBA", small.size, "#13222d")
            shadow.putalpha(alpha)
            for off, sample in ((-23, small), (23, shadow)):
                a.box(page, (center + off - 17, 635, center + off + 17, 667), "#d6d6c7")
                place_center(page, sample, center + off, 651, 20)
            a.text(page, (center, 675), "Màu / hình bóng · 20 px", 13, a.MUTED, anchor="ma")
            art, _ = actor(key, state, 3, marks=True)
            a.place_actor(page, art, (center - 21, 862), 3)
            collision = actor(key, state, 2 / 3)[1]
            a.text(page, (center, 885), f"Che vùng đầu · {collision} px ở 640", 12, a.MUTED, anchor="ma")
        a.text(page, (x + 193, 716), "Thử đặt cả món vào nắm P2 · góc cố định 0°", 14, a.MUTED, anchor="ma")

    a.text(page, (25, 934), "Đối chiếu cùng thước H", 18, a.GOLD, True)
    a.text(page, (25, 962), "Cỡ đeo hiện tại lấy từ carry_size. Sáu mẫu thu theo thước bên trên.", 14, a.MUTED)
    reference = [(a.read(a.ARSENAL / f"{name}.png"), p2.ITEMS[name]["carry_size"],
                  "Lu hiện tại" if name == "brick" else p2.LABEL[name])
                 for name in ("brick", "dart", "grenade")]
    reference.extend((concept(key, state), a.H * ratio, f"{key.upper()} {label}")
                     for key, (_, _, ratios, _) in DESIGNS.items()
                     for state, ratio, label in zip(STATES, ratios, ("Thường", "Pow")))
    for i, (image, size, label) in enumerate(reference):
        center = 78 + 134 * i
        place_center(page, image, center, 1026, size * 2)
        a.text(page, (center, 1067), label, 14, anchor="ma")
    page.convert("RGB").save(OUT / "brick-dang.png", optimize=True)


def preview(key):
    name = DESIGNS[key][0]
    zoom = 2 / 3
    page = p2.stage(zoom, platforms=False)
    a.text(page, (22, 18), f"{key.upper()} · {name}", 23, bold=True, stroke=2)
    a.text(page, (22, 49), "Bến Mây · 640 × 360 · Concept P2", 14, stroke=2)
    positions = (50, 182, 300, 431, 551)
    labels = ("Lu hiện tại", "Đeo lu, cầm gạch", "Cầm Pow", "Thử nắm lu", "Thử nắm Pow")
    for index, (x, label) in enumerate(zip(positions, labels)):
        feet = (x, 275)
        state = "pow" if index in (2, 4) else "thuong"
        facing = -1 if index == 4 else 1
        if index == 0:
            art = p2.render_actor("brick", zoom, integrated=True)
            legacy = a.read(a.ARSENAL / "brick.png")
            carry = a.on_canvas(legacy, art.size, (legacy.width * .61, legacy.height * .68),
                                a.point((-13, -12), zoom), 19 * zoom / max(legacy.size))
            art = Image.alpha_composite(carry, art)
        else:
            art, overlap = actor(key, state, zoom, facing, marks=index >= 3, combat=index == 1)
            if index >= 3:
                a.text(page, (x, 304), f"Che đầu: {overlap} px", 12, a.MUTED, anchor="ma")
        a.place_actor(page, art, feet, zoom, facing=facing)
        if index in (1, 2):
            angle = 25 if index == 1 else 65
            page.alpha_composite(p2.aim_guide(page.size, feet, facing, angle, zoom,
                                             "Cung có kim", True, p2.launch("brick")))
        a.text(page, (x, 285), label, 13, bold=True, anchor="ma")
    a.text(page, (321, 334), "Lam: điểm nắm   ·   Lục: điểm nhả   ·   Hồng: vùng đầu bị che",
           13, a.MUTED, anchor="ma")
    page.convert("RGB").save(OUT / f"brick-640-{key}.png", optimize=True)


if __name__ == "__main__":
    comparison()
    for key, (_, _, ratios, anchors) in DESIGNS.items():
        preview(key)
        for state, ratio, fraction in zip(STATES, ratios, anchors):
            sprite = concept(key, state)
            grip = tuple(round(t * n) for t, n in zip(fraction, sprite.size))
            print(key, state, sprite.size, grip, ratio,
                  [actor(key, state, zoom)[1] for zoom in (2 / 3, 1, 4)])
