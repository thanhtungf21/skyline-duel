"""Tách lớp tóc bob từ ảnh đã căn về ma-nơ-canh.
1. Hạt: điểm nâu tóc, chỉ giữ khối liền với đỉnh đầu (bỏ tròng mắt nâu rời).
2. Vùng tóc: đóng lỗ (vệt bóng) rồi nới bằng bề dày viền; bỏ điểm màu da.
3. Tai: tô loang trong đầu gốc từ giữa tai tới viền navy, nới bằng bề dày viền, xóa khỏi lớp tóc
   (tóc đi sau tai). Vùng 'tai' của fit.json là hình chữ nhật nên không dùng để cắt."""
import sys
from PIL import Image, ImageChops, ImageFilter, ImageDraw
aligned_p, base_p, out_p = sys.argv[1:4]; ear_args = sys.argv[4:]  # 'x,y' tô loang từ giữa tai; 'e:x0,y0,x1,y1' elip bao tai (tai hình chữ C hở)
im = Image.open(aligned_p).convert('RGBA'); base = Image.open(base_p).convert('RGBA')
W, H = im.size; K = 4; sw, sh = W // K, H // K
th = lambda ch, f: ch.point(lambda v: 255 if f(v) else 0)
mul = ImageChops.multiply
r, g, b, a = im.split()
brown = mul(mul(th(r, lambda v: v > 90), th(g, lambda v: v < 140)), mul(th(b, lambda v: v < 110), th(a, lambda v: v > 128)))
brown = mul(brown, th(ImageChops.subtract(r, b), lambda v: v > 50))
skin = mul(mul(th(r, lambda v: v > 200), th(g, lambda v: v > 140)), th(b, lambda v: 100 < v < 190))
# 1. khối nâu liền đỉnh đầu
s = brown.resize((sw, sh), Image.BOX).point(lambda v: 255 if v > 40 else 0).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(5))
bb = s.getbbox(); cx = (bb[0] + bb[2]) // 2
seed = next((cx, y) for y in range(bb[1], bb[3]) if s.getpixel((cx, y)) == 255)
ImageDraw.floodfill(s, seed, 128); s = s.point(lambda v: 255 if v == 128 else 0)
# 2. đóng lỗ, nới viền
s = s.filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.MinFilter(13)).filter(ImageFilter.MaxFilter(7))
region = s.resize((W, H), Image.BILINEAR).point(lambda v: 255 if v > 127 else 0)
region = ImageChops.subtract(region, skin)
# 3. hình tai gốc
br, bg_, bb_, ba = base.split()
open_px = mul(th(ba, lambda v: v > 128), th(br, lambda v: v > 120)).convert('L')
ears = Image.new('L', (W, H), 0)
for arg in ear_args:
    if arg.startswith('e:'):
        ImageDraw.Draw(ears).ellipse(tuple(map(int, arg[2:].split(','))), fill=255); continue
    m = open_px.copy(); ImageDraw.floodfill(m, tuple(map(int, arg.split(','))), 128)
    ears = ImageChops.lighter(ears, m.point(lambda v: 255 if v == 128 else 0))
ear_area = ears.getbbox()
ears = ears.filter(ImageFilter.MaxFilter(31))  # thêm viền tai
region = ImageChops.subtract(region, ears).filter(ImageFilter.GaussianBlur(1.2))
layer = im.copy(); layer.putalpha(mul(a, region)); layer.save(out_p)
comp = base.copy(); comp.alpha_composite(layer); comp.save(out_p.replace('.png', '-tren-dau.png'))
print(out_p, 'ears', ear_area, 'bbox', layer.getchannel('A').getbbox())
