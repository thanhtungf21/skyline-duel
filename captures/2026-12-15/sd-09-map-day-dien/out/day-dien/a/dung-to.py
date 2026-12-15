#!/usr/bin/env python3
"""Dây Điện cổng A: tờ tổng quan bố cục phác khối (huong-a/tong-quan.png).

Dùng lại hàm tong_quan của Đoàn Tàu Mây, đổi thư mục, tiêu đề và nhãn ca khoét.
  python3 dung-to.py
"""
from pathlib import Path

HERE = Path(__file__).parent
SRC = HERE.parents[5] / "captures/2026-12-11/sd-09-map-goc/out/skytrain/a/dung-to.py"
src = SRC.read_text()
src = src[: src.index("def main():")]
src = src.replace("Khoét r28 ở sàn nối: ", "Khoét r28: ").replace("[:3]", "")
src = src.replace('("thiếu lực rơi khe", "khe")', '("thiếu lực chạm dây", "khe")')
ns = {"__file__": str(SRC)}
exec(src, ns)
ns["HERE"] = HERE
ns["ROOT"] = HERE.parents[5]
ns["FONT"] = str(HERE.parents[5] / "art/fonts/Baloo2-Variable.ttf")
ns["TITLES"] = {"huong-a": "Dây Điện · hướng A: trụ giữa đặc (dây 18 px)", "huong-b": "Dây Điện · hướng B: trụ giữa chỉ tầng 1 (dây 18 px)"}
for name in ("huong-a", "huong-b"):
    ns["tong_quan"](name)
    print("ok", HERE / name / "tong-quan.png")
