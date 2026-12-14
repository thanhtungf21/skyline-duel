# MB-21 B3 · Lu Gạch, Phi công nam, Cầu Vồng

A3 đạt 15/15 lớp. Thân quỳ **90°**, gốc đầu nâng **10,07** và lùi **14,07** đơn vị so với nằm. Thân nửa **49,58°**, nâng **1,32** và lùi **0,75**. Đỉnh mũ tăng **10 px** trên bản ghép 960 ở sàn ngang. [Tờ ghép](../a3/01-ghep.png) · [Tờ nhịp](../a3/02-nhip-lu-gach.png) · [GIF 50 fps](../a3/02-nhip-lu-gach.gif) · [Kiểm A3](../a3/KIEM-A.md)

Mốc nhả **(13,25; −24,25)** cách tâm nắm **1,97 đơn vị**. Mốc ở trước cằm, theo tọa độ nhân vật quay phải. Bảng ghi độ dời tâm đạn tại các bước cùng tuổi trước khi chạm, khi giữ góc, lực và gió.

| Mốc so | Dời theo hướng ném | Dời lên | Độ lớn |
| --- | ---: | ---: | ---: |
| V2 (23,50; −16,65) | −10,25 | 7,60 | 12,76 |
| V1 (25,25; −13,00) | −12,00 | 11,25 | 16,45 |
| MB-19 (21,40; −8,60) | −8,15 | 15,65 | 17,64 |

Kịch bản chạy lại MatchRules tại ba mốc trên cho từng ghế, Thường/Pow và góc 20°/45°/70°. Mục 9 ghi độ dời điểm chạm, độ dời theo hướng ném và chênh thời gian chạm. Lượt ra ngoài sân được đánh dấu nếu thiếu điểm chạm để ghép cặp.

## Nhịp

| Pha | Khung | Thân | Thời lượng |
| --- | --- | --- | ---: |
| Nằm đầu đoạn | chong_cam | Nằm | 300 ms |
| Rút | nem_rut | Nằm | 115 ms |
| Ngắm | nem_ngam_nua | Nửa | 115 ms |
| Lấy đà 1 | nem_lay_da_1_nhom | Quỳ | 25 ms |
| Lấy đà 2 | nem_lay_da_2_nhom | Quỳ | 25 ms, giữ tới lúc thả |
| Nhả | nem_nha_nhom | Quỳ | 40 + 40 ms, sinh đạn đầu khung |
| Theo đà | nem_theo_da_nhom | Quỳ | 50 ms |
| Thu 1 | nem_ngam_nua | Nửa | 60 ms |
| Thu 2 | nem_rut | Nằm | 65 ms |
| Chống cằm | chong_cam | Nằm | 125 ms |

Giữ pha rút/ngắm 230 ms, lấy đà 50 ms, nhả 130 ms và thu 250 ms. Cảnh thử giữ tích lực 640 ms rồi thả tại lực 0,5. Mục 4 báo riêng từng bước đổi thân khi dựng và thu người. Giới hạn 4 đơn vị áp dụng cho các khung kề nhau trong cùng thân. [Dữ liệu nhịp](../a3/nhip.json) · [Rect, mốc và bảng màu](nhom.json)

## Chạy cảnh thử

Claude chạy từ gốc repo. Cảnh dùng Cầu Vồng và MatchRules thật. BattleAvatar vẽ tư thế nằm và lu lưng, StyleB vẽ đầu, HandLayer vẽ tay, vật cầm và vệt vung. Hai thân và 13 lớp tay lấy từ thư mục sprite của B3.

~~~sh
mb21="$PWD/captures/2026-12-11/mb21-nhom-nem/out/b3"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb21_nhom_nem.gd "$mb21" &&
python3 "$mb21/do-ingame.py" --out "$mb21"
~~~

