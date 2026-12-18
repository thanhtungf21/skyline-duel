"""Dựng tờ C0a từ ảnh ImageGen và ảnh đối chứng NV0e V3 bằng Pillow."""
from functools import lru_cache
from math import dist
from pathlib import Path
from statistics import median
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops

HERE = Path(__file__).resolve().parent
ART = HERE / 'nguon'
OUT = HERE
REF = Path('/home/f1/Documents/dev/skyline-duel/captures/2026-12-17/chibi-v2')
CANVAS = (1200, 1800)
LANCZOS = Image.Resampling.LANCZOS
NEAREST = Image.Resampling.NEAREST
MESH = Image.Transform.MESH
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


def clear_alpha(im):
    im = im.copy()
    im.putalpha(im.getchannel('A').point(lambda a: 0 if a < 19 else 255 if a >= 244 else a))
    return im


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


def smoothstep(x, start, end):
    t = min(1., max(0., (x-start)/(end-start)))
    return t*t*(3-2*t)


def correct_palette(im, before, after, g):
    # Hiệu chỉnh trung sắc trong từng vật liệu, giảm dần tại viền và vùng sáng.
    px = im.load()
    deltas = [tuple(b-a for a,b in zip(src,dst)) for src,dst in zip(before,after)]
    bounds = im.getbbox()
    if not bounds:
        return im
    for y in range(bounds[1], bounds[3]):
        for x in range(bounds[0], bounds[2]):
            r, green, b, alpha = px[x,y]
            if alpha < 19:
                continue
            if green > r*1.22 and b > r*1.08 and y > 700:
                idx = 3
            elif r > 216 and green > 207 and b > 172 and y > (650 if g == 'nam' else 560):
                idx = 2
            elif r > 211 and r-green > 37 and green-b > 19 and green > 153:
                idx = 0
            elif r > 112 and r-green > 31 and 9 < green-b < 53 and y < (640 if g == 'nam' else 920):
                idx = 1
            else:
                continue
            color = (r,green,b)
            dist = sum((v-c)**2 for v,c in zip(color,before[idx]))**.5
            weight = 1-smoothstep(dist, 15, 105)
            px[x,y] = tuple(min(255,max(0,round(v+weight*d))) for v,d in zip(color,deltas[idx]))+(alpha,)
    return im


def interpolate(v, nodes):
    for (a0,b0),(a1,b1) in zip(nodes,nodes[1:]):
        if v <= a1:
            return b0 + (v-a0)*(b1-b0)/(a1-a0)
    return nodes[-1][1] + v-nodes[-1][0]


def post_y(x,y,g):
    if g != 'nu':
        return y
    # Rút riêng đuôi tóc nữ tới cùng đường eo như V3. Phép biến đổi hết
    # tác dụng trước khi chạm tay gần, áo hoặc váy.
    lateral = 1-smoothstep(x, 380, 423)
    vertical = smoothstep(y, 815, 1050)*(1-smoothstep(y, 1080, 1225))
    return y+69*lateral*vertical


def warp(im,g):
    meta = DATA[g]
    backward = [(b,a) for a,b in meta['vertical']]
    xs = sorted({0, 1200, *(range(250,950,10))})
    ys = sorted({0, 1800, *[y for _,y in meta['vertical']], *range(700,1240,10)})
    def source(x,y):
        u = (x-600)/meta['xscale']+meta['x']
        return u,interpolate(post_y(u,y,g),backward)
    cells = []
    for y0,y1 in zip(ys,ys[1:]):
        for x0,x1 in zip(xs,xs[1:]):
            quad = (*source(x0,y0), *source(x0,y1), *source(x1,y1), *source(x1,y0))
            cells.append(((x0,y0,x1,y1),quad))
    return im.transform(CANVAS, MESH, cells, Image.Resampling.BICUBIC)


def png(im,name):
    im.save(OUT / name, optimize=True)


def opaque_bbox(im):
    return im.getchannel('A').point(lambda a: 255 if a>=128 else 0).getbbox()


def normalize_sole(im):
    box = opaque_bbox(im)
    shifted = Image.new('RGBA', CANVAS)
    shifted.alpha_composite(im, (0,1561-box[3]))
    return shifted


