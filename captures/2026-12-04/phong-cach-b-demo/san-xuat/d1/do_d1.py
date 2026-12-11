"""Align a D1 candidate to B2 by the head (ear width + fine search), measure body vs approved frame."""
import sys
from PIL import Image, ImageChops, ImageStat
B = Image.open('B2-khung-than.png').convert('RGBA')
HEAD_H, HEAD_W, CHIN, FLOOR = 816, 893, 1222, 1829
def sol(im): return im.getchannel('A').point(lambda v: 255 if v >= 128 else 0)
def ong(im):
    g = Image.new('RGBA', im.size, (128, 128, 128, 255)); g.alpha_composite(im); return g.convert('RGB')
BG = ong(B); BOX = (380, 380, 1330, 1100)
hb = sol(B).crop((0, 0, B.width, 1100)).getbbox()
def fit(path):
    d = Image.open(path).convert('RGBA'); a = sol(d)
    top = a.getbbox()[1]
    # ear width = widest row in the head band (top .. top+0.75*width guess)
    rows = [a.crop((0, y, d.width, y + 1)).getbbox() for y in range(top, top + 500)]
    ear = max((r[2] - r[0], r) for r in rows if r)[1]
    s0 = (hb[2] - hb[0]) / (ear[2] - ear[0])
    best = None
    for k in (0.98, 0.99, 1.0, 1.01, 1.02):
        s = s0 * k; r = d.resize((round(d.width * s), round(d.height * s)), Image.LANCZOS)
        ox0, oy0 = hb[0] - ear[0] * s, hb[1] - top * s
        for dx in range(-8, 9, 2):
            for dy in range(-8, 9, 2):
                c = Image.new('RGBA', B.size); c.paste(r, (round(ox0 + dx), round(oy0 + dy)))
                e = sum(ImageStat.Stat(ImageChops.difference(BG.crop(BOX), ong(c).crop(BOX))).mean) / 3
                if best is None or e < best[0]: best = (e, s, c)
    e, s, c = best
    ca = sol(c); bb = ca.getbbox()
    body = ca.crop((0, CHIN + 20, B.width, B.height)).getbbox()
    return c, dict(err=round(e, 2), scale=round(s, 3), sole=bb[3], h=round((bb[3] - CHIN) / HEAD_H, 3),
                   w=round((body[2] - body[0]) / HEAD_W, 3), gap=FLOOR - bb[3], x=(body[0], body[2]))
if __name__ == '__main__':
    for p in sys.argv[1:]:
        c, m = fit(p); print(p, m)
        c.save('d1/' + p.split('/')[-1].replace('.png', '-can.png'))
