# Skyline Duel

- Đọc [tiến độ](docs/STATUS.md) trước khi chọn task. Dùng mã task sẵn có và bổ sung tiêu chí nghiệm thu khi bắt đầu một hạng mục mới.
- `battle/match_rules.gd` giữ luật trận và mô phỏng đạn. Giữ lớp này độc lập với giao diện, âm thanh và mạng để chạy được offline và trên máy chủ sau này. Sảnh ở `ui/hub.tscn`, HUD ở `ui/match_hud.gd`, cảnh điều khiển trận ở `battle/arena.tscn`.
- Khi đổi sảnh, điều khiển hoặc HUD, chạy `godot --headless --path . --script res://tests/ui_smoke.gd` và kiểm tra bố cục trong bản render Godot.
- Cuối phiên, cập nhật phần Bàn giao trong [tiến độ](docs/STATUS.md) cùng thay đổi mã nguồn. Lưu nhánh và đẩy lên remote đã cấu hình theo [quy trình đồng bộ](docs/WORKFLOW.md).
