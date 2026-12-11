# Brief: rework vũ khí Phi Tiêu (kunai thường, shuriken lớn Pow) · SD-11

Người dùng chốt 2026-12-11: bắn thường ném **kunai** ninja, Pow ném **một shuriken lớn xoay trên không**, đạn **xé gió** (vệt trắng hoặc vàng nhẹ), đeo lưng bằng **shuriken lớn** (phương án A), cơ chế bắn là **ném**.

Hiện tại: `weapon_dart` đeo **bao ngắn chéo lưng** (`art/equipment/arsenal/dart.png`, `mount: "long"`, `tilt` -0,61, `hold.launch: "fixed"`). Đạn thường là polygon vector tím `#cf9cf8` dài 16 px, chỉ bám hướng bay (`equipment/battle_weapon_art.gd`, nhánh `"dart"`). Pow chỉ nhân sát thương ×1,38, **không đổi hình**. Vệt bay và chớp phóng dùng chung với các vũ khí khác, nét mảnh. Chạm là dấu cộng nhỏ.

Chưa tích hợp: không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`. Mọi kết quả ghi vào `captures/2026-12-11/vu-khi-phi-tieu-kunai/out/`. Không commit.

## Điểm dừng
1. **A1 · Chọn dáng** → trình rồi dừng.
2. **A2 · Cơ chế** → chỉ làm khi A1 đã chọn dáng; trình rồi dừng.
3. **B · Nháp ingame** → chỉ làm khi A2 đã duyệt; trình rồi dừng.

Hai cổng duyệt: concept (A1, A2) rồi nháp ingame (B), mới tích hợp. Brief này dừng ở B.

## Đọc trước
- `docs/skills/skyline-equipment-art/prompts/weapon.md`, `weapon-brief.md`, `style-lock.md`
- `docs/design/body-size-chuan.md`
- `docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau`
- Dáng cầm cố định P2 (MB-18): `captures/2026-12-10/mb18-tay-ngan/BRIEF-P2.md`, `out/a-p2/DUYET.md`, `DIEM-PHONG-P2.md`. Vật ném dùng khung thân cầm **ném**, hình vũ khí **không xoay theo góc ngắm**.
- Mẫu vật ném đã qua cổng: `captures/2026-12-10/vu-khi-lu-gach-minotaur/BRIEF.md` (Pow đổi vật), `captures/2026-12-10/vu-khi-boomerang/BRIEF.md`
- Tham chiếu hiện tại: `art/equipment/arsenal/dart.png`, `grenade.png`, `lightning.png`
- Gunny chỉ để học cơ chế, **không chép, không đính cho AI**: `captures/gunny-vu-khi-tham-khao/` hàng 5 (Phi tiêu), `docs/design/vu-khi-gunny.md` mục "Phân tích hình". Gunny: thường một phi tiêu bạc, Bpow ba phi tiêu vàng ghép, cả hai xoay mỗi 2 tick. Skyline khác: Pow là **một** shuriken lớn, vì Pháo, Sấm Sét, Giỏ Đồ đã là Pow ba viên.

## Món
| Mục | Dạng thường | Dạng Pow |
| --- | --- | --- |
| Tên, `item_id` | Phi Tiêu, `weapon_dart` (`weapon_id` và `combat.id`: `dart`). **Giữ id**, không đổi tên hiển thị | cùng món |
| Vai trò | Vật ném, Nhanh cao (275), công thủ thấp | Một phát mạnh hơn |
| Hình dáng | **Kunai ninja**: lưỡi lá nhọn hai cạnh, cán ngắn quấn vải, **vòng tròn ở đuôi**. Nhỏ gọn, đọc rõ ở 20 px. Bám hướng bay, **không xoay** | **Shuriken lớn** 4 cánh nhọn, lỗ tròn giữa. To hơn kunai khoảng 2 lần, **khác hẳn hình bóng kunai** ở 20 px. **Xoay trên không** |
| Màu | Thép trắng xanh, viền xanh đen, quấn vải nâu hoặc đỏ sẫm | Thép sáng, lõi trắng, viền vàng nhạt, viền tối ngoài |
| Vệt xé gió | Một vệt **trắng** mảnh, nhọn dần về đuôi, kèm 2–3 sợi gió song song ngắn | Vệt cung xoáy theo vòng xoay, **trắng ngả vàng nhẹ** `#fff3c4`, dày hơn vệt kunai |
| Cách đeo khi nghỉ | **Shuriken lớn buộc dây sau lưng** (thay bao ngắn). Kunai cài vào dây đeo shuriken hoặc đai, thấy một hai chuôi vòng. Chọn vị trí không che nhận diện Túi Vũ Khí và Tủ Thuốc (hai món đeo túi) | — |
| Động tác | **Ném một tay** (khung thân cầm ném P2): tay gần rút kunai từ dây đeo, vung qua vai, nhả | Tay gần gỡ shuriken khỏi lưng, giơ lên, ném. Gỡ và xoay nhẹ trên tay 0,2–0,3 s |
| Xoay khi bay | Không xoay, bám hướng | Quay quanh tâm. Tốc độ để người xem thấy xoay mượt ở nhịp luật 25 Hz, **không để nhìn đứng yên hoặc quay ngược** |
| Số liệu (`combat`), **không đổi** | `attributes` Công 66, Thủ 33, Nhanh 275, May 44. `angles` 15–64, `damage` 220, `crater` 18, `shots` 1, `pierce` 0 | `pow` 1,38 (giữ). **Một đạn duy nhất**: không thêm đạn con, không `pow_shot_scale`, không đổi `match_rules.gd`. Hố Pow có thể lớn hơn chỉ ở hình hiển thị, bán kính do luật giữ nguyên |

