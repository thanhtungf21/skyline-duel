# MB-21 B2 · Lu Gạch, Phi công nam, Cầu Vồng

Đỉnh nhổm đạt **59,80°**, gốc đầu nâng **6,50 đơn vị** và đỉnh mũ lên **7 px ở 960** trên tờ ghép. Thân nửa nâng đầu **3,25 đơn vị**, đo được **50,62°**. Với mốc gối đã đo và giới hạn tiến cổ 4 đơn vị, góc nhỏ nhất để nâng đầu 3 đơn vị là 43,78°. Bản này giữ độ nâng và giới hạn dời cổ để chuyển giữa các tư thế. Cẳng chân sau gối giữ 100% điểm ảnh. [Tờ ghép V1 và V2](../a2/01-ghep.png) · [Tờ nhịp](../a2/02-nhip-lu-gach.png) · [GIF 50 fps](../a2/02-nhip-lu-gach.gif) · [Kiểm A2](../a2/KIEM-A.md)

Mốc nhả **(23,50; −16,65)** cách tâm nắm **1,69 đơn vị** trên canvas căn. Chênh mốc ở cùng hướng ném:

| Mốc so | Dịch theo hướng ném | Dịch lên | Khoảng cách |
| --- | ---: | ---: | ---: |
| V1 (25,25; −13,0) | −1,75 | 3,65 | 4,05 |
| MB-19 (21,4; −8,6) | +2,10 | 8,05 | 8,32 |

Các số trên là độ dời mốc và là độ dời của tâm đạn tại các bước bay cùng tuổi trước khi va chạm, khi giữ nguyên lực, góc và gió. Điểm chạm có thể khác vì hai đạn gặp địa hình ở thời điểm khác nhau. Khi chạy, một bộ `MatchRules` riêng cho mỗi mốc và mỗi lượt sẽ xuất điểm chạm thực. `do.json` ghi theo ghế, Thường/Pow và góc 20°, 45°, 70°, gồm vectơ chênh trong tọa độ sân, độ lớn, độ dời xuôi theo hướng ném và chênh thời gian chạm.

## Nhịp

| Pha | Khung | Thân | Thời lượng |
| --- | --- | --- | ---: |
| Nằm | `chong_cam` | Nằm | 300 ms dẫn trong đoạn chụp |
| Rút | `nem_rut` | Nằm | 115 ms |
| Ngắm | `nem_ngam_nua` | Nửa | 115 ms |
| Lấy đà 1 | `nem_lay_da_1_nhom` | Nhổm | 25 ms |
| Lấy đà 2 | `nem_lay_da_2_nhom` | Nhổm | 25 ms, giữ tới lúc thả |
| Nhả | `nem_nha_nhom` | Nhổm | 40 + 40 ms, đạn sinh đầu khung |
| Theo đà | `nem_theo_da_nhom` | Nhổm | 50 ms còn lại của pha nhả |
| Thu 1 | `nem_ngam_nua` | Nửa | 60 ms |
| Thu 2 | `nem_rut` | Nằm | 65 ms |
| Chống cằm | `chong_cam` | Nằm | 125 ms |

Các tổng pha 230/50/130/250 ms và cách chia pha thu lấy từ V1. Đoạn chụp giữ tích lực 640 ms, rồi dùng lực 0,5 khi thả. Bước dời lớn nhất của gốc cổ là **3,98** đơn vị và của tâm nắm là **3,94** đơn vị theo dữ liệu khung. [Dữ liệu nhịp](../a2/nhip.json) · [Rect, mốc và bảng màu](nhom.json)

## Chạy cảnh thử

Claude chạy từ gốc repo. Kịch bản đọc trực tiếp PNG trong `out/b2/sprite/`. Hai thân và năm khung dùng riêng trong tiến trình chụp. Cảnh dùng `BattleAvatar` cho tư thế nằm, `HandLayer` cho tay, vật cầm và vệt vung, `StyleB` cho đầu, và `BattleAvatar._draw_carried` cho lu lưng.

```sh
mb21="$PWD/captures/2026-12-11/mb21-nhom-nem/out/b2"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb21_nhom_nem.gd "$mb21" &&
python3 "$mb21/do-ingame.py" --out "$mb21"
```

