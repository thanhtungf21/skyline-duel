# SD-11 · Set Cầu Thủ · Cổng B

Bản nháp avatar `set_soccer_striker`, dáng **Chạm bóng** đã duyệt. Hai giới tài khoản đều hiện cùng Cầu Thủ. Hình nhân vật trên sân dùng bộ dự phòng của bản hiện tại; chân dung HUD hiển thị Set.

## Tờ duyệt

| Màn | 960 × 540 | 640 × 360 |
| --- | --- | --- |
| Túi · Đang mặc | [Ảnh](tui-960.png) | [Ảnh](tui-640.png) |
| Nhân vật | [Ảnh](nhan-vat-960.png) | [Ảnh](nhan-vat-640.png) |
| Phòng · Cầu Thủ cạnh nam và nữ mặc định | [Ảnh](phong-960.png) | [Ảnh](phong-640.png) |
| Cửa hàng · Ô hàng và phòng thử | [Ảnh](cua-hang-960.png) | [Ảnh](cua-hang-640.png) |

- [Túi trên tài khoản nữ](tui-khac-gioi-960.png) · [Túi bật Ẩn Set](tui-an-set-960.png)
- [Đo cỡ đầu và đường đế Phòng 960](phong-do-dau-960.png) · [Phòng với vị trí huy hiệu cũ](phong-huy-hieu-cu-960.png)
- [Chân dung HUD](hud-chan-dung-960.png) · [Phóng 3× hai ô chân dung P1](hud-chan-dung-crop-3x.png)
- [Cầu Thủ và Pháo +12](vu-khi-960.png) · [Lớp RGBA đã cắt](set_soccer_striker.png) · [Icon 192 px](set_soccer_striker_icon.png) · [Icon 64 px](set_soccer_striker_icon-64.png)

## Lớp xuất và tỉ lệ

Ảnh nguồn `out/set_soccer_striker/concept/set.png` (RGBA 1200 × 1800) lấy từ nhánh `sd-11/set-idol-chien-tuong` ở worktree `skyline-duel-set`, commit `adca4c0`. SHA-256 nguồn `2266b7db87f02c86b5dd7efa27602af7fba150cf7737653ad56b42e31f6d4c29`. So sánh RGBA từng pixel trong hộp cắt khớp ảnh đã duyệt, gồm cả dải lam giữa hai sọc trắng.

| Thông số | Giá trị |
| --- | --- |
| Gốc lớp theo canvas SK1 | (25, 198) |
| Kích thước lớp cắt theo alpha > 0 | 1149 × 1365 px |
| Biên hình theo alpha ≥ 128 | x26–1172, y199–1560 |
| Đế đặc | y1560 trên canvas, y1362 trong PNG cắt, đếm từ 0 |
| Hàng khử răng cưa thấp nhất | y1562 trên canvas, y1364 trong PNG cắt |

Icon thu cả dáng vào cạnh tối đa 184 px trên nền trong suốt 192 × 192. Bản 64 px còn đọc được áo, giày và quả bóng. Ô Túi ở 640 nhỏ hơn bản 64 px nên đọc chủ yếu qua dáng sút, vệt áo lam trắng và chấm bóng. Ô hàng trong Cửa hàng cho thấy quả bóng rõ hơn.

### Cỡ đầu tại Phòng 960

Đo trên khung hình theo mốc sọ dưới tóc tới cằm. Cầu Thủ lấy mốc 498 px nguồn từ tờ Cổng A. Bộ mặc định đo lớp đầu đang render, nam 503 px và nữ 501 px. Ba ghế cùng dùng hệ số 0,09794 px màn hình trên một pixel nguồn, cùng đường đế y289,1. Thước trên [ảnh đo](phong-do-dau-960.png) đặt theo phép biến đổi của Godot.

| Nhân vật | Sọ tới cằm | Chênh lệch của Cầu Thủ |
| --- | ---: | ---: |
| Cầu Thủ | 48,8 px | |
| Nam mặc định | 49,3 px | −1,0% |
| Nữ mặc định | 49,1 px | −0,6% |

### Lọt khung

Khoảng trống từ hộp alpha đến biên hình chữ nhật dùng để vẽ, tính bằng px màn hình theo thứ tự trái, trên, phải, dưới. Phòng đo theo khung ghế thực tế. Cả bốn màn đều giữ trọn chân sút, bóng và đuôi băng đô trong ảnh.

| Màn | 960 × 540 | 640 × 360 |
| --- | --- | --- |
| Túi | 24,6 · 20,3 · 24,7 · 17,1 | 16,4 · 13,5 · 16,5 · 11,4 |
| Nhân vật | 18,7 · 20,8 · 18,8 · 19,8 | 12,4 · 13,9 · 12,5 · 13,2 |
| Phòng | 22,7 · 29,7 · 22,8 · 58,6 | 15,1 · 19,8 · 15,2 · 39,1 |
| Cửa hàng | 38,7 · 52,0 · 38,8 · 14,4 | 25,8 · 34,6 · 25,9 · 9,6 |

Ở 640, avatar vẫn đọc được áo lam sọc trắng, giày cam và bóng ở cả bốn màn. Cửa hàng cho hình nhỏ nhất và còn khoảng 9,6 px dưới đế. Tại Phòng, chân sút và bóng vượt mép đĩa nền nhưng vẫn nằm trong ghế. Cần xem cả vị trí huy hiệu vì khoảng trống của ghế chưa phản ánh các phần tử vẽ đè.

