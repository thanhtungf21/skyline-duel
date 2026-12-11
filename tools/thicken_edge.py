"""MB-20: làm đậm viền vào trong, chỉ ở mép đã có viền (mép cắt không viền giữ nguyên).

Dùng cho lớp tóc, mũ Model B; khác tools/thicken_outline.py (làm đậm mọi mép). Cần numpy, scipy, Pillow.

  python tools/thicken_edge.py <in.png> <out.png> <width_px>

Màu viền = trung vị pixel mép tối. Pixel thuộc dải mới nếu mép gần nhất của nó là mép có viền
và cách mép <= width. Chỗ mảnh (đầu lông vũ, vành mũ) viền thu theo nửa bề dày cục bộ / 2.
Alpha không đổi.
"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

src, dst, width = sys.argv[1], sys.argv[2], float(sys.argv[3])
im = np.array(Image.open(src).convert("RGBA")).astype(np.float64)
rgb, alpha = im[..., :3], im[..., 3]
opaque = alpha >= 128
# lỗ trong suốt nhỏ (lỗ thông hơi, khe) không tính là mép
holes = ndi.binary_fill_holes(opaque) & ~opaque
lab, n = ndi.label(holes)
sizes = ndi.sum(holes, lab, range(1, n + 1))
small = np.isin(lab, 1 + np.flatnonzero(sizes < 4 * width * width))
dt = ndi.distance_transform_edt(opaque | small)
edge = opaque & ~small & (dt <= 1.5)
dark_edge = edge & (rgb.sum(-1) < 200)
oc = np.median(rgb[dark_edge], axis=0)
outlined = edge & (np.sqrt(((rgb - oc) ** 2).sum(-1)) < 60)
d_eo = ndi.distance_transform_edt(~outlined)
zone = opaque & (d_eo <= dt + 1.5)
# nửa bề dày cục bộ: cực đại dt trong lân cận bán kính width
half = ndi.grey_dilation(dt, footprint=np.hypot(*np.mgrid[-int(width):int(width) + 1, -int(width):int(width) + 1]) <= width)
w_eff = np.minimum(width, half / 2)
cover = np.where(zone, np.clip(w_eff + 0.5 - dt, 0, 1), 0)[..., None]
out_rgb = rgb * (1 - cover) + oc * cover
out = np.dstack([out_rgb, alpha]).clip(0, 255).astype(np.uint8)
Image.fromarray(out, "RGBA").save(dst)
print(dst, "outline", oc.round(), "outlined edge", round(outlined.sum() / max(edge.sum(), 1), 2))
