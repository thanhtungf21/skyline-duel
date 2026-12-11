# MB-20 nháp viền tóc, mũ (2026-12-11)

Chưa tích hợp: chờ duyệt. `art/` không đổi. Chuẩn: 8,3 px ảnh gốc (1,5 px màn hình ở 1080p), chấp nhận 6,6–11.

Đo theo màu viền (`do_mau.py`; `tools/measure_outline.py` đo sai với tóc, mũ màu tối):

| Lớp | Trước (trung vị, px gốc) | Sau | Cách |
| --- | --- | --- | --- |
| Tóc Ninja nghiêng, chính diện | 13,1 · 13,5 | 9,2 · 8,8 | làm mảnh `tools/thin_outline.py` |
| Tóc Vuốt (4 ảnh, kể cả dưới mũ) | 11,7–14,5 | 9,2–10 | làm mảnh |
| Mũ Tù trưởng nghiêng, chính diện | 3,2 · 3,2 | 9,2 · 8,6 | làm đậm `thicken_edge.py` |
| Mũ NY nghiêng, chính diện | 5,4 · 5,0 | 11 · 9,2 | làm đậm |
| Mũ Thuyền trưởng, Bưu tá chính diện | 6,4 · 6,4 | 8,1 · 8,3 | làm đậm |

Giữ nguyên (đã trong chuẩn): tóc Bob, Rối, nữ mặc định, Phi công; mũ Phi công; mặt nghiêng Thuyền trưởng, Bưu tá.

`thicken_edge.py` khác `tools/thicken_outline.py`: chỉ làm đậm ở mép đã có viền (mép cắt của tóc dưới mũ giữ nguyên), bỏ qua lỗ nhỏ (lỗ thông hơi mũ NY), chỗ mảnh (đầu lông vũ) viền thu theo bề dày.

Hạn chế:
- Tóc Vuốt sáng hơn một chút: viền cũ lẫn mảng bóng tối sát mép, phần bóc được tô bằng màu tóc gần nhất.
- Mũ NY nền xanh đậm nên viền mới vẫn khó thấy.
- Túi không hiện tóc Ninja: `fitting_look` thay bằng tóc mặc định.

Ảnh:
- `so-sanh-tran-1080p.png`: trận, cỡ thật. `so-sanh-tran-x2-*.png`: phóng ×2.
- `so-sanh-tui-1080p.png`: Túi, cỡ thật. Trên là trước, dưới là sau.
- `ss-toc.png`, `ss-mu.png`: ảnh gốc, trái trước, phải sau.
- Kịch bản chụp: `nhap_vien_toc.gd`.