def cubic_mask(size, start, curves, ending):
    points = [start]
    a = start
    for b,c,d in curves:
        for i in range(1,41):
            t=i/40
            s=1-t
            points.append(tuple(s**3*a[j]+3*s*s*t*b[j]+3*s*t*t*c[j]+t**3*d[j] for j in range(2)))
        a=d
    points.extend(ending)
    mask = Image.new('L',(size[0]*2,size[1]*2))
    ImageDraw.Draw(mask).polygon([(round(x*2),round(y*2)) for x,y in points],fill=255)
    return mask.resize(size,LANCZOS)


def isolate_head(raw,g):
    w,h=raw.size
    if g=='nam':
        edge=(670,608)
        curves=[((613,617),(561,634),(516,631)),((495,631),(481,626),(470,617)),
                ((442,612),(418,604),(392,589)),((385,601),(382,614),(374,620))]
        ending=[(0,630),(0,0),(w,0),(w,608)]
    else:
        edge=(695,501)
        curves=[((649,506),(635,519),(572,516)),((521,516),(478,506),(452,482)),
                ((447,501),(449,525),(449,543)),((435,553),(418,582),(409,618)),
                ((402,654),(401,690),(394,726)),((384,765),(382,803),(379,838)),
                ((379,867),(358,884),(355,913))]
        ending=[(0,917),(0,0),(w,0),(w,501)]
    alpha = cubic_mask(raw.size,edge,curves,ending)
    out = Image.new('RGBA',raw.size)
    out.paste(raw,mask=alpha)
    return clear_alpha(out)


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
    draw.text((66,56),'SKYLINE DUEL     /     SD-11 · MB-23     /     C0a',font=font(23,True),fill=TEAL)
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


def smooth_interpolate(value, nodes):
    slopes = [(b1-b0)/(a1-a0) for (a0,b0),(a1,b1) in zip(nodes,nodes[1:])]
    if value <= nodes[0][0] or value >= nodes[-1][0]:
        return interpolate(value,nodes)
    for i,((a0,b0),(a1,b1)) in enumerate(zip(nodes,nodes[1:])):
        if value <= a1:
            slope=slopes[i]
            prev=slopes[max(0,i-1)]
            next_slope=slopes[min(len(slopes)-1,i+1)]
            tangent0=2*prev*slope/(prev+slope)
            tangent1=2*next_slope*slope/(next_slope+slope)
            t=(value-a0)/(a1-a0)
            t2,t3=t*t,t*t*t
            return ((2*t3-3*t2+1)*b0+(-2*t3+3*t2)*b1
                    +(t3-2*t2+t)*(a1-a0)*tangent0+(t3-t2)*(a1-a0)*tangent1)


def scaled_quad(src, dst_size, x_nodes, y_nodes):
    xs = sorted({0, dst_size[0], *range(180,760,8), *(dest for _,dest in x_nodes)})
    ys = sorted({0, dst_size[1], *range(20,740,8), *(dest for _,dest in y_nodes)})
    xr = [(b,a) for a,b in x_nodes]
    yr = [(b,a) for a,b in y_nodes]
    cells = []
    for y0,y1 in zip(ys,ys[1:]):
        for x0,x1 in zip(xs,xs[1:]):
            a,b = smooth_interpolate(x0,xr),smooth_interpolate(x1,xr)
            top,bottom = smooth_interpolate(y0,yr),smooth_interpolate(y1,yr)
            cells.append(((x0,y0,x1,y1),(a,top,a,bottom,b,bottom,b,top)))
    return src.transform(dst_size,MESH,cells,Image.Resampling.BICUBIC)


def make_bald(raw,variants,g,colors):
    # Lấy ô trọc ImageGen. Căn lại dọc theo sọ, mày, mắt, mũi, miệng và cằm.
    if g=='nam':
        x=[(167,188),(369,365),(550,508),(649,569),(746,639)]
        y=[(203,80),(426,369),(483,406),(549,455),(633,506),(699,550),(801,622)]
    else:
        x=[(143,203),(373,419),(536,529),(646,596),(751,668)]
        y=[(134,15),(373,263),(435,303),(516,355),(598,410),(670,448),(778,516)]
    variant=variants.crop((0,0,800,variants.height))
    bald=clear_alpha(scaled_quad(variant,raw.size,x,y))
    return correct_palette(bald,*colors,g)


