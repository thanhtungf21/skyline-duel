# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Nhánh bàn giao** — `sd-04/phong-tap-ban`, tách từ `main` tại `f060b66`. `main` đã có SD-02 (sảnh chọn sân, Bến Mây) và SD-03. Remote `origin`: `https://github.com/thanhtungf21/skyline-duel.git`. Nhánh `sd-02/sanh-ben-may` đã gộp nhưng còn trên remote.
- **Vừa xong** — Sảnh chính đảo bay `ui/lobby.gd` (bảng `AREAS` giữ vùng bấm, nhãn, trạng thái khóa), tab chế độ và nút Sảnh chính ở `ui/hub.gd`, chế độ `practice` ở `battle/arena.gd` và HUD tập ở `ui/match_hud.gd`. Smoke test đạt. Ảnh nền tạm `art/lobby_island.webp` do người dùng cung cấp.
- **Bước kế tiếp** — Cài Xvfb rồi chụp sảnh chính, phòng chọn sân và phòng tập bằng `tools/capture-ui.sh` để kiểm tra bố cục (nhãn có che công trình không, chữ có tràn không). Sau đó export web theo bước 6 của [kế hoạch SD-04](docs/plan/sd-04-practice.md).
- **Vướng mắc** — Máy này không có `godot` trên PATH. Bản 4.7.2 dùng tạm nằm trong scratchpad của dự án khác, nên đặt bản chính thức vào PATH. Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-04 | Duyệt giao diện qua ảnh phác. Làm sảnh chính đảo bay với khu khóa, tab Đấu 1v1 / Phòng tập, HUD phòng tập và bóng mờ quỹ đạo. | Smoke test đạt. Chưa xem bản render vì thiếu Xvfb. |
| 2026-12-02 | SD-02 | Vẽ demo sảnh đảo chibi và tạo bốn mẫu khác kỹ thuật dựng hình, có nhãn tiếng Việt. | Chờ chọn cách vẽ trước khi đưa vào Godot. |
| 2026-12-02 | SD-02, SD-04 | Gộp sảnh và Bến Mây vào `main` rồi đẩy lên. Mở nhánh SD-04, chốt luật phòng tập và làm lớp luật cùng kiểm thử. | Smoke test đạt. Giao diện phòng tập chờ chọn phương án. |
| 2026-12-02 | SD-02 | Làm sảnh chọn sân với minh họa cảng nổi. Thêm Bến Mây có hai bệ đối xứng và tháp chắn. | Smoke test hai sân đạt. Đã kiểm tra render bằng Xvfb. |
| 2026-12-02 | SD-03 | Thêm lệnh chụp Godot trên màn hình ảo riêng. | Hai ảnh PNG 960×540 chụp thành công qua Xvfb. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
