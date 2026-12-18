# SD-11 · MB-23 · Nhân vật trong sân đấu theo chibi v2

Mục tiêu: thay rig Model B đang vẽ nhân vật trên sân đấu bằng nhân vật chibi v2 bản ngang. Thiết kế lại từ concept (C0), duyệt rồi mới bóc tách thành dummy (D1). Sau đó ghép skeleton SK1 vào dummy và chốt dần (D2, D3), cuối cùng mới vẽ art màu (D4).

Avatar ngoài trận và chân dung HUD vẫn lấy từ avatar chibi v2 ([kế hoạch A0–A9](sd-11-mb22-thay-avatar-cu.md)). Luật trận, hitbox và điểm phóng giữ nguyên.

Kiểm kê trên `dev` `333ac0b` (2026-12-18).

## 1. Hiện trạng

- **Trận vẽ bằng rig Model B.** `battle/arena.gd:5` nạp `equipment/battle_avatar.gd` (kế thừa `equipment/avatar_rig.gd`). Mỗi ghế dựng `Rig.new(Catalog.battle_look(look), …)` ở `arena.gd:544` và vẽ ở `arena.gd:1430`. `battle_look` luôn mặc Phi công.
- **Chưa có concept trận nào trên nền v2 đã duyệt.** Bản v2 đã duyệt gồm đầu NV0e V3 và thân NV0d, mới có chính diện. Các bản trận đang có đều không dùng được:
  - NV0 và NV0b vòng 2 (`captures/2026-12-17/chibi-v2/out/nv0b-v2/dang-tran-*.png`, `ghep-tran-960.png`) vẽ trước NV0d và NV0e. Đầu, tóc, thân lệch bản đã duyệt. Bốn dáng không trùng các dáng cơ chế cần.
  - NV2a gồm 12 thân ghép theo khung T3r. Đã hủy vì thân rời khớp.
