"""SD-11 MB-22: line widths of a chibi v2 avatar sprite, in source px (1200 x 1800 canvas).

  python3 tools/measure_line_width.py <png>... [--step 10]

Works with coloured (material) outlines, unlike tools/measure_outline.py which expects dark ink.
Scans every `step` rows. Outer width: from each alpha>=128 edge, walk inward counting pixels
darker than 0.72 x the median luma of the 15..45 px behind them. Inner lines: runs of opaque
pixels darker than 0.6 x the upper quartile of their +-12 px neighbourhood, up to 12 px wide,
at least 25 px inside the silhouette. Bands follow the SK1 canvas: head y<720, body and arms
y<1140, legs below. Standard: docs/design/chibi-v2-quy-chuan.md section 3."""
import sys
from statistics import median, quantiles
from PIL import Image


def luma(p):
    return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]


def band(y):
    return "head" if y < 720 else ("body" if y < 1140 else "legs")


def measure(path, step=10):
    im = Image.open(path).convert("RGBA")
    px = im.load()
    w, h = im.size
    outer = {"head": [], "body": [], "legs": []}
    inner = []
    for y in range(0, h, step):
        xs = [x for x in range(w) if px[x, y][3] >= 128]
        if len(xs) < 60:
            continue
        for x0, d in ((xs[0], 1), (xs[-1], -1)):
            prof = [luma(px[x0 + i * d, y]) for i in range(45) if 0 <= x0 + i * d < w]
            if len(prof) < 45:
                continue
            ref = median(prof[15:45])
            n = 0
            for v in prof:
                if v >= ref * 0.72:
                    break
                n += 1
            if n:
                outer[band(y)].append(n)
        row = [luma(px[x, y]) if px[x, y][3] >= 250 else None for x in range(w)]
        x = xs[0] + 25
        while x < xs[-1] - 25:
            v = row[x]
            if v is None:
                x += 1
                continue
            near = [row[i] for i in range(x - 12, x + 13) if row[i] is not None]
            ref = quantiles(near, n=4)[2] if len(near) > 4 else v
            if v < ref * 0.6:
                start = x
                while x < xs[-1] - 25 and row[x] is not None and row[x] < ref * 0.6:
                    x += 1
                if x - start <= 12:
                    inner.append(x - start)
            x += 1
    return outer, inner


def summary(values):
    if len(values) < 4:
        return f"n={len(values)}"
    q = quantiles(values, n=4)
    return f"median {median(values):g}  quartiles {q[0]:g}-{q[2]:g}  n={len(values)}"


def main(argv):
    step = 10
    if "--step" in argv:
        i = argv.index("--step")
        step = int(argv[i + 1])
        argv = argv[:i] + argv[i + 2:]
    if not argv:
        print(__doc__)
        return 1
    for path in argv:
        outer, inner = measure(path, step)
        print(path)
        for name, values in outer.items():
            print(f"  outer {name:5} {summary(values)}")
        print(f"  inner       {summary(inner)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
