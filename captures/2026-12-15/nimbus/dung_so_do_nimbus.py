"""Sơ đồ minh họa Nimbus DDTank 4.1, bản 2: ba vòng xoay thật (cap1..3.swf).
Hình vẽ là ký hiệu tự dựng để chỉ cấu trúc, chiều và nhịp xoay. KHÔNG phải ảnh gốc."""
import math, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
W, H = 1280, 760
F = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"; FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
f = lambda s, b=False: ImageFont.truetype(FB if b else F, s)
img = Image.new("RGB", (W, H), (22, 26, 38)); d = ImageDraw.Draw(img)
GOLD = (240, 232, 200); GREY = (150, 160, 180)
d.text((40, 20), "Nimbus · vòng tròn xoay sau lưng (DDTank 4.1)", font=f(28, True), fill=GOLD)
d.text((40, 60), "Ký hiệu tự dựng từ số đo trích trong cap1..3.swf. Không phải ảnh gốc, chưa qua cổng duyệt concept.", font=f(16), fill=GREY)

def arrow(dr, cx, cy, r, cw, col):
    a0 = math.radians(-40 if cw else -140)
    for k in range(0, 36):
        t = a0 + (1 if cw else -1) * math.radians(k * 1.6)
        x, y = cx + r * math.cos(t), cy + r * math.sin(t)
        dr.ellipse([x - 2, y - 2, x + 2, y + 2], fill=col)
    t = a0 + (1 if cw else -1) * math.radians(36 * 1.6)
    x, y = cx + r * math.cos(t), cy + r * math.sin(t)
    tx, ty = -math.sin(t) * (1 if cw else -1), math.cos(t) * (1 if cw else -1)
    nx, ny = math.cos(t), math.sin(t)
    dr.polygon([(x + tx * 10, y + ty * 10), (x - tx * 2 + nx * 7, y - ty * 2 + ny * 7), (x - tx * 2 - nx * 7, y - ty * 2 - ny * 7)], fill=col)

def orn_ring(dr, cx, cy, R, col):               # cap1: vành hoa văn xoắn
    dr.ellipse([cx - R, cy - R, cx + R, cy + R], outline=col, width=3)
    dr.ellipse([cx - R * .66, cy - R * .66, cx + R * .66, cy + R * .66], outline=col, width=2)
    for i in range(20):
        t = 2 * math.pi * i / 20; r = R * .83
        x, y = cx + r * math.cos(t), cy + r * math.sin(t); dr.ellipse([x - 4, y - 4, x + 4, y + 4], outline=col, width=2)

def star_circle(dr, cx, cy, R, col):            # cap2: ma pháp trận sao 4 cánh
    dr.ellipse([cx - R, cy - R, cx + R, cy + R], outline=col, width=3)
    dr.ellipse([cx - R * .88, cy - R * .88, cx + R * .88, cy + R * .88], outline=col, width=1)
    for k in range(4):
        t = k * math.pi / 2
        p = [(cx + R * .86 * math.cos(t), cy + R * .86 * math.sin(t)),
             (cx + R * .22 * math.cos(t + .7), cy + R * .22 * math.sin(t + .7)),
             (cx + R * .22 * math.cos(t - .7), cy + R * .22 * math.sin(t - .7))]
        dr.polygon(p, outline=col)
    dr.ellipse([cx - R * .16, cy - R * .16, cx + R * .16, cy + R * .16], outline=col, width=2)

def rune_ring(dr, cx, cy, R, col):              # cap3 lớp ngoài: vòng ký tự rune
    dr.ellipse([cx - R, cy - R, cx + R, cy + R], outline=col, width=3)
    dr.ellipse([cx - R * .72, cy - R * .72, cx + R * .72, cy + R * .72], outline=col, width=2)
    for i in range(18):
        t = 2 * math.pi * i / 18; r = R * .86; x, y = cx + r * math.cos(t), cy + r * math.sin(t)
        dr.line([x - 5 * math.sin(t), y + 5 * math.cos(t), x + 5 * math.sin(t), y - 5 * math.cos(t)], fill=col, width=2)
        dr.line([x, y, x + 5 * math.cos(t), y + 5 * math.sin(t)], fill=col, width=2)

def hexagram(dr, cx, cy, R, col):               # cap3 lớp trong: sao 6 cánh
    for off in (0, math.pi / 3):
        dr.polygon([(cx + R * math.cos(off + k * 2 * math.pi / 3 - math.pi / 2), cy + R * math.sin(off + k * 2 * math.pi / 3 - math.pi / 2)) for k in range(3)], outline=col)
    dr.ellipse([cx - R * .3, cy - R * .3, cx + R * .3, cy + R * .3], outline=col, width=2)

def figure(dr, cx, base, s=1.0):
    c = (205, 205, 215)
    dr.ellipse([cx - 14 * s, base - 118 * s, cx + 14 * s, base - 90 * s], fill=c)
    dr.rounded_rectangle([cx - 20 * s, base - 88 * s, cx + 20 * s, base - 38 * s], 8, fill=c)
    dr.rectangle([cx - 15 * s, base - 40 * s, cx - 3 * s, base], fill=c); dr.rectangle([cx + 3 * s, base - 40 * s, cx + 15 * s, base], fill=c)

