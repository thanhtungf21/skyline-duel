# A2 Búa Minotaur · Cơ chế (dáng A · búa chiến đầu bò)

Người dùng đã chọn **dáng A (búa chiến đầu bò)** ở A1. Làm **A2 Búa Minotaur**, trình xong thì **dừng**. Không làm B. Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit. Ghi vào `out/minotaur/a2/`.

Đọc: `BRIEF.md` (mục Món 2, A2, Ràng buộc), `out/minotaur/a1/DUYET.md` và `minotaur-dang.png` (dáng A), `out/lu-gach/a2/` (mẫu trình A2, cách dựng tờ), `docs/skills/skyline-equipment-art/prompts/weapon.md` (mục A2), `docs/design/vu-khi-gunny.md` mục "Tư thế cầm và che mặt".

## Chốt cần nhớ
- Vũ khí **đặc biệt** (quay rương như Boomerang, không bán), **vật ném**, **đòn tập trung**: sát thương cao, hố nhỏ, lượt chậm.
- **Thường:** rút búa từ khoen da sau vai, vung qua vai, nhả một tay. Búa bay **xoay quanh tâm ~2 vòng/giây**; giảm chuyển động thì đứng yên, bám hướng bay. Nổ tím xám có mảnh.
- **Pow:** búa **tan thành năng lượng đầu bò** trên tay (0,2–0,3 s), **vệt chém tím** khi nhả, rồi ném. Đạn Pow là **một vật duy nhất**, bay thẳng theo hướng (không xoay), đuôi lửa, đầu bò hướng tiến.
- Số liệu `combat` đã chốt 2026-12-11: `attack` 25, `defence` 145, `agility` 145, `luck` 145 (nguồn: Template 7037, hàng 19, mẫu SUPER), `damage` 230 (P7), `angles` 15–65, `crater` nhỏ (~20, nhỏ hơn Sấm Sét), `shots` 1, `pierce` 0, `pow` ~1,5, hố Pow nhỏ hơn hố thường: `pow_crater` ≈ 0,8 (Radii 55 → 45), dùng lại trường `pow_crater` đã có. Delay 5. **Không đặt trường luật mới.** Nếu thấy cần, nêu ra, không tự đặt.
- Hình dáng A đã duyệt: đầu búa chữ nhật, hai sừng ngà trên khối sắt xám, mõm vuông, mắt tím sẫm, cán ngắn quấn da; 0,76 H. Pow 0,80 H, mõm vuông và sừng cong giữ như búa, thân lửa thuôn dài về phía sau. Giữ đúng hình A1, không đổi.
- Đeo: `mount: "pack"`, đầu búa hướng lên, trục nghiêng 12°, khoen da tại mốc (−13; −13) tính từ chân (960×540, hướng phải). Tâm nắm (18,16; −8,10), điểm nhả (38; −17). Dùng đúng các mốc ở A1.
- **Che mặt không sao** (người dùng chốt 2026-12-11) miễn tư thế cầm hợp lý: tay đúng chiều dài ma-nơ-canh P2. Vẫn đo và ghi số px che đầu, chỉ để tham khảo.
- Hình vũ khí **không xoay theo góc ngắm**. Góc ngắm hiện bằng thước cạnh nhân vật.
- Đạn thường là **sprite thật** (búa), Pow là sprite thật (đầu bò lửa); không vẽ bằng code.

## Bốn tờ
1. **`minotaur-vu-khi.png`**: dáng A đứng riêng; **vừa rút** (cán ra khỏi khoen, nghiêng 27° xuống trước ngực), **cầm thường**, **cầm Pow** trên khung thân cầm ném P2; và **đeo lưng**. Đánh dấu điểm nắm, điểm nhả, điểm đeo. Ghi số px che đầu ở 960, 640, ×4, hai hướng (tham khảo). Khung 640×360 và 960×540.
2. **`minotaur-dan.png`**: đạn thường (búa), +ST (vòng vàng không xoay), +1/+2, ×3 (ba búa phân biệt, không chồng), và **Pow (đầu bò lửa)**. Mỗi biến thể có vệt bay và chiều xoay, ghi tốc độ xoay (~2 vòng/giây). Hàng 640×360: đầu đạn ≥ 8 px có viền. Hàng giảm chuyển động (đứng yên, bám hướng bay). Vệt chém tím của Pow vẽ riêng một hàng.
3. **`minotaur-no-ho.png`**: nổ thường tím xám có mảnh; hố nhỏ (~20 px). Nổ Pow: lõi trắng-vàng ở 0,1–0,25 s đầu rồi tia tím-hồng, hố Pow nhỏ hơn hố thường (~16 px: 20 × 0,8), **không thêm vòng sát thương**. Chớp → mảnh → bụi/tia → hố, trên nền sân thật. Vòng bán kính hố và vòng sát thương đúng tỉ lệ, có người đứng cạnh để thấy luật rơi. Đặt cạnh nổ Sấm Sét để kiểm hố nhỏ hơn. Nổ do AI vẽ dùng prompt "Nổ (A2)" của mẫu vũ khí, màu tím xám (thường) và tím-hồng lõi vàng (Pow).
4. **`minotaur-pow.png`**: từng khung rút → vung qua vai → nhả (thường); rút → giơ cao → búa tan thành năng lượng (0,2–0,3 s) → vệt chém tím khi nhả → bay → chạm → hố (Pow). Đạn thường đặt cạnh Pow ở khung nhả. Ghi nhịp (giây).

## Phần chữ
Kiểu động tác và nhịp (giây); bảng `combat` trước và sau kèm nguồn (không có bản cũ vì món mới: ghi giá trị đề xuất và so với Sấm Sét, Lựu Đạn, Boomerang); Pow (một đạn, hệ số ~1,5, hố ×0,8); câu hỏi còn mở cho người dùng (còn mở: có vào danh sách demo không; chọn rương và tỉ lệ rơi để lúc tích hợp, không tự đặt).

## Ràng buộc
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng Pillow, không để AI vẽ chữ số.
- Ghi prompt ảnh vào `out/PROMPTS.md` (mục A2 Búa Minotaur).
- Ảnh Gunny (`captures/gunny-vu-khi-tham-khao/19-bua-minotaure/`) chỉ để đối chiếu nhịp và cách Pow đổi vật. Không chép hình (đầu quỷ, rìu xám, cầu lửa), không đính cho AI.
- Trình xong: liệt kê điểm cần người dùng chọn, rồi **dừng**.
