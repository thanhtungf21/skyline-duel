# SD-11 · MB-22 · R0 cổng B

[Ảnh Túi trước](tui-truoc-640.png) · [Ảnh Túi sau](tui-sau-640.png) · [Tờ đối chiếu](so-tui-640.png)

Hai lớp sửa khớp kênh alpha theo từng pixel với lớp đã duyệt, dùng cùng origin (230, 685) cho Áo Tay đua và (406, 515) cho Kính râm. Ảnh Túi 640 × 360 dùng hồ sơ tạm với hai món đang mặc, cùng sinh mipmap cho hai bộ texture thay trong bộ nhớ.

Đặt PNG lên canvas 1200 × 1800 theo origin hiện hành rồi chạy `tools/measure_line_width.py` với bước 10. Giá trị là trung vị và tứ phân vị theo px nguồn.

| Món và phép đo | Trước | Sau |
| --- | --- | --- |
| Áo Tay đua · viền chân và xe | 6 (5–9) | 8 (6–9) |
| Áo Tay đua · viền thân trên | 7 (6–12) | 7 (6–13,5) |
| Áo Tay đua · nét trong | 3 (2–6) | 3 (2–6) |
| Kính râm · viền ngoài | 8 (7–18,25) | 8 (7–18,25) |
| Kính râm · nét trong | 5 (1–7) | 5 (4–7) |
| Kính râm · lượt quét bắt nét 1 px | 11 | 2 |

Viền chân và xe đạt đích 7–9 px theo trung vị. Nét trong Áo Tay đua vẫn 3 px vì đợt này chỉ sửa viền. Kính còn hai lượt quét 1 px ở mép tối có tương phản thấp (x699 y520 và x647 y620). Ở ảnh Túi 640, tròng vẫn đọc như một mảng kính tối.

[Ảnh lớp Áo sau sửa](sau/rider.png) · [Ảnh lớp Kính sau sửa](sau/shades.png) · [Kịch bản chụp trên Xvfb](../chup.gd)

Chờ duyệt R0 cổng B.
