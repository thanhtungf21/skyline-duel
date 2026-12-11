# Brief cho Codex: thiết kế lại Pháo, Lựu Đạn và Sấm Sét theo thiên hướng Gunny 4.1

Người dùng muốn làm lại ba vũ khí demo theo **cách Gunny 4.1 thiết kế vũ khí**, không dựa trên nguyên mẫu Skyline hiện tại. Đợt này **chưa sửa code**: **không sửa `battle/`, `equipment/`, `art/`, `ui/`**. Ghi mọi kết quả vào `captures/2026-12-04/vu-khi-gunny41/out/`.

**Làm từng món, qua hai cổng duyệt** (chi tiết ở mục 5):

1. **Cổng A: concept đủ cơ chế.** Ảnh concept cho ngoại hình, **đạn**, **nổ và hố**, **Pow**, cùng phần thiết kế chữ của món đó. Sửa concept rẻ nên mọi sai sót về hình và cơ chế phải lộ ra ở đây.
2. **Cổng B: bản nháp ingame.** Chỉ làm sau khi người dùng duyệt cổng A của món đó. Đặt sprite lên ma-nơ-canh chuẩn và chụp trong Godot ở đúng cỡ trận. Vẫn chỉ làm trong `captures/`.

Thứ tự: **Pháo** (A → duyệt → B → duyệt), rồi Lựu Đạn, rồi Sấm Sét. Món sau có thể bắt đầu cổng A khi món trước đã qua cổng A. Dừng lại ở mỗi cổng, trình người dùng và chờ trả lời. Claude rà với code và luật trước khi triển khai thật.

Chỉ học **cơ chế và cách tổ chức** của Gunny 4.1. Không chép hình, sprite, tên riêng, hiệu ứng hay âm thanh của Gunny. Hình mới là thiết kế của Skyline theo phong cách chibi B (viền xanh than `#17284b`, màu phẳng tươi, một bậc bóng), xem `docs/skills/skyline-equipment-art/prompts/style-lock.md` và `captures/2026-12-04/phong-cach-b-demo/out/05-cannon.png`.

## 1. Đọc trước

**Skyline (hiện trạng):**
- `docs/plan/sd-11-equipment.md` — mục "Chín vũ khí cơ bản", "Rà hiệu ứng bắn", "Bản thử Pháo, Lựu Đạn và Sấm Sét", "Ba vũ khí chính của demo" và "Chuẩn nghiệm thu khi mở lại vũ khí".
- `equipment/catalog.json` — khối `combat` của `weapon_cannon`, `weapon_grenade`, `weapon_lightning` (`angles`, `damage`, `crater`, `pow`, `shots`, `pierce`).
- `battle/match_rules.gd` — cách dùng các số đó (`pow_spread`, hố nhỏ lại 30% khi bắn tỏa), `_cut_platform`, `craters: Array[Vector3]`, Nuclear (ví dụ một hố lớn đặc biệt).
- `equipment/battle_weapon_art.gd` — hình đầu đạn, vệt, va chạm hiện có.
- `docs/rules/ballistics.md`, `docs/rules/match-flow.md#rơi-sau-vụ-nổ-sd-09`, `docs/rules/architecture.md` (địa hình phá được).
- `docs/plan/sd-09-terrain-interface.md` — hố hiện là **hình tròn** (x, y, bán kính) trên cột 4 px; bản đích T1 là mặt nạ lưới 2 × 2, chưa làm.
- `docs/design/body-size-chuan.md` — ma-nơ-canh và khung chuẩn.

