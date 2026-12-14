# SD-07 · Bóng bay thưởng · Cổng B

**14-12-2026 · Cổng B lần 2 · Chờ duyệt.** Giọt tím 22×40 px theo [concept đã sửa](../concept/README.md). Nền Cầu Vồng trong bản nháp đã bỏ bóng trang trí. Các quyết định về sinh 35%, tối đa một bóng và bảng thưởng đồng xác suất được ghi trong [thiết kế](../../../../../docs/design/bong-bay-thuong-dao-cu.md#đề-xuất-cơ-chế-cho-skyline-1v1).

## Ảnh duyệt

| Sân | Bóng đang lơ lửng | Đã nhận thưởng |
| --- | --- | --- |
| Cầu Vồng | [960×540](render/cau-vong-960.png) · [640×360](render/cau-vong-640.png) | [960×540](render/cau-vong-960-nhan-thuong.png) · [640×360](render/cau-vong-640-nhan-thuong.png) |
| Bến Mây | [960×540](render/ben-may-960.png) · [640×360](render/ben-may-640.png) | [960×540](render/ben-may-960-nhan-thuong.png) · [640×360](render/ben-may-640-nhan-thuong.png) |

[B2 · Bảng nhịp hoạt ảnh](B2-nhip-hoat-anh.png) ghép 15 mốc của Bến Mây. [Các ảnh cắt Godot](render/moc/) có cùng 15 mốc ở cả hai sân và hai cỡ. Hàng lơ lửng hiện thêm khung kiểm 30×30. Ảnh trận chính ẩn khung kiểm.

## Sprite PNG trong suốt

| Tệp | Bố cục |
| --- | --- |
| [giot-tim.png](sprites/giot-tim.png) | 13 tư thế dây và gói treo lệch −0,75 tới +0,75 px. Ô số 6 (đếm từ 0) là dáng giữa. |
| [xuat-hien.png](sprites/xuat-hien.png) | 5 khung hoàn chỉnh tại 0, 55, 118, 169 và 280 ms. |
| [tia-va-vang.png](sprites/tia-va-vang.png) | 5 khung lớp tia và vầng sáng. Godot ghép lớp này với thân bóng để nội suy scale out-back liên tục. |
| [bung-no.png](sprites/bung-no.png) | 5 khung nổ tại 0, 28, 55, 91 và 119 ms. Hiệu ứng kết thúc tại 120 ms. |
| [dau-ban-do-10.png](sprites/dau-ban-do-10.png) · [dau-ban-do-7.png](sprites/dau-ban-do-7.png) | Dấu hình thoi tím với tâm trắng cho hai cỡ HUD. |

Các atlas có ô 256×256, tâm (128, 128), tương ứng vùng vẽ 64×64 tại 960×540. Sprite Giọt tím giữa có biên alpha 50% rộng 22 px, cao 40 px ở cỡ trận. Icon +30% dùng trực tiếp ảnh đạo cụ [damage_30.png](../../../../../art/items/illustrated/damage_30.png).

## Khác với concept và phạm vi kiểm

- Giữ hình Giọt tím đã sửa ở cổng A, 280 ms cho pha nở, đỉnh xấp xỉ 1,15 rồi ổn định về 1,00. Godot nội suy giữa các lớp sáng. Tờ A2 trình từng mốc tĩnh.
- Thân nhún ±2,5 px theo chu kỳ 1,6 giây. Dây chuyển qua 13 tư thế trong khi khung nhặt có cùng tọa độ ở mọi ảnh. Dấu bản đồ nhỏ dùng PNG đúng kích thước ở mỗi viewport, nên hình thoi 7×7 giữ được lõi trắng.
- A3 dùng thanh đạo cụ sơ đồ. Bản Godot dùng ô số **6 · +30%** của ảnh HUD gốc, với icon bay trong 300 ms và dòng thưởng phía trên điểm nhặt. Ô đó hiện icon màu gốc, viền vàng dày 2 px và quầng ngoài 2,5 px tại 960×540. Dấu bản đồ nhỏ biến mất ở mốc nhặt.
- Kịch bản nguồn giữ góc máy và lấy mốc khi tâm đạn thật nằm trong khung. Tâm đạn ở Cầu Vồng là (425,67; 229,96), ở Bến Mây là (481,79; 285,20), theo tọa độ logic 960×540. Các ảnh kế tiếp lấy đạn và vệt đã đi tiếp, rồi giữ HUD P1 nếu đạn đã chạm địa hình trước mốc cuối. Vụ nổ của bóng, dòng thưởng và viền vàng chạy trong kịch bản trình diễn. Luật xác suất, va chạm nhận thưởng và lượt miễn thể lực sẽ được nối sau khi duyệt.

## Sửa sau lượt rà 1

1. **Lượt người nhận.** Kịch bản nguồn giữ volley của P1 đến hết loạt ảnh. Vẫn bước mô phỏng đạn thật tới khi chạm. Ở Bến Mây, đạn chạm tháp sau 367 ms. Hình nền giữ ở mốc chạm trong lúc hiệu ứng nhận thưởng chạy tới 420 ms. Ở Cầu Vồng, đạn vẫn bay tại 420 ms. Cả bốn ảnh nhận thưởng dùng HUD lượt P1, dòng thưởng nằm riêng và banner đổi lượt được ẩn.
2. **Vầng sáng.** Vầng mốc 118 ms dùng kem **#FFF4CF**, alpha giảm theo bán kính, tâm sáng và tan dần ở mép. Mốc 55 ms cũng dùng quầng kem. Giữ thứ tự tia → vầng → thân và thời lượng 280 ms.
3. **Vụ nổ.** Vòng đạt **40 px ở 55 ms**, tối đa **43 px** theo hình học ở khung cuối tại 960×540. Tia vươn xa hơn vòng. Khung cuối giữ vàng **#FFC34A** và tím **#C866FF**, độ mờ thay đổi bằng alpha. Hiệu ứng kết thúc ở 120 ms và nằm trong vùng sân.
4. **Ô thưởng.** Viền ô +30% dày **2 px**, quầng vàng nhẹ lan **2,5 px** ở 960×540, tương ứng khoảng **1,33 px** và **1,67 px** ở 640×360. Icon trong ô được bỏ làm tối và giữ màu nguyên bản. Các ô còn lại dùng trạng thái của HUD P1.

## Dựng lại

Chạy tại gốc repo với Godot, Xvfb, Python 3, Pillow và gdk-pixbuf-thumbnailer:

    BASE=captures/2026-12-14/bong-bay-thuong/out
    PYTHONDONTWRITEBYTECODE=1 python3 "$BASE/ingame/xuat_sprite.py"
    tools/capture-script.sh "res://$BASE/source/capture_backgrounds.gd" "$BASE/source"
    PICKUP_ONLY=1 tools/capture-script.sh "res://$BASE/source/capture_backgrounds.gd" "$BASE/source"
    tools/capture-script.sh "res://$BASE/ingame/chup.gd" "$BASE/ingame/render"
    PYTHONDONTWRITEBYTECODE=1 python3 "$BASE/ingame/dung_bang.py"

[xuat_sprite.py](xuat_sprite.py) xuất atlas từ đường cong concept. [capture_backgrounds.gd](../source/capture_backgrounds.gd) chụp cảnh nguồn. [chup.gd](chup.gd) dựng và chụp lớp xem thử. [dung_bang.py](dung_bang.py) đặt ảnh cắt, nhãn và số đo lên tờ B2.
