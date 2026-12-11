# Brief Codex: Lu Gạch (rework) và Búa Minotaur (mới) · SD-11 vũ khí

Giao cho Codex. Hai vũ khí **vật ném** dùng chung quy trình hai cổng. Làm **Lu Gạch trước, Búa Minotaur sau**, mỗi món dừng ở từng điểm dừng.

Chưa tích hợp: không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit. Mọi kết quả ghi vào `captures/2026-12-10/vu-khi-lu-gach-minotaur/out/<item>/` (`lu-gach`, `minotaur`), mỗi món có `a1/`, `a2/`, `b/`.

## Điểm dừng (mỗi món)
1. **A1 · Chọn dáng** → trình rồi dừng.
2. **A2 · Cơ chế** → chỉ làm khi A1 đã chọn dáng; trình rồi dừng.
3. **B · Nháp ingame** → chỉ làm khi A2 đã duyệt; trình rồi dừng.

## Đọc trước
- `docs/skills/skyline-equipment-art/prompts/weapon.md` (nội dung từng tờ, prompt ảnh), `weapon-brief.md`, `style-lock.md`
- `docs/design/body-size-chuan.md`
- `docs/design/vu-khi-gunny.md`: hàng 3 (Lu gạch) và hàng 19 (Búa Minotaure) của ba bảng số, mục "Phân tích hình", ba quy luật Bpow, mục "Gợi ý mở rộng và rework" (Minotaure: đòn tập trung)
- **Dáng cầm cố định P2 (MB-18)**: `captures/2026-12-10/mb18-tay-ngan/BRIEF-P2.md`, `out/a-p2/DUYET.md`, `DIEM-PHONG-P2.md`, `than-cam-nem-x4.png`. Vật ném dùng khung thân cầm **ném** (tay vẽ liền), hình vũ khí **không xoay theo góc ngắm**; góc ngắm hiện bằng thước cạnh nhân vật. Mỗi món phải vẽ đủ dáng cầm cố định, điểm nắm, điểm nhả.
- **Mẫu vật ném**: `weapon_dart` (`art/equipment/arsenal/dart.png`), `weapon_grenade` (`grenade.png`); mẫu quy trình vũ khí vật ném đang chạy: `captures/2026-12-10/vu-khi-boomerang/BRIEF.md` và `out/a1/` (đã có A1, xem cách trình)
- Ảnh Gunny chỉ để đối chiếu nhịp và ý tưởng, **không chép, không đính cho AI**: `captures/gunny-vu-khi-tham-khao/03-lu-gach/`, `19-bua-minotaure/` (`dan.png`, `no.png`, `cam-tay.png`, các GIF, `chem-ra-don-bpow.png`)

---

## Món 1 · Lu Gạch (rework, món đang có)

Hiện tại: `weapon_brick`, sprite `art/equipment/arsenal/brick.png` là **cái lu đất nung cam, dây thừng xanh, một viên gạch thò ra miệng lu**. Trong trận, đạn là hình chữ nhật đỏ vẽ bằng code (`equipment/battle_weapon_art.gd`, nhánh `"brick"`), lu mở là vòng ellipse vẽ bằng code, và Pow **không đổi hình** (chỉ nhân sát thương). Cách đeo: `mount: "pack"`, `tilt` 0,1, `carry_size` 19.

