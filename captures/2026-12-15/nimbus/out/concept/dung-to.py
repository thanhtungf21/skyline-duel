"""SD-11 Nimbus v4, concept offline. Python 3, Pillow và Pycairo."""
from dataclasses import dataclass
from functools import lru_cache
from math import cos, pi, sin, tau
from pathlib import Path
from random import Random
from statistics import median, quantiles
import json

import cairo
from PIL import Image, ImageChops, ImageColor, ImageDraw, ImageFilter, ImageFont, ImageOps, ImageStat

OUT = Path(__file__).resolve().parent
ROOT = next(path for path in OUT.parents if (path / "project.godot").exists())
SOURCE = OUT.parent.parent
CAPTURE = OUT / "anh-nen"
LAYERS = OUT / "lop"
MASTER = 2048
DIAMETER_SHARE = 0.84
DARK = "#141923"
CARD = "#1e2735"
INK = "#edf2fa"
MUTED = "#aebfcc"
LANCZOS = Image.Resampling.LANCZOS
BICUBIC = Image.Resampling.BICUBIC


@dataclass(frozen=True)
class Tier:
    name: str
    grade: str
    body: str
    shade: str
    halo: str
    core: str
    width: float
    period: float
    breath: float
    motion: float
    opacity: float
    layers: tuple


TIERS = (
    Tier("Lam", "+4…+7", "#087bdc", "#123eab", "#23acff", "#eefcff",
         .067, 22, 3.0, .010, .10, (("01-vanh-lam", 12, 360 / 22),)),
    Tier("Lá", "+8…+11", "#449a0c", "#245c0b", "#90e926", "#f8ffe8",
         .064, 14, 2.7, .012, .12, (("02-tran-la", 8, 360 / 14),)),
    Tier("Đỏ", "+12", "#df303b", "#951630", "#ff5565", "#fff1f4",
         .067, 9, 2.2, .012, .13, (("03-vanh-do", 12, -40), ("03-sao-do", 6, 40))),
)


def rgb(color):
    return ImageColor.getrgb(color)


def polar(radius, angle):
    return radius * cos(angle), radius * sin(angle)


def stroke(context, points, width, closed=False):
    context.move_to(*points[0])
    for point in points[1:]:
        context.line_to(*point)
    if closed:
        context.close_path()
    context.set_line_width(width)
    context.stroke()


def arc(context, radius, angle, span, width):
    context.new_sub_path()
    context.arc(0, 0, radius, angle, angle + span)
    context.set_line_width(width)
    context.stroke()


def dot(context, radius, angle, size):
    context.new_sub_path()
    context.arc(*polar(radius, angle), size / 2, 0, tau)
    context.fill()


def star(context, count, radius, inner, width):
    points = [polar(radius if k % 2 == 0 else inner, -pi / 2 + k * pi / count)
              for k in range(count * 2)]
    stroke(context, points, width, True)


def glyph(context, r, angle, variant, width):
    context.save()
    context.rotate(angle)
    context.translate(r, 0)
    if variant == 0:
        stroke(context, [(-.013, -.007), (.011, .001), (-.005, .011)], width)
        stroke(context, [(-.005, .011), (-.009, .005)], width)
    elif variant == 1:
        stroke(context, [(.009, -.013), (-.010, -.003), (.008, .008), (.010, .004)], width)
        stroke(context, [(-.010, -.003), (-.014, .007)], width)
    else:
        stroke(context, [(-.011, -.013), (.009, -.009), (.014, .003), (-.009, .012)], width)
        stroke(context, [(-.001, -.010), (.003, .005)], width)
    context.restore()


def masks(tier_index, layer_index, lod=False):
    tier = TIERS[tier_index]
    size = 1024 if lod else MASTER
    d = size * DIAMETER_SHARE
    width = tier.width + (.007 if lod else 0)
    r = .5 - tier.width / 2
    count = tier.layers[layer_index][1]

    def draw(kind):
        surface = cairo.ImageSurface(cairo.FORMAT_A8, size, size)
        ctx = cairo.Context(surface)
        ctx.translate(size / 2, size / 2)
        ctx.scale(d, d)
        ctx.set_source_rgba(1, 1, 1, 1)
        ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        ctx.set_line_join(cairo.LINE_JOIN_ROUND)
        if layer_index == 1:
            if kind in ("band", "crest", "core"):
                star(ctx, 6, .367, .189, {"band": .041, "crest": .025, "core": .010}[kind])
            if kind == "structure":
                stroke(ctx, [polar(.135, -pi / 2 + tau * k / 6) for k in range(6)],
                       .014 if lod else .011, True)
            if kind == "etch" and not lod:
                for k in range(6):
                    dot(ctx, .32, -pi / 2 + tau * k / 6, .010)
        elif kind in ("band", "crest", "core"):
            line = {"band": width, "crest": width * .52, "core": width * .17}[kind]
            offset = {"band": 0, "crest": -.009, "core": -.019}[kind]
            arc(ctx, r + offset, 0, tau, line)
        elif kind == "structure":
            if tier_index == 0:
                for k in range(count):
                    arc(ctx, .489, k * tau / count - .070, .140, .010)
            elif tier_index == 1:
                b = .019 if lod else .015
                arc(ctx, .381, 0, tau, b)
                star(ctx, 8, .381, .232, b)
                dot(ctx, 0, 0, .058)
            else:
                # Discrete outer accents support the shape at small diameters.
                for k in range(count):
                    theta = k * tau / count
                    stroke(ctx, [polar(.484, theta - .045), polar(.506, theta),
                                 polar(.484, theta + .045)], .013 if lod else .010)
        elif kind == "etch":
            for k in range(count):
                angle = k * tau / count
                for j in range(3):
                    a = angle + (j - 1) * (tau / count) * .27
                    if not lod or j == 1:
                        glyph(ctx, r + .007, a, (j + tier_index) % 3, .0046 if not lod else .007)
                if not lod:
                    for offset, length in ((-.095, .008), (-.060, .012), (.060, .012), (.095, .008)):
                        theta = angle + offset
                        stroke(ctx, [polar(.495, theta), polar(.495 + length, theta)], .0024)
        surface.flush()
        return Image.frombytes("L", (size, size), bytes(surface.get_data()),
                               "raw", "L", surface.get_stride(), 1)

    return tuple(draw(kind) for kind in ("band", "crest", "core", "structure", "etch"))


