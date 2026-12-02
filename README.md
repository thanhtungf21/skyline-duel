# Skyline Duel

Game bắn tọa độ 2D theo lượt. Hai người thay phiên trên cùng thiết bị, với hai sân có địa hình cố định.

## Chạy và chơi

Mở `project.godot` bằng Godot 4 rồi nhấn **F5**. Nếu dùng dòng lệnh ngay sau khi clone, chạy `godot --headless --path . --editor --import` một lần để nhập tài nguyên, rồi chạy `godot --path .`. Trong sảnh, chọn **Bến Mây** hoặc **Mái nhà hoàng hôn** rồi nhấn **Vào trận**.

| Thao tác | Bàn phím | Nút trên màn hình |
| --- | --- | --- |
| Chỉnh góc (15°–80°) | ↑ / ↓ | Kéo thanh góc hoặc dùng + / − |
| Tích lực và bắn | Giữ rồi thả Space | Giữ rồi thả nút bắn |
| Tăng sát thương | 1 | Tăng sát thương |
| Bật khiên | 2 | Khiên |
| Bắt đầu lại trận | R | Chơi lại |
| Về sảnh | Esc | Về sảnh |

HUD hiển thị lượt, máu, thể lực và hướng gió. Bản đồ nhỏ đánh dấu hai người chơi, vật cản và vị trí hiện tại của viên đạn. Thanh lực lưu vạch của phát vừa bắn để căn phát tiếp theo. Gió tác động theo chiều chỉ trên HUD và sát thương giảm theo khoảng cách đến điểm nổ.

Mỗi người bắt đầu với 100 thể lực và hồi 25 khi tới lượt của mình. **Tăng sát thương** tốn 40 thể lực và tăng 30% sát thương lên đối thủ trong phát bắn đó. **Khiên** tốn 35 thể lực và giảm 50% sát thương nhận vào đến đầu lượt tiếp theo của người bật.

[Xem sảnh chọn sân](screenshots/hub-ben-may.png) · [Xem trận ở Bến Mây](screenshots/ben-may.png) · [Xem HUD khi tích lực](screenshots/hud/02-tich-luc.png)

## Tiếp tục phát triển

- [Mục lục tài liệu](docs/README.md)
- [Tiến độ và tiêu chí nghiệm thu](docs/STATUS.md)
- [Bộ nhớ phiên và điểm tiếp tục](MEMORY.md)
- [Guide thiết kế sảnh, HUD, chibi và sân](docs/design/README.md)
- [Luật trận và ranh giới kỹ thuật](docs/rules/README.md)
- [Kế hoạch phòng tập và PvP](docs/plan/README.md)
- [Quy trình phát triển và đồng bộ](docs/workflow/README.md)
- [Chỉ dẫn làm việc trong repo](AGENTS.md)

Chạy kiểm thử luồng sảnh và trận đấu bằng `godot --headless --path . --script res://tests/ui_smoke.gd`.
