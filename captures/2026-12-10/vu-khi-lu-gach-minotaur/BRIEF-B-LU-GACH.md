# B Lu Gạch · Nháp ingame (dáng A · lu tròn)

Người dùng **đã duyệt A2** (dáng A, tư thế, đạn, nổ, hố). Làm **B Lu Gạch**, trình xong thì **dừng chờ duyệt**. Chưa tích hợp: không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit. Không làm Minotaur. Ghi vào `out/lu-gach/b/`.

Đọc: `BRIEF.md` (mục B, Ràng buộc), `out/lu-gach/a2/DUYET.md` (mốc, nhịp, số đo), `out/lu-gach/a2/nguon/`, `docs/workflow/screen-capture.md` (màn hình ảo, không lấy focus), `docs/skills/skyline-equipment-art/prompts/weapon.md` (mục Nghiệm thu).

## Chốt từ A2
- **Thường:** rút một viên gạch từ lu đeo lưng, ném một tay (khung thân cầm ném P2). **Pow:** gỡ cả lu, ôm trước ngực bằng hai tay, ném **một đạn duy nhất**. Gạch và mảnh gốm văng chỉ là hiệu ứng.
- `combat` không đổi (198/143/33/44, góc 20–75, ST 220, hố 32, `pow` 1,38, `shots` 1). Vòng sát thương 82 px lấy từ một sự kiện va chạm.
- **Che mặt không sao** miễn tư thế hợp lý (người dùng chốt 2026-12-11). Lu Pow che 29 px² ở 640×360 là chấp nhận được. Vẫn đo lại trên ảnh Godot và ghi số.
- Mốc trên sprite, nhịp (rút gạch ~0,16 s, gỡ lu ~0,12 s, rung ~0,25 s, bay: gạch 2 vòng/s, lu 1 vòng/s), điểm nắm, điểm nhả lấy từ `DUYET.md` A2. Hình vũ khí không xoay theo góc ngắm.

## Việc cần làm
1. **Sprite nền trong suốt**, tách từ concept A2 đã duyệt, đặt ở `out/lu-gach/b/sprites/`: lu đeo lưng, viên gạch (cầm và bay), lu Pow (cầm và bay), vệt bay, nổ thường, nổ Pow (gạch và mảnh văng), icon ô trang bị 48 px. Ghi mốc (điểm nắm, nhả, đeo, tâm xoay) trong một tệp JSON cạnh sprite.
2. **Cảnh preview tạm** trong `captures/` (không đặt trong repo), dùng sprite thật, không dùng hình chữ nhật code:
   - nhân vật Phi công P2 với bộ trang phục đại diện, hai hướng;
   - thường: rút gạch → giữ lực → nhả → bay → chạm → hố;
   - Pow: gỡ lu → rung → ôm → nhả → bay → chạm → hố, lu vỡ, gạch văng;
   - +ST, +1/+2, ×3 và giảm chuyển động;
   - đeo lưng khi nghỉ và khi bò.
3. **Chụp Godot** trên màn hình ảo: 960×540 và 640×360, đủ tư thế đã trình ở A2, **cả hai hướng**. Ảnh vào `out/lu-gach/b/`.
4. **Đo lại trên ảnh Godot:** px chồng vùng đầu (đeo lưng, cầm gạch, ôm lu) ở 960, 640, ×4, hai hướng (tham khảo, không phải điều kiện duyệt); cạnh dài đầu đạn ≥ 8 px ở 640×360; hố 32 px và vòng sát thương 82 px đúng tỉ lệ. Ghi CSV hoặc bảng trong `GHI-CHU-INGAME.md`.
5. **`GHI-CHU-INGAME.md`:** mốc đo trên sprite, chỗ lệch so với concept A2 và lý do, danh sách tệp cần đổi khi tích hợp (`art/equipment/arsenal/`, `equipment/catalog.json` `weapon_brick`, `equipment/battle_weapon_art.gd` nhánh `"brick"`, luật hiệu ứng nổ), việc cần làm khi tích hợp, và câu hỏi còn mở. **Nếu cần `pow_crater` hay luật riêng thì nêu ra, không tự đặt.**

## Ràng buộc
- Nhãn, thước, số, vòng bán kính vẽ đè bằng Pillow, không để AI vẽ chữ.
- Ảnh chụp từ Godot, không ghép tĩnh. Chụp trên màn hình ảo, không mở game trên desktop.
- Ảnh Gunny không được đính làm ảnh tham chiếu cho AI.
- Ghi lệnh chụp và prompt ảnh (nếu vẽ thêm) vào `out/PROMPTS.md` mục B Lu Gạch.
- Trình xong: liệt kê điểm cần người dùng chọn hoặc duyệt, rồi **dừng**. Chưa sửa mã game.
