"""Dựng tờ duyệt NV0 từ PNG nguồn và các mốc đọc thủ công, chạy bằng Python + Pillow."""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[4]
BODY = ROOT / 'art/equipment/body/chuan'
SCREEN = ROOT / 'screenshots/sd-02/phong-va-tran/02-tran-cau-vong-960.png'
P2_SCREEN = ROOT / 'screenshots/sd-12/cau-vong-duyet/02-cau-vong-mo-man-960.png'
HUD = ROOT / 'captures/2026-12-17/art-gunny-mobi/out/c0b/hud-dai-V25.png'
REF = ROOT / 'tham-chieu/sd-02/03-gunny-sanh-mobile.jpg'
F = '/usr/share/fonts/truetype/noto/NotoSans-{}.ttf'
BG, CARD, TEXT, SUB = '#102031', '#192e43', '#f2f7fb', '#adc6d8'
GOLD, CYAN = '#ffcf78', '#77e2db'
LANCZOS = Image.Resampling.LANCZOS


def open_rgba(path):
    return Image.open(path).convert('RGBA')


def write(canvas, xy, value, size=22, color=TEXT, bold=False):
    font = ImageFont.truetype(F.format('Bold' if bold else 'Regular'), size)
    ImageDraw.Draw(canvas).text(xy, value, font=font, fill=color)


def panel(canvas, box):
    ImageDraw.Draw(canvas).rounded_rectangle(box, 16, fill=CARD)