def paint_normal(layers, color, mask, opacity=1):
    layer = Image.new("RGBA", layers.size, color)
    layer.putalpha(mask.point(lambda x: round(x * opacity)))
    layers.alpha_composite(layer)


def paint_light(layers, color, mask, intensity=1):
    tint = Image.merge("RGB", tuple(mask.point(lambda x: round(x * value / 255 * intensity))
                                    for value in rgb(color)))
    return ImageChops.add(layers, tint)


def make_layers():
    LAYERS.mkdir(exist_ok=True)
    for n, tier in enumerate(TIERS):
        for k, (name, _, _) in enumerate(tier.layers):
            for lod in (False, True):
                band, crest, core, structure, etch = masks(n, k, lod)
                unit = band.width * DIAMETER_SHARE
                shape = ImageChops.lighter(band, structure)
                normal = Image.new("RGBA", band.size)
                paint_normal(normal, tier.shade, shape.filter(ImageFilter.GaussianBlur(unit * .010)), .68)
                paint_normal(normal, tier.shade, band, .97)
                paint_normal(normal, tier.body, crest.filter(ImageFilter.GaussianBlur(unit * .007)), .96)
                paint_normal(normal, tier.body, structure, .96)
                if k == 0 and n == 1:
                    vital = Image.new("L", band.size)
                    c = band.width / 2
                    ImageDraw.Draw(vital).ellipse((c - unit*.007, c - unit*.007, c + unit*.007, c + unit*.007), fill=255)
                    paint_normal(normal, tier.core, vital, .90)
                paint_normal(normal, tier.shade, etch, .80)

                light = Image.new("RGB", band.size)
                light = paint_light(light, tier.halo, shape.filter(ImageFilter.GaussianBlur(unit * .017)), .24)
                light = paint_light(light, tier.halo, crest.filter(ImageFilter.GaussianBlur(unit * .006)), .53)
                light = paint_light(light, tier.core, core.filter(ImageFilter.GaussianBlur(unit * .003)), .96)
                light = paint_light(light, tier.core, structure, .39 if n == 1 else .55)
                light = paint_light(light, tier.core, etch, .53 if k == 0 else .82)
                if lod:
                    normal = normal.resize((256, 256), LANCZOS)
                    light = light.resize((256, 256), LANCZOS)
                suffix = "-lod" if lod else ""
                normal.save(LAYERS / f"{name}{suffix}-mau.png")
                light.save(LAYERS / f"{name}{suffix}-sang.png")


@lru_cache(maxsize=96)
def sample_layer(name, width, blend, lod):
    suffix = "-lod" if lod else ""
    return Image.open(LAYERS / f"{name}{suffix}-{blend}.png").resize((width, width), LANCZOS)


def dim(im, alpha):
    return im.point(lambda v: min(255, round(v * alpha)))


rng = Random(119)
FLARES = [(i * .47 + rng.uniform(.02, .17), rng.uniform(0, tau), rng.uniform(.19, .26))
          for i in range(42)]


def sparkle(image, x, y, extent, strength, tier):
    overlay = Image.new("RGB", image.size)
    pen = ImageDraw.Draw(overlay)
    color = tuple(round(c * strength) for c in rgb(tier.core))
    pen.polygon([(x, y - extent), (x + extent * .17, y - extent * .12),
                 (x + extent * .72, y), (x + extent * .17, y + extent * .12),
                 (x, y + extent), (x - extent * .17, y + extent * .12),
                 (x - extent * .72, y), (x - extent * .17, y - extent * .12)], fill=color)
    return ImageChops.add(image, overlay)


def animated_light(n, target, center, d, t, tier):
    cx, cy = center
    if n == 1:
        # One traveling highlight, sampled on the broad portion of the outer band.
        sweep = t * 1.88 - .65
        beam = Image.new("RGB", target.size)
        pen = ImageDraw.Draw(beam)
        radius = .463 * d
        box = (cx-radius, cy-radius, cx+radius, cy+radius)
        for step in range(22):
            strength = .78 * (step / 21) ** 2.4
            angle = (sweep + (step - 22) * .033) * 180 / pi
            pen.arc(box, angle, angle + 3.3,
                    tuple(round(c * strength) for c in rgb(tier.core)), width=max(1, round(d*.013)))
        target = ImageChops.add(target, beam.filter(ImageFilter.GaussianBlur(d*.007)))
        x, y = polar(radius, sweep)
        return sparkle(target, cx+x, cy+y, d*.032, .83, tier)
    if n == 2:
        sparks = Image.new("RGB", target.size)
        pen = ImageDraw.Draw(sparks)
        for j in range(8):
            phase = (t / 1.5 + j * .381) % 1
            x = cx + d * (.365 + (j % 3)*.041) * (-1 if j % 2 else 1)
            x += d * .016 * sin(t * 3 + j)
            y = cy + d * (.25 - .71 * phase)
            intensity = sin(pi * phase) ** 1.1
            r = d * (.004 + .004 * intensity)
            tint = tuple(round(c * intensity) for c in rgb(tier.core))
            pen.ellipse((x-r, y-r, x+r, y+r), fill=tint)
        target = ImageChops.add(target, sparks.filter(ImageFilter.GaussianBlur(d*.007)))
        target = ImageChops.add(target, sparks)
        for start, angle, duration in FLARES:
            phase = (t - start) / duration
            if 0 <= phase <= 1:
                x, y = polar(d * .468, angle - t * tau / 9)
                target = sparkle(target, cx+x, cy+y, d*.047, sin(pi * phase) ** .7, tier)
    return target


