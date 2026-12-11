"""Build SD-11 MB-14 Gate A review boards from the Model B head canvases."""
import json
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
ART = ROOT / "art/equipment/body/chuan"
FIT = ART / "fit"
REF = HERE.parent / "tham-chieu"
OUT = HERE / "glasses_round/concept"
TABLE = json.loads((ART / "layers.json").read_text())
SIZES = {view: tuple(size) for view, size in TABLE["canvas"].items()}
ORIGINS = {"side": (217, 242), "front": (395, 301)}
PAPER = "#eef3f8"
CARD = "#dcebf3"
INK = "#172b3f"
MUTED = "#3d5367"
COCOA = "#41251b"
SHADE = "#a85a21"
GOLD = "#df9636"
PALE = "#ffe398"
RESAMPLE = Image.Resampling.LANCZOS
FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")
DETAIL = Image.open(REF / "mb14-kinh-hien-tai-chi-tiet.png").convert("RGBA")
REFERENCE_BOXES = {
    "normal": (105, 164, 223, 281),
    "cry": (685, 164, 807, 281),
    "pilot": (1006, 164, 1123, 280),
    "female": (1293, 155, 1427, 284),
    "front": (1618, 25, 1823, 210),
}


def layer(path):
    return Image.open(path).convert("RGBA")


def bezier(*points):
    return [tuple(sum(weight * p[axis] for weight, p in zip(
        ((1-t)**3, 3*t*(1-t)**2, 3*t*t*(1-t), t**3), points))
        for axis in range(2)) for t in (i / 48 for i in range(49))]


def tracing(view):
    # A drawing on the full concept canvas, at 2× for antialiasing.
    # The ImageGen references inform the design, but their pixels are never enlarged.
    def xy(x, y):
        return round(x * 2), round(y * 2)

    im = Image.new("RGBA", tuple(n * 2 for n in SIZES[view]))
    draw = ImageDraw.Draw(im)

    def rounded(box, radius, fill):
        draw.rounded_rectangle((*xy(*box[:2]), *xy(*box[2:])), radius * 2, fill=fill)

    def ellipse(box, fill):
        draw.ellipse((*xy(*box[:2]), *xy(*box[2:])), fill=fill)

    def stroke(points, width, fill):
        draw.line([xy(*p) for p in points], fill=fill, width=round(width * 2), joint="curve")
        for x, y in (points[0], points[-1]):
            ellipse((x-width/2, y-width/2, x+width/2, y+width/2), fill)

    def metal(points, width):
        stroke(points, width, COCOA)
        stroke(points, width - 12, SHADE)
        stroke([(x, y-3) for x,y in points], width - 17, GOLD)
        stroke([(x, y-7) for x,y in points], max(4, width * .19), PALE)

    def hinge(x, y):
        rounded((x-27, y-25, x+29, y+26), 11, COCOA)
        rounded((x-20, y-18, x+21, y+19), 8, SHADE)
        rounded((x-20, y-18, x+20, y+13), 7, GOLD)
        stroke([(x-13, y-14), (x+13, y-14)], 4, PALE)
        ellipse((x-10, y-11, x+11, y+11), "#764120")
        ellipse((x-7, y-9, x+7, y+6), "#ffc761")
        ellipse((x-6, y-8, x, y-3), "#fff0bd")

    def rim(x, y, rx, ry, width):
        def arc(a, b, inset, xshift=0, yshift=0):
            return [(x+xshift+math.cos(math.radians(angle))*(rx-inset),
                     y+yshift+math.sin(math.radians(angle))*(ry-inset))
                    for angle in range(a, b+1)]
        stroke(arc(0, 360, width/2), width, COCOA)
        stroke(arc(0, 360, width/2), width-12, SHADE)
        stroke(arc(12, 351, width/2, -1, -2), width-17, GOLD)
        stroke(arc(200, 282, width/2+2, -1, -5), 5, PALE)
        stroke(arc(26, 113, width/2+3, 2, 2), 4, "#fac568")

    if view == "side":
        hook = bezier((627, 824), (599, 826), (576, 847), (566, 875))
        stroke(hook, 32, COCOA)
        stroke(hook, 20, "#8e5140")
        stroke([(x-3, y-3) for x,y in hook[:-7]], 6, "#d59478")
        metal(bezier((623, 823), (670, 811), (743, 806), (811, 792)), 30)
        metal(bezier((1020, 808), (1036, 794), (1049, 792), (1066, 799)), 27)
        rim(930, 803, 119, 126, 30)
        hinge(811, 793)
    else:
        metal(bezier((811, 895), (835, 859), (869, 859), (893, 895)), 31)
        for x in (533, 1171):
            stroke([(x, 892), (x, 907)], 31, "#684236")
            hinge(x, 892)
        rim(687, 892, 139, 139, 32)
        rim(1017, 892, 139, 139, 32)

    return im.resize(SIZES[view], RESAMPLE)


