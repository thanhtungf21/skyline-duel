# Tiến độ Skyline Duel

Cập nhật 2026-12-02. Sảnh và HUD dành cho bản đấu 1v1 cục bộ.

| Mã | Hạng mục | Trạng thái | Tiêu chí nghiệm thu |
| --- | --- | --- | --- |
| SD-01 | Đấu tọa độ cục bộ | Hoàn thành | Hai người đổi lượt sau khi đạn rơi hoặc ra ngoài sân. Góc, lực, gió và sát thương ảnh hưởng đến kết quả. Có thể thắng, hòa và chơi lại. |
| SD-02 | Sảnh và HUD trận đấu | Hoàn thành | Vào trận, chỉnh góc và bắn bằng phím hoặc nút trên màn hình. HUD theo đúng lượt, gió, máu và kết quả. Chơi lại và về sảnh được trong trận. |
| SD-03 | Đồng bộ giữa thiết bị | Chờ URL remote | Thiết bị thứ hai clone repo và mở đúng nhánh đang làm với hồ sơ bàn giao đi kèm. |
| SD-04 | Phòng tập bắn | Kế tiếp | Vào phòng tập từ sảnh, bắn liên tiếp vào mục tiêu và đặt lại bia mà không phải đổi lượt. |
| SD-05 | PvP bằng mã phòng | Dự kiến | Hai thiết bị vào cùng một phòng. Máy chủ kiểm tra lệnh, giữ trạng thái trận và công bố kết quả. |

## Bàn giao

- **Việc kế tiếp** — SD-04. Mở `ui/hub.gd` để thêm lối vào sân tập. Làm rõ cách đặt lại mục tiêu và số lần thử trước khi mở rộng luật trận.
- **Ảnh bản chạy** — [Sảnh](../screenshots/hud/01-sanh.png) · [Tích lực](../screenshots/hud/02-tich-luc.png) · [Đạn bay](../screenshots/hud/03-dan-bay.png) · [Chuyển lượt](../screenshots/hud/04-doi-luot.png) · [Kết quả](../screenshots/hud/05-ket-qua.png).
- **Kiểm thử** — Luồng sảnh, nút góc, bắn bằng phím và chuột, đổi lượt, chơi lại và về sảnh có trong `tests/ui_smoke.gd`.
- **Cần xác nhận trên thiết bị** — Thao tác giữ và thả bằng cảm ứng cần được thử trên điện thoại hoặc máy tính bảng.
- **Đồng bộ** — Khi có URL Git riêng, làm bước thiết lập remote trong [quy trình đồng bộ](WORKFLOW.md).
