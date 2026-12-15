"""Dựng tờ duyệt và mã hóa GIF từ ảnh Godot. Python 3 + Pillow."""
from functools import lru_cache
from pathlib import Path
from statistics import median
import argparse
import json
import math

from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageOps, ImageStat

OUT = Path(__file__).resolve().parent
ROOT = next(p for p in OUT.parents if (p/"project.godot").exists())
PAGES = {
    "tui": "Túi", "nhan-vat": "Thẻ Nhân vật", "cua-hang": "Cửa hàng",
    "ghe-lon": "Ghế lớn · Trận đơn", "ghe-nho": "Ghế nhỏ · Khiêu chiến",
}
LEVELS = (5, 9, 12)
STAGES = ("Lam", "Lá", "Đỏ")
TINT = ("#79cbff", "#a3ed9a", "#ff8991")
LABEL = "#ebf2fa"
SECONDARY = "#b9c8da"
BASE = "#141d2a"
TILE = "#202c3d"
KINDS = (("nimbus_lam",), ("nimbus_la",), ("nimbus_do_vanh","nimbus_do_an"))
NEAREST = Image.Resampling.NEAREST
LANCZOS = Image.Resampling.LANCZOS
BICUBIC = Image.Resampling.BICUBIC


def read(name):
    return json.loads((OUT/name).read_text())


@lru_cache(maxsize=16)
def font(size, bold=False):
    return ImageFont.truetype(f"/usr/share/fonts/truetype/crosextra/Carlito-{'Bold' if bold else 'Regular'}.ttf", size)


def label(image, xy, text, size=20, color=LABEL, bold=False):
    ImageDraw.Draw(image).text(xy, text, fill=color, font=font(size,bold))


def sheet(size, title, desc):
    im = Image.new("RGB", size, BASE)
    label(im, (24,12), title, 32, bold=True)
    label(im, (24,51), desc, 19, SECONDARY)
    return im


def pixel_rect(rect):
    x,y,w,h = rect
    return round(x),round(y),round(x+w),round(y+h)


def photo(key):
    return Image.open(OUT/"man-that"/f"{key}.png").convert("RGB")


def crop_from_center(info, w, h):
    x,y = info["center"]
    return round(x-w/2), round(y-h/2), round(x+w/2), round(y+h/2)


def actual_sheet(data):
    panel = sheet((1590, 4880), "Nimbus cổng B · màn Godot hiện hành",
                  "Ba cấp giả lập +5 / +9 / +12. Mỗi cặp là vùng khung ở 1:1 và cùng vùng phóng 2×.")
    for row,(width,kind) in enumerate((w,k) for w in (960,640) for k in PAGES):
        prefix = f"{kind}-{width}"
        info = data[f"{prefix}-5"]
        x,y,w,h = info["frame"]
        extra = 6 if kind in ("tui","cua-hang") else 3
        cx,cy = info["center"]
        cw = min(165, round(w+extra*2))
        ch = min(184, round(h+extra*2))
        box = crop_from_center(info, cw, ch)
        y = 90 + row*474
        label(panel,(24,y),f"{PAGES[kind]} · {width}×{width*9//16} · D {info['d']:.1f} px",23,bold=True)
        for i,level in enumerate(LEVELS):
            x = 24 + i*518
            label(panel,(x,y+32),f"{STAGES[i]} +{level}  ·  1× / 2×",18,TINT[i],True)
            im = photo(f"{prefix}-{level}").crop(box)
            panel.paste(im,(x,y+61))
            panel.paste(im.resize((im.width*2,im.height*2),NEAREST),(x+cw+7,y+61))
    panel.save(OUT/"tren-man-that.png",optimize=True)


def slot_sheet():
    im = sheet((1050,514),"Viền ô Vũ khí đang đeo", "Cùng món và cấp, giữ kiểu viền hiện hành. Mỗi cặp là 52×52 và 104×104.")
    for j,(key,title) in enumerate((("cu","Giữ vàng, tím, đỏ"),("moi","Đổi sang lam, lá, đỏ Nimbus"))):
        y = 87+j*200
        label(im,(24,y),title,22,bold=True)
        for i,level in enumerate(LEVELS):
            x = 25+i*340
            label(im,(x,y+33),f"+{level}",20,TINT[i],True)
            slot = Image.open(OUT/f"slot-{key}-{level}.png")
            im.paste(slot,(x+53,y+37))
            im.paste(slot.resize((104,104),NEAREST),(x+118,y+37))
    im.save(OUT/"vien-o-tui.png",optimize=True)


