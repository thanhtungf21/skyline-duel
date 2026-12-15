"""Tách nền ảnh ImageGen và dựng năm tờ duyệt cổng A bằng Pillow."""
from dataclasses import dataclass
from functools import lru_cache
import json
from math import cos, hypot, pi, sin
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
BODY = ROOT / "art/equipment/body/chuan"
ARSENAL = ROOT / "art/equipment/arsenal"
LAYERS = json.loads((BODY / "layers.json").read_text())
SCALE = Image.Resampling.LANCZOS
FONTS = Path("/usr/share/fonts/truetype/dejavu")
INK, MUTED = "#f7f0dd", "#bdcedb"
BOARD, CARD, EDGE, WELL = "#142130", "#213247", "#3d5267", "#d5e0e9"
LAYER_SIZE, ART_SIZE = 768, 690


@dataclass(frozen=True)
class Layer:
    slug: str
    name: str
    direction: int
    fraction: float = 1
    phase: float = 0

    @property
    def arrow(self):
        return "↻" if self.direction == 1 else "↺"


@dataclass(frozen=True)
class Tier:
    number: int
    name: str
    palette: str
    color: str
    period: float
    diameter: float
    layers: tuple[Layer, ...]

    @property
    def label(self):
        return f"Mốc {self.number} · {self.name}"


TIERS = (
    Tier(1, "Thủy triều", "Lam biển · băng lam", "#8aeafa", 22, 1.14, (
        Layer("01-vanh-thuy-trieu", "Vành sóng", 1),
    )),
    Tier(2, "Sao san hô", "Hồng san hô · ngà", "#ff9cb2", 14, 1.18, (
        Layer("02-ma-phap-tran", "Vòng đôi và sao", 1),
    )),
    Tier(3, "Ấn gió", "Chàm · oải hương", "#c1b7ff", 9, 1.21, (
        Layer("03-vanh-an-gio", "Vành phù hiệu", -1),
        Layer("03-da-giac", "Khung lục giác", 1, .645, 13),
    )),
    Tier(4, "Lá kép", "Ngọc bích · bạc hà", "#a1f1cc", 7, 1.25, (
        Layer("04-vanh-la-kep", "Vành lá kép", 1),
        Layer("04-nhip-canh", "Vành cánh xoáy", -1, .64, 13),
        Layer("04-nhan-suong", "Hoa sáu cánh", 1, .34, -14),
    )),
    Tier(5, "Dát vàng", "Vàng mật · trắng ngà", "#ffe392", 5, 1.29, (
        Layer("05-vanh-vang", "Vành khảm vàng", -1),
        Layer("05-vanh-kham-nga", "Khung bát giác khảm ngà", 1, .66, -14),
        Layer("05-loi-mat-troi", "Ấn mặt trời", -1, .37, 8),
    )),
)


@lru_cache
def font(size, bold=False):
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(str(FONTS / name), size)


def label(draw, xy, value, size=20, color=INK, bold=False, anchor=None):
    draw.text(xy, value, font=font(size, bold), fill=color, anchor=anchor)


def board(size, title, summary, transparent=False):
    sheet = Image.new("RGBA", size, (0, 0, 0, 0) if transparent else BOARD)
    draw = ImageDraw.Draw(sheet)
    if transparent:
        draw.rounded_rectangle((18, 16, size[0] - 19, 110), radius=18, fill=BOARD)
    label(draw, (42, 25), title, 36, bold=True)
    label(draw, (44, 77), summary, 19, MUTED)
    return sheet, draw


def paste_center(sheet, sprite, center):
    sheet.alpha_composite(sprite, tuple(round(v - n / 2) for v, n in zip(center, sprite.size)))


def asset(path):
    with Image.open(path) as im:
        return im.convert("RGBA")


def key_background(source):
    """Tách chroma, giữ màu jade bên trong và khử màu nền ở pixel chuyển tiếp."""
    rgb = source.convert("RGB")
    red, green, blue = rgb.split()
    dominance = ImageChops.subtract(green, ImageChops.lighter(red, blue))
    pure_green = dominance.point(lambda value: 255 if value >= 152 else 0)
    near_background = pure_green.filter(ImageFilter.MaxFilter(5))
    pixels = []
    for (r, g, b), delta, background, edge in zip(rgb.getdata(), dominance.getdata(),
                                                pure_green.getdata(), near_background.getdata()):
        if background:
            pixels.append((0, 0, 0, 0))
        elif edge and delta > 10:
            alpha = 1 - delta / 165
            pixels.append((min(255, round(r / alpha)),
                           max(0, min(255, round((g - 255 * (1 - alpha)) / alpha))),
                           min(255, round(b / alpha)), round(255 * alpha)))
        else:
            pixels.append((r, g, b, 255))
    result = Image.new("RGBA", rgb.size)
    result.putdata(pixels)
    return result


