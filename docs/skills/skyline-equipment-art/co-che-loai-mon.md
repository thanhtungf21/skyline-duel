# Cơ chế từng loại món (chibi v2)

**Bắt buộc đọc trước khi viết brief, prompt hay rà bất kỳ món ngoại hình nào.** Mỗi loại món có cơ chế riêng ở avatar và trong trận. Brief giao Codex phải **chép nguyên dòng của loại món** từ bảng dưới vào mục "Cơ chế" và mục "Không làm".

Nguồn luật: [chibi-v2.md · Quyết định đã chốt](../../design/chibi-v2.md#quyết-định-đã-chốt) và [quy chuẩn chibi v2](../../design/chibi-v2-quy-chuan.md). Khi hai nơi đó đổi, sửa bảng này trong cùng đợt.

## Luật lấy từ đâu

- **Luật lấy từ tài liệu thiết kế, không lấy từ code.** Code ngoài trận đang có nhiều cầu nối tạm (`Nv1.layers`, rig Model B trong trận, `under_hat`…). Cách code đang vẽ một món **không phải** cơ chế đã chốt.
- Tài liệu chưa nói rõ thì hỏi người dùng trước khi viết brief. Không tự suy ra từ code hay từ món khác.
- Mẫu prompt theo loại món: [Áo](prompts/outfit.md), [món ở đầu](prompts/accessory.md), [khóa phong cách](prompts/style-lock.md). Set chưa có mẫu riêng; dùng [thiết kế Set](../../design/set-idol-va-cau-thu.md) và brief Set đã duyệt làm mẫu.

## Bảng cơ chế

| Loại | Avatar vẽ gì | Theo khung mẫu V3? | Theo giới người chơi? | Trong trận | Cổng A riêng phải có | Không làm |
| --- | --- | --- | --- | --- | --- | --- |
| **Áo** | Toàn bộ trang phục từ cổ xuống, giày, đạo cụ dính bộ. Dáng riêng tùy ý | Có: thân lỏng, đầu khóa. Trong hộp Áo, không lấn vùng đầu trừ món được duyệt ngoại lệ | Một thiết kế, chỉnh bề ngang cho từng thân nam, nữ | Bản riêng, đơn giản: hình bóng và màu, theo rig trận. Không đạo cụ dính Áo | Ghép trên NV0e cả hai giới, phối tóc dài nữ và nón rộng nhất, `hop-va-neo`, thu nhỏ | Không vẽ đầu, mặt. Không dời đầu |
| **Nón** | Một PNG dùng chung hai khung, lòng nón và vành tách lớp, kèm mặt nạ cắt tóc nếu vành sát đầu | Có: neo nón, hộp Nón | Không: một PNG chung | Có, theo đầu trận | Đội trên tóc nền và mọi tóc đã có, cả hai khung | Không xuống dưới mày, trừ mũ che kín bật `hides_slots` |
| **Tóc** | Tóc sau (sau Áo) và tóc trước (trên Kính), một PNG mỗi lớp dùng chung hai khung | Có: chân tóc, hộp Tóc | Không | Có, theo đầu trận | Phối với nón rộng nhất, cả hai khung | Không che cửa sổ mắt, không che đỉnh tai |
| **Kính** | Một PNG dùng chung | Có: cầu kính, đỉnh tai | Không | Có | Phối với nón rộng nhất, cả hai khung | Gọng dưới 18 px; che quá 20% tròng (kính trong) |
| **Mặt** | Biểu cảm, trang trí mặt | Có: hộp biểu cảm | Theo khung | **Không hiện** | Cả hai khung | Không vẽ bản trận, không vẽ góc nghiêng |
| **Mắt** | Tròng xám để nhuộm, mày lớp riêng | Có: tâm tròng | Theo khung | Có | Cả hai khung, bản nhuộm | Hai màu Mắt gần nhau |
| **Set** | **Một nhân vật trọn vẹn vẽ riêng**: đầu, mặt, mắt, tóc, trang phục, đạo cụ, dáng, tỉ lệ. Không tháo lẻ được | **Không.** Đầu và thân không cần giữ bố cục đứng: đầu được dời, nghiêng, xoay theo dáng (nhảy, sút…). Chỉ giữ canvas 1200 × 1800, hình trong x 20–1180 và y 20–1580, điểm chạm đất y1560, cỡ đầu bằng bộ mặc định ±10%. Vẽ một lớp trọn `set.png` | **Không.** Set nữ luôn hiện nữ, kể cả tài khoản nam | **Bộ sprite riêng thiết kế theo concept avatar**, vẫn theo rig, hitbox, điểm cầm, điểm phóng của skeleton trận | `set.png`, hai phương án dáng, so với bộ mặc định cùng giới và Set đã duyệt, tờ biên và cỡ đầu, thu nhỏ | Không ghép lên đầu, mặt NV0e của người chơi. **Không trình bản ghép lên khung giới kia** |
| **Vũ khí** | Không hiện ở avatar | — | — | Có, theo rig cầm | Theo [mẫu vũ khí](prompts/weapon.md), cổng A chia A1 dáng, A2 cơ chế | — |

Khi mặc Set: avatar chỉ vẽ Set, Vũ khí và Cánh, các ô khác bị ẩn nhưng vẫn lưu và tính chỉ số (DDTank41, [chibi-v2.md](../../design/chibi-v2.md)). Ô Cánh chưa có trong catalog.

## Kiểm brief trước khi gửi Codex

Claude tự trả lời đủ trước khi giao brief:

1. Loại món là gì? Đã chép đúng dòng của loại đó vào brief chưa?
2. Món có theo khung mẫu V3 không? Brief có bắt ghép lên NV0e trái với bảng không?
3. Món có đổi theo giới người chơi không? Brief có yêu cầu tờ ghép giới mà loại món không cần không?
4. Trong trận dùng bản riêng, dùng chung hay không hiện? Brief có ghi phần trận làm ở đợt nào không?
5. Có câu nào trong brief chỉ dựa vào cách code đang chạy không? Nếu có, đối chiếu lại với tài liệu thiết kế.

Lý do có trang này: ngày 2026-12-18, brief Set Idol lấy cầu nối `Nv1.layers` làm luật. Brief bắt Set vẽ ba lớp chồng lên đầu NV0e và ghép lên cả khung nam, nên Codex tốn một lượt vẽ tờ thừa.
