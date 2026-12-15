"""Vẽ bản master Nimbus gốc ở 2048 px. Dùng Cairo cho nét và Pillow cho cộng sáng."""
from dataclasses import dataclass
from functools import lru_cache
from math import cos, pi, sin, tau
from pathlib import Path
import random

import cairo
from PIL import Image, ImageChops, ImageFilter, ImageOps

OUT = Path(__file__).resolve().parent
SIZE = 2048
RADIUS = 855


@dataclass(frozen=True)
class Layer:
    slug: str
    title: str
    speed: float
    size: float = 1.0
    phase: float = 0.0
    exposure: float = 1.0

    @property
    def arrow(self):
        return "↻" if self.speed > 0 else "↺"


@dataclass(frozen=True)
class Tier:
    number: int
    title: str
    color: tuple[int, int, int]
    hot: tuple[int, int, int]
    diameter: float
    period: float
    breath: float
    opacity: float
    particles: int
    lifetime: float
    layers: tuple[Layer, ...]


TIERS = (
    Tier(1, "Triều quang", (15, 164, 255), (215, 251, 255), 1.13, 22, .014, .10, 0, 0, (
        Layer("01-vanh-rune", "Vành văn tự băng lam", 360 / 22),
    )),
    Tier(2, "Sao hải lưu", (255, 45, 139), (255, 231, 245), 1.17, 14, .018, .12, 4, 1.45, (
        Layer("02-sao-hai-luu", "Vòng đôi và sao tám cánh", 360 / 14),
    )),
    Tier(3, "Ấn lam điện", (99, 60, 255), (233, 226, 255), 1.21, 9, .018, .11, 8, 1.9, (
        Layer("03-vanh-ky-tu", "Vành văn tự chàm", -40),
        Layer("03-da-giac", "Ấn lục giác", 40, .73, 8, .97),
    )),
    Tier(4, "Kinh vĩ ngọc", (0, 255, 161), (222, 255, 242), 1.25, 6.8, .021, .11, 12, 2.15, (
        Layer("04-kinh-tuyen", "Vành kinh tuyến", 360 / 6.8),
        Layer("04-cung-kinh", "Bốn cung đan", -60, .77, 20, .86),
        Layer("04-la-ban", "La bàn bốn hướng", 12, .49, 12, .93),
    )),
    Tier(5, "Dát vàng", (255, 146, 14), (255, 247, 215), 1.29, 5, .023, .12, 18, 2.35, (
        Layer("05-quang-mien", "Hào quang và chùm tia", -72),
        Layer("05-vanh-kham", "Vành khảm văn tự", 84, .83, 7, .91),
        Layer("05-tia-kinh", "Mười hai tia đan", -96, .65, -6, .92),
        Layer("05-loi-nhat-thuc", "Ấn nhật thực", 108, .37, 12, 1.0),
    )),
)


def polar(radius, angle):
    return radius * cos(angle), radius * sin(angle)


