#!/usr/bin/env python3
"""Căn tranh ImageGen vào khung sân, tách alpha và ghép các lớp cổng A."""
from pathlib import Path

from PIL import Image, ImageOps

from tach_da import terrain_layers

HERE = Path(__file__).resolve().parent
SOURCE = HERE / "nguon"
OUT = HERE / "lop"
SIZE = (1440, 810)
FILTER = Image.Resampling.LANCZOS


def source(name):
    return Image.open(SOURCE / f"{name}.png").convert("RGBA")


def tight(im, threshold=12):
    return im.crop(im.getchannel("A").point(lambda a: 255 if a >= threshold else 0).getbbox())


def place_layer(name, box, strength=1.0):
    x, y, w, h = box
    tile = tight(source(name)).resize((w, h), FILTER)
    if strength != 1:
        tile.putalpha(tile.getchannel("A").point(lambda a: round(a * strength)))
    layer = Image.new("RGBA", SIZE)
    layer.alpha_composite(tile, (x, y))
    layer.save(OUT / f"{name}.png")


def decor():
    atlas = source("trang-tri")
    w, h = atlas.size
    tiles = [
        tight(atlas.crop((i % 4 * w // 4, i // 4 * h // 2,
                         (i % 4 + 1) * w // 4, (i // 4 + 1) * h // 2)))
        for i in range(8)
    ]
    layer = Image.new("RGBA", SIZE)
    objects = [
        (0, 96, 384, 51, 29, 1), (1, 1332, 382, 54, 32, 1),
        (2, 98, 415, 16, 25, 1), (3, 1335, 415, 16, 23, 1),
        (2, 697, 486, 24, 34, 1), (3, 730, 486, 24, 34, 1),
        (4, 280, 421, 66, 20, .82), (4, 1209, 416, 61, 16, .79),
        (5, 433, 741, 51, 36, 1), (5, 962, 734, 44, 32, 1),
        (6, 291, 372, 145, 11, .47), (6, 1088, 357, 173, 13, .42),
        (6, 499, 711, 238, 19, .43), (7, 38, 455, 39, 17, 1),
        (7, 250, 453, 32, 19, 1), (7, 1152, 453, 35, 19, 1),
        (7, 1381, 456, 33, 15, 1),
    ]
    for tile, x, y, width, height, strength in objects:
        im = tiles[tile].resize((width, height), FILTER)
        if strength != 1:
            im.putalpha(im.getchannel("A").point(lambda a: round(a * strength)))
        layer.alpha_composite(im, (x, y))
    layer.save(OUT / "trang-tri.png")


def rims():
    atlas = source("vien-ho")
    for i, name in enumerate(("da", "go", "thang")):
        cell = atlas.crop((0, atlas.height * i // 3, atlas.width, atlas.height * (i + 1) // 3))
        tile = ImageOps.contain(tight(cell), (480, 120), FILTER)
        tile.save(OUT / f"vien-ho-{name}.png")
    atlas.resize((630, 630), FILTER).save(OUT / "vien-ho.png")


def main():
    ImageOps.fit(source("troi"), SIZE, FILTER).save(OUT / "troi.png")
    place_layer("canh-xa", (0, 388, 1440, 422), .83)
    place_layer("may-gan", (0, 768, 1440, 63), .68)
    decor()
    rims()
    terrain_layers(OUT)
    merged = Image.new("RGBA", SIZE)
    for name in ("troi", "canh-xa", "nen-cung", "dat", "trang-tri", "may-gan"):
        merged.alpha_composite(Image.open(OUT / f"{name}.png").convert("RGBA"))
    merged.convert("RGB").save(HERE / "ghep.png")


if __name__ == "__main__":
    main()
