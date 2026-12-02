# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Nhánh bàn giao** — `sd-07/dao-cu-tran` tách từ `sd-05/dia-hinh-co-dinh` ở `24c9152`. SD-05 (`sd-05/dia-hinh-co-dinh`) vẫn là nền cho đồng hồ lượt; SD-04 (`sd-04/phong-tap-ban`) cho bản web. Remote `origin` là `https://github.com/thanhtungf21/skyline-duel.git`.
- **Vừa xong** — SD-07 đạo cụ trận: thang 1000 HP / 240 thể lực mỗi lượt, +1, +2, x3, Băng, Bay, hàng ô đạo cụ phím 3–7. Smoke test, `tests/match_rules_items.gd` và render hai kích thước đạt. [Kế hoạch](docs/plan/sd-07-items.md) · [Luật](docs/rules/health-and-skills.md#đạo-cụ)
- **Bước kế tiếp** — Chơi thử SD-07 bật/tắt đạo cụ và chỉnh chi phí. Trên SD-05, làm đồng hồ và phân xử hết giờ, rồi gộp SD-07 và thêm ca: lượt bỏ vì Băng không chạy đồng hồ, hết giờ không cắt loạt đang bay. Trên SD-04, export web và mốc chơi thử 1. [SD-07](docs/plan/sd-07-items.md) · [SD-05](docs/plan/sd-05-full-turn.md) · [SD-04](docs/plan/sd-04-practice.md)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-07 | Phân tích đạo cụ theo Gunny, viết và chốt kế hoạch. Triển khai thang 1000 HP / 240 thể lực, loạt +1/+2/x3, Bay, Băng và hàng ô đạo cụ. | Smoke test và `tests/match_rules_items.gd` đạt. Đã xem render 960×540 và 640×360. Còn chơi thử. |
| 2026-12-02 | SD-05 | Chốt địa hình cố định. Triển khai di chuyển 1v1 với quãng đường riêng, va chạm và xuống bệ. | Smoke test đạt. Đã xem render 960×540 và 640×360. Còn đồng hồ và luật kết thúc. |
| 2026-12-02 | SD-04 | Sửa HUD phòng tập và hoàn thiện Bến Mây với thước lực, minimap báo va chạm và Nộ 1v1. | Smoke test và render 960×540, 640×360 đạt. Còn bản web và chơi thử. |
| 2026-12-02 | SD-02 | Làm các mẫu sảnh và áp dụng cảnh đảo chibi tối giản đã duyệt. | Smoke test đạt. Đã xem ảnh render 960×540 và 640×360. |
| 2026-12-02 | SD-04 | Chụp bản render Godot của sảnh đảo bay, hai tab chọn sân, trận 1v1 và phòng tập trước/sau phát trúng. | Smoke test đạt. Đã xem render 960×540 và 640×360, ghi ba chỗ cần chỉnh trong HUD tập. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