- **Dummy T3r chỉ có trong kịch bản chụp.** Đó là lớp `Dummy` trong `tools/captures/sd11_nv2_dummy.gd`, vẽ sáu dáng khối đen từ `captures/2026-12-17/chibi-v2/nv2/khung/so-do-T3r.json`. Ảnh đã có ([Dummy trận NV2](../design/chibi-v2.md#dummy-trận-nv2)) cho thấy:
  - Dáng quỳ vượt trần hitbox 15,85 đơn vị và chạm dải máu.
  - Hai ghế cùng đen nên khó phân biệt.
  - Khối T3r dựng từ concept cũ nên sẽ lệch model v2. D1 thay khối này.
- **SK1** (`captures/2026-12-17/chibi-v2/out/sk1/`) có `skeleton-tran.json`, khung mặt ngang `khung-mat-tran.png` và trình tự áp game. Đây là skeleton đã duyệt, dùng ở D2.
- **Chân dung HUD mượn rig trận.** `ui/match_hud.gd:23` nạp `avatar_rig.gd` làm `PortraitRig`. HUD dựng rig ở dòng 742 và vẽ ở `_draw_portrait` (dòng 2083). Bước A7 của kế hoạch avatar chuyển chân dung sang lớp avatar v2.
- **Hợp đồng trận phải giữ** ([SK1 mục 3.5](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md)):
  - Kích thước và địa hình: `FIGHTER_SIZE` 28 × 42, `HITBOX`, `GROUND_SINK` 2,0.
  - Đầu: H sọ–cằm = 33 đơn vị trận, tức 33 px ở 960 × 540 và 22 px ở 640 × 360.
  - Tay MB-19, quỳ ném MB-21, điểm phóng `MatchRules.muzzle_at()`.
  - Luồng `ground_contact`, `muzzle_world` từ Arena.

## 2. Các bước và điểm duyệt

Mỗi bước dừng ở điểm duyệt. Chỉ sang bước sau khi người dùng duyệt. Phần vẽ do Codex làm theo brief, chỉ chạy khi người dùng ra lệnh. Phần dựng dummy, đo và tích hợp do Claude làm.

C0 là cổng A (concept), chia ba chặng như vũ khí. D4 là cổng B (bản nháp ingame) của art màu. Dummy là công cụ đo, không phải tài sản hình, nên D1 đến D3 duyệt bằng ảnh Godot.

| Bước | Việc | Ai | Phụ thuộc | Trình để duyệt | Chốt khi duyệt |
| --- | --- | --- | --- | --- | --- |
| **C0a** | **Bản ngang chuẩn.** Model v2 quay ngang, tỉ lệ avatar, đồ nền, nam và nữ. Đầu ngang có tóc, trọc, chớp mắt. Tờ đối chiếu ngang với chính diện NV0e V3 cùng đường mốc | Codex | — | Cổng A1: tờ ngang, đối chiếu chính diện, thu nhỏ cỡ trận ([brief C0](../../captures/2026-12-18/mb23-tran/C0-BRIEF.md#c0a--bản-ngang-chuẩn)) | Hình đầu ngang, mặt B, tóc ngang, thân ngang |
| **C0b** | **Tỉ lệ trận.** Bản ngang đã duyệt ở ba mức thân (đầu giữ H): thân 0,6 · 0,72 · 0,85 so với NV0d. Đặt dáng nằm chờ thử lên Tàu Mây và Đền Đỉnh Gió ở cỡ chơi | Codex vẽ, Claude ghép sân | C0a | Cổng A2: tờ ba mức đứng ngang, ghép sân 960 và 640 có hitbox và dải máu vẽ bằng script | **Q1** cỡ thân trận |
| **C0c** | **Dáng trận.** Sáu dáng ở mức đã chọn: nằm chờ, bò A, bò B, nằm cầm (cầm Pháo), nửa và quỳ (cầm Lu Gạch). Thêm tối đa một dáng nghỉ đề xuất khác nếu thấy nằm chờ khó đọc. Bản có tay đầy đủ và bản thân không tay cho ba dáng cầm | Codex vẽ, Claude ghép sân | C0b | Cổng A3: tờ sáu dáng nam và nữ, ghép sân hai hướng trên dốc, hitbox, dải máu, điểm phóng | Dáng, **Q4** dải máu khi quỳ, dáng nghỉ |
| **D1** | **Bóc tách dummy.** Đo concept C0c: bao đầu, thân, từng đốt chi, khớp, đường tì. Dựng khối dummy bám hình bóng concept, thay khối T3r trong kịch bản chụp. Hai ghế tô hai màu tạm | Claude | C0c | Tờ chồng dummy lên concept, sai lệch hình bao ≤ 2 px ở cỡ 960. Dummy trên hai sân ở 960 và 640 | Dummy đủ giống concept để đo |
| **D2** | **Ghép skeleton SK1.** So `skeleton-tran.json` và T3r với khớp đo từ concept: độ dài xương, góc từng dáng, gốc cổ, nắm MB-19, điểm nhả MB-21, điểm phóng. Lập bảng lệch và đề xuất sửa từng mục (theo concept hay theo SK1). Chụp lại đối chứng rig hiện hành và mốc vũ khí (Pháo, Lu Gạch, Sấm Sét, Boomerang) | Claude | D1 | Bảng lệch kèm ảnh chồng ba lớp (concept, dummy, skeleton). Mốc nắm và nòng lệch ≤ 0,5 đơn vị so với rig hiện hành | **Skeleton trận v2** thay T3r |
| **D3** | **Dummy vào trận thật.** `equipment/battle_dummy.gd` kế thừa `battle_avatar.gd`, vẽ thân và đầu theo skeleton v2, giữ trạng thái, hoạt cảnh, tay và vũ khí MB-19/21. Đủ trạng thái theo [SK1 mục 3.6](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md). Arena chọn rig qua công tắc, mặc định vẫn rig cũ | Claude | D2 | Ảnh trận thật đủ cơ chế: bắn, ném, quỳ, Bay, đạo cụ, rơi mép, KO, ở 960 và 640. `ui_smoke_battle`, `match_rules_items` đạt ở cả hai rig. Chơi thử bật dummy | **Q2** vũ khí trên dummy, **Q3** phân biệt ghế, **Q5** công tắc |
| **D4** | **Art màu theo skeleton.** Lớp thân, đầu, tóc trước và sau, mắt của đồ nền nam và nữ, đủ dáng, theo skeleton v2. Làm lô thử nằm chờ và bò A trước | Codex | D3 | Cổng B: lớp PNG, ảnh Godot 960 và 640 trên hai sân, ghi chỗ lệch concept | Từng lô dáng |
| **D5** | **Tích hợp và bật mặc định.** Đưa lớp vào `art/`, renderer trận đọc lớp mới. Áo Phi công và món đầu vẽ bản trận theo kế hoạch riêng sau khi đồ nền chạy | Claude | D4 | Ảnh trận, test, chơi thử | Chuyển mặc định |
| **D6** | **Gỡ rig Model B** theo [quy trình thay giao diện](../workflow/ui-refactor.md). Tệp ở [mục 3.3 kế hoạch avatar](sd-11-mb22-thay-avatar-cu.md#33-tệp-cũ-trận-còn-cần-không-lưu-trữ) vào `archive/` | Claude | D5, A7, A9 | `check_archive_refs` sạch, mọi test đạt, ảnh trận không đổi so với D5 | — |

## 3. Chỗ giao với kế hoạch avatar

Hai tuyến sửa hai nhóm tệp khác nhau. Mỗi tuyến làm trên nhánh và worktree riêng, cắt từ `dev`.

| Tuyến | Tệp chính |
| --- | --- |
| Avatar (A4–A9) | `equipment/nv1_avatar.gd`, `art/equipment/nv1/`, `equipment/catalog.*`, `equipment/figure_stage.gd`, màn ngoài trận |
| Trận (C0–D6) | `captures/2026-12-18/mb23-tran/`, `tools/captures/sd11_nv2_dummy.gd`, từ D3: `equipment/battle_dummy.gd`, `battle/arena.gd` (chỗ dựng rig); D5–D6: `StyleB`, `avatar_rig`, `art/equipment/body/chuan/` |

| Điểm giao | Xử lý |
| --- | --- |
| **A7 · chân dung HUD** | Độc lập với hướng trận: chân dung luôn lấy từ avatar. A7 phải xong trước D6, vì HUD đang mượn `avatar_rig` |
| **A8 · Set Phi công, Nhẫn Giả Gió** | Cần bản trận. Bản trận của Set làm sau D5, theo skeleton v2 |
| **A9 · dọn cuối** | A9 dọn chính diện cũ, D6 dọn phần trận. Làm D6 sau A9 hoặc gộp hai bước một đợt |
| Bản ngang C0a | Có thể dùng lại cho chân dung nghiêng hoặc preview sau này. Không đổi bản chính diện đã duyệt |
| Test chung | `ui_smoke_battle` do tuyến trận sửa. `ui_smoke_client`, `avatar_stage` do tuyến avatar sửa |

## 4. Test và ảnh

- C0: tờ ghép do script PIL dựng (nhãn, hitbox, thước vẽ bằng script, không để AI vẽ số). Ảnh sân lấy từ kịch bản chụp Arena.
- D1–D3: `tools/captures/sd11_nv2_dummy.gd` (mở rộng), chạy trên màn hình ảo theo [quy trình chụp](../workflow/screen-capture.md). Từ D3 chạy thêm `tests/ui_smoke_battle.gd`, `tests/match_rules_items.gd`.
- Ảnh kiểm nằm ở `captures/2026-12-18/mb23-tran/out/` (không commit). Ảnh duyệt đưa vào `screenshots/sd-11/mb23/` bằng `tools/screenshots.py add`.

## 5. Quyết định

| Mã | Câu hỏi | Phương án | Khi nào chốt |
| --- | --- | --- | --- |
| Q1 | Cỡ thân trận (đầu giữ H = 33) | Thân 0,6 · 0,72 · 0,85 so với NV0d | Cổng A2 (C0b) |
| Q2 | Dummy có cầm vũ khí thật không | (a) vũ khí và tay MB-19 đè lên dummy · (b) chỉ khối | D3, đề xuất (a) |
| Q3 | Phân biệt hai ghế khi chưa có art màu | Tô khối màu ghế · viền màu ghế · chỉ thẻ P1/P2 | D3 |
| Q4 | Dải máu khi quỳ chạm đầu | Nâng dải máu theo đỉnh hình bao · cho đè · hạ dáng quỳ | Cổng A3 (C0c) |
| Q5 | Công tắc chọn rig | Hằng số trong `arena.gd` · khóa trong `ui/feature_gate.gd` | D3, đề xuất `feature_gate` |
| Q6 | Dummy là tạm hay lâu dài | **Chốt 2026-12-18: tạm.** Dummy là bước đo, đích là art màu D4 | — |
| Q7 | Concept vẽ thêm bộ có Áo không | Chỉ đồ nền · thêm Áo Phi công ở C0c để thử áo đè thân trận | Trước khi chạy C0c |
