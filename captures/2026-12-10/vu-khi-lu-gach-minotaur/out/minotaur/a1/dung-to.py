"""Ghép và đo tờ A1 SD-11. Chạy bằng python3 với Pillow."""
import importlib.util
import sys
from dataclasses import dataclass
from functools import lru_cache
from math import radians
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageOps

OUT = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location(
    "brick_a1", OUT.parents[1] / "lu-gach/a1/dung-to.py"
)
brick = importlib.util.module_from_spec(spec)
spec.loader.exec_module(brick)
a, p2 = brick.a, brick.p2
GAME_ZOOM = 2 / 3
FIST = p2.fist("brick")
RELEASE = (38, -17)
PACK = (-13, -13)
PACK_TURN = -78
DRAW_TURN = 27
POW_RATIO = .80
STATES = ("thuong", "pow")
OCCLUSION = "#ff658c"


@dataclass(frozen=True)
class Design:
    name: str
    ratio: float
    grip: tuple
    pow_grip: tuple


DESIGNS = {
    "a": Design("Búa chiến đầu bò", .76, (.24, .63), (.31, .65)),
    "b": Design("Rìu hai lưỡi sừng", .78, (.26, .50), (.30, .61)),
    "c": Design("Chùy gai đầu bò", .74, (.23, .55), (.31, .59)),
}


@lru_cache
def concept(key, state):
    source = a.read(OUT / "nguon" / f"{key}-{state}.png")
    red, green, blue, alpha = source.split()
    excess = ImageChops.subtract(green, ImageChops.lighter(red, blue))
    mask = excess.point(lambda value: 255 - min(255, max(0, (value - 16) * 8)))
    source.putalpha(ImageChops.multiply(alpha, mask))
    return source.crop(source.getbbox())


def pack_art(key):
    image = concept(key, "thuong").copy()
    x, y = grip_point(image, DESIGNS[key].grip)
    width = image.width
    # Khoen da giữ cán trong tư thế đeo, đặt quanh bề dày của cán.
    band = (.25 * image.height if key == "b" else .32 * image.height)
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle(
        (x - .026 * width, y - .50 * band, x + .028 * width, y + .50 * band),
        radius=.009 * width, fill="#674535", outline="#231c29", width=round(.01 * width),
    )
    draw.line((x - .011 * width, y - .39 * band, x - .011 * width, y + .33 * band),
              fill="#cb9969", width=round(.008 * width))
    return image


def grip_point(image, fraction):
    return tuple(length * value for length, value in zip(image.size, fraction))


def layer(image, ratio, fraction, at, turn, zoom):
    # Giảm mẫu trước khi xoay để nét mảnh không vỡ ở cỡ trận.
    reduced = brick.resize(image, a.H * ratio * zoom * 4)
    return a.on_canvas(
        reduced, a.layer_size(zoom), grip_point(reduced, fraction), a.point(at, zoom),
        a.H * ratio * zoom / max(reduced.size), radians(turn),
    )


def weapon_layer(key, state, zoom):
    design = DESIGNS[key]
    if state == "pack":
        return layer(pack_art(key), design.ratio, design.grip, PACK, PACK_TURN, zoom)
    if state == "pow":
        return layer(concept(key, state), POW_RATIO, design.pow_grip, FIST, 0, zoom)
    turn = DRAW_TURN if state == "draw" else 0
    return layer(concept(key, "thuong"), design.ratio, design.grip, FIST, turn, zoom)


