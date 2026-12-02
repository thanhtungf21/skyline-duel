# SD-04 — Phòng tập

Mục tiêu: kiểm chứng người chơi đọc được phát bắn và tự chỉnh phát sau. Phòng tập cũng là bản đưa đi [mốc chơi thử 1](README.md#mốc-chơi-thử).

1. **Xong** — Lối vào: sảnh chính có khu Phòng tập, phòng chọn sân có tab Phòng tập. Arena nhận `practice` khi được tạo. [Thiết kế](../design/hub-and-hud.md#sảnh-chính)
2. **Xong** — Đặt lại bia, cách đếm và đổi gió. [Luật phòng tập](../rules/practice.md)
3. **Xong** — Giữ trọn quỹ đạo phát trước dưới dạng bóng mờ đến khi phát kế tiếp chạm đích. [HUD phòng tập](../design/hub-and-hud.md#hud-phòng-tập)
4. **Xong** — Công tắc kỹ năng, tắt mặc định.
5. **Xong một phần** — Smoke test có luồng hai phát, bóng mờ, đặt lại bia, về phòng và về sảnh, cùng luồng 1v1. Đã kiểm tra bản render Godot ở 960×540 và 640×360. Còn chỉnh bố cục nút tập, bộ đếm và nhãn góc/lực. [Ảnh và ghi nhận](../STATUS.md#bàn-giao)
6. Thêm cấu hình export web và đăng bản thử, ví dụ trang itch.io để riêng tư. Kiểm tra trên trình duyệt máy tính và điện thoại: thời gian tải lần đầu, âm thanh chỉ mở sau lần chạm hoặc nhấn đầu tiên, co giãn khung 960×540 và thao tác giữ–thả bằng cảm ứng. Ghi kích thước bản export và trình duyệt đã thử vào [bàn giao](../STATUS.md#bàn-giao).
7. Tổ chức mốc chơi thử 1 qua link bản web: quan sát xem sau khi trượt, người chơi có tự chỉnh được không. Ghi chỉ báo cần sửa thành tiêu chí của SD-05 hoặc một task HUD riêng.
