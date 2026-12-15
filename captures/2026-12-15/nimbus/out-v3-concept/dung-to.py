"""Dựng bảy tờ và ảnh kiểm Nimbus v3. Không cần Godot."""
from functools import lru_cache
import json
from math import cos, pi, sin, tau
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageFont, ImageOps

from importlib import import_module

vfx = import_module("ve-vfx")
TIERS = vfx.TIERS
OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
BODY = ROOT / "art/equipment/body/chuan"
ARSENAL = ROOT / "art/equipment/arsenal"
LAYERS = json.loads((BODY / "layers.json").read_text())
SCALE = Image.Resampling.LANCZOS
FONTS = Path("/usr/share/fonts/truetype/dejavu")
INK, MUTED = "#f3f5fa", "#b0c1d6"
BOARD, CARD, EDGE = "#111a29", "#1a2a40", "#3c5473"
ART_DIAMETER = 2 * vfx.RADIUS
FULL_TO_RING = vfx.SIZE / ART_DIAMETER
PALETTES = ("Băng lam", "Hồng thạch anh", "Chàm điện", "Ngọc bích", "Vàng hổ phách")


@lru_cache
def font(size, bold=False):
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(str(FONTS / name), size)


def label(draw, xy, value, size=20, color=INK, bold=False, anchor=None):
    draw.text(xy, value, font=font(size, bold), fill=color, anchor=anchor)


def board(size, title, summary):
    sheet = Image.new("RGB", size, BOARD)
    draw = ImageDraw.Draw(sheet)
    label(draw, (39, 27), title, 35, bold=True)
    label(draw, (42, 78), summary, 19, MUTED)
    return sheet, draw


def asset(path):
    with Image.open(path) as im:
        return im.convert("RGBA")


def paste_center(sheet, sprite, center):
    sheet.alpha_composite(sprite, tuple(round(v - n / 2) for v, n in zip(center, sprite.size)))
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


def add_center(sheet, sprite, center):
    x = round(center[0] - sprite.width / 2)
    y = round(center[1] - sprite.height / 2)
    old = sheet.crop((x, y, x + sprite.width, y + sprite.height))
    sheet.paste(ImageChops.add(old, sprite), (x, y))


@lru_cache
def master(slug, size=1024):
    with Image.open(OUT / "lop" / f"{slug}.png") as im:
        return im.resize((size, size), SCALE)


@lru_cache
def display_lod(slug, tint):
    source = master(slug, 512)
    filtered = source.resize((128, 128), SCALE)
    # Thin emissive lines otherwise average to gray subpixels at battle size.
    # Preserve a share of bright samples alongside a normal area-filtered mip.
    peak = source.filter(ImageFilter.MaxFilter(5)).resize((128, 128), SCALE)
    detail = Image.blend(filtered, peak, .53)
    red, green, blue = detail.split()
    energy = ImageChops.lighter(red, ImageChops.lighter(green, blue))
    chromatic = ImageOps.colorize(energy, (0, 0, 0), tint)
    return Image.blend(chromatic, detail, .22)


def tone(image, factor):
    table = [round(min(255, level * factor)) for level in range(256)]
    return image.point(table * 3)


