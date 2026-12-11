"""Concept: Sấm Sét shot with a jagged lightning tail (option A, drawn in code at runtime).
Everything is drawn at 4x and averaged down, like the engine's antialiased lines at 1x."""
import math, random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
SS = 4
INK, CYAN, CORE, YEL, EDGE_Y = (23,40,75), (89,233,255), (255,255,255), (255,211,38), (96,68,29)
HEAD = Image.open(ROOT/"art/equipment/arsenal/shots/lightning.png").convert("RGBA")
BALL = (0.665, 0.503)
FRAME = Image.open(ROOT/"captures/2026-12-09/phao-sam-set/pow-lightning/01-thuong-bay-960.png").convert("RGB")
FONT = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 15)
BOLD = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 17)


def sky(w, h, x=0, y=0):
    return FRAME.crop((560+x, 205+y, 560+x+w, 205+y+h)).copy()


def path_points(head, angle_deg, length, curve=0.0, n=40):
    """Points from the head backwards along the flight path (the path bends down toward the head)."""
    pts = []
    a = math.radians(angle_deg)
    for i in range(n+1):
        t = length*i/n
        # behind the head: go back along -heading, rising slightly (arc)
        bend = curve*(t/length)**2*length
        pts.append((head[0]-math.cos(a)*t, head[1]+math.sin(a)*t - bend))
    return pts


def jag(pts, amp, tick, seed, step=4.0):
    """Zig-zag the path: a stable offset per (seed, tick, index), fading to nothing at the head."""
    out = [pts[0]]
    total = len(pts)-1
    k = 1
    acc = 0.0
    last = pts[0]
    for i in range(1, total+1):
        p = pts[i]
        acc += math.dist(last, p)
        last = p
        if acc < step and i != total:
            continue
        acc = 0.0
        r = random.Random(seed*1000 + tick*31 + i)
        d = (pts[min(i+1, total)][0]-pts[i-1][0], pts[min(i+1, total)][1]-pts[i-1][1])
        n = math.hypot(*d) or 1.0
        nx, ny = -d[1]/n, d[0]/n
        grow = min(1.0, i/ (total*0.35))          # no wobble right at the head
        fade = 1.0 - 0.35*(i/total)
        o = (r.random()*2-1)*amp*grow*fade
        out.append((p[0]+nx*o, p[1]+ny*o))
    return out


def stroke(d, pts, w, col):
    d.line([(x*SS, y*SS) for x, y in pts], fill=col, width=max(1, round(w*SS)), joint="curve")


def bolt(d, pts, scale=1.0, yellow_edge=False):
    """Three layers: dark edge, cyan body, white core. Width tapers with a few segments."""
    n = len(pts)
    for i in range(n-1):
        t = i/(n-1)
        taper = 1.0 - 0.7*t
        stroke(d, pts[i:i+2], 4.6*1.25*scale*taper, INK)
    for i in range(n-1):
        t = i/(n-1)
        taper = 1.0 - 0.7*t
        stroke(d, pts[i:i+2], 3.0*1.25*scale*taper, CYAN)
    for i in range(n-1):
        t = i/(n-1)
        taper = 1.0 - 0.7*t
        stroke(d, pts[i:i+2], 1.3*scale*taper, CORE)


def fork(d, base_pts, at, side, length, tick, seed, scale=1.0):
    i = max(1, min(len(base_pts)-2, int(len(base_pts)*at)))
    p = base_pts[i]
    a, b = base_pts[i-1], base_pts[i+1]
    ang = math.atan2(b[1]-a[1], b[0]-a[0]) + side*math.radians(38)
    r = random.Random(seed*77 + tick*13 + i)
    pts = [p]
    for k in range(1, 4):
        ang += (r.random()*2-1)*0.5
        pts.append((pts[-1][0]+math.cos(ang)*length/3, pts[-1][1]+math.sin(ang)*length/3))
    for w, c in ((3.0, INK), (1.8, CYAN), (0.8, CORE)):
        stroke(d, pts, w*scale, c)


def head(im, center, scale=1.0, ring=False, angle=0.0):
    size = (round(40*scale*SS), round(40*scale*SS*HEAD.height/HEAD.width))
    sprite = HEAD.resize(size, Image.LANCZOS)
    ox, oy = round(BALL[0]*size[0]), round(BALL[1]*size[1])
    pad = max(size)
    big = Image.new("RGBA", (pad*2, pad*2), (0,0,0,0))
    big.alpha_composite(sprite, (pad-ox, pad-oy))      # ball sits at the canvas centre
    big = big.rotate(angle, Image.BICUBIC, center=(pad, pad))
    im.alpha_composite(big, (round(center[0]*SS)-pad, round(center[1]*SS)-pad))
    if ring:
        d = ImageDraw.Draw(im)
        c = (center[0]*SS, center[1]*SS); r = 8.6*scale*SS
        d.ellipse((c[0]-r, c[1]-r, c[0]+r, c[1]+r), outline=INK, width=round(3.4*SS))
        d.ellipse((c[0]-r, c[1]-r, c[0]+r, c[1]+r), outline=(255,193,90), width=round(1.8*SS))