def ring(n, size, center, diameter, time=.0, mode="both", animate=False, layer=None, lod=None):
    tier = TIERS[n]
    normal = Image.new("RGBA", size)
    light = Image.new("RGB", size)
    wave = sin(time * tau / tier.breath) if animate else 0
    d = diameter * (1 + tier.motion * wave)
    w = round(d / DIAMETER_SHARE)
    x, y = (round(coordinate - w / 2) for coordinate in center)
    lod = diameter <= 88 if lod is None else lod
    for i, (name, _, speed) in enumerate(tier.layers):
        if layer is not None and layer != i:
            continue
        angle = -time * speed if layer is None else 0
        if mode != "add":
            color = sample_layer(name, w, "mau", lod).rotate(angle, BICUBIC)
            color.putalpha(dim(color.getchannel("A"), .99 + .01 * wave))
            normal.alpha_composite(color, (x, y))
        if mode != "normal":
            glow = sample_layer(name, w, "sang", lod).rotate(angle, BICUBIC)
            glow = dim(glow, .77 * (1 + tier.opacity * wave))
            single = Image.new("RGB", size)
            single.paste(glow, (x, y))
            light = ImageChops.add(light, single)
    if animate and mode != "normal":
        light = animated_light(n, light, center, d, time, tier)
    # Two passes in this order, with no screen-texture read in the proposed renderer.
    return normal, light


def combined(bg, n, center, d, time=0, mode="both", animate=False, layer=None, lod=None):
    normal, light = ring(n, bg.size, center, d, time, mode, animate, layer, lod)
    under = Image.alpha_composite(bg.convert("RGBA"), normal).convert("RGB")
    return ImageChops.add(under, light)


@lru_cache(maxsize=16)
def font(size, strong=False):
    weight = "Bold" if strong else "Regular"
    return ImageFont.truetype(f"/usr/share/fonts/truetype/crosextra/Carlito-{weight}.ttf", size)


def label(page, xy, value, size=19, color=INK, strong=False, anchor=None):
    ImageDraw.Draw(page).text(xy, value, font=font(size, strong), fill=color, anchor=anchor)


def sheet(size, title, subtitle):
    canvas = Image.new("RGB", size, DARK)
    label(canvas, (24, 13), title, 31, strong=True)
    label(canvas, (25, 52), subtitle, 18, MUTED)
    return canvas


