"""Dựng viền màu vật liệu quanh vùng alpha ≥ 128 (Pillow)."""

import argparse
import colorsys
import math

from PIL import Image, ImageFilter


def highlight(angle, start, end, fade):
    """Góc 0° sang phải, 90° lên trên. Mất nét ở tâm cung sáng."""
    span = (end - start) % 360
    relative = (angle - start) % 360
    if relative > span:
        return 1.0
    return 1.0 - min(1.0, min(relative, span - relative) / fade)


def outline(image, width, start, end, fade):
    source = image.convert("RGBA")
    mask = source.getchannel("A").point(lambda value: 255 if value >= 128 else 0)
    radius = math.ceil(width + 0.5)
    offsets = sorted(
        (math.hypot(dx, dy), dx, dy)
        for dx in range(-radius, radius + 1)
        for dy in range(-radius, radius + 1)
        if 0 < math.hypot(dx, dy) < width + 0.5
    )
    search = mask.filter(ImageFilter.MaxFilter(radius * 2 + 1))
    ink = Image.new("RGBA", source.size)
    core, adjacent = mask.load(), search.load()
    pixels, edge = source.load(), ink.load()
    bounds = search.getbbox()
    if bounds is None:
        return source
    left, top, right, bottom = bounds
    for y in range(top, bottom):
        for x in range(left, right):
            if not adjacent[x, y] or core[x, y]:
                continue
            for distance, dx, dy in offsets:
                nx, ny = x - dx, y - dy
                if 0 <= nx < source.width and 0 <= ny < source.height and core[nx, ny]:
                    break
            else:
                continue
            alpha = min(1.0, width + 0.5 - distance)
            angle = math.degrees(math.atan2(-dy, dx)) % 360
            alpha *= highlight(angle, start, end, fade)
            hue, saturation, value = colorsys.rgb_to_hsv(*(c / 255 for c in pixels[nx, ny][:3]))
            shade = colorsys.hsv_to_rgb(hue, min(1, saturation + 0.10), value * 0.30)
            edge[x, y] = (*[round(c * 255) for c in shade], round(alpha * 255))
    return Image.alpha_composite(ink, source)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source")
    parser.add_argument("output")
    parser.add_argument("--width", type=float, default=4.5, help="Độ dày viền, pixel nguồn.")
    parser.add_argument("--fade-start", type=float, default=100)
    parser.add_argument("--fade-end", type=float, default=190)
    parser.add_argument("--fade-ramp", type=float, default=35, help="Độ dài chuyển nét ở mỗi đầu cung, độ.")
    args = parser.parse_args()
    if args.width <= 0 or args.fade_ramp <= 0:
        parser.error("Độ dày và độ dài chuyển nét phải lớn hơn 0.")
    with Image.open(args.source) as source:
        outline(source, args.width, args.fade_start, args.fade_end, args.fade_ramp).save(args.output)


if __name__ == "__main__":
    main()
