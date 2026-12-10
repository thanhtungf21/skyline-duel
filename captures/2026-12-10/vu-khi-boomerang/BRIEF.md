# Brief: tạo vũ khí Boomerang

Người dùng muốn thêm Boomerang vào bộ vũ khí Skyline, dựa trên phần phân tích Gunny ở
`docs/design/vu-khi-gunny.md`. **Không làm cơ chế bay quay về** (người dùng chốt 2026-12-10):
đạn bay cầu vồng như mọi vũ khí ném, khác ở hình, chuyển động xoay, Pow và số liệu.

Chưa tích hợp: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào
`captures/2026-12-10/vu-khi-boomerang/out/`.

## Cập nhật 2026-12-10: áp MB-18 và làm A2 cùng đợt
- A1 đã chốt: **B Thường** (ba cánh chữ Y, 0,74 H) và **B Pow v1** (bốn thùy, 0,79 H khi bay). Dáng cầm theo P2 (cổng A đã duyệt): Thường cầm đầu một cánh, xoay 80°; Pow v1 cầm thu còn 0,632 H, xoay −27°; điểm phóng cố định `(31, −17)`.
- **A2 làm cùng đợt với cổng B vòng 2** (`../mb18-tay-ngan/BRIEF-B2.md` mục 7). Hai việc độc lập, trình riêng, dừng riêng.
- A2 phải khớp P2: đạn khi bay giữ cỡ A1 (Pow 0,79 H), chỉ lúc cầm mới thu 0,632 H. Khung "rút → bung cánh ghép" của `boomerang-pow.png` bắt đầu từ dáng cầm cố định trước ngực, không xoay theo góc ngắm.
- **Người dùng chốt 2026-12-10:** (câu 3) Boomerang **vào `Catalog.DEMO_WEAPONS`** khi tích hợp, sau hai cổng duyệt; (câu 2) **không thêm `pow_crater`**, không sửa `match_rules.gd`: hố Pow **bằng hố thường**, Pow chỉ khác hình, xoay, hệ số `pow` và nổ. Bỏ cột "hố Pow ×1,2" ở A2; `boomerang-no-ho.png` vẽ một cỡ hố cho cả hai dạng.
- **Câu 1 chốt 2026-12-10:** bậc **đặc biệt 145/145/145/25** (ngoài ngân sách WOW, người dùng chấp nhận), **nhận qua quay rương**, không bán. Số liệu `combat` giữ mức đề xuất ở bảng Món. Khi tích hợp, chọn rương nào (Rương Thần Tài SD-18 hay Hòm may mắn SD-17) và tỉ lệ rơi thì ghi vào bảng của rương đó, không tự đặt.

## Điểm dừng
1. **A1 · Chọn dáng** → trình rồi dừng.
2. **A2 · Cơ chế** → chỉ làm khi A1 đã chọn dáng; trình rồi dừng.
3. **B · Nháp ingame** → chỉ làm khi A2 đã duyệt; trình rồi dừng.

