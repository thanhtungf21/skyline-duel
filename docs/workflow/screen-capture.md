# Chụp bản render Godot trên màn hình ảo

Godot cần chạy scene để tạo khung hình. Khi chạy bằng trình hiển thị của phiên desktop, cửa sổ game có thể nổi lên và lấy focus. Trên Linux, dùng Xvfb để chạy bản render trong một màn hình ảo riêng. Godot xuất PNG trực tiếp từ viewport của game, rồi tự thoát. [Tài liệu Godot về trình hiển thị](https://docs.godotengine.org/en/stable/classes/class_displayserver.html)

## Chụp sảnh hoặc trận đấu

Lệnh dưới đây cần Godot, `xvfb-run`, `Xvfb` và `xauth` trên PATH. Trên Ubuntu, `xvfb` và `xauth` là tên các gói tương ứng. Nếu Godot nằm ngoài PATH, đặt `GODOT_BIN` bằng đường dẫn đến tệp chạy.

Máy Windows có thể chạy các script trong Ubuntu trên WSL với Godot Linux cùng phiên bản dự án. Màn hình ảo dùng 1920×1080 để đủ chỗ chụp cả cửa sổ client mặc định 1600×900; kịch bản vẫn cần đặt kích thước ảnh đầu ra theo từng ca.

```sh
tools/capture-ui.sh res://ui/hub.tscn /tmp/skyline-hub.png
tools/capture-ui.sh res://battle/arena.tscn /tmp/skyline-arena.png
```

Ảnh cho một khoảnh khắc cụ thể dùng kịch bản trong `tools/captures/` chạy qua `tools/capture-script.sh`, ảnh ra `captures/<ngày>/`. Nơi lưu, loại ảnh và cách đưa ảnh vào `screenshots/` ở [quản lý ảnh chụp](screenshots.md).

Tờ mẫu rig nhân vật (mọi món và tư thế) chụp bằng `tools/capture-avatar-sheet.sh /tmp/to-mau.png`. Script chụp trạng thái mở màn ở 960×540. Với ảnh cần một khoảnh khắc cụ thể như tích lực hoặc đạn bay, dùng script dựng trạng thái tương ứng và chạy Godot qua `xvfb-run -a` với `--display-driver x11 --audio-driver Dummy`. Dùng `--headless` cho smoke test vì chế độ đó trên bản Godot của dự án dùng trình kết xuất giả.

Khi môi trường thiếu Xvfb hoặc chưa cho phép mở màn hình ảo, báo điều kiện còn thiếu. Chỉ mở cửa sổ trên desktop khi người dùng chủ động yêu cầu chạy thử tương tác.
