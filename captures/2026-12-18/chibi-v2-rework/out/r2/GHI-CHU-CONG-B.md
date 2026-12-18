# SD-11 · MB-22 · A4 · R2 · Cổng B

Cả bốn món đã duyệt cổng A ngày 2026-12-18. Bản nháp dùng đúng các lớp đã duyệt, dịch cụm đầu xuống 25 px theo hướng A rồi cắt theo hộp bao. Ghép ngược từ bản xuất khớp từng pixel với PNG nguồn. Avatar trong ảnh mặc Áo Phi công ở cả hai giới. [Cổng A](GHI-CHU-CONG-A.md)

| Món | Bốn màn 960 | Bốn màn 640 | Dựng đủ lớp | Lớp, icon và số đo |
| --- | --- | --- | --- | --- |
| Tóc Ngắn | [PNG](hair_short/ingame/bon-man-960.png) | [PNG](hair_short/ingame/bon-man-640.png) | [960](hair_short/ingame/dung-lop.png) · [640](hair_short/ingame/dung-lop-640.png) | [Ghi chú](hair_short/ingame/GHI-CHU-INGAME.md) |
| Tóc Nâu cúp | [PNG](hair_bob/ingame/bon-man-960.png) | [PNG](hair_bob/ingame/bon-man-640.png) | [960](hair_bob/ingame/dung-lop.png) · [640](hair_bob/ingame/dung-lop-640.png) | [Ghi chú](hair_bob/ingame/GHI-CHU-INGAME.md) |
| Mũ Phi công | [PNG](hat_aviator/ingame/bon-man-960.png) | [PNG](hat_aviator/ingame/bon-man-640.png) | [960](hat_aviator/ingame/dung-lop.png) · [640](hat_aviator/ingame/dung-lop-640.png) | [Ghi chú](hat_aviator/ingame/GHI-CHU-INGAME.md) |
| Kính Tròn | [PNG](glasses_round/ingame/bon-man-960.png) | [PNG](glasses_round/ingame/bon-man-640.png) | [960](glasses_round/ingame/dung-lop.png) · [640](glasses_round/ingame/dung-lop-640.png) | [Ghi chú](glasses_round/ingame/GHI-CHU-INGAME.md) |

Mũ Phi công trên tóc nền, Tóc Ngắn và Tóc Nâu cúp, ở cả hai giới. [Đội và tháo 960](hat_aviator/ingame/doi-thao.png) · [Đội và tháo 640](hat_aviator/ingame/doi-thao-640.png)

## Kết quả kiểm

| Kiểm | Kết quả |
| --- | --- |
| Hộp ô | 0 px ngoài hộp cho cả bốn món. fit_check.py báo OK cho 12 lớp vẽ với cấu hình hướng A dành riêng cho bản nháp. |
| Mái và mắt | Tóc Ngắn và Tóc Nâu cúp có 0 px mái lọt cửa sổ mắt. Tóc sau của Tóc Nâu cúp nữ còn 147 px cạnh tai giao hộp chữ nhật sau khi ghép đầu và Áo, che 0 px lòng trắng hoặc tròng. |
| Vành mũ và mắt | Nam 0 px giao hộp mắt. Ở nữ có 229 px giao hộp chữ nhật, gồm 82 px vành và 147 px lòng mũ cạnh tai còn thấy sau khi ghép đầu. Mũ che 0 px lòng trắng hoặc tròng ở cả hai giới. Chỉ tiêu 0 px với hộp chữ nhật nữ chưa đạt. |
| Mặt nạ mũ | 0 px tóc lộ ở cả sáu phối. Phép so pixel gồm lớp female_hair_back ở gốc NV1 hiện hành. |
| Kính | Giữ 100% vùng tròng theo mặt nạ gọng và tóc, đạt ngưỡng ≥80%. Gọng có phần nằm trong hộp mắt theo thiết kế đã duyệt, giao 0 px với mí trên và đáy tròng. |

Ảnh bốn màn chụp bằng Godot trên Xvfb với XDG_DATA_HOME tạo bằng mktemp -d. Túi và Cửa hàng trong ảnh dùng thumbnail tự dựng từ lớp trước theo đường hiển thị hiện hành. Mỗi món giao riêng PNG icon 192 × 192 dùng chung cho cả hai nơi. Túi, Nhân vật, Phòng và Cửa hàng hiện đủ Tóc Ngắn và Kính Tròn. Tóc Nâu cúp chỉ hiện lớp trước. Mũ Phi công chỉ hiện lớp trước và chưa cắt tóc. Script chụp gắn lớp trong bộ nhớ. Với Nón trước, nó đưa crop NV1 qua phép biến đổi ngược của đường vẽ mũ Model B. [Script Godot](chup-cong-b.gd)

Tờ dựng lớp dùng đúng tỉ lệ avatar lấy lúc chụp Túi và ghế Phòng ở cỡ 960, nhân 2/3 ở cỡ 640. Thứ tự từ dưới lên là Nón sau → Tóc sau → Áo → đầu, Mặt, lòng trắng, tròng nhuộm, điểm sáng và mày → Kính → Tóc trước → Nón trước. Mặt nạ áp lên cả hai lớp tóc. [Script xuất và đo](xuat-cong-b.py) · [Tỉ lệ khung](ti-le-khung.json)

## Điểm cần duyệt

1. Tóc Ngắn và Kính Tròn đọc được ở 640 trên cả bốn màn. Kiểm mái, hai vòng kính, tròng và các icon 192.
2. Tóc Nâu cúp trên tờ dựng đủ lớp. Kiểm gáy đi sau Áo, hai lọn cúp trên vai và quan hệ với Kính.
3. Mũ Phi công trên tờ đội và tháo, đủ sáu phối. Kiểm vành, lòng mũ, tóc phục hồi khi tháo và chấp nhận phần giao hộp chữ nhật mắt của bản nữ đã duyệt hình.

R2 chờ duyệt cổng B trước khi tích hợp.
