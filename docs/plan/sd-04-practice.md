# SD-04 — Phòng tập

Mục tiêu: kiểm chứng người chơi đọc được phát bắn và tự chỉnh phát sau. Phòng tập cũng là bản đưa đi [mốc chơi thử 1](README.md#mốc-chơi-thử).

1. Thêm lối vào từ [sảnh](../../ui/hub.gd). Xác định trạng thái riêng của buổi tập và điểm tái sử dụng mô phỏng đạn, HUD và điều khiển.
2. ~~Chốt hành vi đặt lại bia, cách đếm hoặc giới hạn lần thử, và khi nào đổi gió.~~ Đã chốt và triển khai ở lớp luật, xem [luật phòng tập](../rules/practice.md).
3. Giữ **trọn quỹ đạo phát trước** dưới dạng bóng mờ cho đến phát kế tiếp. Vệt đạn hiện tại trong [`battle/arena.gd`](../../battle/arena.gd) chỉ giữ 15 điểm cuối nên không đủ để so hai phát.
4. Thêm công tắc tắt kỹ năng và thể lực cho buổi chơi thử, theo [quyết định cần chốt](README.md#quyết-định-cần-chốt).
5. Kiểm tra liên tiếp hai phát, bóng mờ quỹ đạo, đặt lại bia và về sảnh. Chạy lại luồng 1v1 để bắt lỗi dùng chung điều khiển hoặc trạng thái.
6. Thêm cấu hình export web và đăng bản thử, ví dụ trang itch.io để riêng tư. Kiểm tra trên trình duyệt máy tính và điện thoại: thời gian tải lần đầu, âm thanh chỉ mở sau lần chạm hoặc nhấn đầu tiên, co giãn khung 960×540 và thao tác giữ–thả bằng cảm ứng. Ghi kích thước bản export và trình duyệt đã thử vào [bàn giao](../STATUS.md#bàn-giao).
7. Tổ chức mốc chơi thử 1 qua link bản web: quan sát xem sau khi trượt, người chơi có tự chỉnh được không. Ghi chỉ báo cần sửa thành tiêu chí của SD-05 hoặc một task HUD riêng.
