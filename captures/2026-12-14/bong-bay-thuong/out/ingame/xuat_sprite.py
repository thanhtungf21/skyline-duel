"""Xuất PNG RGBA của Giọt tím từ cùng đường cong với các tờ concept."""
from pathlib import Path
import math
import sys

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "concept"))
from dung_to import marker_sprite, sprite

DEST = HERE / "sprites"
DENSITY = 4
CELL = 64 * DENSITY
CENTER = CELL // 2
SPAWN_TIMES = (0, 55, 118, 169, 280)
BURST_TIMES = (0, 28, 55, 91, 119)
CREAM = (255, 244, 207)  # #FFF4CF
GOLD = (255, 195, 74)
PURPLE = (200, 102, 255)
RAYS = ((-.9, -.8), (.45, -1), (.94, -.2), (.65, .85), (-.7, .85), (-1.13, .12))


def alpha(color, opacity):
    return (*color, round(255 * opacity))


def circle(draw, radius, color, *, line=0.):
    r = radius * DENSITY
    box = (CENTER-r, CENTER-r, CENTER+r, CENTER+r)
    if line:
        draw.ellipse(box, outline=color, width=round(line * DENSITY))
    else:
        draw.ellipse(box, fill=color)


def star(draw, x, y, radius, color, angle=0):
    points = []
    for i in range(8):
        a = angle + i * math.tau / 8
        d = radius if i % 2 == 0 else radius*.25
        points.append((CENTER + (x+math.cos(a)*d)*DENSITY, CENTER + (y+math.sin(a)*d)*DENSITY))
    draw.polygon(points, fill=color)


def cream_glow(radius, opacity):
    glow = Image.new("RGBA", (CELL, CELL))
    r = radius * DENSITY
    for y in range(CENTER-r, CENTER+r+1):
        for x in range(CENTER-r, CENTER+r+1):
            distance = math.hypot(x+.5-CENTER, y+.5-CENTER) / r
            if distance < 1:
                falloff = 1 - distance**2 * (3 - 2*distance)
                glow.putpixel((x, y), alpha(CREAM, opacity * falloff))
    return glow


def appear(index):
    gradient = {1: (13, .90), 2: (20, .96)}
    image = cream_glow(*gradient[index]) if index in gradient else Image.new("RGBA", (CELL, CELL))
    draw = ImageDraw.Draw(image)
    ring, intensity = [(8, .54), (11, .9), (20, .68), (27, .27), (29, 0)][index]
    if not intensity:
        return image
    circle(draw, ring, alpha(CREAM, intensity), line=.75)
    for x, y, r in ((-.9, -.52, 2.7), (.86, -.66, 3), (1.01, .54, 2), (-.81, .64, 1.7)):
        star(draw, x*ring, y*ring, r, alpha(CREAM, intensity))
    if index == 0:
        star(draw, 0, 0, 6, alpha(GOLD, 1))
    elif index == 1:
        circle(draw, 4.7, alpha(CREAM, 1))
    return image


def burst(index):
    image = Image.new("RGBA", (CELL, CELL))
    draw = ImageDraw.Draw(image)
    radius, width, opacity, ray_reach, ray_size = (
        (4, 1.2, .94, 5, 2.8),
        (15, 1.7, .98, 18, 3.4),
        (20, 2.0, .98, 24, 3.1),
        (21, 1.6, .77, 26, 2.7),
        (21.5, 1.1, .52, 27, 2.2),
    )[index]
    circle(draw, radius, alpha(GOLD, opacity), line=width)
    for i, (x, y) in enumerate(RAYS):
        length = math.hypot(x, y)
        color = PURPLE if i % 2 == 0 else GOLD
        star(draw, x*ray_reach/length, y*ray_reach/length, ray_size, alpha(color, opacity), .32*i)
    if index < 3:
        star(draw, 0, 0, (5, 9, 7)[index], alpha(CREAM, (1., .98, .84)[index]))
    return image


def back_scale(time):
    t = max(0, min(1, (time-55)/225))
    return 1+3.164*(t-1)**3+2.164*(t-1)**2


def assembled_spawn(index):
    image = appear(index)
    scale = back_scale(SPAWN_TIMES[index])
    if scale > .001:
        oversize = sprite("ribbon", 4*scale)
        position = ((CELL-oversize.width)//2, (CELL-oversize.height)//2)
        image.alpha_composite(oversize, position)
    return image


def atlas(filename, frames):
    image = Image.new("RGBA", (CELL*len(frames), CELL))
    for i, frame in enumerate(frames):
        image.alpha_composite(frame, (i*CELL, 0))
    image.save(DEST/filename, optimize=True)


if __name__ == "__main__":
    DEST.mkdir(exist_ok=True)
    atlas("giot-tim.png", [sprite("ribbon", 4., sway) for sway in (n / 8 for n in range(-6, 7))])
    atlas("xuat-hien.png", [assembled_spawn(i) for i in range(len(SPAWN_TIMES))])
    atlas("tia-va-vang.png", [appear(i) for i in range(len(SPAWN_TIMES))])
    atlas("bung-no.png", [burst(i) for i in range(len(BURST_TIMES))])
    for side in (10, 7):
        marker_sprite(side).save(DEST/f"dau-ban-do-{side}.png", optimize=True)
