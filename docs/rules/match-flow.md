# Trạng thái trận

| Pha | Hành vi |
| --- | --- |
| `AIM` | Người đang lượt có thể di chuyển trong 1v1, chọn góc, chọn đạo cụ, giữ–thả để bắn và dùng kỹ năng nếu đủ thể lực. |
| `FLIGHT` | Mô phỏng tiến từng bước mọi viên của loạt. Từ chối lệnh đi, bắn, dùng kỹ năng và đạo cụ. |
| `FINISHED` | Chốt kết quả khi ít nhất một bên về 0 HP. Một bên còn máu thì bên đó thắng. Cả hai cùng 0 HP thì hòa. |

Trong 1v1, chênh lệch Nhanh từ cấu hình vũ khí quyết định ai mở trận. Nếu bằng nhau, seed trận bốc thăm người mở trận với cơ hội ngang nhau. Loạt đầu dùng sát thương bình thường. Bốc thăm dùng luồng ngẫu nhiên riêng để giữ chuỗi gió theo seed. Phòng tập luôn bắt đầu với P1.

Khi loạt kết thúc, trận tăng số lượt và lấy gió mới. Để tính lượt nối, đổi Nhanh mỗi bên thành `min(4, floor(Nhanh / 60))` rồi tích phần chênh lệch có lợi. Đủ 12 điểm thì tiêu điểm để nối một lượt nếu đối thủ đang hoạt động. Các lượt còn lại chuyển cho đối thủ. Người đang bị [Băng](health-and-skills.md#đạo-cụ) bị bỏ qua. Mỗi lượt bỏ vẫn tăng số lượt và đổi gió. Chơi lại trong 1v1 khởi tạo trạng thái trận và seed mới.

## Di chuyển trên địa hình cố định

Trong 1v1, giữ ←/→ hoặc nút **Trái/Phải** để bò trước khi tích lực. Nhân vật nhìn theo hướng lệnh và giữ hướng khi dừng. Mỗi lượt có 180 đơn vị quãng đường riêng, với tốc độ 60 đơn vị/giây. Đi theo cả hai hướng đều trừ quãng đường đã đi. Đổi lượt cấp lại đủ quãng đường cho người kế tiếp. Đứng trước vách hoặc mép sân không tốn quãng đường.

Giữ ↑/↓ đổi góc 30°/giây, mỗi lần bấm nút góc trên HUD đổi 1°. Giữ Space hoặc nút bắn tích lực từ 0 đến 100% trong 2,2 giây. Hằng số nằm ở `battle/arena.gd` (`AIM_DEGREES_PER_SECOND`, `CHARGE_SECONDS`) và `battle/match_rules.gd` (`MOVE_PER_STEP`).

Vùng va chạm nhân vật chặn khi gặp vách cao hoặc đối thủ. Khi toàn bộ bề ngang nhân vật rời mép bệ, chân cập nhật ngay xuống mặt đỡ cao nhất phía dưới. Di chuyển ngang không leo được lên mặt cao hơn. Hai sân hiện có sàn kín, nên nhân vật dừng ở mép sân. Nòng, vùng trúng đạn và minimap lấy vị trí mới từ luật trận. Phòng tập khóa lệnh bò và đặt lại địa hình cùng vị trí xuất phát khi đặt lại bia.
