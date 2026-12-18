# SD-11 · MB-23 · Nhân vật trong sân đấu theo chibi v2

Mục tiêu: thay rig Model B đang vẽ nhân vật trên sân đấu bằng nhân vật chibi v2 bản ngang. Chốt đầu ngang từ concept (C0a), rồi **thiết kế dáng bằng dummy ngay trong trận** (D1–D3): khung SK1, thân khối, đầu ngang C0a. Art màu (D4) vẽ theo dáng dummy đã khóa.

**Đổi hướng 2026-12-18.** Bản cũ cho Codex vẽ tỉ lệ trận (C0b) và sáu dáng (C0c) thành concept, rồi mới bóc tách dummy. Người dùng chọn bỏ C0b, C0c: dáng đứng ngang không có trong trận, và ảnh AI ghép lên ảnh chụp sân không thật bằng thử trong Godot với hitbox, dải máu, điểm phóng thật. C0a vòng 2 cũng sa vào ghép pixel đầu trọc, việc thuộc art lớp chứ không thuộc concept.

Avatar ngoài trận và chân dung HUD vẫn lấy từ avatar chibi v2 ([kế hoạch A0–A9](sd-11-mb22-thay-avatar-cu.md)). Luật trận, hitbox và điểm phóng giữ nguyên.

Kiểm kê trên `dev` `333ac0b` (2026-12-18).

## 1. Hiện trạng

- **Trận vẽ bằng rig Model B.** `battle/arena.gd:5` nạp `equipment/battle_avatar.gd` (kế thừa `equipment/avatar_rig.gd`). Mỗi ghế dựng `Rig.new(Catalog.battle_look(look), …)` ở `arena.gd:544` và vẽ ở `arena.gd:1430`. `battle_look` luôn mặc Phi công.
- **Chưa có concept trận nào trên nền v2 đã duyệt.** Bản v2 đã duyệt gồm đầu NV0e V3 và thân NV0d, mới có chính diện. Các bản trận đang có đều không dùng được:
  - NV0 và NV0b vòng 2 (`captures/2026-12-17/chibi-v2/out/nv0b-v2/dang-tran-*.png`, `ghep-tran-960.png`) vẽ trước NV0d và NV0e. Đầu, tóc, thân lệch bản đã duyệt. Bốn dáng không trùng các dáng cơ chế cần.
  - NV2a gồm 12 thân ghép theo khung T3r. Đã hủy vì thân rời khớp.
