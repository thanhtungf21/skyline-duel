# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Chờ duyệt SD-02** — Xem bốn khung sảnh, phòng, tích lực và đạn bay trước khi sửa giao diện game. [Ảnh tổng](screenshots/sd-02-duyet/preview.webp) · [Ghi chú](docs/design/gunny-ux-review.md#preview-sảnh-phòng-và-trận-chờ-duyệt)

- **Nhánh bàn giao** — Bản thử trên `sd-02/luong-sanh-va-tran`, tách từ `main` ở `d5d072c`. Remote `origin` là `https://github.com/thanhtungf21/skyline-duel.git`.
- **Vừa xong** — Đối chiếu luồng Gunny PC/Mobi. Phòng 1v1 có công tắc đạo cụ. HUD đánh dấu cấu hình, menu hướng dẫn khóa thao tác trận, Space giữ–thả cả khi nút điều hướng nhận focus. Smoke test, `tests/match_rules_items.gd` và render Xvfb hai kích thước đạt. [Đối chiếu](docs/design/gunny-ux-review.md)
- **Bước kế tiếp** — Chơi thử SD-07 ở cả hai thiết lập đạo cụ. SD-05 còn đồng hồ và phân xử hết giờ. Lượt bỏ vì Băng không chạy đồng hồ, hết giờ không cắt loạt đang bay. SD-04 còn export web và mốc chơi thử 1. [SD-07](docs/plan/sd-07-items.md) · [SD-05](docs/plan/sd-05-full-turn.md) · [SD-04](docs/plan/sd-04-practice.md)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-02 | Dựng preview sảnh, phòng và HUD trên tranh đảo và bản render Godot. | Đã xem bốn trạng thái và HUD 640×360. Chờ duyệt thiết kế. |
| 2026-12-02 | SD-02 | Đối chiếu Gunny PC/Mobi, thêm cấu hình đạo cụ 1v1 và sửa cách bắt phím khi mở hướng dẫn hoặc bắn. | Smoke test và kiểm thử đạo cụ đạt. Đã xem render 960×540 và 640×360. Còn chơi thử và thử điện thoại. |
| 2026-12-02 | SD-07 | Gộp SD-04, SD-05, SD-07 vào `main` qua PR #1, #2 và xóa ba nhánh đã gộp. | Smoke test và `tests/match_rules_items.gd` đạt trên `main` `4038ad5`. |
| 2026-12-02 | SD-07 | Gom phím tắt và mô tả kỹ năng, đạo cụ vào menu hướng dẫn (nút ?, phím H, Esc đóng). Nút HUD chỉ còn tên và chi phí. | Smoke test đạt. Đã xem render 960×540 và 640×360. Còn thử chạm. |
| 2026-12-02 | SD-07 | Phân tích đạo cụ theo Gunny, viết và chốt kế hoạch. Triển khai thang 1000 HP / 240 thể lực, loạt +1/+2/x3, Bay, Băng và hàng ô đạo cụ. | Smoke test và `tests/match_rules_items.gd` đạt. Đã xem render 960×540 và 640×360. Còn chơi thử. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