| Mục | Dạng thường | Dạng Pow |
| --- | --- | --- |
| Tên, `item_id` | Lu Gạch, `weapon_brick` (`weapon_id`/`combat.id`: `brick`) | cùng món |
| Vai trò | Vật ném, công thủ đều, góc rộng, Delay 1 | Một phát mạnh hơn |
| Hình dáng | **Đạn thường là một viên gạch nung nóng cầm tay** (chữ nhật dày, đỏ cam, nứt sáng), không phải cái lu. Lu/xô chỉ là bao đựng đeo lưng. Vẽ lại cho nét dày ngang bộ B; gạch cỡ ≤ 0,3H, bao đựng ≤ 0,8H, gọn | **Đổi vật** (quy luật 1): **cả xô gạch đầy** (bao đựng đầy gạch nung nóng, gạch thò ra miệng) bay **như một đạn duy nhất**, khác hình bóng hẳn viên gạch ở 20 px. Khi chạm vỡ, gạch văng ra chỉ là **hiệu ứng nổ**, không tính sát thương riêng |
| Màu | Cam đất nung, đỏ gạch, dây xanh như hiện tại | Đỏ cam nóng, lõi vàng, viền tối |
| Cách đeo khi nghỉ | Giữ: lu ôm sát lưng dưới, dây qua hông | — |
| Động tác | Thò tay vào bao đựng sau lưng, rút **một viên gạch**, ném một tay (khung thân cầm ném P2). Tay cầm là viên gạch, bao đựng vẫn đeo lưng | Gỡ cả xô khỏi lưng, xô rung và gạch nóng lên (0,2–0,3 s), ôm xô ném. Xô lớn hơn gạch nhiều: trình vùng che mặt |
| Số liệu (`combat`), **không đổi** | `attributes` 198/143/33/44, `angles` 20–75, `damage` 220, `crater` 28 + `crater_depth` 24 (**hố hình thang, chốt 2026-12-11**: miệng 56, đáy 42, sâu 24; trước là tròn bán kính 32), `pow` 1,38, `shots` 1 | `pow` 1,38 (giữ). **Một đạn duy nhất (người dùng chốt 2026-12-11)**: không thêm đạn con, không `pow_shot_scale`, không đổi `match_rules.gd` |

**Giữ:** tên, id, chỉ số, vai trò, nhận diện lu đất nung + dây thừng xanh + viên gạch (là bao đựng đeo lưng). **Đổi:** nét vẽ theo bộ B; đạn thường thành **viên gạch cầm tay** và đạn Pow thành **cả xô gạch**, đều là sprite thật (hiện là hình chữ nhật code); nổ có bụi đất nung, Pow có gạch văng (chỉ hiệu ứng).

**Đối chiếu Gunny (chỉ để học cách đổi vật và nhịp xoay):** Gunny dùng đạn thường là **một viên gạch nung đỏ cam** và đạn Bpow là **một bó gạch buộc dây thừng**, cả hai xoay 16 frame. Xem `captures/gunny-vu-khi-tham-khao/03-lu-gach/cam-tay.png` (cầm tay thường và Bpow), `dan.png` (đạn), `dan-thuong.gif`, `dan-bpow.gif`, `no.png`. **Không chép hình, không đính cho AI.** Hình Skyline phải khác: xô/lu/giỏ của mình, không bó dây thừng; gạch có chi tiết riêng.

## Món 2 · Búa Minotaur (mới)

Chủ đề **quỷ ngưu** (đầu bò, sừng). Là vũ khí đặc biệt: **đòn tập trung**, sát thương cao, hố nhỏ. Hình **của Skyline**, không chép đầu quỷ, rìu xám hay cầu lửa của Gunny; chỉ học ý "vũ khí → năng lượng khi Pow" và "chém tím lúc ra đòn".

| Mục | Dạng thường | Dạng Pow |
| --- | --- | --- |
| Tên, `item_id` | Búa Minotaur, `weapon_minotaur` (`weapon_id`/`combat.id`: `minotaur`) | cùng món |
| Vai trò | Vật ném, đòn tập trung: sát thương cao, hố nhỏ. Đổi chỉ số cao lấy lượt chậm (Delay 5) | Một phát rất mạnh, hố **nhỏ hơn** hố thường |
| Hình dáng | Búa chiến cán ngắn, đầu búa **là đầu bò đực** (hai sừng cong là hai mũi nhọn), cán quấn da. Gọn, ≤ 0,8H, đọc rõ ở 20 px | **Biến thành năng lượng**: búa hóa cầu lửa/linh hồn có hình bóng đầu bò với hai sừng, bay theo hướng, khác hẳn búa thường |
| Màu | Xám sắt, viền xanh đen; sừng ngà, dây da nâu; điểm nhấn **tím sẫm** ở mắt | Tím đậm và hồng đỏ, lõi trắng-vàng ở đầu, đuôi lửa |
| Cách đeo khi nghỉ | Treo chéo sau lưng hoặc móc hông bằng dây; đề xuất `mount: "pack"`, `tilt` nhỏ | — |
| Động tác | Rút từ lưng, vung qua vai, nhả một tay (khung thân cầm ném P2). Không nòng, không giật | Giơ cao, búa tan thành năng lượng tím trên tay (0,2–0,3 s), **vệt chém tím** khi nhả, rồi ném |
| Xoay khi bay | Quay quanh tâm khoảng 2 vòng/giây; giảm chuyển động thì đứng yên, bám hướng bay | Bay thẳng theo hướng (không xoay), đuôi lửa |
| Số liệu (`combat`) và nguồn | **Đã chốt 2026-12-11 (người dùng):** `attributes` Công 25, Thủ 145, Nhanh 145, May 145 (Template 7037, hàng 19, mẫu SUPER), `damage` 230 (P7), `angles` 15–65, `crater` nhỏ (~20, nhỏ hơn Sấm Sét), `shots` 1, `pierce` 0 | `pow` ~1,5 (BallList 671: Power 1,6; hạ theo tỉ lệ Lựu Đạn 1,3 → 1,24), hố Pow ×0,8 (Radii 55 → 45) — cần luật hố Pow riêng (xem câu hỏi mở) |