def render_shot(canvas_size, head_at, angle, tick, *, pow_shot=False, lanes=(0,), boosted=False,
                old=False, seed=1):
    w, h = canvas_size
    layer = Image.new("RGBA", (w*SS, h*SS), (0,0,0,0))
    d = ImageDraw.Draw(layer)
    for lane in lanes:
        a = angle + lane*6
        hd = (head_at[0]+lane*0, head_at[1]-lane*22*(1 if len(lanes) > 1 else 0))
        if len(lanes) > 1:
            hd = (head_at[0]-lane*8, head_at[1]-lane*26)
        L = 62 if pow_shot else 46
        base = path_points(hd, a, L, curve=0.18)
        if old:
            d.line([(x*SS, y*SS) for x, y in base[:22]], fill=CYAN+(150,), width=round(2.2*(1.7 if pow_shot else 1)*SS))
        else:
            main = jag(base, 5.4 if pow_shot else 4.0, tick, seed+lane+2)
            bolt(d, main, 1.25 if pow_shot else 1.0)
            for j, (at, side) in enumerate([(0.42, 1), (0.7, -1)] if pow_shot else [(0.5, 1)]):
                fork(d, main, at, side, 18 if pow_shot else 13, tick, seed+lane+j, 1.2 if pow_shot else 1.0)
            # beads: small sparks dropping off the tail
            r = random.Random(seed*9+tick)
            for k in range(3 if pow_shot else 2):
                q = main[min(len(main)-1, 3+k*3)]
                s = 1.1 + r.random()*0.8
                d.ellipse(((q[0]-s)*SS, (q[1]-s)*SS, (q[0]+s)*SS, (q[1]+s)*SS), fill=CORE)
        sc = 1.4 if pow_shot else 1.0
        head(layer, hd, sc, ring=boosted, angle=a)
    return layer.resize((w, h), Image.LANCZOS)


def put(bg, layer, at=(0,0)):
    bg = bg.convert("RGBA")
    bg.alpha_composite(layer, at)
    return bg.convert("RGB")


def zoom(im, k):
    return im.resize((im.width*k, im.height*k), Image.NEAREST)


def label(im, xy, text, font=FONT, fill="white", shadow=True):
    d = ImageDraw.Draw(im)
    if shadow:
        d.text((xy[0]+1, xy[1]+1), text, font=font, fill=(10,20,34))
    d.text(xy, text, font=font, fill=fill)


def main():
    W = 1440
    sheet = Image.new("RGB", (W, 1700), (16, 30, 44))
    label(sheet, (24, 14), "SKYLINE DUEL / SD-11 / CỔNG A", BOLD, (122, 235, 214), False)
    label(sheet, (24, 40), "Sấm Sét · đạn có sét giật bay sau", ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 30), (255,244,214), False)
    label(sheet, (24, 84), "Phương án A: tia gãy khúc vẽ bằng code, lõi trắng, thân xanh, viền xanh sẫm, nhánh nhỏ. Đổi hình mỗi 1/12 giây.", FONT, (190, 205, 215), False)

    # Row 1: now vs proposal (zoom 6x of a 120x80 patch)
    y = 124
    label(sheet, (24, y), "Hiện tại · vệt thẳng mảnh", BOLD, (255,244,214), False)
    label(sheet, (24+700, y), "Đề xuất · sét giật", BOLD, (255,244,214), False)
    for col, old in enumerate([True, False]):
        bg = sky(120, 80)
        shot = render_shot((120, 80), (96, 26), 38, 0, old=old)
        sheet.paste(zoom(put(bg, shot), 6), (24+col*700, y+30))
    # Row 2: four ticks
    y = 124+30+480+24
    label(sheet, (24, y), "Bốn nhịp giật liên tiếp (1/12 s mỗi nhịp): dáng đổi, đầu đạn đứng yên", BOLD, (255,244,214), False)
    for t in range(4):
        bg = sky(120, 80)
        shot = render_shot((120, 80), (96, 26), 38, t)
        sheet.paste(zoom(put(bg, shot), 3), (24+t*355, y+30))
    # Row 3: Pow 3 tia, x3, +ST
    y = y+30+240+24
    cases = [("Pow · ba tia, dày hơn, nhiều nhánh", dict(pow_shot=True, lanes=(-1,0,1))),
             ("×3 · ba viên thường", dict(lanes=(-1,0,1))),
             ("+ST · vòng vàng", dict(boosted=True)),
             ("Thường", dict())]
    for k,(t,kw) in enumerate(cases):
        label(sheet, (24+k*355, y), t, FONT, (255,244,214), False)
        bg = sky(160, 110)
        shot = render_shot((160, 110), (126, 56), 38, 1, **kw)
        sheet.paste(zoom(put(bg, shot), 2).resize((340, 233)), (24+k*355, y+26))
    # Row 4: real size. Draw on a clean sky crop, show at 2x (nearest) for 960x540 and for 640x360.
    y = y+26+233+28
    label(sheet, (24, y), "Đúng cỡ trận · 960×540 (trái) và 640×360 (phải), phóng 2× để xem", BOLD, (255,244,214), False)
    base = FRAME.crop((400, 200, 800, 340)).convert("RGBA")
    shot = render_shot((400, 140), (210, 60), 38, 2)
    base.alpha_composite(shot)
    full = base.convert("RGB")
    sheet.paste(zoom(full.crop((100, 0, 300, 100)), 2).resize((520, 260)), (24, y+28))
    # 640x360 is the whole frame scaled by 2/3: scale the crop the same way, then zoom 2x
    small = full.resize((round(400*2/3), round(140*2/3)), Image.LANCZOS)
    sheet.paste(zoom(small.crop((66, 0, 200, 66)), 4).resize((520, 256)), (24+560, y+28))
    sheet = sheet.crop((0, 0, W, y+28+270))
    sheet.save(HERE/"sam-set-dan-concept.png")
    print(sheet.size)


main()
