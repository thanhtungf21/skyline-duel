# Brief: MB-18 · Tay ngắn theo tỉ lệ DDTank 4.1

> **Đã thay bằng `BRIEF-P2.md` (2026-12-10).** Cổng A ở brief này chỉ còn giá trị cho tỉ lệ tay: người dùng duyệt T1.

Tay model B đang dài: bắp tay 9,3 + cẳng tay 12,0 px ở 960×540, khoảng 0,65 H (H = 33 px, đỉnh sọ tới cằm).
DDTank 4.1 chỉ khoảng 0,35–0,4 H: nắm tay tròn to, cẳng tay ngắn, cầm ngang ngực, không lên ngang mặt.
Phân tích và danh sách phần bị ảnh hưởng: `docs/plan/sd-11-model-b-migration.md`, mục "MB-18 · Tay ngắn theo tỉ lệ DDTank 4.1".

Mọi kết quả ghi vào `captures/2026-12-10/mb18-tay-ngan/out/`. Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`. Không commit.

## Điểm dừng
1. **A · Concept tay mới**: trình rồi dừng.
2. **B · Nháp ingame**: chỉ làm khi A đã duyệt; trình rồi dừng.
3. Tích hợp: việc riêng sau khi B duyệt, không thuộc brief này.

## Đọc trước
- Mục MB-13 và MB-18 trong kế hoạch model B; `captures/2026-12-10/tay-cam-goc/out/CONCEPT.md` (cách làm tờ tay cầm lần trước)
- `docs/design/body-size-chuan.md` (H, ma-nơ-canh, `fit_check`)
- `equipment/style_b_art.gd`: `UPPER_ARM`, `FOREARM`, `arm_lengths`, `arm_joints`, `shoulder`
- `battle/match_rules.gd`: `HOLD_SHOULDER`, `HOLD_REACH`, `HOLD_ARM_DEGREES`, `hold_fist`, `hold_muzzle`
- `art/equipment/body/chuan/fit/body_hold.png`, `body_hold-guide.png`, `zones/` (vùng đầu)
- Tham chiếu tỉ lệ, chỉ học tỉ lệ, không chép hình: `tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png`, `05-...-nu-sprite.png`

## A · Concept (`out/a/`)
Dựng bằng script (Pillow hoặc cảnh Godot tạm), từ mảnh tay hiện có co lại theo chiều dài. Chưa dùng ImageGen.

1. **Ba phương án tay** trên ma-nơ-canh `body_hold`, cùng thước H:
   - T1: tới nắm tay 0,45 H, nắm tay 0,22 H
   - T2: tới nắm tay 0,40 H (bắp tay 0,18 H, cẳng tay 0,15 H), nắm tay 0,24 H
   - T3: tới nắm tay 0,35 H, nắm tay 0,25 H (gần DDTank nhất)
   Đặt tay hiện tại (0,65 H) cạnh để so.
2. **Tờ góc ngắm** cho mỗi phương án: Pháo, Lựu Đạn (cầm tay) và Phi Tiêu (ném, điểm phóng cố định), cùng Boomerang B Thường và Pow v1
   (`captures/2026-12-10/vu-khi-boomerang/out/a1/nguon/b-thuong.png`, `b-pow.png`). Góc 0°, 45°, 78°, cả hai hướng.
   Đánh dấu vai, khuỷu, nắm tay, đầu nòng. Ghi số px vũ khí chồng lên vùng đầu: **phải bằng 0** ở mọi ô.
3. **Điểm phóng**: với mỗi phương án, tính `HOLD_REACH` và `HOLD_ARM_DEGREES` mới sao cho nắm tay ở ngang ngực hoặc dưới cằm.
   Lập bảng đầu nòng cũ và mới của 8 vũ khí cầm tay ở 15°, 45°, 78°, kèm độ dời (px). Chỉ tính, không sửa `match_rules.gd`.
4. **Dáng nằm**: tay hiện tại so với tay chống cằm như DDTank, cho phương án khuyến nghị.
5. **Chính diện** (`body_front` Phi công): ghi tay vẽ liền trong thân có lệch tỉ lệ mới không. Chỉ nhận xét, không vẽ lại.
6. **Cỡ trận**: 960×540 và 640×360 trên nền sân, phương án khuyến nghị cạnh tay hiện tại. Thêm ô phóng ×3, phóng từ bản render lớn, không phóng từ khung 640.
7. `out/a/DUYET.md`: bảng số đo, khuyến nghị kèm lý do, danh sách tệp phải vẽ lại khi tích hợp
   (tay áo trên `body_hold` Phi công, `body_ninja_hold`, ma-nơ-canh, phần tay của brief MB-5 và MB-7). Ghi "Chờ người dùng duyệt".

Trình xong thì **dừng**.

## B · Nháp ingame (`out/b/`), chỉ khi A đã duyệt
- Vẽ lại mảnh bắp tay, cẳng tay, nắm tay theo phương án đã chọn cho Phi công và Nhẫn Giả Gió.
  Dùng ImageGen vẽ đè trên ma-nơ-canh, căn bằng `align_to_mannequin.py`, kiểm bằng `fit_check`.
- Chụp bằng cảnh preview tạm trên màn hình ảo (`docs/workflow/screen-capture.md`) ở 960×540 và 640×360:
  dải ngắm 15° → 78° mỗi 3° cho Pháo, Lựu Đạn, Sấm Sét; ném Phi Tiêu; nằm; cả hai hướng.
- `out/b/GHI-CHU-INGAME.md`: số mới cho `UPPER_ARM`, `FOREARM`, `HOLD_*`, `muzzle_from_grip` cần đo lại,
  test sẽ đổi (`avatar_layers`, `body_fit`, `match_rules_items`, `ui_smoke`), chỗ lệch concept.

Trình xong thì **dừng**.

## Ràng buộc
- Chữ, thước, số đo vẽ bằng PIL. Không để AI vẽ chữ số.
- Không tự đổi tiêu chí: vũ khí không chồng vùng đầu là bắt buộc. Muốn nới phải hỏi người dùng.
- Không tự ghi "đã duyệt".
- Không chép hình nhân vật DDTank, chỉ lấy tỉ lệ.
- Ghi prompt ImageGen đã dùng vào `out/PROMPTS.md`.
