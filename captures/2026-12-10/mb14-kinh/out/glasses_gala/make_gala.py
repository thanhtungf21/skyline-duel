"""Build the MB-14 Gala review boards on the original Model B canvases."""
from pathlib import Path
import sys

from PIL import Image, ImageChops, ImageDraw, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import make_concept as model

OUT = Path(__file__).resolve().parent / "concept"
WINE = "#8c1f3f"
EDGE = "#391628"
SHADOW = "#601a37"
ROSE = "#da718d"
GOLD = "#edb84d"
PALE_GOLD = "#ffe6a1"
STONE = "#f7afce"
SCALE = 3
REF_BOXES = {
    "normal": (105, 854, 223, 1004),
    "left": (373, 854, 518, 1004),
    "cry": (685, 854, 807, 1004),
    "pilot": (1006, 854, 1123, 1004),
    "female": (1293, 851, 1427, 1009),
    "front": (1618, 718, 1823, 890),
}
MARKS = {
    "side": [((922, 790), "Mắt chuẩn"), ((930, 803), "Tâm tròng"),
             ((1057, 795), "Cầu kính"), ((605, 862), "Tai chuẩn"),
             ((623, 823), "Gọng qua tai"), ((785, 760), "Đá đầu cánh")],
    "front": [((687, 892), "Tâm tròng trái"), ((1017, 892), "Tâm tròng phải"),
              ((852, 880), "Cầu kính"), ((852, 895), "Tâm đường mắt chuẩn"),
              ((573, 845), "Đá đầu cánh trái"), ((1131, 845), "Đá đầu cánh phải")],
}


def curve(start, *segments):
    points = [start]
    for control1, control2, end in segments:
        points.extend(model.bezier(points[-1], control1, control2, end)[1:])
    return points


def pixels(points):
    return [(round(x * SCALE), round(y * SCALE)) for x, y in points]


def lens(view):
    if view == "side":
        opening = curve(
            (829, 749), ((829, 731), (871, 726), (900, 732)),
            ((970, 742), (1035, 752), (1035, 796)),
            ((1035, 844), (1012, 877), (970, 877)),
            ((895, 877), (866, 868), (845, 824)),
            ((833, 802), (820, 765), (829, 749)),
        )
        shell = curve(
            (760, 735), ((754, 729), (760, 725), (767, 728)),
            ((815, 749), (839, 708), (901, 708)),
            ((982, 712), (1065, 730), (1065, 796)),
            ((1065, 859), (1032, 903), (971, 903)),
            ((889, 903), (842, 892), (812, 843)),
            ((785, 802), (780, 763), (756, 738)),
        )
        gleam = curve((771, 739), ((809, 751), (851, 721), (895, 719)),
                      ((929, 716), (957, 718), (974, 724)))
        dimensions = (205, 140)
        center = (930, 803)
    else:
        opening = curve(
            (577, 881), ((573, 848), (605, 817), (643, 817)),
            ((714, 818), (798, 843), (798, 880)),
            ((798, 934), (785, 967), (733, 967)),
            ((648, 967), (619, 950), (592, 903)),
            ((584, 892), (579, 889), (577, 881)),
        )
        shell = curve(
            (560, 842), ((555, 835), (560, 832), (567, 834)),
            ((601, 841), (608, 785), (648, 785)),
            ((735, 787), (830, 819), (830, 879)),
            ((830, 949), (808, 999), (733, 999)),
            ((632, 999), (594, 977), (568, 901)),
            ((557, 876), (565, 855), (560, 842)),
        )
        gleam = curve((566, 841), ((603, 848), (616, 801), (653, 797)),
                      ((685, 796), (721, 804), (741, 810)))
        dimensions = (222, 151)
        center = (687, 892)
    x, y = zip(*opening)
    mid_x, mid_y = (min(x)+max(x))/2, (min(y)+max(y))/2
    scale_x = dimensions[0] / (max(x)-min(x))
    scale_y = dimensions[1] / (max(y)-min(y))
    opening = [(center[0] + (a-mid_x)*scale_x, center[1] + (b-mid_y)*scale_y)
               for a,b in opening]
    return opening, shell, gleam


