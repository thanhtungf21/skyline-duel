# SD-11 · MB-22 · NV1 · Hai mẫu nối cổ

Cả hai mẫu dùng cùng đầu, mặt và bộ đồ NV1. Tách cổ cũ khỏi lớp đầu, kéo phần cổ trong sprite thân lên sau cằm, rồi đặt cụm đầu chồng lên. Ổ cổ áo, thân, tay và đạo cụ giữ nguyên tọa độ trong canvas avatar 1200 × 1800.

[So cận mối nối](mau-khop-co/so-khop-co-gan.png) · [So toàn dáng](mau-khop-co/so-ca-dang.png)

| Mẫu | Cách ghép | Ảnh từng nhân vật |
| --- | --- | --- |
| A · Chồng vừa | Cổ thân kéo lên 18 px, cụm đầu hạ 25 px. Còn một đoạn cổ ngắn thoáng trên cổ áo. | [Nam](mau-khop-co/nam-a.png) · [Nữ](mau-khop-co/nu-a.png) |
| B · Chồng sâu | Cổ thân kéo lên 32 px, cụm đầu hạ 40 px. Cằm sát mép cổ áo, phần cổ lộ ít hơn. | [Nam](mau-khop-co/nam-b.png) · [Nữ](mau-khop-co/nu-b.png) |

Độ dịch áp dụng cho toàn cụm đầu, gồm mặt, mắt, kính và lớp tóc trước theo đầu. Hướng A đã chốt cho bản nháp. Hai mẫu ghép 2D được lưu để đối chiếu. [Script dựng mẫu](mau-khop-co.py)

## Hướng A đã chọn · Ảnh Godot

Cổ thân kéo lên 18 px, cụm đầu hạ 25 px để cằm phủ mối nối. Áp cùng độ dịch cho kính, tóc trước và mũ fullface. Kịch bản chụp dùng Xvfb và ghi riêng vào `huong-a/`. Hai lớp Áo đã chạy lại `fit_check` và đạt. Người dùng đã duyệt cổng B cho 16 ảnh này.

| Màn | Phối đồ | 960 × 540 | 640 × 360 |
| --- | --- | --- | --- |
| Nhân vật | Tay đua đeo kính | [Ảnh](huong-a/nhan-vat-nam-kinh-960.png) | [Ảnh](huong-a/nhan-vat-nam-kinh-640.png) |
| Nhân vật | Tay đua đội fullface | [Ảnh](huong-a/nhan-vat-nam-mu-960.png) | [Ảnh](huong-a/nhan-vat-nam-mu-640.png) |
| Nhân vật | Cổ động viên | [Ảnh](huong-a/nhan-vat-nu-960.png) | [Ảnh](huong-a/nhan-vat-nu-640.png) |
| Túi | Tay đua đeo kính | [Ảnh](huong-a/tui-nam-kinh-960.png) | [Ảnh](huong-a/tui-nam-kinh-640.png) |
| Túi | Tay đua đội fullface | [Ảnh](huong-a/tui-nam-mu-960.png) | [Ảnh](huong-a/tui-nam-mu-640.png) |
| Túi | Cổ động viên | [Ảnh](huong-a/tui-nu-960.png) | [Ảnh](huong-a/tui-nu-640.png) |
| Phòng | Tay đua đeo kính và Cổ động viên | [Ảnh](huong-a/phong-nam-kinh-va-nu-960.png) | [Ảnh](huong-a/phong-nam-kinh-va-nu-640.png) |
| Phòng | Tay đua đội fullface và Cổ động viên | [Ảnh](huong-a/phong-nam-mu-va-nu-960.png) | [Ảnh](huong-a/phong-nam-mu-va-nu-640.png) |

## Bản tích hợp

Ảnh dùng danh mục và Túi thật, với hồ sơ riêng cho phiên kiểm thử. Các sprite lấy từ lớp đã duyệt bằng [kịch bản xuất](xuat-nv1.py). [Kịch bản Xvfb](chup-tich-hop.sh) chạy [ca kiểm Godot](chup-tich-hop.gd).

| Màn | 960 × 540 | 640 × 360 |
| --- | --- | --- |
| Nhân vật, Tay đua đeo kính | [Ảnh](tich-hop/nhan-vat-nam-kinh-960.png) | [Ảnh](tich-hop/nhan-vat-nam-kinh-640.png) |
| Nhân vật, Cổ động viên | [Ảnh](tich-hop/nhan-vat-nu-960.png) | [Ảnh](tich-hop/nhan-vat-nu-640.png) |
| Túi, Cổ động viên đội Fullface | [Ảnh](tich-hop/tui-nu-mu-che-lop-960.png) | [Ảnh](tich-hop/tui-nu-mu-che-lop-640.png) |
| Túi, Cổ động viên đã tháo Fullface | [Ảnh](tich-hop/tui-nu-go-mu-960.png) | [Ảnh](tich-hop/tui-nu-go-mu-640.png) |
| Phòng, Tay đua đeo kính và Cổ động viên | [Ảnh](tich-hop/phong-nam-kinh-va-nu-960.png) | [Ảnh](tich-hop/phong-nam-kinh-va-nu-640.png) |
| Phòng, Tay đua đội Fullface và Cổ động viên | [Ảnh](tich-hop/phong-nam-mu-va-nu-960.png) | [Ảnh](tich-hop/phong-nam-mu-va-nu-640.png) |

## Ảnh Godot trước khi chỉnh cổ

Bản đối chứng dùng Godot 4.7.2 và Xvfb. Kịch bản phiên chụp thay hình nhân vật, còn chỉ số và chi tiết Túi là của hồ sơ mẫu. Kiểm `fit_check` đạt cho hai lớp Áo, undercut, kính và mũ. `ui_smoke` đạt.

| Màn | Phối đồ | 960 × 540 | 640 × 360 |
| --- | --- | --- | --- |
| Nhân vật | Tay đua, tóc và kính | [Ảnh](nhan-vat-nam-kinh-960.png) | [Ảnh](nhan-vat-nam-kinh-640.png) |
| Nhân vật | Tay đua, mũ fullface | [Ảnh](nhan-vat-nam-mu-960.png) | [Ảnh](nhan-vat-nam-mu-640.png) |
| Nhân vật | Cổ động viên | [Ảnh](nhan-vat-nu-960.png) | [Ảnh](nhan-vat-nu-640.png) |
| Túi | Tay đua, tóc và kính | [Ảnh](tui-nam-kinh-960.png) | [Ảnh](tui-nam-kinh-640.png) |
| Túi | Tay đua, mũ fullface | [Ảnh](tui-nam-mu-960.png) | [Ảnh](tui-nam-mu-640.png) |
| Túi | Cổ động viên | [Ảnh](tui-nu-960.png) | [Ảnh](tui-nu-640.png) |
| Phòng | Tay đua đeo kính và Cổ động viên | [Ảnh](phong-nam-kinh-va-nu-960.png) | [Ảnh](phong-nam-kinh-va-nu-640.png) |
| Phòng | Tay đua đội mũ và Cổ động viên | [Ảnh](phong-nam-mu-va-nu-960.png) | [Ảnh](phong-nam-mu-va-nu-640.png) |
