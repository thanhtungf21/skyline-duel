"""Dựng và kiểm tờ C0a vòng 2 từ PNG vòng 1 bằng Pillow."""
from functools import lru_cache
from math import dist
from pathlib import Path
from statistics import median
from PIL import Image, ImageDraw, ImageFont, ImageChops, ImageFilter

HERE = Path(__file__).resolve().parent
ART = HERE / 'nguon'
OUT = HERE
R1 = HERE.parent / 'c0a'
REF = HERE.parents[3] / '2026-12-17' / 'chibi-v2'
V3 = REF / 'out' / 'nv0e-v3'
PAPER = '#f7faf9'
CANVAS = (1200, 1800)
LANCZOS = Image.Resampling.LANCZOS
NEAREST = Image.Resampling.NEAREST
GENDERS = ('nam', 'nu')
DATA = {
    'nam': {
        'x': 415, 'xscale': .97,
        # Tọa độ y trong bản vẽ, rồi y trên canvas V3.
        'vertical': [(0, 120), (65, 189), (80, 200), (369, 472), (414, 497), (422, 506),
                     (455, 553), (497, 623), (621, 702), (646, 751),
                     (706, 810), (907, 982), (950, 1020), (1101, 1110),
                     (1223, 1223), (1337, 1286), (1573, 1442), (1708, 1560),
                     (1748, 1600), (1774, 1626)],
        'front': (200, 471.5, 552.5, 702, 810, 1020, 1286, 1560),
        'side': (200, 472, 553, 702, 810, 1020, 1286, 1560),
        'front_samples': [(600,590), (676,392), (530,805), (526,1125)],
        'raw_samples': [(560,557), (446,206), (474,717), (470,1120)],
        'eye': (489, 405, 592, 503),
    },
    'nu': {
        'x': 445, 'xscale': 1.02,
        'vertical': [(0, 187), (8, 196), (15, 200), (263, 449), (310, 483), (324, 499),
                     (355, 549), (404, 615), (516, 701), (557, 751),
                     (619, 806), (852, 1021), (995, 1124), (1117, 1229),
                     (1238, 1294), (1490, 1440), (1604, 1560), (1642, 1598)],
        'front': (200, 449, 548.75, 701, 806, 1021, 1294, 1560),
        'side': (200, 449, 549, 701, 806, 1021, 1294, 1560),
        'front_samples': [(602,590), (735,323), (539,823), (552,1090)],
        'raw_samples': [(569,456), (475,230), (529,638), (531,961)],
        'eye': (512, 298, 624, 410),
    },
}


def rgba(path):
    return Image.open(path).convert('RGBA')


def sample(im, point, radius=6):
    x, y = point
    pixels = list(im.crop((x-radius, y-radius, x+radius+1, y+radius+1)).getdata())
    pixels = [p for p in pixels if p[3] >= 128]
    return tuple(round(median(p[channel] for p in pixels)) for channel in range(3))



def lab(color):
    def linear(value):
        v=value/255
        return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4

    r,g,b=map(linear,color)
    x=(.4124564*r+.3575761*g+.1804375*b)/.95047
    y=.2126729*r+.7151522*g+.0721750*b
    z=(.0193339*r+.1191920*g+.9503041*b)/1.08883

    def f(v):
        d=6/29
        return v**(1/3) if v>d**3 else v/(3*d*d)+4/29

    return 116*f(y)-16,500*(f(x)-f(y)),200*(f(y)-f(z))


def interpolate(v, nodes):
    for (a0,b0),(a1,b1) in zip(nodes,nodes[1:]):
        if v <= a1:
            return b0 + (v-a0)*(b1-b0)/(a1-a0)
    return nodes[-1][1] + v-nodes[-1][0]


def png(im,name):
    im.save(OUT / name, optimize=True)


def opaque_bbox(im):
    return im.getchannel('A').point(lambda a: 255 if a>=128 else 0).getbbox()


@lru_cache(None)
def font(size, bold=False, mono=False):
    face = 'DejaVuSansMono' if mono else 'DejaVuSans'
    suffix = '-Bold' if bold else ''
    return ImageFont.truetype(f'/usr/share/fonts/truetype/dejavu/{face}{suffix}.ttf',size)