- **manifest.json** lưu 12 lượt theo ghế, góc và chế độ. Mốc phóng lấy ngay từ vị trí đạn trong MatchRules sau khi thả.
- **gif/** có GIF toàn lượt ở 960×540 và 640×360, 50 fps, GIF cận ×4 chậm nửa tốc độ và tờ tám nhịp ở 45° cho bốn cặp ghế/chế độ. **frames/*/actual/** giữ ảnh ở tỉ lệ chơi.
- **do.json** ghi chín mục. Ở 70°, mặt và mũ được đo riêng bằng mặt nạ alpha, lấy mẫu mỗi 5 ms khi đạn còn gần người ném. Giao với bàn tay lúc trao vật được ghi kèm. Khoảng hở HP và huy hiệu dùng mặt nạ riêng. Kịch bản đo ghi báo cáo và xuất ảnh trước khi trả mã 1 nếu có mục trượt.
- Khi duyệt, xem gối, vai, cổ, tay lúc giữ cả lu Pow, lu đeo trên hai dốc và đường đạn ở 70°. Đối chiếu thước ngắm cùng bản 960 và 640.

## Việc khi tích hợp sau duyệt

1. Thêm hai thân, năm khung, rect, mốc cổ và mốc lu vào **hand_layer.json**. Cho HandLayer.frame chọn thân theo khung. Gắn vệt vung theo mốc nhả.
2. Chốt vị trí HP và huy hiệu bằng mục **8_hud_clearance** ở hai ghế và hai chế độ. Chiếu bản A3 lên dốc theo manifest B2 cho ước lượng sau, chờ PNG B3 xác nhận. Cả hai ghế dự kiến hở HP **−3,00 đơn vị** (−3,00 px ở 960 và −2,00 px ở 640), hở huy hiệu **+6,75 đơn vị** (+6,75 và +4,50 px). Để hở 1 đơn vị, dự trù nâng HP **4 đơn vị** (4,00 / 2,67 px) và nâng huy hiệu **0 đơn vị** (0 / 0 px). Chỉnh hai vị trí theo kết quả riêng của mỗi mặt nạ.
3. Nới **ACTOR_RECT** theo mục **6_readability**, ưu tiên bao cả hai hướng. Ước lượng từ hình A3 chiếu lên dốc là **3 đơn vị về sau** ở mỗi ghế và **4 xuống dưới** ở cả hai ghế (3 / 2 px ngang và 4 / 2,67 px dọc ở 960 / 640). Khung quỳ dự kiến vươn hơn khung nằm thật **13,5 đơn vị về sau và 6,75 lên trên**. Khung hiện tại đã thiếu khoảng 3,25 đơn vị ở đáy ngay trong dáng nằm. Đối chiếu thước ngắm sau khi nới.
4. Thêm **hold.hand.launch_point** đã duyệt, nối đến combat loadout qua **hold.launch_point**. Giữ đạn sinh ngay lúc nhả.
5. Rà và cập nhật các số phụ thuộc điểm phóng trong **match_rules_items**, **combat_power** và **ui_smoke**. Chạy lại cảnh Cầu Vồng hai ghế trước khi dùng chung dáng cho các vũ khí khác.

Chờ người dùng duyệt

## Kết quả chụp của Claude (2026-12-11)

Script chạy ngay, không lỗi. Mỗi lượt 176 khung, có 4 lượt. `do-ingame.py` báo trượt 2 mục.

| Mục | Kết quả | Ghi chú |
| --- | --- | --- |
| 1 Mốc phóng | Đạt | Lệch 0. Trên dốc, nắm cách tâm đạn **7,6 px** (thân xoay theo dốc, mốc phóng không xoay) |
| 2 Đường bay | Đạt | Ở 70°, viên đạn chạm tay trong 0–5 ms đầu (146 px ×4), không chạm đầu hay mũ |
| 3 Dưới đất | **Trượt** | Lu Pow khung 25–26 (thân nửa) lún 0,375 rồi **1,125 px** vào dốc, cả hai ghế |
| 4 Bước chuyển | Đạt | Bước dời khi đổi thân được báo riêng |
| 5 Cổ | Đạt | |
| 6 Độ đọc | Đạt | Mũ lên 10 px ở 960. Khi quỳ, khung bao nới trái 13,5, nới trên 6,75. Cần nới `ACTOR_RECT` trái 3 và đáy 4; phần đáy đã trượt sẵn từ dáng nằm |
| 7 Đối xứng | Đạt | |
| 8 HUD | **Trượt** | Mũ chồng thanh HP 2,75 → **nâng thanh HP 4 px ở 960, 3 px ở 640**. Cách huy hiệu 7, không cần nâng huy hiệu |
| 9 Điểm chạm | Ghi số | So với MB-19, điểm chạm lệch 64 ở 20°, 4,1 ở 45°, 4,7 ở 70° |

Ô vuông xám cạnh mũ ở ghế 1 là bảng ở chân cột bóng bay của map. Đầu nằm vốn che ô này, nay đầu quỳ dời đi nên ô lộ ra. Không phải lỗi sprite.
