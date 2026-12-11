# Thay logo mũ NY · cổng A (2026-12-11)

Mũ `hat_cloud_cap` (tên cũ "Mũ lưỡi trai NY", ảnh `hat_ny_*`) mang logo "NY" của New York Yankees, một thương hiệu có thật. Ảnh trong thư mục này không commit, chạy lại `concept.py` từ gốc repo để có lại.

- Chỉ mặt chính diện `hat_ny_front.png` có logo. Mặt nghiêng không thấy logo nên giữ nguyên.
- `concept.py` xóa logo (tô lại bằng màu vải gần nhất), vẽ ba phương án logo trắng và ghép lên đầu chính diện theo `layers.json`.
  - **A · Mây**: hợp với id `hat_cloud_cap`. Đổi tên món thành "Mũ lưỡi trai Mây".
  - **B · SD**: chữ "SD" (Skyline Duel) font Baloo đậm, đặt thẳng, không lồng chữ.
  - **C · Sao**: ngôi sao năm cánh trong vòng tròn.
- Tờ duyệt: `concept-logo-ny.png`. Hàng dưới là cỡ trận 1080p (1:5,54) và phóng ×2.
- Ảnh lớp từng phương án: `hat_ny_front_{A-may,B-SD,C-sao}.png`. Mũ đã xóa logo: `hat_ny_front_blank.png`.
- Bản cổng A xóa luôn cả đoạn đường may dọc dưới nút mũ; cổng B đã sửa, đường may giữ nguyên.
- Cổng B sau khi duyệt: chụp Godot trận và Túi, đổi tên món trong `catalog.json` nếu chọn A.

## Cổng B · phương án A Mây (2026-12-11)

Người dùng chọn A và duyệt bản nháp ingame; đã tích hợp 2026-12-11 (nhánh `sd-11/mu-may`).

- Tích hợp sẽ là: `hat_ny_front.png` thay bằng `hat_ny_front_A-may.png`; tên món `hat_cloud_cap` "Mũ lưỡi trai NY" thành "Mũ lưỡi trai Mây". Icon lấy từ ảnh chính diện nên tự đổi. Giữ tên tệp `hat_ny_*` và khóa `hat_ny` trong `layers.json` (tên nội bộ).
- Xóa logo sửa lại sau cổng A: giữ nét tối (đường may dọc, viền vành), tô chỗ logo bằng màu vải gần nhất (`zoom-xoa.png`: gốc, đã xóa, mây).
- Chụp trong worktree tạm (`nhap_may.gd`): `so-sanh-1080p.png` trên trước, dưới sau. Hàng trên là trận (mặt nghiêng, không đổi pixel); hàng dưới là Túi chính diện cỡ 3,88 với tóc ngắn, Vuốt, Bob; bên phải icon 64 và 40 px kèm tên. Cận cảnh: `zoom-tui-icon.png`.
- `art_density`, `avatar_layers`, `ui_smoke` đạt với bản nháp.
