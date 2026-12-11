# MB-6 · Tóc mặc định nữ T1 · Cổng B

Bob vàng mật ong T1 theo [ảnh khung gốc đã duyệt](../concept/khung-goc/) ngày 2026-12-10. Đối chiếu lớp mái và lọn gốc bằng cách ghép lại trên F2 trùng pixel với ảnh concept rồi gộp phần tóc nhìn thấy để vẽ trong một lớp. Gốc và cỡ lấy theo bảng đã chốt. Bản dưới mũ chính diện dùng nét tóc bob khoét dưới vành, lên màu vàng T1 và giữ hai lọn gốc, như [tờ phối đã duyệt](../concept/toc-nu-phoi.png). Bản dưới mũ góc ngang dùng phần khoét Phi công ở vùng nhìn thấy và giữ mái dưới vành NY tại vùng mũ Phi công che. Cả hai dùng chung một ảnh dưới mũ cho mỗi hướng. Lọn phía sau tai vẫn ở vị trí đã duyệt.

| Hướng | Gốc và cỡ vùng cắt (px) | Cỡ sprite (px) | Mốc trên khung gốc |
| --- | --- | --- | --- |
| Ngang | (217, 242), 1138×1068 | 569×534 | Chân mái (925, 514), đỉnh (726, 297), gáy (396, 926), tâm lọn gần (449, 969) |
| Thẳng | (335, 301), 1044×930 | 522×465 | Chân mái (930, 572), đỉnh (835, 340), gáy (504, 1052), hai tâm lọn (437, 1040) và (1262, 1040) |

Hộp biên dưới dùng tọa độ khung gốc, với mép phải và mép dưới tính đến pixel kế tiếp.

| Sprite | Hộp biên alpha ≥128 | Pixel alpha ≥128 ngoài vùng cắt | Tổng pixel alpha >0 ngoài vùng cắt |
| --- | --- | ---: | ---: |
| `hair_female_default_side.png` | (264, 296) → (1083, 1145) | 0 | 0 |
| `hair_female_default_side_under_hat.png` | (312, 598) → (999, 1145) | 0 | 0 |
| `hair_female_default_front.png` | (339, 347) → (1371, 1222) | 0 | 186 |
| `hair_female_default_front_under_hat.png` | (339, 623) → (1371, 1222) | 0 | 186 |

Vùng nới chính diện giữ trọn phần lọn rõ. Cả hai ảnh chính diện có 186 pixel alpha 1 bị cắt, vươn tối đa **8 px sang trái và 2 px xuống dưới**. Phần tóc trong vùng cắt có lề 4 px trái, 8 px phải và 9 px dưới, đo ở alpha ≥128. Alpha của tóc mô tả hình T1, nên phép so alpha với ảnh nam áp dụng cho [bộ mặt F2](../../mat-nu/ingame/GHI-CHU-INGAME.md).

`tools/fit_check.py` đạt bốn lần, với `hair_side` và `hair_front` cho cả hai trạng thái. Đưa sprite đã xuất về khung gốc bằng nhân đôi pixel và dán đúng gốc trước khi chạy. [Số liệu](fit-check.json) · [Ngang](fit-side.png) · [Ngang dưới mũ](fit-side-under-hat.png) · [Thẳng](fit-front.png) · [Thẳng dưới mũ](fit-front-under-hat.png)

## Ảnh Godot

Godot chụp trực tiếp từ viewport trên màn hình ảo Xvfb. Túi và thẻ Nhân vật ở Sảnh dùng khung vẽ hiện hành, với tỷ lệ mỗi người bằng 78% của khung một người để hai mẫu đứng cạnh nhau. Trận Bến Mây dùng tỷ lệ trận hiện hành, nữ P1 bên trái, nam P2 bên phải. Các biểu cảm trong ảnh là khung tĩnh được chọn trong cảnh preview. Kịch bản chỉ gắn lớp nháp trong bộ nhớ. [Kịch bản preview](../../../chup-cong-b.gd)

| Ca | Túi | Thẻ Nhân vật ở Sảnh | Trận · mặt thường |
| --- | --- | --- | --- |
| Không mũ | [960](godot/tui-khong-mu-960.png) · [640](godot/tui-khong-mu-640.png) | [960](godot/sanh-khong-mu-960.png) · [640](godot/sanh-khong-mu-640.png) | [960](godot/tran-khong-mu-normal-960.png) · [640](godot/tran-khong-mu-normal-640.png) |
| Kính Tròn | [960](godot/tui-kinh-tron-960.png) · [640](godot/tui-kinh-tron-640.png) | [960](godot/sanh-kinh-tron-960.png) · [640](godot/sanh-kinh-tron-640.png) | [960](godot/tran-kinh-tron-normal-960.png) · [640](godot/tran-kinh-tron-normal-640.png) |
| Phi công + Kính Tròn | [960](godot/tui-phi-cong-kinh-tron-960.png) · [640](godot/tui-phi-cong-kinh-tron-640.png) | [960](godot/sanh-phi-cong-kinh-tron-960.png) · [640](godot/sanh-phi-cong-kinh-tron-640.png) | [960](godot/tran-phi-cong-kinh-tron-normal-960.png) · [640](godot/tran-phi-cong-kinh-tron-normal-640.png) |
| NY + Kính Tròn | [960](godot/tui-ny-kinh-tron-960.png) · [640](godot/tui-ny-kinh-tron-640.png) | [960](godot/sanh-ny-kinh-tron-960.png) · [640](godot/sanh-ny-kinh-tron-640.png) | [960](godot/tran-ny-kinh-tron-normal-960.png) · [640](godot/tran-ny-kinh-tron-normal-640.png) |

- So lớp mũ, kính và tóc ở hai góc. [960×540](godot/phoi-mu-va-kinh-960.png) · [640×360](godot/phoi-mu-va-kinh-640.png)
- Bốn biểu cảm ngang. [960×540](../../mat-nu/ingame/godot/bieu-cam-ngang-960.png) · [640×360](../../mat-nu/ingame/godot/bieu-cam-ngang-640.png)
- Ảnh trận của từng phối có đủ `normal`, `blink`, `cry`, `sad`. [Thư mục ảnh Godot](godot/)

## Sau khi duyệt Cổng B

Claude chọn số `index` còn trống cho `hair_female_default`, đưa mục từ [layers-entry.json](layers-entry.json) vào `layers.json` và giữ gốc chính diện (335, 301) riêng cho T1. Dùng trường `under_hat` trên cả hai hướng. Cho `Catalog` chọn T1 làm mặc định khi `frame == "female"`, giữ lựa chọn tóc đang đeo nếu hợp lệ. Kiểm cùng chỗ chọn đầu theo `frame` trong [ghi chú F2](../../mat-nu/ingame/GHI-CHU-INGAME.md#sau-khi-duyệt-cổng-b). Tóc lắc quanh điểm buộc nằm ngoài bản đầu.
