"""Export gunny-online-main GWC1 weapon packs into a reference folder (sheets + GIFs)."""
import io, struct, sys, shutil, json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

SRC = Path('/home/f1/Documents/dev/gunny-online-main/client/assets2')
OUT = Path(sys.argv[1])
SC = 2  # assets2 atlas = 2x logical region coords
BG = (52, 54, 64, 255)
FONT = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 13)
FONT_B = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 15)

NAMES = {0: 'Lựu đạn', 1: 'Pháo', 2: 'Tủ thuốc', 3: 'Lu gạch', 4: 'Tủ lạnh (TV)', 5: 'Phi tiêu',
         7: 'Giỏ đồ', 8: 'VIP Thương Cổ', 9: 'Sấm sét', 10: 'Búa phá đá', 11: 'Tên nỏ', 12: 'AK-48',
         13: 'Túi vũ khí', 14: 'Túc cầu', 15: 'Boomerang', 16: 'Kiếm Thánh', 17: 'Bazooka',
         18: 'Ná Thần', 19: 'Búa Minotaure'}
SLUG = {0: 'luu-dan', 1: 'phao', 2: 'tu-thuoc', 3: 'lu-gach', 4: 'tu-lanh', 5: 'phi-tieu', 7: 'gio-do',
        8: 'thuong-co', 9: 'sam-set', 10: 'bua-pha-da', 11: 'ten-no', 12: 'ak-48', 13: 'tui-vu-khi',
        14: 'tuc-cau', 15: 'boomerang', 16: 'kiem-thanh', 17: 'bazooka', 18: 'na-than', 19: 'bua-minotaure'}
SECTION = ['đạn thường', 'đạn Bpow', 'vệt bay thường', 'vệt bay Bpow', 'cầm tay thường', 'cầm tay Bpow',
           'nổ thường', 'nổ Bpow']


def load(path):
    d = path.read_bytes(); assert d[:5] == b'GWC1\x08'; o = 5; secs = []
    for _ in range(8):
        n = struct.unpack_from('>H', d, o)[0]; o += 2
        secs.append(struct.unpack_from('>%dH' % n, d, o)); o += 2 * n
    n = struct.unpack_from('>H', d, o)[0]; o += 2
    regs = [struct.unpack_from('>6h', d, o + 12 * i) for i in range(n)]; o += 12 * n
    return secs, regs, Image.open(io.BytesIO(d[o:])).convert('RGBA')


def frames(secs, regs, atlas, s):
    """Each frame -> (image, dx, dy) in atlas pixels, pivot-relative."""
    out = []
    for r in secs[s]:
        x, y, w, h, dx, dy = regs[r]
        if w <= 0 or h <= 0:
            out.append(None); continue
        out.append((atlas.crop((x * SC, y * SC, (x + w) * SC, (y + h) * SC)), dx * SC, dy * SC))
    return out


def extent(fr):
    m = 8
    for f in fr:
        if f:
            im, dx, dy = f
            m = max(m, abs(dx), abs(dy), abs(dx + im.width), abs(dy + im.height))
    return 2 * m + 6