## Kiểm trong Godot

- Mặc từ tab Thời trang, tải lại hồ sơ nam, đổi khung tài khoản sang nữ rồi tải lại. Hai hồ sơ cho đúng một lớp Cầu Thủ. Bật **Ẩn Set** hiện lại Áo Tay đua đường phố, Mũ Phi công và Tóc Vuốt xanh. Trang bị và chỉ số vẫn được giữ khi ẩn. Tháo qua Túi và đọc lại hồ sơ trả đúng bộ bên dưới.
- HUD áp dải SK1 y170–780 hiện hành. Cả ô Đang bắn và ô cạnh thanh máu thấy hai mắt, lông mày, mũi, miệng và cằm. Phần tóc sát mép trái và đuôi băng đô bị cắt, đáy ô chỉ giữ một dải cổ áo. Có thể dùng khung cắt riêng với tâm dịch trái khoảng 80 px SK1 nếu muốn giữ thêm tóc ở mép trái. Ảnh trình dùng khung cắt hiện hành.
- Pháo +12 hiện huy hiệu và vòng Nimbus sau Set trong Phòng. Khung avatar ngoài trận chỉ có icon vũ khí ở ô/huy hiệu và hiệu ứng bậc; sprite Pháo cầm tay thuộc nhân vật trong trận. Danh mục hiện tại chưa có Cánh mặc được nên chưa có ca ghép Cánh.
- Chụp các scene hiện hành qua Xvfb, hồ sơ mới từ `XDG_DATA_HOME="$(mktemp -d)"`. Kịch bản đặt thêm một ghế so sánh trong ảnh Phòng để nam và nữ mặc định cùng khung với Cầu Thủ. [Kịch bản Godot](sd11_set_soccer_ingame.gd) · [Script dựng tờ](dung-to.py) · [Số đo Godot](toa-do-render.json)

- Kịch bản chụp, `fit_check.py` trên ảnh nguồn và lớp đã cắt, `avatar_stage`, `art_density` và `art_import` đều đạt. `ui_smoke_battle` đạt ở lượt cố định 60 FPS; lượt tốc độ mặc định báo các ca đạo cụ và thể lực, cũng gặp ở bản đối chứng. `ui_smoke_client` báo kỳ vọng Pháo ở trang đầu Nổi bật khi thêm một Set. Ca client đạt khi đổi xác nhận đó sang toàn bộ danh sách phân trang trong worktree thử. Patch giao giữ phần xem thử, việc cập nhật smoke thuộc lượt tích hợp.

## Chỗ lệch khi đặt vào giao diện

| Chỗ rà | Kết quả bản nháp |
| --- | --- |
| Dáng, màu, dải lam, đuôi băng đô và bóng | Giữ theo nguồn. Godot lọc mipmap khi thu nhỏ. |
| Huy hiệu Pháo trong Phòng | Vị trí cũ đè lên mép phải bóng. Tờ đề xuất hạ huy hiệu 32 px ở 960, xuống góc phải cạnh dải thông tin ghế. Giữ nguyên cỡ và vị trí Cầu Thủ. |
| Chân dung HUD | Cắt tóc và đuôi băng đô theo khung hiện hành; các nét mặt chính nằm trong ô. |
| Đĩa nền trong Phòng | Bóng nằm ngoài đĩa, vẫn cùng mức chân trụ và trong khung ghế. |

## Sau khi duyệt

- [Patch xem thử](xem-thu.patch) chứa mã và dữ liệu, dùng cùng lớp cắt và icon giao riêng. Khi tích hợp, chuyển nhánh vẽ Set trọn trong `Nv1.layers` sang định nghĩa dùng chung từ catalog, thay cầu nối `SETS`/`SET_HEADS` ở nơi cần cho Set mới, giữ tương thích hồ sơ Set cũ. Dùng bộ dự phòng của renderer trận tới MB-23; không sinh phần áo, quần, giày, mũ lẻ cho Set trọn.
- Chốt cách đặt huy hiệu Phòng, giới hạn khung chân dung HUD và giá trước khi tăng `catalog_revision`. Giá 320 Xu khóa lấy từ mục mẫu để xem thử. Bật `mipmaps/generate=true` cho lớp và icon khi nhập asset thật.
- Thêm kiểm Set trọn ở cả hai giới, giữ trang bị và chỉ số khi ẩn, tháo và tải lại, mua Set không cấp phần lẻ, chân dung HUD đi đúng đường dữ liệu và hình trận dùng bộ dự phòng. Cập nhật smoke Cửa hàng để kiểm Pháo trong danh sách qua các trang khi có thêm Set. Bổ sung ca Cánh khi có slot và lớp vẽ.

## Kết quả duyệt (2026-12-18)

- **Đã duyệt Cổng B.** Lớp cắt, icon 192 và 64 px giữ như bản nháp.
- Huy hiệu vũ khí ở Phòng: hạ về cùng vị trí ở **mọi ghế**, không chỉ ghế mặc Set. Tên ghế giới hạn bề rộng để không chạm huy hiệu.
- Chân dung HUD: giữ khung cắt chung hiện hành.
- Còn mở trước khi tăng `catalog_revision`: tên, giá (320 là giá tạm).
- Bước tiếp: tích hợp thật theo mục "Sau khi duyệt", lấy Set trọn từ cờ `full_avatar` trong catalog thay cho bảng `FULL_SETS` cứng, sửa smoke Cửa hàng.
