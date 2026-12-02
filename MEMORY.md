# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Vừa xong** — SD-02 triển khai bố cục đã duyệt cho sảnh, phòng và HUD. Smoke test, kiểm thử đạo cụ và render Xvfb hai kích thước đạt. Còn thử với người chơi và trên điện thoại. [Ảnh duyệt](screenshots/sd-02-duyet/preview.webp) · [Thiết kế](docs/design/hub-and-hud.md)
- **Bước kế tiếp** — Người dùng so sánh và chốt bảng G1–G16 trong [đề xuất SD-08 đến SD-10](docs/plan/sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt) (Delay, địa hình bị phá, chỉ số theo hướng Gunny) và G17–G20 trong [phân tích chỉ số](docs/plan/sd-10-stats.md#6-câu-hỏi-bổ-sung). Chưa sửa luật trước khi chốt. Có thể chạy mô phỏng cho G2 (hệ số Delay) và G4 (Băng) nếu được yêu cầu. SD-05 bước 2–3 (đồng hồ, giới hạn lượt, bỏ trận) làm song song được. [Review](docs/design/gameplay-review-1v1.md) · [SD-05](docs/plan/sd-05-full-turn.md) · [SD-07](docs/plan/sd-07-items.md)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-10 | Phân tích cơ chế sáu chỉ số Gunny/DDTank và cách đưa vào lớp luật. [Phân tích](docs/plan/sd-10-stats.md) | Công thức DDTank chưa đối chiếu bản gốc. Chờ chốt G17–G20 cùng G1–G16. |
| 2026-12-02 | SD-05, SD-06, SD-07 | Review vòng lượt, sát thương và đạo cụ trên `1a021a2`, đối chiếu Gunny PC/DDTank, mô phỏng lớp luật. [Báo cáo](docs/design/gameplay-review-1v1.md) | Hai bộ kiểm thử đạt. +2 bị +1 áp đảo, +1 + x3 (+ Nộ) hạ trong 2 loạt, P1 thắng mọi trận cùng chiến thuật, Băng thưởng bắn trượt. Định hướng mới: chỉ số, Delay, địa hình bị phá như Gunny. Đã viết [đề xuất SD-08 đến SD-10](docs/plan/sd-08-gunny-core-systems.md), chờ chốt G1–G16. |
| 2026-12-02 | SD-05, SD-06, SD-07 | Rà soát luồng 1v1 cục bộ, tính lượt, gió, lực và đạo cụ trên `main` ở `c619330`. | Hai bộ kiểm thử đạt. Còn đối chiếu mô tả thời hạn Khiên khi bị Băng bỏ lượt, hoàn thiện SD-05 và triển khai PvP qua mạng. |
| 2026-12-02 | SD-02 | Dựng preview, nhận duyệt và tích hợp sảnh trên đảo, phòng 1v1 và HUD trong Godot. | Smoke test, kiểm thử đạo cụ và render 960×540 / 640×360 đạt. |
| 2026-12-02 | SD-02 | Đối chiếu Gunny PC/Mobi, thêm cấu hình đạo cụ 1v1 và sửa cách bắt phím khi mở hướng dẫn hoặc bắn. | Smoke test và kiểm thử đạo cụ đạt. Đã xem render 960×540 và 640×360. Còn chơi thử và thử điện thoại. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
