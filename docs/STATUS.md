# Tiến độ Skyline Duel

Cập nhật 2026-12-02. Sảnh và HUD dành cho bản đấu 1v1 cục bộ.

| Mã | Hạng mục | Trạng thái | Tiêu chí nghiệm thu |
| --- | --- | --- | --- |
| SD-01 | Đấu tọa độ cục bộ | Hoàn thành | Hai người đổi lượt sau khi đạn rơi hoặc ra ngoài sân. Góc, lực, gió và sát thương ảnh hưởng đến kết quả. Có thể thắng, hòa và chơi lại. |
| SD-02 | Sảnh, HUD và nhân vật chibi | Hoàn thành | Vào trận, chỉnh góc và giữ–thả để bắn bằng phím hoặc nút trên màn hình. HUD đồng bộ lượt, hướng gió, bản đồ nhỏ, góc, lực, máu, thể lực và kết quả. Kỹ năng trừ thể lực và tác động đúng đến trận. Chibi có màu riêng, quay mặt vào sân và xoay thiết bị theo góc ngắm. Chơi lại và về sảnh được trong trận. |
| SD-03 | Đồng bộ giữa thiết bị | Chờ URL remote | Thiết bị thứ hai clone repo và mở đúng nhánh đang làm với hồ sơ bàn giao đi kèm. |
| SD-04 | Phòng tập bắn | Kế tiếp | Vào phòng tập từ sảnh, bắn liên tiếp vào mục tiêu và đặt lại bia mà không phải đổi lượt. |
| SD-05 | PvP bằng mã phòng | Dự kiến | Hai thiết bị vào cùng một phòng. Máy chủ kiểm tra lệnh, giữ trạng thái trận và công bố kết quả. |

## Bàn giao

- **Việc kế tiếp** — SD-04. Mở `ui/hub.gd` để thêm lối vào sân tập. Làm rõ cách đặt lại mục tiêu và số lần thử trước khi mở rộng luật trận.
- **SD-02** — Sảnh xem trước sân mái nhà. HUD có thanh kéo góc, vạch lực phát trước, gió, bản đồ nhỏ và hai kỹ năng dùng thể lực. Luật kỹ năng ở `battle/match_rules.gd`. Mô hình chibi 2D vẽ theo lớp từ điểm chạm chân và xoay thiết bị theo góc ngắm trong `battle/chibi_art.gd`.
- **Ảnh bản chạy** — [Sảnh](../screenshots/hud/01-sanh.png) · [Tích lực](../screenshots/hud/02-tich-luc.png) · [Đạn bay](../screenshots/hud/03-dan-bay.png) · [Chuyển lượt](../screenshots/hud/04-doi-luot.png) · [Kết quả](../screenshots/hud/05-ket-qua.png).
- **Kiểm thử** — `tests/ui_smoke.gd` đạt trên Godot 4.7.2 với phím, chuột, thanh góc, giữ–thả, tiêu và hồi thể lực, hiệu ứng sát thương, đổi lượt, chơi lại và về sảnh. Đã xem bản render ở 960×540 và màn kết quả ở 640×360.
- **Cần xác nhận trên thiết bị** — Thao tác giữ và thả bằng cảm ứng cần được thử trên điện thoại hoặc máy tính bảng.
- **Đồng bộ** — Nhánh `sd-02/hud-chibi` lưu cục bộ. Dự án chưa có remote. [Quy trình đồng bộ](WORKFLOW.md)

## Tham chiếu thiết kế SD-02

- Dùng mũi tên chỉnh góc và giữ Space lấy lực theo hướng dẫn Gunny PC. Mốc đối chiếu là bản 4.0 Thú cưng đại chiến (2012). [Thông báo Gunny 4.0](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/tong-hop-cap-nhat-gunny-4-0-thu-cung-dai-chien.html) · [Cách bắn](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html)
- Dùng nút giữ–thả trên màn hình theo Gunny Mobi và chế độ tích lực của DDTank Mobile. Bản đồ thu nhỏ và vạch lực hỗ trợ người chơi tự căn góc và lực, theo vòng chơi cung đạn của DDTank Web và Origin. [Gunny Mobi](https://gunnymobi.vn/bai-viet/huong-dan/thao-tac-dieu-khien.html) · [DDTank Web và Mobile](https://www.ddtank.com/) · [DDTank Mobile](https://play.google.com/store/apps/details?id=com.wan.ddten) · [DDTank Origin](https://play.google.com/store/apps/details?id=com.road7.ddtankbr.gp)