def prepare_sprite(layer):
    source = asset(OUT / "nguon" / f"{layer.slug}.png")
    keyed = key_background(source)
    bbox = keyed.getbbox()
    assert bbox and 0 < bbox[0] < bbox[2] < source.width and 0 < bbox[1] < bbox[3] < source.height, layer.slug
    cropped = keyed.crop(bbox)
    assert min(cropped.size) >= 512, (layer.slug, cropped.size)
    if layer.fraction == 1:
        assert abs(cropped.width / cropped.height - 1) < .10, (layer.slug, cropped.size)
        cropped = cropped.resize((ART_SIZE, ART_SIZE), SCALE)
    else:
        # Use the maximum radius so turning a polygon never changes its size convention.
        cx, cy = (cropped.width - 1) / 2, (cropped.height - 1) / 2
        alpha = cropped.getchannel("A")
        radius = max(hypot(x - cx, y - cy) for y in range(cropped.height)
                     for x in (row_bounds(alpha, y) or (cx,)) if alpha.getpixel((int(x), y)) > 0)
        ratio = ART_SIZE / (2 * radius)
        cropped = cropped.resize(tuple(round(n * ratio) for n in cropped.size), SCALE)
    sprite = Image.new("RGBA", (LAYER_SIZE, LAYER_SIZE))
    paste_center(sprite, cropped, (LAYER_SIZE / 2, LAYER_SIZE / 2))
    sprite.save(OUT / "lop" / f"{layer.slug}.png", optimize=True)
    return source.size, bbox


def row_bounds(alpha, y):
    bbox = alpha.crop((0, y, alpha.width, y + 1)).getbbox()
    return (bbox[0], bbox[2] - 1) if bbox else None


@lru_cache
def sprite_for(slug):
    return asset(OUT / "lop" / f"{slug}.png")


def disc(sheet, tier, center, diameter, phase=0):
    for layer in tier.layers:
        sprite = sprite_for(layer.slug)
        angle = -layer.phase - layer.direction * phase
        if angle:
            sprite = sprite.rotate(angle, resample=Image.Resampling.BICUBIC)
        size = round(diameter * layer.fraction * LAYER_SIZE / ART_SIZE)
        paste_center(sheet, sprite.resize((size, size), SCALE), center)


def sheets_layers():
    sheet, draw = board((2440, 2100), "Nimbus · Các lớp xoay",
                        "10 lớp RGBA riêng · mỗi ảnh lớp 768 × 768 · nhìn chính diện", transparent=True)
    groups = ((*TIERS[0].layers, *TIERS[1].layers, *TIERS[2].layers), TIERS[3].layers, TIERS[4].layers)
    tier_by_layer = {layer: tier for tier in TIERS for layer in tier.layers}
    for row, group in enumerate(groups):
        inset = (2440 - len(group) * 596) / 2
        for col, layer in enumerate(group):
            tier = tier_by_layer[layer]
            x, y = round(inset + col * 596 + 10), 128 + row * 652
            draw.rounded_rectangle((x, y, x + 576, y + 633), radius=18, outline="#8397a8", width=2)
            paste_center(sheet, sprite_for(layer.slug).resize((562, 562), SCALE), (x + 288, y + 278))
            draw.rounded_rectangle((x + 2, y + 552, x + 574, y + 631), radius=16, fill=CARD)
            label(draw, (x + 20, y + 564), f"Mốc {tier.number} · {layer.name}", 26, bold=True)
            direction = "Thuận chiều" if layer.direction == 1 else "Ngược chiều"
            label(draw, (x + 20, y + 601), f"{layer.arrow}  {direction} · {tier.period:g} s/vòng", 19, tier.color)
    sheet.save(OUT / "lop-xoay.png", optimize=True)


def body_sprite(dressed):
    # The front head and the front D1.3 body use the exact authoring canvas origins.
    figure = Image.new("RGBA", (852, 1075))
    figure.alpha_composite(asset(BODY / "body_front.png"), (272, 546))
    figure.alpha_composite(asset(BODY / "head_front.png"), (198, 151))
    if dressed:
        for layer, use_under_hat in (
            (LAYERS["hair"]["hair_short"]["front"], True),
            (LAYERS["glasses"]["glasses_round"]["front"], False),
            (LAYERS["hat"]["hat_aviator"]["front"], False),
        ):
            origin = tuple(round(value / 2) for value in layer["origin"])
            texture = layer["under_hat"] if use_under_hat else layer["texture"]
            figure.alpha_composite(asset(BODY / texture), origin)
    else:
        gray = ImageOps.colorize(figure.convert("L"), "#283846", "#ecede8").convert("RGBA")
        gray.putalpha(figure.getchannel("A"))
        figure = gray
    # Keep the avatar's horizontal axis, and trim only the vertical margins.
    _, top, _, bottom = figure.getbbox()
    return figure.crop((158, top, 694, bottom))


