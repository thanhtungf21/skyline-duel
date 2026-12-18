# SD-11 · MB-22 · A4 · R2 · Mũ Phi công · Cổng B

Cổng A đã duyệt ngày 2026-12-18. Ảnh bốn màn chỉ hiện Nón trước, tóc giữ nguyên. Tờ dựng lớp và tờ đội/tháo có đủ Nón sau và mặt nạ.

## Ảnh duyệt

- [Bốn màn 960 × 540](bon-man-960.png) · [Bốn màn 640 × 360](bon-man-640.png)
- [Dựng đủ lớp 960](dung-lop.png) · [Dựng đủ lớp 640](dung-lop-640.png)
- [Icon Túi và Cửa hàng 192 × 192](icon.png) lấy từ lớp nam đã duyệt.

- [Đội và tháo 960](doi-thao.png) · [Đội và tháo 640](doi-thao-640.png)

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
| [non-sau-nam.png](non-sau-nam.png) | (345, 340, 510, 342) | 12 px | — | 4 px |
| [non-truoc-nam.png](non-truoc-nam.png) | (343, 169, 512, 321) | 12 px | — | 8 px |
| [mat-na-cat-toc-nam.png](mat-na-cat-toc-nam.png) | (348, 173, 503, 313) | — | — | — |
| [non-sau-nu.png](non-sau-nu.png) | (345, 340, 510, 342) | 12 px | — | 4 px |
| [non-truoc-nu.png](non-truoc-nu.png) | (343, 169, 512, 303) | 12 px | — | 8 px |
| [mat-na-cat-toc-nu.png](mat-na-cat-toc-nu.png) | (348, 173, 503, 295) | — | — | — |

## Kiểm sau xuất

0 px ngoài hộp ở cả hai giới theo alpha ≥128. Vành tới y488 nam và y470 nữ, trên mốc mày y496 và y474. Nam có 0 px lọt hộp chữ nhật mắt. Ở nữ, 82 px viền trước và 147 px lòng mũ cạnh tai giao hộp chữ nhật. Hai lớp che 0 px lòng trắng hoặc tròng ở cả hai giới. Mặt nạ cho 0 px tóc lộ ở cả sáu phối. Mỗi ảnh ghép sau khi cắt trùng từng pixel với ảnh đội mũ không có tóc.

Bộ cấu hình fit NV1 của game có các kind của Áo. Lần này dùng kind cục bộ từ hộp sau dịch trong [fit-r2.json](../../fit-r2.json).

```text
non-sau-nam.png: OK
non-truoc-nam.png: OK
non-sau-nu.png: OK
non-truoc-nu.png: OK
```

[Gốc lớp](layers.json) · [Số đo](so-do.json)

## So với concept và tích hợp

Khôi phục từ PNG và gốc xuất rồi dịch ngược cho kết quả khớp từng pixel cổng A. Hướng A hạ cụm đầu 25 px. Ảnh cổng B dùng Áo Phi công đang chạy trong Godot.

Ảnh bốn màn chỉ hiện Nón trước, tóc giữ nguyên. Tờ dựng lớp và tờ đội/tháo có đủ Nón sau và mặt nạ. Vẽ Nón sau trước Tóc sau, Nón trước sau Tóc trước. Áp mặt nạ theo gốc lên cả hai lớp tóc, kể cả female_hair_back ở gốc NV1 hiện hành. Trắng giữ, đen cắt, ngoài hộp mặt nạ cũng cắt. Tháo mũ thì dùng lại lớp nguyên. Hướng NV1 cần bỏ qua cờ hair_under_hat cũ của hat_aviator và tránh cắt hai lần. Mũ này để lộ Mặt, Mắt và Kính.
