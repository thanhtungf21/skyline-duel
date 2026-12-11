"""SD-11 MB-20: baked outline width at the silhouette, in source px.
Divide by the layer's texel ratio (tools/captures/sd11_mb20_do_texel.gd) for screen px.

  python3 tools/measure_outline.py <png>...

For every boundary pixel (opaque, with a transparent 4-neighbour) walk inward
along each axis whose outside neighbour is transparent, counting pixels that
stay as dark as the outline (luma < max(edge luma + 18, 0) and < 70).
Width at that pixel = shortest walk. Report median and quartiles."""
import sys
from PIL import Image
def luma(p): return 0.299*p[0]+0.587*p[1]+0.114*p[2]
def measure(path, region=None):
    im = Image.open(path).convert('RGBA')
    if region: im = im.crop(region)
    w, h = im.size; px = im.load()
    op = lambda x, y: 0 <= x < w and 0 <= y < h and px[x, y][3] >= 128
    widths = []
    for y in range(h):
        for x in range(w):
            if not op(x, y): continue
            dirs = [(dx, dy) for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)) if not op(x-dx, y-dy)]
            if not dirs: continue
            l0 = luma(px[x, y])
            if l0 >= 70: widths.append(0); continue
            lim = min(l0 + 18, 70)
            best = None
            for dx, dy in dirs:
                k = 0; cx, cy = x, y
                while op(cx, cy) and luma(px[cx, cy]) < lim and k < 200:
                    k += 1; cx += dx; cy += dy
                best = k if best is None else min(best, k)
            widths.append(best)
    return widths
def summary(ws):
    hit = sorted(v for v in ws if v > 0)
    if not hit: return None
    q = lambda p: hit[int(p*(len(hit)-1))]
    return {"edge": len(ws), "outlined": round(len(hit)/len(ws), 2), "p25": q(.25), "p50": q(.5), "p75": q(.75)}
if __name__ == '__main__':
    for f in sys.argv[1:]: print(f, summary(measure(f)))