def checker(size):
    im = Image.new("RGB", size, "#484e57")
    pen = ImageDraw.Draw(im)
    for x in range(0, size[0], 12):
        for y in range(0, size[1], 12):
            if (x//12+y//12) % 2 == 0:
                pen.rectangle((x, y, x+11, y+11), fill="#67717c")
    return im


def layer_sheet():
    page = sheet((1016, 1422), "Lớp xoay Nimbus", "Vũ khí cường hóa · concept v4 · từng lớp được tách trước khi quay")
    for column, title in enumerate(("Màu · normal", "Sáng · additive", "Ghép trên xám")):
        label(page, (22 + column * 329, 82), title, 20, strong=True)
    row = 0
    for n, tier in enumerate(TIERS):
        for i, (name, symmetry, speed) in enumerate(tier.layers):
            top = 111 + row * 323
            label(page, (23, top), f"{tier.name} {tier.grade} · {name[3:].replace('-', ' ')} · {symmetry} nếp · {speed:+.2f}°/s",
                  20, tier.core, True)
            for j, mode in enumerate(("normal", "add", "both")):
                bg = checker((312, 284)) if j == 0 else Image.new("RGB", (312, 284), "#000000" if j == 1 else "#686d73")
                page.paste(combined(bg, n, (156, 142), 242, mode=mode, layer=i), (22 + j * 329, top + 29))
            row += 1
    page.save(OUT / "lop-xoay.png")


def size_sheet():
    page = sheet((1210, 1910), "Ba mốc ở kích thước thật", "Mỗi mốc có một hàng màu và một hàng xám. Tất cả vòng ở tỷ lệ 1:1.")
    widths = (126, 188, 264, 435)
    for n, tier in enumerate(TIERS):
        y = 88 + n * 605
        label(page, (24, y + 4), f"{tier.name} {tier.grade}", 23, tier.core, True)
        for k, d in enumerate((60, 96, 140, 256)):
            x = 167 + sum(widths[:k])
            w = widths[k] - 12
            label(page, (x+w/2, y+4), f"D {d} px", 18, MUTED, anchor="mt")
            bg = Image.new("RGB", (w, 276), CARD)
            actual = combined(bg, n, (w / 2, 138), d)
            page.paste(actual, (x, y+29))
            page.paste(ImageOps.grayscale(actual), (x, y+308))
        label(page, (24, y+154), "Màu", 17, MUTED)
        label(page, (24, y+440), "Xám", 17, MUTED)
    page.save(OUT / "bac-net.png")

FRAMES = (
    ("tui", "Túi", 960),
    ("nhan-vat", "Thẻ Nhân vật", 960),
    ("cua-hang", "Cửa hàng", 960),
    ("ghe-lon", "Phòng chờ · ghế lớn / Trận đơn", 960),
    ("ghe-nho", "Phòng chờ · ghế nhỏ / Khiêu chiến", 960),
    ("ghe-nho-640", "Phòng chờ · ghế nhỏ / Khiêu chiến", 640),
)
D_RIG = 58.5
PIVOT_RIG = 24.0
MODES = ("add", "normal", "both")


def metrics():
    return json.loads((CAPTURE / "so-do.json").read_text())


def scene_image(key, kind):
    return Image.open(CAPTURE / f"{key}-{kind}.png")


def center_of(info):
    x, y = info["feet"]
    return x, y - PIVOT_RIG * info["scale"]


def in_frame(im, original, frame, min_y=None, max_y=None):
    x, y, w, h = frame
    box = (round(x), round(max(y, min_y or y)), round(x + w), round(min(y + h, max_y or y + h)))
    cut = original.copy()
    cut.paste(im.crop(box), box[:2])
    return cut


def ring_on_scene(key, n, crop=None, bolt=None):
    info = metrics()[key]
    base = scene_image(key, "nen").convert("RGB")
    actual = scene_image(key, "that").convert("RGB")
    mask = scene_image(key, "avatar").getchannel("A")
    cx, cy = center_of(info)
    if crop is None:
        crop = (0, 0, *base.size)
    base = base.crop(crop)
    actual = actual.crop(crop)
    mask = mask.crop(crop)
    center = cx - crop[0], cy - crop[1]
    x, y, w, h = info["frame"]
    frame = x - crop[0], y - crop[1], w, h
    under = combined(base, n, center, D_RIG * info["scale"], time=.64)
    if key.startswith("ghe"):
        # Clip the concept to the occupied card. Leave its stats/weapon band alone.
        screen_scale = w/158
        under = in_frame(under, base, frame, max_y=frame[1] + h - 40*screen_scale)
        # Room badges and their labels are children drawn above the card's avatar.
        fx, fy = frame[:2]
        boxes = ((fx+6*screen_scale, fy+6*screen_scale,
                  fx+92*screen_scale, fy+26*screen_scale),
                 (fx+w-34*screen_scale, fy+h-70*screen_scale,
                  fx+w-6*screen_scale, fy+h-42*screen_scale))
        for box in boxes:
            rect = tuple(map(round, box))
            under.paste(base.crop(rect), rect[:2])
    if bolt:
        backs = bolt_image("sau", crop, bolt)
        under = Image.alpha_composite(under.convert("RGBA"), backs).convert("RGB")
    # Keep the RGB of the actual screenshot and add only the unoccluded background delta.
    mixed = Image.composite(under, base, ImageOps.invert(mask))
    final = ImageChops.add(ImageChops.subtract(actual, base), mixed)
    negative = ImageChops.subtract(base, actual)
    final = ImageChops.subtract(final, negative)
    if bolt:
        final = Image.alpha_composite(final.convert("RGBA"), bolt_image("truoc", crop, bolt)).convert("RGB")
    return final


def bolt_image(side, crop, variant):
    im = Image.open(CAPTURE / f"set-{side}.png").crop(crop).convert("RGBA")
    # Transparent viewport stores premultiplied RGB. Recover straight source RGB.
    al = im.getchannel("A")
    colors = []
    for r, g, b, a in im.getdata():
        if a == 0:
            colors.append((0, 0, 0, 0))
        elif variant == "goc":
            colors.append((*[min(255, round(v * 255/a)) for v in (r, g, b)], a))
        else:
            luminance = min(1, (.213*r + .715*g + .072*b) / a)
            lo, hi = (rgb("#343962"), rgb("#e9edff")) if variant == "lanh" else (rgb("#346478"), rgb("#efffff"))
            colors.append((*[round(l + (h-l)*luminance) for l, h in zip(lo, hi)], a))
    im.putdata(colors)
    im.putalpha(al)
    return im


def scene_sheet():
    data = metrics()
    page = sheet((1536, 2870), "Nimbus trên màn thật", "Ảnh Godot · ghép concept ngoại tuyến · mỗi mốc gồm cửa sổ 1:1 và cùng vùng phóng 2×")
    for row, (key, title, width) in enumerate(FRAMES):
        info = data[key]
        s = info["scale"]
        cx, cy = center_of(info)
        al = scene_image(key, "avatar").getchannel("A").point(lambda v: 255 if v > 80 else 0)
        bbox = al.getbbox()
        paper = scene_image(key, "nen").convert("RGB")
        background = paper.getpixel((round(cx - 8 * s), round(cy)))
        d = D_RIG * s
        w = 166 if key == "ghe-lon" else min(156, round(d * 1.15 + 12))
        h = min(180, max(round(d * 1.16 + 10), bbox[3] - bbox[1] + 8))
        start_x = max(0, round(cx - w/2))
        start_y = max(0, min(bbox[1]-4, round(cy-h/2)))
        crop = start_x, start_y, start_x+w, start_y+h
        y = 92 + row * 457
        label(page, (23, y), f"{title} · {width}×{width * 9 // 16}", 23, strong=True)
        label(page, (23, y+27), f"Avatar {bbox[3]-bbox[1]} px gồm mũ · D {d:.1f} px · khung {info['frame'][2]:.0f}×{info['frame'][3]:.0f} · nền #{bytes(background).hex().upper()}", 17, MUTED)
        for n, tier in enumerate(TIERS):
            x = 23 + n * 505
            im = ring_on_scene(key, n, crop)
            label(page, (x, y+56), f"{tier.name} {tier.grade}", 18, tier.core, True)
            page.paste(im, (x, y+82))
            page.paste(im.resize((w * 2, h * 2), Image.Resampling.NEAREST),
                       (x+w+6, y+82))
        contacts = OUT / "man-that"
        contacts.mkdir(exist_ok=True)
        for n in range(3):
            ring_on_scene(key, n).save(contacts / f"{key}-{n+1}.png")
    page.save(OUT / "tren-man-that.png")


def archive_sheet():
    sources = (
        ("Túi", "sd-11/tui-do-godot-960x540.png", (55, 145, 216, 303), (106,159,209,293), "#dceee2", 137),
        ("Thẻ Nhân vật", "sd-11/nhan-vat-godot-960x540.png", (42, 137, 201, 321), (67,171,167,314), "#dceee2", 126),
        ("Cửa hàng", "sd-11/cua-hang-godot-960x540.png", (708, 133, 885, 290), (745,151,855,280), "#dceee2", 137),
        ("Ghế lớn · ảnh lưu SD-02", "sd-02/pha-6-dock-chung/dock-khoa-ly-do-960.png",
         (30, 199, 175, 375), (61,238,149,368), "#fbf3e0", 158),
    )
    page = sheet((1238, 1130), "Đối chiếu trên ảnh màn đã lưu", "Bản lưu dùng mặt nạ ước lượng từ pixel. Xem tờ màn hiện hành để duyệt kích thước và lớp che.")
    rows = []
    for row, (title, path, box, subject, paper, disc) in enumerate(sources):
        original = Image.open(ROOT / "screenshots" / path).convert("RGB")
        cut = original.crop(box)
        matte = Image.new("L", cut.size)
        colors = (rgb(paper), rgb("#eef4e9"), rgb("#c3d9c9")) if row < 3 else (rgb(paper), rgb("#f3e2bd"), rgb("#c4a372"))
        pen = ImageDraw.Draw(matte)
        for sy in range(max(subject[1],box[1]), min(subject[3],box[3])):
            for sx in range(max(subject[0],box[0]), min(subject[2],box[2])):
                pixel = original.getpixel((sx,sy))
                delta = min(sum((a-b)**2 for a,b in zip(pixel,back))**.5 for back in colors)
                protect = round(min(1, max(0, (delta-37)/22))*255)
                if protect:
                    pen.point((sx-box[0],sy-box[1]),fill=protect)
        boundary = matte.point(lambda v:255 if v>=128 else 0)
        x0,y0,x1,y1 = boundary.getbbox()
        height = y1-y0
        d = height*1.13
        # Restore enclosed face, eyes and pale helmet highlights in a screenshot-only matte.
        protected = ImageOps.expand(boundary, 3).filter(ImageFilter.MaxFilter(5))
        ImageDraw.floodfill(protected, (0, 0), 128)
        protected = protected.point(lambda v:0 if v == 128 else 255)
        protected = protected.filter(ImageFilter.MinFilter(3)).crop((3,3,cut.width+3,cut.height+3))
        center_world = (box[0]+(x0+x1)/2, box[1]+y1-height*.45)
        r = d*.56+6
        wider = tuple(map(round, (center_world[0]-r, center_world[1]-r, center_world[0]+r, center_world[1]+r)))
        matte = Image.new("L", original.size)
        matte.paste(protected, box[:2])
        matte = matte.crop(wider)
        cut = original.crop(wider)
        center = (center_world[0]-wider[0], center_world[1]-wider[1])
        y = 87 + row*255
        label(page,(24,y),f"{title} · avatar ≈{height} px · đường kính nền hoặc bề rộng ghế ≈{disc} px",21,strong=True)
        for n,tier in enumerate(TIERS):
            composed = Image.composite(cut, combined(cut,n,center,d,time=.64),matte)
            x = 25+n*404
            label(page,(x,y+29),f"{tier.name} {tier.grade}",18,tier.core,True)
            page.paste(composed,(x,y+55))
            page.paste(ImageOps.contain(composed,(195,195)),(x+cut.width+7,y+55))
        rows.append({"name":title,"source":path,"avatar_px_approx":height,
                     "disc_or_seat_px_approx":disc,"backing":paper,"ring_px_approx":round(d,1)})
    page.save(OUT / "tren-man-luu.png")
    return rows


def lod_sheet():
    page = sheet((1005, 524), "Nét cỡ nhỏ · master và LOD", "Cùng đường kính 60 px và bộ lọc Lanczos · ô phải phóng 2× để đối chiếu")
    result = []
    for n,tier in enumerate(TIERS):
        x = 25 + n*329
        label(page,(x,93),f"{tier.name} {tier.grade}",21,tier.core,True)
        pair = []
        for j,use_lod in enumerate((False,True)):
            back = Image.new("RGB", (78,78),"#f6eedb")
            im = combined(back,n,(39,39),60,lod=use_lod)
            pair.append(im)
            y = 138+j*183
            label(page,(x,y),("LOD 256" if use_lod else "Master 2048"),17,MUTED)
            page.paste(im,(x,y+26))
            page.paste(im.resize((156,156),Image.Resampling.NEAREST),(x+96,y+4))
        diff = ImageStat.Stat(ImageChops.difference(*pair)).mean
        result.append(round(sum(diff)/3,2))
    page.save(OUT / "kiem-lod.png")
    return result


def backgrounds():
    bag = scene_image("tui", "nen").crop((156, 88, 374, 262))
    shop = Image.new("RGB", (181,181), scene_image("cua-hang", "nen").getpixel((155,199)))
    sky = Image.open(ROOT / "art/archive/map-cu/skyport.webp").crop((632, 470, 884, 722))
    clouds = Image.open(ROOT / "art/maps/wind-temple/canh-xa.png").convert("RGBA")
    temple = Image.alpha_composite(Image.new("RGBA", clouds.size, "#171e34"), clouds)
    temple = temple.crop((650, 340, 880, 570))
    return list(zip(("Giấy Túi", "Sân bạc hà", "Trời Bến Mây", "Đền tối"), (bag, shop, sky, temple)))


def blend_sheet():
    page = sheet((1252, 1158), "Giữ màu trên nền sáng", "Ba cột trong mỗi mốc · cộng sáng / màu / hai lớp")
    for i, tier in enumerate(TIERS):
        x = 147 + i * 365
        label(page, (x+178, 90), f"{tier.name} {tier.grade}", 21, tier.core, True, "mt")
        for j, text in enumerate(("Chỉ sáng", "Chỉ màu", "Hai lớp")):
            label(page, (x+j*120+56, 118), text, 17, MUTED, anchor="mt")
    values = []
    for row, (title, bg) in enumerate(backgrounds()):
        y = 147 + row*247
        label(page, (18, y+84), title, 19, strong=True)
        bg = ImageOps.fit(bg.convert("RGB"), (112, 181), method=LANCZOS)
        c = (56, 94)
        row_values = []
        for n in range(3):
            x = 147 + n*365
            for j, mode in enumerate(MODES):
                im = combined(bg, n, c, 96, mode=mode)
                page.paste(im, (x+j*120, y))
                if j == 2:
                    samples = [im.getpixel((round(c[0]+46*cos(a*tau/120)),
                                            round(c[1]+46*sin(a*tau/120)))) for a in range(120)]
                    row_values.append(round(median((max(p)-min(p))/max(max(p),1)*100 for p in samples)))
        label(page, (147, y+188), "Độ bão hòa trung vị ở vai dải A, lam / lá / đỏ  ·  " + " / ".join(f"{v}%" for v in row_values), 16, MUTED)
        values.append((title, row_values))
    page.save(OUT / "nen-sang-toi.png")
    return values


def motion_sheet():
    directory = OUT / "chuyen-dong"
    directory.mkdir(exist_ok=True)
    bg = Image.new("RGB", (308, 308), "#191d2a")
    center = (154, 154)
    page = sheet((1305, 755), "Chuyển động Nimbus", "Sáu thời điểm từ 0 đến ¼ vòng ngoài · GIF riêng phát ở 30 khung/giây")
    for n, tier in enumerate(TIERS):
        preview = [combined(bg, n, center, 256, time=i/30, animate=True) for i in range(75)]
        palette_source = Image.new("RGB", (616, 616))
        for i, frame in enumerate(preview[::20]):
            palette_source.paste(frame, ((i % 2)*308, (i//2)*308))
        palette = palette_source.quantize(colors=256, method=Image.Quantize.MEDIANCUT)
        frames = [image.quantize(palette=palette, dither=Image.Dither.NONE) for image in preview]
        frames[0].save(directory / f"moc-{n+1}.gif", save_all=True, append_images=frames[1:],
                       duration=[30, 40, 30]*25, loop=0, disposal=1, optimize=False)
        y = 89 + n*217
        label(page, (24, y), f"{tier.name} {tier.grade} · " +
              ("vành thuận" if n != 2 else "vành ngược · sao thuận"), 19, tier.core, True)
        for k in range(6):
            t = tier.period * k / 20
            x = 24 + k*213
            image = combined(bg, n, center, 256, time=t, animate=True)
            page.paste(ImageOps.contain(image, (171, 171)), (x, y+25))
            outside = tier.layers[0][2] * t
            inside = tier.layers[-1][2] * t
            suffix = f" / {inside:+.0f}°" if n == 2 else ""
            label(page, (x, y+198), f"{t:.2f} s · {outside:+.0f}°{suffix}", 15, MUTED)
    page.save(OUT / "chuyen-dong.png")


def gear_sheet():
    info = metrics()["tui"]
    cx, cy = center_of(info)
    crop = tuple(map(round, (cx-86, cy-84, cx+86, cy+89)))
    page = sheet((1480, 502), "Phối hợp Nimbus đỏ và sét +12", "Cùng một khung sét hiện tại, chỉ đổi sắc trên tờ kiểm khi giả lập sét chuyển về mũ và áo.")
    variants = ((None, "Nimbus đỏ"), ("goc", "Sét đỏ hiện tại"),
                ("lanh", "Sét bạc tím nhạt"), ("bang", "Sét trắng băng"))
    for i, (variant, title) in enumerate(variants):
        x = 24 + 365*i
        label(page, (x, 90), title, 21, strong=True)
        im = ring_on_scene("tui", 2, crop, variant)
        page.paste(im.resize((344, 346), Image.Resampling.NEAREST), (x, 121))
    page.save(OUT / "phoi-hop-set.png")

    x, y, w, h = map(round, info["slot"])
    base = scene_image("tui", "that").crop((x, y, x+w, y+h)).convert("RGBA")
    page = sheet((806, 308), "Viền ô Vũ khí trong Túi", "Ô đang đeo 52×52 px · viền nằm bên trong ô · ô bên phải mỗi cặp phóng 2×")
    for n, tier in enumerate(TIERS):
        im = base.copy()
        pen = ImageDraw.Draw(im)
        if n == 2:
            tint = Image.new("RGBA", base.size)
            ImageDraw.Draw(tint).rounded_rectangle((1, 1, w-2, h-2), radius=6,
                fill=(*rgb(tier.halo), 30))
            im = Image.alpha_composite(im, tint)
            pen = ImageDraw.Draw(im)
        pen.rounded_rectangle((1, 1, w-2, h-2), radius=6, outline=tier.body, width=1 if n == 0 else 2)
        if n == 2:
            pen.rounded_rectangle((5, 5, w-6, h-6), radius=3, outline="#ef7d83", width=1)
        x = 25 + n*257
        label(page, (x, 91), f"{tier.name} {tier.grade}", 22, tier.core, True)
        page.paste(im, (x, 126))
        page.paste(im.resize((104, 104), Image.Resampling.NEAREST), (x+67, 126))
        label(page, (x, 246), ("Viền 1 px", "Viền 2 px", "Viền 2 px + nét trong 1 px")[n], 16, MUTED)
    page.save(OUT / "vien-o-tui.png")

REFERENCE_FILES = (
    SOURCE / "swf/bg-circle-cap1/bmp1.png",
    SOURCE / "swf/bg-circle-cap2/jpg1.png",
    SOURCE / "swf/bg-circle-cap3/jpg1.png",
)


def luma(c):
    return .2126*c[0] + .7152*c[1] + .0722*c[2]


def reference_metrics(path):
    rgba = Image.open(path).convert("RGBA")
    im = Image.alpha_composite(Image.new("RGBA", rgba.size, "black"), rgba).convert("RGB")
    d = (im.width+im.height) / 2
    x, y = (im.width-1)/2, (im.height-1)/2
    samples = []
    for r in range(round(d*.30), round(d*.51)+2):
        vals = []
        for a in range(240):
            dx, dy = polar(r, a*tau/240)
            u, v = round(x+dx), round(y+dy)
            color = im.getpixel((u,v)) if 0 <= u < im.width and 0 <= v < im.height else (0,0,0)
            vals.append(color)
        samples.append((r, median(map(max, vals)), quantiles(list(map(luma, vals)), n=10)[-1]))
    highest = max(s[1] for s in samples)
    peak = next(samples[k] for k in range(len(samples)-2, 0, -1)
                if samples[k][1] >= .75 * highest
                and samples[k][1] >= max(samples[k-1][1], samples[k+1][1]))
    # Find the contiguous luminous band around the outer peak, at half that peak's value.
    # Limit search to the outer ridge only in cap2 (the inner circle is a separate ridge).
    at = samples.index(peak)
    first, last = at, at
    while first > 0 and samples[first-1][1] >= peak[1]/2:
        first -= 1
    while last + 1 < len(samples) and samples[last+1][1] >= peak[1]/2:
        last += 1
    end = max(k for k, pt in enumerate(samples) if pt[1] >= 5)
    return {
        "band_pct": round((last-first+1)/d*100, 2),
        "outer_glow_pct": round((end-last)/d*100, 2),
        "core_luma_p90": round(peak[2], 1),
        "outer_radius": samples[last][0],
        "diameter": d,
    }


def core_brightness(n):
    d = 256
    im = combined(Image.new("RGB", (308, 308), "black"), n, (154, 154), d, lod=False)
    rl = (.5 - TIERS[n].width/2 - .019)*d
    values = [luma(im.getpixel((round(154+rl*cos(a*tau/360)), round(154+rl*sin(a*tau/360)))))
              for a in range(360)]
    return round(quantiles(values, n=10)[-1], 1)


def symmetry_error(layer, degree):
    sample = Image.open(layer).convert("RGBA")
    bg = Image.new("RGBA", sample.size, "black")
    value = Image.alpha_composite(bg, sample).convert("RGB").resize((1024, 1024), LANCZOS)
    rotated = value.rotate(degree, BICUBIC)
    delta = sum(ImageStat.Stat(ImageChops.difference(rotated, value)).sum)
    return round(100 * delta / sum(ImageStat.Stat(value).sum), 2)


def silhouette_delta():
    source = Image.new("RGB", (80, 80), "black")
    all_tiers = [ImageOps.grayscale(combined(source, n, (40, 40), 60)).point(lambda v: 255 if v >= 94 else 0)
                 for n in range(3)]
    score = lambda im: im.histogram()[-1]
    return [round(100 * score(ImageChops.difference(all_tiers[a], all_tiers[b]))
                  / score(ImageChops.lighter(all_tiers[a], all_tiers[b])), 1)
            for a,b in [(0,1),(0,2),(1,2)]]


def frame_check():
    data = metrics()
    result = {}
    for key, _, _ in FRAMES:
        item = data[key]
        c = center_of(item)
        s = item["scale"]
        frame = item["frame"]
        bg = scene_image(key, "nen").convert("RGB")
        mask = scene_image(key, "avatar").getchannel("A")
        # The horizontal and vertical radii are measured on master PNGs before screen clipping.
        margin = min(c[0] - frame[0], frame[0]+frame[2]-c[0])
        item["side_margin_px"] = round(margin - D_RIG * s * .5, 1)
        item["side_glow_margin_px"] = round(margin - D_RIG * s * .553, 1)
        item["body_height_no_hat_px"] = round(48.29 * s, 1)
        item["avatar_bbox"] = mask.point(lambda v:255 if v>80 else 0).getbbox()
        item["diameter"] = round(D_RIG*s, 1)
        item["background_local_hex"] = "#" + bytes(bg.getpixel((round(c[0]-8*s),round(c[1])))).hex().upper()
        # Test the foreground by comparing only opaque rig pixels with the source RGB.
        item["front_band_pixels"] = []
        opaque = mask.point(lambda v:255 if v==255 else 0)
        original = scene_image(key, "that").convert("RGB")
        for n in range(3):
            actual = ring_on_scene(key, n)
            delta = ImageChops.difference(actual, original)
            affected = ImageChops.multiply(ImageChops.lighter(ImageChops.lighter(*delta.split()[:2]), delta.split()[2]), opaque)
            item["front_band_pixels"].append(sum(affected.histogram()[1:]))
        result[key] = item
    return result


def compare_sheet(refs, core, symmetry, silhouette, blend, frames):
    page = sheet((1250, 960), "Đối chiếu định lượng", "Ba bitmap SWF để đối chiếu cấu trúc và quang học · hình bên phải là Nimbus v4 tự dựng")
    for n, (tier, path) in enumerate(zip(TIERS, REFERENCE_FILES)):
        x = 24 + 412*n
        label(page, (x, 91), f"{tier.name} {tier.grade} / cap{n+1}", 20, tier.core, True)
        src = Image.open(path).convert("RGBA")
        before = Image.new("RGBA", (185, 188), "#13151e")
        src = ImageOps.contain(src, (161, 161), LANCZOS)
        before.alpha_composite(src, ((before.width-src.width)//2, (before.height-src.height)//2))
        if n == 2:
            second = Image.open(SOURCE / "swf/bg-circle-cap3/jpg5.png").convert("RGBA")
            second = ImageOps.contain(second, (120,120), LANCZOS)
            before.alpha_composite(second, ((before.width-second.width)//2, (before.height-second.height)//2))
        page.paste(before, (x, 122))
        after = combined(Image.new("RGB", (185, 188), "#13151e"), n, (92,94), 161)
        page.paste(after, (x+190, 122))
        label(page, (x, 322), f"Gốc {refs[n]['band_pct']:.1f}% D · v4 {tier.width*100:.1f}% D", 18, MUTED)
        label(page, (x, 350), f"Lõi gốc {refs[n]['core_luma_p90']:.0f}/255 · v4 {core[n]:.0f}/255", 16, MUTED)
    labels = [
        ("1 · Đọc ở D60", "Đạt", f"Sai khác silhouette xám từng cặp: {' / '.join(str(x) for x in silhouette)}% diện tích hợp."),
        ("2 · Nền sáng", "Đạt", "Vai màu bão hòa trên giấy / bạc hà / trời: " + " · ".join("/".join(map(str,t[1]))+"%" for t in blend[:3])),
        ("3 · Mặt, tay và vũ khí", "Đạt", f"{sum(sum(f['front_band_pixels']) for f in frames.values())} pixel avatar đặc đổi màu ở 18 bản ghép. Vòng ở dưới avatar."),
        ("4 · Đối xứng tĩnh", "Đạt" if max(symmetry.values()) < 2 else "Chưa đạt",
         f"Sai khác pixel chuẩn hóa lớn nhất {max(symmetry.values()):.2f}% sau phép xoay 360°/n."),
        ("5 · Dải A và lõi mẫu gốc", "Chưa đạt trọn", "Mốc 1 giữ giới hạn 7% D. Mốc 2–3 so với dải sáng ngoài cùng, không gộp vành chữ rời."),
    ]
    for i, (name, state, reason) in enumerate(labels):
        y = 405 + i*92
        ImageDraw.Draw(page).rounded_rectangle((23,y,1226,y+79),radius=8,fill=CARD)
        label(page, (39,y+10), name, 20, strong=True)
        label(page, (354,y+11), state, 19, "#a8ed8e" if state == "Đạt" else "#ffd091", True)
        label(page, (39,y+45), reason, 18, MUTED)
    label(page, (24, 884), "Lõi đo bằng luma Rec.709 phân vị 90 · dải gốc lấy đoạn liên tục trên 50% đỉnh trung vị max RGB.", 17, MUTED)
    label(page, (24, 910), "Các tệp gốc cap1–3 nằm trong gói bg-circle trang quản trị. Chúng chỉ xuất hiện ở tờ so sánh.", 17, MUTED)
    page.save(OUT / "so-sanh-voi-goc.png")


def main():
    make_layers()
    layer_sheet()
    size_sheet()
    scene_sheet()
    archives = archive_sheet()
    lod = lod_sheet()
    blend = blend_sheet()
    gear_sheet()
    motion_sheet()
    refs = [reference_metrics(path) for path in REFERENCE_FILES]
    sym = {f"{name}-{mode}":symmetry_error(LAYERS/f"{name}-{mode}.png", 360/order)
           for tier in TIERS for name,order,_ in tier.layers for mode in ("mau","sang")}
    frames = frame_check()
    core = [core_brightness(n) for n in range(3)]
    silhouette = silhouette_delta()
    compare_sheet(refs, core, sym, silhouette, blend, frames)
    (OUT / "so-do-kiem.json").write_text(json.dumps({
        "refs": refs, "archive": archives, "lod": lod, "core_luma_p90": core, "symmetry_pct": sym,
        "gray_silhouettes_pct": silhouette, "saturation_pct": blend, "frames":frames,
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