@lru_cache
def figure_and_weapon(weapon):
    front = body_sprite(weapon is not None)
    if not weapon:
        return front
    gear = asset(ARSENAL / f"{weapon}.png").rotate(-39, Image.Resampling.BICUBIC, expand=True)
    assemblage = Image.new("RGBA", (900, front.height))
    # Stylized shoulder sling for the standing review pose. Nimbus is behind both objects.
    paste_center(assemblage, gear, (244, round(front.height * .61)))
    assemblage.alpha_composite(front, ((900 - front.width) // 2, 0))
    return assemblage


def actor(sheet, tier, feet, height, weapon=None, phase=0):
    figure = figure_and_weapon(weapon)
    size = (round(height * figure.width / figure.height), height)
    center = (feet[0], feet[1] - round(height * .35))
    diameter = round(height * tier.diameter)
    disc(sheet, tier, center, diameter, phase)
    sheet.alpha_composite(figure.resize(size, SCALE), (round(feet[0] - size[0] / 2), feet[1] - height))
    return center, diameter


def sheets_mannequin():
    sheet, draw = board((2180, 700), "Nimbus · Trên ma-nơ-canh",
                        "Cùng dáng đứng và chiều cao H · tâm ở thân trên, cách đế giày 35% H")
    for col, tier in enumerate(TIERS):
        x = 32 + col * 428
        draw.rounded_rectangle((x, 127, x + 404, 661), radius=18, fill=CARD)
        draw.rounded_rectangle((x + 10, 139, x + 394, 565), radius=12, fill=WELL)
        feet = x + 202, 478
        draw.line((x + 20, feet[1], x + 384, feet[1]), fill="#a8b8c9", width=2)
        actor(sheet, tier, feet, 269)
        label(draw, (x + 20, 583), tier.label, 23, bold=True)
        label(draw, (x + 20, 619), f"{tier.palette}  ·  Ø {tier.diameter:.2f} H".replace(".", ","), 17, tier.color)
    sheet.save(OUT / "tren-ma-no-canh.png", optimize=True)


def clock_arrow(draw, center, radius, direction, color):
    a0 = -pi * .74 if direction == 1 else -pi * .26
    a1 = a0 + direction * pi * .49
    points = [(round(center[0] + radius * cos(a0 + (a1 - a0) * i / 30)),
               round(center[1] + radius * sin(a0 + (a1 - a0) * i / 30))) for i in range(31)]
    draw.line(points, fill=color, width=3)
    x, y = points[-1]
    tangent = (-sin(a1) * direction, cos(a1) * direction)
    normal = (cos(a1), sin(a1))
    draw.polygon([(x + 5 * tangent[0], y + 5 * tangent[1]),
                  (x - 7 * tangent[0] + 4 * normal[0], y - 7 * tangent[1] + 4 * normal[1]),
                  (x - 7 * tangent[0] - 4 * normal[0], y - 7 * tangent[1] - 4 * normal[1])], fill=color)


def sheets_motion():
    sheet, draw = board((1630, 1260), "Nimbus · Chuyển động",
                        "6 khung cách đều trong ¼ vòng · chấm đánh dấu cùng một điểm trên từng lớp")
    marks = ("#1f426b", "#943658", "#24675d")
    for row, tier in enumerate(TIERS):
        y = 122 + row * 221
        draw.rounded_rectangle((34, y, 1596, y + 205), radius=13, fill=CARD)
        label(draw, (52, y + 23), tier.label, 23, bold=True)
        label(draw, (53, y + 58), f"Một vòng: {tier.period:g} giây", 19, tier.color)
        for i, layer in enumerate(tier.layers):
            label(draw, (53, y + 96 + i * 28), f"{layer.arrow}  {layer.name}", 17, MUTED)
        for frame in range(6):
            x = 326 + 209 * frame
            center = (x + 101, y + 88)
            draw.rounded_rectangle((x + 9, y + 10, x + 194, y + 166), radius=9, fill=WELL)
            disc(sheet, tier, center, 130, frame * 18)
            for i, layer in enumerate(tier.layers):
                color = marks[i]
                angle = (-146 + i * 31 + layer.phase + frame * 18 * layer.direction) * pi / 180
                distance = 66 * layer.fraction + (4 if i == 0 else 0)
                px, py = center[0] + distance * cos(angle), center[1] + distance * sin(angle)
                draw.ellipse((px - 4, py - 4, px + 4, py + 4), fill=color, outline="white", width=1)
                if frame == 0:
                    clock_arrow(draw, center, round(distance), layer.direction, color)
            seconds = f"{frame * tier.period / 20:.3f}".rstrip("0").rstrip(".").replace(".", ",")
            label(draw, (center[0], y + 188), f"{seconds} s", 17, MUTED, anchor="mm")
    sheet.save(OUT / "chuyen-dong.png", optimize=True)


def sheets_gear():
    sheet, draw = board((1672, 790), "Nimbus · Ghép với trang bị",
                        "Bộ Phi công, tóc ngắn và kính tròn · dáng đứng · vòng nằm dưới lớp vũ khí và lớp người")
    for col, (tier, weapon, weapon_name) in enumerate(((TIERS[1], "cannon", "Pháo"), (TIERS[4], "lightning", "Sấm Sét"))):
        x = 34 + col * 810
        draw.rounded_rectangle((x, 124, x + 795, 746), radius=17, fill=CARD)
        draw.rounded_rectangle((x + 12, 136, x + 783, 670), radius=11, fill=WELL)
        feet = x + 395, 552
        draw.line((x + 30, feet[1], x + 764, feet[1]), fill="#a8b8c9", width=2)
        actor(sheet, tier, feet, 366, weapon)
        label(draw, (x + 27, 677), tier.label, 28, bold=True)
        label(draw, (x + 28, 716), f"Phi công · Kính Tròn · {weapon_name}", 19, tier.color)
    sheet.save(OUT / "ghep-voi-do.png", optimize=True)


def skyport():
    # The archived Bến Mây background, with the floor and upper platform edges
    # from the archived skyport_art.gd coordinates (960×540 reference view).
    bg = asset(ROOT / "art/archive/map-cu/skyport.webp").resize((960, 540), SCALE)
    overlay = Image.new("RGBA", bg.size)
    ImageDraw.Draw(overlay).rectangle((0, 0, 959, 414), fill=(25, 44, 72, 128))
    bg.alpha_composite(overlay)
    draw = ImageDraw.Draw(bg)
    decks = ((0, 414, 960, 540, "#264956"), (0, 366, 242, 414, "#416975"),
             (718, 366, 960, 414, "#416975"), (252, 390, 324, 414, "#6e5750"),
             (636, 390, 708, 414, "#6e5750"), (428, 270, 532, 414, "#416975"))
    for left, top, right, bottom, color in decks:
        draw.rectangle((left, top, right, bottom), fill=color, outline="#203d50", width=2)
        draw.rectangle((left, top, right, top + 4), fill="#ffca83")
        draw.rectangle((left, top + 4, right, top + 9), fill="#203d50")
    for x in range(24, 960, 64):
        draw.line((x, 423, x, 540), fill="#416975", width=2)
    return bg


def match_preview(size):
    scale = size[0] / 960
    frame = skyport().resize(size, SCALE)
    draw = ImageDraw.Draw(frame)
    height = round(50 * scale)
    for tier, (x, y) in zip((TIERS[0], TIERS[2], TIERS[4]), ((172, 366), (480, 270), (788, 366))):
        feet = (round(x * scale), round(y * scale))
        actor(frame, tier, feet, height, "cannon", phase=18)
        tag_y = feet[1] - height - round(23 * scale)
        box = (feet[0] - 32 * scale, tag_y - 10 * scale, feet[0] + 32 * scale, tag_y + 10 * scale)
        draw.rounded_rectangle(box, radius=round(4 * scale), fill=BOARD)
        label(draw, (feet[0], tag_y), f"Mốc {tier.number}", round(13 * scale), tier.color, True, "mm")
    return frame


def sheets_small():
    sheet, draw = board((1048, 1150), "Nimbus · Thử ở kích thước trận",
                        "Bến Mây · ảnh ghép concept · các khung được đặt ở kích thước gốc")
    for y, size in ((128, (960, 540)), (734, (640, 360))):
        label(draw, (44, y), f"{size[0]} × {size[1]}  ·  Nhân vật cao {round(size[0] * 50 / 960)} px", 22, bold=True)
        x, top = (sheet.width - size[0]) // 2, y + 37
        frame = match_preview(size)
        sheet.alpha_composite(frame, (x, top))
    sheet.save(OUT / "thu-nho.png", optimize=True)


def main():
    measurements = {}
    for tier in TIERS:
        for layer in tier.layers:
            measurements[layer.slug] = prepare_sprite(layer)
    sheets_layers()
    sheets_mannequin()
    sheets_motion()
    sheets_gear()
    sheets_small()
    print(json.dumps(measurements, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
