"""Nét tay Bézier của mẫu MB-19 Phi công, dùng lại trên canvas A2."""
import io
from functools import lru_cache
from math import atan2, cos, hypot, radians, sin
from pathlib import Path

import cairo
from PIL import Image

BODY = Path(__file__).resolve().parents[5] / "art/equipment/body/chuan"
S = 43.4842
SIZE = (1480, 1000)
ORIGIN = (348, 914)

@lru_cache(maxsize=None)
def read(path):
    return Image.open(path).convert("RGBA")


def rgb(hex_color):
    return tuple(bytes.fromhex(hex_color.lstrip("#")))


def color(ctx, hex_color):
    ctx.set_source_rgb(*(v / 255 for v in rgb(hex_color)))


def sample_palette(path, points):
    return ["#%02x%02x%02x" % read(path).getpixel(point)[:3] for point in points]


CLOTH_SAMPLES = [(247, 124), (265, 132), (210, 99)]
SKIN_SAMPLES = [(248, 159), (245, 405)]
PALETTE = {
    "cloth": sample_palette(BODY / "body_hold.png", CLOTH_SAMPLES),
    "skin": sample_palette(BODY / "head_side.png", SKIN_SAMPLES) + ["#492b2a"],
    "cloth_samples": CLOTH_SAMPLES,
    "skin_samples": SKIN_SAMPLES,
    "skin_highlight": "#ffdbc2",
    "cloth_source": "art/equipment/body/chuan/body_hold.png",
    "skin_source": "art/equipment/body/chuan/head_side.png",
}


def canvas(size):
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, *size)
    ctx = cairo.Context(surface)
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    return surface, ctx


def raster(surface):
    output = io.BytesIO()
    surface.write_to_png(output)
    output.seek(0)
    return Image.open(output).convert("RGBA")


def path(ctx, *commands):
    ctx.new_path()
    for vals in commands:
        if len(vals) == 2:
            ctx.move_to(*vals)
        elif len(vals) == 6:
            ctx.curve_to(*vals)
        elif len(vals) == 3:
            ctx.line_to(*vals[1:])
        else:
            ctx.close_path()


def paint(ctx, fill, stroke=None, weight=1):
    color(ctx, fill)
    if stroke is None:
        ctx.fill()
    else:
        ctx.fill_preserve()
        color(ctx, stroke)
        ctx.set_line_width(weight)
        ctx.stroke()


def add(a, b, gain=1):
    return tuple(x + gain*y for x, y in zip(a, b))


def sub(a, b):
    return add(a, b, -1)


def normal(a, b):
    dx, dy = sub(b, a)
    length = hypot(dx, dy)
    return -dy/length, dx/length


def cp(*points):
    return tuple(v for point in points for v in point)


def fit_point(p):
    return add(ORIGIN, p, S)


def mapped(canvas_rect, size, feet, zoom, image):
    x, y, w, h = canvas_rect
    return affine(image, size, (0, 0), add(feet, (x, y), zoom), zoom*w/image.width,
                  across=zoom*h/image.height)


def affine(image, size, anchor, at, scale, angle=0, across=None):
    angle = radians(angle)
    across = scale if across is None else across
    u, v = cos(angle) / scale, sin(angle) / scale
    w, z = -sin(angle) / across, cos(angle) / across
    x, y = at
    ax, ay = anchor
    inverse = (u, v, ax - u*x - v*y, w, z, ay - w*x - z*y)
    return image.transform(size, Image.Transform.AFFINE, inverse, Image.Resampling.BILINEAR)