## A1 (`out/<món>/a1/`)
Làm đúng mục "A1 · Chọn dáng" của mẫu vũ khí. Yêu cầu riêng:
- 3 phương án khác **silhouette** (không chỉ khác màu), mỗi phương án vẽ đủ cặp thường và Pow.
  - Lu Gạch: **ba kiểu bao đựng**, cũng là vật Pow ném cả xô: (a) xô gỗ đai sắt, (b) lu đất nung cao thân thon có quai, (c) giỏ mây gạch quai xách. Mỗi kiểu vẽ đủ: bao đựng đeo lưng, **viên gạch cầm tay** (đạn thường, dùng chung cả ba) và **cả xô đầy gạch** (Pow). Đạn Pow là một vật duy nhất, khác hình bóng hẳn viên gạch.
  - Búa Minotaur: (a) búa đầu bò hai sừng, (b) rìu hai lưỡi sừng, (c) chùy gai đầu bò. Pow là năng lượng hình đầu bò ở cả ba.
- Pow phải khác hình bóng hẳn ở 20 px, nhìn được ở 640×360.
- Ô trang bị giữ thẳng (món gọn, không đặt chéo 45°).
- Đặt cạnh Phi Tiêu và Lựu Đạn ở cùng tỉ lệ để kiểm cỡ.
- Dáng cầm trên khung thân cầm ném P2: giữ chiều dài bắp tay và cẳng tay theo ma-nơ-canh, hình vũ khí cố định (không xoay theo góc ngắm). Vật lớn có thể nằm trước và che mặt; trình vùng che trong tờ duyệt và khung 640×360.

Prompt ảnh (mỗi phương án), **ghi vào `out/PROMPTS.md`**:
```
<dán khóa phong cách>
Vũ khí ném <Lu Gạch kiểu a|b|c> cho game bắn tọa độ: bao đựng gạch <xô gỗ đai sắt | lu đất nung quai | giỏ mây>
đặt thẳng đứng, và bên cạnh một viên gạch nung nóng đỏ cam (đạn thường). Dây thừng xanh, viền xanh đen như bộ arsenal.
Đọc rõ hình ở 20 px. Không có tay, không có nhân vật.
```
```
<dán khóa phong cách>
Dạng Pow của "Lu Gạch": cả <xô|lu|giỏ> đầy gạch nung nóng, gạch thò ra miệng, một vật duy nhất đang bay,
cùng bảng màu và chi tiết với ảnh tham chiếu, nóng và dữ hơn, lõi vàng, viền tối.
Đọc rõ hình dáng ở 20 px, khác hẳn viên gạch đơn. Không có tay, không có nhân vật.
```
```
<dán khóa phong cách>
Vũ khí ném "Búa Minotaur" <dáng a|b|c> cho game bắn tọa độ, đặt nằm ngang, đầu búa hướng sang phải.
Đầu búa là đầu bò đực, hai sừng ngà cong là mũi nhọn, kim loại xám sắt, cán ngắn quấn da nâu, mắt tím sẫm.
Đọc rõ hình dáng ở 20 px. Không có tay, không có nhân vật.
```
```
<dán khóa phong cách>
Dạng Pow của "Búa Minotaur": cầu năng lượng tím đậm và hồng đỏ có hình bóng đầu bò hai sừng, lõi trắng-vàng,
đuôi lửa, đặt nằm ngang, hướng sang phải. Cùng chi tiết nhận diện với búa thường (hai sừng cong), to và dữ hơn.
Đọc rõ hình dáng ở 20 px. Không có tay, không có nhân vật.
```
Trình xong, nêu khuyến nghị chọn phương án nào và vì sao, rồi **dừng**.

