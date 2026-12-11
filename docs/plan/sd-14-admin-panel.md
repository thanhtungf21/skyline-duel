# SD-14 — Bảng quản trị bản debug

**Trạng thái** — Đã triển khai bản local ngày 2026-12-03 theo lựa chọn của người dùng: mở bằng phím tắt, chỉ ở bản debug, gồm tiền tệ, cấp và kinh nghiệm, chỉ số cộng thêm, đá và cường hóa. **2026-12-11:** chia hai tab, thêm tab **Túi** để gửi item, xóa item và nâng hạ cấp cường hóa từ danh sách túi (người dùng chọn phương án A hai tab và chặn xóa món tự cấp lại).

**Mục tiêu.** Giúp chơi thử và cân bằng: cộng tiền, tăng hoặc hạ cấp, sửa chỉ số và cấp đồ mà không phải đánh lại nhiều trận.

## Cách dùng

- Ở Sảnh, nhấn **Ctrl+Shift+D** hoặc nút đỏ **Admin** trên thanh trên (giữa thẻ tên và ví, chỉ hiện ở đảo) để mở hoặc đóng. **Esc** hoặc nút **×** cũng đóng.
- Bảng chỉ có khi chạy từ editor hoặc bản xuất debug (`OS.is_debug_build()`). Bản xuất phát hành không tạo bảng và bỏ qua phím tắt.
- Bảng có hai tab: **Hồ sơ** (các mục dưới đây) và **Túi**. Dòng tóm tắt đầu bảng hiện số dư, cấp và kinh nghiệm hiện tại. Dòng trạng thái báo kết quả từng lần sửa.

| Nhóm | Thao tác | Ghi chú |
| --- | --- | --- |
| Tiền tệ | Chọn Vàng, Xu, Xu khóa hoặc mảnh kính, nhập số rồi **Cộng**, **Trừ** hoặc **Đặt** (gán đúng số). Nút nhanh **+1K**, **+100K**, **+10M** cho loại đang chọn; **Tối đa mọi tiền** đưa cả bốn lên mức trần trong một lần ghi. | Trừ dừng ở 0, cộng dừng ở `Profile.MAX_BALANCE`. Thêm 2026-12-09. |
| Cấp | **Đặt cấp** 1–50 đưa hồ sơ về đầu cấp đó. **Cộng KN** nhận cả số âm. | Trận sau dùng HP của cấp mới ([SD-13](sd-13-level-and-hp.md)). |
| Chỉ số thêm | Công, Thủ, Nhanh, May, HP từ 0 đến 9.999, **Lưu chỉ số** hoặc **Đưa về 0**. | Lưu ở `profile.admin_stats`, `Economy.gear_stats` cộng lên trên chỉ số từ đồ, nên Túi, trang Nhân vật và trận đều thấy. Chỉ áp cho P1. |
| Đá | Chọn loại đá, cấp 1–5 và số lượng, **Thêm đá**. | Dùng cho Xưởng. |
| Vật phẩm | Chọn bùa (15%, 25%, 50%, bảo vệ), Hòm may mắn, Rương Thần Tài hoặc Chìa Thần Tài, nhập số, **Thêm**. | Bùa dừng ở `Stones.MAX_CHARMS` (99) như khi mua. Thêm 2026-12-09. |
| Cường hóa | Chuyển sang tab **Túi** › Cường hóa (xem dưới). | Kinh nghiệm cường hóa đặt đúng mốc của cấp. |

### Tab Túi (2026-12-11)

Ba chế độ chung một ô tìm (tên hoặc mã, không phân biệt dấu và hoa thường: "bach ho" tìm ra "Bạch Hổ") và một bộ lọc nhóm (Mũ, Áo, Quần, Giày, Kính, Tóc, Set, Vũ khí, Đá, Bùa, Hòm, Thẻ). Danh sách bên trái, chi tiết và nút hành động bên phải. Ghi sổ cái `admin_adjust` như các mục khác.

| Chế độ | Danh sách | Thao tác | Ghi chú |
| --- | --- | --- | --- |
| Gửi | Toàn bộ danh mục: trang bị, vũ khí, Set cùng món lẻ của Set, đá C1–C5 mọi họ, bùa, hòm, rương, chìa, thẻ. Món ẩn (Mũ Trinh sát, La bàn, Set Thuyền trưởng, Trinh sát) không có | Chọn một món, nhập số lượng, **Gửi vào túi**. Nhấp đúp hoặc Enter gửi nhanh | Đồ xếp chồng cộng theo số lượng (bùa dừng ở 99). Trang bị chỉ có một bản: số lượng khóa ở 1, món đã có thì nút xám "Túi đã có món này". Gửi Set thì món lẻ tự cấp ở lần nạp sau |
| Xóa | Quét túi: mọi trang bị đang có và đồ xếp chồng còn số lượng. Dòng ghi "đang mặc" hoặc "tự cấp lại" | Chọn món, với đồ xếp chồng chọn số lượng, bấm **Xóa** rồi bấm lại ("Bấm lại để xóa") | Chọn món khác hoặc đổi số lượng thì hủy. Xóa món đang mặc thì tháo khỏi bộ đồ đã lưu. Không có hoàn tác, mọi thay đổi nằm trong sổ cái |
| Cường hóa | Quét túi, chỉ nón, áo và vũ khí đang có | **−**, **+** hạ hoặc nâng một cấp, hoặc nhập số rồi **Đặt cấp**. Vũ khí và nón, áo +0 đến +12 | Thay mục Cường hóa dạng dropdown trước đây ở tab Hồ sơ. Ống gió dùng chung một bản ghi nên các kiểu ống gió hiện cùng cấp |