INK = '#182e39'
MUTED = '#485e67'
TEAL = '#176469'
GUIDE = ('#467a86','#98604b','#397883','#98604b','#577573','#577573','#577573','#98604b')


def title(draw, name, sub):
    draw.text((66,56),'SKYLINE DUEL     /     SD-11 · MB-23     /     C0a · VÒNG 2',font=font(23,True),fill=TEAL)
    draw.text((63,96),name,font=font(62,True),fill=INK)
    draw.text((67,181),sub,font=font(24),fill=MUTED)
    draw.line((66,232,1134,232),fill='#8ba9ad',width=2)


def dashed(draw,x0,x1,y,fill):
    for x in range(x0,x1,15):
        draw.line((x,y,min(x+8,x1),y),fill=fill,width=2)


def eye_height(im,g):
    # Mốc lòng trắng là biên theo vùng mắt trên crop. Tròng sáng được
    # loại theo độ bão hòa và đốm sáng nối rời khỏi vùng lòng trắng.
    x0,y0,x1,y1=DATA[g]['eye']
    patch=im.crop((x0,y0,x1,y1))
    px=patch.load()
    points={(x,y) for x in range(patch.width) for y in range(patch.height)
            if (lambda p: p[3]>128 and min(p[:3])>207 and max(p[:3])-min(p[:3])<37)(px[x,y])}
    components=[]
    while points:
        stack=[points.pop()]
        group=set(stack)
        while stack:
            x,y=stack.pop()
            nearby = {(x-1,y),(x+1,y),(x,y-1),(x,y+1)} & points
            stack.extend(nearby)
            group.update(nearby)
            points.difference_update(nearby)
        components.append(group)
    white=max(components,key=len)
    lo=min(y for _,y in white)+y0
    hi=max(y for _,y in white)+y0
    return lo,hi


def report_alpha(im):
    bins=im.getchannel('A').histogram()
    solid=sum(bins[128:])
    dark=sum(1 for r,g,b,a in im.getdata() if a>=128 and max(r,g,b)<25.5)
    return f'{dark}/{solid} ({100*dark/solid:.3f}%)'


def head_sheet(g, variants):
    # Dùng cùng cửa sổ crop và phép đặt cho cả ba trạng thái.
    sheet=Image.new('RGBA',CANVAS,PAPER)
    draw=ImageDraw.Draw(sheet)
    title(draw,f'Đầu ngang · {g}', 'Cùng khung và mốc. Mỗi ô hiển thị ở 80% canvas nguồn.')
    region=(305,161,905,1120)
    scale=.8
    width,height=round((region[2]-region[0])*scale),round((region[3]-region[1])*scale)
    panels=((66,273,'Có tóc · mở mắt'),(624,273,'Trọc · mở mắt'),(345,1034,'Có tóc · chớp mắt'))
    for (x,y,label), art in zip(panels,variants):
        draw.text((x,y),label,font=font(30,True),fill=INK)
        oy=y+47
        draw.line((x,oy,x+480,oy), fill='#96b1b3',width=2)
        # Dòng đáy tờ nữ có đủ chỗ cho đuôi tóc. Phần alpha dưới hình
        # được cắt bởi canvas, không ảnh hưởng nhân vật.
        sheet.alpha_composite(art.crop(region).resize((width,height),LANCZOS),(x,oy))
        for ymark,color in ((200,GUIDE[0]),(DATA[g]['side'][2],GUIDE[2]),(DATA[g]['side'][3],GUIDE[3])):
            row=oy+round((ymark-region[1])*scale)
            dashed(draw,x,x+32,row,color)
            dashed(draw,x+width-32,x+width,row,color)
    return sheet