- `manifest.json` có hai ghế × ba góc × hai chế độ, không gió. Vị trí đầu mỗi lượt lấy ngay từ `state.flights[0].position`. Mốc V1 và MB-19 được chạy lại với cùng điều kiện.
- `gif/` xuất GIF toàn lượt 960 và 640 ở 50 fps với camera cố định ôm người ném và điểm chạm, GIF cận ×4 chậm nửa tốc độ và tờ 8 nhịp ở góc 45° cho từng ghế và chế độ. `frames/*/actual/` có ảnh đứng ở tỉ lệ chơi.
- `do.json` ghi chín mục gồm mốc phóng, đường bay, dốc thật dưới thân và lu, bước chuyển, tiếp xúc đầu–thân, độ đọc và thước ngắm, đối xứng, khoảng hở thanh HP và chênh điểm chạm. Nếu một mục trượt, script vẫn xuất báo cáo và ảnh rồi trả mã 1. Nếu lượt bay ra sân, mục điểm chạm ghi rõ thiếu cặp điểm.
- Đã tự kiểm A2, cú pháp Python và luồng đo/xuất ảnh với dữ liệu giả lập. PNG từ Godot và số đo ingame cần lượt chụp trên.

## Xem khi duyệt

- So dáng nằm → nửa → nhổm ở 960 và 640, rồi xem đầu gối, vai và chỗ cằm chạm áo trong ảnh ×4.
- Xem gạch và lu Pow ở hai khung lấy đà, đường đạn ngay khi nhả ở 20°/45°/70°, và lu lưng ở cả hai dốc. Đối chiếu độ đọc với thước ngắm và thanh HP.

## Việc khi tích hợp sau duyệt

1. Thêm hai thân, năm khung và rect vào `hand_layer.json`. Cho `HandLayer.frame` chọn thân theo khung. Gắn đầu, lu lưng và vệt vung theo số đo đã duyệt.
2. Bản ghép Pillow theo mặt tiếp xúc hai dốc đặt đỉnh mũ nhổm khoảng **49 đơn vị trên chân**, còn đáy thanh HP hiện tại **47 đơn vị trên chân**. Khoảng hở ước tính ở cả ghế 0 và ghế 1 là **−2 đơn vị**, tương ứng **−2 px ở 960** và **−1,33 px ở 640**. Dự kiến nâng thanh HP **3 đơn vị** (3 px / 2 px ở hai cỡ) để còn khoảng hở 1 đơn vị. Chốt mức nâng theo `8_hp_clearance` sau khi chụp, rồi chỉnh vị trí thanh HP trong Arena.
3. Thêm `hold.hand.launch_point` và nối vào đường đọc `hold.launch_point` của combat loadout. Giữ đạn sinh ngay lúc nhả.
4. Đối chiếu số trong `match_rules_items`, `combat_power` và `ui_smoke` theo mốc được duyệt. Chạy lại cảnh Cầu Vồng hai ghế trước khi mở cùng dáng cho các vũ khí ném khác.

Chờ người dùng duyệt

## Kết quả chụp của Claude (2026-12-11)

Lần chạy đầu lỗi `Parse Error: Cannot assign a new value to a constant` ở dòng 257 và 268: gán thẳng vào `HAND.DATA.data.bodies[...]`/`frames[...]`. Claude sửa bằng biến cục bộ `live_bodies`/`live_frames` (Dictionary tham chiếu nên kết quả như cũ), ở cả `tools/captures/sd11_mb21_nhom_nem.gd` và bản sao trong `out/b2/`. Chạy lại: 4 lượt × 176 khung, `do-ingame.py` trả mã 1.

| Mục | Kết quả | Ghi chú |
| --- | --- | --- |
| 1 Mốc phóng | Đạt | Lệch 0,0 ở mọi ghế, góc, chế độ |
| 2 Đường bay | Đạt | Không cắt thân, không chạm đất sớm |
| 3 Dưới đất | Trượt nhẹ | Lu Pow khung 26 thấp hơn mặt dốc 0,125 px, cả hai ghế. Dưới một điểm ảnh |
| 4 Bước chuyển | Đạt | |
| 5 Cổ | Đạt | |
| 6 Độ đọc | Trượt theo luật đo | Mũ lên 6 px ở 960, 4 px ở 640. Khung chọn `ACTOR_RECT` trượt cả ở dáng nằm cũ (chân 464–465 > 462), không do V2. Nhổm chạm vùng huy hiệu 198 px ×4 |
| 7 Đối xứng | Đạt | Lệch 0 |
| 8 Thanh HP | Trượt như dự báo | Mũ chồng thanh HP 2 đơn vị ở khung 27–51. Cần nâng thanh HP 3 đơn vị (3 px ở 960, 2 px ở 640) khi tích hợp |
| 9 Điểm chạm | Ghi số | Góc 20°: xa hơn MB-19 43,6, xa hơn V1 11,2 |

Ảnh cần xem: `gif/ghe-*-45-8-nhip.png`, `gif/ghe-*-45-960.gif`, `gif/ghe-*-45-close.gif`.
