# Skyline Duel

Game bắn tọa độ 2D theo lượt. Bản thử hiện có một sân với vật cản cố định và hai người thay phiên trên cùng thiết bị.

## Chạy và chơi

Mở `project.godot` bằng Godot 4 rồi nhấn **F5**, hoặc chạy `godot --path .` từ thư mục dự án. Từ sảnh, chọn **Vào trận**.

| Thao tác | Bàn phím | Nút trên màn hình |
| --- | --- | --- |
| Chỉnh góc | ↑ / ↓ | + / − |
| Tích lực và bắn | Giữ rồi thả Space | Giữ rồi thả nút bắn |
| Bắt đầu lại trận | R | Chơi lại |
| Về sảnh | Esc | Về sảnh |

HUD hiển thị người đang bắn, máu của hai bên, chiều và mức gió, góc bắn, lực tích được và sát thương phát vừa rồi. Gió tác động theo chiều chỉ trên HUD. Sát thương giảm theo khoảng cách từ nhân vật đến điểm nổ.

## Tiếp tục phát triển

- [Tiến độ và việc kế tiếp](docs/STATUS.md)
- [Quy trình đồng bộ và bàn giao qua Git](docs/WORKFLOW.md)
- [Hướng dẫn làm việc trong repo](AGENTS.md)

Chạy kiểm thử luồng sảnh và trận đấu bằng `godot --headless --path . --script res://tests/ui_smoke.gd`.
