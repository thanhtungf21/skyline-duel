# MB-18 · P2 · Cổng B

**Chờ người dùng duyệt** sau khi Claude chụp và đo. Sáu khung thân cầm, ba khung nằm, kịch bản chụp và script đo đã chuẩn bị. Bảng nháp bên dưới đo sprite nguồn bằng Pillow. Lượt bàn giao này theo yêu cầu mới, Claude chạy Godot/Xvfb và ghi kết quả nghiệm thu từ ảnh Godot.

## Lệnh bàn giao cho Claude

Chạy từ thư mục gốc Skyline Duel. Lệnh đầu tái dựng sprite bằng Python 3 và Pillow. Lệnh thứ hai dùng Xvfb qua trình chụp sẵn có của repo, chạy Godot với `--display-driver x11 --audio-driver Dummy` và ghi mọi ảnh vào `out/b/godot/`. Lệnh cuối đọc các lớp PNG của lần chụp.

```sh
mb18_out="$PWD/captures/2026-12-10/mb18-tay-ngan/out/b"
python3 "$mb18_out/dung-nhap.py" &&
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb18_p2_ingame.gd "$mb18_out" &&
python3 "$mb18_out/do-ingame.py"
```

Nếu Xvfb lỗi, ghi nguyên lệnh và lỗi vào ghi chú này rồi dừng. Nếu lệnh đo trả mã 1, đọc các CSV vừa xuất để xác định ca lệch. Xem ảnh gốc và crop ×3 để đánh giá ngón ôm chuôi, đường ra khỏi miệng nòng và khả năng đọc vật ném ở 640×360. Thước cạnh nhân vật được vẽ bằng `Node2D` và chỉ hiển thị. Dock dùng `MatchHUD` hiện tại và giữ mặt số nhận thao tác. Ca giữa loạt lấy lúc viên trước đã rơi, còn viên chờ phóng. Các ca 15°/45°/78° trong ma trận cố ý đưa cả góc nằm ngoài giới hạn của một số món để kiểm hình cầm cố định. Ca HUD tích lực dùng 30° trong giới hạn Pháo.

## Tài sản nháp và số đo

[Tờ thân](doi-chieu-tay.png) ghép sprite nguyên liệu. [Tờ thử cỡ vật ném](co-vat-nem.png) cho xem cỡ A, ×1,5, ×2 và cỡ chọn. [Tờ đối chiếu nguồn](doi-chieu-nguon.png) chứa hai tờ thân hiện tại và hai bản concept liên quan.

Các bộ giữ vai, cổ, thân và đế của tờ gốc. Khung cầm giữ `HOLD_ORIGIN (137; 177)`. Tay T1 được vẽ liền vào mỗi khung từ các khớp cổng A. Lớp ngón che chuôi và mặt nạ lòng bàn tay nằm riêng trong [sprite/](sprite/). Mảnh tay ghép nhô ở gáy của bản A được loại cùng lớp tay ghép. Các khung nằm có hai nắm T1 dưới cằm. [Tâm lòng tay theo hộp alpha, vùng lòng tay và gốc cắt](than-cam.json)

| Dáng | Tâm nắm thiết kế từ chân | Tâm lòng tay đo từ pixel nháp | Tệp theo bộ |
| --- | --- | --- | --- |
| Súng | (18,32; −4,90) | (18,40; −4,85) | `*-gun.png` |
| Vật ném | (18,16; −8,10) | (18,19; −8,19) | `*-throw.png` |
| Nằm | Hai nắm dưới cằm | Hai hộp alpha riêng trong JSON | `*-prone.png` |

### Pháo và điểm phóng

Chọn **Pháo 9°**, dịch ảnh vũ khí xuống 1 đơn vị theo trục dọc của sprite trước khi xoay. Giữ tâm tay T1, chỗ cầm trên sprite đổi từ (42; 108) sang (42; 96,64). Các ô dưới là số px giao vùng đầu trên hai lưới 960 / ×4, giống nhau khi lật trái và phải.

| Góc | Chỗ cầm A | Ảnh lùi 1 | Ảnh hạ 1 | Ảnh hạ 2 |
| --- | ---: | ---: | ---: | ---: |
| 8° | 2 / 23 | 5 / 58 | 0 / 0 | 0 / 0 |
| 9° | 2 / 27 | 6 / 70 | **0 / 0** | 0 / 0 |
| 10° | 3 / 30 | 5 / 72 | 0 / 0 | 0 / 0 |

[Đầy đủ vị trí đã thử, cả hai hướng, kèm mép thấp nhất của sprite](thu-hinh-hoc.csv). Ở 9°, mép dưới alpha của Pháo thấp hơn mốc chân khoảng 0,75 px trên lưới ×4. Cần xem cạnh địa hình trên ảnh Godot.

