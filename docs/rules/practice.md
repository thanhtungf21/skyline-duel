# Phòng tập

Phòng tập dùng chung mô phỏng đạn, gió và sát thương với trận 1v1. Khởi tạo bằng `MatchRules.new(seed, map_id, true)`. Các luật dưới đây chỉ áp dụng khi `practice` bật. Chốt ngày 2026-12-02 cho SD-04.

| Chủ đề | Luật |
| --- | --- |
| Người bắn và bia | Người chơi luôn là P1. Bia đứng đúng vị trí P2 của sân đã chọn, có 100 HP và cùng vùng va chạm với nhân vật. Vụ nổ không gây sát thương cho người bắn. |
| Sau mỗi phát | Không đổi lượt, không tăng số lượt và không kết thúc trận. Khi đạn chạm địa hình, chạm bia hoặc ra ngoài sân, trạng thái quay về `AIM`. |
| Đếm | `shots` tăng khi bắn. `hits` tăng khi phát bắn gây ít nhất 1 HP cho bia sau làm tròn. Lần đầu bia về 0 HP, `shots_to_break` ghi số phát đã dùng. Không giới hạn số lần thử. Bia đã vỡ vẫn nhận phát bắn cho đến khi đặt lại. |
| Gió | Giữ nguyên qua các phát. `reroll_wind()` lấy gió mới khi đang ngắm. `reset_target()` cũng lấy gió mới. |
| Đặt lại bia | `reset_target()` hồi bia về 100 HP, đưa thể lực về 100, xóa bộ đếm và hủy tăng sát thương đang chờ. |
| Kỹ năng | Tắt mặc định để buổi chơi thử chỉ đo cơ chế bắn. `set_skills_enabled()` bật hoặc tắt khi đang ngắm. Mỗi lần đổi, thể lực về 100 và hủy tăng sát thương đang chờ. Khi bật, chỉ dùng được Tăng sát thương vì người bắn không nhận sát thương. Thể lực hồi 25 sau mỗi phát. |

Các lệnh của phòng tập không có tác dụng trong trận 1v1. Smoke test kiểm tra các ca trên với seed cố định trên Bến Mây.
