"""Tách nền xanh và căn vách đá vào các mốc đứng của cổng A."""
from collections import deque
from pathlib import Path

from PIL import Image, ImageFilter, ImageOps

HERE = Path(__file__).resolve().parent
W, H = 1440, 810
SIZE = (W, H)
FILTER = Image.Resampling.LANCZOS


def keyed(name, box):
    """Giữ thành phần đá liên thông lớn nhất sau khi key nền xanh."""
    im = Image.open(HERE / "nguon" / f"{name}.png").convert("RGB").resize(SIZE, FILTER).crop(box)
    w, h = im.size
    rgb = list(im.getdata())
    valid = bytearray(g <= 1.36 * max(r, b) + 13 for r, g, b in rgb)
    biggest = []
    for start, is_solid in enumerate(valid):
        if not is_solid:
            continue
        queue = deque([start])
        pixels = []
        valid[start] = 0
        while queue:
            at = queue.popleft()
            pixels.append(at)
            x = at % w
            for near in (at - w, at + w, at - 1 if x else -1, at + 1 if x < w - 1 else -1):
                if 0 <= near < len(valid) and valid[near]:
                    valid[near] = 0
                    queue.append(near)
        if len(pixels) > len(biggest):
            biggest = pixels
    if not biggest:
        raise ValueError(f"{name}: tìm không thấy khối đá trong {box}")
    result = Image.new("RGBA", (w, h))
    pixels = [(0, 0, 0, 0)] * (w * h)
    for i in biggest:
        r, g, b = rgb[i]
        pixels[i] = (r, min(g, max(r, b) + 12), b, 255)
    result.putdata(pixels)
    return result


def mix(a, b, t):
    return tuple(round(u + t * (v - u)) for u, v in zip(a[:3], b[:3])) + (255,)


def despill(layer):
    """Khử màu key ở hai pixel trong mép trước khi lấy RGB cho dải mềm."""
    mask = layer.getchannel("A")
    interior = mask.filter(ImageFilter.MinFilter(5)).load()
    source = layer.load()
    clean = layer.copy()
    out = clean.load()
    x0, y0, x1, y1 = mask.getbbox()
    neighbors = sorted((dx * dx + dy * dy, dx, dy)
                       for dy in range(-4, 5) for dx in range(-4, 5) if dx or dy)
    for y in range(y0, y1):
        for x in range(x0, x1):
            r, g, b, a = source[x, y]
            if not a or interior[x, y] or g < max(r, b) - 12:
                continue
            for _, dx, dy in neighbors:
                sx, sy = x + dx, y + dy
                if 0 <= sx < W and 0 <= sy < H and interior[sx, sy]:
                    ir, ig, ib, _ = source[sx, sy]
                    if g - max(r, b) > ig - max(ir, ib) + 8:
                        out[x, y] = source[sx, sy]
                    break
            else:
                out[x, y] = r, min(g, max(r, b)), b, a
    return clean


def softened(layer):
    """Dải 1–2 px ngoài alpha đặc, dùng RGB của pixel đặc gần nhất."""
    original = layer.getchannel("A")
    expanded = original.filter(ImageFilter.MaxFilter(5))
    bbox = expanded.getbbox()
    out = layer.copy()
    pix = original.load()
    full = expanded.load()
    source, target = layer.load(), out.load()
    offsets = sorted((dx * dx + dy * dy, dx, dy)
                     for dy in range(-2, 3) for dx in range(-2, 3) if 0 < dx * dx + dy * dy <= 4)
    x0, y0, x1, y1 = bbox
    for y in range(y0, y1):
        for x in range(x0, x1):
            if not full[x, y] or pix[x, y]:
                continue
            for d, dx, dy in offsets:
                sx, sy = x + dx, y + dy
                if 0 <= sx < W and 0 <= sy < H and pix[sx, sy]:
                    target[x, y] = (*source[sx, sy][:3], 96 if d == 1 else 62 if d == 2 else 26)
                    break
    return out


def mirror_colors(left, right):
    """Đối xứng quầng alpha bằng nửa trái, lấy vân đá nửa phải theo từng hàng."""
    im = ImageOps.mirror(left)
    mask = im.getchannel("A")
    src_mask = right.getchannel("A")
    target, source = im.load(), right.load()
    for y in range(im.height):
        row = mask.crop((0, y, im.width, y + 1)).getbbox()
        colors = src_mask.crop((0, y, right.width, y + 1)).getbbox()
        if not row or not colors:
            continue
        for x in range(row[0], row[2]):
            if not target[x, y][3]:
                continue
            t = (x - row[0]) / max(1, row[2] - row[0] - 1)
            sx = round(colors[0] + t * (colors[2] - 1 - colors[0]))
            if source[sx, y][3]:
                target[x, y] = source[sx, y]
    return im


def fitted(piece, size):
    piece = piece.resize(size, FILTER)
    piece.putalpha(piece.getchannel("A").point(lambda a: 255 if a >= 145 else 0))
    return piece


def foundation():
    parts = [keyed("nen-cung-lan-2", box) for box in ((4, 665, 479, 810), (961, 665, 1436, 810))]
    left, right = [fitted(piece.crop(piece.getbbox()), (374, 110)) for piece in parts]
    layer = Image.new("RGBA", SIZE)
    layer.paste(left, (65, 688))
    layer.paste(mirror_colors(left, right), (W - 65 - left.width, 688))
    return layer


def sandstone(previous):
    # Chỉ đăng ký mép trên các mặt chơi. Alpha sườn và đáy đến từ phần tranh tách nền.
    left = keyed("dat-lan-2", (4, 470, 479, 782))
    right = keyed("dat-lan-2", (961, 470, 1436, 782))
    src = fitted(left.crop((5, 0, left.width, left.height)), (460, left.height))
    src_right = fitted(right.crop((0, 0, right.getbbox()[2], right.height)), src.size)
    src_right = mirror_colors(src, src_right)
    left, right = src.load(), src_right.load()
    layer = previous.copy()
    dest, old = layer.load(), previous.load()
    for x in range(20, 480):
        dx = x - 20
        old_top = next(y for y in range(470, 625) if old[x, y][3])
        raw_top = next((y for y in range(170) if left[dx, y][3]), old_top - 470)
        source_top = raw_top if x >= 43 and abs(raw_top + 470 - old_top) <= 24 else old_top - 467
        for y in range(old_top, 735):
            # Cầu và đoạn bắt vào hai mỏm lấy từ lớp đã duyệt lần 1.
            if x >= 476 and 624 <= y < 656:
                continue
            if y <= 648:
                sy = source_top + (y - old_top) * (178 - source_top) / (648 - old_top)
            else:
                sy = 178 + (y - 648) * 124 / 76
            sy = round(sy)
            mirror = W - 1 - x
            u, v = ((0, 0, 0, 0),) * 2
            if 0 <= sy < src.height:
                u, v = left[dx, sy], right[src.width - 1 - dx, sy]
            depth = y - old_top
            if depth < 16 and old[x, y][3]:
                # Giữ dải nắng và mặt đá của bậc, hòa vào chất liệu mới ngay bên dưới.
                amount = max(0, (depth - 5) / 11) if u[3] else 0
                u, v = mix(old[x, y], u, amount), mix(old[mirror, y], v, amount)
            elif not u[3]:
                u = v = (0, 0, 0, 0)
            dest[x, y], dest[mirror, y] = u, v
    return layer


def terrain_layers(out):
    previous = Image.open(HERE / "lan-1/dat.png").convert("RGBA")
    softened(despill(sandstone(previous))).save(out / "dat.png")
    softened(despill(foundation())).save(out / "nen-cung.png")
