# B Búa Minotaur · Nháp ingame (dáng A · búa chiến đầu bò)

Người dùng **đã duyệt A2** (dáng A, tư thế, đạn, nổ, hố, nhịp). Làm **B Búa Minotaur**, trình xong thì **dừng chờ duyệt**. Chưa tích hợp: không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit. Ghi vào `out/minotaur/b/`.

Đọc: `BRIEF.md` (mục Món 2, B, Ràng buộc), `out/minotaur/a2/DUYET.md` (mốc, nhịp, số đo), `out/minotaur/a2/nguon/`, `out/minotaur/a1/DUYET.md`, `docs/workflow/screen-capture.md` (màn hình ảo, không lấy focus), `docs/skills/skyline-equipment-art/prompts/weapon.md` (mục Nghiệm thu).

**Mẫu làm:** `out/lu-gach/b/` đã được duyệt. Dùng lại cấu trúc: `sprites/` (kèm `moc.json`), `preview/lu-gach.gd` (cảnh preview tạm, đổi thành `minotaur.gd`), `GHI-CHU-INGAME.md`, cách chụp và đo. Cắt sprite bằng Pillow, tên tệp không dấu, thứ tự nổ và nhịp theo mẫu.

## Chốt từ A2
- Vũ khí **đặc biệt**, vật ném, đòn tập trung. **Thường:** rút búa từ khoen da sau vai, vung qua vai, nhả một tay; búa bay **xoay ~2 vòng/giây** (sang phải thuận chiều kim đồng hồ, sang trái đảo chiều), nổ tím xám có mảnh. **Pow:** giơ cao, búa tan thành năng lượng 0,25 s, vệt chém tím 0,12 s khi nhả, **một đạn duy nhất** đầu bò lửa bay thẳng (không xoay), đuôi lửa bám tiếp tuyến; lõi trắng-vàng 0,20 s rồi tia tím-hồng khi nổ. Mảnh và tia chỉ là lớp hình.
- `combat` đã chốt: `attack` 25, `defence` 145, `agility` 145, `luck` 145, `damage` 230, `angles` 15–65, `crater` 20, `shots` 1, `pierce` 0, `pow` ~1,5, hố Pow 16 px (`pow_crater` 0,8, dùng lại trường đã có), Delay 5. Vòng sát thương 82 px lấy từ một sự kiện va chạm. **Hố hình tròn** (luật mặc định, không dùng hố hình thang của Lu Gạch).
- Nhịp A2: rút 0,14 s, vung qua vai 0,12 s, giữ lực theo người chơi, nhả ở t₀. Pow: giơ cao 0,12 s, tan thành năng lượng 0,25 s, vệt chém 0,12 s. Nổ thường ~0,46 s, nổ Pow ~0,58 s.
- Mốc: hướng phải, tính từ chân ở 960×540: khoen da (−13; −13), trục đeo nghiêng 12°, tâm nắm (18,16; −8,10), điểm nhả (38; −17), cán vừa rút nghiêng 27°. Hướng trái đổi dấu X. Tâm nắm trên búa 1565×909 là (376; 573), trên Pow 1636×852 là (507; 554). Hình vũ khí **không xoay theo góc ngắm**.
- Che mặt không sao nếu tư thế hợp lý (người dùng chốt 2026-12-11). Số đo A2 chỉ tham khảo: đeo lưng 36, vừa rút 2, cầm thường 0, cầm Pow 4 px² ở 640×360. Đo lại trên ảnh Godot và ghi số.
- **Game chưa có khung thân cầm ném** (chỉ có khung cầm súng `body_hold_gun*.png`). Cảnh preview dựng tư thế cầm ném theo cách đã làm ở `out/lu-gach/b/preview/` (rig MB-13, style kit). Nêu rõ trong ghi chú chỗ nào khác tư thế sẽ dùng khi tích hợp.

## Việc cần làm
1. **Sprite nền trong suốt**, tách từ concept A2 đã duyệt, đặt ở `out/minotaur/b/sprites/`: búa đeo lưng, búa (cầm và bay), đầu bò Pow (cầm và bay), vệt chém tím, vệt bay, nổ thường, nổ Pow, icon ô trang bị 48 px (giữ thẳng, không đặt chéo). Ghi mốc (điểm nắm, nhả, đeo, tâm xoay) trong `moc.json` cạnh sprite.
2. **Cảnh preview tạm** trong `captures/` (không đặt trong repo), dùng sprite thật, không dùng hình code:
   - nhân vật Phi công P2 với bộ trang phục đại diện, hai hướng;
   - thường: rút → vung qua vai → giữ lực → nhả → bay xoay → chạm → hố;
   - Pow: giơ cao → búa tan thành năng lượng → vệt chém → nhả → bay → chạm → hố, lõi vàng rồi tia tím-hồng;
   - +ST, +1/+2, ×3 và giảm chuyển động (búa đứng yên, bám hướng bay);
   - đeo lưng khi nghỉ và khi bò;
   - nổ Minotaur cạnh nổ Sấm Sét để kiểm hố nhỏ hơn.
3. **Chụp Godot** trên màn hình ảo: 960×540 và 640×360, đủ tư thế đã trình ở A2, **cả hai hướng**. Ảnh vào `out/minotaur/b/`.
4. **Đo lại trên ảnh Godot:** px chồng vùng đầu (đeo lưng, vừa rút, cầm thường, cầm Pow) ở 960, 640, ×4, hai hướng (tham khảo); cạnh ngắn hộp bao đầu đạn ≥ 8 px ở 640×360 (A2: 10 px thường, 8 px Pow); hố 20 px, hố Pow 16 px và vòng sát thương 82 px đúng tỉ lệ. Ghi bảng trong `GHI-CHU-INGAME.md`.
5. **Tờ duyệt `DUYET.md`** theo mẫu `out/lu-gach/b/` kèm một tờ ghép ảnh chính để duyệt nhanh.
6. **`GHI-CHU-INGAME.md`:** mốc đo trên sprite, chỗ lệch so với concept A2 và lý do, danh sách tệp cần đổi khi tích hợp (`art/equipment/arsenal/`, `equipment/catalog.json` thêm `weapon_minotaur`, `equipment/battle_weapon_art.gd` nhánh `"minotaur"`, luật hiệu ứng nổ), việc cần làm khi tích hợp, câu hỏi còn mở. Còn mở từ A2: có vào danh sách demo không; chọn rương quay và tỉ lệ rơi để lúc tích hợp (không tự đặt). **Nếu cần luật riêng ngoài `pow_crater` thì nêu ra, không tự đặt.**

## Ràng buộc
- Nhãn, thước, số, vòng bán kính vẽ đè bằng Pillow, không để AI vẽ chữ.
- Ảnh chụp từ Godot, không ghép tĩnh. Chụp trên màn hình ảo, không mở game trên desktop.
- Ảnh Gunny không được đính làm ảnh tham chiếu cho AI. Không chép hình, tên riêng, hiệu ứng của game khác.
- Ghi lệnh chụp và prompt ảnh (nếu vẽ thêm) vào `out/PROMPTS.md` mục B Búa Minotaur.
- Trình xong: liệt kê điểm cần người dùng chọn hoặc duyệt, rồi **dừng**. Chưa sửa mã game.
