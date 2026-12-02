# Skyline Duel

- Đầu phiên, đọc [tiến độ](docs/STATUS.md) và [bộ nhớ](MEMORY.md) trên nhánh đang mở. Dùng mã task sẵn có và bổ sung tiêu chí nghiệm thu khi bắt đầu hạng mục mới. Xem [lộ trình](docs/plan/README.md) để biết phụ thuộc và quyết định còn mở.
- Khi sửa thiết kế hoặc gameplay, đọc [guide thiết kế](docs/design/README.md) hoặc [luật trận](docs/rules/README.md) tương ứng. `battle/match_rules.gd` giữ luật trận và mô phỏng đạn. Giữ lớp này độc lập với giao diện, âm thanh và mạng để chạy được offline và trên máy chủ sau này. Sảnh ở `ui/hub.tscn`, HUD ở `ui/match_hud.gd`, cảnh điều khiển trận ở `battle/arena.tscn`.
- Khi thiết kế, rà hoặc tích hợp ngoại hình trang bị, dùng [skill `skyline-equipment-art`](docs/skills/skyline-equipment-art/SKILL.md) để duyệt preview và đối chiếu vị trí đeo đã duyệt trong Godot.
- Khi thêm hoặc di chuyển tài liệu, cập nhật mục lục và liên kết theo [quy ước tổ chức tài liệu](docs/workflow/documentation.md).
- Khi đổi sảnh, điều khiển hoặc HUD, chạy `godot --headless --path . --script res://tests/ui_smoke.gd` và kiểm tra bố cục trong bản render Godot.
- Khi chụp hoặc kiểm tra ảnh render, dùng [màn hình ảo riêng](docs/workflow/screen-capture.md) để tránh lấy focus. Chỉ mở game trên desktop khi người dùng yêu cầu chạy thử tương tác.
- Khi tới mốc có thể tiếp tục hoặc khi bước tiếp theo thay đổi, cập nhật `MEMORY.md`. Cuối phiên, cập nhật phần Bàn giao trong [tiến độ](docs/STATUS.md) và mục **Làm gần đây** trong bộ nhớ. Giữ tối đa 5 mục, chuyển quyết định dài hạn vào tài liệu tương ứng và tra phiên cũ qua lịch sử Git.
- **Hỏi người dùng trước mỗi lần commit, push, merge hoặc xóa nhánh.** Không tự commit lên `main`. Làm việc trên nhánh công việc, báo các tệp đã đổi và chờ đồng ý rồi mới commit. Khi được đồng ý, commit bộ nhớ và tài liệu cùng thay đổi liên quan và đồng bộ theo [quy trình đồng bộ](docs/workflow/git-sync.md).
