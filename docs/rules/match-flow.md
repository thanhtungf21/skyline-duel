# Trạng thái trận

| Pha | Hành vi |
| --- | --- |
| `AIM` | Người đang lượt có thể di chuyển trong 1v1, chọn góc, chọn đạo cụ, giữ–thả để bắn và dùng kỹ năng nếu đủ thể lực. |
| `FLIGHT` | Mô phỏng tiến từng bước mọi viên của loạt. Từ chối lệnh đi, bắn, dùng kỹ năng và đạo cụ. |
| `FINISHED` | Chốt kết quả khi ít nhất một bên về 0 HP. Một bên còn máu thì bên đó thắng. Cả hai cùng 0 HP thì hòa. |

Hai người trong trận 1v1 hiện có cùng Nhanh nhẹn, nên seed trận bốc thăm người mở trận với cơ hội ngang nhau. Nếu lớp luật nhận hai giá trị Nhanh nhẹn khác nhau, người có chỉ số cao hơn đi trước. Loạt đầu dùng sát thương bình thường. Bốc thăm dùng luồng ngẫu nhiên riêng để giữ chuỗi gió theo seed. Phòng tập luôn bắt đầu với P1.

Khi mọi viên của loạt đã va chạm hoặc ra khỏi sân, trận còn tiếp diễn sẽ chuyển lượt sang người còn lại, tăng số lượt và lấy gió mới. Người đang bị [Băng](health-and-skills.md#đạo-cụ) bị bỏ qua. Mỗi lượt bỏ vẫn tăng số lượt và đổi gió. Chơi lại trong 1v1 khởi tạo trạng thái trận và seed mới.

## Di chuyển trên địa hình cố định

Trong 1v1, giữ ←/→ hoặc nút **Trái/Phải** để di chuyển trước khi tích lực. Mỗi lượt có 180 đơn vị quãng đường riêng, với tốc độ 90 đơn vị/giây. Đi theo cả hai hướng đều trừ quãng đường đã đi. Đổi lượt cấp lại đủ quãng đường cho người kế tiếp. Đứng trước vách hoặc mép sân không tốn quãng đường.

Vùng va chạm nhân vật chặn khi gặp vách cao hoặc đối thủ. Khi toàn bộ bề ngang nhân vật rời mép bệ, chân cập nhật ngay xuống mặt đỡ cao nhất phía dưới. Di chuyển ngang không leo được lên mặt cao hơn. Hai sân hiện có sàn kín, nên nhân vật dừng ở mép sân. Nòng, vùng trúng đạn và minimap lấy vị trí mới từ luật trận. Phòng tập giữ vị trí xuất phát giữa các phát.
