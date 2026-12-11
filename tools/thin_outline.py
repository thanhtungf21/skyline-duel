"""SD-11 MB-20: làm mảnh viền vẽ sẵn vào trong, giữ nguyên silhouette (alpha không đổi).

Ngược với tools/thicken_outline.py. Dùng cho đầu model B: viền 16 px ảnh gốc (2,9 px màn hình)
về 8 px (1,5 px, chuẩn ở docs/workflow/asset-requests.md). Đo lại bằng tools/measure_outline.py.

  python3 tools/thin_outline.py <in.png> <out.png> <width_px>

Cần numpy, scipy (ví dụ trong một venv riêng: python3 -m venv /tmp/v && /tmp/v/bin/pip install numpy scipy pillow).

Viền ngoài: pixel màu viền (lấy mẫu ở mép) cách mép trong suốt quá `width` px được tô lại bằng
màu da gần nhất, kèm vòng khử răng cưa cũ. Nét trong (tai, mày, mi, miệng) giữ nguyên; nét trong
nối vào viền (tai chính diện) được nối tiếp tới viền mới và gọt gai ở chỗ nối.
"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

src, dst, width = sys.argv[1], sys.argv[2], float(sys.argv[3])

im = np.array(Image.open(src).convert("RGBA")).astype(np.float64)
rgb, alpha = im[..., :3], im[..., 3]
opaque = alpha >= 128

# màu viền: trung vị pixel mép (cách trong suốt <= 3 px)
dt_out = ndi.distance_transform_edt(opaque)
edge = opaque & (dt_out <= 3) & (rgb.sum(-1) < 250)
navy = np.median(rgb[edge], axis=0)
dist_navy = np.sqrt(((rgb - navy) ** 2).sum(-1))
is_navy = opaque & (dist_navy < 70)

# độ dày viền ngoài đo được
d_skin = ndi.distance_transform_edt(~(opaque & ~is_navy))  # khoảng cách tới pixel da (không navy, đục)
outer_w = float(np.median((dt_out + d_skin)[is_navy & (dt_out > 3) & (dt_out < 5)]))

# viền ngoài: thành phần navy chạm mép, trong dải dày viền
lab, _ = ndi.label(is_navy)
ids = np.unique(lab[edge & is_navy])
comp = np.isin(lab, ids[ids > 0])
band = comp & (dt_out <= outer_w + 3)
# nét trong nối vào viền (tai chính diện): nối tiếp nét vào tới viền mới, không để hở
line = comp & (dt_out > outer_w + 3)
joint = ndi.binary_dilation(line, iterations=int(outer_w - width) + 10, mask=comp & (dt_out > width - 1))
keep = np.ones(alpha.shape)  # 1 = giữ màu cũ, 0 = tô lại
keep = np.where(band & ~joint, np.clip(width + 0.5 - dt_out, 0, 1), keep)
# gọt gai nhỏ ở chỗ nối (mở hình thái bán kính 3, chỉ quanh chỗ nối)
yy, xx = np.mgrid[-3:4, -3:4]
navy_new = comp & (keep >= 0.5)
spur = navy_new & ~ndi.binary_opening(navy_new, structure=(yy * yy + xx * xx) <= 9)
spur &= ndi.binary_dilation(joint & band, iterations=6) & (dt_out > width)
keep = np.where(spur, 0.0, keep)

removed = keep < 1
# vòng khử răng cưa cũ quanh vùng bị tô (4 px) cũng tô lại
grown = ndi.binary_dilation(removed, iterations=4) & opaque & ~is_navy
refill = removed | grown
known = opaque & ~is_navy & ~grown
_, (iy, ix) = ndi.distance_transform_edt(~known, return_indices=True)
fill = rgb[iy, ix]
# làm mượt màu tô để không lộ vân
fill_s = np.stack([ndi.gaussian_filter(fill[..., c], 1.5) for c in range(3)], -1)
k = np.where(grown, 0.0, keep)[..., None]
out_rgb = np.where(refill[..., None], rgb * k + fill_s * (1 - k), rgb)
out = np.dstack([out_rgb, alpha]).clip(0, 255).astype(np.uint8)
Image.fromarray(out, "RGBA").save(dst)
print(dst, "navy", navy.round(), "outer_w", round(outer_w, 1))
