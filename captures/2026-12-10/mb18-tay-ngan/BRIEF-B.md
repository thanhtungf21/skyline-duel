# Brief: MB-18 · P2 · Cổng B · Bản nháp ingame

Cổng A của P2 đã duyệt 2026-12-10. Quyết định: `docs/plan/sd-11-model-b-migration.md`, mục
"Quyết định cổng A của P2 (2026-12-10)" của MB-18. Concept đã duyệt: `out/a-p2/` (`DUYET.md`, `DIEM-PHONG-P2.md`,
`HUD-THUOC-NGAM.md`, `dung-p2.py`).

Mọi kết quả ghi vào `captures/2026-12-10/mb18-tay-ngan/out/b/`. Được tạo **một** kịch bản chụp tạm
`tools/captures/sd11_mb18_p2_ingame.gd` (cùng kiểu `tools/captures/sd11_tay_cam_goc.gd`). Không sửa `art/`, `equipment/`,
`battle/`, `ui/`, `tests/` và mọi tệp code khác. Không commit, không đổi nhánh, không stash.

## Điểm dừng
1. **A · Concept P2**: đã duyệt.
2. **B · Nháp ingame** (brief này): trình rồi **dừng**. Không tự ghi duyệt, không tích hợp.
3. Tích hợp vào game: chỉ làm sau khi người dùng duyệt B, theo brief riêng.

## Đã chốt ở cổng A (không đổi)
- Tay T1: vai → tâm nắm 0,45 H, bắp tay 0,20 H, cẳng tay 0,18 H, nắm 0,22 H (H = 33 ở 960×540). Vai (3,5; −5,75).
- Hai khung thân cầm vẽ liền tay mỗi áo: **súng** (tâm nắm (18,32; −4,90)) và **ném** (tâm nắm (18,16; −8,10)).
- Độ nghiêng súng: Pháo 0° (xem việc 1), Lựu Đạn, Sấm Sét, Ống gió Mây, Đất nung, Cuộn 15°, Đồng 25°, Bạc 0°.
- Vật ném trước ngực. Boomerang Thường cầm đầu cánh, xoay 80°. Boomerang Pow v1 khi cầm 0,632 H. Tivi xách quai, 80°.
- Điểm phóng: tám súng theo bảng `DIEM-PHONG-P2.md`; sáu món `launch: fixed` giữ (31; −17).
- Thước ngắm: cung có kim cạnh nhân vật, tâm (43; −14) từ chân, bán kính 23, kim 19, nhãn (70; −45), chỉ hiển thị.
  Kim vàng cam lượt mình, xanh nhạt khi xem đối thủ. Dial ở dock vẫn là chỗ chỉnh.
- Tiêu chí: vũ khí chồng vùng đầu (`fit/zones/body_hold-đầu.png`) **0 px** ở hai hướng, lưới 960 và ×4.

## Đọc trước
- `out/a-p2/` như trên; `docs/workflow/asset-requests.md` (hai cổng); `docs/design/body-size-chuan.md`
- `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/style-lock.md` (phong cách B)
- `docs/workflow/screen-capture.md` (Xvfb), `docs/workflow/ui-refactor.md#màn-hiện-hành`, `docs/design/hub-and-hud.md`
- Code để đọc (không sửa): `equipment/style_b_art.gd` (`BODY_SHEETS`, `HOLD_ORIGIN`, `draw_arm`), `equipment/battle_avatar.gd`
  (`_draw_weapon_pose`, `_front_hold`, `_draw_prone_arm`), `equipment/battle_weapon_art.gd`, `battle/match_rules.gd`,
  `battle/arena.gd`, `ui/match_hud.gd`, `ui/match_dock_art.gd`, `tools/captures/sd11_tay_cam_goc.gd`
- Tờ thân cầm đang dùng: `art/equipment/body/chuan/body_hold.png` (Phi công), `body_ninja_hold.png` (Nhẫn Giả Gió),
  ma-nơ-canh `art/equipment/body/chuan/fit/body_hold.png`, `body_hold-guide.png`, `fit.json`, `zones/`

## B · Việc phải làm (`out/b/`)

1. **Pháo nghiêng 8–10°.** Thử dời chỗ cầm Pháo ra sau (hoặc xuống) để đạt 8–10° mà vẫn 0 px ở hai hướng và cả hai lưới.
   Đạt thì dùng góc đó. Không đạt thì giữ 0° và ghi số đo các chỗ cầm đã thử. Không nới tiêu chí.
   Ghi độ cao miệng nòng so với chân ở góc chọn.