def trace(view):
    size = model.SIZES[view]
    canvas = Image.new("RGBA", tuple(n * SCALE for n in size))
    holes = Image.new("L", canvas.size)
    paint = ImageDraw.Draw(canvas)
    opening, shell, gleam = lens(view)

    def stroke(points, width, color):
        paint.line(pixels(points), color, width=round(width*SCALE), joint="curve")
        for x, y in (points[0], points[-1]):
            disc(x, y, width, color)

    def disc(x, y, width, color):
        radius = width/2
        paint.ellipse(pixels([(x-radius, y-radius), (x+radius, y+radius)]), fill=color)

    def metal(points):
        stroke(points, 25, EDGE)
        stroke(points, 15, GOLD)
        stroke([(x, y-3) for x, y in points], 4, PALE_GOLD)

    def rhinestone(x, y):
        disc(x, y, 34, EDGE)
        disc(x, y, 30, GOLD)
        disc(x, y, 26, STONE)
        paint.polygon(pixels([(x-11,y+4),(x+2,y-1),(x+11,y-3),
                              (x+9,y+7),(x+2,y+12),(x-6,y+10)]), fill="#d25f9d")
        disc(x-4, y-5, 8, "#fffafd")

    def rim(opening, shell, gleam):
        shell_mask = Image.new("L", canvas.size)
        outline = ImageDraw.Draw(shell_mask)
        if view == "front":
            # Follow the lens on the outer quadrant where it meets the wing.
            outline.polygon(pixels(opening), fill=255)
            outline.line(pixels(opening), 255, width=51*SCALE, joint="curve")
        outline.polygon(pixels(shell), fill=255)
        canvas.paste(EDGE, mask=shell_mask)
        inset = Image.new("L", canvas.size)
        inset_draw = ImageDraw.Draw(inset)
        inset_draw.polygon(pixels(shell), fill=255)
        inset_draw.line(pixels(shell), 0, width=15*SCALE, joint="curve")
        if view == "front":
            inset_draw.polygon(pixels(opening), fill=255)
            inset_draw.line(pixels(opening), 255, width=36*SCALE, joint="curve")
        canvas.paste(WINE, mask=inset)
        lower = shell[3*48:5*48+1]
        paint.line(pixels([(x,y-7) for x,y in lower]), SHADOW,
                   width=9*SCALE, joint="curve")
        stroke(gleam, 6, ROSE)
        paint.line(pixels(opening), GOLD, width=12*SCALE, joint="curve")
        upper = opening[:2*48+1]
        paint.line(pixels([(x,y-4) for x,y in upper]), PALE_GOLD, width=3*SCALE, joint="curve")
        ImageDraw.Draw(holes).polygon(pixels(opening), fill=255)

    if view == "side":
        arm = curve((564, 873), ((578, 844),(595, 827),(623, 823)),
                    ((665, 816),(725, 804),(779, 777)))
        stroke(arm, 29, EDGE)
        stroke(arm, 17, WINE)
        stroke([(x,y-4) for x,y in arm[18:-8]], 4, ROSE)
        metal(curve((1040, 802), ((1049,793),(1061,792),(1071,798))))
        rim(opening, shell, gleam)
        metal([(764,782),(782,773)])
        rhinestone(785,760)
    else:
        metal(curve((817, 890), ((838,876),(866,876),(887,890))))
        metal([(543, 879),(569, 861)])
        metal([(1161, 879),(1135, 861)])
        rim(opening, shell, gleam)

        def mirror(points):
            return [(1704-x, y) for x, y in points]

        rim(mirror(opening), mirror(shell), mirror(gleam))
        for x in (573,1131):
            rhinestone(x,845)
    canvas.putalpha(ImageChops.subtract(canvas.getchannel("A"), holes))
    return canvas.resize(size, model.RESAMPLE)


def legacy(view):
    if view == "side":
        atlas = model.layer(model.ROOT / "art/equipment/profile/atlas-phu-kien.png")
        crop = atlas.crop((550, 678, 975, 833))
        inv = complex(-261, 26) / complex(-317, 72)
        off = complex(297, 78) - inv * complex(922, 790)
        return crop.transform(model.SIZES[view], Image.Transform.AFFINE,
                              (inv.real, -inv.imag, off.real, inv.imag, inv.real, off.imag),
                              Image.Resampling.BICUBIC)
    crop = model.layer(model.ROOT / "art/equipment/profile/atlas-chinh-dien.png").crop((832, 818, 1089, 906))
    scale = .079 / (24.8 / 893)
    result = Image.new("RGBA", model.SIZES[view])
    result.alpha_composite(crop.resize((round(257 * scale), round(88 * scale)), model.RESAMPLE),
                           (round(852 - 128 * scale), round(895 - 43 * scale)))
    return result


def save(sheet, suffix):
    sheet.convert("RGB").save(OUT / f"glasses_gala-{suffix}.png", optimize=True)


def reference(sheet, key, box):
    ref = model.DETAIL.crop(REF_BOXES[key])
    factor = min((box[2]-10)/ref.width, (box[3]-10)/ref.height)
    model.panel(sheet, ref.resize((round(ref.width*factor),round(ref.height*factor)), model.RESAMPLE),
                box, "#9fd3f0")