| Súng | X tính từ chân khi quay phải | Miệng nòng cao hơn chân ở 960 |
| --- | ---: | ---: |
| Pháo | 40,13 px | **10,00 px** |
| Lựu Đạn | 37,07 px | 13,33 px |
| Sấm Sét | 33,44 px | 11,45 px |
| Ống gió Mây | 38,12 px | 13,11 px |
| Ống gió Đồng | 38,32 px | 16,31 px |
| Ống gió Đất nung | 40,61 px | 13,90 px |
| Ống gió Bạc | 37,71 px | 8,35 px |
| Ống gió Cuộn | 39,51 px | 13,23 px |

Kiểm sơ bộ tia 45° trên lưới sprite ×12 thấy khoảng 0,83 px alpha ở Pháo, 4,50 px ở Lựu Đạn và 1,92 px ở Sấm Sét trong 8 px đầu. Cần nhìn dấu miệng nòng và phần đường đi xuyên ảnh ở đúng cỡ Godot. Mốc phóng Lựu Đạn và Sấm Sét vẫn theo bảng đã duyệt A. Kịch bản vẽ đúng 20 bước ở góc 45°, lực 26%, gió 0 bằng hàm bước bay hiện hành. Script đo ghi riêng pixel chạm ngay sau mốc, pixel đi vào lại và số bước chạm sàn phẳng. [Số đo tia nháp](tia-ra-nong-nhap.csv)

### Vật ném

Hai hệ số ×1,5 và ×2 được thử trước tại chỗ cầm A, sau đó điều chỉnh điểm đặt trong lòng tay để dùng hệ số trong bảng. Đo trước khi ghép ngón và đầu. Giữ nguyên hình khi bay. Boomerang Thường, Pow v1 và Tivi giữ dáng ở A. Các ca chọn của 16 hình đều **0 / 0 px** vùng đầu ở hai hướng trong phép đo nháp.

| Món | Cỡ chọn | UV chỗ cầm | Kích thước alpha ở lưới 960 ×4 quy về 960 | Cỡ dự kiến tại 640 |
| --- | ---: | ---: | ---: | ---: |
| Phi Tiêu | ×1,5 | (25; 31) | 18,25 × 8,00 | 12,17 × 5,33 |
| Lu Gạch | ×2 | (15; 22) | 18,75 × 11,00 | 12,50 × 7,33 |
| Tủ Thuốc | ×2 | (30; 31) | 22,25 × 11,00 | 14,83 × 7,33 |
| Túi Vũ Khí | ×2 | (15; 37) | 13,25 × 13,00 | 8,83 × 8,67 |
| Giỏ Đồ | ×2 | (15; 37) | 13,25 × 13,00 | 8,83 × 8,67 |

## Kết quả sẽ xuất từ Godot

| Tệp trong `out/b/` | Nội dung |
| --- | --- |
| `godot/cam-*.png` | 32 tờ ở 960 và 640, hai bộ đồ, hai hướng. Ba cột của rig hiện tại cạnh ba cột P2. Hai Boomerang có ô hiện tại ghi “Chưa có”. |
| `godot/tay-*-x3.png` | 64 ô chi tiết chỗ cầm, cắt nguyên pixel từ nguồn Godot ×3. |
| `godot/nam-*.png` | Hai tờ nằm chống cằm, ba bộ, hai hướng, có rig hiện tại cho Phi công và Nhẫn Giả Gió. |
| `godot/hud-*.png` | 22 khung Bến Mây với dock hiện hành. Lượt mình, xem đối thủ, hai mép, gần HP, tích lực, khoảng nghỉ +1/+2, đạn bay, hết trận, ngoài khung. |
| `godot/nong-*.png` | Bốn tờ điểm phóng và 20 bước bay của tám súng, kèm 16 ô chi tiết ×3 từ Godot. |
| `godot/masks/`, `godot/manifest.json` | Lớp tách độc lập và vùng đo. Ma trận có 384 ca ở 960/640 và 64 ca ×4 (dáng cố định đại diện ở 45°). |
| `chong-vung-dau-godot.csv`, `dang-co-dinh-godot.csv` | Pixel giao vùng đầu, giao lòng tay và pixel nhân vật/vũ khí khác so với 15°. |
| `thuoc-chong-silhouette-godot.csv`, `thuoc-trang-thai-godot.csv` | Pixel giao silhouette, HP, trạng thái hiện/ẩn, hoạt động của dial và độ dời thước. |
| `mieng-nong-godot.csv` | Độ cao, sai lệch dấu mốc Godot, độ khớp gốc đường bay và giao đường đi với thân súng/sàn. |