def comparison(fronts,full):
    im=Image.new('RGBA',CANVAS,PAPER)
    d=ImageDraw.Draw(im)
    title(d,'Chính diện và bản ngang','NV0e V3  /  C0a. Mốc y tính từ mép trên của canvas nguồn.')
    keys=('Đỉnh sọ','Mép trên mày','Tâm tròng','Cằm','Tâm vai · mốc dựng',
          'Thắt lưng · mốc dựng','Tâm gối · mốc dựng','Đáy đế')
    # Crop chung, hai nhân vật tựa trên cùng các đường mốc y.
    region=(288,144,912,1587)
    scale=.465
    view=(round((region[2]-region[0])*scale),round((region[3]-region[1])*scale))
    for i,g in enumerate(GENDERS):
        top=275+i*748
        d.text((207,top),('Nam' if g=='nam' else 'Nữ') + ' · Chính diện V3',font=font(25,True),fill=INK,anchor='mt')
        d.text((553,top),('Nam' if g=='nam' else 'Nữ') + ' · Ngang C0a',font=font(25,True),fill=INK,anchor='mt')
        d.text((1134,top),'V3 → C0a  /  Δy',font=font(21,True),fill=INK,anchor='rt')
        d.line((948,top+35,948,top+view[1]+24),fill='#b2c3c5',width=1)
        y=top+33
        for x,art in ((62,fronts[g]),(407,full[g])):
            im.alpha_composite(art.crop(region).resize(view,LANCZOS),(x,y))
        for name,a,b,color in zip(keys,DATA[g]['front'],DATA[g]['side'],GUIDE):
            row=y+round((a-region[1])*scale)
            target=y+round((b-region[1])*scale)
            for left,right,line in ((57,109,row),(334,388,row),(399,443,target),(671,733,target)):
                dashed(d,left,right,line,color)
            d.line((725,target,749,target),fill=color,width=2)
            d.text((755,target),name,anchor='lm',font=font(17),fill=color)
            delta=f'{b-a:+g}' if b!=a else '0'
            values = f'{a:g} → {b:g}'
            if 'mốc dựng' not in name:
                values += f'  /  {delta}'
            d.text((1135,target),values.replace('.', ','),anchor='rm',font=font(17,mono=True),fill=INK)
        if i==0:
            d.line((66,1002,1134,1002),fill='#b2c3c5',width=1)
    d.text((66,1760),'Ba mốc dựng lấy từ khung. Δy dương nghĩa là thấp hơn.',font=font(20),fill=MUTED)
    return im


