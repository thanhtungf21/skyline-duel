# SD-11 · MB-22 · A4 · R2 · Tóc Ngắn · Cổng B

Cổng A đã duyệt ngày 2026-12-18. Ảnh bốn màn hiện đủ lớp Tóc trước.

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
| [toc-truoc-nam.png](toc-truoc-nam.png) | (364, 184, 471, 374) | 10 px | — | 9 px |
| [toc-truoc-nu.png](toc-truoc-nu.png) | (364, 184, 471, 374) | 10 px | — | 8 px |

## Kiểm sau xuất

0 px ngoài hộp ở cả hai giới theo alpha ≥128. 0 px Tóc trước lọt cửa sổ mắt. Sọ y225–455 phủ kín ở hai giới.

Bộ cấu hình fit NV1 của game có các kind của Áo. Lần này dùng kind cục bộ từ hộp sau dịch trong [fit-r2.json](../../fit-r2.json).

```text
toc-truoc-nam.png: OK
toc-truoc-nu.png: OK
```

[Gốc lớp](layers.json) · [Số đo](so-do.json)

## So với concept và tích hợp

Khôi phục từ PNG và gốc xuất rồi dịch ngược cho kết quả khớp từng pixel cổng A. Hướng A hạ cụm đầu 25 px. Ảnh cổng B dùng Áo Phi công đang chạy trong Godot.

Ảnh bốn màn hiện đủ lớp Tóc trước. Gắn một lớp Tóc trước theo giới, trên Kính. Khi đội Mũ Phi công, áp mặt nạ trên đúng gốc của lớp tóc.