def draw_dynamics(sheet, tier, center, diameter, sec, contrast=1):
    if not tier.particles:
        return
    build_scale = 3
    side = round(diameter * 1.6)
    base = Image.new("RGB", (side * build_scale, side * build_scale))
    draw = ImageDraw.Draw(base)
    origin = side * build_scale / 2
    radius = diameter * build_scale / 2
    number = tier.number
    angle = sec * (1.85 if number < 5 else 2.8) + .61
    arc_strength = .67 if number == 2 else .80
    arc = [(origin - radius, origin - radius), (origin + radius, origin + radius)]
    if number in (2, 4, 5):
        for k in range(1, 5):
            shade = tuple(round(v * arc_strength * k / 4) for v in tier.color)
            draw.arc(arc, angle * 180 / pi - 40 + k * 4, angle * 180 / pi,
                     fill=shade, width=max(1, round(radius * .012)))
    if number == 5:
        progress = (sec + .14) % 1.34 / 1.34
        rr = radius * (.16 + .84 * progress)
        shade = tuple(round(c * sin(progress * pi) ** 2 * .63) for c in tier.color)
        draw.ellipse((origin - rr, origin - rr, origin + rr, origin + rr), outline=shade,
                     width=max(1, round(radius * .011)))
    for i in range(tier.particles):
        life = (sec / tier.lifetime + (i * .618034) % 1) % 1
        a = 2.39996 * i + angle * (1 if number == 3 else -.62)
        distance = radius * (.82 + .23 * ((i * .37) % 1) + .11 * life)
        lift = (.38 * radius * life) if number >= 4 else 0
        if number == 2:
            a = angle - i * .14
            distance = radius * (.96 + .018 * i)
        x = origin + distance * cos(a)
        y = origin + distance * sin(a) - lift
        light = (sin(pi * life)**1.6) * (.81 + .14 * cos(i))
        if i % (4 if number == 5 else 5) == 0:
            arm = max(2, radius * (.025 + .043 * light))
            color = tuple(round(v * light) for v in tier.hot)
            draw.line((x - arm, y, x + arm, y), fill=color, width=max(1, round(radius * .010)))
            draw.line((x, y - arm * 1.3, x, y + arm * 1.3), fill=color, width=max(1, round(radius * .010)))
        r = max(1.5, radius * (.008 + light * .018))
        draw.ellipse((x - r, y - r, x + r, y + r), fill=tuple(round(v * light) for v in tier.hot))
    soft = tone(base.filter(ImageFilter.GaussianBlur(max(2, radius * .023))), 1.2)
    emit = ImageChops.add(base, soft).resize((side, side), SCALE)
    add_center(sheet, tone(emit, contrast), center)


def disc(sheet, tier, center, diameter, sec=0, dynamics=True, contrast=1):
    wave = sin(sec * tau / (3.4 - tier.number * .30) + .23)
    bright = (1 + tier.opacity * wave) * contrast if dynamics else contrast
    breath = 1 + wave * tier.breath if dynamics else 1
    for layer in tier.layers:
        dim = max(1, round(diameter * layer.size * FULL_TO_RING * breath))
        small = dim <= 106
        source = display_lod(layer.slug, tier.color) if small else master(layer.slug)
        phase = -(layer.phase + sec * layer.speed)
        if phase:
            source = source.rotate(phase, resample=Image.Resampling.BICUBIC, fillcolor=(0, 0, 0))
        resized = source.resize((dim, dim), SCALE)
        gain = (1.22 if small else 1.04) * layer.exposure * bright
        add_center(sheet, tone(resized, gain), center)
    if dynamics:
        draw_dynamics(sheet, tier, center, diameter, sec, contrast)


def actor(sheet, tier, feet, height, weapon=None, sec=.75, strength=1):
    figure = figure_and_weapon(weapon)
    size = (round(height * figure.width / figure.height), height)
    center = (feet[0], feet[1] - round(height * .37))
    disc(sheet, tier, center, round(height * tier.diameter), sec, contrast=strength)
    resized = figure.resize(size, SCALE)
    sheet.paste(resized, (round(feet[0] - size[0] / 2), feet[1] - height), resized)


@lru_cache
def map_plate(name, cam_x=0, cam_y=0, w=1440, h=810):
    paths = ROOT / "art/maps" / name
    p = (.06, .20, 1.15) if name == "skytrain" else (.10, .30, 1.12)
    image = Image.new("RGBA", (w, h))
    for slug, scroll in zip(("troi", "canh-xa", "nen-cung", "dat", "trang-tri", "may-gan"),
                            (p[0], p[1], 1, 1, 1, p[2])):
        x, y = round(cam_x * scroll), round(cam_y * scroll)
        if slug == "troi":
            x, y = max(0, min(x, 1440 - w)), max(0, min(y, 810 - h))
        source = asset(paths / f"{slug}.png")
        image.alpha_composite(source.crop((x, y, x + w, y + h)))
    return image.convert("RGB")


