# Prompt giao Codex: hoàn thiện Boomerang để đưa vào game

Dán nguyên khối dưới đây cho Codex. Brief gốc: `captures/2026-12-10/vu-khi-boomerang/BRIEF.md` và `captures/2026-12-10/mb18-tay-ngan/BRIEF-B2.md` (mục 7). Không commit tệp này.

---

Bạn làm tiếp vũ khí **Boomerang** của Skyline Duel (Godot 4) cho tới khi đủ tài sản để Claude tích hợp vào game. Đọc trước, theo thứ tự:

1. `AGENTS.md`, `docs/workflow/asset-requests.md` (mục "Hai cổng duyệt: concept trước, ingame sau").
2. `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/weapon.md` (mục "A2 · Cơ chế", "Nổ (A2)", "Quy tắc tay cầm súng ở góc ngang 2D"), `prompts/style-lock.md`.
3. `captures/2026-12-10/vu-khi-boomerang/BRIEF.md` (toàn bộ, nhất là mục A2, B, Ràng buộc).
4. `captures/2026-12-10/mb18-tay-ngan/BRIEF-B2.md` (việc 7 và Ràng buộc) và `out/b2/GHI-CHU-INGAME.md` để biết cách ba súng đã được đo.
5. `docs/design/vu-khi-gunny.md` hàng 15 và ba quy luật Bpow; `docs/design/body-size-chuan.md`.

## Đã chốt (không hỏi lại)

- **Dáng:** B · ba cánh chữ Y (Thường, 0,74 H) và **B Pow v1 bốn thùy** (0,79 H khi bay). Nguồn: `out/a1/nguon/b-thuong.png`, `out/a1/nguon/b-pow.png`. Bản `b-pow-v2.png` bị loại.
- **Không có cơ chế bay quay về.** Đạn bay cầu vồng như vũ khí ném khác; khác ở hình, xoay, Pow và số liệu.
- **Dáng cầm theo MB-18 P2:** khung ném, cầm đầu một cánh. Thường xoay 80°; Pow v1 khi cầm thu còn 0,632 H, xoay −27°. Điểm phóng cố định `(31, −17)` hướng phải. Đạn khi bay giữ cỡ A1 (Pow 0,79 H), chỉ lúc cầm mới thu.
- **Hố Pow bằng hố thường.** Không thêm `pow_crater`, không sửa `match_rules.gd`. Pow chỉ khác hình, xoay, hệ số `pow` và nổ. `boomerang-no-ho.png` vẽ một cỡ hố cho cả hai dạng.
- **Vào `Catalog.DEMO_WEAPONS` khi tích hợp** (Claude làm, không phải bạn). Bậc đặc biệt 145/145/145/25, nhận qua quay rương, không bán.
- Số liệu đề xuất: `attributes` theo bảng Món của `BRIEF.md` (Công, Nhanh, May 145, Thủ 25; thứ tự bốn số chưa thống nhất giữa brief và kế hoạch, Claude chốt khi tích hợp, bạn không cần đụng), `damage` 230, `angles` 20–65, `crater` ~24, `shots` 1, `pierce` 0, `pow` ~1,4. Không đổi số ngoài mức này.

## Việc phải làm, chia ba đợt, mỗi đợt trình rồi DỪNG