## Giữ và đổi
- Giữ: `item_id`, tên, chỉ số, góc 15–64, `damage`, `crater`, `pow`, `shots`, vai trò Nhanh cao. Mốc điểm nhả theo luật.
- Đổi: hình đạn thường (kunai), **đạn Pow đổi vật** (shuriken lớn xoay), vật đeo lưng (shuriken lớn thay bao), động tác (ném tay thay `launch: fixed`), bảng màu (từ tím sang trắng và vàng nhạt), vệt xé gió, chớp phóng, vết chạm.
- Lưu ý màu: Sấm Sét đã dùng vàng `#ffe376`. Phi Tiêu chủ đạo **trắng**, vàng chỉ nhạt ở Pow và viền. Không dùng tím.

## A1 (`out/a1/`)
Làm đúng mục "A1 · Chọn dáng" của mẫu vũ khí. Yêu cầu riêng:
- 3 phương án khác **silhouette** cho cặp (kunai, shuriken lớn đeo lưng):
  - (a) shuriken 4 cánh thẳng nhọn, kunai lá hẹp
  - (b) shuriken 4 cánh cong lưỡi liềm, kunai lá rộng có khía
  - (c) shuriken 6 cánh hoặc cánh bầu, kunai ngắn cán vòng lớn
- Mỗi phương án vẽ: kunai đứng riêng, shuriken đứng riêng, **shuriken đeo lưng trên ma-nơ-canh** (hai hướng), dáng cầm ném P2, ô trang bị vuông cỡ lớn và 48 px, một ô thu nhỏ 640×360.
- Shuriken lớn đeo lưng: thước chiều dài theo H (vật ném ≤ 0,8H). Trình vùng chồng thân và đầu khi nhân vật đứng và bò.
- Pow phải khác hình bóng hẳn kunai ở 20 px, đọc được ở 640×360.
- Đặt cạnh Lựu Đạn, Lu Gạch và Pháo ở cùng tỉ lệ để kiểm cỡ và kiểm nhận diện, không trùng nhóm túi.
- Ô trang bị giữ thẳng, món gọn. Không đặt chéo 45°.

Prompt ảnh (mỗi phương án), **ghi vào `out/PROMPTS.md`**:
```
<dán khóa phong cách>
Kunai ninja <kiểu a|b|c> cho game bắn tọa độ, đặt nằm ngang, mũi nhọn hướng sang phải.
Lưỡi lá nhọn hai cạnh thép trắng xanh, cán ngắn quấn vải <nâu|đỏ sẫm>, vòng tròn ở đuôi.
Đọc rõ hình dáng ở 20 px. Không có tay, không có nhân vật.
```
```
<dán khóa phong cách>
Shuriken lớn <kiểu a|b|c> cho game bắn tọa độ, nhìn thẳng mặt, đối xứng quay,
<4 cánh thẳng nhọn | 4 cánh cong lưỡi liềm | 6 cánh>, lỗ tròn ở giữa, thép sáng viền vàng nhạt.
Cùng bảng màu và chi tiết với ảnh kunai tham chiếu, to và dữ hơn.
Đọc rõ hình dáng ở 20 px, khác hẳn kunai. Không có tay, không có nhân vật.
```
Trình xong, nêu khuyến nghị chọn phương án nào và vì sao, rồi **dừng**.

