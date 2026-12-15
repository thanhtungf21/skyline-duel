"""Đổi màu concept Nimbus v3 sang ba mốc lam (+4..7), lá (+8..11), đỏ (+12) và ghép thử vào khung avatar thật."""
import importlib.util, json
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
V3 = HERE.parent / "out-v3-concept"
NEN = HERE.parent / "out" / "concept" / "anh-nen"
spec = importlib.util.spec_from_file_location("vfx", V3 / "ve-vfx.py")
vfx = importlib.util.module_from_spec(spec); spec.loader.exec_module(vfx)
FULL_TO_RING = vfx.SIZE / (2 * vfx.RADIUS)

LAM = ((15, 164, 255), (215, 251, 255))
LA = ((40, 225, 70), (228, 255, 226))
DO = ((255, 38, 52), (255, 228, 228))
# (tên, màu, đường kính theo chiều cao, [(chỉ số v3 tier, chỉ số layer)])
PA = [
    ("Lam +4..+7 · vành văn tự bản rộng ×2 (v3 mốc 1)", LAM, 1.13, [(0, 0)]),
    ("Lá +8..+11 · A: vòng đôi sao tám cánh (v3 mốc 2)", LA, 1.17, [(1, 0)]),
    ("Lá +8..+11 · B: kinh tuyến ba lớp (v3 mốc 4)", LA, 1.21, [(3, 0), (3, 1), (3, 2)]),
    ("Đỏ +12 · A: vành chữ + ấn lục giác (v3 mốc 3)", DO, 1.21, [(2, 0), (2, 1)]),
    ("Đỏ +12 · B: bốn lớp hào quang (v3 mốc 5)", DO, 1.29, [(4, 0), (4, 1), (4, 2), (4, 3)]),
]
pairs = [(ti, li) for ti, t in enumerate(vfx.TIERS) for li in range(len(t.layers))]
draw_of = dict(zip(pairs, vfx.DRAWINGS))
from math import pi, tau

def draw_tide_wide(e):
    """Mốc lam: vành văn tự v3 nhưng bản rộng gấp đôi (hai hàng chữ, viền trong lùi vào)."""
    e.rings((839, 5.0, .92), (820, 2.2, .44), (548, 4, .73), (523, 2, .40))
    e.glyph_band(762, 56, 64, 851)
    e.rings((700, 2.4, .55))
    e.dots(686, 120, 2.0, .45)
    e.glyph_band(625, 46, 64, 377, tau / 92)
    e.dots(558, 90, 2.3, .55)
    e.dots(531, 64, 1.7, .39, .013)
    e.ticks(830, 144, 24)
    e.diamonds(803, 14, 11, .08, .56)
    e.diamonds(700, 8, 13, tau / 16, .62)
    for a in range(4):
        e.flare(*polar(840, pi / 4 + a * pi / 2), 29, a * pi / 2, .79)

polar = vfx.polar
draw_of[(0, 0)] = draw_tide_wide
masks = {}

def layer_img(key, color, side, tier_no):
    if key not in masks:
        e = vfx.Etching(); draw_of[key](e); masks[key] = e.mask()
    img = vfx.radiance(masks[key], color[1], color[0], tier_no)
    lay = vfx.TIERS[key[0]].layers[key[1]]
    img = img.rotate(-lay.phase, resample=Image.Resampling.BICUBIC)
    d = max(1, round(side * lay.size))
    return img.resize((d, d), Image.Resampling.LANCZOS), lay.exposure

# Trên nền sáng: lá và đỏ dùng màu đậm hơn, thêm lớp viền tối mờ phía dưới để nét nổi.
# (màu nét trên nền sáng, màu viền tối, độ đậm viền tối, hệ số alpha)
LIGHT = {
    "la": (((10, 170, 45), (120, 240, 120)), (0, 55, 12), .55, 1.7),
    "do": (((215, 10, 25), (255, 95, 85)), (22, 0, 2), .80, 1.7),
}

def to_rgba(im, gain=1.35):
    """Ảnh cộng sáng nền đen → RGBA trộn thường: alpha = kênh sáng nhất, màu chia lại theo alpha."""
    from PIL import ImageMath
    r, g, b = im.split()
    a = ImageChops.lighter(ImageChops.lighter(r, g), b)
    ev = getattr(ImageMath, "unsafe_eval", ImageMath.eval)
    chans = [ev("convert(min(c * 255 / max(a, 1), 255), 'L')", c=c, a=a) for c in (r, g, b)]
    out = Image.merge("RGB", chans)
    # gain > 1.5: cắt quầng mờ (giá trị thấp), giữ nét đậm
    if gain > 1.5:
        out.putalpha(a.point(lambda v: min(255, max(0, round((v - 45) * gain * 1.3)))))
    else:
        out.putalpha(a.point(lambda v: min(255, round(v * gain))))
    return out

