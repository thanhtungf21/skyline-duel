# Brief: Nimbus vũ khí, cổng B · Bản nháp ingame

Người dùng đã duyệt concept cổng A của vòng Nimbus (2026-12-15). Vòng phép xoay sau lưng
nhân vật theo mốc cường hóa vũ khí, thay ánh sáng hạng vũ khí hiện tại (vũng sáng, bong bóng,
sét đỏ đen trong `equipment/gear_rank.gd`). Đợt này dựng **bản nháp chạy trong Godot** để người
dùng duyệt cổng B.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`. Mọi tệp
mới (script, texture, ảnh) ghi vào `captures/2026-12-15/nimbus/out/ingame/`. Script Godot tạm
cũng để trong thư mục này, như `out/concept/chup-nen.gd` của lượt trước.

**Chỉ làm cổng B.** Cổng A đã duyệt, không vẽ lại concept. Trình xong thì **dừng**, chờ người
dùng duyệt. Sau đó Claude tích hợp theo `docs/workflow/asset-requests.md` bước 5.

## 1. Đọc trước

- `docs/workflow/asset-requests.md`: mục hai cổng duyệt.
- `docs/plan/sd-11-equipment.md`: mục "Hạng vũ khí theo cường hóa (+4, +8, +12)", gồm khối
  "Sẽ thay" và concept đã duyệt.
- Ảnh duyệt cổng A: `screenshots/sd-11/nimbus/v3-ba-moc-duyet.png`. Dùng hàng 1 (lam), hàng 2
  (lá A) và hàng 4 (đỏ A). Bỏ qua hàng 3 và hàng 5, hai phương án B đã bị loại.
- Mã dựng concept đã duyệt: `captures/2026-12-15/nimbus/v3-ba-moc/dung.py`. Mã này nạp nét vẽ
  từ `captures/2026-12-15/nimbus/out-v3-concept/ve-vfx.py`. Đây là **nguồn duy nhất** của hình
  vòng: xuất texture từ mã này, không vẽ lại bằng AI hay tay.
- `docs/design/gunny-reference-sources.md`, mục "Hào quang Nimbus theo cấp cường hóa": cơ chế
  gốc của DDTank 4.1 (ba lớp, tốc độ quay, chỉ hiện ở avatar).
- `equipment/figure_stage.gd`: `layout()` và `draw()`, chỗ mọi màn đặt nhân vật và vẽ ánh sáng
  hạng.
- `equipment/gear_rank.gd`: `tier_of()`, `tier_for()`, `figure_aura()`, `slot_border()`.
- `captures/2026-12-15/nimbus/out/concept/chup-nen.gd` và `anh-nen/so-do.json`: lượt trước đã
  chụp nền và avatar tách lớp của sáu khung. Dùng lại cách dựng màn và tách lớp này.
- `docs/workflow/screen-capture.md`: chụp trên màn hình ảo bằng Xvfb, không mở cửa sổ desktop.

## 2. Đặc tả đã duyệt

| Mục | Lam | Lá | Đỏ |
| --- | --- | --- | --- |
| Mốc vũ khí | +4 đến +7 | +8 đến +11 | +12 trở lên |
| Hình (theo `dung.py`) | Vành văn tự bản rộng: hai hàng chữ, viền trong lùi vào (`draw_tide_wide`) | Vòng đôi có sao tám cánh và mắt ở tâm (v3 mốc 2, layer `(1, 0)`) | Hai lớp: vành văn tự (layer `(2, 0)`) và ấn lục giác thu nhỏ 0,73 (layer `(2, 1)`) |
| Số lớp, chiều quay | 1 lớp, chiều kim đồng hồ | 1 lớp, chiều kim đồng hồ | Vành ngược chiều kim đồng hồ, ấn lục giác thuận chiều |
| Chu kỳ một vòng | 22 s | 14 s | 9 s mỗi lớp |
| Màu trên nền sáng | Như `LAM` trong `dung.py`, không viền tối | Xanh lá đậm và viền tối mảnh (`LIGHT["la"]`) | Đỏ thẫm và viền gần đen (`LIGHT["do"]`) |

Vị trí và cỡ, áp cho mọi khung:

- Vòng nằm **sau** nhân vật, chỉ một lớp sau. Không có phần nào vẽ đè lên người.
- Gọi H là khoảng từ chân tới đỉnh mũ. Mép dưới của phần vòng nhìn thấy cao hơn chân 0,10 H,
  mép trên cao hơn đỉnh mũ 0,15 H. Vậy đường kính nhìn thấy bằng 1,05 H và tâm cách chân 0,625 H.
- Trong concept, H đo theo alpha của avatar có mũ hiện tại. Trong game, đỉnh mũ thay đổi theo mũ
  (`HEAD_TOP` 64 là mũ cao nhất). Hãy đo H của mọi mũ, tóc trong catalog ở scale 1. Đề xuất một
  hằng số H theo đơn vị rig (ví dụ trung vị), để vòng không đổi cỡ khi đổi mũ. Ghi bảng đo vào
  `GHI-CHU-INGAME.md` và dùng hằng số đó cho bản nháp.
- Chỉ hiện ở avatar (Túi, thẻ Nhân vật, Cửa hàng, ghế Phòng chờ). Không vẽ trong trận.
- Bản nháp **bỏ hẳn** ánh sáng hạng cũ (vũng sáng, bong bóng, sét) ở mọi khung có Nimbus.
  Sét quanh người sẽ chuyển sang mũ và áo trong một đợt sau, không làm ở đây.

## 3. Cổng B phải trình (`out/ingame/`)

| # | Tệp | Nội dung |
| --- | --- | --- |
| 1 | `xuat-texture.py`, `texture/` | Xuất texture RGBA trộn thường từ `dung.py`, có viền tối của lá và đỏ: `nimbus_lam.png`, `nimbus_la.png`, `nimbus_do_vanh.png`, `nimbus_do_an.png`. Mỗi tệp có bản 512 px và 256 px (`*_256.png`). Ảnh vuông, tâm vòng ở giữa ảnh. Ghi tỉ lệ "đường kính nhìn thấy / cạnh ảnh" của từng tệp. Được tách hàm trong `dung.py` (thêm `if __name__ == "__main__"`), nhưng `v3-ba-moc-3.png` dựng lại phải giống hệt. |
| 2 | `nimbus_nhap.gd` | Hàm vẽ tạm, cùng chữ ký với `GearRank.figure_aura`: `(canvas, feet, scale, tier, time, front)`. Hàm vẽ texture xoay bằng `draw_set_transform` rồi `draw_texture_rect`. Texture bật filter linear và mipmap. Dùng bản 256 khi đường kính trên màn nhỏ hơn khoảng 180 px. `front = true` không vẽ gì. |
| 3 | `chup-ingame.gd`, `tren-man-that.png` | Dựng **màn thật** của game như `chup-nen.gd`, thay `figure_aura` bằng `nimbus_nhap.gd` qua callable vẽ riêng, không sửa mã game. Chụp sáu khung (Túi, thẻ Nhân vật, Cửa hàng, ghế lớn, ghế nhỏ, ghế nhỏ ở 640×360) × ba mốc. Mỗi khung chụp ở 960×540 và 640×360. Tờ ghép có ô cỡ thật và ô phóng 2× của vùng khung. |
| 4 | `chuyen-dong/*.gif` | Mỗi mốc một GIF ở khung Túi và một GIF ở ghế nhỏ. Khung hình lấy từ Godot, không ghép bằng PIL. Dài đủ một chu kỳ (đỏ: 9 s) hoặc ít nhất 6 s, 30 fps. Ghi số đo: góc quay sau 1 s khớp chu kỳ trong bảng. |
| 5 | `so-sanh-concept.png` | Mỗi mốc một hàng: ô concept đã duyệt cạnh ô Godot, cùng khung, cùng cỡ phóng. Đánh dấu chỗ lệch (màu, độ đậm, vị trí, cỡ). |
| 6 | `vua-khung.png` | Mọi khung: viền khung và vòng tròn đường kính nhìn thấy vẽ đè bằng script. Đo số px vòng vượt mép khung hoặc chạm nhãn (ví dụ huy hiệu "Chủ phòng" ở ghế nhỏ). Nếu vượt, trình thêm bản nháp với đề xuất hằng số `FigureStage` mới (`REACH`, `POOL_DEPTH`, `LIGHT_UNIT`) kèm bảng trước/sau. Chỉ đổi trong bản nháp. |
| 7 | `vien-o-tui.png` | Viền ô trong Túi (`slot_border`) hiện dùng vàng, tím, đỏ. Trình hai phương án cạnh nhau: giữ màu cũ, và đổi sang lam, lá, đỏ khớp Nimbus. Chụp ô có món +5, +9, +12. Người dùng chọn. |
| 8 | `GHI-CHU-INGAME.md` | Hằng số H đã chọn và bảng đo mũ. Tỉ lệ texture. Kết quả đo chu kỳ quay. Chỗ lệch so với concept. Chi phí vẽ (số draw call, bộ nhớ texture). Danh sách việc khi tích hợp: tệp cần sửa, hàm thay `figure_aura`, chỗ đặt texture trong `art/`, test cần cập nhật. |

Yêu cầu chung:

- Mọi nhãn, thước và vòng đo vẽ đè bằng script (PIL hoặc Godot), không dùng AI.
- Chụp trên màn hình ảo: `xvfb-run -a godot --path . --display-driver x11 --audio-driver Dummy
  --script <script>`. Không mở cửa sổ trên desktop.
- Hồ sơ người chơi dùng để chụp: vũ khí đang đeo đặt cấp +5, +9 và +12 bằng dữ liệu giả trong
  script, không ghi vào save thật.
- Không thêm hạt, tia hay quầng ngoài concept đã duyệt. Được thêm "thở" nhẹ (độ đậm dao động
  không quá ±8%, chu kỳ khoảng 2,5 s) **chỉ khi** có bản không thở đặt cạnh để người dùng chọn.

Trình xong thì **dừng**. Liệt kê những điểm người dùng cần chọn: hằng số H, nới khung hay không,
màu viền ô Túi, có thở hay không.

## 4. Ràng buộc

- Không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`, `project.godot`. Không commit.
- Không chép ảnh, họa tiết hay chữ của DDTank hoặc Gunny. Hình vòng chỉ lấy từ `dung.py`.
- Không xóa tệp có sẵn trong `captures/2026-12-15/nimbus/` (các thư mục `out-v1/`,
  `out-v3-concept/`, `out/concept/`, `v3-ba-moc/`).
- Ảnh để trong `captures/` và không đưa vào `screenshots/`. Claude sẽ chọn ảnh cần giữ sau khi
  người dùng duyệt.
- Thiếu Xvfb hoặc Godot thì dừng và báo điều kiện còn thiếu, không chụp bằng cửa sổ desktop.
