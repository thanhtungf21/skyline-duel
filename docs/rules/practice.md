# Phòng tập

Phòng tập dùng chung mô phỏng đạn, gió và sát thương với trận 1v1. Khởi tạo bằng `MatchRules.new(seed, map_id, true)`. Các luật dưới đây chỉ áp dụng khi `practice` bật. Chốt ngày 2026-12-02 cho SD-04.

| Chủ đề | Luật |
| --- | --- |
| Người bắn và bia | Người chơi luôn là P1. Bia đứng đúng vị trí P2 của sân đã chọn, có 1000 HP và cùng vùng va chạm với nhân vật. Vụ nổ không gây sát thương cho người bắn. |
| Sau mỗi phát | Không đổi lượt, không tăng số lượt và không kết thúc trận. Khi đạn chạm địa hình, chạm bia hoặc ra ngoài sân, trạng thái quay về `AIM`. |
| Đếm | `shots` tăng khi bắn. `hits` tăng khi phát bắn gây ít nhất 1 HP cho bia sau làm tròn. Lần đầu bia về 0 HP, `shots_to_break` ghi số phát đã dùng. Không giới hạn số lần thử. Bia đã vỡ vẫn nhận phát bắn cho đến khi đặt lại. |
| Gió | Giữ nguyên qua các phát. `reroll_wind()` lấy mẫu mới từ −4,0 đến +3,9 theo nấc 0,1 khi đang ngắm. `reset_target()` cũng lấy mẫu mới. Phòng tập áp dụng gió ở mọi cấp để luyện bù gió. |
| Đặt lại bia | `reset_target()` hồi bia về HP tối đa của bia (1000), đưa thể lực về 240, xóa bộ đếm và hủy đạo cụ đang chờ. |
| Kỹ năng | Tắt mặc định để buổi chơi thử chỉ đo cơ chế bắn. `set_skills_enabled()` bật hoặc tắt khi đang ngắm. Mỗi lần đổi, thể lực về 240 và hủy đạo cụ đang chờ. Khi bật, dùng được +30% cùng +1, +2, x3; không có Khiên, Băng, Bay vì bia không bắn trả. Thể lực hồi đầy sau mỗi phát. |

Các lệnh của phòng tập không có tác dụng trong trận 1v1. Smoke test kiểm tra các ca trên với seed cố định trên Đền Đỉnh Gió.