def legacy(view):
    if view == "side":
        atlas = layer(ROOT / "art/equipment/profile/atlas-dau.png")
        crop = atlas.crop((45, 652, 467, 856))
        source, target = complex(-273, 33), complex(-317, 72)
        inv = source / target
        off = complex(306, 103) - inv * complex(922, 790)
        return crop.transform(SIZES[view], Image.Transform.AFFINE,
                              (inv.real, -inv.imag, off.real, inv.imag, inv.real, off.imag),
                              Image.Resampling.BICUBIC)
    atlas = layer(ROOT / "art/equipment/profile/atlas-chinh-dien.png")
    crop = atlas.crop((832, 134, 1089, 241))
    scale = .079 / (24.8 / 893)
    result = Image.new("RGBA", SIZES[view])
    result.alpha_composite(crop.resize((round(257*scale), round(107*scale)), RESAMPLE),
                           (round(852-128*scale), round(895-54*scale)))
    return result


def put_head_layer(canvas, entry, under_hat=False):
    path = entry["under_hat"] if under_hat else entry["texture"]
    canvas.alpha_composite(layer(ART / path).resize(entry["size"], RESAMPLE), tuple(entry["origin"]))


def make_head(view, glasses, hair=None, cap=False, female=False, face=None):
    if female or face:
        infix = "_female" if female else ""
        name = f"face{infix}_side_{face}.png" if face else f"head{infix}_{view}.png"
        image = layer(ART / name)
        head = Image.new("RGBA", SIZES[view])
        head.alpha_composite(image.resize(tuple(n*2 for n in image.size), RESAMPLE), ORIGINS[view])
    else:
        head = layer(FIT / f"head_{view}.png")
    if hair:
        put_head_layer(head, TABLE["hair"][hair][view], cap)
    head.alpha_composite(glasses)
    if cap:
        put_head_layer(head, TABLE["hat"]["hat_aviator"][view])
    return head


def font(size, bold=False):
    return ImageFont.truetype(str(FONT_DIR / ("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf")), size)


def label(image, point, content, size=21, color=INK, bold=False, anchor=None):
    ImageDraw.Draw(image).text(point, content, fill=color, font=font(size, bold), anchor=anchor)


def board(title, note, size):
    image = Image.new("RGBA", size, PAPER)
    label(image, (32, 26), title, 36, bold=True)
    label(image, (32, 75), note, 18, MUTED)
    return image