def make_blink(head,variants,g):
    # Ghép mi khép từ ảnh ImageGen vào đầu chính, giữ nguyên tai, mày,
    # viền mặt và mọi pixel tóc. Phủ vùng mắt bằng màu da lấy quanh mắt.
    if g=='nam':
        src=(1415,566,1568,615)
        dst=(506,452,588,468)
        eye_poly=[(507,414),(527,397),(549,393),(575,393),(591,403),(597,417),
                  (596,444),(595,478),(587,503),(569,508),(542,509),(517,497),
                  (500,481),(491,458),(491,434)]
        skin=(249,190,161)
    else:
        src=(1404,507,1581,573)
        dst=(521,346,622,369)
        eye_poly=[(514,308),(566,291),(588,291),(610,292),(626,302),
                  (631,334),(631,377),(626,399),(612,409),(588,408),
                  (564,403),(546,390),(529,366),(511,350),(505,328)]
        skin=(248,189,159)
    alpha=Image.new('L',head.size)
    ImageDraw.Draw(alpha).polygon(eye_poly,fill=255)
    alpha=alpha.filter(ImageFilter.GaussianBlur(2.25))
    # Nét tóc của bản ban đầu chạy sát mắt nữ. Chặn mặt nạ tại rìa lọn tóc.
    if g=='nu':
        avoid=Image.new('L',head.size)
        ImageDraw.Draw(avoid).polygon([(488,326),(514,317),(532,306),(549,294),(566,280),(545,262),(480,260)],fill=255)
        alpha=ImageChops.subtract(alpha,avoid)
    flat=Image.new('RGBA',head.size,skin+(255,))
    blink=Image.composite(flat,head,alpha)
    piece=variants.crop(src)
    # Dùng độ tối tương đối để tách riêng nét màu nâu, sau đó ghép lên da
    # cùng palette. Vùng trong suốt không đóng góp pixel.
    matte=Image.new('L',piece.size)
    matte.putdata([round(255*a/255*(1-smoothstep(r,77,171))) for r,green,b,a in piece.getdata()])
    # Tách mi khỏi tóc hoặc nét rìa mặt nếu model sinh thêm cạnh của chúng
    # trong cùng crop. Giữ thành phần liên thông lớn nhất.
    hard=matte.point(lambda a: 255 if a>=110 else 0)
    pts={(x,y) for y in range(hard.height) for x in range(hard.width) if hard.getpixel((x,y))}
    groups=[]
    while pts:
        stack=[pts.pop()]
        group=set(stack)
        while stack:
            x,y=stack.pop()
            close={(x-1,y),(x+1,y),(x,y-1),(x,y+1)} & pts
            group.update(close)
            pts.difference_update(close)
            stack.extend(close)
        groups.append(group)
    if not groups:
        raise ValueError(f'Không tìm thấy mi khép {g}')
    stroke=Image.new('L',piece.size)
    for point in max(groups,key=len):
        stroke.putpixel(point,255)
    stroke=stroke.filter(ImageFilter.MaxFilter(3))
    stroke=ImageChops.multiply(stroke,matte)
    stroke=stroke.crop(stroke.getbbox()).resize((dst[2]-dst[0],dst[3]-dst[1]),LANCZOS)
    layer=Image.new('RGBA',stroke.size,'#4b2b1d')
    layer.putalpha(stroke)
    blink.alpha_composite(layer,dst[:2])
    return clear_alpha(blink)