def breathing_sheet(data):
    title = "Nhịp thở tùy chọn · Nimbus đỏ"
    im = sheet((916,480),title,"Cùng ảnh Godot, cùng góc quay. Tại t = 0, độ đậm lần lượt là 100% và 92%.")
    box = crop_from_center(data["tui-960-12"],160,174)
    for i,(key,title) in enumerate((("tat","Tắt thở · 100%"),("bat","Bật thở · 84–100%, chu kỳ 2,5 s"))):
        x = 25+i*454
        label(im,(x,88),title,20,bold=True)
        crop = Image.open(OUT/f"tho-{key}.png").crop(box)
        im.paste(crop.resize((320,348),NEAREST),(x,121))
    im.save(OUT/"tho.png",optimize=True)


def compare_sheet(data):
    approved = Image.open(ROOT/"screenshots/sd-11/nimbus/v3-ba-moc-duyet.png").convert("RGB")
    sourcegeo = json.loads((OUT.parent/"concept/anh-nen/so-do.json").read_text())
    im = sheet((1240,1390),"Concept đã duyệt và bản Godot",
               "Cùng ngăn Túi, cùng vùng tọa độ, phóng 2×. Vòng đánh dấu tâm và đỉnh, các dòng dưới là ghi chú.")
    label(im,(28,89),"Concept · ảnh duyệt cổng A",22,bold=True)
    label(im,(449,89),"Godot · bản cổng B",22,bold=True)
    notes = (
        ("Lam giữ xanh trong, không viền tối.","Hai hàng rune dịu nhẹ khi lọc mipmap."),
        ("Lá giữ vòng đôi, sao và mắt ở tâm.","Viền tối rõ hơn tại một vài chấm nhỏ."),
        ("Đỏ giữ viền tối và ấn lục giác 0,73.","Độ đậm thay đổi nhẹ ở phần nối viền/rune."),
    )
    measurements = []
    for i,(source_row,level) in enumerate(zip((0,1,3),LEVELS)):
        info = data[f"tui-960-{level}"]
        frame = sourcegeo["tui"]["frame"]
        middle = (frame[0]+frame[2]/2,frame[1]+frame[3]/2)
        wc,hc = 174,166
        wx,wy = round(middle[0]-wc/2),round(middle[1]-hc/2)
        source_x = 560 + round((wx - round(middle[0]-130))*2)
        source_y = 114 + source_row*580 + round((wy - round(middle[1]-130))*2)
        before = approved.crop((source_x,source_y,source_x+2*wc,source_y+2*hc))
        after = photo(f"tui-960-{level}").crop((wx,wy,wx+wc,wy+hc)).resize((2*wc,2*hc),NEAREST)
        old = sourcegeo["tui"]
        avatar = Image.open(OUT.parent/"concept/anh-nen/tui-avatar.png")
        h_concept = old["feet"][1]-avatar.getchannel("A").point(lambda v:255 if v>40 else 0).getbbox()[1]
        old_d = 1.05*h_concept
        old_center = old["feet"][1]-.625*h_concept
        measure = {"tier":i+1,"concept_d":old_d,"godot_d":info["d"],
                   "concept_center":old_center,"godot_center":info["center"][1]}
        measurements.append(measure)
        y = 126+i*416
        label(im,(28,y),f"{STAGES[i]} +{level}",21,TINT[i],True)
        before_x, after_x = 28, 449
        im.paste(before,(before_x,y+30))
        im.paste(after,(after_x,y+30))
        for x,cy,d in [(before_x,old_center,old_d),(after_x,info["center"][1],info["d"])]:
            pivot = (x + round((info["center"][0]-wx)*2), y+30+round((cy-wy)*2))
            peak = (pivot[0], round(pivot[1]-d))
            pen = ImageDraw.Draw(im)
            pen.line((pivot[0]-4,pivot[1],pivot[0]+4,pivot[1]),fill="#f9f9ff",width=1)
            pen.line((peak[0]-8,peak[1],peak[0]+8,peak[1]),fill="#f9f9ff",width=2)
        label(im,(835,y+65),notes[i][0],20,TINT[i],True)
        label(im,(835,y+100),notes[i][1],18,SECONDARY)
        label(im,(835,y+151),f"D {old_d:.1f} → {info['d']:.1f} px",19)
        label(im,(835,y+182),f"Tâm y {old_center:.1f} → {info['center'][1]:.1f} px",19)
        label(im,(835,y+220),"Vạch ngang ở mép trên vùng đo.",16,SECONDARY)
    im.save(OUT/"so-sanh-concept.png",optimize=True)
    return measurements