def fit_board(view, old, new):
    side = view == "side"
    region = model.REGION[view]
    title = "Ngang quay phải" if side else "Chính diện"
    width, height = model.SIZES[view]
    sheet = model.board(f"Kính Dạ Hội  /  {title}",
                        f"SD-11 MB-14 · Cổng A   |   Canvas {width} × {height} px · Gốc trên trái",
                        (1660, 812))
    for x, title in ((32,"Kính Tím hiện tại"),(304,"Kính Tím · Đầu chuẩn"),
                     (728,"Kính Dạ Hội · Đầu chuẩn")):
        model.label(sheet,(x,124),title,21,bold=True)
    reference(sheet, "normal" if side else "front", (32,168,252,468))
    model.panel(sheet,model.make_head(view,old).crop(region),(304,168,404,468))
    chip = new.crop(region)
    chip.thumbnail((412,460),model.RESAMPLE)
    box = (728,168,420,468)
    model.panel(sheet,chip,box)
    x0 = box[0] + (box[2]-chip.width)//2
    y0 = box[1] + (box[3]-chip.height)//2
    scale = chip.width / (region[2]-region[0])
    draw = ImageDraw.Draw(sheet)
    offsets = ([(-15,-76),(7,71),(34,-44),(-54,58),(-54,-62),(-24,-59)]
               if side else [(-36,78),(52,69),(3,-91),(5,92),(-44,-57),(44,-57)])
    for i, ((point,name),(dx,dy)) in enumerate(zip(MARKS[view],offsets),start=1):
        x = round(x0+(point[0]-region[0])*scale)
        y = round(y0+(point[1]-region[1])*scale)
        color = "#146b92" if "chuẩn" in name else "#962c4d"
        draw.line((x,y,x+dx,y+dy), fill=color, width=2)
        draw.ellipse((x-4,y-4,x+4,y+4),fill=color,outline="white")
        draw.ellipse((x+dx-11,y+dy-11,x+dx+11,y+dy+11),fill=color)
        model.label(sheet,(x+dx,y+dy),str(i),14,"white",True,"mm")
        model.label(sheet,(1184,183+68*(i-1)),f"{i}  {name}",20,color,True)
        model.label(sheet,(1211,211+68*(i-1)),f"({point[0]}, {point[1]})",17,model.MUTED)
    tick = round(100 * scale)
    draw.line((752,672,752+tick,672),fill=model.INK,width=2)
    for x in (752,752+tick):
        draw.line((x,665,x,679),fill=model.INK,width=2)
    model.label(sheet,(768+tick,660),"100 px",17,model.MUTED)
    note = ("Một tròng trong suốt · Gọng 30 px · Cầu vàng ngắn · Càng đỏ mận"
            if side else "Hai tròng trong suốt · Gọng 32 px · Cầu vàng ngắn · Hai cánh đính đá hồng")
    model.label(sheet,(32,734),note,21,bold=True)
    save(sheet,"dau-ngang" if side else "dau-thang")


def layering(old, new):
    sheet = model.board("Kính Dạ Hội  /  Phối trang bị",
                        "SD-11 MB-14 · Cổng A   |   Tóc → kính → mũ",
                        (1840,1160))
    cases = [("Tóc Ngắn","normal",dict(hair="hair_short")),
             ("Dưới mũ Phi công","pilot",dict(hair="hair_short",cap=True)),
             ("Đầu nữ · Tóc T1","female",dict(hair="hair_female_default",female=True))]
    for i,(title,key,options) in enumerate(cases):
        top = 135+i*330
        model.label(sheet,(32,top),title,21,bold=True)
        for j,(view,flip) in enumerate((("side",False),("side",True),("front",False))):
            x = 292 + j*505
            model.label(sheet,(x,top),("Chính diện" if view=="front" else
                                       "Quay trái" if flip else "Quay phải"),20,bold=True)
            for k,(spectacles,name) in enumerate(((old,"Kính Tím"),(new,"Kính Dạ Hội"))):
                px = x+k*248
                model.label(sheet,(px,top+35),name,16,model.MUTED)
                region = (280,284,1150,1164) if view=="side" else (320,292,1390,1240)
                chip = model.make_head(view,spectacles[view],**options).crop(region)
                model.panel(sheet, ImageOps.mirror(chip) if flip else chip, (px,top+62,236,246))
        model.label(sheet,(32,top+35),"Ảnh Kính Tím hiện tại",16,model.MUTED)
        reference(sheet,key,(32,top+62,234,246))
    save(sheet,"phoi")