class Etching:
    def __init__(self):
        self.surface = cairo.ImageSurface(cairo.FORMAT_A8, SIZE, SIZE)
        self.ctx = cairo.Context(self.surface)
        self.ctx.translate(SIZE / 2, SIZE / 2)
        self.ctx.set_line_cap(cairo.LINE_CAP_ROUND)
        self.ctx.set_line_join(cairo.LINE_JOIN_ROUND)
        self.ctx.set_antialias(cairo.ANTIALIAS_BEST)

    def stroke(self, width, light):
        self.ctx.set_source_rgba(1, 1, 1, light)
        self.ctx.set_line_width(width)
        self.ctx.stroke()

    def path(self, points, width=3.0, light=.8, close=False):
        ctx = self.ctx
        ctx.move_to(*points[0])
        for point in points[1:]:
            ctx.line_to(*point)
        if close:
            ctx.close_path()
        self.stroke(width, light)

    def arc(self, radius, start=0, end=tau, width=3, light=.7):
        self.ctx.new_sub_path()
        self.ctx.arc(0, 0, radius, start, end)
        self.stroke(width, light)

    def bezier(self, start, curves, width=3, light=.75, close=False):
        self.ctx.move_to(*start)
        for curve in curves:
            self.ctx.curve_to(*curve)
        if close:
            self.ctx.close_path()
        self.stroke(width, light)

    def dot(self, x, y, radius, light):
        self.ctx.new_sub_path()
        self.ctx.arc(x, y, radius, 0, tau)
        self.ctx.set_source_rgba(1, 1, 1, light)
        self.ctx.fill()

    def polygon(self, sides, radius, tip=tau / 4, width=4, light=.7, step=1):
        self.path([polar(radius, tip + i * step * tau / sides) for i in range(sides)],
                  width, light, True)

    def ellipse(self, xr, yr, width=3, light=.8):
        self.ctx.save()
        self.ctx.scale(xr / yr, 1)
        self.arc(yr, width=width, light=light)
        self.ctx.restore()

    def rings(self, *specs):
        for radius, width, light in specs:
            self.arc(radius, width=width, light=light)

    def dots(self, radius, count, size=2.1, light=.55, shift=0):
        for i in range(count):
            self.dot(*polar(radius, shift + i * tau / count), size * (1.32 if i % 4 == 0 else 1), light)

    def ticks(self, radius, count, length, shift=0):
        for i in range(count):
            theta = i * tau / count + shift
            main = i % 8 == 0
            inward = length if main else length * .43
            self.path([polar(radius - inward, theta), polar(radius, theta)],
                      3.6 if main else 2.2, .76 if main else .45)

    def flare(self, x, y, length, phase=0, light=.9):
        self.dot(x, y, 4.5, light)
        for direction in range(4):
            theta = phase + direction * pi / 2
            ax, ay = polar(length * (1 if direction % 2 == 0 else .68), theta)
            self.path([(x, y), (x + ax, y + ay)], 2.7, light * .75)
            self.path([(x, y), (x + ax * .35, y + ay * .35)], 4.3, light * .89)

    def diamonds(self, radius, count, size, phase=0, light=.77):
        for i in range(count):
            theta = phase + i * tau / count
            points = [polar(radius - size, theta), polar(radius, theta + size * .52 / radius),
                      polar(radius + size, theta), polar(radius, theta - size * .52 / radius)]
            self.path(points, 3.6, light, True)
            self.dot(*polar(radius, theta), 2.3, light)

    def petal(self, radius, root, half_width, angle, width=4, light=.88):
        self.ctx.save()
        self.ctx.rotate(angle)
        self.bezier(
            (root, 0), [(radius * .45, -half_width, radius * .83, -half_width * .66, radius, 0),
                        (radius * .83, half_width * .66, radius * .45, half_width, root, 0)],
            width, light, True)
        self.ctx.restore()

    def interlace(self, count, inner, outer, sweep, phase, light=.8):
        for i in range(count):
            theta = phase + i * tau / count
            self.ctx.save()
            self.ctx.rotate(theta)
            self.bezier((inner, 0), [(inner + 60, -110, outer * .75, -190, *polar(outer, -sweep)),
                                     (*polar(outer * .76, -sweep / 2), outer * .84, 95, outer, 0)], 3.5, light)
            self.ctx.restore()

    def glyph_band(self, radius, count, height, seed, phase=0):
        # Bộ văn tự dùng chung nét móc, chạc và dấu chấm.
        # Mỗi ký tự có cụm đoạn thẳng và đường cong riêng.
        strokes = (
            (((-.46, .35), (-.20, -.44), (.36, -.31), (.13, .03)), ((-.40, .14), (.30, .34))),
            (((-.47, -.29), (-.08, -.09), (-.38, .43)), ((-.08, -.09), (.44, -.45), (.32, .35))),
            (((.36, -.45), (-.34, -.16), (-.23, .32), (.08, .43)), ((-.34, -.16), (.23, .15), (.43, -.10))),
            (((-.45, .21), (-.14, -.44), (.32, -.04), (.03, .34), (-.45, .21)), ((.32, -.04), (.48, .36))),
            (((-.39, -.40), (-.27, .32), (.42, -.09)), ((-.18, -.28), (.36, -.48)), ((.14, .07), (.41, .38))),
            (((-.40, -.08), (.15, -.45), (.44, -.26), (.07, .37)), ((-.33, .39), (-.13, .12), (.43, .26))),
            (((-.47, .40), (-.27, -.36), (.25, -.20)), ((.36, -.46), (.16, .01), (.43, .34)), ((-.27, .11), (.15, .07))),
            (((-.37, -.48), (-.04, -.12), (.38, -.32), (.16, .45)), ((-.44, .27), (-.04, -.12), (.35, .08))),
        )
        rng = random.Random(seed)
        side = [rng.randrange(len(strokes) + 2) for _ in range(count // 2)]
        for i, value in enumerate(side * 2):
            theta = phase + tau * i / count
            x, y = polar(radius, theta)
            self.ctx.save()
            self.ctx.translate(x, y)
            self.ctx.rotate(theta + pi / 2)
            if value < len(strokes):
                for points in strokes[value]:
                    self.path([(x * height, y * height) for x, y in points], 3.9, .90)
            else:
                flip = 1 if value == len(strokes) else -1
                self.ctx.scale(flip, 1)
                self.bezier((-.40 * height, .38 * height), [
                    (-.52 * height, -.28 * height, .34 * height, -.54 * height, .40 * height, -.15 * height),
                    (.46 * height, .08 * height, -.19 * height, .17 * height, -.11 * height, -.09 * height),
                ], 3.7, .92)
                self.dot(.23 * height, .32 * height, 2.7, .82)
            self.ctx.restore()

    def mask(self):
        self.surface.flush()
        return Image.frombuffer("L", (SIZE, SIZE), bytes(self.surface.get_data()), "raw",
                                "L", self.surface.get_stride(), 1)


def draw_tide(e):
    e.rings((839, 5.0, .92), (820, 2.2, .44), (705, 4, .73), (680, 2, .40))
    e.glyph_band(762, 56, 64, 851)
    e.dots(715, 104, 2.3, .55)
    e.dots(687, 76, 1.7, .39, .013)
    e.ticks(830, 144, 24)
    e.diamonds(803, 14, 11, .08, .56)
    for a in range(4):
        e.flare(*polar(840, pi / 4 + a * pi / 2), 29, a * pi / 2, .79)


def draw_rose(e):
    e.rings((837, 5, 1), (786, 4.4, .94), (746, 2.1, .54), (520, 2.5, .42), (213, 3, .64))
    e.dots(764, 116, 2.6, .65)
    e.ticks(830, 144, 29, pi / 8)
    e.glyph_band(711, 48, 40, 495, .036)
    e.polygon(8, 554, pi / 8, 2.9, .57)
    star = [polar((698 if i % 4 == 0 else 583) if i % 2 == 0 else 447,
                  i * tau / 16) for i in range(16)]
    e.path(star, 4.4, .88, True)
    for i in range(8):
        a = i * tau / 8
        e.petal(698 if i % 2 == 0 else 583, 129, 138, a, 4.6 if i % 2 == 0 else 3.4, .97)
        e.flare(*polar(698 if i % 2 == 0 else 583, a), 40 if i % 2 == 0 else 22, a, .88)
    e.ellipse(144, 57, 4.0, .96)
    e.rings((72, 3.5, .90), (92, 2.2, .57))
    e.flare(0, 0, 47, 0, 1)


def draw_indigo_rim(e):
    e.rings((837, 5.4, 1), (822, 2.4, .55), (669, 4.3, .86), (637, 2.3, .48))
    e.glyph_band(747, 52, 76, 30, pi / 52)
    e.ticks(819, 192, 29)
    e.dots(687, 116, 2.4, .58, .033)
    e.dots(798, 108, 2.4, .53, .019)
    for i in range(12):
        a = i * tau / 12
        e.arc(851, a + .07, a + .26, 2.7, .67)
        if i % 3 == 0:
            e.flare(*polar(837, a), 44, a, .92)
    e.diamonds(657, 16, 11, .03)


def draw_indigo_core(e):
    e.polygon(6, 812, 0, 5.4, 1)
    e.polygon(6, 766, 0, 2.6, .66)
    e.polygon(6, 612, pi / 6, 4.0, .82)
    e.polygon(6, 454, 0, 3.0, .66)
    e.interlace(6, 100, 732, pi / 8, 0, .83)
    e.dots(372, 72, 2.4, .59)
    e.rings((175, 3.4, .83), (126, 2.3, .56))
    for i in range(6):
        a = i * tau / 6
        e.flare(*polar(812, a), 25, a, .91)
    e.flare(0, 0, 28, 0, .75)


def draw_jade_rim(e):
    e.rings((837, 5.4, 1), (823, 2.4, .58), (687, 3.5, .80), (663, 2.2, .50))
    e.glyph_band(749, 64, 61, 887)
    e.ticks(814, 192, 30)
    e.dots(701, 124, 2.2, .66)
    for i in range(12):
        a = i * tau / 12
        e.arc(864, a + .045, a + .34, 2.6, .71)
        e.arc(878, a + .125, a + .265, 2.1, .49)
        if i % 3 == 0:
            e.flare(*polar(839, a), 52, a, 1)
    e.diamonds(680, 24, 14, .03, .7)


def draw_jade_arcs(e):
    e.dots(824, 108, 2.8, .68)
    e.interlace(4, 373, 820, pi / 3.3, 0, .96)
    e.interlace(4, 433, 758, pi / 3.8, .10, .68)
    e.diamonds(760, 8, 30, pi / 8)
    for i in range(4):
        a = i * tau / 4
        e.arc(696, a - .46, a + .16, 4, .88)
        e.arc(563, a - .28, a + .32, 2.7, .65)
        e.arc(841, a - .18, a + .30, 4.0, .91)
        e.flare(*polar(841, a + .30), 38, a, .95)
    e.polygon(4, 669, pi / 4, 3.0, .63)


def draw_jade_compass(e):
    e.polygon(4, 687, pi / 4, 3.8, .75)
    e.polygon(4, 776, 0, 3.6, .77)
    e.rings((360, 3.4, .85), (236, 2.5, .55))
    e.dots(491, 64, 2.3, .66)
    for i in range(4):
        a = i * pi / 2
        e.petal(829, 113, 204, a, 5.3, 1)
        e.petal(709, 160, 131, a, 3.0, .73)
        e.flare(*polar(829, a), 44, a, 1)


def draw_gold_corona(e):
    e.rings((830, 6.0, 1), (813, 3, .75), (777, 2.6, .69), (738, 2.5, .55))
    e.dots(760, 144, 2.7, .67)
    e.ticks(820, 144, 23, .015)
    for i in range(24):
        a = i * tau / 24
        main = i % 6 == 0
        e.arc(846, a + .015, a + .142, 3.1, .84)
        if i % 2 == 0:
            e.flare(*polar(858, a), 68 if main else 37, a, 1 if main else .76)
        if main:
            for j in range(-4, 5):
                a0 = a + j * .018
                e.path([polar(835 + abs(j) * 2, a0),
                        polar(937 - abs(j) * 14, a0 + j * .010)], 3.8 if j == 0 else 2.9, .9 - abs(j) * .12)
    e.diamonds(796, 24, 14, .04, .8)


def draw_gold_runes(e):
    e.rings((831, 5.6, 1), (708, 5.0, .89), (684, 2.8, .69))
    e.glyph_band(771, 64, 64, 47)
    e.ticks(820, 144, 24)
    e.dots(729, 112, 2.7, .69)
    e.dots(850, 128, 2.7, .74)
    for i in range(16):
        a = i * tau / 16
        e.arc(854, a + .06, a + .25, 2.8, .75)
        if i % 4 == 0:
            e.flare(*polar(830, a), 43, a, .92)


def draw_gold_rays(e):
    e.polygon(12, 842, pi / 12, 4.0, .85, 5)
    e.polygon(12, 788, 0, 2.8, .66, 5)
    e.interlace(12, 275, 802, pi / 11, 0, .89)
    e.polygon(6, 550, 0, 3.8, .75)
    e.rings((344, 3.4, .77), (282, 2.2, .51))
    e.dots(676, 88, 2.6, .64)
    for i in range(12):
        a = i * tau / 12
        e.flare(*polar(840, a + pi / 12), 46 if i % 3 == 0 else 24, a, .94)


def draw_gold_core(e):
    e.polygon(5, 822, -pi / 2, 5.6, 1, 2)
    e.polygon(5, 703, pi / 2, 4.2, .92, 2)
    e.polygon(10, 490, pi / 2, 3.0, .75)
    e.dots(638, 82, 3, .63)
    e.ellipse(281, 122, 5, .94)
    e.rings((166, 3.7, .86), (106, 2.9, .74))
    e.flare(0, 0, 117, 0, 1)


DRAWINGS = (draw_tide, draw_rose, draw_indigo_rim, draw_indigo_core, draw_jade_rim,
            draw_jade_arcs, draw_jade_compass, draw_gold_corona, draw_gold_runes,
            draw_gold_rays, draw_gold_core)


@lru_cache
def strength_mask(level):
    return [round(value * level) for value in range(256)]


def radiance(mask, light_color, halo_color, tier):
    image = Image.new("RGB", (SIZE, SIZE))
    # Four Gaussian bands. Slight dilations preserve the colored emission between the hairline and outer scatter.
    seeds = (mask, mask.filter(ImageFilter.MaxFilter(5)), mask.filter(ImageFilter.MaxFilter(11)))
    for blur, amplitude, seed in (
        (23, .17 + tier * .015, seeds[2]), (11, .38 + tier * .025, seeds[2]),
        (5.0, .58 + tier * .026, seeds[1]), (2.3, .69, seeds[0]),
    ):
        glow = seed.filter(ImageFilter.GaussianBlur(blur)).point(strength_mask(amplitude))
        image = ImageChops.add(image, ImageOps.colorize(glow, (0, 0, 0), halo_color))
    core = ImageOps.colorize(mask, (0, 0, 0), light_color)
    return ImageChops.add(image, core)


def masters():
    (OUT / "lop").mkdir(exist_ok=True)
    layer_pairs = [(tier, layer) for tier in TIERS for layer in tier.layers]
    for (tier, layer), paint in zip(layer_pairs, DRAWINGS, strict=True):
        e = Etching()
        paint(e)
        image = radiance(e.mask(), tier.hot, tier.color, tier.number)
        assert image.size == (2048, 2048) and image.mode == "RGB"
        assert image.crop((0, 0, 2048, 4)).getbbox() is None
        image.save(OUT / "lop" / f"{layer.slug}.png", compress_level=4)
        print(layer.slug, image.getbbox(), flush=True)


if __name__ == "__main__":
    masters()
