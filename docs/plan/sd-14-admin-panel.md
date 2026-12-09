# SD-14 — Bảng quản trị bản debug

**Trạng thái** — Đã triển khai bản local ngày 2026-12-03 theo lựa chọn của người dùng: mở bằng phím tắt, chỉ ở bản debug, gồm tiền tệ, cấp và kinh nghiệm, chỉ số cộng thêm, đá và cường hóa.

**Mục tiêu.** Giúp chơi thử và cân bằng: cộng tiền, tăng hoặc hạ cấp, sửa chỉ số và cấp đồ mà không phải đánh lại nhiều trận.

## Cách dùng

- Ở Sảnh, nhấn **Ctrl+Shift+D** hoặc nút đỏ **Admin** trên thanh trên (giữa thẻ tên và ví, chỉ hiện ở đảo) để mở hoặc đóng. **Esc** hoặc nút **×** cũng đóng.
- Bảng chỉ có khi chạy từ editor hoặc bản xuất debug (`OS.is_debug_build()`). Bản xuất phát hành không tạo bảng và bỏ qua phím tắt.
- Dòng tóm tắt đầu bảng hiện số dư, cấp và kinh nghiệm hiện tại. Dòng trạng thái báo kết quả từng lần sửa.

| Nhóm | Thao tác | Ghi chú |
| --- | --- | --- |
| Tiền tệ | Chọn Vàng, Xu, Xu khóa hoặc mảnh kính, nhập số rồi **Cộng**, **Trừ** hoặc **Đặt** (gán đúng số). Nút nhanh **+1K**, **+100K**, **+10M** cho loại đang chọn; **Tối đa mọi tiền** đưa cả bốn lên mức trần trong một lần ghi. | Trừ dừng ở 0, cộng dừng ở `Profile.MAX_BALANCE`. Thêm 2026-12-09. |
| Cấp | **Đặt cấp** 1–50 đưa hồ sơ về đầu cấp đó. **Cộng KN** nhận cả số âm. | Trận sau dùng HP của cấp mới ([SD-13](sd-13-level-and-hp.md)). |
| Chỉ số thêm | Công, Thủ, Nhanh, May, HP từ 0 đến 9.999, **Lưu chỉ số** hoặc **Đưa về 0**. | Lưu ở `profile.admin_stats`, `Economy.gear_stats` cộng lên trên chỉ số từ đồ, nên Túi, trang Nhân vật và trận đều thấy. Chỉ áp cho P1. |
| Đá | Chọn loại đá, cấp 1–5 và số lượng, **Thêm đá**. | Dùng cho Xưởng. |
| Vật phẩm | Chọn bùa (15%, 25%, 50%, bảo vệ), Hòm may mắn, Rương Thần Tài hoặc Chìa Thần Tài, nhập số, **Thêm**. | Bùa dừng ở `Stones.MAX_CHARMS` (99) như khi mua. Thêm 2026-12-09. |
| Cường hóa | Chọn món đang có trong Xưởng, đặt cấp rồi **Đặt cấp đồ**. | Vũ khí +0 đến +12, nón và áo +0 đến +5. Kinh nghiệm cường hóa đặt đúng mốc của cấp. |

## Tính góc và lực trong trận

- Trong 1v1 hoặc Phòng tập bản debug, bấm **Admin · Tính bắn** hoặc **Ctrl+Shift+D** khi đang ngắm đạn thường một tia. Dùng hướng nhân vật đang quay. Bộ tính ưu tiên phát trúng thẳng ở góc hiện tại, rồi thử các góc hợp lệ gần đó nếu cần. Khi không trúng thẳng, công cụ có thể gợi ý phát đưa đối thủ vào vùng nổ.
- Khi có kết quả, HUD đặt góc và vạch lực. Giữ–thả để bắn ở vạch. Tính lại sau khi đổi vị trí, hướng hoặc gió. Tin nhắn báo nếu không có đường bắn hoặc vụ nổ có thể chạm cả người bắn.
- **Tia đỏ xem trước** (thêm 2026-12-07, phương án B qua `ui-flow`): sau khi bấm Tính bắn, sân vẽ nét đứt đỏ theo đường bay viên giữa, có dấu ✕ và vòng tròn ở điểm nổ dự đoán. Tia đi theo góc hiện tại và vạch lực. Khi đang tích lực, tia đi theo lực đang tích. Tia vẽ lại khi đổi góc, lực, vị trí, hướng hoặc gió, và tắt khi hết lượt. Đạn ba tia và Pow chỉ vẽ viên giữa. Không có vạch lực thì không vẽ. Luật dùng `MatchRules.aim_path`, cùng mô phỏng với bộ tính và không đụng RNG. Chưa xem render 960×540 và 640×360.
- Tiêu chí nghiệm thu: dùng đúng quỹ đạo, gió, hộp trúng và địa hình đã khoét. Phát thật tới đúng điểm dự đoán. Lượt, gió, HP, thể lực và RNG giữ nguyên khi tính. Bản phát hành bỏ qua phím tắt và nút này.

## Ranh giới

- Logic sửa nằm ở `equipment/admin_tools.gd`, giao diện ở `ui/admin_panel.gd`, phím tắt ở `ui/lobby.gd`.
- Mỗi lần sửa ghi một mục `admin_adjust` trong sổ cái với trường, giá trị trước và sau, thời điểm.
- **Chỉ sửa hồ sơ trên máy này.** Khi có máy chủ (SD-06), công cụ quản trị cho tài khoản online phải chạy phía máy chủ, có xác thực, phân quyền và nhật ký. Client không được tự cộng tiền hay chỉ số cho tài khoản online.

## Kiểm thử

`godot --headless --path . --script res://tests/admin_tools.gd` dùng thư mục hồ sơ riêng, kiểm tra cộng trừ số dư, đặt cấp và kinh nghiệm, chỉ số thêm vào tới cấu hình trận, thêm đá, giới hạn cấp cường hóa, sổ cái và nút Cộng của bảng.

`tests/match_rules_items.gd` kiểm tra phát tính trước trên Bến Mây, khi đổi góc để qua tháp, khi có gió, trên Cầu Vồng đã khoét và khi mọi đường đạn bị chắn. `tests/ui_smoke.gd --fixed-fps 60` kiểm tra nút và Ctrl+Shift+D đặt vạch mà chưa bắn.

## Nghiệm thu

- Ctrl+Shift+D ở Sảnh mở bảng trong bản debug. Bản phát hành không có.
- Mỗi nhóm sửa đúng hồ sơ, thanh ví và trang Nhân vật cập nhật ngay, trận sau dùng giá trị mới.
- Đã xem render bảng ở 960×540 và 640×360.
- Đã xem nút **Admin · Tính bắn**, kết quả 30°/48% và vạch lực ở 960×540 và 640×360. Ảnh kiểm tra nằm trong `captures/2026-12-03/sd14-admin-aim/`.