@lru_cache(maxsize=128)
def level_rasters(tier, side, resolution):
    suffix = "_256" if resolution == 256 else ""
    images = []
    for name in KINDS[tier]:
        image = Image.open(OUT/"texture"/f"{name}{suffix}.png").getchannel("A")
        images.append(image.resize((side,side),LANCZOS))
    return images


def ring_metrics(meta, tier, ratios):
    d = meta["d"]
    resolution = "256" if d < 180 else "512"
    side = round(d/ratios[resolution]["tier_visible_ratio"][tier])
    alpha = level_rasters(tier,side,int(resolution))
    lx,ly = (round(c-side/2) for c in meta["center"])
    frame = pixel_rect(meta["frame"])
    tag = pixel_rect(meta["tag"]) if meta["tag"] else None
    overflow = [0,0,0,0]
    touched = 0
    edge = [math.inf,math.inf,-math.inf,-math.inf]
    for degree in range(0,360,5):
        cover = alpha[0].rotate(degree if tier == 2 else -degree,BICUBIC)
        if tier == 2:
            inner = alpha[1].rotate(-degree,BICUBIC)
            cover = ImageOps.invert(ImageChops.multiply(ImageOps.invert(cover),ImageOps.invert(inner)))
        cut = cover.point(lambda v:255 if v>25 else 0)
        x0,y0,x1,y1 = cut.getbbox()
        coords = (lx+x0,ly+y0,lx+x1,ly+y1)
        px = (frame[0]-coords[0],frame[1]-coords[1],coords[2]-frame[2],coords[3]-frame[3])
        edge = [min(edge[0],coords[0]),min(edge[1],coords[1]),max(edge[2],coords[2]),max(edge[3],coords[3])]
        overflow = [max(v,q) for v,q in zip(overflow,px)]
        if tag is not None:
            cropped = cut.crop((tag[0]-lx,tag[1]-ly,tag[2]-lx,tag[3]-ly))
            touched = max(touched,cropped.histogram()[255])
    return {"overflow_px":overflow,"tag_overlap_px2":touched,"rotation_bounds":edge,"lod":int(resolution)}


def annotated(key, data):
    im = photo(key)
    info = data[key]
    cx,cy = info["center"]
    radius = info["d"]/2
    pen = ImageDraw.Draw(im)
    pen.rectangle(pixel_rect(info["frame"]),outline="#0d75e2",width=1)
    pen.ellipse((cx-radius,cy-radius,cx+radius,cy+radius),outline="#f5a840",width=1)
    if info["tag"]:
        pen.rectangle(pixel_rect(info["tag"]),outline="#a842d3",width=1)
    return im.crop(crop_from_center(info,178,199))