### Đợt 1 · A2 cơ chế (cổng A) → `out/a2/`
- `boomerang-dan.png`: đạn thường, +ST (vòng vàng không xoay), +1/+2, x3 (ba viên phân biệt được, không chồng thành một), Pow. Ghi chiều và tốc độ xoay (Thường ~2 vòng/giây, Pow gấp đôi, quầng sáng không xoay). Hàng 640×360: đầu đạn ≥ 8 px, có viền.
- `boomerang-no-ho.png`: nổ thường là pháo hoa hồng nhỏ; nổ Pow có lõi trắng-vàng ở 0,1–0,25 s đầu rồi tung tia hồng-vàng. Một cỡ hố cho cả hai dạng.
- `boomerang-pow.png`: rút → bung cánh ghép trên tay (0,2–0,3 s) → nhả → bay xoay → chạm → hố. Khung bung cánh bắt đầu từ dáng cầm cố định trước ngực, không xoay theo góc ngắm. Đạn thường đặt cạnh Pow ở khung nhả.
- Nổ do AI vẽ: dùng prompt "Nổ (A2)" của mẫu, màu hồng, vàng, tâm trắng. Không chép hiệu ứng của game khác.
- Trình xong, liệt kê điểm cần người dùng chọn, rồi **dừng**. Không tự ghi duyệt.

### Đợt 2 · Cầm trên người (cổng B vòng 2b) → `captures/2026-12-10/mb18-tay-ngan/out/b2/`
Làm việc 7 của `BRIEF-B2.md`: sprite cầm Boomerang Thường và Pow v1 trên khung ném, ba bộ (ma-nơ-canh, Phi công, Nhẫn Giả Gió), hai hướng. Sửa `tools/captures/sd11_mb18_p2_ingame.gd` và script đo `out/b2/do-ingame.py` để có thêm hai Boomerang. Tiêu chí: 0 px vùng đầu ở 960, 640, ×4; 0 px khác biệt giữa 15°, 45°, 78°; đường bay 20 bước không cắt alpha vật ném sau điểm phóng và không chạm sàn; thước ngắm 0 px chồng nhân vật. Ghi đo riêng cho Boomerang vào `GHI-CHU-INGAME.md`, ghi "Chờ người dùng duyệt", rồi **dừng**.
Đợt 2 độc lập với đợt 1, làm song song được, nhưng trình riêng.

### Đợt 3 · Nháp ingame (cổng B) → `out/b/`, chỉ làm khi đợt 1 đã được duyệt
- Sprite nền trong suốt tách từ concept đã duyệt: món (ô trang bị, giữ thẳng, không đặt chéo), đạn các dạng, khung xoay, khung nổ, khung rút-bung-ném. Tên tệp rõ nghĩa, kèm bảng cỡ px.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`) bằng cảnh preview tạm, đủ tư thế, hai hướng. **Sandbox của bạn chặn màn hình ảo: không chạy Godot hay xvfb-run.** Dựng sprite, viết kịch bản chụp và script đo, ghi lệnh chạy vào `GHI-CHU-INGAME.md`; Claude chạy chụp và đo.
- `GHI-CHU-INGAME.md`: mốc đo trên sprite, chỗ lệch concept, và **danh sách việc tích hợp** (đường dẫn PNG đích trong `art/`, trường `combat`, `hold.pose`, `hold.launch_point`, tên `weapon_boomerang`, `weapon_id` `boomerang`, tên khung hình nổ). Trình rồi **dừng**.

## Ràng buộc
- **Không sửa** `art/`, `equipment/`, `battle/`, `ui/`, `tests/`. Không commit, không đổi nhánh, không stash. Tích hợp là việc của Claude sau khi người dùng duyệt cả hai cổng.
- Chữ, số, nhãn, thước vẽ đè bằng PIL hoặc Godot, không để AI vẽ chữ số.
- Prompt ảnh đã dùng ghi vào `out/PROMPTS.md` (mỗi đợt một mục). Ảnh Gunny trong `captures/gunny-vu-khi-tham-khao/` chỉ để bạn đối chiếu ý, không đính làm ảnh tham chiếu cho AI.
- Không chép hình, tên riêng, hiệu ứng hay âm thanh của Gunny hoặc DDTank. Chỉ học cơ chế.
- Không tự đổi tiêu chí, không tự ghi duyệt cổng nào. Không thêm nhánh giảm chuyển động.
- Khi dừng ở mỗi đợt, báo: tệp đã tạo, số đo, điểm cần người dùng quyết.