2. **Vật ném khi cầm to lên.** Phi Tiêu, Lu Gạch, Tủ Thuốc, Túi Vũ Khí, Giỏ Đồ: thử ×1,5 và ×2 so với cỡ ở cổng A,
   hoặc vẽ cả nắm (Phi Tiêu cầm 2–3 viên). Chọn cỡ đọc được ở 960×540 và 640×360. Vẫn phải 0 px vùng đầu.
   Hình khi bay giữ nguyên cỡ.
3. **Tờ thân cầm vẽ liền tay, bản nháp** cho ma-nơ-canh, Phi công, Nhẫn Giả Gió: mỗi bộ hai khung (súng, ném).
   - Giữ nguyên thân, cổ, đế, vai, đầu và gốc cắt `HOLD_ORIGIN` của tờ hiện tại. Chỉ thay tay gần, tay xa (nếu thấy).
   - Bỏ mẩu tay thừa ở gáy đã thấy trên `out/a-p2/04-tay-lien-va-tay-ghep.png`.
   - Vẽ lại vai, nếp khuỷu, cổ tay, ngón ôm chuôi theo phong cách B. Nét và màu khớp phần thân.
   - Tách lớp ngón che (nếu cần) thành ảnh riêng để vẽ đè lên vũ khí.
   - Ghi tâm nắm, vùng lòng bàn tay và gốc cắt mỗi khung vào `out/b/than-cam.json`. Số do công cụ đo, không nhập tay.
   - Nếu dùng ImageGen, ghi prompt vào `out/b/PROMPTS.md`. Căn ảnh về ma-nơ-canh bằng `tools/align_to_mannequin.py`.
4. **Dáng nằm chống cằm** trên ba bộ: bản nháp khung nằm với hai nắm T1 dưới cằm. Ghi chỗ cần vẽ lại.
5. **Chụp Godot** bằng `tools/captures/sd11_mb18_p2_ingame.gd` trên Xvfb (`xvfb-run -a … --display-driver x11 --audio-driver Dummy`):
   - 960×540 và 640×360, hai hướng, Phi công và Nhẫn Giả Gió.
   - Mỗi vũ khí trong 14 món và hai Boomerang ở dáng cố định, góc ngắm 15°, 45°, 78°: hình vũ khí không đổi theo góc,
     chỉ kim thước đổi.
   - Một hàng "hiện tại" (bản game đang chạy) đặt cạnh để so.
   - Thước cung có kim: lượt mình và xem đối thủ, gần mép sân, gần nhãn HP, có dock đáy, lúc tích lực và giữa loạt +1/+2.
   - Một khung có điểm phóng (chấm) chồng lên miệng nòng cho tám súng, kèm 20 bước đầu của đường bay ở 45° từ điểm đó,
     để thấy đạn rời nòng không đâm vào thân súng hay đất ngay dưới chân.
   - Ô ×3 cắt từ ảnh Godot, không phóng ảnh Pillow.
   - **Nếu Xvfb không chạy được: dừng, ghi đúng lệnh và lỗi vào `GHI-CHU-INGAME.md`.** Không thay bằng ảnh Pillow.
6. **Đo lại** trên ảnh Godot: chồng vùng đầu cho mọi dáng (CSV), thước chồng silhouette (CSV), độ cao miệng nòng.
7. `out/b/GHI-CHU-INGAME.md`: bảng số đo, danh sách ảnh, việc tích hợp từng tệp (luật, avatar, canvas chuẩn, HUD, test,
   tài liệu như bảng cuối `out/a-p2/DUYET.md`), các điểm còn phải người dùng chọn. Ghi "Chờ người dùng duyệt".

Trình xong thì **dừng**.

## Tiêu chí nghiệm thu cổng B
- 0 px chồng vùng đầu ở mọi dáng, hai hướng, đo trên ảnh Godot.
- Hình vũ khí và tay giống nhau ở 15°, 45°, 78°; chỉ kim thước đổi.
- Nắm tay ôm đúng chỗ cầm, không hở, không lệch khi lật hướng.
- Điểm phóng trùng miệng nòng nhìn thấy với tám súng; đường bay đầu không đi xuyên thân súng.
- Vật ném đọc được ở 640×360.
- Thước không che nhân vật, không che nhãn HP, không bắt chuột; ẩn khi đạn bay.
- Tay hai khung khớp nét, màu với thân; không còn mảnh thừa.

## Ràng buộc
- Chữ, số, thước trên ảnh vẽ bằng PIL hoặc Godot. Không để AI vẽ chữ số.
- Không tự đổi tiêu chí, không tự ghi duyệt.
- Không thêm nhánh giảm chuyển động (reduced motion) cho thước hay hiệu ứng mới.
- Không chép hình, thước ngắm hay giao diện của DDTank hay Gunny. Chỉ học cơ chế.
- Không sửa code game. Kịch bản chụp tạm chỉ dựng cảnh preview, không đổi hành vi game.