def sky_panel(dims, dark):
    # Two lighting conditions over real map assets. Preserve the painting's local contrast.
    if dark:
        sky = map_plate("wind-temple").crop((356, 110, 841, 555))
        light = ImageEnhance.Brightness(sky).enhance(.38)
        return light.resize(dims, SCALE)
    sky = map_plate("skytrain").crop((431, 174, 922, 644))
    return sky.resize(dims, SCALE)


def layer_sheet():
    groups = ((*TIERS[0].layers, *TIERS[1].layers, *TIERS[2].layers), TIERS[3].layers, TIERS[4].layers)
    tier_by = {layer: tier for tier in TIERS for layer in tier.layers}
    sheet, draw = board((4272, 3448), "Nimbus v3 · Lớp phát sáng",
                        "Master 2048 × 2048 · ô ảnh 1024 × 1024 · RGB đen thuần và cộng sáng")
    for row, group in enumerate(groups):
        inset = (sheet.width - len(group) * 1052) // 2
        for col, layer in enumerate(group):
            x, y = inset + col * 1052 + 8, 121 + row * 1102
            tier = tier_by[layer]
            draw.rectangle((x - 2, y - 2, x + 1025, y + 1025), fill=EDGE)
            sheet.paste(master(layer.slug), (x, y))
            label(draw, (x + 19, y + 1036), f"Mốc {tier.number} · {layer.title}", 28, bold=True)
            label(draw, (x + 19, y + 1071), f"{layer.arrow}  {abs(layer.speed):.2f}°/s".replace(".", ","), 19, tier.hot)
    sheet.save(OUT / "lop-xoay.png", compress_level=5)


def mannequin_sheet():
    sheet, draw = board((2096, 1150), "Nimbus v3 · Ma-nơ-canh trên hai nền sân",
                        "Vòng cộng sáng sau nhân vật · tâm cách đế giày 37% chiều cao · cùng một bố cục trên hai nền")
    for row, dark in enumerate((True, False)):
        y = 124 + row * 502
        title = "Đền Đỉnh Gió · giả lập ánh sáng tối" if dark else "Đoàn Tàu Mây · ánh sáng ban ngày"
        label(draw, (41, y), title, 23, MUTED, bold=True)
        for col, tier in enumerate(TIERS):
            x, top = 41 + col * 404, y + 45
            card = sky_panel((394, 394), dark)
            actor(card, tier, (197, 306), 251, sec=1.2)
            sheet.paste(card, (x, top))
            label(draw, (x + 10, top + 406), f"Mốc {tier.number} · {tier.title}", 22, bold=True)
            scale = f"{tier.diameter:.2f}".replace(".", ",")
            label(draw, (x + 10, top + 435), f"{PALETTES[col]}  ·  Ø {scale} H", 16, tier.hot)
    sheet.save(OUT / "tren-ma-no-canh.png", compress_level=5)


def time_text(seconds):
    return f"{seconds:.2f}".rstrip("0").rstrip(".").replace(".", ",")