def expressions(old,new):
    sheet = model.board("Kính Dạ Hội  /  Biểu cảm",
                        "SD-11 MB-14 · Cổng A   |   Cùng vị trí gọng trên hai đầu B",
                        (1680,1040))
    for i,(face,title) in enumerate(((None,"Thường"),("blink","Chớp"),("sad","Buồn"),("cry","Khóc"))):
        x = 144+i*376
        model.label(sheet,(x,122),title,23,bold=True)
        model.label(sheet,(x,157),"Kính Tím",16,model.MUTED)
        model.label(sheet,(x+191,157),"Kính Dạ Hội",16,model.MUTED)
        for y, female, hair in ((185,False,"hair_short"),(472,True,"hair_female_default")):
            model.pairing(sheet,old,new,x,y,(179,274),"side",hair=hair,female=female,face=face)
    for y,name in ((305,"Đầu nam"),(597,"Đầu nữ")):
        model.label(sheet,(32,y),name,19,bold=True)
    model.label(sheet,(32,804),"Ảnh Kính Tím hiện tại",19,bold=True)
    for i,(key,name) in enumerate((("normal","Thường"),("cry","Khóc"),("female","Đầu nữ"))):
        x = 305+i*225
        model.label(sheet,(x,783),name,17,model.MUTED)
        reference(sheet,key,(x,815,185,180))
    save(sheet,"bieu-cam")


def zoom_figure(image, bounds, size, factor=4):
    crop = image.crop(tuple(round(n*size[0]/960) for n in bounds))
    return crop.resize((crop.width*factor,crop.height*factor), Image.Resampling.NEAREST)


def small(old,new):
    sheet = model.board("Kính Dạ Hội  /  Cỡ trận trên Bến Mây",
                        "SD-11 MB-14 · Cổng A   |   Khung 1:1 · Chi tiết ×4",
                        (2000,1450))
    for x,name,spectacles in ((32,"Kính Tím hiện tại",old["side"]),
                              (1008,"Kính Dạ Hội",new["side"])):
        model.label(sheet,(x,121),name,23,bold=True)
        for y,size in ((184,(960,540)),(795,(640,360))):
            image,bounds = model.scene(spectacles,size)
            model.label(sheet,(x,y-30),f"{size[0]} × {size[1]} px",18,model.MUTED)
            sheet.alpha_composite(image,(x,y))
            zoom = zoom_figure(image,bounds,size)
            zx,zy = x+706,y+22
            ImageDraw.Draw(sheet).rectangle((zx-4,zy-4,zx+zoom.width+3,zy+zoom.height+28),fill=model.PAPER)
            sheet.alpha_composite(zoom,(zx,zy))
            model.label(sheet,(zx,zy+zoom.height+7),"Chi tiết ×4",15,model.MUTED)
    model.label(sheet,(32,1202),"Ảnh Kính Tím hiện tại · Phi công",19,bold=True)
    reference(sheet,"pilot",(32,1240,194,172))
    model.label(sheet,(430,1202),"Đối chiếu cùng bộ Phi công ở 640 × 360 · Chi tiết ×4",19,bold=True)
    for i,(item,name) in enumerate((("glasses_round","Tròn"),("glasses_lam","Lam"),("glasses_gala","Dạ Hội"))):
        lens_layer = new["side"] if item=="glasses_gala" else integrated_side(item)
        size = (640,360)
        image,bounds = model.scene(lens_layer,size)
        x = 430+i*175
        chip = zoom_figure(image,bounds,size)
        sheet.alpha_composite(chip,(x,1240))
        model.label(sheet,(x,1375),name,17,model.MUTED)
    save(sheet,"nho")


def integrated_side(item):
    entry = model.TABLE["glasses"][item]["side"]
    result = Image.new("RGBA", model.SIZES["side"])
    model.put_head_layer(result,entry)
    return result


def verify_pixels(view, frame, glasses):
    base = model.layer(model.FIT / f"head_{view}.png")
    outside = glasses.getchannel("A").point([255]+[0]*255)
    delta = ImageChops.difference(frame,base)
    assert not any(ImageChops.multiply(channel,outside).getbbox() for channel in delta.split())


def main():
    OUT.mkdir(exist_ok=True)
    old = {view:legacy(view) for view in model.SIZES}
    new = {view:trace(view) for view in model.SIZES}
    for view in model.SIZES:
        full = model.make_head(view,new[view])
        verify_pixels(view,full,new[view])
        full.save(OUT / f"glasses_gala-{view}-ma-no-canh.png",optimize=True)
        fit_board(view,old[view],full)
    layering(old,new)
    expressions(old,new)
    small(old,new)


if __name__ == "__main__":
    main()