def panel(sheet, image, box, fill=CARD):
    x, y, w, h = box
    ImageDraw.Draw(sheet).rounded_rectangle((x, y, x+w-1, y+h-1), 13, fill=fill)
    im = image.copy()
    im.thumbnail((w-8, h-8), RESAMPLE)
    sheet.alpha_composite(im, (x+(w-im.width)//2, y+(h-im.height)//2))


def save(sheet, suffix):
    sheet.convert("RGB").save(OUT / f"glasses_round-{suffix}.png", optimize=True)


REGION = {"side": (322, 317, 1150, 1122), "front": (366, 299, 1343, 1240)}
MARKS = {
    "side": [
        ((922, 790), "Mắt chuẩn", "#146b92"),
        ((930, 803), "Tâm tròng", "#99393a"),
        ((1057, 795), "Cầu", "#99393a"),
        ((605, 862), "Tai chuẩn", "#146b92"),
        ((623, 823), "Gọng qua tai", "#99393a"),
    ],
    "front": [
        ((687, 892), "Tâm tròng trái", "#99393a"),
        ((1017, 892), "Tâm tròng phải", "#99393a"),
        ((852, 876), "Cầu", "#99393a"),
        ((852, 895), "Tâm đường mắt", "#146b92"),
        ((533, 892), "Đầu gọng trái", "#99393a"),
        ((1171, 892), "Đầu gọng phải", "#99393a"),
    ]
}


def fit_board(view, old, new):
    side = view == "side"
    label_view = "Ngang quay phải" if side else "Chính diện"
    sheet = board(f"Kính Tròn  /  {label_view}",
                  f"SD-11 MB-14 · Cổng A   |   Gốc trên trái · {SIZES[view][0]} × {SIZES[view][1]} px",
                  (1560, 770))
    ref_key = "normal" if side else "front"
    for x, title in [(32,"Ảnh hiện tại"), (362,"Gọng cũ trên đầu chuẩn"), (767,"Gọng đề xuất trên đầu chuẩn")]:
        label(sheet, (x, 123), title, 20, bold=True)
    panel(sheet, DETAIL.crop(REFERENCE_BOXES[ref_key]).resize((270, 258), RESAMPLE), (32, 164, 310, 426), "#9fd3f0")
    panel(sheet, make_head(view, old).crop(REGION[view]), (362, 164, 385, 426))
    crop = REGION[view]
    im = new.crop(crop)
    im.thumbnail((377, 418), RESAMPLE)
    x, y = 767+(434-im.width)//2, 164+(426-im.height)//2
    panel(sheet, im, (767, 164, 434, 426))
    draw = ImageDraw.Draw(sheet)
    for i, (point, name, color) in enumerate(MARKS[view], start=1):
        mx = round(x+(point[0]-crop[0])*im.width/(crop[2]-crop[0]))
        my = round(y+(point[1]-crop[1])*im.height/(crop[3]-crop[1]))
        draw.ellipse((mx-5,my-5,mx+5,my+5), fill=color, outline="white", width=1)
        offsets = [(2,-54),(-15,68),(34,-42),(-41,62),(-42,-52)] if side else [
            (-44,-56),(48,-54),(3,-86),(4,64),(-36,58),(43,55)]
        dx, dy = offsets[i-1]
        draw.line((mx,my,mx+dx,my+dy), fill=color, width=2)
        draw.ellipse((mx+dx-11,my+dy-11,mx+dx+11,my+dy+11),fill=color)
        label(sheet, (mx+dx,my+dy), str(i), 14, "white", bold=True, anchor="mm")
        label(sheet, (1222, 183+61*(i-1)), f"{i}  {name}", 19, color, True)
        label(sheet, (1247, 208+61*(i-1)), f"({point[0]}, {point[1]})", 16, MUTED)
    bar = round(100 * im.width / (crop[2] - crop[0]))
    draw.line((800,619,800+bar,619),fill=INK,width=2)
    for dx in (0,bar):
        draw.line((800+dx,614,800+dx,624),fill=INK,width=2)
    label(sheet, (800+bar+11,609), "100 px", 16, MUTED)
    note = ("Một tròng thấy được · Gọng vàng, móc nâu sau tai" if side else
            "Hai tròng tròn trong suốt · Cầu cong · Hai bản lề vàng")
    label(sheet, (32, 694), note, 21, bold=True)
    save(sheet, "dau-ngang" if side else "dau-thang")


def pairing(sheet, old, new, x, y, size, view, **kwargs):
    w, h = size
    for i, glasses in enumerate((old[view], new[view])):
        crop = (280, 284, 1150, 1164) if view == "side" else (320, 292, 1390, 1240)
        head = make_head(view, glasses, **kwargs).crop(crop)
        panel(sheet, head, (x+i*(w+8), y, w, h))


def layering(old, new):
    sheet = board("Kính Tròn  /  Phối trang bị",
                  "SD-11 MB-14 · Cổng A   |   Tóc → kính → mũ", (1410, 1370))
    for x, content in ((32,"Ảnh hiện tại"), (268,"Ngang · Gọng cũ"), (550,"Ngang · Đề xuất"),
                       (838,"Thẳng · Gọng cũ"), (1120,"Thẳng · Đề xuất")):
        label(sheet, (x, 120), content, 20, bold=True)
    for idx, (name, key, options) in enumerate((
        ("Tóc Ngắn", "normal", dict(hair="hair_short")),
        ("Dưới mũ Phi công", "pilot", dict(hair="hair_short",cap=True)),
        ("Đầu nữ · Tóc T1", "female", dict(hair="hair_female_default",female=True)),
    )):
        y = 182 + idx*388
        label(sheet, (32, y-29), name, 19, bold=True)
        thumb = DETAIL.crop(REFERENCE_BOXES[key])
        thumb = thumb.resize((202, round(202*thumb.height/thumb.width)), RESAMPLE)
        panel(sheet, thumb, (32,y,224,317), "#9fd3f0")
        pairing(sheet,old,new,268,y,(274,317),"side",**options)
        pairing(sheet,old,new,838,y,(274,317),"front",**options)
    save(sheet, "phoi")


def expressions(old, new):
    sheet = board("Kính Tròn  /  Biểu cảm",
                  "SD-11 MB-14 · Cổng A   |   Cùng một vị trí gọng trên cả hai đầu B",
                  (1660, 1044))
    cases = ((None,"Thường"),("blink","Chớp"),("sad","Buồn"),("cry","Khóc"))
    for i,(face, title) in enumerate(cases):
        x = 156+i*369
        label(sheet, (x,120), title, 23, bold=True)
        label(sheet, (x,156), "Gọng cũ", 16, MUTED)
        label(sheet, (x+183,156), "Đề xuất", 16, MUTED)
        pairing(sheet,old,new,x,185,(174,278),"side",hair="hair_short",face=face)
        pairing(sheet,old,new,x,478,(174,278),"side",hair="hair_female_default",female=True,face=face)
    label(sheet,(32,305),"Đầu nam",19,bold=True)
    label(sheet,(32,595),"Đầu nữ",19,bold=True)
    for i,(key,name) in enumerate((("normal","Thường"),("cry","Khóc"),("female","Đầu nữ"))):
        x=252+213*i
        thumb = DETAIL.crop(REFERENCE_BOXES[key])
        panel(sheet,thumb.resize((171,round(171*thumb.height/thumb.width)),RESAMPLE),
              (x,811,184,190),"#9fd3f0")
        label(sheet,(x,779),name,17,MUTED)
    label(sheet,(32,850),"Ảnh hiện tại",19,bold=True)
    save(sheet,"bieu-cam")


def scene(glasses, size):
    spec = json.loads((FIT / "fit.json").read_text())
    entry = spec["canvases"]["body_ground_0"]
    sheet = layer(ART / "body_ground.png")
    body_chip = sheet.crop((0, 0, 330, 140))
    unit = Image.new("RGBA", tuple(entry["size"]))
    unit.alpha_composite(body_chip.resize((660, 280), RESAMPLE), (34,586))
    head = make_head("side",glasses,hair="hair_short",cap=True)
    scale = entry["head"]["scale"]
    unit.alpha_composite(head.resize(tuple(round(n*scale) for n in head.size), RESAMPLE),
                         tuple(round(n) for n in entry["head"]["at"]))
    # Compare at the scale of the 960px capture, where the cap spans about 34 px.
    full = layer(ROOT / "art/skyport.webp").resize((960,540),RESAMPLE)
    full.alpha_composite(Image.new("RGBA", (960,419), (25,44,72,128)), (0,0))
    d = ImageDraw.Draw(full)
    d.rectangle((0,419,959,539), fill="#264956")
    d.rectangle((0,419,959,423), fill="#ffca83")
    for left,right in ((0,241),(718,959)):
        d.rectangle((left,366,right,419), fill="#416975")
        d.rectangle((left,366,right,369), fill="#ffca83")
        d.rectangle((left,370,right,375), fill="#203d50")
    for x in (24,64,104,194,738,828,868,908):
        d.rectangle((x,386,x+26,393), fill="#203d50")
        d.rectangle((x+3,388,x+9,389), fill="#92b0a6")
    figure = unit.resize(tuple(round(n*.061) for n in unit.size), RESAMPLE)
    foot_at = (173,366)
    full.alpha_composite(figure, (foot_at[0]-28,foot_at[1]-52))
    return full.resize(size, RESAMPLE), (151,319,198,365)


def small(old, new):
    sheet = board("Kính Tròn  /  Cỡ trận trên Bến Mây",
                  "SD-11 MB-14 · Cổng A   |   Khung so sánh 1:1, ô chi tiết phóng ×4",
                  (2000, 1500))
    for x,title in ((32,"Gọng cũ"),(1008,"Gọng đề xuất")):
        label(sheet,(x,126),title,23,bold=True)
    for i,glasses in enumerate((old["side"],new["side"])):
        x=32+i*976
        for size,y in [((960,540),194),((640,360),803)]:
            image, bounds=scene(glasses,size)
            label(sheet,(x,y-32),f"{size[0]} × {size[1]} px",19,MUTED)
            sheet.alpha_composite(image,(x,y))
            bounds=tuple(round(n*size[0]/960) for n in bounds)
            zoom=image.crop(bounds)
            scaled=zoom.resize((zoom.width*4,zoom.height*4),Image.Resampling.NEAREST)
            zx,zy=(x+700,y+22) if size[0]==640 else (x+714,y+24)
            ImageDraw.Draw(sheet).rectangle((zx-3,zy-3,zx+scaled.width+2,zy+scaled.height+2),fill=PAPER)
            sheet.alpha_composite(scaled,(zx,zy))
            label(sheet,(zx,zy+scaled.height+8),"Chi tiết ×4",16,"white" if size[0]==960 else MUTED)
    label(sheet,(32,1211),"Ảnh hiện tại · Phi công",19,bold=True)
    cap=DETAIL.crop(REFERENCE_BOXES["pilot"])
    panel(sheet,cap.resize((166,round(cap.height*166/cap.width)),RESAMPLE),
          (32,1245,236,214),"#9fd3f0")
    label(sheet,(300,1280),"Phi công · nền Bến Mây",22,bold=True)
    label(sheet,(300,1320),"Ghép concept theo cỡ ảnh tham chiếu",19,MUTED)
    label(sheet,(300,1357),"Đối chiếu mắt, nét viền và màu vàng ở cả hai kích thước",19,MUTED)
    save(sheet,"nho")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    old = {view: legacy(view) for view in SIZES}
    new = {view: tracing(view) for view in SIZES}
    for view in SIZES:
        composite = make_head(view, new[view])
        composite.save(OUT / f"glasses_round-{view}-ma-no-canh.png", optimize=True)
        delta = ImageChops.difference(composite, layer(FIT/f"head_{view}.png")).convert("RGB")
        unchanged = new[view].getchannel("A").point(lambda value: 255 if value == 0 else 0)
        assert not ImageChops.multiply(delta, Image.merge("RGB", (unchanged,)*3)).getbbox()
        fit_board(view, old[view], composite)
    layering(old, new)
    expressions(old, new)
    small(old, new)


if __name__ == "__main__":
    main()
