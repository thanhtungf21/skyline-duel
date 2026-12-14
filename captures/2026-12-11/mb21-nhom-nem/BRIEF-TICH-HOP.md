# Brief tích hợp MB-21 · Quỳ khi ném (V3)

Người dùng **chốt V3** ngày 2026-12-11.

- Thân quỳ: góc gối → gốc cổ 90°, gốc đầu nâng 10,07 và lùi 14,07.
- Thân nửa: 49,6°.
- Mốc ném mới (13,25; −24,25).

Bản nháp: `captures/2026-12-11/mb21-nhom-nem/out/a3/` và `out/b3/`. Số đo của Claude: `out/b3/GHI-CHU-INGAME.md`, mục "Kết quả chụp của Claude".

Brief này đưa V3 vào game: Phi công trước, mọi vũ khí ném đổi theo. Đây là bước 3 của
[hai cổng duyệt](../../../docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

## Điểm dừng

1. Làm các mục 1–10 dưới đây, chạy test, rồi **dừng**.
2. Claude chụp lại Cảnh thử chuẩn bằng Arena thật cho từng vũ khí ném, rồi trình người dùng.
3. **Không commit, không push, không merge.** Báo các tệp đã đổi. Người dùng đồng ý thì mới commit.

## Nhánh và chỗ làm

- Checkout `/home/f1/Documents/dev/skyline-duel` dùng chung với phiên khác. **Không checkout, không stash ở đó.**
- Tạo worktree riêng từ `main`:

  ```sh
  git -C /home/f1/Documents/dev/skyline-duel worktree add ../skyline-duel-mb21 -b sd-11/mb21-quy-nem main
  ```

- Ảnh nháp nằm trong `captures/` của checkout chính, không theo git. Chép bằng đường dẫn tuyệt đối từ
  `/home/f1/Documents/dev/skyline-duel/captures/2026-12-11/mb21-nhom-nem/out/b3/`.
- Đọc trước:
  - `docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19`;
  - `equipment/hand_layer.gd`, `equipment/battle_avatar.gd` (`_draw_hand_pose`, `_mount`, `fixed_pose`);
  - `art/equipment/body/chuan/hand/hand_layer.json`;
  - `out/b3/nhom.json` và `out/b3/sd11_mb21_nhom_nem.gd`. Script nháp này cho thấy cách vẽ thân, đầu và lu
    theo dáng. Dùng làm mẫu, **không chép nguyên** vào game.

## 1. Ảnh

- Chép 2 thân, 13 lớp tay và mặt nạ vải từ `out/b3/sprite/` vào `art/equipment/body/chuan/hand/pilot/`. Đặt tên
  theo quy ước của lớp tay đang có:
  - `torso_nua.png`, `torso_quy.png` (kèm `-vai`);
  - `nem_ngam_nua-gan.png` … và các lớp còn lại.
- **Sửa lỗi B3 trước khi chép:** ở `nem_ngam_nua` khi Pow, lu lún vào dốc 1,125 px.
  - Nhấc tâm cầm của khung này lên khoảng 2 đơn vị (`grip` trong dải ném), hoặc dời lu Pow.
  - Đo lại trên Cầu Vồng ở cả hai ghế.
- Không nén ảnh trong `art/`.

## 2. Dữ liệu `hand_layer.json`

Thêm **dáng theo thân**. Thân nào chưa có ảnh quỳ thì giữ dải nằm cũ.

- Thân `3` (ninja) chưa có ảnh quỳ, phải tiếp tục chạy đúng như hiện tại.
- Thêm `poses`, khóa theo thân:

  ```json
  "poses": {"0": {
    "nua": {"torso": "pilot/torso_nua.png", "rect": [...], "neck": [...], "head_angle": 0, "back": [...], "back_angle": 0},
    "quy": {"torso": "pilot/torso_quy.png", "rect": [...], "neck": [...], "head_angle": 0, "back": [...], "back_angle": 0},
    "throw_release": [13.25, -24.25]
  }}
  ```

  Lấy số từ `out/b3/nhom.json` sau khi chuyển sang đơn vị game.
- Thêm 5 khung mới vào `frames`, với `layers`, `near_fist` và `fingers`.
- Trong `strips.throw`, mỗi mục của khung ngắm, lấy đà, nhả, theo đà và thu 1 thêm trường `"kneel"`. Trường
  này ghi khung thay thế và tên dáng, ví dụ `{"id": "nem_lay_da_1_nhom", "body": "quy"}`. Giữ nguyên `id` cũ
  để thân chưa có ảnh quỳ dùng tiếp.
- Nhịp và thời lượng giữ như `out/a3/nhip.json`. Không đổi lúc đạn ra.

## 3. `HandLayer`

- Cho `frame(...)` nhận thêm `body`. Nếu thân có `poses`, trả khung `kneel` kèm `pose` (`nam`/`nua`/`quy`).
  Nếu không có, trả như cũ.
- Cho `WIND_UP` và `RELEASE` nhận cả id quỳ. Có thể so theo khung gốc, `id` trước khi thay.
- Thêm `draw_torso(canvas, world, body, tint, pose)` và `throw_release(body)`.
- `throw_release()` không tham số: thân có dáng quỳ thì trả mốc quỳ, thân chưa có thì trả mốc cũ.

## 4. `BattleAvatar`

Khi đang ném bằng một thân có dáng quỳ:

- **Thân:** vẽ thân theo `pose`.
- **Đầu:** dời theo `pose.neck − StyleB.neck()` và nghiêng theo `head_angle`. Cách làm như `Preview` trong
  script nháp B3.
- **Vật đeo lưng (pack) khi quỳ:** dùng `poses.back` và `back_angle` thay `StyleB.back_mount()`. Từng vũ khí
  có thể cần mốc riêng (xem mục 6).
- **`over_head`:** ở dáng quỳ, khung lấy đà đưa vật cầm ra trước mặt. Ảnh thử Búa Minotaur
  (`captures/2026-12-11/mb21-nhom-nem/minotaur/`) cho thấy búa và đầu bò **che mặt**. Ở dáng quỳ, cho mỗi vũ
  khí chọn được: tắt `over_head`, hoặc dùng mốc cầm riêng. Đề xuất cách mặc định trong báo cáo.
- `fixed_pose().launch_point` và `muzzle` lấy theo thân.

## 5. Mốc ném vào luật trận

Luật trận không đọc ảnh. Mốc phải đi qua loadout:

- Ở `equipment/economy.gd:225` và `battle/arena.gd:467`, chỗ gộp `hold` vào `combat`: với vũ khí có
  `hold.hand.action == "throw"`, nếu thân của nhân vật có dáng quỳ thì ghi đè `launch_point` bằng
  `HandLayer.throw_release(body)`.
- **Không đọc ảnh hay `HandLayer` trong `match_rules.gd`.** Luật chỉ nhận số qua loadout.
- **Mốc ném xoay theo dốc (người dùng chốt 2026-12-11).** Hiện `MatchRules.muzzle_offset` (quanh dòng 409)
  không xoay theo dốc, còn thân thì xoay. Trên dốc Cầu Vồng (khoảng 13°), mốc quỳ lệch nắm tay khoảng 7,6 px.
  - Xoay `launch_point` theo phần quay của `ground_contact(index)` (chỉ góc, không cộng vị trí) cho **mọi vũ khí
    cầm tay có `launch_point`**, cả thân chưa có dáng quỳ. Lật theo hướng mặt như hiện tại, rồi mới xoay.
  - Vũ khí không có `launch_point` (súng dùng nòng cũ) giữ cách tính hiện tại, trừ khi chính nó cũng đang lấy
    mốc từ thân xoay. Ghi rõ trong báo cáo món nào đổi.
  - Mô phỏng phải giữ tất định: cùng đầu vào cho cùng quỹ đạo. Không dùng gì từ lớp vẽ.
  - Cập nhật `docs/rules/` (mục mốc bắn) và test có số mốc ném trên nền dốc. Thêm test: trên dốc, mốc ném
    bằng mốc phẳng xoay đúng góc dốc, sai số ≤ 0,01.

## 6. Từng vũ khí ném

Các vũ khí có `hold.hand.action == "throw"`: Lu Gạch, Búa Minotaur, Boomerang, Pháo. Phi Tiêu chưa tích hợp.
Mỗi món:

- **Vật đeo lưng khi quỳ:**
  - không cắm sàn;
  - không che mặt;
  - không che hết cẳng chân.
  
  Nếu mốc chung không hợp với món, thêm `kneel_back_mount` và `kneel_back_angle` vào `hold.hand`.
- **`over_head` ở khung lấy đà quỳ:** theo mục 4.
- **`pow_slash.at`** (Minotaur) và các hiệu ứng đặt theo mốc ném cũ: dời theo mốc ném quỳ.
- **`launch_point` trong `catalog.json`:** giữ (21,4; −8,6) cho thân chưa có dáng quỳ. Thân có dáng quỳ thì
  lấy mốc từ mục 5.

## 7. Arena: thanh HP, huy hiệu, khung chặn

Số đo B3 dùng cách đặt thanh HP của script nháp. Đo lại trong Arena thật:

- **Huy hiệu và thanh HP trên đầu** (`battle/arena.gd`, quanh dòng 1300, `badge := feet + Vector2(0, -52 / -64)`):
  - B3 đo mũ chồng thanh HP 2,75 đơn vị.
  - Đề xuất nâng 4 đơn vị, chỉ cho thân có dáng quỳ, hoặc nâng chung nếu đơn giản hơn.
  - Đo khoảng hở thật ở dáng quỳ rồi chọn số.
- **Khung chặn thước ngắm** (`_fit_aim_gauge`, `Rect2(at + Vector2(-31, -51), Vector2(62, 54))`): khi quỳ,
  khung bao của nhân vật nới về phía sau 13,5 và lên 6,75. Nới khung chặn cho đủ, giữ đối xứng hai hướng.
- `ACTOR_RECT` trong script nháp là bản sao của khung này. Tìm các chỗ khác cùng dùng số (-31, -51, 62, 54).

## 8. Test

- Chạy:
  - `godot --headless --path . --script res://tests/avatar_layers.gd`;
  - `match_rules_items`, `combat_power`, `ui_smoke`.
  
  Sửa số mốc ném cho khớp mốc quỳ.
- `tests/avatar_layers.gd` dòng 393 đang so `HandLayer.throw_release()`. Cập nhật cho đúng mốc theo thân.
- Thêm test:
  - **Thân 0:** dải ném trả khung quỳ đúng thứ tự.
  - **Thân 3:** dải ném giữ khung nằm cũ.
  - **Loadout:** thân 0 cầm Lu Gạch có `launch_point` (13,25; −24,25), thân 3 có (21,4; −8,6).
- Báo kết quả từng lệnh. Có lệnh trượt thì chép nguyên văn lỗi.

## 9. Tài liệu

- **`docs/design/body-size-chuan.md`:** thêm mục "Dáng quỳ MB-21" ngay sau hợp đồng lớp tay. Ghi gối
  (−10,07; −0,26), góc, gốc cổ, mốc ném, mốc lưng và quy tắc thân chưa có dáng quỳ.
- **`docs/design/avatar-layering-and-animation.md`:** thêm thứ tự lớp khi quỳ và chỗ dùng `over_head`.
- **`docs/plan/sd-11-model-b-migration.md`:** dòng MB-21 ghi đã tích hợp, chờ duyệt ảnh.
- **`docs/rules/`:** mốc ném xoay theo dốc và cộng `GROUND_SINK` (mục 5, 10).
- **`docs/design/avatar-layering-and-animation.md`:** thêm `GROUND_SINK`, bóng giữ ở mặt đất.
- **`docs/STATUS.md` và `MEMORY.md`:** cập nhật bàn giao.

## 10. Khe hở giữa nhân vật và mặt sân: lún khi vẽ (cách A, người dùng chốt)

Claude đo trên Cầu Vồng, dáng nằm, ghế 1: đáy thân cao hơn mép cầu vồng **khoảng 2 đơn vị** suốt chiều dài thân.
Hai nguồn cộng lại:

- **~1 đơn vị:** va chạm Cầu Vồng là cột 4 px, đỉnh làm tròn (`DuelMap.rainbow_column_top`). `_sample_contact`
  (`match_rules.gd` 284–335) kê người lên góc cột cao nhất, còn shader vẽ đường cong mượt `arch_y`. Tính lại ở
  x=225: contact.y 460,77, đường cong 461,72.
- **~1,3 đơn vị:** đáy ảnh thân nằm trên đường tiếp đất. Có trên mọi map.

Cách sửa: **chỉ lớp vẽ**, không đổi luật trận.

- Thêm hằng `GROUND_SINK` (khởi điểm 2,0 đơn vị) ở `equipment/avatar_rig.gd`. Ngay sau dòng lấy
  `contact` (quanh dòng 321), khi nhân vật **đang đứng đất** (không bay, không đang rơi), dời `contact` xuống
  theo pháp tuyến dốc: `contact = contact * Transform2D(0.0, Vector2(0, GROUND_SINK))`. Dời theo trục dọc của
  chính `contact` để trên dốc vẫn lún vuông góc mặt đất.
- Thân, đầu, tay, vật cầm, vật đeo lưng đi theo `world` nên tự lún theo. **Bóng giữ ở mặt đất** (`_draw_shadow`
  nhận `contact` gốc, chưa lún).
- **Không đổi:** `MatchRules.ground_contact`, hitbox, chỗ đứng, thanh HP, huy hiệu, khung chặn thước ngắm. Các thứ
  này tính từ chân theo luật.
- **Mốc ném khớp tay sau khi lún:** nắm tay vẽ sẽ thấp hơn mốc luật `GROUND_SINK`. Ở chỗ ghi đè `launch_point`
  qua loadout (mục 5), cộng `GROUND_SINK` vào y cho mọi vũ khí cầm tay, kể cả thân chưa có dáng quỳ, để mốc vẫn
  trùng nắm tay. Đặt hằng ở một chỗ cả loadout và rig cùng đọc (không để `match_rules.gd` tham chiếu lớp vẽ;
  luật chỉ nhận số qua loadout).
- Không sửa va chạm cột hay shader cầu vồng.
- **Đo sau khi sửa**, trên Cầu Vồng (hai ghế) và hai map còn lại (một chỗ phẳng, một chỗ dốc):
  - khe giữa đáy thân và mép đất ở dáng nằm và dáng quỳ: mục tiêu 0–0,5 đơn vị, không chìm quá 1 đơn vị vào viền;
  - mũi giày được phép hở vì dáng vẽ cong;
  - nếu map có viền đất dày làm chân chìm quá, đề xuất số khác cho `GROUND_SINK` và ghi vào báo cáo, không tự
    chỉnh theo từng map.
- Test: thêm test `GROUND_SINK` không đổi `ground_contact` và hitbox (luật giữ nguyên số), và mốc ném qua loadout
  có cộng sink.

## Không làm trong brief này

- Không vẽ dáng quỳ cho ninja hay thân khác. Thân khác làm brief riêng, theo hợp đồng ở mục 9.
- Không đổi dải bắn (súng giữ nằm).
- Không commit.