**DDTank41 tại `7fcb55290e4c7aabd6887d3c1ccd2621b5080924`** (clone ở `../DDTank41`):
- `GameAdmin/Backup/XMLReader/XMLImport/bombconfig.xml` — mỗi vũ khí có 5 loại đạn: `Common`, `CommonAddWound` (khi dùng đạo cụ tăng sát thương), `CommonMultiBall` (khi dùng +1/+2/×3), `Special` (Pow), `SpecialII`.
- `Tank.Request/BallList.xml` — mỗi loại đạn: `Power`, `Radii` (bán kính sát thương), `Crater` (id hình hố), `FlyingPartical`, `BombPartical`, `IsSpin`/`SpinV`/`SpinVA`, `Amount` (số viên), `Shake`, `ActionType` (0 nâng súng, 1 ném), `ShootSound`, `BombSound`.
- `Game.Logic/BallMgr.cs` (`bomb\{id}.bomb` → `Tile`), `Game.Logic/Phy/Object/SimpleBomb.cs` (`m_map.Dig(x, y, shape)`), `Game.Logic/Phy/Maps/Map.cs` (`Dig` trên hai lớp đất).
- `Source Flash/src/game/actions/PrepareShootAction.as`, `ShootBombAction.as`, `Source Flash/src/game/objects/SimpleBomb.as`.
- Mẫu vũ khí trong `Tank.Request/TemplateAlllist.xml` (nén zlib): 7006 VIP-Pháo, 7015 WOW-Pháo, 7007 VIP-Lựu đạn, 7009 VIP-Sấm sét.

## 2. Phân tích Claude đã làm (kiểm lại, đừng chép mù)

| | Pháo | Lựu Đạn | Sấm Sét |
| --- | --- | --- | --- |
| **DDTank · đạn thường** | 161: Power 1, Radii 55, hố 161, nâng súng | 101: Power 1, Radii 55, hố 101, ném | 141: Power 1, Radii 55, hố 141, ném |
| **DDTank · đạn đạo cụ** | +ST 1612, nhiều viên 1611 (hình bay riêng) | +ST 1012, nhiều viên 1011 | +ST 1412, nhiều viên 1411 |
| **DDTank · Pow** | 171: **3 viên** × 0,6, Radii 45, hố nhỏ 171 | 111: **1 viên** × 1,3, Radii 65, hố to 111 | 151: **3 viên** × 0,6, Radii 65, hố 151 |
| **Skyline hiện tại** | Góc 20–65°, ST 225, hố 17, Pow **một viên** ×1,64 | Góc 45–78°, ST 220, hố 47, Pow ×1,24 | Góc 20–65°, ST 220, hố 24, Pow 3 tia ×1,49, bỏ qua 65% giáp |

Điểm rút ra:
1. **Đạn thường của DDTank gần như bằng nhau** (Power 1, Radii 55). Vũ khí khác nhau chủ yếu ở **hình, động tác, hình hố và Pow**. Skyline đang tạo khác biệt chủ yếu bằng bán kính hố (17 → 47).
2. **Pow là bản sắc vũ khí**: Pháo và Sấm Sét tỏa 3 viên yếu, Lựu Đạn dồn 1 viên mạnh hố to. Pow Pháo của Skyline đang ngược với DDTank.
3. **Mỗi vũ khí có đạn riêng cho trạng thái đạo cụ** (+ST, nhiều viên). Skyline dùng chung hình cho mọi trạng thái.
4. **Hố là hình bitmap riêng từng loại đạn**, tách khỏi bán kính sát thương. Skyline hiện chỉ có hố tròn.
5. Mọi đạn thường đều rung màn (`Shake`). Lựu Đạn có xoay khi bay (`SpinV`).
6. Chưa thấy "bỏ qua giáp" của Sấm Sét trong dữ liệu đạn; nếu giữ, ghi rõ là luật riêng của Skyline.

## 3. Việc cần làm

Với **mỗi** vũ khí, viết thiết kế theo đúng các mục dưới, rồi tạo concept ảnh.

### 3.1 Ngoại hình
- Hình vũ khí khi đeo lưng và khi cầm, theo phong cách B. Vật thể dễ nhận ra ở 640×360.
- Điểm nắm, điểm phát (miệng nòng, tay ném, đầu trượng), điểm đeo lưng. Ghi tọa độ trên ảnh.
- Chiều dài so với chiều cao đầu H của ma-nơ-canh (đề xuất: súng dài ≤ 2H, vật ném ≤ 0,8H).