def put(canvas, art, box, trim=False):
    if trim:
        art = art.crop(visible_bounds(art))
    x, y, w, h = box
    art = ImageOps.contain(art, (w, h), LANCZOS)
    canvas.alpha_composite(art, (x + (w - art.width)//2, y + (h - art.height)//2))


def save(canvas, name):
    canvas.save(OUT / (name + '.png'), optimize=True)


def new(size):
    return Image.new('RGBA', size, BG)


def visible_bounds(art):
    return art.getchannel('A').point(lambda a: 255 if a >= 32 else 0).getbbox()


def prepare_sources(marks):
    for name, recipe in marks['sources'].items():
        art = open_rgba(OUT / 'nguon' / (recipe['name'] + '.png'))
        width, height = recipe['canvas']
        art.thumbnail((width, height), LANCZOS)
        can = Image.new('RGBA', (width, height))
        offset = ((width-art.width)//2, (height-art.height)//2)
        can.alpha_composite(art, offset)
        save(can, name)
        if name == 'chinh-dien-nam':
            marks['front'] = {label: (x+offset[0], y+offset[1])
                              for label, (x,y) in marks['front_native'].items()}


def pose(name, src):
    return open_rgba(OUT / f'dang-tran-{name}.png').crop(src['crop'])


def round_avatar(art, size):
    native = 220
    frame = open_rgba(HUD).crop((0, 82, native, 302))
    # Vùng tim avatar của dải V2.5 và miếng huy hiệu ở góc dưới trái.
    center = (110, 110)
    clipped = Image.new('RGBA', (native, native))
    put(clipped, art, (13, 13, 194, 190), trim=True)
    mask = Image.new('L', frame.size)
    d = ImageDraw.Draw(mask)
    d.ellipse((center[0]-94, center[1]-94, center[0]+94, center[1]+94), fill=255)
    d.polygon([(0,156),(24,148),(36,151),(68,160),(68,193),(54,207),(36,220),(0,220)], fill=0)
    alpha = Image.new('L', frame.size)
    alpha.paste(clipped.getchannel('A'), mask=mask)
    clipped.putalpha(alpha)
    frame.alpha_composite(clipped)
    return frame.resize((size, size), LANCZOS)


def avatars(portraits):
    can = new((1160, 415))
    write(can, (33, 22), 'Chân dung trong khung avatar V2.5', 32, bold=True)
    for i, (key, art) in enumerate(portraits.items()):
        x = 33 + 277*i
        panel(can, (x, 92, x+259, 378))
        write(can, (x+18, 105), key, 22, GOLD, True)
        can.alpha_composite(round_avatar(art, 152), (x+14, 153))
        can.alpha_composite(round_avatar(art, 76), (x+172, 191))
        write(can, (x+47, 322), '152 px', 17, SUB)
        write(can, (x+175, 322), '76 px', 17, SUB)
    save(can, 'khung-avatar')


def bare_reference():
    screen = open_rgba(SCREEN)
    # Đọc cột nền sạch hai bên P1. Nội suy theo tiếp tuyến của viền đất tại chỗ.
    left, right = 198, 247
    clip = (199, 266, 245, 319)
    mask = Image.new('L', screen.size)
    ImageDraw.Draw(mask).polygon([(199,317),(199,299),(205,291),(205,279),(210,270),
                                 (219,266),(231,267),(238,274),(240,284),(244,291),
                                 (242,298),(244,305),(242,311),(218,319)], fill=255)
    for x in range(clip[0], clip[2]):
        ratio = (x - left) / (right - left)
        y_edge = 319 - (x - left) * (11 / 49)
        for y in range(clip[1], clip[3]):
            if not mask.getpixel((x,y)):
                continue
            offset = y - y_edge
            ly, ry = (y,y) if offset < -4 else (round(319+offset),round(308+offset))
            lpx = screen.getpixel((left,ly))
            rpx = screen.getpixel((right,ry))
            screen.putpixel((x, y), tuple(round(l*(1-ratio) + r*ratio) for l, r in zip(lpx, rpx)))
    return screen


def old_p2():
    b = (788, 261, 847, 304)
    art = open_rgba(P2_SCREEN).crop(b)
    mask = Image.new('L', (art.width*4, art.height*4))
    points = [(790,272),(795,267),(800,263),(809,262),(814,265),(818,270),
              (818,278),(814,285),(817,287),(825,290),(828,280),(830,277),
              (831,280),(829,286),(835,290),(835,294),(841,293),(846,295),
              (846,303),(789,303),(788,300),(792,297),(797,294),(801,287),
              (798,285),(793,282),(793,277)]
    ImageDraw.Draw(mask).polygon([((x-b[0])*4,(y-b[1])*4) for x,y in points], fill=255)
    art.putalpha(mask.resize(art.size, LANCZOS))
    return art


def battle_shot(src, character, old=False):
    screen = open_rgba(SCREEN) if old else src.copy()
    # The prescribed screenshot contains P1 only. Transplant the legacy P2 from a second Rainbow screenshot.
    screen.alpha_composite(old_p2(), (733, 217))
    if not old:
        art = character.crop(visible_bounds(character))
        height = 50
        art = art.resize((round(art.width*height/art.height),height), LANCZOS)
        screen.alpha_composite(art, (round(222-art.width/2), 266))
    return screen


def alpha_at(art, opacity):
    copy = art.copy()
    copy.putalpha(copy.getchannel('A').point(lambda a: round(a*opacity)))
    return copy


def transform_head(full, spec, center_eye=False):
    marks = spec['points']
    top, chin = marks['sọ'], marks['cằm']
    head_h = chin[1] - top[1]
    scale = 732 / head_h
    pivot = marks['mắt' if center_eye else 'sọ']
    target = (922, 790) if center_eye else (744, 366)
    shift = [round(b - a*scale) for a,b in zip(pivot,target)]
    raw = full.crop(spec['crop'])
    img = Image.new('RGBA', (1479,1464))
    x, y = spec['crop'][:2]
    img.alpha_composite(raw.resize((round(raw.width*scale), round(raw.height*scale)), LANCZOS),
                        (round(x*scale+shift[0]),round(y*scale+shift[1])))
    dots = {k: tuple(round(v*scale+d) for v,d in zip(p,shift)) for k,p in marks.items()}
    return img, dots, head_h


def draw_mark(draw, pt, color):
    x, y = pt
    draw.line((x-12,y,x+12,y), fill=color, width=3)
    draw.line((x,y-12,x,y+12), fill=color, width=3)
    draw.ellipse((x-5,y-5,x+5,y+5), outline=color, width=1)


def overlay(front, front_spec, side, side_spec):
    can = new((1610, 1235))
    write(can, (39, 26), 'Chồng ma-nơ-canh · Phi công nam A', 38, bold=True)
    write(can, (40, 83), 'Ma-nơ-canh ở dưới, concept ở alpha 50%.  Xanh · chuẩn     Vàng · concept', 23, SUB)
    mf = Image.new('RGBA', (1705,2150))
    body = open_rgba(BODY/'body_front.png')
    mf.alpha_composite(body.resize((body.width*2,body.height*2),LANCZOS),(544,1092))
    mf.alpha_composite(open_rgba(BODY/'fit/body_front.png'))
    mf.alpha_composite(open_rgba(BODY/'fit/head_front.png'))
    sf, sdots, _ = transform_head(side, side_spec)
    stdfront = {'sọ':(852,406),'cằm':(852,1222),'mắt':(852,895),'cổ':(852,1222),
                'đế trái':(696,1787),'đế phải':(1008,1787)}
    stdside = {'sọ':(744,366),'cằm':(788,1098),'mắt':(922,790),'cổ':(700,1060)}
    reports = {}
    for x, title, back, fore, refpts, dots in [
        (38, 'Chính diện · khung 1705 × 2150', mf, front, stdfront, front_spec),
        (820, 'Dáng quỳ · đầu quy về H = 732 px', open_rgba(BODY/'fit/head_side.png'), sf, stdside, sdots),
    ]:
        panel(can,(x,137,x+750,1193))
        write(can,(x+22,157),title,24,GOLD,True)
        art = Image.new('RGBA', back.size, '#294259')
        art.alpha_composite(back)
        art.alpha_composite(alpha_at(fore,.5))
        d = ImageDraw.Draw(art)
        deltas = {}
        for label, (sx,sy) in refpts.items():
            px,py = dots[label]
            d.line((sx,sy,px,py),fill=TEXT,width=4)
            draw_mark(d, (sx,sy), CYAN)
            draw_mark(d, (px,py), GOLD)
            write(art,(sx+16,sy-25),label,30,CYAN,True)
            deltas[label] = (px-sx, py-sy)
        put(can,art,(x+20,203,710,765))
        names = list(deltas)
        for i,k in enumerate(names):
            dx,dy = deltas[k]
            write(can,(x+22+(i//3)*355,976+(i%3)*37),f'{k}  {dx:+d}, {dy:+d} px',21)
        reports['front' if x==38 else 'side'] = deltas
    write(can,(62,1115),'Cổ đọc tại giữa đường cổ áo. Đỉnh sọ ước lượng dưới mũ.',19,SUB)
    write(can,(842,1115),'Neo sọ khi so, nên Δy sọ / cằm bằng 0.',19,SUB)
    save(can,'chong-ma-no-canh')
    return reports


def glasses(layer, fulls, specs):
    can = new((1290, 875))
    write(can,(35,22),'Thử kính model B · tâm mắt (922, 790)',34,bold=True)
    write(can,(37,76),'Cùng H = 732 px. Kính dùng đúng origin và scale trong layers.json.',20,SUB)
    box = (460,540,1170,1040)
    colors = {'A':CYAN,'B':GOLD}
    for i,label in enumerate(('Không kính','Kính tròn','Kính lam')):
        write(can,(119+397*i,128),label,23,GOLD,True)
    for row, level in enumerate(('A','B')):
        art, _, _ = transform_head(fulls[level],specs[level],center_eye=True)
        write(can,(35,245+350*row),level,30,colors[level],True)
        for col, key in enumerate((None,'glasses_round','glasses_lam')):
            x,y=82+397*col,171+350*row
            panel(can,(x,y,x+375,y+320))
            view=art.copy()
            if key:
                props=layer[key]['side']
                glasses_art=open_rgba(BODY/props['texture'])
                view.alpha_composite(glasses_art.resize(tuple(props['size']),LANCZOS),tuple(props['origin']))
            else:
                d=ImageDraw.Draw(view)
                draw_mark(d,(922,790),colors[level])
            put(can,view.crop(box),(x+3,y+3,369,314))
    save(can,'thu-kinh')


def overview(portraits, fronts, old_front, idles, shots):
    can = new((1920,1080))
    write(can,(45,28),'NV0  ·  Phi công Skyline',46,bold=True)
    write(can,(47,93),'Chibi v2    /    SD-11 · MB-22    /    Cổng A',23,SUB)
    style = open_rgba(REF)
    put(can,style,(1600,18,270,129))
    write(can,(1606,150),'tham chiếu phong cách',17,SUB)
    cols=[(187,418,'Chân dung'),(622,370,'Chính diện'),(1009,359,'Dáng quỳ'),(1385,485,'Trận · crop 640 × 360')]
    for x,_,label in cols:
        write(can,(x+15,179),label,26,bold=True)
    for j, level in enumerate(('Hiện tại','A','B')):
        y=228+268*j
        write(can,(45,y+20),level,24,GOLD,True)
        if j:
            write(can,(46,y+58),'Vừa' if j==1 else 'To',19,SUB)
        for x,w,_ in cols:
            panel(can,(x,y,x+w,y+249))
        if j==0:
            for i,key in enumerate(('nam','nu')):
                put(can,portraits['old '+key],(194+199*i,y+13,194,224),trim=True)
            put(can,old_front,(650,y+13,320,223),trim=True)
            put(can,idles['old'],(1043,y+12,295,222),trim=True)
        else:
            for i,key in enumerate(('nam','nu')):
                put(can,portraits[f'{level} · {key}'],(196+202*i,y+10,194,227),trim=True)
            if level=='A':
                for i,art in enumerate(fronts.values()):
                    put(can,art,(626+180*i,y+9,174,228),trim=True)
            else:
                write(can,(650,y+99),'Chính diện dựng theo mức A.',21,SUB)
            put(can,idles[level],(1025,y+11,164 if level=='A' else 322,225),trim=True)
            if level=='A':
                put(can,idles['nu'],(1190,y+11,163,225),trim=True)
        shot = shots[level].resize((640,360),LANCZOS)
        strip=shot.crop((111,125,541,225))
        put(can,strip,(1396,y+33,462,106))
        can.alpha_composite(shot.crop((112,166,184,220)).resize((144,108),Image.Resampling.NEAREST),(1549,y+137))
        write(can,(1411,y+170),'P1 · phóng 2×',16,SUB)
    write(can,(45,1045),'Mỗi hàng dùng cùng chiều cao P1 trên ảnh trận. Các ảnh ghép là minh họa cỡ hiển thị.',17,SUB)
    save(can,'to-so-sanh-nv0')


def main():
    marks=json.loads((OUT/'moc.json').read_text())
    prepare_sources(marks)
    male_a=open_rgba(OUT/'dang-tran-nam.png')
    male_b=open_rgba(OUT/'dang-tran-nam-B.png')
    female=open_rgba(OUT/'dang-tran-nu.png')
    specs={k:marks['side_'+k] for k in ('A','B')}
    fronts={k:open_rgba(OUT/f'chinh-dien-{k}.png') for k in ('nam','nu')}
    keys=[(level,key) for level in ('A','B') for key in ('nam','nu')]
    portraits={f'{level} · {key}':open_rgba(OUT/f'chan-dung-{key}-{level}.png') for level,key in keys}
    avatars(portraits)
    layer=json.loads((BODY/'layers.json').read_text())['glasses']
    glasses(layer,{'A':male_a,'B':male_b},specs)
    deltas=overlay(fronts['nam'],marks['front'],male_a,specs['A'])
    (OUT/'do-lech.json').write_text(json.dumps(deltas,ensure_ascii=False,indent=2)+'\n')
    original=open_rgba(ROOT/'art/equipment/outfit_male_pilot_battle.png')
    old_head=original.crop((52,20,346,514))
    female_head=open_rgba(BODY/'head_female_side.png')
    female_head.alpha_composite(open_rgba(BODY/'hair_female_default_side.png'))
    portraits.update({'old nam':old_head,'old nu':female_head})
    mf=Image.new('RGBA',(1705,2150))
    body=open_rgba(BODY/'body_front.png')
    mf.alpha_composite(body.resize((body.width*2,body.height*2),LANCZOS),(544,1092))
    for part in ('head','hair','hat'):
        mf.alpha_composite(open_rgba(BODY/f'fit/{part}_front.png'))
    idles={'old':original.crop((0,0,358,724)),
           'A':pose('nam',specs['A']),'B':pose('nam-B',specs['B']),
           'nu':female.crop(marks['female_crop'])}
    src=bare_reference()
    shots={k:battle_shot(src,idles['old' if k=='Hiện tại' else k],old=k=='Hiện tại')
           for k in ('Hiện tại','A','B')}
    save(shots['A'],'ghep-tran-960')
    save(shots['A'].resize((640,360),LANCZOS),'ghep-tran-640')
    overview(portraits,fronts,mf,idles,shots)


if __name__=='__main__':
    main()
