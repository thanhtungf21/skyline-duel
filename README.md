# Skyline Duel

Game bắn tọa độ 2D theo lượt. Hai người thay phiên trên cùng thiết bị, với hai sân có địa hình cố định.

## Chạy và chơi

Mở `project.godot` bằng Godot 4 rồi nhấn **F5**. Nếu dùng dòng lệnh ngay sau khi clone, chạy `godot --headless --path . --editor --import` một lần để nhập tài nguyên, rồi chạy `godot --path .`. Trong sảnh, chọn **Bến Mây** hoặc **Mái nhà hoàng hôn** rồi nhấn **Vào trận**.

| Thao tác | Bàn phím | Nút trên màn hình |
| --- | --- | --- |
| Chỉnh góc (15°–80°) | ↑ / ↓ | Kéo thanh góc hoặc dùng + / − |
| Tích lực và bắn | Giữ rồi thả Space | Giữ rồi thả trên thanh lực |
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

## Đối chiếu với Gunny 3.8

Khi có yêu cầu đối chiếu hai dự án, đọc hướng dẫn Gunny 3.8 ở `../GUNNY3.8/README.md`. Trên máy hiện tại, tệp nằm ở `/home/f1/Documents/dev/GUNNY3.8/README.md`. Hướng dẫn chỉ tới từng gói RAR và đường dẫn bên trong để có thể trích riêng nội dung cần đọc.

| Chủ đề | Skyline Duel | Bắt đầu tra ở Gunny 3.8 |
| --- | --- | --- |
| Sát thương, lượt, Delay và đạn | [Luật trận](docs/rules/README.md), `battle/match_rules.gd`, [SD-12](docs/plan/sd-12-gunny-mechanics.md) | `ServerNew.rar` → `ServerNew/road/ScriptsPVE/` cho hành vi PvE. `Request.rar` → `Request/BallList.xml` và `Request/TemplateAlllist.xml` cho thông số đạn và chỉ số. |
| Cấp, HP và trang bị | [SD-13](docs/plan/sd-13-level-and-hp.md), [SD-11](docs/plan/sd-11-equipment.md) | `Request.rar` → `Request/TemplateAlllist.xml` và `Request/ItemStrengthenList.xml` cho mẫu trang bị và dữ liệu cường hóa. Kiểm tra riêng bằng chứng cho công thức cấp và HP. |
| Nhân vật, HUD và hiệu ứng | [Thiết kế](docs/design/README.md), `ui/match_hud.gd`, `battle/arena.gd` | `Resource.rar` → `Resource/characterDefine.xml`, `Resource/image/equip/`, `Resource/image/bomb/` và `Resource/image/skilleffect/`. `Flash.rar` → `Flash/ui/` cho giao diện. |

Khi ghi kết quả, nêu hành vi tương ứng ở Skyline Duel, gói RAR và đường dẫn hoặc tên hàm phía Gunny 3.8. Phân biệt giá trị cấu hình, hành vi thấy trong mã và kết quả đo từ bản chạy. Công thức sát thương cuối và thứ tự lượt PvP của Gunny 3.8 hiện chưa được xác minh.