### 3.2 Cơ chế bắn
- Kiểu động tác: nâng súng hay ném (như `ActionType`). Nhịp rút, giữ lực, nhả, giật, cất (giây).
- Góc cho phép, sát thương gốc, ảnh hưởng gió, nếu đề xuất đổi so với bảng Skyline thì ghi lý do và mức chênh.

### 3.3 Đạn và hiệu ứng bay
- Năm biến thể như DDTank: **thường**, **khi +ST**, **khi nhiều viên (+1/+2/×3)**, **Pow**, và (nếu cần) Pow II. Mỗi biến thể: hình đầu đạn, cỡ ở 640×360 (tối thiểu ~8 px, có viền tương phản), vệt bay, xoay hay bám hướng bay.
- Chế độ giảm chuyển động: vệt và xoay thay bằng gì để vẫn đọc được đạn.

### 3.4 Va chạm và hố đạn — phải tương thích địa hình đục
- Hiệu ứng nổ: chớp, mảnh văng, bụi, rung màn (mạnh/nhẹ, thời lượng), màu theo vật liệu bản đồ.
- **Hố: hiện tại chỉ có hình tròn.** Mỗi loại đạn ghi **bán kính hố** (px sân, sân 1440 × 810) và **bán kính sát thương** riêng, như `Crater` tách `Radii`.
- Nếu muốn hố khác tròn (hình răng cưa, chữ V, vệt dài), ghi thành **đề xuất cho T1**: mô tả hình mặt nạ trên lưới 2 × 2, số nguyên, tất định, cùng thứ tự khoét để phát lại và máy chủ khớp. Bản tròn vẫn phải có để chạy ngay.
- Phần trang trí mép hố (viền cháy, tro, vết sẫm) chỉ là hình, không đổi va chạm.
- Hố không được làm người đứng cạnh rơi oan: ghi cách hố tương tác luật rơi SD-09 (hố sâu nào thì xuyên sàn Bến Mây).

### 3.5 Pow
- Theo hướng DDTank: Pháo và Sấm Sét tỏa 3 viên; Lựu Đạn 1 viên mạnh, hố to. Được đề xuất khác nếu có lý do lối chơi.
- Ghi số viên, hệ số mỗi viên, góc xòe, bán kính hố và sát thương, hiệu ứng riêng. So tổng sát thương kỳ vọng với Pow hiện tại để giữ cân bằng (xem `tools/sim_stats_balance.py`).
- Pow phải nhìn khác đạn thường ngay từ khung nhả (màu, cỡ, tiếng).

## 4. Ràng buộc
- Luật trận tất định: không ngẫu nhiên ngoài RNG đã có, cùng seed và lệnh cho cùng kết quả.
- Không đổi luật đạo cụ, gió, lực, rơi; chỉ đề xuất số của ba vũ khí, có bảng trước/sau.
- Đọc được ở 960×540 và 640×360, không che HUD.
- Không thêm vũ khí thứ tư. Băng và Bay giữ hiệu ứng riêng.

## 5. Bàn giao theo cổng duyệt

`<mon>` là `phao`, `luu-dan`, `sam-set`.

### 5.1 Cổng A: concept đủ cơ chế (`out/<mon>/concept/`)

Một lần trình gồm **đủ bốn tờ ảnh và phần chữ** của món đó. Không trình riêng hình vũ khí.