**Món tự cấp lại.** `Profile._grant_wardrobe` trả lại một số món mỗi lần nạp hồ sơ: tóc Rối và Nâu cúp, mũ Tù Trưởng và Mây, mũ lẻ của Set, món lẻ của Set đang có, quần và giày của áo đang có. Xóa riêng các món này sẽ không bền, nên nút Xóa bị khóa kèm dòng "Tự cấp lại khi mở game. Xóa món chủ (áo hoặc Set) trước." (`Profile.regranted` mô phỏng đúng bước cấp để quyết định). Muốn bỏ hẳn thì xóa áo hoặc Set chủ.

## Tính góc và lực trong trận

- Trong 1v1 hoặc Phòng tập bản debug, bấm **Admin · Tính bắn** hoặc **Ctrl+Shift+D** khi đang ngắm đạn thường một tia. Dùng hướng nhân vật đang quay. Bộ tính ưu tiên phát trúng thẳng ở góc hiện tại, rồi thử các góc hợp lệ gần đó nếu cần. Khi không trúng thẳng, công cụ có thể gợi ý phát đưa đối thủ vào vùng nổ.
- Khi có kết quả, HUD đặt góc và vạch lực. Giữ–thả để bắn ở vạch. Tính lại sau khi đổi vị trí, hướng hoặc gió. Tin nhắn báo nếu không có đường bắn hoặc vụ nổ có thể chạm cả người bắn.
- **Tia đỏ xem trước** (thêm 2026-12-07, phương án B qua `ui-flow`): sau khi bấm Tính bắn, sân vẽ nét đứt đỏ theo đường bay viên giữa, có dấu ✕ và vòng tròn ở điểm nổ dự đoán. Tia đi theo góc hiện tại và vạch lực. Khi đang tích lực, tia đi theo lực đang tích. Tia vẽ lại khi đổi góc, lực, vị trí, hướng hoặc gió, và tắt khi hết lượt. Đạn ba tia và Pow chỉ vẽ viên giữa. Không có vạch lực thì không vẽ. Luật dùng `MatchRules.aim_path`, cùng mô phỏng với bộ tính và không đụng RNG. Chưa xem render 960×540 và 640×360.
- Tiêu chí nghiệm thu: dùng đúng quỹ đạo, gió, hộp trúng và địa hình đã khoét. Phát thật tới đúng điểm dự đoán. Lượt, gió, HP, thể lực và RNG giữ nguyên khi tính. Bản phát hành bỏ qua phím tắt và nút này.

## Ranh giới

- Logic gửi, xóa, quét túi và bước cấp ở `equipment/admin_tools.gd` (`catalog_entries`, `bag_entries`, `give_item`, `remove_item`, `step_enhance_level`); kiểm món tự cấp lại ở `Profile.regranted`. Logic sửa nằm ở `equipment/admin_tools.gd`, giao diện ở `ui/admin_panel.gd`, phím tắt ở `ui/lobby.gd`.
- Mỗi lần sửa ghi một mục `admin_adjust` trong sổ cái với trường, giá trị trước và sau, thời điểm.
- **Chỉ sửa hồ sơ trên máy này.** Khi có máy chủ (SD-06), công cụ quản trị cho tài khoản online phải chạy phía máy chủ, có xác thực, phân quyền và nhật ký. Client không được tự cộng tiền hay chỉ số cho tài khoản online.

## Kiểm thử

`godot --headless --path . --script res://tests/admin_tools.gd` dùng thư mục hồ sơ riêng, kiểm tra cộng trừ số dư, đặt cấp và kinh nghiệm, chỉ số thêm vào tới cấu hình trận, thêm đá, giới hạn cấp cường hóa, sổ cái và nút Cộng của bảng. Từ 2026-12-11 kiểm thêm: danh sách gửi và nhóm lọc, gửi trang bị và đồ xếp chồng, từ chối món đã có và món lạ, xóa (kể cả món đang mặc, chặn món tự cấp lại, đồ xếp chồng dừng ở 0), bước cấp dừng ở +0 và +12, tìm không dấu, lọc nhóm, hai lần bấm Xóa, nút −/+ và Đặt cấp của bảng.

`tests/match_rules_items.gd` kiểm tra phát tính trước trên Bến Mây, khi đổi góc để qua tháp, khi có gió, trên Cầu Vồng đã khoét và khi mọi đường đạn bị chắn. `tests/ui_smoke.gd --fixed-fps 60` kiểm tra nút và Ctrl+Shift+D đặt vạch mà chưa bắn.

## Nghiệm thu

- Ctrl+Shift+D ở Sảnh mở bảng trong bản debug. Bản phát hành không có.
- Mỗi nhóm sửa đúng hồ sơ, thanh ví và trang Nhân vật cập nhật ngay, trận sau dùng giá trị mới.
- Đã xem render bảng ở 960×540 và 640×360.
- Đã xem tab Hồ sơ và tab Túi ở ba chế độ (gửi, xóa chờ xác nhận, xóa món tự cấp lại, cường hóa, không có món khớp) ở 960×540 và 640×360, kịch bản `tools/captures/sd14_admin_tui.gd`, ảnh `captures/2026-12-11/admin-tui/`. Chưa chơi thử tay.
- Đã xem nút **Admin · Tính bắn**, kết quả 30°/48% và vạch lực ở 960×540 và 640×360. Ảnh kiểm tra nằm trong `captures/2026-12-03/sd14-admin-aim/`.