def motion_sheet():
    sheet, draw = board((1780, 1518), "Nimbus v3 · Một phần tư vòng",
                        "Sáu khung cách đều · chấm màu theo từng lớp · hạt và nhịp thở được mô phỏng bằng ảnh ghép")
    marks = ("#85ddff", "#ff90c7", "#b8ffd0", "#ffef7f")
    for row, tier in enumerate(TIERS):
        y = 121 + 272 * row
        draw.rounded_rectangle((30, y, 1750, y + 254), radius=14, fill=CARD)
        label(draw, (48, y + 25), f"Mốc {tier.number} · {tier.title}", 23, bold=True)
        label(draw, (48, y + 59), f"Vành chính {time_text(tier.period)} giây/vòng", 18, tier.hot)
        for i, layer in enumerate(tier.layers):
            angle = f"{abs(layer.speed):.1f}".replace(".", ",")
            label(draw, (48, y + 93 + i * 25), f"{layer.arrow}  {angle}°/s", 17, marks[i], bold=True)
            short_title = layer.title.replace("Vòng đôi và sao tám cánh", "Vòng đôi và sao").replace("Hào quang và chùm tia", "Hào quang có tia")
            label(draw, (158, y + 93 + i * 25), short_title, 15, MUTED)
        for step in range(6):
            sec = tier.period * step / 20
            tile = Image.new("RGB", (224, 208), "#091019")
            center = (112, 104)
            disc(tile, tier, center, 159, sec)
            td = ImageDraw.Draw(tile)
            for i, layer in enumerate(tier.layers):
                angle = (-133 + i * 31 + layer.phase + layer.speed * sec) * pi / 180
                r = 83 * layer.size
                px, py = center[0] + r * cos(angle), center[1] + r * sin(angle)
                td.ellipse((px - 3, py - 3, px + 3, py + 3), fill=marks[i], outline="#172237")
                if step == 0:
                    a = (-133 + i * 31 + layer.phase) * pi / 180
                    end = a + (.44 if layer.speed > 0 else -.44)
                    points = [(center[0] + r * cos(a + (end - a) * j / 16),
                               center[1] + r * sin(a + (end - a) * j / 16)) for j in range(17)]
                    td.line(points, fill=marks[i], width=2)
                    x, z = points[-1]
                    tangent = (-sin(end), cos(end))
                    direction = 1 if layer.speed > 0 else -1
                    td.polygon([(x + 6 * tangent[0] * direction, z + 6 * tangent[1] * direction),
                                (x - 2 * tangent[0] * direction + 4 * cos(end), z - 2 * tangent[1] * direction + 4 * sin(end)),
                                (x - 2 * tangent[0] * direction - 4 * cos(end), z - 2 * tangent[1] * direction - 4 * sin(end))],
                               fill=marks[i])
            x = 332 + step * 233
            sheet.paste(tile, (x, y + 11))
            label(draw, (x + 112, y + 234), f"{time_text(sec)} s", 17, MUTED, anchor="mm")
    sheet.save(OUT / "chuyen-dong.png", compress_level=5)


def gear_sheet():
    sheet, draw = board((1648, 758), "Nimbus v3 · Ghép trang bị",
                        "Bộ Phi công, Kính Tròn và vũ khí có sẵn · ánh sáng được ghép dưới lớp mặt và vũ khí")
    for i, (tier, weapon, gear) in enumerate(((TIERS[1], "cannon", "Pháo"), (TIERS[4], "lightning", "Sấm Sét"))):
        x = 34 + i * 804
        tile = sky_panel((778, 529), i == 1)
        actor(tile, tier, (390, 420), 344, weapon, .92)
        sheet.paste(tile, (x, 125))
        label(draw, (x + 8, 673), f"Mốc {tier.number} · {tier.title}", 27, bold=True)
        label(draw, (x + 8, 711), f"Phi công · Kính Tròn · {gear}", 19, tier.hot)
    sheet.save(OUT / "ghep-voi-do.png", compress_level=5)


def arena_preview(width):
    scale = width / 960
    tile = map_plate("skytrain", 12, 270, 960, 540).resize((width, round(540 * scale)), SCALE)
    terrain = asset(ROOT / "art/maps/skytrain/dat.png").getchannel("A")
    draw = ImageDraw.Draw(tile)
    height = round(50 * scale)
    for tier, world_x in zip((TIERS[0], TIERS[2], TIERS[4]), (170, 424, 918)):
        y_ground = next(y for y in range(360, 730) if terrain.getpixel((world_x, y)) > 100)
        feet = round((world_x - 12) * scale), round((y_ground - 270) * scale)
        actor(tile, tier, feet, height, "cannon", .86)
        y_tag = feet[1] - height - round(22 * scale)
        draw.rounded_rectangle((feet[0] - 32 * scale, y_tag - 10 * scale,
                                feet[0] + 32 * scale, y_tag + 10 * scale),
                               radius=round(4 * scale), fill=BOARD)
        label(draw, (feet[0], y_tag), f"Mốc {tier.number}", round(13 * scale), tier.hot, True, "mm")
    return tile


