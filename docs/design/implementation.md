# Quy trình triển khai

1. Ghi mục tiêu người chơi và tiêu chí nghiệm thu theo mã task trong [tiến độ](../STATUS.md). Xác định các trạng thái giao diện sẽ thay đổi.
2. Dựng trong scene đang dùng và nối điều khiển với luồng thật. Dùng lại thành phần chung trong [`ui/duel_ui.gd`](../../ui/duel_ui.gd) khi phù hợp.
3. Chạy smoke test. Xem [bản render qua màn hình ảo](../workflow/screen-capture.md) ở 960×540 và một kích thước nhỏ hơn khi đổi bố cục. Kiểm tra chữ tiếng Việt, nút có thể thao tác và trạng thái ngắm, tích lực, đạn bay, đổi lượt, kết quả liên quan.
4. Cập nhật ảnh liên quan trong [bộ ảnh HUD](../../screenshots/hud/) và ghi kết quả kiểm tra ở [bàn giao](../STATUS.md#bàn-giao).