## Đọc trước
- `docs/skills/skyline-equipment-art/prompts/weapon.md` (nội dung từng tờ, prompt ảnh)
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`
- `docs/design/body-size-chuan.md`
- `docs/design/vu-khi-gunny.md`: hàng 15 của ba bảng số, mục "Phân tích hình" và ba quy luật Bpow
- Món tham chiếu để so nét và cỡ: `weapon_dart` (`art/equipment/arsenal/dart.png`, vật ném gọn,
  bay bám hướng) và `weapon_grenade` (`art/equipment/arsenal/grenade.png`, ném một tay, Pow đổi đạn)
- Ảnh Gunny chỉ để đối chiếu nhịp và ý tưởng, không chép:
  `captures/gunny-vu-khi-tham-khao/15-boomerang/` (`dan.png`, `no.png`, các GIF)

## Gunny làm gì (đã tra, chỉ học ý)
| Mục | Gunny | Skyline lấy gì |
| --- | --- | --- |
| Đạn thường | Một boomerang cam có quầng, xoay (`SpinV` 60) | Một cánh, xoay đều khi bay |
| Đạn Bpow | Nhiều cánh hợp thể thành ngôi sao, tâm sáng, xoay nhanh hơn (`SpinV` 90) | Ý "một cánh → nhiều cánh hợp thể". **Không** chép sao sáu cánh tâm trái tim |
| Nổ | Pháo hoa hồng → pháo hoa hồng to hơn | Pháo hoa lễ hội, Pow có lõi trắng-vàng ở 0,1–0,25 s đầu |
| Số đạn | `461/471`: Power 1 / 1,5, Radii 55 / 65, một viên | Pow một viên mạnh, hố Pow rộng hơn hố thường |
| Nhận | SUPER, không bán (thành tựu) | Bậc đặc biệt, chờ chốt |

## Món
| Mục | Dạng thường | Dạng Pow |
| --- | --- | --- |
| Tên, `item_id` | Boomerang, `weapon_boomerang` (`weapon_id`/`combat.id`: `boomerang`) | cùng món |
| Vai trò | Vật ném, công-nhanh-may đều, bỏ Thủ. Đổi chỉ số cao lấy lượt chậm | Một phát mạnh, hố rộng hơn |
| Hình dáng | Boomerang gỗ sơn hai màu, một khuỷu, mép cánh có sọc lễ hội. Gọn, ≤ 0,8H | Ba–bốn cánh ghép quanh một tâm phát sáng, hình bánh xe/ngôi sao **của Skyline** |
| Màu | Cam đào + hồng, viền xanh đen như bộ arsenal | Hồng sáng + vàng, tâm trắng |
| Cách đeo khi nghỉ | Gài chéo sau lưng hoặc móc hông, đề xuất `mount: "pack"`, `tilt` nhỏ | — |
| Động tác | Ném một tay như Lựu Đạn: rút từ lưng, vung qua vai, nhả. Không nòng, không giật | Giơ cao, các cánh bung ra ghép lại trên tay (0,2–0,3 s), rồi ném |
| Xoay khi bay | Quay quanh tâm, khoảng 2 vòng/giây; giảm chuyển động thì đứng yên, bám hướng bay | Xoay nhanh gấp đôi, quầng sáng không xoay |
| Số liệu (`combat`) và nguồn | **Đề xuất, chờ chốt ngân sách:** `attributes` 145/25/145/145 (Template 7035), `damage` 230 (P7 7035), `angles` 20–65 (gunny-online), `crater` ~24 (ngang Sấm Sét), `shots` 1, `pierce` 0 | `pow` ~1,4 (BallList 471 Power 1,5, hạ theo tỉ lệ Lựu Đạn 1,3→1,24); hố Pow ×1,2 (Radii 65/55) — **cần luật mới**, xem câu hỏi mở |

## A1 (`out/a1/`)
Làm đúng mục "A1 · Chọn dáng" của mẫu vũ khí. Yêu cầu riêng:
- 3 phương án khác silhouette: (a) chữ V cổ điển một khuỷu, (b) ba cánh chữ Y, (c) cánh cong dài
  như lưỡi liềm. Mỗi phương án vẽ đủ cặp dạng thường và dạng Pow (vì Pow đổi hình).
- Pow phải khác hình bóng hẳn đạn thường ở 20 px, không chỉ to hơn hay đổi màu
  (quy luật 1 trong `vu-khi-gunny.md`).
- Ô trang bị giữ thẳng (món gọn), không đặt chéo 45°.
- Đặt cạnh Phi Tiêu và Lựu Đạn ở cùng tỉ lệ để kiểm cỡ.
- Dáng cầm ưu tiên chiều dài bắp tay và cẳng tay của ma-nơ-canh `body_hold`. Vũ khí lớn có thể nằm trước và che mặt. Trình vùng che trong tờ duyệt và khung 640 × 360.

Prompt ảnh (A1, mỗi phương án):
```
<dán khóa phong cách>
Vũ khí ném boomerang <dáng a|b|c> cho game bắn tọa độ, đặt nằm ngang, đầu cánh hướng sang phải.
Gỗ sơn cam đào và hồng, sọc lễ hội ở mép cánh, chi tiết kim loại vàng ở khuỷu.
Đọc rõ hình dáng ở kích thước 20 px. Không có tay, không có nhân vật.
```
```
<dán khóa phong cách>
Dạng Pow của vũ khí "Boomerang": <ba|bốn> cánh boomerang ghép quanh một tâm tròn phát sáng,
thành một bánh xe ngôi sao, đặt nằm ngang. Cùng bảng màu và chi tiết với ảnh tham chiếu, hồng
sáng và vàng hơn. Đọc rõ hình dáng ở kích thước 20 px. Không có tay, không có nhân vật.
```
Trình xong, nêu khuyến nghị chọn phương án nào và vì sao, rồi **dừng**.

## A2 (`out/a2/`)
Làm đúng mục "A2 · Cơ chế" và "Quy tắc tay cầm súng ở góc ngang 2D" của mẫu vũ khí. Yêu cầu riêng:
- `boomerang-dan.png`: thường, +ST (vòng vàng không xoay như bom Lựu Đạn), +1/+2, x3 (ba viên
  phải phân biệt được, không chồng thành một), Pow. Ghi chiều xoay và tốc độ xoay.
  Hàng 640×360: đầu đạn ≥ 8 px, có viền.
- `boomerang-no-ho.png`: nổ thường là pháo hoa hồng nhỏ; nổ Pow có lõi trắng-vàng ở 0,1–0,25 s đầu
  rồi tung tia hồng-vàng. Hố thường và hố Pow đúng tỉ lệ số đề xuất.
- `boomerang-pow.png`: rút → bung cánh ghép → nhả → bay xoay → chạm → hố. Đạn thường đặt cạnh Pow
  ở khung nhả.
- Nổ do AI vẽ: dùng prompt "Nổ (A2)" của mẫu vũ khí, màu hồng, vàng, tâm trắng.
Trình xong, liệt kê điểm cần người dùng chọn, rồi **dừng**.

## B (`out/b/`)
- Sprite nền trong suốt tách từ concept đã duyệt.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`) bằng cảnh
  preview tạm, đủ tư thế đã trình, cả hai hướng.
- `GHI-CHU-INGAME.md`: mốc đo trên sprite, chỗ lệch concept, việc cần làm khi tích hợp.

## Câu hỏi mở cho người dùng (trả lời trước khi tích hợp, không chặn A1)
1. Bậc và cách nhận: mở bậc "đặc biệt" 145/145/145/25 (ngoài ngân sách WOW đã duyệt) hay hạ về
   khuôn WOW 198/143/44/33? Bán hay nhận qua thành tựu?
2. Hố Pow lớn hơn hố thường cần thêm trường mới trong `combat` (ví dụ `pow_crater`), vì
   `match_rules.gd` hiện chỉ giảm hố khi Pow ba viên. Có làm không?
3. Có vào danh sách demo (đang là Pháo, Lựu Đạn, Sấm Sét) không?

## Ràng buộc
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.
- Không chép hình, tên riêng, hiệu ứng hay âm thanh của game khác. Chỉ học cơ chế.
  Ảnh Gunny trong `captures/gunny-vu-khi-tham-khao/` không được đính làm ảnh tham chiếu cho AI.
- Không commit. Không đổi số liệu chiến đấu ngoài ngân sách đã duyệt.
