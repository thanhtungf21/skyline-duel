# Brief: tay cầm vũ khí vẽ sẵn theo góc trên thân B · MB-13

Người dùng chốt hướng "khung cố định" cho avatar ngày 2026-12-10 ([kế hoạch model B](../../../docs/plan/sd-11-model-b-migration.md#so-sánh-cơ-chế-ddtank-41-và-skyline-hướng-đi-2026-12-10)). Rig chỉ được dời và xoay cả khung, **không kéo giãn**. Tay cầm hiện là chỗ duy nhất của model B còn kéo giãn, và gây lỗi tay duỗi dài khi ngắm cao (78°). Brief này thay tay kéo giãn bằng tay **vẽ sẵn ở 4 góc**.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Mọi kết quả ghi vào `captures/2026-12-10/tay-cam-goc/out/`. Không commit. Ghi prompt thật vào `out/PROMPTS.md`.

**Làm qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

1. Cổng A · Concept: đủ các tờ ở mục 4. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt **và** người dùng đã chốt câu hỏi R ở mục 2.

Chỉ một món: tay cầm của thân Phi công B (`body_hold`), dùng Pháo làm vũ khí mẫu. Các bộ khác (MB-5, MB-7) vẽ theo mẫu này sau.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/outfit.md` (mục **Cổng A phải trình**), `prompts/style-lock.md` (phong cách B)
- `docs/design/body-size-chuan.md`: mục **Ô và vùng** (khung `body_hold`) và **Tệp và công cụ**
- `docs/plan/sd-11-model-b-migration.md`: dòng MB-13 và bảng **Lệch giữa code avatar và hướng đã chốt** (L1, L2)
- Code để đọc số đo (không sửa): `equipment/style_b_art.gd` (`HOLD_*`, `UPPER_ARM`, `FOREARM`, `draw_arm`, `_limb`), `equipment/avatar_rig.gd` (`_reach_arm`), `equipment/battle_avatar.gd` (`_front_hold`, phần đặt vũ khí theo `muzzle`), `battle/match_rules.gd` (`MUZZLE_OFFSET`, `muzzle()`)
- Ma-nơ-canh thân cầm khung đầy đủ: `captures/2026-12-04/phong-cach-b-demo/chuan/body_hold.png` (2172×724). Bản dùng trong game là bản cắt và thu một nửa: `art/equipment/body/chuan/body_hold.png` (941×179, gốc cắt `HOLD_ORIGIN = (137, 177)`)
- Ảnh vũ khí: `art/equipment/arsenal/` (Pháo `weapon_cannon`, Lựu Đạn `weapon_grenade`, Sấm Sét `weapon_lightning`); neo trong `equipment/catalog.json` (`anchor` là đầu nòng, `grip` là chuôi)
- Quy tắc đã duyệt 2026-12-09: góc ngang chỉ hiện **tay gần**, cầm một tay

## 2. Vì sao tay duỗi, và câu hỏi R cần người dùng chốt

Số đo trong trận (đơn vị trận, gốc ở chân, trục y hướng xuống):

| Mốc | Giá trị |
| --- | --- |
| Điểm phóng của luật | `MUZZLE_OFFSET = (31, −17)`, **cố định**, không theo góc |
| Vai thân B khi nằm cầm | `(3,5; −5,7)` (`StyleB.shoulder()`) |
| Tay thả lỏng (bắp + cẳng tay) | khoảng 21 đơn vị (461 px khung × `hold_scale` 0,192 × 0,24) |
| Chuôi so với đầu nòng | Pháo `(−16,2; 3,2)`, Lựu Đạn `(−12,6; 5,9)`, Sấm Sét `(−16,2; 2,4)` |

Hiện vũ khí **xoay quanh đầu nòng** đặt ở điểm phóng, rồi tay kéo tới chuôi. Khoảng vai → chuôi Pháo theo góc ngắm:

| Góc | 0° | 15° | 30° | 45° | 60° | 78° | 90° |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Vai → chuôi | 13,9 | 13,3 | 15,0 | 18,4 | 22,6 | 27,7 | 31,1 |

Tay thật dài khoảng 21, nên ở 78° tay phải dài gấp 1,3 lần, ở 15° phải co còn 0,63 lần. Tay vẽ sẵn **không** giải được việc này nếu vũ khí vẫn xoay quanh đầu nòng.

**Câu hỏi R (người dùng chốt trước cổng B):**

- **R1 (đã chốt).** Vũ khí xoay quanh **bàn tay** (bàn tay cách vai một khoảng cố định theo ảnh tay của từng góc). Điểm phóng của luật đổi thành `bàn tay + hướng ngắm × độ dài chuôi → nòng`, nghĩa là điểm phóng đi theo góc như đầu nòng thật. Phải sửa `MatchRules.muzzle()`, kiểm lại quỹ đạo mẫu SD-12, tia đỏ admin và `match_rules_items`. Hình và luật khớp nhau.
- **R2.** Giữ luật như cũ. Vũ khí xoay quanh bàn tay, đạn vẫn xuất phát ở `(31, −17)`. Đầu nòng nhìn thấy lệch điểm phóng tới khoảng 10 đơn vị ở góc cao. Luật không đổi nhưng đạn có thể bay ra từ chỗ không phải đầu nòng.

**Người dùng đã chốt R1 (2026-12-10).** Cổng A và cổng B vẽ theo R1. Tờ cơ chế vẫn thể hiện cả hai để thấy khác biệt.

## 3. Món

| Mục | Tay cầm theo góc, thân Phi công B |
| --- | --- |
| Mã | `body_hold_arm_{0,30,60,90}` (tên tạm, chốt khi tích hợp) |
| Khung | Khung `body_hold` đầy đủ 2172×724, cùng gốc với ma-nơ-canh. Thân, cổ, vai không đổi; chỉ vẽ cánh tay gần (bắp, khuỷu, cẳng, bàn tay nắm) |
| Mốc phải giữ | Cổ `HOLD_NECK = (681, 203)`, vai `HOLD_SHOULDER = (670, 395)`, đế `HOLD_SOLE = 520` (khung đầy đủ). Gốc vai của mọi góc **trùng** `HOLD_SHOULDER` |
| Bốn góc | 0°, 30°, 60°, 90° so với mặt đất (nhìn phải). Mỗi góc phủ ±15° khi rig xoay nhẹ quanh vai: 0° phủ 0–15°, 30° phủ 15–45°, 60° phủ 45–75°, 90° phủ 75–90°. Vũ khí thật ngắm trong khoảng 15–78° |
| Bàn tay | Mỗi góc ghi tọa độ **tâm nắm tay** (điểm đặt chuôi) và hướng lòng bàn tay trên khung đầy đủ. Khoảng vai → tâm nắm gần bằng nhau ở cả bốn góc (lệch không quá 8%) vì tay không co giãn |
| Tay áo | Tay áo Phi công như tờ `body_hold` hiện tại: cổ tay áo, găng hoặc nắm tay giống bản đã duyệt |
| Sửa món cũ? | Tay hiện là hai mảnh `UPPER_ARM`, `FOREARM` trên cùng tờ, kéo giãn giữa vai và chuôi. Đặt bản hiện tại (chụp ở 0°, 45°, 78°, 90°) cạnh bản đề xuất |

## 4. Cổng A · Concept (`out/concept/`)

Mốc, nhãn, thước, vòng tròn vẽ đè bằng script (PIL), không để AI vẽ chữ số.

| Tờ | Nội dung |
| --- | --- |
| `tay-4-goc.png` | Bốn ảnh tay trên ma-nơ-canh `body_hold` khung đầy đủ, cạnh nhau. Đánh dấu vai, khuỷu, tâm nắm; ghi khoảng vai → tâm nắm của từng góc |
| `tay-4-goc-phao.png` | Như trên, có Pháo đặt chuôi vào tâm nắm, nòng theo góc. Thêm hai góc trung gian 45° và 78° (dùng ảnh gần nhất xoay quanh vai) để thấy chỗ nối giữa hai ảnh |
| `tay-co-che.png` | Tờ cơ chế: (a) hiện tại, vũ khí xoay quanh đầu nòng cố định, vòng chuôi văng ra sau; (b) R1, vũ khí xoay quanh tay, đầu nòng đi theo góc; (c) R2, như R1 nhưng đánh dấu điểm phóng cố định `(31, −17)` và khoảng lệch tới đầu nòng. Vẽ ở đơn vị trận theo bảng mục 2 |
| `tay-ba-vu-khi.png` | Bốn góc với Pháo, Lựu Đạn và Sấm Sét để xem một bộ tay dùng chung được cho ba vũ khí demo |
| `tay-truoc-sau.png` | Hàng trên: bản hiện tại kéo giãn ở 0°, 45°, 78°, 90°. Hàng dưới: bản đề xuất ở cùng góc |
| `tay-nho.png` | Toàn thân nằm cầm Pháo ở cỡ trận thật, thu về 960×540 và 640×360, bốn góc |

Yêu cầu chung:

- Vẽ đè lên ma-nơ-canh khung đầy đủ, giữ nguyên khung. Ảnh lệch khung thì căn bằng `tools/align_to_mannequin.py` (dùng `--ignore` khoanh vùng tay).
- Nền là sân Bến Mây. Không thêm nhân vật, cảnh hay vật trang trí ngoài brief.
- Không tay xa trong góc ngang.

Trình xong thì **dừng**. Liệt kê điểm người dùng cần chọn, gồm câu hỏi R.

## 5. Cổng B · Bản nháp ingame (`out/ingame/`)

Chỉ làm khi cổng A đã duyệt và R đã chốt. Vẫn không ghi vào `art/`, `equipment/`, `battle/`.

- Bốn sprite tay nền trong suốt, cắt theo hộp chung của khung `body_hold` (cùng gốc `HOLD_ORIGIN`), thu một nửa như các tờ thân đang dùng. Ghi gốc cắt và cỡ vào `out/ingame/tay.json` (theo MB-15: gốc là dữ liệu do công cụ sinh, không chỉnh tay).
- Bảng số đo `GHI-CHU-INGAME.md`: vai, tâm nắm, hướng lòng bàn tay của từng góc trên khung đầy đủ; cách rig chọn ảnh và góc xoay; điểm phóng theo R đã chốt.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`) bằng cảnh preview tạm: góc 0°, 15°, 45°, 65°, 78°, 90°, cả hai hướng, Pháo, Lựu Đạn, Sấm Sét. Thêm một dải khung ngắm liên tục 15→78° để thấy lúc đổi ảnh có giật không.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp và sửa code (rig chọn ảnh theo góc, bỏ `_limb`, `_reach_arm`; sửa `MatchRules.muzzle()` theo R1 kèm test).

## 6. Tiêu chí nghiệm thu (từ MB-13)

- Mỗi góc là một ảnh trên cùng khung thân cầm. Rig chọn ảnh gần góc ngắm nhất, chỉ xoay quanh vai trong ±15°, tỷ lệ luôn 1.
- Tay không dài hơn tay thật ở mọi góc 0–90°. Chuôi vũ khí nằm trong bàn tay ở cả bốn góc.
- Điểm phóng đạn trùng đầu nòng nhìn thấy ở mọi góc (R1).
- Ngắm liên tục không giật hình khi đổi ảnh.
- `avatar_layers` có ca 0°, 45°, 78°, 90°. Chụp trước và sau ở 960×540 và 640×360.

## 7. Ràng buộc

- Không chép hình, tên riêng, hiệu ứng của game khác. Chỉ học cơ chế.
- Không sửa code, `art/`, `equipment/`. Không commit. Không chạy lệnh git làm đổi nhánh hay stash.
- Không đổi thân, cổ, vai, đầu của ma-nơ-canh. Chỉ vẽ cánh tay gần.
