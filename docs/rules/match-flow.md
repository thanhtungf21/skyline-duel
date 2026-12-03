# Trạng thái trận

| Pha | Hành vi |
| --- | --- |
| `AIM` | Người đang lượt có thể di chuyển trong 1v1, chọn góc, chọn đạo cụ, giữ–thả để bắn và dùng kỹ năng nếu đủ thể lực. |
| `FLIGHT` | Mô phỏng tiến từng bước mọi viên của loạt. Từ chối lệnh đi, bắn, dùng kỹ năng và đạo cụ. |
| `FINISHED` | Chốt kết quả khi ít nhất một bên về 0 HP. Một bên còn máu thì bên đó thắng. Cả hai cùng 0 HP thì hòa. |

Trong 1v1, chênh lệch Nhanh từ cấu hình vũ khí quyết định ai mở trận. Nếu bằng nhau, seed trận bốc thăm người mở trận với cơ hội ngang nhau. Loạt đầu dùng sát thương bình thường. Bốc thăm dùng luồng ngẫu nhiên riêng để giữ chuỗi gió theo seed. Phòng tập luôn bắt đầu với P1.

Thứ tự lượt sau lượt mở dùng **Delay** ([SD-12 GM-1](../plan/sd-12-gunny-mechanics.md#gm-1--thứ-tự-lượt-theo-delay-thay-sd-08-g2g3)). Khi loạt kết thúc, người vừa bắn cộng `roundi(gốc(Nhanh) + Công / 10 + 6 × thể lực đã tiêu)` với `gốc(Nhanh) = 1600 − 1200 × Nhanh / (Nhanh + 1200)`. Thể lực đã tiêu là kỹ năng và đạo cụ còn chọn lúc nhả. Lượt kế thuộc người có Delay thấp hơn. Hòa thì người vừa được chọn nhường lượt. Sau mỗi lần chọn, trừ Delay thấp nhất khỏi cả hai. Hai người bắt đầu với Delay 0, nên khi bắn thường và bằng Nhanh thì hai bên vẫn xen kẽ. Dùng đạo cụ có thể cho đối thủ đi liền hai lượt.

Mỗi lần chọn người tăng số lượt và lấy gió mới. Người đang bị [Băng](health-and-skills.md#đạo-cụ) bị bỏ qua: lượt bỏ vẫn tăng số lượt, đổi gió và đặt Delay của họ thành `max(delay + gốc(Nhanh), delay đối thủ)`, nên đối thủ luôn được ngắm giữa hai lần bỏ. Chơi lại trong 1v1 khởi tạo trạng thái trận, Delay và seed mới.

## Bỏ lượt và hết giờ

Trong pha ngắm, nút **Bỏ lượt** hoặc phím **P** chuyển lượt ngay, không cần xác nhận. Đạo cụ đang chọn (kể cả +30%, +50%) được hoàn thể lực. Khiên đã bật vẫn giữ và chi phí của nó vẫn tính vào Delay. Người bỏ lượt nhận 20 Nộ. Hết 20 giây ngắm xử lý giống bỏ lượt nhưng không có Nộ. Delay cộng `gốc(Nhanh) + Công / 10 + 6 × kỹ năng đã trả`. Phòng tập không có bỏ lượt.

HUD hiện dải **Tiếp** dưới ô lượt với hai người sẽ ngắm kế tiếp, giả định sau phát hiện tại hai bên bắn thường. Khi đạo cụ đang chọn làm đối thủ được thêm lượt, dải viền hổ phách và ghi `+N lượt cho Px`. Rê chuột vào dải để xem Delay hai bên và phần sẽ cộng của phát này.

## Di chuyển trên địa hình cố định

Trong 1v1, giữ ←/→ hoặc nút **Trái/Phải** để bò trước khi tích lực. Nhân vật nhìn theo hướng lệnh và giữ hướng khi dừng. Mỗi đơn vị đi tốn 1 thể lực từ cùng ngân sách với đạo cụ và kỹ năng ([GM-7](../plan/sd-12-gunny-mechanics.md#gm-7--di-chuyển-tốn-thể-lực)), tốc độ 60 đơn vị/giây. Không dùng đồ thì đi được 240 đơn vị, chọn +1 (110) thì còn 130. Đi theo cả hai hướng đều tốn thể lực, hết thể lực thì dừng. Thể lực dùng để đi không cộng Delay, và không được hoàn khi bỏ chọn đạo cụ, bỏ lượt hay hết giờ. Chọn đạo cụ sau khi đi chỉ được khi còn đủ thể lực. Đứng trước vách hoặc mép sân không tốn thể lực. HUD ghi **Đi còn N** đơn vị, và khi vừa đi tới mức không còn đủ cho một món, dòng phản hồi báo "Hết thể lực cho …". Tooltip ô đạo cụ bị mờ ghi thiếu bao nhiêu thể lực.

Giữ ↑/↓ đổi góc 30°/giây, mỗi lần bấm nút góc trên HUD đổi 1°. Giữ Space, hoặc giữ chuột/chạm trên thanh lực, để tích lực từ 0 đến 100% trong 2,2 giây. HUD không còn nút bắn riêng. Bấm thước số phía trên thanh để đặt vạch lực, chuột phải lên thước để xóa vạch. Hằng số nằm ở `battle/arena.gd` (`AIM_DEGREES_PER_SECOND`, `CHARGE_SECONDS`) và `battle/match_rules.gd` (`MOVE_PER_STEP`).

Hộp di chuyển chặn khi gặp vách cao hoặc đối thủ. Khi toàn bộ bề ngang nhân vật rời mép bệ, chân cập nhật ngay xuống mặt đỡ cao nhất phía dưới. Di chuyển ngang leo được mặt cao hơn chân tối đa 6 px mỗi bước (`MAX_CLIMB`), nên đi được lên dốc vòm Cầu Vồng. Bậc cao hơn vẫn chặn. Cả ba sân có sàn kín, nên nhân vật dừng ở mép sân. Phòng tập khóa lệnh bò và đặt lại địa hình cùng vị trí xuất phát khi đặt lại bia.

Trên dốc đều, luật đặt dáng bò và hộp trúng đạn 28 × 42 theo cùng mặt đỡ. Đạn, độ giảm sát thương theo khoảng cách và Băng dùng hộp trúng đạn đó. Ở chỗ mặt đỡ gián đoạn như mép hố, hộp nằm ngang và dùng vị trí chân từ luật đi. Góc bắn đo theo phương ngang của sân. Nòng và minimap lấy vị trí từ luật trận.
