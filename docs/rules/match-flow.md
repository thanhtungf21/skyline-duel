# Trạng thái trận

| Pha | Hành vi |
| --- | --- |
| `AIM` | Người đang lượt chọn góc, giữ–thả để bắn và dùng kỹ năng nếu đủ thể lực. |
| `FLIGHT` | Mô phỏng tiến từng bước. Từ chối lệnh bắn và dùng kỹ năng. |
| `FINISHED` | Chốt kết quả khi ít nhất một bên về 0 HP. Một bên còn máu thì bên đó thắng. Cả hai cùng 0 HP thì hòa. |

P1 bắt đầu. Khi đạn va chạm hoặc ra khỏi sân, trận còn tiếp diễn sẽ chuyển lượt sang người còn lại, tăng số lượt và lấy gió mới. Chơi lại khởi tạo trạng thái trận mới.
