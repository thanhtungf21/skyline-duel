# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Nhánh bàn giao** — `main`, đã gộp SD-02 và SD-03. Tạo nhánh SD-04 từ `main`. Remote `origin`: `https://github.com/thanhtungf21/skyline-duel.git`.
- **Vừa xong** — Đã thử chụp sảnh và trận bằng Xvfb. Dùng [quy trình chụp nền](docs/workflow/screen-capture.md) để tránh lấy focus desktop.
- **Bước kế tiếp** — SD-04. Đọc [phương án phòng tập](docs/plan/sd-04-practice.md), mở `ui/hub.gd` để xác định điểm thêm nút Phòng tập, rồi chốt hành vi đặt lại bia trước khi sửa luật. Phòng tập cần giữ trọn quỹ đạo phát trước, có công tắc tắt kỹ năng và bản export web để chơi thử.
- **Vướng mắc** — Chưa có máy thứ hai để nghiệm thu đồng bộ SD-03. Kiểm thử giữ–thả trên điện thoại vẫn đang chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-03 | Thêm lệnh chụp Godot trên màn hình ảo riêng. | Hai ảnh PNG 960×540 chụp thành công qua Xvfb. |
| 2026-12-02 | Lộ trình, SD-03 | Đối chiếu lộ trình tham chiếu, thêm SD-05 Lượt và trận hoàn chỉnh, đổi PvP thành SD-06, thêm mốc chơi thử và lộ trình tới phát hành. Chốt nền tảng web, SD-06 dùng WebSocket. Thêm remote GitHub, gộp SD-03 vào `main` và đẩy lên. | Đã kiểm tra liên kết nội bộ và ref trên remote. Còn chờ chốt địa hình phá hủy trước SD-05. |
| 2026-12-02 | SD-03 | Tách thiết kế, luật, kế hoạch và quy trình thành các thư mục. | Đã kiểm tra liên kết, mục lục và đường dẫn từ điểm bàn giao đến SD-04. |
| 2026-12-02 | SD-03 | Mở rộng tài liệu và thêm bộ nhớ phiên có giới hạn. | Liên kết nội bộ hợp lệ. Push, clone đúng nhánh và smoke test đạt với remote Git tạm cục bộ. Còn chờ remote dùng chung. |
| 2026-12-02 | SD-02 | Làm sảnh mái nhà, chibi 2D, HUD, bản đồ nhỏ, thanh góc/lực, thể lực và kỹ năng. | Smoke test đạt trên Godot 4.7.2. Đã xem render 960×540 và màn kết quả 640×360. Commit `49aff91`. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