## A2 (`out/a2/`)
Làm đúng mục "A2 · Cơ chế" và "Quy tắc tay cầm súng ở góc ngang 2D" của mẫu vũ khí. Yêu cầu riêng: dùng nắm tay chibi tròn hoặc bầu nhẹ, một mảng có viền, bỏ vạch ngón và mảnh ngón rời. Bốn tờ:

| Tờ | Nội dung riêng cho Phi Tiêu |
| --- | --- |
| `phi-tieu-vu-khi.png` | Shuriken lớn đứng riêng, khi **đeo lưng** và khi **cầm ném**. Kunai cài ở dây. Đánh dấu điểm đeo, điểm rút, điểm nắm, điểm nhả |
| `phi-tieu-dan.png` | Kunai (thường) và shuriken (Pow), mỗi loại có vệt xé gió và chiều xoay. Hàng thu nhỏ 640×360 với đầu đạn tối thiểu ~8 px (kunai) và ~14 px (shuriken), có viền. Thể hiện **ít nhất 4 pha xoay của shuriken** để thấy không bị nhìn đứng yên |
| `phi-tieu-no-ho.png` | Chớp "xẹt" → vết chém → bụi → hố trên nền sân thật. Vết chém **V** cho thường, **X** cho Pow. Vòng bán kính hố và vòng sát thương đúng tỉ lệ (hố 18 theo luật), có người đứng cạnh |
| `phi-tieu-pow.png` | Từng khung: rút kunai hoặc gỡ shuriken → giữ lực → nhả → bay → chạm → hố. Kunai thường đặt cạnh shuriken Pow ở khung nhả. Có khung chuyển (kunai tay → shuriken tay) ở pha Pow |

Phần chữ: kiểu ném và nhịp (giây), tốc độ xoay đề xuất (vòng/giây) và lý do chọn để không bị alias ở 25 Hz, bảng `combat` trước và sau (không đổi), bảng màu vệt, câu hỏi còn mở. Phần đã biết còn mở: thêm mã **đổi đạn và đổi vật cầm khi Pow** cho Phi Tiêu, như Lựu Đạn (bom thành ngư lôi). Cờ `one_hand` và `pivot` trong `ITEMS`. Vệt xé gió cần nhánh vệt riêng, không dùng `flight_trail` chung. Không làm trong brief này, chỉ liệt kê.

Prompt ảnh nổ (bỏ hai dòng "chỉ một đối tượng" của khóa phong cách), ghi vào `PROMPTS.md`:
```
<dán khóa phong cách, bỏ dòng cấm hiệu ứng rời>
Bốn khung chạm của phi tiêu ninja, xếp hàng ngang cùng tỉ lệ: nét xẹt trắng, vết chém V, mảnh bụi, khói tan.
Màu trắng và vàng nhạt, nét hoạt hình. Không vẽ mặt đất, hố, nhân vật hay chữ.
Nền đơn sắc xanh lá #00ff00.
```

## B (`out/b/`)
- Sprite nền trong suốt tách từ concept đã duyệt: kunai, shuriken (đạn và đeo), vệt, chớp, vết chạm.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`) bằng cảnh preview tạm, đủ tư thế đã trình (đeo, rút, ném, bay, chạm), cả hai hướng.
- `GHI-CHU-INGAME.md`: mốc đo trên sprite, chỗ lệch concept, việc cần làm khi tích hợp.

## Ràng buộc
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.
- Không chép hình, tên riêng, hiệu ứng hay âm thanh của game khác. Chỉ học cơ chế.
- Không commit. Không đổi số liệu chiến đấu.
- Không thêm nhánh giảm chuyển động riêng cho hiệu ứng mới (quy tắc dự án), trừ khi người dùng yêu cầu.
- Pow phải thể hiện rõ: **một** shuriken, không phải ba viên.