# --- trái: ba lớp
d.text((40, 100), "Ba lớp vẽ quanh nhân vật", font=f(20, True), fill=GOLD)
rows = [(140, "① Sau nhân vật: vòng tròn xoay", "CircleLightAsset_<id>  (≈ cap1..3.swf)",
         "id = 2 số cuối Nimbus = mốc VŨ KHÍ (loại 7, 27).\nThêm vào đáy container: sau người, z-index 50 trên web.\nXoay liên tục, vòng tròn đứng thẳng nhìn từ trước."),
        (330, "② Nhân vật", "ShowCharacter", "Chỉ vẽ hiệu ứng khi đứng yên (STAND)."),
        (470, "③ Trước nhân vật: ánh sáng ở chân", "SinpleLightAsset_<id>   (sinplelight/1..3.swf)",
         "id = Nimbus ÷ 100 = mốc MŨ + ÁO (loại 1, 5), vị trí y+126.\n1.swf: quầng phát sáng + ellipse mảnh + sao lấp lánh.\n2.swf, 3.swf là vector, chưa trích được hình.")]
cx = 215
layer = Image.new("RGBA", (W, H), (0, 0, 0, 0)); ld = ImageDraw.Draw(layer)
star_circle(ld, cx, 235, 92, (150, 120, 255, 230)); arrow(ld, cx, 235, 100, True, (150, 120, 255, 255))
img.paste(layer, (0, 0), layer); d = ImageDraw.Draw(img)
figure(d, cx, 300); figure(d, cx, 440); figure(d, cx, 590)
layer = Image.new("RGBA", (W, H), (0, 0, 0, 0)); ld = ImageDraw.Draw(layer)
for i in range(14):
    w = 38 + i * 2; ld.ellipse([cx - w, 585 - i * 2 - 12, cx + w, 585 - i * 2 + 12], fill=(255, 225, 90, 14))
ld.ellipse([cx - 40, 578, cx + 40, 596], outline=(255, 255, 255, 230), width=2)
layer = layer.filter(ImageFilter.GaussianBlur(1.2)); img.paste(layer, (0, 0), layer); d = ImageDraw.Draw(img)
for y, t1, t2, t3 in rows:
    d.text((370, y), t1, font=f(19, True), fill=GOLD); d.text((370, y + 28), t2, font=f(14, True), fill=(150, 200, 255))
    d.multiline_text((370, y + 52), t3, font=f(14), fill=(200, 205, 215), spacing=4)

# --- phải: ba vòng thật
d.text((800, 100), "Ba vòng xoay có hình thật (cap1..3.swf)", font=f(20, True), fill=GOLD)
specs = [("cap1 · vành hoa văn xoắn", (255, 190, 90), "122² · 12 fps · 262 khung · ≈22 s", "Thuận chiều kim đồng hồ, 1,4°/khung", "1 lớp", orn_ring),
         ("cap2 · ma pháp trận 4 cánh", (150, 120, 255), "134² · 12 fps · 171 khung · ≈14 s", "Thuận chiều kim đồng hồ, 2,1°/khung", "1 lớp", star_circle),
         ("cap3 · rune + sao 6 cánh", (255, 90, 90), "136²+101² · 25 fps · 231 khung · ≈9 s", "2 lớp NGƯỢC chiều, 1,5°/khung", "2 lớp", None)]
for i, (nm, col, a, b, c, fn) in enumerate(specs):
    y0 = 140 + i * 170; d.rounded_rectangle([800, y0, 1250, y0 + 156], 10, fill=(34, 40, 58), outline=col, width=2)
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0)); ld = ImageDraw.Draw(layer); ccx, ccy = 880, y0 + 78
    if fn: fn(ld, ccx, ccy, 60, col + (240,)); arrow(ld, ccx, ccy, 68, True, col + (255,))
    else:
        rune_ring(ld, ccx, ccy, 62, col + (240,)); arrow(ld, ccx, ccy, 70, False, col + (255,))
        hexagram(ld, ccx, ccy, 36, (255, 200, 120, 240)); arrow(ld, ccx, ccy, 26, True, (255, 200, 120, 255))
    img.paste(layer, (0, 0), layer); d = ImageDraw.Draw(img)
    d.text((970, y0 + 14), nm, font=f(17, True), fill=col); d.text((970, y0 + 46), a, font=f(13), fill=(220, 224, 235))
    d.text((970, y0 + 70), b, font=f(13), fill=(220, 224, 235)); d.text((970, y0 + 94), "Số lớp: " + c, font=f(14), fill=(220, 224, 235))
    d.text((970, y0 + 118), "Mốc " + str(i + 1) + (" (suy ra từ thứ tự)"), font=f(13), fill=GREY)
d.text((800, 660), "Mốc 4 và 5 (+15, dát vàng): không có hình trong repo.", font=f(14), fill=GREY)
d.text((800, 682), "Mũi tên = chiều xoay. Màu và hoa văn chỉ là ký hiệu.", font=f(14), fill=GREY)
d.text((40, 725), "Nguồn: DDTank41 @7fcb552 · GameAdmin/Images/gunny/{bg-circle,sinplelight}/ · character.css div.bg-circle · Game.Server/GameUtils/PlayerEquipInventory.cs GetUserNimbus", font=f(12), fill=(130, 140, 160))
img.save(sys.argv[1] if len(sys.argv) > 1 else "nimbus-so-do.png")
