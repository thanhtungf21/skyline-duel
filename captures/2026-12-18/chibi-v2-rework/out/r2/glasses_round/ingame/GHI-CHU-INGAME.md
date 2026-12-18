# SD-11 · MB-22 · A4 · R2 · Kính Tròn · Cổng B

Cổng A đã duyệt ngày 2026-12-18. Ảnh bốn màn hiện đủ lớp Kính. Tờ dựng lớp dùng tóc nền ở hai giới.

## Ảnh duyệt

- [Bốn màn 960 × 540](bon-man-960.png) · [Bốn màn 640 × 360](bon-man-640.png)
- [Dựng đủ lớp 960](dung-lop.png) · [Dựng đủ lớp 640](dung-lop-640.png)
- [Icon Túi và Cửa hàng 192 × 192](icon.png) lấy từ lớp nam đã duyệt.

| Màn | Nam 960 | Nữ 960 | Nam 640 | Nữ 640 |
| --- | --- | --- | --- | --- |
| Túi | [PNG](bag-nam-960.png) | [PNG](bag-nu-960.png) | [PNG](bag-nam-640.png) | [PNG](bag-nu-640.png) |
| Nhân vật | [PNG](person-nam-960.png) | [PNG](person-nu-960.png) | [PNG](person-nam-640.png) | [PNG](person-nu-640.png) |
| Phòng | [PNG](phong-nam-960.png) | [PNG](phong-nu-960.png) | [PNG](phong-nam-640.png) | [PNG](phong-nu-640.png) |
| Cửa hàng | [PNG](shop-nam-960.png) | [PNG](shop-nu-960.png) | [PNG](shop-nam-640.png) | [PNG](shop-nu-640.png) |

## Lớp xuất và số đo

Hộp bao (x, y, rộng, cao) lấy từ alpha khác 0 trên canvas NV1. Hộp mặt nạ lấy theo vùng trắng. Đo trung vị nét bằng measure_line_width.py trên lớp dựng lại từ PNG xuất, dịch ngược 25 px để quét đúng các hàng cổng A.

| PNG | Hộp bao | Viền vùng đầu | Viền vùng dưới y720 nguồn | Nét trong |
| --- | --- | ---: | ---: | ---: |
| [kinh-nam.png](kinh-nam.png) | (426, 493, 343, 162) | 22.5 px | — | 1 px |
| [kinh-nu.png](kinh-nu.png) | (429, 471, 343, 174) | 22 px | — | 1 px |

Bề dày gọng vuông góc đường cong là 18 px. Lát ngang đo ra trung vị trong bảng.

## Kiểm sau xuất

0 px ngoài hộp ở cả hai giới theo alpha ≥128. Với tóc nền, Tóc Ngắn và Tóc Nâu cúp, tròng thấy 100% theo mặt nạ gọng ở cả hai giới, ngưỡng yêu cầu ≥80%. Gọng giao 0 px với mí trên và đáy tròng. Gọng nằm trong hộp chữ nhật mắt với 6.457 px nam và 11.367 px nữ theo phép đo gọng cổng A.

Bộ cấu hình fit NV1 của game có các kind của Áo. Lần này dùng kind cục bộ từ hộp sau dịch trong [fit-r2.json](../../fit-r2.json).

```text
kinh-nam.png: OK
kinh-nu.png: OK
```

[Gốc lớp](layers.json) · [Số đo](so-do.json)

## So với concept và tích hợp

Khôi phục từ PNG và gốc xuất rồi dịch ngược cho kết quả khớp từng pixel cổng A. Hướng A hạ cụm đầu 25 px. Ảnh cổng B dùng Áo Phi công đang chạy trong Godot.

Ảnh bốn màn hiện đủ lớp Kính. Tờ dựng lớp dùng tóc nền ở hai giới. Vẽ Kính trên mày và dưới Tóc trước. Giữ alpha tròng đã duyệt và kiểm độ đọc của hai vòng ở 640.
