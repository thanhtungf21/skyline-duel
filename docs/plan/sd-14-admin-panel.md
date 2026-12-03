# SD-14 — Bảng quản trị bản debug

**Trạng thái** — Đã triển khai bản local ngày 2026-12-03 theo lựa chọn của người dùng: mở bằng phím tắt, chỉ ở bản debug, gồm tiền tệ, cấp và kinh nghiệm, chỉ số cộng thêm, đá và cường hóa.

**Mục tiêu.** Giúp chơi thử và cân bằng: cộng tiền, tăng hoặc hạ cấp, sửa chỉ số và cấp đồ mà không phải đánh lại nhiều trận.

## Cách dùng

- Ở Sảnh, nhấn **Ctrl+Shift+D** để mở hoặc đóng. **Esc** hoặc nút **×** cũng đóng.
- Bảng chỉ có khi chạy từ editor hoặc bản xuất debug (`OS.is_debug_build()`). Bản xuất phát hành không tạo bảng và bỏ qua phím tắt.
- Dòng tóm tắt đầu bảng hiện số dư, cấp và kinh nghiệm hiện tại. Dòng trạng thái báo kết quả từng lần sửa.

| Nhóm | Thao tác | Ghi chú |
| --- | --- | --- |
| Tiền tệ | Chọn Vàng, Xu, Xu khóa hoặc mảnh kính, nhập số rồi **Cộng** hoặc **Trừ**. | Trừ dừng ở 0, cộng dừng ở `Profile.MAX_BALANCE`. |
| Cấp | **Đặt cấp** 1–50 đưa hồ sơ về đầu cấp đó. **Cộng KN** nhận cả số âm. | Trận sau dùng HP của cấp mới ([SD-13](sd-13-level-and-hp.md)). |
| Chỉ số thêm | Công, Thủ, Nhanh, May, HP từ 0 đến 9.999, **Lưu chỉ số** hoặc **Đưa về 0**. | Lưu ở `profile.admin_stats`, `Economy.gear_stats` cộng lên trên chỉ số từ đồ, nên Túi, trang Nhân vật và trận đều thấy. Chỉ áp cho P1. |
| Đá | Chọn loại đá, cấp 1–5 và số lượng, **Thêm đá**. | Dùng cho Xưởng. |
| Cường hóa | Chọn món đang có trong Xưởng, đặt cấp rồi **Đặt cấp đồ**. | Vũ khí +0 đến +12, nón và áo +0 đến +5. Kinh nghiệm cường hóa đặt đúng mốc của cấp. |

## Ranh giới

- Logic sửa nằm ở `equipment/admin_tools.gd`, giao diện ở `ui/admin_panel.gd`, phím tắt ở `ui/lobby.gd`.
- Mỗi lần sửa ghi một mục `admin_adjust` trong sổ cái với trường, giá trị trước và sau, thời điểm.
- **Chỉ sửa hồ sơ trên máy này.** Khi có máy chủ (SD-06), công cụ quản trị cho tài khoản online phải chạy phía máy chủ, có xác thực, phân quyền và nhật ký. Client không được tự cộng tiền hay chỉ số cho tài khoản online.

## Kiểm thử

`godot --headless --path . --script res://tests/admin_tools.gd` dùng thư mục hồ sơ riêng, kiểm tra cộng trừ số dư, đặt cấp và kinh nghiệm, chỉ số thêm vào tới cấu hình trận, thêm đá, giới hạn cấp cường hóa, sổ cái và nút Cộng của bảng.

## Nghiệm thu

- Ctrl+Shift+D ở Sảnh mở bảng trong bản debug. Bản phát hành không có.
- Mỗi nhóm sửa đúng hồ sơ, thanh ví và trang Nhân vật cập nhật ngay, trận sau dùng giá trị mới.
- Đã xem render bảng ở 960×540 và 640×360.