- **Dummy T3r cũ chỉ dùng để chụp.** Bản NV2 đã được thay bằng `tools/captures/sd11_mb23_dummy.gd`. NV2 từng vẽ sáu dáng khối đen từ `captures/2026-12-17/chibi-v2/nv2/khung/so-do-T3r.json`. Ảnh đã có ([Dummy trận NV2](../design/chibi-v2.md#dummy-trận-nv2)) cho thấy:
  - Dáng quỳ vượt trần hitbox 15,85 đơn vị và chạm dải máu.
  - Hai ghế cùng đen nên khó phân biệt.
  - Khối T3r dựng từ concept cũ nên sẽ lệch model v2. D1 dựng lại thân theo SK1 và tỉ lệ v2.
- **C0a (bản ngang) có hai vòng** (`captures/2026-12-18/mb23-tran/out/c0a/`, `out/c0a-r2/`, không commit). Đầu ngang có tóc nam, nữ đạt từ vòng 1 và trùng nhau ở vòng 2. Đầu trọc vòng 2 đúng số đo (0 px khác ngoài mặt nạ tóc) nhưng lộ vết ghép ở trán, thái dương, tai (`out/c0a-r2/RA-CONG-A1.md`).
- **SK1** (`captures/2026-12-17/chibi-v2/out/sk1/`) có `skeleton-tran.json`, khung mặt ngang `khung-mat-tran.png` và trình tự áp game. Đây là skeleton đã duyệt, dùng ở D2.
- **Chân dung HUD mượn rig trận.** `ui/match_hud.gd:23` nạp `avatar_rig.gd` làm `PortraitRig`. HUD dựng rig ở dòng 742 và vẽ ở `_draw_portrait` (dòng 2083). Bước A7 của kế hoạch avatar chuyển chân dung sang lớp avatar v2.
- **Hợp đồng trận phải giữ** ([SK1 mục 3.5](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md)):
  - Kích thước và địa hình: `FIGHTER_SIZE` 28 × 42, `HITBOX`, `GROUND_SINK` 2,0.
  - Đầu: H sọ–cằm = 33 đơn vị trận, tức 33 px ở 960 × 540 và 22 px ở 640 × 360.
  - Tay MB-19, quỳ ném MB-21, điểm phóng `MatchRules.muzzle_at()`.
  - Luồng `ground_contact`, `muzzle_world` từ Arena.

## 2. Các bước và điểm duyệt

Mỗi bước dừng ở điểm duyệt. Chỉ sang bước sau khi người dùng duyệt. Phần vẽ do Codex làm theo brief, chỉ chạy khi người dùng ra lệnh. Dummy D1 do Codex dựng theo brief, Claude rà. Phần đo và tích hợp từ D2 do Claude làm.

Dummy là công cụ thiết kế dáng, không phải tài sản hình, nên D1 đến D3 duyệt bằng ảnh Godot. Art màu D4 vẫn qua [hai cổng](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau): cổng A là tờ vẽ lô thử trên ảnh dummy, cổng B là lớp PNG trong Godot.

| Bước | Việc | Ai | Phụ thuộc | Trình để duyệt | Chốt khi duyệt |
| --- | --- | --- | --- | --- | --- |
| **C0a** | **Đầu ngang chuẩn.** Model v2 quay ngang, tỉ lệ avatar, đồ nền, nam và nữ. Tờ đối chiếu ngang với chính diện NV0e V3 cùng đường mốc | Codex | — | Cổng A1 ([brief C0](../../captures/2026-12-18/mb23-tran/C0-BRIEF.md#c0a--bản-ngang-chuẩn)) | **Chốt 2026-12-18 ở mức hiện có:** đầu ngang có tóc, mặt B, tóc ngang hai giới. Thân đứng ngang chỉ là tham chiếu tỉ lệ. Đầu trọc và chớp mắt ngang dời sang D4 |
| ~~C0b, C0c~~ | Bỏ 2026-12-18. Tỉ lệ trận và dáng trận làm bằng dummy ở D1 | — | — | — | — |
| **D1** | **Dummy thiết kế dáng.** Dựng lại `Dummy` trong `tools/captures/sd11_mb23_dummy.gd`: khung theo `skeleton-tran.json` (SK1), độ dài đốt theo H như `T3r_body_reference`, thân và chi là khối màu ghế, đầu là sprite đầu ngang có tóc C0a thu về H = 33. Thử **ba mức thân** 0,6 · 0,72 · 0,85 so với NV0d và **sáu dáng**: nằm chờ, bò A, bò B, nằm cầm (Pháo), nửa, quỳ (Lu Gạch). Thêm tối đa một dáng nghỉ khác nếu nằm chờ khó đọc | Codex theo [brief D1](../../captures/2026-12-18/mb23-tran/BRIEF-D1.md) (người dùng chốt 2026-12-18), Claude rà | C0a | Ảnh Godot trên Tàu Mây và Đền Đỉnh Gió, 960 và 640, hai hướng, trên dốc, có hitbox, dải máu, điểm phóng. Tờ ba mức thân cạnh rig Model B, sai lệch FK ≤ 0,01 H, điểm phóng và dữ liệu cầm khớp cả ba mức. [Tờ trình D1](../../captures/2026-12-18/mb23-tran/out/d1/GHI-CHU-D1.md) | **Q1** cỡ thân, dáng, **Q4** dải máu khi quỳ, dáng nghỉ |
| **D2** | **Skeleton trận 0,72.** Chốt góc, FK, nắm MB-19, mốc nhả MB-21, điểm phóng, giới hạn tóc. Từ vòng 2 theo Q10: năm dáng `nam_cho`, `bo_a`, `bo_b`, `quy_ban`, `quy_nem` và khung nhả `quy_nha` | Codex theo [brief](../../captures/2026-12-18/mb23-tran/BRIEF-D2.md) và [brief vòng 2](../../captures/2026-12-18/mb23-tran/BRIEF-D2-R2.md), Claude rà | D1 | Vòng 1 ([tờ trình](../../captures/2026-12-18/mb23-tran/out/d2/GHI-CHU-D2.md)) rà 2026-12-18, không duyệt: Pháo bị xếp dáng nằm dù là món ném, đối chứng đổi sang Nhẫn Giả Gió để né quỳ, Lu Gạch quỳ lệch 8,54. [Tờ trình vòng 2](../../captures/2026-12-18/mb23-tran/out/d2-r2/GHI-CHU-D2-R2.md). Đã trình quỳ bắn, quỳ ném, khung nhả và biến thể thấp. Kiểm luật và dữ liệu cầm đạt 32/32 mỗi phép, khung nhả MB-21 đạt. Nòng Sấm Sét vượt ngưỡng 2 và điểm tì ghế dốc P1 còn hở. Vòng 2 rà 2026-12-18, không duyệt: tay ném bị đầu/tóc che, tay xa `quy_ban` không đỡ nòng, `quy_nha_thap` đè thân 46,97 đv², dốc hở 3,81, `doc.png` lệch số ghi chú. Vật ném che mặt là đúng thiết kế. [Brief vòng 3](../../captures/2026-12-18/mb23-tran/BRIEF-D2-R3.md); còn chờ chốt `launch_point` Sấm Sét, hông chính/thấp, Q9(a) trên dốc 38°. [Tờ trình vòng 3](../../captures/2026-12-18/mb23-tran/out/d2-r3/GHI-CHU-D2-R3.md). Vòng 3 đã trình skeleton, tờ tay 3× và dốc. Hai phép kiểm luật/cầm đạt 32/32. **Người dùng duyệt vòng 3 ngày 2026-12-18**: skeleton v2 dùng **hông thấp** (Q12), đổi `launch_point` Sấm Sét (Q11), giữ Q9(a) trên dốc 38°. Tiếp D3. | **Skeleton v2**, mốc nắm mới cho D3 nếu lệch rig hiện hành |
| **D3** | **Dummy vào trận thật.** *Người dùng duyệt ảnh 2026-12-18, nhánh `sd-11/mb23-d3`: `equipment/battle_dummy.gd` đọc `equipment/battle_dummy_skeleton.json` (chép từ skeleton D2 vòng 3, dáng quỳ lấy bộ hông thấp Q12), đầu C0a ở `art/battle/dummy/`. Tay ném và vật ném vẽ trên đầu ở `quy_nem`, vật ném ẩn ở khung nhả, dáng quỳ trên dốc dời theo pháp tuyến (Q9a). Khóa `battle_dummy` trong `ui/feature_gate.gd` (Q5, ẩn). Kịch bản `tools/captures/sd11_mb23_d3.gd`, ảnh `captures/2026-12-18/mb23-d3/`. `battle_dummy`, `match_rules_items` đạt; `ui_smoke_battle` đạt khi mở khóa, khi đóng còn ba ca thể lực chập chờn có từ trước. Q11 dời sang D5. Còn: chơi thử (tạm mở khóa).* `equipment/battle_dummy.gd` kế thừa `battle_avatar.gd`, vẽ thân và đầu theo skeleton v2, giữ trạng thái, hoạt cảnh, tay và vũ khí MB-19/21. Đủ trạng thái theo [SK1 mục 3.6](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md). Arena chọn rig qua công tắc, mặc định vẫn rig cũ | Claude | D2 | Ảnh trận thật đủ cơ chế: bắn, ném, quỳ, Bay, đạo cụ, rơi mép, KO, ở 960 và 640. `ui_smoke_battle`, `match_rules_items` đạt ở cả hai rig. Chơi thử bật dummy | **Q2** vũ khí trên dummy, **Q3** phân biệt ghế, **Q5** công tắc |
| **D4** | **Art màu theo dáng dummy.** Codex vẽ lên ảnh chụp dummy dáng đã khóa, không tự đổi dáng. Lớp thân, đầu, tóc trước và sau, mắt của đồ nền nam và nữ, đủ dáng, theo skeleton v2. Gồm đầu trọc ngang và chớp mắt ngang (lấy đầu có tóc C0a làm gốc, xem lỗi ghép ở `out/c0a-r2/RA-CONG-A1.md`). Làm lô thử nằm chờ và bò A trước; dáng nào vẽ không đẹp thì chỉnh dummy dáng đó | Codex vẽ, Claude dựng ảnh dummy làm nền | D3 | Cổng A: tờ vẽ lô thử trên ảnh dummy. Cổng B: lớp PNG, ảnh Godot 960 và 640 trên hai sân | Từng lô dáng |
| **D5** | **Tích hợp và bật mặc định.** Đổi `launch_point` Sấm Sét theo Q11 cùng lúc chuyển mặc định. Đưa lớp vào `art/`, renderer trận đọc lớp mới. Áo Phi công và món đầu vẽ bản trận theo kế hoạch riêng sau khi đồ nền chạy | Claude | D4 | Ảnh trận, test, chơi thử | Chuyển mặc định |
| **D6** | **Gỡ rig Model B** theo [quy trình thay giao diện](../workflow/ui-refactor.md). Tệp ở [mục 3.3 kế hoạch avatar](sd-11-mb22-thay-avatar-cu.md#33-tệp-cũ-trận-còn-cần-không-lưu-trữ) vào `archive/` | Claude | D5, A7, A9 | `check_archive_refs` sạch, mọi test đạt, ảnh trận không đổi so với D5 | — |

## 3. Chỗ giao với kế hoạch avatar

Hai tuyến sửa hai nhóm tệp khác nhau. Mỗi tuyến làm trên nhánh và worktree riêng, cắt từ `dev`.

| Tuyến | Tệp chính |
| --- | --- |
| Avatar (A4–A9) | `equipment/nv1_avatar.gd`, `art/equipment/nv1/`, `equipment/catalog.*`, `equipment/figure_stage.gd`, màn ngoài trận |
| Trận (C0–D6) | `captures/2026-12-18/mb23-tran/`, `tools/captures/sd11_mb23_dummy.gd`, từ D3: `equipment/battle_dummy.gd`, `battle/arena.gd` (chỗ dựng rig); D5–D6: `StyleB`, `avatar_rig`, `art/equipment/body/chuan/` |

| Điểm giao | Xử lý |
| --- | --- |
| **A7 · chân dung HUD** | Độc lập với hướng trận: chân dung luôn lấy từ avatar. A7 phải xong trước D6, vì HUD đang mượn `avatar_rig` |
| **A8 · Set Phi công, Nhẫn Giả Gió** | Cần bản trận. Bản trận của Set làm sau D5, theo skeleton v2 |
| **A9 · dọn cuối** | A9 dọn chính diện cũ, D6 dọn phần trận. Làm D6 sau A9 hoặc gộp hai bước một đợt |
| Bản ngang C0a | Có thể dùng lại cho chân dung nghiêng hoặc preview sau này. Không đổi bản chính diện đã duyệt |
| Test chung | `ui_smoke_battle` do tuyến trận sửa. `ui_smoke_client`, `avatar_stage` do tuyến avatar sửa |

## 4. Test và ảnh

- C0a và tờ D4: tờ ghép do script PIL dựng (nhãn, hitbox, thước vẽ bằng script, không để AI vẽ số).
- Rủi ro của hướng dummy: dáng dựng bằng khối có thể đọc tốt trong trận nhưng khó vẽ đẹp với chibi đầu to (bò, nằm). Lô thử D4 kiểm sớm; dáng nào vẽ xấu thì quay lại chỉnh dummy.
- D1–D3: `tools/captures/sd11_mb23_dummy.gd` chạy trên màn hình ảo theo [quy trình chụp](../workflow/screen-capture.md). Từ D3 chạy thêm `tests/ui_smoke_battle.gd`, `tests/match_rules_items.gd`.
- Ảnh kiểm nằm ở `captures/2026-12-18/mb23-tran/out/` (không commit). Ảnh duyệt đưa vào `screenshots/sd-11/mb23/` bằng `tools/screenshots.py add`.

## 5. Quyết định

| Mã | Câu hỏi | Phương án | Khi nào chốt |
| --- | --- | --- | --- |
| Q1 | Cỡ thân trận (đầu giữ H = 33) | **Chốt 2026-12-18: 0,72** so với NV0d, theo đề xuất [tờ trình D1](../../captures/2026-12-18/mb23-tran/out/d1/GHI-CHU-D1.md#7-đề-xuất-để-duyệt) (thêm lưng và chân so với 0,60, hai dáng bò còn hở dải máu 1,40–1,60 trên sàn phẳng) | — |
| Q2 | Dummy có cầm vũ khí thật không | **Chốt 2026-12-18: (a)** dummy cầm vũ khí thật, đặt tại nắm của dummy theo dáng Q10 (quỳ bắn, quỳ ném). Bỏ (b) chỉ khối | — |
| Q3 | Phân biệt hai ghế khi chưa có art màu | **Chốt 2026-12-18:** tô khối thân theo màu ghế như ảnh D1, D2 | — |
| Q4 | Dải máu khi quỳ chạm đầu | **Chốt 2026-12-18: đưa huy hiệu và dải máu xuống dưới chân** như DDTank41 (`Source Flash/src/game/objects/GameLiving.as` `initView()`: thanh máu `y = 20` dưới gốc chân, tên ngay dưới thanh). Dáng và tóc không còn bị giới hạn bởi dải máu. Làm ở việc HUD riêng [SD-02 · Huy hiệu máu dưới chân](../STATUS.md), không gộp vào MB-23 | — |
| Q5 | Công tắc chọn rig | **Chốt 2026-12-18:** khóa trong `ui/feature_gate.gd`, mặc định tắt (rig cũ) | — |
| Q6 | Dummy là tạm hay lâu dài | **Chốt 2026-12-18: tạm.** Dummy là bước đo, đích là art màu D4 | — |
| Q7 | Concept vẽ thêm bộ có Áo không | Chỉ đồ nền · thêm Áo Phi công ở lô thử D4 để thử áo đè thân trận | Trước lô thử D4 |
| Q8 | Đuôi tóc nữ C0a vượt đường tì ở dáng thấp (tới 6,5 đơn vị ở 0,72) | **Chốt 2026-12-18: (b)** D4 rút hoặc cắt đuôi tóc ngang để không vượt đường tì ở mọi dáng, giữ neo đầu. D2 đo giới hạn tóc. Bỏ (a) cho xõa trên sàn và (c) đặt đáy theo cả đầu | — |
| Q9 | Dáng đứng (nửa, quỳ) trên dốc gắt | **Chốt 2026-12-18: (a)** cả thân xoay theo `ground_contact` như hiện tại. Bỏ (b) chỉ chân theo dốc: vòng 1 D2 lệch nắm tới 15 đơn vị và lệch không đối xứng giữa hai hướng. Giữ (a) cho dốc 38° sau D2 vòng 3: dáng phẳng cộng độ dời theo pháp tuyến, không cần biến thể dốc | — |
| Q10 | Dáng niệm lực theo vũ khí | **Chốt 2026-12-18:** mọi món quỳ khi niệm lực. Món bắn (`shot`) cầm phía trước như súng, chuẩn **Sấm Sét**. Món ném (`throw`, gồm Pháo, Boomerang) giơ tay ra sau gồng lực, chuẩn **Lu Gạch**, cả khi ngắm; lúc nhả theo MB-21. Bỏ dáng `nam_cam`, `nua` khỏi dáng ngắm và đề xuất "Lu Gạch nửa khi ngắm". [Chuẩn thiết kế](../design/vu-khi-gunny.md#dáng-niệm-lực-chuẩn-sấm-sét-và-lu-gạch-người-dùng-chốt-2026-12-18) | — |
| Q11 | Đổi `launch_point` Sấm Sét theo nòng dáng quỳ bắn | **Chốt 2026-12-18: đổi** (đổi luật). Giá trị catalog `weapon_lightning` `hold.launch_point` từ 29.01 / −16.79 sang **30.92 / −29.29** (hông thấp), lệch flash còn ≤ 1,68. Phát 45°, lực 50 trên Tàu Mây rơi x 1401,62 → 1412,58. **Đổi ở D5** cùng lúc bật dummy làm mặc định (người dùng chốt 2026-12-18), chạy `match_rules_items`; trước đó rig cũ vẫn khớp nòng cũ. [Số liệu](../../captures/2026-12-18/mb23-tran/out/d2-r3/GHI-CHU-D2-R3.md#điểm-phóng-sấm-sét) | — |
| Q12 | Hông chính hay hông thấp ở dáng quỳ | **Chốt 2026-12-18: hông thấp** (`quy_ban_thap`, `quy_nem_thap`, `quy_nha_thap`). Cao 57,4, đầu vượt trần hitbox 42 khoảng 15 (hông chính 21). Bộ hông chính không dùng ở D3 | — |