## A2 (`out/<món>/a2/`)
Làm đúng mục "A2 · Cơ chế" và quy tắc tay cầm của mẫu vũ khí, theo P2. Yêu cầu riêng:
- `<id>-vu-khi.png`: dáng đã chọn, đứng riêng, **khi cầm (khung thân cầm ném P2)** và khi đeo lưng; đánh dấu điểm nắm, điểm nhả, điểm đeo; ghi số vùng che mặt ở 640×360 (chỉ tham khảo, che mặt không sao nếu tư thế cầm hợp lý, người dùng chốt 2026-12-11).
- `<id>-dan.png`: thường, +ST (vòng vàng không xoay), +1/+2, ×3 (ba viên phân biệt, không chồng), Pow. Ghi chiều và tốc độ xoay. Hàng 640×360: đầu đạn ≥ 8 px có viền. Lu Gạch: đạn gạch là **sprite thật**, thay hình chữ nhật code.
- `<id>-no-ho.png`: Lu Gạch: nổ bụi đất nung, hố vừa; Pow nóng hơn, xô vỡ và gạch văng ra (chỉ hiệu ứng, không thêm vòng sát thương). Minotaur: nổ thường tím xám có mảnh; nổ Pow lõi trắng-vàng ở 0,1–0,25 s đầu rồi tia tím-hồng, hố nhỏ. Vòng bán kính hố và sát thương đúng tỉ lệ số đề xuất, có người đứng cạnh.
- `<id>-pow.png`: rút → (đổi vật) → giữ lực → nhả → bay → chạm → hố; đạn thường đặt cạnh Pow ở khung nhả. Minotaur thêm vệt chém tím khi nhả.
- Nổ do AI vẽ: dùng prompt "Nổ (A2)" của mẫu vũ khí, màu theo món.
Trình xong, liệt kê điểm cần người dùng chọn, rồi **dừng**.

## B (`out/<món>/b/`)
- Sprite nền trong suốt tách từ concept đã duyệt (vũ khí, đạn, đạn Pow, nổ).
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`) bằng cảnh preview tạm, đủ tư thế đã trình, cả hai hướng.
- `GHI-CHU-INGAME.md`: mốc đo trên sprite, chỗ lệch concept, việc cần làm khi tích hợp.

## Câu hỏi mở cho người dùng (trả lời trước khi tích hợp, không chặn A1)
1. **Câu 1 chốt 2026-12-11 (người dùng):** Búa Minotaur là vũ khí **đặc biệt**, bậc 25/145/145/145 (ngoài ngân sách WOW), **nhận qua quay rương như Boomerang**, không bán. Chọn rương nào và tỉ lệ rơi ghi vào bảng của rương đó khi tích hợp, không tự đặt. Còn mở: có vào danh sách demo (Pháo, Lựu Đạn, Sấm Sét) không.
2. **Câu 2 chốt 2026-12-11 (người dùng):** Pow của Minotaur có **hố nhỏ hơn hố thường** (Radii 55 → 45, `pow_crater` ≈ 0,8). Dùng lại trường `pow_crater` đã có (`battle/match_rules.gd`, Lựu Đạn đặt 1,2); không cần trường mới.
3. **Câu 3 chốt 2026-12-11 (người dùng):** Lu Gạch Pow ném **cả xô gạch như một đạn duy nhất**, chỉ đổi hình, **không đổi số liệu**, không đụng `combat`.

## Ràng buộc
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.
- Không chép hình, tên riêng, hiệu ứng hay âm thanh của game khác. Chỉ học cơ chế. Ảnh Gunny không được đính làm ảnh tham chiếu cho AI.
- Không commit. Không đổi số liệu chiến đấu ngoài ngân sách đã duyệt.
