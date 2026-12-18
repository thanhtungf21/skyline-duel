# SD-11 · MB-22 · R1 · Áo Phi công · Cổng B

Đã xuất nháp cả nam và nữ theo [duyệt cổng A](../concept/DUYET-CONG-A.md). Chờ duyệt mép cổ và áo trên bốn màn.

## Ảnh duyệt

- Tờ phóng 2× đánh dấu y717, y728 và y735 ở cả hai giới. [Mép cổ trước và sau](so-mep-co.png)
- Mỗi tờ có đủ Túi, thẻ Nhân vật, ghế Phòng và Cửa hàng ở cả hai giới. [Bốn màn ở 640 × 360](bon-man-640.png) · [Bốn màn ở 960 × 540](bon-man-960.png)
- Hai nơi dùng cùng crop thân trên để thấy cổ lông, khóa đai và huy hiệu. [Icon Túi 192 × 192](icon-tui.png) · [Icon Cửa hàng 192 × 192](icon-cua-hang.png)

| Màn | Nam 960 | Nữ 960 | Nam 640 | Nữ 640 |
| --- | --- | --- | --- | --- |
| Túi | [PNG](bag-nam-960.png) | [PNG](bag-nu-960.png) | [PNG](bag-nam-640.png) | [PNG](bag-nu-640.png) |
| Nhân vật | [PNG](person-nam-960.png) | [PNG](person-nu-960.png) | [PNG](person-nam-640.png) | [PNG](person-nu-640.png) |
| Phòng | [PNG](phong-nam-960.png) | [PNG](phong-nu-960.png) | [PNG](phong-nam-640.png) | [PNG](phong-nu-640.png) |
| Cửa hàng | [PNG](shop-nam-960.png) | [PNG](shop-nu-960.png) | [PNG](shop-nam-640.png) | [PNG](shop-nu-640.png) |

## Lớp xuất

Hộp theo (x, y, rộng, cao) trên canvas 1200 × 1800. Hàng đế cuối có alpha ≥128 là y1560 ở cả hai giới.

| Lớp | Hộp bao | Nét thân | Nét chân | Nét trong |
| --- | --- | ---: | ---: | ---: |
| [ao-nam.png](ao-nam.png) | (337, 698, 526, 863) | 9 px | 8 px | 7 px |
| [ao-nu.png](ao-nu.png) | (350, 698, 500, 863) | 9 px | 8 px | 7 px |

Bản xuất dùng trình cắt của xuat-nv1.py và ghi gốc theo định dạng [x, y] của NV1. Tab cổ thu hẹp và kéo đỉnh lên 18 px; Godot ghép với đầu NV1 đã hạ 25 px. Đã kiểm hai vị trí y717 cùng các dải x547–553 và x647–653 ở y728–735. Thay đổi pixel chỉ nằm trên y756. Huy hiệu đọc thành điểm vàng ở 640, đúng mức chấp nhận ở cổng A. [Lớp và tọa độ](layers.json)

## Kiểm và tích hợp sau duyệt

- Kiểm theo brief mục 5 và cấu hình NV1 cho ra bốn kết quả dưới đây.

  ```text
  mat-na-nguon-nam.png  --kind ao                         OK
  mat-na-nguon-nu.png   --kind ao                         OK
  ao-nam.png           --kind ao_xuat_nam --layers ...   OK
  ao-nu.png            --kind ao_xuat_nu  --layers ...   OK
  ```

- Kiểm bổ sung ổ cổ, khớp và đế bằng khung hướng A đạt cả hai giới. Lệnh lấy đáy hộp theo chỉ số loại trừ nên cấu hình ghi 1561 cho hàng cuối y1560. Trung vị nét đo bằng tools/measure_line_width.py trên ảnh 1200 × 1800. [Khung kiểm](fit-v3.json)
- Script chụp dùng các màn hiện hành qua Xvfb với hồ sơ tạm. Phiếu bán Áo Phi công chỉ có trong phiên chụp Cửa hàng. Ảnh màn hình dùng thumbnail tạo từ sprite theo đường dựng icon hiện tại; hai icon 192 × 192 giao riêng. [Script chụp](../../../chup-nhap.gd)
- Sau duyệt B, giữ ID shirt_pilot, chọn ao-nam hoặc ao-nu theo frame, đưa gốc từ layers.json vào renderer, gắn icon 192 cho Túi và Cửa hàng, bật mipmaps và rà lại hồ sơ đã có bộ Phi công. Bản nháp vẽ nguyên áo–quần–bốt trong một lớp.