## Điểm trình người dùng sau khi có ảnh

- Xem Pháo 9° ở mép sân, vị trí ôm báng và điểm thoát đạn của ba món có dấu hiệu giao trên lưới nháp. Giữ mốc A hoặc giao sửa điểm phóng/miệng nòng ở bước sau tùy kết quả Godot.
- Xem Phi Tiêu, Túi Vũ Khí và Giỏ Đồ ở 640×360. Duyệt cỡ cầm và xem hai món hình tròn có phân biệt được bằng màu, viền và hình sáng.
- Xem cổ tay xa, ranh giới găng và nếp khuỷu của cả ba khung nằm. Cần tinh chỉnh viền nắm xa chỗ chạm nắm gần và đường gập vải ở khuỷu nếu bị nhập ở 640×360. Đế và đầu giữ theo khung gốc.
- Xem độ dời cả cụm thước cạnh HP và hai mép. Duyệt khả năng đọc ở 640×360 và màu kim đối thủ.

## Tệp dự kiến khi tích hợp sau duyệt

| Phần | Tệp và ca kiểm |
| --- | --- |
| Luật và dữ liệu | `battle/match_rules.gd`, `equipment/catalog.json`, `docs/rules/ballistics.md`, `tests/match_rules_items.gd`. Mốc phóng riêng tám súng, lật X, góc/lực, Pow, +1/+2, va chạm điểm phóng sát địa hình. |
| Avatar | `equipment/style_b_art.gd`, `equipment/battle_avatar.gd`, `equipment/battle_weapon_art.gd`, `equipment/weapon_fit.json`, tờ thân trong `art/equipment/body/chuan/`, `tests/avatar_layers.gd`. Kiểm khung cầm, lật hướng, tiếp xúc tay và nòng, chuyển thu/rút/bắn. |
| Canvas chuẩn | `art/equipment/body/chuan/fit/`, `tools/body_fit_layout.gd`, `tools/pack_body_sheet.py`, `tools/fit_check.py`, `docs/design/body-size-chuan.md`, `tests/body_fit.gd`. Hai vùng cầm, gốc cắt, vai và lòng tay, tách/ghép Phi công. |
| HUD | `battle/arena.gd`, `ui/match_hud.gd`, `ui/match_dock_art.gd`, `tests/ui_smoke.gd`. Đồng bộ góc, giới hạn, hướng, HP, tương tác dock, trạng thái lượt và +1/+2, render hai cỡ. |
| Tài liệu | Brief MB-5/MB-7, `docs/plan/sd-11-model-b-migration.md`, `docs/design/hub-and-hud.md`, `docs/STATUS.md` và `MEMORY.md`. |

Kiểm tra trong lượt này gồm chạy tái dựng sprite, đối chiếu 64 phép đo nháp, kiểm tra hàm đo ảnh bằng mẫu alpha nhỏ và đọc tĩnh kịch bản chụp. Việc chạy và xác minh toàn bộ Godot thuộc lượt bàn giao.

## Kết quả chụp Godot (Claude chạy 2026-12-10)

Lệnh bàn giao chạy xong: 142 ảnh trong `godot/`, Xvfb giải nén ở `~/.local/opt/xvfb`. Script đo trả mã 1 với các ca sau.

| Kiểm | Kết quả |
| --- | --- |
| Vùng đầu 960, 640 | 0 px ở 352/352 ca |
| Vùng đầu lưới ×4 (45°) | **Trượt 8 ca**: Ống gió Đất nung 2 px, Ống gió Bạc 1 px, hai bộ, hai hướng |
| Dáng cố định theo góc | 250 ca lệch 2–8 px so với 15° (vũ khí 2–5 px); nhìn ảnh không thấy đổi dáng, nghi khử răng cưa của thước sát nhân vật |
| Lòng tay chạm vũ khí | Mọi ca > 0 px |
| Miệng nòng | Sai lệch dấu mốc 0 px. **Lựu Đạn**: điểm phóng nằm trong miệng 3,96 px, đường bay cắt thân 6 px. Sấm Sét 2 px, Pháo, Bạc, Mây, Cuộn 1 px. Không ca nào chạm sàn |
| Pháo 9° | Miệng nòng cao 10,0 px (A: 7,5) |
| Thước | 0 px chồng silhouette, 0 ca HUD lệch trạng thái |

Ghi chú khi xem ảnh: dáng nằm P2 không còn vũ khí đeo lưng như bản hiện tại; Túi Vũ Khí, Giỏ Đồ cầm dạng viên tròn trơn, khác icon túi/giỏ của bản hiện tại.