def fit_sheet(data, ratios):
    measured = {}
    for key,meta in data.items():
        if key.endswith("gif"):
            continue
        level = int(meta["level"])
        measured[key] = ring_metrics(meta,LEVELS.index(level),ratios)
    im = sheet((1490,1520),"Vòng có vừa khung?",
               "Lam: mép khung · cam: D nhìn thấy · tím: nhãn Chủ phòng · số vượt là lớn nhất trong cả chu kỳ.")
    for i,kind in enumerate(PAGES):
        y = 90+i*276
        label(im,(24,y),PAGES[kind],22,bold=True)
        for j,(width,opt) in enumerate(((960,""),(960,"-vua"),(640,""),(640,"-vua"))):
            if opt and not kind.startswith("ghe"):
                continue
            key = f"{kind}-{width}-12{opt}"
            x = 24 + j*366
            label(im,(x,y+28),f"{width} · {'căn theo thẻ thật' if opt else 'khung hiện hành'}",18,SECONDARY)
            im.paste(annotated(key,data),(x,y+54))
            group = [measured[f"{kind}-{width}-{n}{opt}"] for n in LEVELS]
            overflow = max(max(v["overflow_px"]) for v in group)
            overlap = max(v["tag_overlap_px2"] for v in group)
            label(im,(x+187,y+79),f"D {data[key]['d']:.1f} px",18,bold=True)
            label(im,(x+187,y+110),f"Vượt tối đa {overflow} px",17,"#ffbf8a" if overflow else "#abea97")
            if kind.startswith("ghe"):
                label(im,(x+187,y+137),f"Giao nhãn {overlap} px²",17,"#ffbf8a" if overlap else "#abea97")
    im.save(OUT/"vua-khung.png",optimize=True)
    return measured


def rotation_metrics():
    rows = []
    for tier,part,expected in ((1,0,360/22),(2,0,360/14),(3,0,-40),(3,1,40)):
        imgs = [Image.open(OUT/"kiem-quay"/f"{tier}-{part}-{t}.png").getchannel("A") for t in (0,1)]
        box = (20,20,272,272)
        ref = imgs[1].crop(box)
        def error(angle):
            candidate = imgs[0].rotate(-angle,BICUBIC).crop(box)
            return ImageStat.Stat(ImageChops.difference(candidate, ref)).mean[0]
        # Search the signed neighborhood and both opposed senses. The space includes
        # equivalent orientations only for truly rotationally symmetric texels.
        candidates = {round(expected + i*.1,2) for i in range(-45,46)}
        candidates |= {round(-expected + i*.1,2) for i in range(-45,46)}
        got = min(candidates,key=error)
        rows.append({"tier":tier,"part":part,"expected_deg_at_1s":round(expected,3),
                     "measured_deg_at_1s":got,"error_deg":round(abs(got-expected),3)})
    return rows


def motion_gifs(data):
    directory = OUT/"chuyen-dong"
    directory.mkdir(exist_ok=True)
    validated = {}
    for kind in ("tui","ghe-nho"):
        for level in LEVELS:
            stem = f"{kind}-{level}"
            frame_paths = sorted((OUT/"khung-gif"/stem).glob("*.png"))
            expected = data[f"{stem}-gif"]["count"]
            assert len(frame_paths)==expected, stem
            # Only palette conversion and GIF packaging. These are Godot pixels.
            images = [Image.open(p).convert("RGB") for p in frame_paths]
            w,h = images[0].size
            palette_src = Image.new("RGB",(w*4,h*3))
            for i in range(12):
                palette_src.paste(images[round((expected-1)*i/11)],((i%4)*w,(i//4)*h))
            palette = palette_src.quantize(colors=256)
            frames = [im.quantize(palette=palette,dither=Image.Dither.NONE) for im in images]
            filename = directory/f"{stem}.gif"
            frames[0].save(filename,save_all=True,append_images=frames[1:],loop=0,
                           duration=[30,40,30]*(expected//3),disposal=1,optimize=False)
            gif = Image.open(filename)
            encoded = []
            for frame in range(gif.n_frames):
                gif.seek(frame)
                encoded.append(gif.info["duration"])
            assert sum(encoded)==1000*expected//30
            assert gif.n_frames == expected
            validated[stem] = {"frames":gif.n_frames,"milliseconds":sum(encoded),"pix":gif.size}
    return validated


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--with-gif",action="store_true")
    args = parser.parse_args()
    data = read("so-do-man.json")
    ratios = read("texture/ti-le.json")
    actual_sheet(data)
    slot_sheet()
    breathing_sheet(data)
    comparison = compare_sheet(data)
    fits = fit_sheet(data,ratios)
    rotation = rotation_metrics()
    result = {"compared":comparison,"fits":fits,"rotation":rotation}
    if args.with_gif:
        result["gif"] = motion_gifs(data)
    (OUT/"ket-qua-kiem.json").write_text(json.dumps(result,ensure_ascii=False,indent=2))
    print("Rotation check:",rotation)


if __name__=="__main__":
    main()
