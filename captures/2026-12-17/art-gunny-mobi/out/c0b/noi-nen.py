"""Downsample two native redraws and join their overlap along a low-difference seam."""

from pathlib import Path
from PIL import Image, ImageChops, ImageFilter

OUT = Path(__file__).resolve().parent
SIZE = (1680, 1200)
LEFT_WIDTH = round(850 * SIZE[0] / 1484)
START_RIGHT = SIZE[0] - LEFT_WIDTH
OVERLAP = LEFT_WIDTH - START_RIGHT


def tile(name):
    with Image.open(OUT / "nguon" / f"nen-ve-{name}.png") as image:
        assert image.width >= LEFT_WIDTH and image.height >= SIZE[1]
        return image.convert("RGB").resize((LEFT_WIDTH, SIZE[1]), Image.Resampling.LANCZOS)


def join():
    left, right = tile("trai"), tile("phai")
    a = left.crop((START_RIGHT, 0, LEFT_WIDTH, SIZE[1]))
    b = right.crop((0, 0, OVERLAP, SIZE[1]))
    difference = ImageChops.difference(a, b).convert("L").filter(ImageFilter.GaussianBlur(4))
    cost = difference.load()
    previous = [abs(x-OVERLAP/2) * 0.09 for x in range(OVERLAP)]
    parents = []
    for y in range(SIZE[1]):
        row, parent = [], []
        for x in range(OVERLAP):
            candidates = range(max(0, x-2), min(OVERLAP, x+3))
            index = min(candidates, key=lambda px: previous[px] + abs(px-x) * 3)
            row.append(previous[index] + abs(index-x)*3 + cost[x,y] + abs(x-OVERLAP/2)*0.09)
            parent.append(index)
        parents.append(parent)
        previous = row
    x = min(range(OVERLAP), key=previous.__getitem__)
    seam = []
    for parent in reversed(parents):
        seam.append(x)
        x = parent[x]
    alpha = Image.new("L", a.size)
    alpha.putdata([round(max(0, min(1, (x-pos+12)/24))*255)
                   for pos in reversed(seam) for x in range(OVERLAP)])
    panel = Image.new("RGB", SIZE)
    panel.paste(left)
    panel.paste(right, (START_RIGHT, 0))
    panel.paste(Image.composite(b, a, alpha), (START_RIGHT, 0))
    panel.save(OUT / "nen-dao-V25.png")


if __name__ == "__main__":
    join()