def scale_sheet():
    sheet, draw = board((1040, 1160), "Nimbus v3 · Thử ở cỡ trận",
                        "Đoàn Tàu Mây · ảnh ghép dùng các lớp sân thật · mỗi khung đặt ở kích thước gốc")
    for y, width in ((129, 960), (735, 640)):
        label(draw, (40, y), f"{width} × {round(width * 9 / 16)}  ·  Hình đứng cao {round(width * 50 / 960)} px", 22, bold=True)
        sheet.paste(arena_preview(width), ((1040 - width) // 2, y + 39))
    sheet.save(OUT / "thu-nho.png", compress_level=5)


def reference_sheet():
    sheet, draw = board((1540, 1210), "Nimbus v3 · Đối chiếu thị giác",
                        "Đặt cùng đường kính thị giác trên nền tối · rà độ mảnh, lõi sáng và mật độ chi tiết")
    source = asset(OUT.parents[1] / "ref-ddtank-circles.png")
    ref_boxes = ((5, 3, 136, 134), (144, 8, 275, 139), (283, 4, 430, 150))
    notes = (
        ("Đạt · Độ mảnh", "Viền trắng mảnh, mở toàn bộ lòng vòng.",
         "Đạt · Độ sáng và mật độ", "Lõi lam trắng, chữ móc mảnh kèm chấm và tick."),
        ("Đạt · Độ mảnh", "Sao cánh kép thoáng, chỉ chồng nét ở nút.",
         "Đạt · Độ sáng và mật độ", "Điểm tâm sáng nổi rõ. Vòng đôi có văn tự và vạch chia."),
        ("Đạt · Độ mảnh", "Vành văn tự và lục giác có khoảng đen rõ.",
         "Đạt · Độ sáng và mật độ", "Lõi chàm trắng, hai lớp nét và flare ở các góc."),
    )
    for x, heading in ((46, "Mẫu tham khảo"), (515, "Concept Skyline"), (916, "Tự đánh giá")):
        label(draw, (x, 123), heading, 22, bold=True)
    bg_rgb = source.getpixel((0, 0))[:3]
    for row, tier in enumerate(TIERS[:3]):
        y = 163 + row * 340
        draw.rounded_rectangle((32, y, 1508, y + 321), radius=15, fill=CARD)
        label(draw, (46, y + 17), f"Mốc {tier.number} · {tier.title}", 22, bold=True)
        tile = Image.new("RGB", (447, 244), bg_rgb)
        ref = source.crop(ref_boxes[row]).convert("RGB").resize((199, 199), Image.Resampling.BICUBIC)
        tile.paste(ref, (123, 22))
        if row == 2:
            inner = source.crop((431, 2, 536, 107)).convert("RGB")
            tile.paste(inner, (311, 130))
            label(ImageDraw.Draw(tile), (313, 112), "Lớp trong", 13, MUTED)
        sheet.paste(tile, (45, y + 56))
        comparison = Image.new("RGB", (378, 244), bg_rgb)
        disc(comparison, tier, (189, 122), 187, sec=0, dynamics=False, contrast=1.13)
        sheet.paste(comparison, (515, y + 56))
        for i, line in enumerate(notes[row]):
            label(draw, (916, y + 76 + i * 42), line, 19 if i % 2 == 0 else 17,
                  tier.hot if i % 2 == 0 else MUTED, i % 2 == 0)
    sheet.save(OUT / "so-sanh-voi-goc.png", compress_level=5)


def main():
    for draw_sheet in (layer_sheet, mannequin_sheet, motion_sheet, gear_sheet, scale_sheet, reference_sheet):
        draw_sheet()


if __name__ == "__main__":
    main()
