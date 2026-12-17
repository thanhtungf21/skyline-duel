"""Căn ảnh ImageGen theo khung gốc, ráp phần tô bên trong viền script."""

from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from vien import outline

OUT = Path(__file__).resolve().parent
C0B = OUT.with_name("c0b")
RESAMPLE = Image.Resampling.LANCZOS


def load(folder, name):
    with Image.open(folder / f"{name}.png") as image:
        return image.convert("RGBA")


def silhouette(image):
    return image.getchannel("A").point(lambda alpha: 255 if alpha >= 128 else 0)


def body_bounds(image):
    core = silhouette(image)
    center = (image.width // 2, image.height // 2)
    if core.getpixel(center):
        ImageDraw.floodfill(core, center, 128)
        return core.point(lambda value: 255 if value == 128 else 0).getbbox()
    return core.filter(ImageFilter.MedianFilter(5)).getbbox()


def fit_interiors(source, edit, margin):
    bounds = body_bounds(source)
    left, top, right, bottom = bounds
    registered = Image.new("RGBA", source.size)
    registered.paste(edit.crop(body_bounds(edit)).resize((right - left, bottom - top), RESAMPLE), (left, top))
    overlap = ImageChops.darker(silhouette(source), silhouette(registered))
    interior = overlap.filter(ImageFilter.MinFilter(2 * margin + 1)).filter(ImageFilter.GaussianBlur(2))
    result = Image.composite(registered.convert("RGB"), source.convert("RGB"), interior)
    result.putalpha(source.getchannel("A"))
    return result


def building(key):
    stem = f"cong-trinh-{key}"
    source = load(C0B, f"{stem}-V25")
    edit = load(OUT, "imagegen-sandau-3" if key == "sandau" else "imagegen-xuongren")
    interior = fit_interiors(source, edit, margin=6)
    outline(interior, 4.8, 100, 190, 35).save(OUT / f"{stem}-V25c.png")


def pieces(image):
    """Tách dải theo các khoảng trống dọc giữa năm mảnh."""
    columns, _ = silhouette(image).getprojection()
    starts = [x for x, opaque in enumerate(columns) if opaque and (x == 0 or not columns[x - 1])]
    ends = [x + 1 for x, opaque in enumerate(columns) if opaque and (
        x == image.width - 1 or not columns[x + 1])]
    if len(starts) != 5 or len(ends) != 5:
        raise ValueError("Dải HUD phải có đúng năm mảnh cách nhau theo chiều ngang.")
    boundaries = [0, *((end + start) // 2 for end, start in zip(ends[:-1], starts[1:])), image.width]
    return [(left, 0, right, image.height) for left, right in zip(boundaries, boundaries[1:])]


def hud():
    source = load(C0B, "hud-dai-V25")
    edit = load(OUT, "imagegen-hud")
    strip = Image.new("RGBA", source.size)
    for bounds, edit_bounds, mix in zip(pieces(source), pieces(edit), (0.65, 1, 0, 1, 1), strict=True):
        base = source.crop(bounds)
        painted = fit_interiors(base, edit.crop(edit_bounds), margin=2)
        tile = Image.blend(base, painted, mix)
        strip.paste(tile, bounds[:2])
    # Avatar và nút cam chạm hai mép atlas V2.5. Chừa chỗ cho viền ngoài.
    inset = Image.new("RGBA", strip.size)
    inset.paste(strip.resize((strip.width - 8, strip.height), RESAMPLE), (4, 0))
    outline(inset, 3.5, 100, 190, 35).save(OUT / "hud-dai-V25c.png")


if __name__ == "__main__":
    for key in ("sandau", "xuongren"):
        building(key)
    hud()
