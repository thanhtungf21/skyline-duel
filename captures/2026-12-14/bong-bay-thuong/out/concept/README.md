# SD-07 · Bóng bay thưởng · Cổng A

14-12-2026 · Cổng A đã duyệt. Bản này cập nhật theo mục 5 và là căn cứ cho [bản nháp cổng B](../ingame/README.md). Các tờ theo [brief](../../BRIEF.md) và [thiết kế cơ chế](../../../../../docs/design/bong-bay-thuong-dao-cu.md).

| Tờ | Nội dung duyệt |
| --- | --- |
| [A1 · Hình bóng](A1-hinh-bong.png) | Ba đường bao Skyline ở ×4 và ×1 trên nền sáng và tối. Giọt tím đã duyệt, tăng sáng thân tím và làm rõ dây ở cỡ nhỏ. |
| [A2 · Trạng thái](A2-trang-thai.png) | Năm mốc xuất hiện và năm mốc lơ lửng để thấy khung nhặt cố định. |
| [A3 · Bị nhặt](A3-bi-nhat.png) | Năm mốc xuyên qua, nổ, bay, ghi thưởng và viền vàng. Dải dưới dùng năm icon gốc ở 19 px. |
| [A4 · Đặt trong trận](A4-dat-trong-tran.png) | Ảnh nền Godot 960×540 và 640×360 của Cầu Vồng và Bến Mây. So bóng hiện tại với phương án bỏ. Có các ảnh cắt ×1 của khung 640×360 trên Bến Mây, Sân thượng và Tàu trời. |
| [A5 · Bản đồ nhỏ](A5-ban-do-nho.png) | Hình thoi tím viền chàm, tâm trắng. Kiểm ở 7×7 px, khác chấm vàng P2. |
| [A6 · Cơ chế](A6-co-che.png) | Điểm sinh dựa vào đường đạn cũ, khoảng cách tối thiểu, xuyên khung và nhận thưởng. |

## Số đo trên concept

- Mẫu đã duyệt **Giọt tím 22×40 px** gồm thân, dây và gói treo tại 960×540. Tại 640×360, hình khoảng **15×27 px**. Nhân vật chuẩn 28×42 px tại 960×540, nên bóng bằng 79% bề ngang và 95% chiều cao. Dù ngọc 26×38 px; Sao hồng 23,5×40 px. Đo biên ở mẫu ×4 tại ngưỡng alpha 50% rồi quy về ×1.
- Khung nhặt **30×30** đặt giữa tổng thể hình ở tư thế nghỉ. Phần trên và gói treo có thể vượt biên khung. Viền hình danh định **0,75 px** ở 960×540, tương ứng **1,5 px** ở 1920×1080. Ánh sáng trên trái, mảng màu phẳng.
- Dấu bản đồ nhỏ có đường bao danh định **10×10 px** ở 960×540, khoảng **7×7 px** ở 640×360.
- Bóng trang trí vàng hiện tại có đường kính **66 px** và tổng chiều cao khoảng **140 px**. Phương án đã chốt là bỏ bóng trang trí.

## Cơ chế và nhịp

- Chỗ sinh ở một điểm trên đường đạn lượt trước, cách từng người ≥120 px, cách mặt đất ≥60 px và ngoài địa hình đặc.
- Nở tại chỗ trong **280 ms**. Tia xuất trước, vầng sáng phồng lên, thân bóng hiện, nở vượt **1,15** rồi về **1,00**. Các mốc tờ A2 dùng easing out-back từ mốc vầng sáng.
- Khi lơ lửng, hình nhún **±2,5 px** quanh tâm trong chu kỳ **1,6 s**, dây và gói treo đung đưa nhẹ. Khung nhặt giữ nguyên. Bóng đứng yên trước gió và tồn tại tới khi có người nhặt.
- Đạn xuyên qua khung rồi tiếp tục bay. Người bắn nhận một lượt dùng miễn thể lực của một đạo cụ ngẫu nhiên. Nổ khoảng **120 ms** rồi icon bay **300 ms**. Dòng chữ “+ Tăng sát thương 30%” là ví dụ, ô thưởng sáng viền vàng cho đến khi người chơi dùng lượt miễn phí. Tờ A3 dùng vùng HUD minh họa riêng.
- Đầu lượt có **35%** khả năng sinh nếu lượt trước gây sát thương, với tối đa một bóng trên sân. Bảng đã chốt gồm **+1, +2, ×3, +20%, +30%** với trọng số đều nhau.

## Sửa sau khi duyệt cổng A

- Ô so cỡ A4 dùng chung đường cong bóng, dây và gói với A1. Dây có lõi kem mảnh để đọc trên nền đậm.
- A1 và A4 dùng thân tím sáng hơn, giữ nguyên đường bao 22×40 px và viền tối. A4 giữ ảnh bóng trang trí cũ để đối chiếu với Cầu Vồng sau khi bỏ.
- A5 chuyển dấu bóng sang tím viền chàm, tâm trắng ở hai cỡ. Bản cắt ×1 tại 640×360 dùng dấu đúng 7×7 px.

## Nguồn và dựng lại

Đã xem đủ [bốn ảnh tham chiếu mục 1b](../../../../../tham-chieu/sd-07/hop-thuong-gunny). Tờ 01 cho thứ tự tia → vầng sáng → vật hiện; tờ 02 cho độ bung khi nhặt; tờ 03 giúp đối chiếu hộp vàng 58×54, rương đỏ 50×50 và khung 30×30; tờ 04 cho cấu trúc tia quanh vầng. Hình bóng, gói giấy và dấu bản đồ nhỏ được vẽ bằng đường cong và các mảng phẳng có số đo. Chữ, số và thước do [script](dung_to.py) dựng, icon thưởng lấy từ bộ [đạo cụ gốc](../../../../../art/items/illustrated/).

Ảnh nguồn A4 dùng đường đạn thật từ hai kịch bản trong brief. [Kịch bản lấy nền](../source/capture_backgrounds.gd) dùng bố trí phát bắn tương ứng, giữ Bến Mây ở lực 36% để thấy người trong ảnh, rồi chụp trực tiếp cả hai cỡ qua Xvfb. Bản Cầu Vồng bỏ bóng trang trí dùng [lớp chỉ dùng khi chụp nguồn](../source/rainbow_background.gd). Tờ A4 ghép hình bóng lên các PNG nền bằng Pillow. Ba ảnh cắt còn lại lấy từ bộ chụp Godot [Sấm Sét v2](../../../../2026-12-14/sam-set-v2/).

Chạy lệnh sau tại gốc repo để dựng lại A1–A6 từ các PNG nguồn. Cần Python 3, Pillow, DejaVu Sans và gdk-pixbuf-thumbnailer với bộ đọc SVG.

```sh
python3 captures/2026-12-14/bong-bay-thuong/out/concept/dung_to.py
```
