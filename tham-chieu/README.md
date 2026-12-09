# Ảnh tham chiếu người dùng gửi

Mỗi ảnh người dùng gửi kèm yêu cầu phân tích hoặc làm theo (concept, ảnh chụp game khác, bảng số liệu, ảnh mẫu) được lưu ở đây để đối chiếu về sau. Quy trình ở [quản lý ảnh](../docs/workflow/screenshots.md#ảnh-người-dùng-gửi).

- Ảnh nằm ở `tham-chieu/<mã-task>/<NN>-<mô-tả>.<đuôi>`, tên không dấu, đổi tên được. Ảnh **không commit** (nhiều ảnh là ảnh chụp game khác), chỉ bảng dưới được commit. Không dọn thư mục này.
- Lấy ảnh từ chat: `python3 -I tools/chat_images.py list`, rồi `python3 -I tools/chat_images.py save <số> <mã-task>/<NN>-<mô-tả>`. Thêm `--all` để tìm ở các phiên cũ.
- Mỗi ảnh thêm một dòng vào bảng: ngày gửi, yêu cầu tóm tắt, tài liệu đã dùng ảnh. Ảnh gửi trùng thì chỉ ghi thêm ngày vào dòng cũ.

| Ảnh | Ngày gửi | Yêu cầu | Dùng ở |
| --- | --- | --- | --- |
| `sd-02/01-gunny-sanh-pc.png` | 2026-12-02 | Sảnh Gunny PC: "giao diện sảnh như thế này" | [Sảnh và HUD](../docs/design/hub-and-hud.md) |
| `sd-02/02-mau-dao-noi.jpg` | 2026-12-02 | Ảnh đảo nổi dùng làm ảnh mẫu tạm cho sảnh client. Gần trùng `screenshots/sanh-phuong-an/cang-gio.png` | [Sảnh và HUD](../docs/design/hub-and-hud.md) |
| `sd-02/03-gunny-sanh-mobile.jpg` | 2026-12-07, gửi lại cùng ngày khi review cổng B | Sảnh Gunny mobile: phân tích, sửa trang chủ, khóa tạm phòng chưa có; nút biểu tượng ở góc phải và dưới | [Sảnh và HUD](../docs/design/hub-and-hud.md) |
| `sd-02/04-gunny-phong-cho-tran-don.png` | 2026-12-09 | Phòng chờ trận đơn Gunny PC (đang tìm trận): phân tích, rework phòng trước trận, nút Bắt đầu/Chuẩn bị/Hủy | [Rework phòng chờ](../docs/design/room-rework.md) |
| `sd-02/05-gunny-phong-khieu-chien.png` | 2026-12-09 | Phòng khiêu chiến (custom) Gunny 4v4: ghế, đạo cụ, Mời/Đổi đội/Chuẩn bị | [Rework phòng chờ](../docs/design/room-rework.md) |
| `sd-15/01-gunny-tui-thong-tin.png` | 2026-12-07 | Túi và thông tin cá nhân Gunny: làm theo bố cục, bỏ ma công, ma kháng | [SD-15](../docs/plan/sd-15-bag-info-ui.md) |
| `sd-11/01-bang-ti-le-cuong-hoa.png` | 2026-12-08 | Bảng tỉ lệ cường hóa theo cấp đá: làm tính năng đá cường hóa, vẽ lại biểu tượng đá | [SD-11](../docs/plan/sd-11-equipment.md#cường-hóa-theo-gunny-online) |
| `sd-11/02-gunny-tiem-ren.jpg` | 2026-12-08 | Tiệm rèn Gunny PC: giao diện trang Cường hóa | [SD-11](../docs/plan/sd-11-equipment.md#cường-hóa-theo-gunny-online) |
| `sd-16/01-gunny-cua-hang.png` | 2026-12-08 | Cửa hàng Gunny: phân tích, làm lại giao diện và hàng bán | [SD-16](../docs/plan/sd-16-shop.md) |
| `sd-11/03-than-cong-co-dien.png` | 2026-12-09 | Thần công dáng cổ điển để tham chiếu silhouette và chuyển sang tông đen xám. | [Concept A1](../captures/2026-12-09/vu-khi-luu-dan/out/a1-than-cong-den/DUYET.md) |
