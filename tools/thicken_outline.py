"""SD-11 MB-20 bước 3: làm đậm viền vẽ sẵn vào trong silhouette.

Chuẩn: viền trong trận khoảng 1,5 px màn hình ở 1080p, nên width = 1,5 × tỉ lệ texel
của lớp (đo bằng tools/captures/sd11_mb20_do_texel.gd). Đo viền bằng tools/measure_outline.py.

Không đổi cỡ ảnh, khung bao hay tọa độ (region, anchor, grip giữ nguyên).
Dải viền mới = mọi pixel trong silhouette cách mép trong vòng `width` px ảnh gốc,
tô bằng màu viền lấy mẫu ở mép (trung vị các pixel mép tối). Mép trong của dải
được khử răng cưa bằng Gaussian trên alpha.

  python3 thicken_outline.py <in.png> <out.png> <width_px> [--icon192]   (width 0: no thickening)

--icon192: đưa icon về chuẩn 192×192, hình nằm trong ô 180×180 (lề 6 px),
trước khi làm đậm viền.
"""
import statistics
import sys

from PIL import Image, ImageChops, ImageFilter


def luma(p):
    return 0.299 * p[0] + 0.587 * p[1] + 0.114 * p[2]


def outline_colour(im):
    w, h = im.size
    px = im.load()
    samples = []
    for y in range(h):
        for x in range(w):
            p = px[x, y]
            if p[3] < 200 or luma(p) >= 70:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < w and 0 <= ny < h) or px[nx, ny][3] < 128:
                    samples.append(p)
                    break
    if not samples:
        return (20, 28, 48)
    return tuple(int(statistics.median(s[i] for s in samples)) for i in range(3))


def to_icon192(im):
    box = im.getchannel("A").point(lambda a: 255 if a >= 8 else 0).getbbox()
    im = im.crop(box)
    k = 180 / max(im.size)
    size = (max(1, round(im.width * k)), max(1, round(im.height * k)))
    im = im.resize(size, Image.LANCZOS)
    out = Image.new("RGBA", (192, 192), (0, 0, 0, 0))
    out.alpha_composite(im, ((192 - size[0]) // 2, (192 - size[1]) // 2))
    return out


def blur_of(mask, sigma, pad):
    big = Image.new("L", (mask.width + 2 * pad, mask.height + 2 * pad), 0)
    big.paste(mask, (pad, pad))
    return big.filter(ImageFilter.GaussianBlur(sigma)).crop(
        (pad, pad, pad + mask.width, pad + mask.height))


def thicken(im, width):
    colour = outline_colour(im)
    alpha = im.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    # Pad so the blur sees transparency past the canvas edge.
    pad = int(width * 5) + 4
    big = Image.new("L", (alpha.width + 2 * pad, alpha.height + 2 * pad), 0)
    big.paste(alpha, (pad, pad))
    blur = big.filter(ImageFilter.GaussianBlur(width / 2)).crop(
        (pad, pad, pad + alpha.width, pad + alpha.height))
    # Inside, at distance x from a straight edge, blur = Phi(2x/width).
    # x = width -> 0.977 (249). Map 243..252 -> band 255..0 for a soft inner edge.
    band = blur.point(lambda v: 255 if v <= 243 else (0 if v >= 252 else int((252 - v) * 255 / 9)))
    # Protect thin parts (straps, arcs, sparks): thicken only where the shape has a
    # core deeper than 1.5 × width, grown back by 2.5 × width. Thinner parts keep
    # their drawn lines.
    core = blur_of(alpha, width * 0.75, pad).point(lambda v: 255 if v >= 249 else 0)
    allowed = blur_of(core, width * 2.5 / 2, pad).point(lambda v: 255 if v >= 6 else int(v * 42))
    band = ImageChops.multiply(band, allowed)
    band = ImageChops.multiply(band, im.getchannel("A"))
    solid = Image.new("RGBA", im.size, colour + (255,))
    out = Image.composite(solid, im, band)
    out.putalpha(im.getchannel("A"))
    return out, colour


if __name__ == "__main__":
    src, dst, width = sys.argv[1], sys.argv[2], float(sys.argv[3])
    im = Image.open(src).convert("RGBA")
    if "--icon192" in sys.argv:
        im = to_icon192(im)
    if width > 0:
        out, colour = thicken(im, width)
    else:
        out, colour = im, None
    out.save(dst)
    print(dst, im.size, "outline", colour, "width", width)