def sleeve(shoulder, elbow, grip, far):
    surface, ctx = canvas(SIZE)
    ctx.translate(*ORIGIN)
    ctx.scale(S, S)
    n0, n1 = normal(shoulder, elbow), normal(elbow, grip)
    t0, t1 = (n0[1], -n0[0]), (n1[1], -n1[0])
    base, shadow, edge = PALETTE["cloth"]
    if far:
        base, shadow = shadow, base
    # Hai đường viền cong qua khuỷu. Đầu trong vai mở nét để hòa vào thân.
    s0, s1 = add(shoulder, n0, -2.16), add(shoulder, n0, 2.16)
    e0, e1 = add(elbow, n0, -2.16), add(elbow, n0, 2.16)
    f0, f1 = add(elbow, n1, -2.18), add(elbow, n1, 2.18)
    w0, w1 = add(grip, n1, -2.02), add(grip, n1, 2.02)
    c0 = add(shoulder, t0, -2.18)
    outline = (
        s0, cp(add(s0, t0, 2), add(e0, t0, -.78), e0),
        cp(add(e0, t0, .72), add(f0, t1, -.68), f0),
        cp(add(f0, t1, 1.1), add(w0, t1, -1.1), w0),
        cp(add(w0, t1, 1.1), add(w1, t1, 1.0), w1),
        cp(add(w1, t1, -1.2), add(f1, t1, .92), f1),
        cp(add(f1, t1, -.8), add(e1, t0, .8), e1),
        cp(add(e1, t0, -1.0), add(s1, t0, 1.8), s1),
        cp(add(s1, t0, -1.2), add(c0, n0, 1.0), c0),
        cp(add(c0, n0, -1.0), add(s0, t0, -1.1), s0), (),
    )
    path(ctx, *outline)
    paint(ctx, base)
    ctx.save()
    path(ctx, *outline)
    ctx.clip()
    lower = 1 if n0[1] >= 0 else -1
    upper_elbow = add(elbow, n0, -.65*lower)
    fold = add(elbow, n1, .53*lower)
    path(ctx, add(shoulder, n0, .15*lower),
         cp(add(shoulder, t0, 1.65), add(upper_elbow, t0, -1.52), upper_elbow),
         cp(add(upper_elbow, t0, .72), add(fold, t1, -.46), fold),
         cp(add(fold, t1, 1.21), add(grip, n1, .68*lower), add(grip, t1, 1.5)),
         ("L", *add(w1, (4, 6))), ("L", *add(elbow, (1, 6))),
         ("L", *add(shoulder, (-3, 6))), ())
    paint(ctx, shadow)
    ctx.restore()
    # Viền hở ở chỗ nối vai, thu gọn vào cổ tay. Nếp vải nằm trong mảng bóng.
    # Bỏ phần nét chui vào vai, giữ đường viền ở phần tay rời khỏi thân.
    path(ctx, add(s0, t0, 1.35), *outline[1:7],
         cp(add(e1, t0, -1.0), add(s1, t0, 2.1), add(s1, t0, 1.65)))
    color(ctx, edge)
    ctx.set_line_width(.40)
    ctx.stroke()
    ctx.save()
    ctx.translate(*elbow)
    ctx.rotate(atan2(t1[1], t1[0]))
    path(ctx, (-.4, .85), (.15, 1.31, .65, 1.2, 1.1, 1.07),
         (.56, 1.45, .09, 1.54, -.4, .85), ())
    paint(ctx, edge if far else shadow)
    ctx.restore()
    return raster(surface)


# Nét nắm bầu, có gò cái và mặt dưới hơi phẳng. Các gò chìm trong cùng một mảng da.
PALM = (
    (-4.72, .15), (-4.81, -1.55, -3.96, -3.78, -2.10, -4.35),
    (-.76, -4.77, .55, -4.49, 1.66, -4.26),
    (3.28, -4.31, 4.64, -2.67, 4.72, -1.02),
    (4.88, .44, 4.55, 1.51, 3.92, 2.69),
    (3.15, 4.18, 1.82, 4.53, .32, 4.61),
    (-1.42, 4.76, -3.58, 4.25, -4.22, 2.77),
    (-4.63, 1.98, -4.72, .95, -4.72, .15), (),
)


def palm(grip, far, open_hand, lip=False):
    surface, ctx = canvas(SIZE)
    ctx.translate(*fit_point(grip))
    ctx.scale(S*.973, S*.973)
    base, shade, edge = PALETTE["skin"]
    if far:
        base = "#e8a27f"
    if open_hand:
        ctx.rotate(-.1)
    if lip:
        path(ctx, (3.42, -3.46), (4.76, -2.83, 4.96, -1.58, 4.95, -.68),
             (5.02, .88, 4.46, 2.34, 3.86, 2.79),
             (3.33, 2.88, 2.65, 2.3, 2.79, 1.43),
             (3.21, .3, 3.20, -.4, 2.89, -1.88),
             (2.62, -2.48, 2.92, -3.13, 3.42, -3.46), ())
        paint(ctx, base)
        path(ctx, (3.42, -3.46), (4.76, -2.83, 4.96, -1.58, 4.95, -.68),
             (5.02, .88, 4.46, 2.34, 3.86, 2.79))
        color(ctx, edge)
        ctx.set_line_width(.40)
        ctx.stroke()
    else:
        path(ctx, *PALM)
        paint(ctx, base, edge, .40)
        path(ctx, (-4.44, .39), (-3.11, 2.31, -1.67, 2.54, -.14, 2.55),
             (1.58, 2.52, 2.76, 2.01, 4.54, .51),
             (4.32, 2.24, 3.26, 4.18, 1.41, 4.28),
             (-.45, 4.75, -3.2, 4.07, -3.96, 2.73),
             (-4.38, 2.10, -4.53, 1.14, -4.44, .39), ())
        paint(ctx, shade)
        path(ctx, (-3.37, -1.78), (-3.05, -2.77, -1.73, -3.51, -.56, -3.29),
             (.30, -3.14, .28, -2.73, -.39, -2.61),
             (-1.55, -2.49, -2.37, -2.21, -2.90, -1.71),
             (-3.13, -1.45, -3.47, -1.46, -3.37, -1.78), ())
        paint(ctx, PALETTE["skin_highlight"] if not far else PALETTE["skin"][0])
    return raster(surface)
