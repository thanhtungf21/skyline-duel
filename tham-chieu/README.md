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
| `sd-15/02-gunny-tui-o-trang-bi-ro.jpg` | 2026-12-10 | Túi Gunny rõ nét hơn (705×435, có đánh số đỏ 1–10): phân tích styling ô đeo, bố cục 16 ô + 3 ô giữa | [SD-15 Pha E](../docs/plan/sd-15-bag-info-ui.md#pha-e--16-ô-đeo-và-styling-ô-theo-concept-gunny-rõ-nét) |
| `sd-11/01-bang-ti-le-cuong-hoa.png` | 2026-12-08 | Bảng tỉ lệ cường hóa theo cấp đá: làm tính năng đá cường hóa, vẽ lại biểu tượng đá | [SD-11](../docs/plan/sd-11-equipment.md#cường-hóa-theo-gunny-online) |
| `sd-11/02-gunny-tiem-ren.jpg` | 2026-12-08 | Tiệm rèn Gunny PC: giao diện trang Cường hóa | [SD-11](../docs/plan/sd-11-equipment.md#cường-hóa-theo-gunny-online) |
| `sd-16/01-gunny-cua-hang.png` | 2026-12-08 | **Lưu nhầm**: tệp này trùng `sd-11/01-bang-ti-le-cuong-hoa.png`, ảnh cửa hàng đúng là `02`. Cửa hàng Gunny: phân tích, làm lại giao diện và hàng bán | [SD-16](../docs/plan/sd-16-shop.md) |
| `sd-16/02-gunny-cua-hang-goc.png` | 2026-12-08, dùng lại 2026-12-10 | Ảnh cửa hàng Gunny gốc (lấy lại từ phiên chat 2026-12-08); 2026-12-10: đối chiếu art và bố cục với cửa hàng hiện tại | [SD-16](../docs/plan/sd-16-shop.md) |
| `sd-11/03-than-cong-co-dien.png` | 2026-12-09 | Thần công dáng cổ điển để tham chiếu silhouette và chuyển sang tông đen xám. | [Concept A1](../captures/2026-12-09/vu-khi-luu-dan/out/a1-than-cong-den/DUYET.md) |
| `sd-11/04-ddtank41-nhan-vat-nam-sprite.png` | 2026-12-10 | Bản phác nhân vật nam của DDTank 4.1 làm mẫu tham khảo cho model nam B. Nguồn: `DDTank41` commit `7fcb552`, `Source Flash/FlashSV1/ui/vietnam/img/trainer/character/male.png` (1482×285, 33 khung: 22 nằm bò, 11 đứng; khung cuối là bóng xám) | [Kế hoạch model B](../docs/plan/sd-11-model-b-migration.md) |
| `sd-11/05-ddtank41-nhan-vat-nu-sprite.png` | 2026-12-10 | Bản phác nhân vật nữ của DDTank 4.1, cùng thư mục với ảnh nam (`female.png`): tóc hai bím, thân nhỏ hơn, giày và quần khác | [Kế hoạch model B](../docs/plan/sd-11-model-b-migration.md) |
| `sd-11/06-ddtank41-nam-nu-phong-to.png` | 2026-12-10 | Ảnh ghép phóng to dáng đứng và dáng nằm của hai ảnh trên để so nam và nữ (do trợ lý dựng) | [Kế hoạch model B](../docs/plan/sd-11-model-b-migration.md) |
| `sd-11/07-gunny-java-hero-nam-tao-nhan-vat.png` | 2026-12-10 | Ảnh màn chọn nhân vật nam của Gunny Java (`gunny-online-main` `65a65c7`, `client/assets1/creation-hf47-hero0.png`), tìm để có mẫu so tỉ lệ cho đầu nữ B. Trợ lý tìm trong repo, không phải người dùng gửi | [Tỉ lệ nam nữ](../docs/design/nam-nu-ti-le-tham-chieu.md) |
| `sd-11/08-gunny-java-hero-nu-tao-nhan-vat.png` | 2026-12-10 | Ảnh màn chọn nhân vật nữ cùng nguồn (`hero1.png`) | [Tỉ lệ nam nữ](../docs/design/nam-nu-ti-le-tham-chieu.md) |
| `sd-11/09-gunny-java-stand-24-bo-phong-4x.png` | 2026-12-10 | 24 sprite đứng 40×50 (`stand0_*`, `stand1_*`) ghép phóng 4 lần, chỉ xem dáng, quá nhỏ để đo | [Tỉ lệ nam nữ](../docs/design/nam-nu-ti-le-tham-chieu.md) |
| `sd-11/10-gunny-java-hero-nam-nu-luoi-do-8x.png` | 2026-12-10 | Ảnh 07 và 08 phóng 8 lần kèm lưới 10 px (do trợ lý dựng) làm căn cứ số đo | [Tỉ lệ nam nữ](../docs/design/nam-nu-ti-le-tham-chieu.md) |
| `sd-11/11-sa-sung-dien-vang-xanh.png` | 2026-12-10 | Nhân vật hoạt hình tóc vàng, hào quang vàng, tia sét xanh trắng giật quanh người: tham khảo cơ chế sẹt điện cho sét +12 của hạng vũ khí, số lượng ít hơn | [SD-11 HK-3](../docs/plan/sd-11-equipment.md). Giữ lại để rework súng Sấm Sét |
| `sd-11/12-sa-sung-dien-vang-trang.png` | 2026-12-10 | Nhân vật tóc vàng, ánh sáng vàng bùng lên, sét trắng ôm thân và eo: cùng yêu cầu như ảnh trên | [SD-11 HK-3](../docs/plan/sd-11-equipment.md). Giữ lại để rework súng Sấm Sét |