def head_sheet(g, variants):
    # Dùng cùng cửa sổ crop và phép đặt cho cả ba trạng thái.
    sheet=Image.new('RGBA',CANVAS)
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
    im=Image.new('RGBA',CANVAS)
    d=ImageDraw.Draw(im)
    title(d,'Chính diện và bản ngang','NV0e V3  /  C0a. Mốc y tính từ mép trên của canvas nguồn.')
    keys=('Đỉnh sọ','Mép trên mày','Tâm tròng','Cằm','Tâm vai','Thắt lưng','Tâm gối','Đáy đế')
    # Crop chung, hai nhân vật tựa trên cùng các đường mốc y.
    region=(288,144,912,1587)
    scale=.465
    view=(round((region[2]-region[0])*scale),round((region[3]-region[1])*scale))
    for i,g in enumerate(GENDERS):
        top=275+i*748
        d.text((207,top),('Nam' if g=='nam' else 'Nữ') + ' · Chính diện V3',font=font(25,True),fill=INK,anchor='mt')
        d.text((553,top),('Nam' if g=='nam' else 'Nữ') + ' · Ngang C0a',font=font(25,True),fill=INK,anchor='mt')
        d.text((895,top),'V3 → C0a  /  Δy',font=font(25,True),fill=INK)
        y=top+33
        for x,art in ((62,fronts[g]),(407,full[g])):
            im.alpha_composite(art.crop(region).resize(view,LANCZOS),(x,y))
        for name,a,b,color in zip(keys,DATA[g]['front'],DATA[g]['side'],GUIDE):
            row=y+round((a-region[1])*scale)
            target=y+round((b-region[1])*scale)
            for left,right,line in ((57,109,row),(334,388,row),(399,443,target),(671,733,target)):
                dashed(d,left,right,line,color)
            d.line((725,target,749,target),fill=color,width=2)
            d.text((758,target),name,anchor='lm',font=font(22),fill=color)
            delta=f'{b-a:+g}' if b!=a else '0'
            d.text((1135,target),f'{a:g} → {b:g}  /  {delta}',anchor='rm',font=font(19,mono=True),fill=INK)
        if i==0:
            d.line((66,1002,1134,1002),fill='#b2c3c5',width=1)
    d.text((66,1760),'Vai và gối là tâm khớp ước lượng dưới vải. Δy dương nghĩa là thấp hơn.',font=font(20),fill=MUTED)
    return im


def small_sheet(full):
    im=Image.new('RGBA',CANVAS)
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


def main():
    full={}
    fronts={}
    for g in GENDERS:
        m=DATA[g]
        raw=clear_alpha(rgba(ART/f'raw-{g}.png'))
        fronts[g]=rgba(REF/'out'/'nv0e-v3'/f'ghep-lai-{g}.png')
        before=[sample(raw,p) for p in m['raw_samples']]
        after=[sample(fronts[g],p) for p in m['front_samples']]
        raw=correct_palette(raw,before,after,g)
        full[g]=normalize_sole(warp(raw,g))
        png(full[g],f'ngang-{g}.png')
        head=isolate_head(raw,g)
        variants=clear_alpha(rgba(ART/f'bieu-cam-{g}.png'))
        bald=make_bald(raw,variants,g,(before,after))
        blink=make_blink(head,variants,g)
        states=[warp(art,g) for art in (head,bald,blink)]
        for state,art in zip(('toc','troc','chop'),states):
            art.save(ART/f'dau-{state}-{g}.png',optimize=True)
        png(head_sheet(g,states),f'dau-ngang-{g}.png')
        print(g,'full:',opaque_bbox(full[g]),'near-black:',report_alpha(full[g]))
        print(g,'heads:',*[f'{opaque_bbox(im)} {report_alpha(im)}' for im in states])
        white=eye_height(raw,g)
        print(g,'white raw',white,'white aligned',tuple(round(interpolate(y,m['vertical']),1) for y in white))
        for k,p,q in zip(('da','toc','ao','quan/vay'),m['front_samples'],m['raw_samples']):
            fx,fy=round(600+(q[0]-m['x'])*m['xscale']),round(interpolate(q[1],m['vertical']))
            v3=sample(fronts[g],p)
            side=sample(full[g],(fx,fy))
            print(k,'V3',p,v3,'ngang',(fx,fy),side,f'ΔE76={dist(lab(v3),lab(side)):.2f}')
    png(comparison(fronts,full),'doi-chieu.png')
    png(small_sheet(full),'thu-nho.png')


if __name__=='__main__':
    main()
