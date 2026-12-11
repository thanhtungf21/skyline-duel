#!/usr/bin/env python3
"""Đền Đỉnh Gió cổng A: tờ tổng quan bố cục phác khối (huong-a/tong-quan.png).

Dùng lại hàm tong_quan của skytrain/a/dung-to.py, đổi thư mục, tiêu đề và nhãn ca khoét.
  python3 dung-to.py
"""
from pathlib import Path

HERE = Path(__file__).parent
src = (HERE.parent.parent / "skytrain/a/dung-to.py").read_text()
src = src[: src.index("def main():")]
src = src.replace("Khoét r28 ở sàn nối: ", "Khoét r28: ")
src = src.replace('("thiếu lực rơi khe", "khe")', '("thiếu lực chạm bậc", "khe")')
ns = {"__file__": str(HERE.parent.parent / "skytrain/a/dung-to.py")}
exec(src, ns)
ns["HERE"] = HERE
ns["TITLES"] = {"huong-a": "Đền Đỉnh Gió · bố cục đề xuất (phác khối)"}
ns["tong_quan"]("huong-a")
print("ok", HERE / "huong-a/tong-quan.png")