def cell(f, side, zoom, bg=BG):
    c = Image.new('RGBA', (side * zoom, side * zoom), bg)
    if f:
        im, dx, dy = f
        if zoom != 1:
            im = im.resize((im.width * zoom, im.height * zoom), Image.NEAREST)
        c.alpha_composite(im, (side * zoom // 2 + dx * zoom, side * zoom // 2 + dy * zoom))
    return c


def sheet(groups, path, per_row=16):
    """groups: [(label, frames, zoom)] -> one labelled contact sheet."""
    blocks = []
    for label, fr, zoom in groups:
        if not fr: continue
        side = extent(fr); cs = side * zoom
        cols = min(per_row, len(fr)); rows = (len(fr) + cols - 1) // cols
        b = Image.new('RGBA', (cols * (cs + 2) + 2, rows * (cs + 2) + 22), (30, 31, 38, 255))
        ImageDraw.Draw(b).text((4, 3), f'{label} · {len(fr)} frame', font=FONT, fill=(255, 220, 90, 255))
        for i, f in enumerate(fr):
            b.alpha_composite(cell(f, side, zoom), (2 + (i % cols) * (cs + 2), 22 + (i // cols) * (cs + 2)))
        blocks.append(b)
    if not blocks: return False
    W = max(b.width for b in blocks); H = sum(b.height for b in blocks)
    out = Image.new('RGBA', (W, H), (30, 31, 38, 255)); y = 0
    for b in blocks: out.alpha_composite(b, (0, y)); y += b.height
    out.save(path); return True


def gif(fr, path, zoom, ms):
    fr = [f for f in fr if f] or []
    if not fr: return False
    side = extent(fr)
    ims = [cell(f, side, zoom).convert('RGB') for f in fr]
    ims[0].save(path, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=True)
    return True


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    report = {}
    overview = []
    for w in sorted(NAMES):
        secs, regs, atlas = load(SRC / f'weapon-combat-{w}.dat')
        d = OUT / f'{w:02d}-{SLUG[w]}'; d.mkdir(exist_ok=True)
        F = [frames(secs, regs, atlas, s) for s in range(8)]
        report[w] = {'sections': {SECTION[s]: len(secs[s]) for s in range(8)}, 'atlas_px': list(atlas.size),
                     'unique_regions': len(regs)}
        zb = 2  # bullets/trails/held are small: nearest x2 more
        sheet([(SECTION[0], F[0], zb), (SECTION[1], F[1], zb)], d / 'dan.png')
        sheet([(SECTION[2], F[2], zb), (SECTION[3], F[3], zb)], d / 'vet-bay.png')
        sheet([(SECTION[4], F[4], zb), (SECTION[5], F[5], zb)], d / 'cam-tay.png')
        sheet([(SECTION[6], F[6], 1), (SECTION[7], F[7], 1)], d / 'no.png', per_row=13)
        gif(F[0], d / 'dan-thuong.gif', 3, 70); gif(F[1], d / 'dan-bpow.gif', 3, 70)
        gif(F[6], d / 'no-thuong.gif', 2, 60); gif(F[7], d / 'no-bpow.gif', 2, 60)
        for name in ('weapon', 'carry', 'bullet', 'trail'):
            p = SRC / f'{name}{w}.png'
            if p.exists():
                im = Image.open(p).convert('RGBA'); bg = Image.new('RGBA', im.size, BG); bg.alpha_composite(im)
                bg.resize((im.width * 2, im.height * 2), Image.NEAREST).save(d / f'png-{name}.png')
        atlas_bg = Image.new('RGBA', atlas.size, BG); atlas_bg.alpha_composite(atlas); atlas_bg.save(d / 'atlas-goc.png')
        if w == 19:
            ls, lr, la = load(SRC / 'minotaure-launch.dat')
            LF = frames(ls, lr, la, 0)
            sheet([('chém lúc ra đòn Bpow (minotaure-launch)', LF, 1)], d / 'chem-ra-don-bpow.png', per_row=12)
            gif(LF, d / 'chem-ra-don-bpow.gif', 2, 70)
            report[w]['launch_frames'] = len(LF)
        # overview row: normal bullet, Bpow bullet, held, normal blast peak, Bpow blast peak
        def first(fr):
            return next((f for f in fr if f), None)
        def peak(fr):
            best = None; area = -1
            for f in fr:
                if f and f[0].getbbox():
                    a = sum(1 for p in f[0].getchannel('A').getdata() if p > 96)
                    if a > area: area, best = a, f
            return best
        overview.append((w, [(first(F[0]), 3), (first(F[1]), 3), (first(F[4]), 2), (peak(F[6]), 1), (peak(F[7]), 1)]))
    # overview sheet
    S = 150; head = 26; colw = [S] * 5; labels = ['Đạn thường', 'Đạn Bpow', 'Cầm tay', 'Nổ thường (đỉnh)', 'Nổ Bpow (đỉnh)']
    W = 170 + 5 * (S + 4); H = head + len(overview) * (S + 4)
    sh = Image.new('RGBA', (W, H), (30, 31, 38, 255)); dr = ImageDraw.Draw(sh)
    for i, l in enumerate(labels): dr.text((170 + i * (S + 4) + 4, 6), l, font=FONT, fill=(255, 220, 90, 255))
    for r, (w, items) in enumerate(overview):
        y = head + r * (S + 4)
        dr.text((8, y + S // 2 - 18), f'{w:02d}', font=FONT_B, fill=(160, 200, 255, 255))
        dr.text((8, y + S // 2), NAMES[w], font=FONT_B, fill=(240, 240, 240, 255))
        icon = SRC / f'weapon{w}.png'
        if icon.exists():
            ic = Image.open(icon).convert('RGBA'); sh.alpha_composite(ic, (110, y + S // 2 - 24))
        for i, (f, z) in enumerate(items):
            c = Image.new('RGBA', (S, S), BG)
            if f:
                im, dx, dy = f
                im = im.resize((im.width * z, im.height * z), Image.NEAREST)
                if max(im.size) > S - 4: im.thumbnail((S - 4, S - 4), Image.LANCZOS)
                c.alpha_composite(im, ((S - im.width) // 2, (S - im.height) // 2))
            sh.alpha_composite(c, (170 + i * (S + 4), y))
    sh.save(OUT / 'tong-quan.png')
    (OUT / 'goi-anh.json').write_text(json.dumps(report, ensure_ascii=False, indent=1))
    print('ok', len(overview))


main()
