#!/usr/bin/env python3
"""Phóng sẵn lớp map 2× cho độ nét trong trận (docs/design/do-net-tran-dau-2026-12-15.md, Bước 1).

Ảnh map 1440 × 810 (1 px = 1 đơn vị sân) bị GPU phóng 2× ở 1080p nên mờ. Tool này phóng ngoài game, làm mịn
và làm sắc, ra ảnh 2880 × 1620 để vẽ ở scale 0.5. Ảnh 1440 giữ nguyên làm nguồn va chạm (alpha > 100).

Cách làm (mọi bước trên RGB nhân sẵn alpha để mép không có quầng tối):
  phóng     Lanczos 2×, hoặc siêu lấy mẫu (bicubic 4×, Gauss, thu về 2× bằng INTER_AREA) để đường chéo mịn
  làm mịn   lọc song phương: xóa răng cưa, nhiễu trên mặt phẳng, giữ mép màu
  làm sắc   UnsharpMask có ngưỡng: chỉ mép tương phản, không khuếch nhiễu đã làm mịn
  alpha     phóng, làm mờ riêng alpha để mép bậc thang mịn, rồi kéo tương phản quanh ngưỡng 100/255: mép đất gọn hơn, tâm kéo (center) chỉnh để đường alpha > 100 của ảnh 2× trùng ảnh 1440 dưới 1 đơn vị sân

Cần numpy, opencv-python-headless, pillow (venv riêng: python3 -m venv /tmp/v && /tmp/v/bin/pip install numpy
opencv-python-headless pillow). Không nén ảnh trong art/ bằng tools/compress_images.py.

Dùng:
  upscale_map_layers.py <vào.png> <ra.png> [--preset min|sac|goc|mem]
  Map: nen-cung, dat, trang-tri dùng min; vien-ho* dùng mem.
"""
import argparse
import sys

import cv2
import numpy as np
from PIL import Image

THRESHOLD = 100.0 / 255.0

# radius tính theo px ảnh 2×; bilateral sigma_color theo thang 0–1.
PRESETS = {
    # Bản thử đầu: chỉ Lanczos và làm sắc.
    "goc": {"super": False, "blur": 0.0, "bilateral": None, "sharp": (1.0, 0.8, 0.008), "alpha_gain": 1.0},
    # Mịn mặt và đường chéo, sắc vừa.
    "min": {"super": True, "blur": 0.9, "bilateral": (5, 0.06, 2.0), "sharp": (1.4, 0.7, 0.02), "alpha_gain": 1.6, "alpha_blur": 1.1,
            "center": 160.0 / 255.0},
    # Viền hố: chỉ phóng mềm. Dải hoa văn của viền được lấy mẫu kéo giãn khi khoét, làm sắc thì lộ thành vạch đồng tâm.
    "mem": {"super": True, "blur": 1.2, "bilateral": None, "sharp": (1.0, 0.0, 0.0), "alpha_gain": 1.0},
    # Như "min" nhưng sắc mạnh hơn.
    "sac": {"super": True, "blur": 0.8, "bilateral": (5, 0.05, 2.0), "sharp": (1.2, 1.1, 0.015), "alpha_gain": 1.8, "alpha_blur": 1.0},
}


def upscale(rgba: np.ndarray, preset: dict) -> np.ndarray:
    """rgba: float32 H×W×4 trong 0–1, chưa nhân alpha. Trả 2H×2W×4 cùng dạng."""
    h, w = rgba.shape[:2]
    alpha = rgba[..., 3:4]
    premul = np.concatenate([rgba[..., :3] * alpha, alpha], axis=2)
    if preset["super"]:
        big = cv2.resize(premul, (w * 4, h * 4), interpolation=cv2.INTER_CUBIC)
        if preset["blur"] > 0:
            big = cv2.GaussianBlur(big, (0, 0), preset["blur"] * 2.0)
        out = cv2.resize(big, (w * 2, h * 2), interpolation=cv2.INTER_AREA)
    else:
        out = cv2.resize(premul, (w * 2, h * 2), interpolation=cv2.INTER_LANCZOS4)
    out = np.clip(out, 0.0, 1.0)
    color, a = out[..., :3], out[..., 3:4]
    if preset["bilateral"]:
        d, sigma_color, sigma_space = preset["bilateral"]
        color = cv2.bilateralFilter(color.astype(np.float32), d, sigma_color, sigma_space)
    radius, amount, threshold = preset["sharp"]
    if amount > 0:
        soft = cv2.GaussianBlur(color, (0, 0), radius)
        diff = color - soft
        mask = (np.abs(diff).max(axis=2, keepdims=True) > threshold).astype(np.float32)
        color = color + amount * diff * mask
    # Màu nhân sẵn không được vượt alpha.
    color = np.clip(color, 0.0, None)
    color = np.minimum(color, a)
    gain = preset["alpha_gain"]
    blur = preset.get("alpha_blur", 0.0)
    if blur > 0:
        # Làm mịn bậc thang của mép: làm mờ riêng alpha (màu giữ theo tỉ lệ) rồi kéo tương phản lại.
        soft_a = cv2.GaussianBlur(a, (0, 0), blur)[..., None]
        color = color * np.divide(soft_a, a, out=np.zeros_like(a), where=a > 1e-4)
        inside = (a <= 1e-4) & (soft_a > 1e-4)
        if inside.any():
            # Pixel mới lộ ra ngoài mép lấy màu trung bình làm mờ của vùng kề.
            spread = cv2.GaussianBlur(color, (0, 0), blur) / np.maximum(soft_a, 1e-4)
            color = np.where(inside, spread * soft_a, color)
        a = soft_a
    if gain != 1.0:
        a2 = np.clip((a - preset.get("center", THRESHOLD)) * gain + THRESHOLD, 0.0, 1.0)
        a2 = np.where(a >= 0.999, 1.0, np.where(a <= 0.001, 0.0, a2))
        scale = np.divide(a2, a, out=np.zeros_like(a), where=a > 1e-4)
        color = color * scale
        a = a2
    rgb = np.divide(color, a, out=np.zeros_like(color), where=a > 1e-4)
    return np.clip(np.concatenate([rgb, a], axis=2), 0.0, 1.0)


def load(path: str) -> np.ndarray:
    return np.asarray(Image.open(path).convert("RGBA"), dtype=np.float32) / 255.0


def save(arr: np.ndarray, path: str) -> None:
    Image.fromarray((arr * 255.0 + 0.5).astype(np.uint8), "RGBA").save(path, optimize=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("src")
    parser.add_argument("dst")
    parser.add_argument("--preset", choices=sorted(PRESETS), default="min")
    args = parser.parse_args()
    save(upscale(load(args.src), PRESETS[args.preset]), args.dst)
    return 0


if __name__ == "__main__":
    sys.exit(main())
