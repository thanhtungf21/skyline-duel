# Quy trình phát triển và đồng bộ qua Git

Mã nguồn, tài liệu và [bộ nhớ phiên](../../MEMORY.md) đi cùng nhau trong Git. [Tiến độ](../STATUS.md) lưu trạng thái hạng mục. Bộ nhớ lưu nhánh, điểm dừng, bước tiếp theo và bằng chứng của các phiên gần nhất.

## Các chủ đề

- [Đồng bộ và bàn giao qua Git](git-sync.md) — Thiết lập remote, tiếp tục trên máy khác, kết thúc phiên, [soạn thông điệp commit bằng Caveman](git-sync.md#soạn-thông-điệp-commit-bằng-caveman) và nén ảnh trước khi push.
- [Chụp bản render Godot trên màn hình ảo](screen-capture.md) — Xuất ảnh game mà không lấy focus trên desktop.
- [Quản lý ảnh chụp và ảnh thiết kế](screenshots.md) — Ảnh tạm ở `captures/`, ảnh lưu ở `screenshots/` có loại đăng ký, cách đưa ảnh vào kho và dọn mà không xóa nhầm. Ảnh người dùng gửi lưu ở `tham-chieu/` với sổ đăng ký.
- [Tạo hoặc sửa áo, vũ khí, phụ kiện bằng một câu](asset-requests.md) — Cách ra lệnh ngắn, quy trình sáu bước với hai cổng duyệt (concept rồi bản nháp ingame), mẫu prompt theo loại món và bản ghi quyết định.
- [Chỉnh vị trí súng bằng kéo thả](weapon-fit-editor.md) — Công cụ Godot kéo điểm đeo, đường rút, tay cầm và tay đỡ của từng súng, xem ngay ở cỡ game, lưu vào `equipment/weapon_fit.json`.
- [Mẫu brief giao Codex làm tài sản hình](brief-tai-san-hinh.md) — Khung brief có sẵn hai cổng và điểm dừng, điền theo mẫu loại món.
- [Phân tích ảnh concept giao diện](ui-concept-analysis.md) — Sáu mục bắt buộc khi có ảnh concept (gồm gì, chức năng, lệch so với hiện tại, cách dựng hình, màu và phong cách) và prompt chuẩn để sửa giao diện theo concept.
- [Thay giao diện mà không để lại bản cũ](ui-refactor.md) — Bảng màn hiện hành, kiểm nhánh chưa merge trước khi sửa, dọn code, test và tài liệu của bản cũ cùng đợt.
- [Tổ chức và cập nhật tài liệu](documentation.md) — Chọn vị trí ghi, tách chủ đề và kiểm tra liên kết.

## Bắt đầu một hạng mục

1. Đọc [tiến độ](../STATUS.md), [kế hoạch](../plan/README.md) và [bộ nhớ](../../MEMORY.md). Chọn mã task, ghi tiêu chí nghiệm thu và xác định nhánh nền chứa các phụ thuộc cần thiết.
2. Từ cây làm việc sạch, cập nhật nhánh nền nếu đã cấu hình remote. Nhánh nền mặc định là `dev` (xem [luồng nhánh](git-sync.md#luồng-nhánh-main--dev--nhánh-công-việc)). Ví dụ dưới đây dùng `dev` cho SD-04.
3. Khi sửa giao diện, tra [bảng Màn hiện hành](ui-refactor.md#màn-hiện-hành) trước. Đọc [guide thiết kế](../design/README.md) khi sửa giao diện hoặc đồ họa và [luật trận](../rules/README.md) khi sửa gameplay. Cập nhật tài liệu tương ứng cùng mã.

```sh
git status -sb
git switch dev
git pull --ff-only
git switch -c sd-04/phong-tap-ban
```

Nếu chưa cấu hình remote, bỏ qua bước pull. Nếu phụ thuộc chưa hợp nhất vào `dev`, lấy nhánh chứa phụ thuộc làm nền và ghi nhánh đó trong bộ nhớ.
