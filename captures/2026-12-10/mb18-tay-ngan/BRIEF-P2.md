# Brief: MB-18 · P2 · Dáng cầm cố định như DDTank · Cổng A

Thay `BRIEF.md` (phương án vũ khí xoay theo góc). Cổng A tỉ lệ tay đã duyệt: **tay T1** (vai → tâm nắm 0,45 H,
bắp tay 0,20 H, cẳng tay 0,18 H, nắm tay 0,22 H, nắm dưới cằm). Người dùng chọn **P2**: hình vũ khí **không xoay theo
góc ngắm**. Mỗi vũ khí giữ một dáng cầm cố định, góc ngắm hiện bằng thước ngắm cạnh nhân vật.
Quyết định và lý do: `docs/plan/sd-11-model-b-migration.md`, mục "Quyết định cổng A (2026-12-10)" của MB-18.

Mọi kết quả ghi vào `captures/2026-12-10/mb18-tay-ngan/out/a-p2/`. Không sửa `art/`, `equipment/`, `battle/`, `ui/`,
`tests/`. Không commit.

## Điểm dừng
1. **A · Concept P2**: trình rồi dừng. Không tự ghi duyệt.
2. **B · Nháp ingame**: chỉ làm khi A đã duyệt, theo brief riêng sẽ viết sau.

## Đọc trước
- Kế hoạch model B: MB-13, MB-17, MB-18
- `captures/2026-12-10/mb18-tay-ngan/out/a/DUYET.md`, `DIEM-PHONG.md`, `dung-concept.py` (tái dùng cách dựng và đếm chồng)
- `docs/design/body-size-chuan.md`; `art/equipment/body/chuan/fit/body_hold.png`, `body_hold-guide.png`, `zones/`
- `battle/match_rules.gd`: `MUZZLE_OFFSET`, `held_by_fist`, `hold_fist`, `hold_muzzle`, `muzzle`
- `equipment/catalog.json`: `hold` của 14 vũ khí (8 cầm tay `muzzle_from_grip`, 6 `launch: fixed`)
- `ui/match_hud.gd` (`angle_dial`), `docs/design/hub-and-hud.md`, `docs/workflow/ui-concept-analysis.md`
- Tham chiếu: `tham-chieu/sd-11/04-…`, `05-…` (tỉ lệ, dáng chống cằm). Mã DDTank41 `7fcb552`:
  `game/objects/GameLocalPlayer.as` (`_takeAim`, `__gunangleChanged`), `ddt/view/character/GameCharacter.as`
  (`SHOWGUN`, `SHOT`, `SHOWTHROWS`, `THROWS`). Chỉ học cơ chế, không chép hình.

## A · Concept (`out/a-p2/`)
Dựng bằng script (Pillow hoặc cảnh Godot tạm) từ sprite hiện có. Chưa dùng ImageGen.

1. **Hai bộ dáng trên tay T1, hướng phải và trái:**
   - **Súng** (Pháo, Lựu Đạn, Sấm Sét, Ống gió Mây): nắm dưới cằm, thân vũ khí nằm trước mặt.
     Thử 3 góc nghiêng cố định: 0°, 15°, 25°. Đề xuất một góc chung, hoặc góc riêng từng vũ khí nếu cần.
   - **Vật ném** (Phi Tiêu, Lu Gạch, Boomerang Thường và Pow v1 trong
     `captures/2026-12-10/vu-khi-boomerang/out/a1/nguon/`): tay co, vật sát người trước ngực.
     Boomerang cầm ở đầu một cánh, không cầm ở tâm.
   - Mỗi ô ghi số px chồng vùng đầu (lưới 960 và ×4). **Phải bằng 0.** Nếu dời chỗ cầm mà vẫn không đạt thì báo,
     không nới tiêu chí.
2. **Chỗ cầm và điểm phóng** (`DIEM-PHONG-P2.md`): với 14 vũ khí, ghi chỗ cầm trên ảnh (tọa độ trong sprite) và điểm phóng
   cố định từ chân, hướng phải. Đặt cạnh điểm phóng hiện tại ở 15°, 45°, 78° và ghi độ dời. Chỉ tính, không sửa luật.
   Ghi nhận xét: điểm phóng cố định ở đầu nòng hay một điểm chung cho mọi vũ khí như `MUZZLE_OFFSET`.
3. **Tay vẽ liền và tay ghép:** trên Phi công, so (a) hai mảnh tay ghép như hiện tại, đặt ở dáng cố định, với
   (b) tay vẽ liền trên tờ thân cầm (ghép nháp bằng Pillow). Ghi: số khung thân cầm mỗi áo cần có (một dáng chung hay tách
   súng và ném), chỗ dễ lệch, việc phải đổi cho `fit/`, `fit_check`, brief MB-5 và MB-7.
4. **Thước ngắm cạnh nhân vật:** 2–3 phương án (cung chia độ có kim, mũi tên từ điểm phóng, vệt chấm ngắn).
   Vẽ ở 960×540 và 640×360 trên nền sân, góc 15°, 45°, 78°, hai hướng, khi đang lượt mình và khi xem lượt đối thủ.
   Ghi: không che nhân vật, đọc được góc, khớp phong cách HUD (`docs/design/hub-and-hud.md`), quan hệ với `angle_dial`.
   Phân tích phương án khuyến nghị theo sáu mục của `docs/workflow/ui-concept-analysis.md`.
5. **Dáng nằm và chính diện:** dáng nằm chống cằm với tay T1. Nắm tay chính diện (đang 0,14–0,15 H) có cần to lên 0,22 H không.
6. **Cỡ trận:** 960×540 và 640×360, mỗi cỡ một hàng: Pháo, Lựu Đạn, Phi Tiêu, Boomerang ở dáng cố định kèm thước ngắm 45°,
   tay hiện tại đặt cạnh để so. Ô ×3 phóng từ bản render lớn.
7. `out/a-p2/DUYET.md`: bảng số đo, khuyến nghị (góc nghiêng, tay liền hay ghép, kiểu thước ngắm), danh sách tệp và test
   sẽ đổi khi tích hợp (luật điểm phóng, `avatar_layers`, `body_fit`, `match_rules_items`, `ui_smoke`, HUD). Ghi
   "Chờ người dùng duyệt".

Trình xong thì **dừng**.

## Ràng buộc
- Chữ, thước, số đo vẽ bằng PIL. Không để AI vẽ chữ số.
- Không tự đổi tiêu chí, không tự ghi duyệt.
- Không chép hình, thước ngắm hay giao diện của DDTank hay Gunny, chỉ học cơ chế.
- Nếu dùng ImageGen, ghi prompt vào `out/PROMPTS.md`.
