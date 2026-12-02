# Ranh giới kỹ thuật và kiểm thử

| Khu vực | Trách nhiệm |
| --- | --- |
| [Luật trận](../../battle/match_rules.gd) | Kiểm tra pha và chi phí kỹ năng, mô phỏng đạn, tính sát thương, đổi lượt và kết quả. Dùng seed truyền vào để tái hiện ca kiểm thử. |
| [Điều khiển trận](../../battle/arena.gd) | Dịch thao tác phím và nút thành lệnh trận, tích lực, cập nhật HUD và hiệu ứng. |
| [HUD](../../ui/match_hud.gd) | Hiển thị trạng thái và phát tín hiệu thao tác. Đọc dữ liệu người chơi và vị trí sân từ luật trận. |
| [Sảnh chính](../../ui/lobby.gd) | Hiển thị các khu, khóa khu chưa có và mở phòng chọn sân với chế độ tương ứng. |
| [Phòng chọn sân](../../ui/hub.gd) và [rig chibi](../../equipment/avatar_rig.gd) | Điều hướng vào chế độ chơi, truyền ngoại hình theo ghế và vẽ nhân vật. |
| [Smoke test](../../tests/ui_smoke.gd) | Xác minh luồng sảnh, điều khiển, HUD và hiệu ứng kỹ năng. |
| [Kiểm thử đạo cụ](../../tests/match_rules_items.gd) | Chỉ dùng lớp luật: ngân sách, kết hợp, loạt +1/+2/x3, Bay, Băng. Chạy `godot --headless --path . --script res://tests/match_rules_items.gd`. |

Giữ lớp luật độc lập với scene, UI, âm thanh và mạng. Khi sửa logic, thêm hoặc cập nhật ca kiểm thử cho thay đổi quan sát được. Với mô phỏng, cố định seed và kiểm tra cả kết quả khi trúng, trượt hoặc không đủ điều kiện thao tác nếu nằm trong phạm vi thay đổi.