def actor(key, state, zoom, facing=1, marks=False):
    body = brick.pilot(zoom).copy()
    held = weapon_layer(key, state, zoom)
    if state == "pack":
        body = Image.alpha_composite(held, body)
    else:
        hand_mask = Image.new("L", body.size)
        x, y = a.point(FIST, zoom)
        r = 3 * zoom
        ImageDraw.Draw(hand_mask).ellipse((x-r, y-r, x+r, y+r), fill=255)
        fingers = body.copy()
        fingers.putalpha(ImageChops.multiply(body.getchannel("A"), hand_mask))
        body.alpha_composite(held)
        body.alpha_composite(fingers)
        if marks:
            covered = ImageChops.multiply(a.head_mask(zoom), binary_alpha(held, 1))
            tint = Image.new("RGBA", body.size, OCCLUSION)
            tint.putalpha(covered.point(lambda n: n * 2 // 3))
            body.alpha_composite(tint)
            mark(body, FIST, zoom, a.CYAN)
            mark(body, RELEASE, zoom, a.GREEN)
    return ImageOps.mirror(body) if facing < 0 else body


def mark(body, point, zoom, color):
    x, y = a.point(point, zoom)
    r = max(1.3, zoom * .85)
    ImageDraw.Draw(body).ellipse((x-r, y-r, x+r, y+r), outline=color,
                                 width=max(1, round(zoom / 2)))


def binary_alpha(image, threshold):
    return image.getchannel("A").point(lambda n: 255 if n >= threshold else 0)


def silhouette(image):
    shadow = Image.new("RGBA", image.size, "#13222d")
    shadow.putalpha(binary_alpha(image, 128))
    return shadow


def overlap(key, state, zoom, facing):
    held, head = weapon_layer(key, state, zoom), a.head_mask(zoom)
    if facing < 0:
        held, head = ImageOps.mirror(held), ImageOps.mirror(head)
    return a.count_overlap(held, head)


def comparison():
    page = Image.new("RGBA", (1232, 1040), a.BG)
    a.title(page, "Búa Minotaur · A1 Chọn dáng",
            "SD-11 / MB-18 P2   ·   Vật ném một tay   ·   Pow hóa đầu bò lửa hai sừng")
    for i, (key, design) in enumerate(DESIGNS.items()):
        x = 24 + 398 * i
        a.box(page, (x, 94, x + 386, 753))
        a.text(page, (x + 16, 111), f"{key.upper()}   {design.name}", 23, a.GOLD, True)
        for j, state in enumerate(STATES):
            center = x + 72 + 121 * j
            label, ratio = ("Búa thường", design.ratio) if j == 0 else ("Pow", POW_RATIO)
            a.text(page, (center, 161), label, 15, bold=True, anchor="ma")
            brick.place_center(page, concept(key, state), center, 242, 140 * ratio)
            brick.span(page, center - 70 * ratio, 310, 140 * ratio,
                       f"{ratio:.2f} H".replace(".", ","))
        a.text(page, (x + 318, 161), "Đeo lưng", 15, bold=True, anchor="ma")
        hanger = pack_art(key).rotate(-PACK_TURN, Image.Resampling.BICUBIC, expand=True)
        hanger = hanger.crop(hanger.getbbox())
        brick.place_center(page, hanger, x + 282, 246, 53)
        a.place_actor(page, actor(key, "pack", 2.05), (x + 341, 294), 2.05)
        a.text(page, (x + 318, 327), "Móc da", 13, a.MUTED, anchor="ma")

        a.text(page, (x + 16, 367), "Ô trang bị", 15, bold=True)
        brick.slot(page, x + 16, 403, 104, concept(key, "thuong"), 84)
        a.text(page, (x + 68, 514), "104 px", 13, a.MUTED, anchor="ma")
        brick.slot(page, x + 44, 566, 48, concept(key, "thuong"), 39)
        a.text(page, (x + 68, 621), "48 px", 13, a.MUTED, anchor="ma")
        for j, state in enumerate(STATES):
            center = x + 190 + 119 * j
            a.text(page, (center, 368), "Cầm thường" if j == 0 else "Cầm Pow",
                   15, bold=True, anchor="ma")
            for y, marks in ((516, False), (677, True)):
                a.place_actor(page, actor(key, state, 2.16, marks=marks), (center - 16, y), 2.16)
            covered = overlap(key, state, GAME_ZOOM, 1)
            a.text(page, (center, 717), f"Che đầu {covered} px²", 13, a.MUTED, anchor="ma")

        a.text(page, (x + 250, 551), "Mặt nạ vùng đầu", 13, a.MUTED, anchor="ma")

    a.text(page, (24, 771), "Đối chiếu cỡ nhỏ", 20, a.GOLD, True)
    a.text(page, (24, 802), "H = 33 px ở 960×540   ·   Lam: tâm nắm   ·   Lục: điểm nhả   ·   Hồng: vùng che đầu",
           15, a.MUTED)
    references = [
        (label, a.read(a.ARSENAL / f"{key}.png"), p2.ITEMS[key]["carry_size"])
        for label, key in (("Phi Tiêu", "dart"), ("Lựu Đạn", "grenade"))
    ]
    for key, design in DESIGNS.items():
        references.extend((
            (f"{key.upper()} · Thường", concept(key, "thuong"), a.H * design.ratio),
            (f"{key.upper()} · Pow", concept(key, "pow"), a.H * POW_RATIO),
        ))
    for i, (label, image, length) in enumerate(references):
        x = 295 + 119 * i
        a.text(page, (x, 841), label, 14, bold=True, anchor="ma")
        small = brick.resize(image, 20)
        for y, sample, size in (
            (882, image, length * 20 / p2.ITEMS["grenade"]["carry_size"]),
            (937, small, 20),
            (992, silhouette(small), 20),
        ):
            a.box(page, (x - 31, y - 19, x + 31, y + 19), "#d6d6c7")
            brick.place_center(page, sample, x, y, size)
    for y, label in ((873, "Cùng tỉ lệ · Lựu Đạn 20 px"),
                     (928, "Mỗi hình · 20 px"), (983, "Hình bóng · 20 px")):
        a.text(page, (24, y), label, 15, a.MUTED)
    save(page, "minotaur-dang.png")


def preview(key):
    page = p2.stage(GAME_ZOOM, platforms=False)
    a.text(page, (22, 18), f"{key.upper()} · {DESIGNS[key].name}", 23, bold=True, stroke=2)
    a.text(page, (22, 49), "Bến Mây · 640×360 · Khung concept cầm ném P2", 15, stroke=2)
    poses = (("Đeo lưng", "pack"), ("Vừa rút", "draw"), ("Cầm thường", "thuong"), ("Cầm Pow", "pow"))
    for y, facing in ((172, 1), (272, -1)):
        for index, (label, state) in enumerate(poses):
            x = 75 + index * 155
            feet = (x, y)
            if facing > 0:
                a.line(page, ((x - 29, y + 2), (x + 29, y + 2)), "#2b4460", 3)
                a.line(page, ((x - 29, y + 1), (x + 29, y + 1)), "#eed098")
            marks = facing < 0 and state in STATES
            a.place_actor(page, actor(key, state, GAME_ZOOM, facing, marks), feet, GAME_ZOOM, facing)
            if facing > 0 and state in STATES:
                page.alpha_composite(p2.aim_guide(
                    page.size, feet, facing, 25 if state == "thuong" else 65, GAME_ZOOM,
                    "Cung có kim", True, RELEASE,
                ))
            a.text(page, (x, y + 10), label, 14, bold=True, anchor="ma", stroke=2)
            if marks:
                covered = overlap(key, state, GAME_ZOOM, facing)
                a.text(page, (x, y + 31), f"Che đầu {covered} px²", 13, anchor="ma", stroke=2)
    a.text(page, (320, 331), "Lam · tâm nắm     Lục · điểm nhả     Hồng · vùng che đầu",
           13, anchor="ma", stroke=2)
    save(page, f"minotaur-640-{key}.png")


def save(page, filename):
    page.convert("RGB").save(OUT / filename, optimize=True)


if __name__ == "__main__":
    comparison()
    for key in DESIGNS:
        preview(key)
        for state in ("draw", *STATES):
            counts = [
                tuple(overlap(key, state, zoom, facing) for facing in (1, -1))
                for zoom in (GAME_ZOOM, 1, 4)
            ]
            print(key, state, counts)
