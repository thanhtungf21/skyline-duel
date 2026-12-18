"""Make local RGB edits to the approved NV1 crops; preserve every alpha pixel."""
from pathlib import Path
import shutil

from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
ART = HERE.parents[4] / "art/equipment/nv1"


def rider(source):
    alpha = source.getchannel("A")
    opaque = alpha.point(lambda value: 255 if value >= 128 else 0)
    # Fill the exterior from a transparent border, excluding enclosed cutouts.
    outside = Image.new("L", (source.width + 2, source.height + 2))
    outside.paste(opaque, (1, 1))
    ImageDraw.floodfill(outside, (0, 0), 128)
    outside = outside.crop((1, 1, source.width + 1, source.height + 1))
    silhouette = outside.point(lambda value: 0 if value == 128 else 255)
    shell = silhouette.filter(ImageFilter.MinFilter(17)).load()
    inner = silhouette.filter(ImageFilter.MinFilter(9)).load()
    mask = opaque.load()
    src = source.load()
    result = source.copy()
    dst = result.load()
    directions = ((-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, -1), (-1, 1), (1, 1))

    for y in range(286, source.height - 4):
        for x in range(4, source.width - 4):
            if not (mask[x, y] and inner[x, y]) or shell[x, y]:
                continue
            # Extend the existing outline from the outward side by up to two pixels.
            dx, dy = min(directions, key=lambda d: sum(
                silhouette.getpixel((x + d[0] * n, y + d[1] * n))
                for n in range(3, 9)
                if 0 <= x + d[0] * n < source.width and 0 <= y + d[1] * n < source.height
            ))
            reach = 1 if dx and dy else 2
            ink = src[x + reach * dx, y + reach * dy]
            old = src[x, y]
            if ink[3] >= 128 and sum(ink[:3]) < 105 and sum(ink[:3]) < .9 * sum(old[:3]):
                strength = min(1, (y - 286) / 30)
                rgb = tuple(round(a + (b - a) * strength) for a, b in zip(old[:3], ink[:3]))
                dst[x, y] = (*rgb, old[3])
    return result


def shades(source):
    src = source.load()
    result = source.copy()
    dst = result.load()
    # Blend the single-pixel dark fragments into the neighboring lens/rim tones.
    for cx, cy in (
        (51, 5), (305, 5), (333, 5), (60, 55), (182, 65), (204, 65),
        (167, 85), (219, 85), (159, 95), (102, 105), (241, 105),
    ):
        for y in range(cy - 5, min(cy + 6, source.height)):
            for x in range(cx - 4, cx + 5):
                old = src[x, y]
                neighbors = [src[x + dx, y + dy] for dx, dy in
                             ((-3, 0), (3, 0), (0, -2), (0, 2), (-2, 1), (2, -1))
                             if 0 <= y + dy < source.height and src[x + dx, y + dy][3] >= 245]
                if old[3] < 245 or not neighbors:
                    continue
                strength = min(1, 1.55 * (1 - abs(x - cx) / 5) * (1 - abs(y - cy) / 6))
                rgb = tuple(round(v + (sum(p[i] for p in neighbors) / len(neighbors) - v) * strength)
                            for i, v in enumerate(old[:3]))
                dst[x, y] = (*rgb, old[3])
    # Feather the short dark marks immediately beside the broad lens reflections.
    # Leave the dark frame alone: its near-black values barely differ in the scan.
    for cx, cy in ((60, 55), (182, 65), (204, 65), (167, 85), (219, 85), (159, 95), (103, 105)):
        for y in range(cy - 7, cy + 8):
            opaque_row = sorted((src[x, y][:3] for x in range(cx - 12, cx + 13)
                                 if src[x, y][3] >= 250), key=sum)
            if not opaque_row:
                continue
            tone = opaque_row[3 * len(opaque_row) // 4]
            for x in range(cx - 5, cx + 6):
                old = dst[x, y]
                if old[3] < 245 or sum(old[:3]) >= sum(tone):
                    continue
                amount = max(0, 1 - ((x - cx) / 6) ** 2 - ((y - cy) / 8) ** 2)
                rgb = tuple(round(a + (b * .85 - a) * amount)
                            for a, b in zip(old[:3], tone))
                dst[x, y] = (*rgb, old[3])
    return result


for name, edit in (("rider", rider), ("shades", shades)):
    before = HERE / "truoc" / f"{name}.png"
    shutil.copyfile(ART / before.name, before)
    original = Image.open(before).convert("RGBA")
    updated = edit(original)
    assert updated.getchannel("A").tobytes() == original.getchannel("A").tobytes()
    updated.save(HERE / "sau" / before.name)
