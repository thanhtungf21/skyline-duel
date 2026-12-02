# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Nhánh bàn giao** — `sd-04/phong-tap-ban`, tách từ `main` tại `f060b66`. `main` đã có SD-02 (sảnh chọn sân, Bến Mây) và SD-03. Remote `origin`: `https://github.com/thanhtungf21/skyline-duel.git`. Nhánh `sd-02/sanh-ben-may` đã gộp nhưng còn trên remote.
- **Vừa xong** — Lớp luật phòng tập trong `battle/match_rules.gd` (`practice`, `reset_target`, `reroll_wind`, `set_skills_enabled`, bộ đếm). Ca kiểm thử `_check_practice_rules` trong `tests/ui_smoke.gd`. [Luật phòng tập](docs/rules/practice.md)
- **Demo sảnh đảo chibi** — Có bản v2 nét sắc và nổi khối, cùng bốn phương án để chọn hướng mỹ thuật. Bảy khu gồm Sân đấu, Phòng tập và năm khu khóa. [Ảnh so sánh](screenshots/sanh-phuong-an/so-sanh.png) · [Thiết kế và các phiên bản](docs/design/hub-and-hud.md#demo-sảnh-đảo-chibi)
- **Bước kế tiếp** — Chốt một phương án sảnh từ ảnh so sánh và phương án HUD tập. Sau đó, `arena.gd` thêm `practice` export và giữ trọn quỹ đạo phát trước. Sảnh mở arena bằng `instantiate()` rồi `change_scene_to_node()` để truyền chế độ. HUD đổi thẻ P2 thành bia, Chơi lại thành Đặt lại bia, thêm Đổi gió và công tắc kỹ năng. Rồi export web theo [kế hoạch](docs/plan/sd-04-practice.md).
- **Vướng mắc** — Máy này không có `godot` trên PATH. Bản 4.7.2 dùng tạm nằm trong scratchpad của dự án khác, nên đặt bản chính thức vào PATH. Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-02 | Vẽ demo sảnh đảo chibi, tăng độ rõ của nét và khối ở v2, tạo bốn phương án có nhãn tiếng Việt. | So sánh trực quan và chọn mẫu trước khi đưa vào Godot. |
| 2026-12-02 | SD-02, SD-04 | Gộp sảnh và Bến Mây vào `main` rồi đẩy lên. Mở nhánh SD-04, chốt luật phòng tập và làm lớp luật cùng kiểm thử. | Smoke test đạt. Giao diện phòng tập chờ chọn phương án. |
| 2026-12-02 | SD-02 | Làm sảnh chọn sân với minh họa cảng nổi. Thêm Bến Mây có hai bệ đối xứng và tháp chắn. | Smoke test hai sân đạt. Đã kiểm tra render bằng Xvfb. |
| 2026-12-02 | SD-03 | Thêm lệnh chụp Godot trên màn hình ảo riêng. | Hai ảnh PNG 960×540 chụp thành công qua Xvfb. |
| 2026-12-02 | Lộ trình, SD-03 | Đối chiếu lộ trình tham chiếu, thêm SD-05 Lượt và trận hoàn chỉnh, đổi PvP thành SD-06, thêm mốc chơi thử và lộ trình tới phát hành. Chốt nền tảng web, SD-06 dùng WebSocket. Thêm remote GitHub, gộp SD-03 vào `main` và đẩy lên. | Đã kiểm tra liên kết nội bộ và ref trên remote. Còn chờ chốt địa hình phá hủy trước SD-05. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