| Tệp | Nội dung |
| --- | --- |
| `<mon>-vu-khi.png` | Vũ khí đứng riêng, khi cầm và khi đeo lưng trên **ma-nơ-canh chuẩn** ([body-size-chuan](../../../docs/design/body-size-chuan.md)). Đánh dấu điểm nắm, điểm phát, điểm đeo, kèm thước chiều dài theo H. Có một ô thu nhỏ đúng cỡ 640×360. |
| `<mon>-dan.png` | Năm biến thể đạn (thường, +ST, nhiều viên, Pow, Pow II nếu có) đặt cạnh nhau. Mỗi biến thể có nhãn, vệt bay, chiều xoay. Có hàng thu nhỏ đúng cỡ 640×360 và hàng ở chế độ giảm chuyển động. |
| `<mon>-no-ho.png` | Storyboard chớp → mảnh → bụi → hố. Vẽ hố thường và hố Pow trên nền Bến Mây, kèm vòng bán kính hố và vòng bán kính sát thương theo đúng tỉ lệ. Có hình người đứng cạnh hố để thấy luật rơi. |
| `<mon>-pow.png` | Storyboard Pow theo khung: rút → giữ lực → nhả → bay (xòe hoặc dồn) → chạm → hố. Đặt đạn thường cạnh Pow ở khung nhả để thấy khác ngay. |
| `THIET-KE-VU-KHI.md` | Mục của món này, đủ mục 3: nhịp động tác (giây), bảng số trước/sau, đề xuất hố T1, câu hỏi còn mở. Thêm vào cùng một tệp chung ở `out/`. |
| `PROMPTS.md` | Prompt ảnh thật đã dùng cho món này. Thêm vào cùng một tệp chung ở `out/`. |

Yêu cầu riêng cho ảnh concept:

- Ảnh AI chỉ là phác. Ghi nhãn, thước, vòng bán kính và tọa độ thì **vẽ đè bằng script** (PIL hoặc tương tự) để số đúng, không để AI tự vẽ chữ số.
- Nền trận dùng Bến Mây (bố cục ở `docs/design/characters-and-arena.md#bến-mây`). Không vẽ thêm nhân vật, lâu đài hay vật trang trí ngoài brief.
- Hình phải đúng loại: Pháo là **nòng pháo vác hoặc ôm hai tay**, không có báng súng lục. Lựu Đạn là vật ném cầm một tay. Sấm Sét là trượng hoặc ống phóng tia.
- Bản `out/phao-concept.png` hiện có chưa đạt: thiếu đạn, nổ, Pow, tọa độ và tỉ lệ H; ma-nơ-canh không chuẩn; báng súng lục; nền lâu đài và có thêm nhân vật cầm kiếm. Giữ lại ý nòng xanh, miệng cam, biểu tượng mây nếu hợp, rồi làm lại theo mục này.

Trình xong thì **dừng**. Ghi trong câu trả lời những điểm người dùng cần chọn. Sửa theo góp ý cho tới khi được duyệt.

### 5.2 Cổng B: bản nháp ingame (`out/<mon>/ingame/`)

Chỉ làm khi cổng A của món đó đã được duyệt. Vẫn **không ghi vào `art/`, `equipment/catalog.json`, `battle/`**.

| Tệp | Nội dung |
| --- | --- |
| `<mon>-sprite.png` | Sprite nền trong suốt tách từ concept đã duyệt, đúng hướng và tỉ lệ. Căn bằng `tools/align_to_mannequin.py` nếu cần. |
| `<mon>-fit.txt` / `.png` | Kết quả `tools/fit_check.py` trên ma-nơ-canh chuẩn |
| `<mon>-godot-960.png`, `<mon>-godot-640.png` | Chụp Godot ([màn hình ảo](../../../docs/workflow/screen-capture.md)) cảnh cầm ngắm và đeo lưng, dùng cảnh preview tạm (ví dụ `tools/wardrobe_pose_preview.gd`). Không sửa cảnh thật. |
| `<mon>-dan-ingame.png` | Đầu đạn thường và Pow ở đúng cỡ trên nền Bến Mây 960×540 và 640×360. Kèm một khung đạn bay, một khung hố tròn đúng bán kính đề xuất. |
| `GHI-CHU-INGAME.md` | Tọa độ điểm nắm, phát, đeo đo được trên sprite, chênh so với concept. Ghi những gì concept không làm được khi về đúng cỡ. |

Trình xong thì **dừng** chờ duyệt. Sau khi duyệt, Claude rà và triển khai thật theo [quy trình yêu cầu trang bị](../../../docs/workflow/asset-requests.md).