def small_sheet(full):
    im=Image.new('RGBA',CANVAS,PAPER)
    d=ImageDraw.Draw(im)
    title(d,'Kiểm cỡ chơi','Nearest theo H sọ–cằm. Rig Model B cắt nguyên pixel từ Tàu Mây.')
    rects={960:((245,292,303,344),(390,292,448,344)),
           640:((163,194,204,230),(260,194,301,230))}
    for index,(size,h) in enumerate(((960,33),(640,22))):
        top=(280,994)[index]
        d.text((65,top),f'{size} × {540 if size==960 else 360}',font=font(40,True),fill=INK)
        d.text((1134,top+12),f'H = {h} px',anchor='rt',font=font(27,True),fill=TEAL)
        scene=rgba(REF/'nv2'/'dummy'/f'tau-hien-tai-{size}.png')
        for col,g in enumerate(GENDERS):
            x=66+col*537
            label='Nam' if g=='nam' else 'Nữ'
            d.text((x,top+73),label,font=font(27,True),fill=INK)
            scale=h/(DATA[g]['side'][3]-200)
            char=full[g].resize(tuple(round(v*scale) for v in CANVAS),NEAREST)
            char=char.crop(opaque_bbox(char))
            crop=scene.crop(rects[size][col])
            y=top+121
            d.rounded_rectangle((x,y,x+500,y+131),radius=16,fill='#eaf0ee',outline='#b6c8c9',width=2)
            im.alpha_composite(char,(x+124-char.width//2,y+110-char.height))
            im.alpha_composite(crop,(x+375-crop.width//2,y+110-crop.height))
            d.text((x+20,y+15),'1×',font=font(21,True),fill=TEAL)
            y+=147
            d.rounded_rectangle((x,y,x+500,y+418),radius=16,fill='#eaf0ee',outline='#b6c8c9',width=2)
            d.text((x+20,y+15),'4×',font=font(21,True),fill=TEAL)
            for offset, art in ((124,char),(375,crop)):
                scaled=art.resize((art.width*4,art.height*4),NEAREST)
                im.alpha_composite(scaled,(x+offset-scaled.width//2,y+375-scaled.height))
            d.text((x+124,y+391),'C0a · đứng ngang',font=font(22),fill=INK,anchor='mt')
            d.text((x+375,y+391),'Model B · nằm chờ',font=font(22),fill=INK,anchor='mt')
    d.text((66,1733),'C0a giữ tỷ lệ avatar. Model B giữ tư thế và hướng gốc của ảnh sân.',font=font(23),fill=MUTED)
    return im


def trace(start, segments):
    """Lấy mẫu đường Bézier. Đoạn thẳng chỉ cần tọa độ điểm cuối."""
    points = [start]
    for segment in segments:
        if len(segment) == 2:
            points.append(segment)
            continue
        x, y = points[-1]
        a, b, end = segment
        for index in range(1, 51):
            t = index / 50
            u = 1 - t
            points.append((
                u**3*x + 3*u*u*t*a[0] + 3*u*t*t*b[0] + t**3*end[0],
                u**3*y + 3*u*u*t*a[1] + 3*u*t*t*b[1] + t**3*end[1],
            ))
    return points


class Drawing:
    scale = 4

    def __init__(self, box, mode='RGBA'):
        self.box = box
        self.size = box[2] - box[0], box[3] - box[1]
        self.image = Image.new(mode, tuple(value*self.scale for value in self.size))
        self.draw = ImageDraw.Draw(self.image)

    def coords(self, points):
        x0, y0 = self.box[:2]
        return [(round((x-x0)*self.scale), round((y-y0)*self.scale)) for x,y in points]

    def fill(self, points, color):
        self.draw.polygon(self.coords(points), fill=color)

    def stroke(self, points, color, width):
        self.draw.line(self.coords(points), fill=color, width=round(width*self.scale), joint='curve')

    def render(self):
        return self.image.resize(self.size,LANCZOS)


# Cạnh giữ lại đi theo phần da đã lộ, kể cả vành tai; phần còn lại là tóc.
FACE_EDGE = {
    'nam': trace((790,437), [
        ((758,456),(718,466),(690,471)), ((666,475),(639,481),(637,496)),
        ((626,525),(627,565),(658,595)), ((648,602),(637,600),(635,600)),
        ((635,619),(636,632),(654,645)), ((624,648),(600,637),(591,628)),
        ((583,610),(588,579),(586,548)), ((582,537),(571,526),(563,520)),
        ((548,513),(536,517),(525,529)), ((503,548),(501,595),(506,623)),
        ((511,641),(536,656),(578,655)), ((572,663),(580,676),(592,685)),
        ((615,695),(643,702),(656,708)), (870,729), (861,552),
        (792,540), ((787,509),(779,471),(789,437)),
    ]),
    'nu': trace((781,401), [
        ((768,422),(752,433),(742,440)), ((713,463),(681,470),(661,485)),
        ((651,494),(639,497),(635,511)), ((624,548),(630,606),(657,625)),
        ((620,637),(597,620),(586,609)), ((588,593),(584,583),(579,568)),
        ((568,557),(553,560),(542,572)), ((527,587),(524,610),(530,628)),
        ((538,652),(570,663),(611,654)), ((605,665),(612,675),(617,680)),
        ((637,692),(667,697),(682,705)), (856,728), (857,503),
        (805,480), ((803,454),(792,420),(781,401)),
    ]),
}

# Viền sọ quay phải. Nét ngoài dừng bên dưới phần mặt giữ lại.
CAP_EDGE = {
    'nam': trace((500,633), [
        ((445,602),(399,525),(395,444)), ((392,357),(423,290),(482,247)),
        ((518,220),(559,204),(609,204)), ((667,204),(719,229),(757,275)),
        ((789,316),(798,364),(795,421)), ((794,459),(795,497),(790,536)),
    ]),
    'nu': trace((527,641), [
        ((465,620),(411,549),(397,480)), ((377,395),(404,313),(465,256)),
        ((502,222),(557,204),(608,204)), ((670,204),(727,229),(766,282)),
        ((800,329),(806,378),(803,416)), ((803,439),(803,461),(802,482)),
    ]),
}


def bald_head(head, g, skin):
    box = (315,185,900,750)
    art = Drawing(box)
    edge = CAP_EDGE[g]
    nape = trace(edge[0], [
        ((527,652),(552,665),(578,666)), ((590,667),(602,669),(616,677)),
    ])
    cap = edge + [(808,626),(785,676),(745,692),(642,692)] + list(reversed(nape))
    art.fill(cap,skin)
    # Tông tối ôm sau tai, sáng ở phía trên trái, đồng màu với mặt đã lộ.
    shadow = trace(edge[0], [
        ((474,589),(439,541),(430,484)), ((413,400),(428,322),(468,267)),
        ((444,285),(423,319),(408,352)), ((387,414),(389,475),(415,538)),
        ((436,589),(464,619),edge[0]),
    ])
    art.fill(shadow,'#eda688')
    light = trace((459,339), [
        ((485,277),(540,229),(607,224)), ((646,221),(679,231),(699,242)),
        ((636,224),(578,246),(536,274)), ((507,292),(482,316),(459,339)),
    ])
    art.fill(light,'#ffd2b1')
    art.stroke(edge,'#583322',8)
    art.stroke(nape,'#583322',8)
    patch = art.render()
    # Giữ nguyên bề mặt da lộ tiếp giáp tóc và những nét nằm trong mặt.
    protected = Drawing(box,'L')
    protected.fill(FACE_EDGE[g],255)
    facial = protected.render()
    ear = Drawing(box,'L')
    if g == 'nam':
        ear_edge = trace((560,517), [
            ((542,510),(522,525),(512,547)), ((490,588),(494,622),(510,638)),
            ((530,660),(562,665),(589,656)), (599,640), (578,619),(570,545),
        ])
    else:
        ear_edge = trace((572,562), [
            ((555,555),(534,571),(529,593)), ((522,616),(525,632),(539,647)),
            ((553,662),(591,669),(614,655)), (620,640), (592,619),(578,598),
        ])
    ear.fill(ear_edge,255)
    ear_px = ear.render().load()
    details = Drawing(box,'L')
    if g == 'nam':
        details.fill(trace((682,484), [
            ((692,474),(720,467),(732,465)), ((745,464),(766,474),(775,480)),
            (778,486),(683,490),
        ]),255)
        details.fill([(685,493),(708,483),(754,485),(771,493),(777,506),
                      (777,545),(755,642),(683,642),(681,541)],255)
    else:
        details.fill(trace((730,456), [
            ((743,449),(756,445),(767,444)), ((781,446),(787,452),(788,458)),
            (789,465),(730,461),
        ]),255)
        details.fill(trace((683,481), [
            ((697,483),(706,479),(719,474)), ((742,466),(766,467),(777,477)),
            (790,489),(792,548),(770,630),(691,620),(663,541),
            (663,509),(675,508),(675,494),
        ]),255)
    detail_px = details.render().load()
    old = head.crop(box)
    new_px = patch.load()
    face_px = facial.load()
    hair_mask = Image.new('L',head.size)
    hp = hair_mask.load()
    skin_edge = Image.new('L',patch.size)
    sp = skin_edge.load()
    old_bounds = head.getchannel('A').getbbox()
    for y in range(box[1],old_bounds[3]):
        for x in range(box[0],box[2]):
            base = head.getpixel((x,y))
            if not base[3]:
                continue
            lx, ly = x-box[0], y-box[1]
            if ly >= patch.height:
                hp[x,y] = 255
                continue
            keep = face_px[lx,ly] >= 128
            near_fringe = (452 <= y <= 649 and 578 <= x < 682) if g == 'nam' else (
                458 <= y <= 632 and 586 <= x < 678)
            above_brow = (437 <= y <= 478 and x >= 675) if g == 'nam' else (
                400 <= y <= 478 and x >= 670)
            front_tuft = (x >= 771 and y < 536) if g == 'nam' else (x >= 786 and y < 478)
            skin_pixel = base[0] >= 199 and base[1] >= 132
            if near_fringe or above_brow or front_tuft:
                keep = keep and skin_pixel
            keep = keep or ear_px[lx,ly] >= 128 or detail_px[lx,ly] >= 128
            if keep and skin_pixel:
                sp[lx,ly] = 255
            if not keep:
                hp[x,y] = 255

    # Nối sắc da ở chân mái từ màu những pixel mặt được giữ ngay bên cạnh.
    # Chỉ bù sắc ở phía tóc cũ, không pha vào pixel mặt, mắt hay tai.
    blur = skin_edge.filter(ImageFilter.GaussianBlur(9))
    channels = [
        ImageChops.multiply(channel,skin_edge).filter(ImageFilter.GaussianBlur(9)).load()
        for channel in list(old.split()[:3])
    ]
    nearby = blur.load()
    output = head.copy()
    op = output.load()
    for y in range(box[1],old_bounds[3]):
        for x in range(box[0],box[2]):
            if not hp[x,y]:
                continue
            lx, ly = x-box[0], y-box[1]
            if 200 <= y < box[3]:
                r, green, b, alpha = new_px[lx,ly]
                if alpha:
                    rgb = (r,green,b)
                    weight = nearby[lx,ly]
                    if weight >= 6 and r >= 215:
                        blend = min(.88,weight/80)
                        rgb = tuple(round((1-blend)*v+blend*min(255,c[lx,ly]*255/weight))
                                    for v,c in zip(rgb,channels))
                    op[x,y] = (*rgb,min(alpha,op[x,y][3]))
                    continue
            op[x,y] = (0,0,0,0)
    return output, hair_mask


SKIRT_BOX = (448,970,808,1240)
# Phần váy cũ cộng mẩu tay xa trước gấu. Đường trên tránh tóc và áo.
SKIRT_EDIT = trace((574,1022), [
    ((567,1012),(561,993),(550,992)), ((536,991),(528,997),(522,1004)),
    (448,1030),(448,1240),(548,1240),(548,1228),
    ((579,1232),(596,1231),(616,1231)), ((653,1233),(689,1231),(711,1229)),
    (722,1223),(808,1223),(808,1042),(736,1025),(724,1026),(649,1026),
])
HAND = trace((571,990), [
    ((570,1045),(585,1090),(591,1120)), ((599,1131),(569,1149),(585,1180)),
    ((589,1191),(581,1210),(591,1218)), ((596,1224),(602,1217),(605,1213)),
    ((602,1222),(604,1229),(612,1230)), ((619,1230),(623,1224),(625,1221)),
    ((622,1229),(625,1233),(632,1232)), ((640,1231),(646,1224),(647,1221)),
    ((654,1218),(664,1202),(666,1186)), ((672,1155),(658,1136),(648,1117)),
    ((638,1101),(649,1060),(652,1028)), (655,983),
])


def pleated_skirt(old):
    art = Drawing(SKIRT_BOX)
    back = trace((557,1015), [
        ((540,1064),(516,1137),(505,1187)), ((502,1204),(531,1216),(554,1222)),
        ((588,1231),(647,1233),(689,1229)), ((730,1226),(765,1216),(780,1200)),
        ((786,1194),(767,1142),(754,1104)), ((747,1080),(735,1050),(727,1025)),
    ])
    waist = trace(back[-1],[((687,1034),(607,1031),(557,1015))])
    shorts = trace((542,1209), [
        ((546,1216),(548,1224),(552,1229)),
        ((592,1233),(672,1235),(707,1230)),
        ((717,1228),(719,1216),(721,1208)),
    ])
    art.fill(shorts,'#1e5559')
    art.stroke(shorts,'#0e3034',5)
    art.fill(back+waist,'#277578')
    # Các nếp mở về gấu, màu tối nằm cùng phía của nếp.
    folds = [
        ((555,1045), ((542,1088),(533,1160),(531,1209)), (549,1215), ((548,1166),(557,1090),(567,1047)), '#195359'),
        ((580,1048), ((566,1106),(567,1176),(566,1220)), (587,1224), ((583,1178),(581,1107),(591,1050)), '#174e54'),
        ((664,1051), ((667,1093),(674,1179),(675,1227)), (697,1225), ((693,1177),(679,1088),(675,1050)), '#174e54'),
        ((705,1049), ((720,1093),(730,1166),(737,1217)), (755,1211), ((746,1161),(731,1089),(715,1047)), '#164b51'),
    ]
    for start, crease, bottom, lift, color in folds:
        edge = trace(start,[crease])
        art.fill(edge+trace(edge[-1],[bottom,lift]),color)
        art.stroke(edge,'#123d41',5)
    back_light = trace((567,1050), [
        ((550,1103),(544,1163),(545,1196)), ((549,1150),(560,1090),(575,1052)),
    ])
    front_light = trace((680,1057), [
        ((694,1101),(706,1163),(711,1207)), ((715,1161),(702,1103),(688,1057)),
    ])
    art.fill(back_light,'#368589')
    art.fill(front_light,'#317e81')
    art.stroke(back,'#092629',7)
    # Miệng váy ôm hông, nếp bắt đầu dưới cạp.
    belt_bottom = trace((545,1045), [((590,1054),(681,1058),(737,1048))])
    art.fill(waist+belt_bottom,'#276c72')
    art.stroke(waist,'#0e3034',6)
    art.stroke(belt_bottom,'#10363a',6)
    layer = art.render()

    allowed = Drawing(SKIRT_BOX,'L')
    allowed.fill(SKIRT_EDIT,255)
    arm = Drawing(SKIRT_BOX,'L')
    arm.fill(HAND,255)
    edit = allowed.render().point(lambda value: 255 if value >= 128 else 0)
    hand = arm.render().point(lambda value: 255 if value >= 128 else 0)
    edit = ImageChops.subtract(edit,hand)
    orig = old.crop(SKIRT_BOX)
    # Phục hồi chính xác phần cạp trước đã đạt, nối cạp mới sau tay.
    retain = Image.new('L',edit.size)
    rp = retain.load()
    for y in range(1025,1054):
        for x in range(646,738):
            r, green, b, a = old.getpixel((x,y))
            if a and (green > r*1.10 or y < 1031):
                rp[x-SKIRT_BOX[0],y-SKIRT_BOX[1]] = 255
    edit = ImageChops.subtract(edit,retain)
    patched = Image.composite(layer,orig,edit)
    final = old.copy()
    final.paste(patched,SKIRT_BOX[:2])
    return final, edit, hand


def overlay_sheet(g, head, bald):
    im = Image.new('RGBA',CANVAS,PAPER)
    d = ImageDraw.Draw(im)
    label = 'Nam' if g == 'nam' else 'Nữ'
    title(d,f'Chồng đầu · {label}','Cùng khung nguồn. Lớp trọc trong ô dưới có độ phủ 50%.')
    box = (310,165,885,1040)
    overlay = head.copy()
    half = bald.copy()
    half.putalpha(half.getchannel('A').point(lambda value: round(value*.5)))
    overlay.alpha_composite(half)
    for image, at, name, scale in (
        (head,(75,326),'Có tóc',.72), (bald,(680,326),'Trọc',.72),
        (overlay,(312,1077),'Trọc 50% trên bản có tóc',.78),
    ):
        d.text((at[0],at[1]-48),name,font=font(29,True),fill=INK)
        size = tuple(round(v*scale) for v in (box[2]-box[0],box[3]-box[1]))
        im.alpha_composite(image.crop(box).resize(size,LANCZOS),at)
    return im


def skirt_sheet(old, new):
    im = Image.new('RGBA',(1790,1110),PAPER)
    d = ImageDraw.Draw(im)
    title(d,'Váy nữ · Trước và sau','Cùng vùng thân, phóng 2× bằng nearest.')
    crop = (425,947,813,1320)
    size = ((crop[2]-crop[0])*2,(crop[3]-crop[1])*2)
    for at, image, label in (((66,330),old,'Vòng 1'),((947,330),new,'Vòng 2')):
        d.text((at[0],at[1]-52),label,font=font(30,True),fill=INK)
        im.alpha_composite(image.crop(crop).resize(size,NEAREST),at)
    return im


def differing(a, b):
    delta = ImageChops.difference(a,b)
    rgb_a = delta.split()
    return ImageChops.lighter(ImageChops.lighter(rgb_a[0],rgb_a[1]),
                               ImageChops.lighter(rgb_a[2],rgb_a[3]))


def count(im):
    return sum(im.histogram()[1:])


def main():
    full = {g: rgba(R1 / f'ngang-{g}.png') for g in GENDERS}
    fronts = {g: rgba(V3 / f'ghep-lai-{g}.png') for g in GENDERS}
    old_skirt = full['nu']
    full['nu'], skirt_mask, hand_mask = pleated_skirt(old_skirt)
    canvas_mask = Image.new('L',CANVAS)
    canvas_mask.paste(skirt_mask,SKIRT_BOX[:2])
    canvas_mask.save(ART / 'mat-na-vay.png',optimize=True)
    change = differing(old_skirt,full['nu']).crop(SKIRT_BOX)
    diff_outside = count(differing(old_skirt,full['nu'])) - count(ImageChops.multiply(change,skirt_mask))
    print('váy: pixel đổi',count(change),'ngoài vùng sửa',diff_outside,
          'tay gần đổi',count(ImageChops.multiply(change,hand_mask)))
    assert diff_outside == 0
    far_hand = (745,1068,767,1115)
    far_pixels = [(r,green,b) for r,green,b,a in full['nu'].crop(far_hand).getdata()
                  if a >= 128 and r > 183 and r-green > 34 and green-b > 12]
    assert not far_pixels
    print('mẩu tay xa: pixel da còn lộ',len(far_pixels))
    png(skirt_sheet(old_skirt,full['nu']),'vay-truoc-sau.png')

    for g in GENDERS:
        meta = DATA[g]
        head = rgba(R1 / 'nguon' / f'dau-toc-{g}.png')
        blink = rgba(R1 / 'nguon' / f'dau-chop-{g}.png')
        skin = sample(fronts[g],meta['front_samples'][0])
        bald, hair_mask = bald_head(head,g,skin)
        states = (head,bald,blink)
        for name, art in zip(('toc','troc','chop'),states):
            art.save(ART / f'dau-{name}-{g}.png',optimize=True)
        hair_mask.save(ART / f'mat-na-toc-{g}.png',optimize=True)
        assert opaque_bbox(bald)[1] == 200
        assert opaque_bbox(bald)[3]-1 == meta['side'][3]
        overshoot = count(ImageChops.subtract(bald.getchannel('A'),head.getchannel('A')))
        face_diff = count(ImageChops.multiply(differing(bald,head),ImageChops.invert(hair_mask)))
        blink_diff = count(ImageChops.difference(head.getchannel('A'),blink.getchannel('A')))
        assert overshoot == face_diff == blink_diff == 0
        print(g,'đầu trọc đỉnh/cằm',opaque_bbox(bald)[1],opaque_bbox(bald)[3]-1,
              'sai ngoài tóc',face_diff,'vượt alpha',overshoot,'alpha chớp',blink_diff)
        print(g,'toàn thân',opaque_bbox(full[g]),report_alpha(full[g]),
              'đầu tóc, trọc, chớp',*[report_alpha(art) for art in states])
        white = eye_height(rgba(R1 / 'nguon' / f'raw-{g}.png'),g)
        print(g,'lòng trắng',tuple(round(interpolate(y,meta['vertical']),1) for y in white))
        for idx,(p,q) in enumerate(zip(meta['front_samples'],meta['raw_samples'])):
            xy = round(600+(q[0]-meta['x'])*meta['xscale']),round(interpolate(q[1],meta['vertical']))
            if g == 'nu' and idx == 3:
                xy = (700,1089)
            target = sample(fronts[g],p)
            side = sample(full[g],xy)
            print('Màu',idx,target,xy,side,f'ΔE76={dist(lab(target),lab(side)):.2f}')
        png(full[g],f'ngang-{g}.png')
        png(head_sheet(g,states),f'dau-ngang-{g}.png')
        png(overlay_sheet(g,head,bald),f'chong-toc-troc-{g}.png')

    png(comparison(fronts,full),'doi-chieu.png')
    png(small_sheet(full),'thu-nho.png')
    for name in ('dau-ngang-nam','dau-ngang-nu','doi-chieu','thu-nho'):
        print(name,report_alpha(rgba(OUT / f'{name}.png')))


if __name__ == '__main__':
    main()