def disc(base, center, diameter, color, keys, tier_no, mode="add", light=None):
    side = round(diameter * FULL_TO_RING)
    gain_a, dark = 1.35, None
    if mode == "normal" and light:
        color, dark_col, dark_k, gain_a = light
        dark = (dark_col, dark_k)
    for k in keys:
        im, gain = layer_img(k, color, side, tier_no)
        if gain != 1: im = im.point(lambda v: min(255, round(v * gain)))
        pos = (round(center[0] - im.width / 2), round(center[1] - im.height / 2))
        if mode == "add":
            layer = Image.new("RGB", base.size); layer.paste(im, pos)
            base = ImageChops.add(base, layer)
        else:
            rgba = to_rgba(im, gain_a)
            base = base.convert("RGBA")
            if dark:
                from PIL import ImageFilter
                a = rgba.getchannel("A").filter(ImageFilter.MaxFilter(3))
                a = a.filter(ImageFilter.GaussianBlur(max(.8, im.width * .0025)))
                a = a.point(lambda v: min(255, round(v * dark[1] * 1.6)))
                sh = Image.new("RGBA", im.size, dark[0] + (0,)); sh.putalpha(a)
                layer = Image.new("RGBA", base.size); layer.paste(sh, pos)
                base = Image.alpha_composite(base, layer)
            layer = Image.new("RGBA", base.size); layer.paste(rgba, pos)
            base = Image.alpha_composite(base, layer).convert("RGB")
    return base

BOTTOM, TOP = .10, .15
STYLE = ["lam", "la", "la", "do", "do"]

def visible(color, keys, tier_no):
    """Tỉ lệ bề cao phần nhìn thấy của vòng (alpha > 25) so với đường kính danh nghĩa."""
    d = 400; im = disc(Image.new("RGB", (900, 900)), (450, 450), d, color, keys, tier_no)
    box = to_rgba(im).getchannel("A").point(lambda v: 255 if v > 25 else 0).getbbox()
    return (box[3] - box[1]) / d

reach = [visible(c, k, 1 + (i > 0) + (i > 2)) for i, (_, c, _, k) in enumerate(PA)]
print("reach", [round(r, 3) for r in reach])
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
geo = json.loads((NEN / "so-do.json").read_text())
SCREENS = ["tui", "nhan-vat", "ghe-nho"]
CELL, ZOOM = 520, 2
W = 40 + CELL * (1 + len(SCREENS)) + 20 * len(SCREENS)
H = 80 + len(PA) * (CELL + 60)
sheet = Image.new("RGB", (W, H), (17, 24, 34)); dr = ImageDraw.Draw(sheet)
dr.text((20, 20), "Nimbus v3 đổi màu theo ba mốc · ô 1 nền đen, ô 2–4 ghép khung avatar thật phóng 2× (đáy vòng trên chân 10%, đỉnh trên đầu 15%, lam bản rộng ×2; lá, đỏ đậm màu + viền tối)", fill=(240, 240, 240), font=font)
for row, (name, color, dia, keys) in enumerate(PA):
    tier_no = 1 + (row > 0) + (row > 2)
    y = 80 + row * (CELL + 60)
    dr.text((20, y), name, fill=tuple(color[0]), font=font)
    black = disc(Image.new("RGB", (CELL, CELL)), (CELL / 2, CELL / 2), CELL * .86 / max(1.0, 1.0), color, keys, tier_no)
    sheet.paste(black, (20, y + 34))
    for i, s in enumerate(SCREENS):
        g = geo[s]; h = 50 * g["scale"]; feet = g["feet"]
        bg = Image.open(NEN / f"{s}-nen.png").convert("RGB")
        av = Image.open(NEN / f"{s}-avatar.png")
        top = av.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()[1]
        hh = feet[1] - top
        want = hh * (1 - BOTTOM + TOP)
        comp = disc(bg, (feet[0], feet[1] - BOTTOM * hh - want / 2), want / reach[row], color, keys, tier_no, "normal", LIGHT.get(STYLE[row]))
        comp.paste(av, (0, 0), av)
        fx, fy, fw, fh = g["frame"]
        cx, cy = fx + fw / 2, fy + fh / 2
        half = CELL / ZOOM / 2
        crop = comp.crop((round(cx - half), round(cy - half), round(cx + half), round(cy + half)))
        sheet.paste(crop.resize((CELL, CELL), Image.Resampling.LANCZOS), (40 + CELL * (i + 1) + 20 * i, y + 34))
        dr.text((40 + CELL * (i + 1) + 20 * i, y + 34 + CELL + 2), s, fill=(170, 180, 195), font=small)
sheet.save(HERE / "v3-ba-moc-3.png", optimize=True)
print("ok", sheet.size)
