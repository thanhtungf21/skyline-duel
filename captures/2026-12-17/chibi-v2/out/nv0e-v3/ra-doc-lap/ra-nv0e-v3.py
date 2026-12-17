"""Rà cổng A NV0e: ghép lại các lớp, so NV0d, tờ từng lớp, đầu trọc, tách tóc."""
import sys
from PIL import Image, ImageChops, ImageDraw
R = "out/nv0e-v3/"; D = "out/nv0d/"; O = "out/nv0e-v3/ra-doc-lap/"
DEFAULT = {"nam": (255, 159, 15), "nu": (6, 245, 224)}
ORDER = ["toc-sau", "than-NV0d", "dau-tron", "mieng-ma", "mat-trang", "mat-trong", "mat-sang", "long-may", "toc-truoc"]
SRC = {"nam": "chinh-dien-nam-ao-phong.png", "nu": "chinh-dien-nu.png"}
def L(n): return Image.open(n).convert("RGBA")
def checker(w, h, s=24):
    im = Image.new("RGBA", (w, h), (235, 235, 235, 255)); d = ImageDraw.Draw(im)
    for y in range(0, h, s):
        for x in range((y // s % 2) * s, w, 2 * s): d.rectangle([x, y, x + s - 1, y + s - 1], fill=(205, 205, 205, 255))
    return im
def on(bg, im): b = bg.copy(); b.alpha_composite(im); return b
rep = []
for g in ("nam", "nu"):
    layers = {n: L(f"{R}{n}-{g}.png") for n in ORDER}
    src = L(D + SRC[g]); given = L(f"{R}ghep-lai-{g}.png")
    # nhuộm tròng: tìm màu nhân khớp NV0d nhất (bình phương tối thiểu từng kênh)
    ir = layers["mat-trong"]; gpx = ir.getchannel("R").load(); ap = ir.getchannel("A").load(); sp = src.load()
    num = [0, 0, 0]; den = 0
    for y in range(480, 640):
        for x in range(420, 780):
            if ap[x, y] == 255:
                gv = gpx[x, y]; den += gv * gv
                for c in range(3): num[c] += sp[x, y][c] * gv
    col = tuple(min(255, round(255 * n / den)) for n in num)
    rep.append(f"{g} màu nhân ước lượng: #%02X%02X%02X" % col)
    if "--mau-mac-dinh" in sys.argv:
        col = DEFAULT[g]
        rep.append(f"{g} màu nhân V3: #%02X%02X%02X" % col)
    r_, a_ = ir.getchannel("R"), ir.getchannel("A")
    layers["mat-trong"] = Image.merge("RGBA", tuple(r_.point(lambda v, k=k: round(v * k / 255)) for k in col) + (a_,))
    comp = Image.new("RGBA", (1200, 1800))
    for n in ORDER: comp.alpha_composite(layers[n])
    if "--mau-mac-dinh" in sys.argv:
        assert comp.tobytes() == given.tobytes(), g
    for name, a in (("tự ghép", comp), ("ghep-lai Codex", given)):
        diff = ImageChops.difference(on(Image.new("RGBA", a.size, (255,255,255,255)), a), on(Image.new("RGBA", a.size, (255,255,255,255)), src)).convert("L")
        hist = diff.histogram(); n10 = sum(hist[10:]); n40 = sum(hist[40:])
        bb = diff.point(lambda v: 255 if v >= 40 else 0).getbbox()
        rep.append(f"{g} {name} vs NV0d: px lệch>=10: {n10}, >=40: {n40}, bbox>=40: {bb}")
    # head crop compare
    box = (300, 120, 900, 780)
    w, h = box[2] - box[0], box[3] - box[1]
    sheet = Image.new("RGBA", (w * 3, h), (255, 255, 255, 255))
    bgc = checker(w, h)
    sheet.paste(on(Image.new("RGBA",(w,h),(255,255,255,255)), src.crop(box)), (0, 0))
    sheet.paste(on(Image.new("RGBA",(w,h),(255,255,255,255)), comp.crop(box)), (w, 0))
    dd = ImageChops.difference(on(Image.new("RGBA",(1200,1800),(255,255,255,255)), comp), on(Image.new("RGBA",(1200,1800),(255,255,255,255)), src)).convert("L").crop(box).point(lambda v: min(255, v * 4))
    sheet.paste(Image.merge("RGBA", (dd, dd, dd, Image.new("L", dd.size, 255))), (2 * w, 0))
    sheet.convert("RGB").save(f"{O}so-ghep-{g}.png")
    # each layer on checker (head crop)
    names = ["dau-tron", "mieng-ma", "mat-trang", "mat-trong", "mat-sang", "long-may", "toc-sau", "toc-truoc"]
    t = Image.new("RGBA", (w * 4, h * 2), (255, 255, 255, 255)); dr = ImageDraw.Draw(t)
    for i, n in enumerate(names):
        x, y = (i % 4) * w, (i // 4) * h
        t.paste(on(bgc, layers[n].crop(box)), (x, y)); dr.text((x + 8, y + 8), n, fill=(200, 0, 0, 255))
    t.convert("RGB").save(f"{O}tung-lop-{g}.png")
    # bald head + body, hair-front only, hair-back only with head, and hair split colored
    bald = Image.new("RGBA", (1200, 1800))
    for n in ["than-NV0d", "dau-tron", "mieng-ma", "mat-trang", "mat-trong", "mat-sang", "long-may"]: bald.alpha_composite(layers[n])
    split = bald.copy()
    tint_b = Image.new("RGBA", (1200, 1800), (40, 90, 255, 0)); a = layers["toc-sau"].getchannel("A").point(lambda v: v * 0.7)
    tint_b.putalpha(a); tint_f = Image.new("RGBA", (1200, 1800), (255, 60, 40, 0)); tint_f.putalpha(layers["toc-truoc"].getchannel("A").point(lambda v: v * 0.7))
    s2 = Image.new("RGBA", (1200, 1800)); s2.alpha_composite(tint_b); s2.alpha_composite(bald); s2.alpha_composite(tint_f)
    box2 = (250, 100, 950, 1000); w2, h2 = 700, 900
    out = Image.new("RGB", (w2 * 2, h2), "white")
    out.paste(on(checker(w2, h2), bald.crop(box2)).convert("RGB"), (0, 0))
    out.paste(on(checker(w2, h2), s2.crop(box2)).convert("RGB"), (w2, 0))
    out.save(f"{O}troc-va-tach-toc-{g}.png")
print("\n".join(rep))
