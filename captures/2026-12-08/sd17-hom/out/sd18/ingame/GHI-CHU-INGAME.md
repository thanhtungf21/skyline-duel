# SD-18 FC-3 · Cổng B · Rương Thần Tài và Chìa Thần Tài

Dùng đúng ảnh nguồn C′ và K1 trong [prompt cổng A](../concept/prompt.md). Ba ảnh là RGBA 192×192, có ít nhất 6 px trong suốt tới biên. Rương đóng có hộp alpha 168×137 px, bản mở 170×180 px, chung tỉ lệ và mép đáy y = 186 (hàng ảnh cuối là 185). Chìa 180×157 px, giữ góc nghiêng khoảng 35° như tờ duyệt. Lỗ vuông trên đầu chìa xuyên nền.

## Ảnh Godot

| Trạng thái | 960×540 | 640×360 |
| --- | --- | --- |
| Đạo cụ › Hòm, rương và chìa cạnh Hòm may mắn A | [960](01-dao-cu-hom-960.png) | [640](01-dao-cu-hom-640.png) |
| Chưa có rương, sprite đóng ở độ đục 40% | [960](02-chua-co-ruong-960.png) | [640](02-chua-co-ruong-640.png) |
| Vòng mới, 18 ô và rương đóng | [960](03-vong-moi-960.png) | [640](03-vong-moi-640.png) |
| Sau năm lượt, rương mở, dải Đã nhận có năm món | [960](04-sau-5-luot-960.png) | [640](04-sau-5-luot-640.png) |
| Túi › Đạo cụ › Hòm, chọn rương | [960](05-tui-ruong-960.png) | [640](05-tui-ruong-640.png) |
| Túi › Đạo cụ › Hòm, chọn chìa | [960](06-tui-chia-960.png) | [640](06-tui-chia-640.png) |

| Vị trí | 960×540 | 640×360 |
| --- | ---: | ---: |
| Thẻ Cửa hàng, rương và chìa | khoảng 44 và 47 px ngang | khoảng 29 và 31 px ngang |
| Bệ gỗ, rương đóng | khoảng 103×84 px | khoảng 68×56 px |
| Bệ gỗ, rương mở | khoảng 104×110 px | khoảng 69×73 px |
| Lưới Túi, rương và chìa | khoảng 39 và 42 px ngang | khoảng 31 và 33 px ngang |
| Chi tiết Túi, rương và chìa | khoảng 118 và 126 px ngang | khoảng 79 và 84 px ngang |

Cỡ trên bệ lấy từ hộp alpha với tỉ lệ vẽ của kịch bản. Kịch bản dùng 110 px cho chiều cao bản mở theo concept. Lệnh vẽ giữ chỗ của màn quay hiện dùng hình vuông 72 px, nên cần đặt kích thước bệ riêng khi tích hợp để đạt tỉ lệ đã chụp. Thẻ và lưới dùng kích thước do UI hiện tại cấp cho `S.material`, khiến vật thể nhỏ hơn mẫu 56 px của concept. Màu vàng và nắp ngang vẫn tách rương khỏi hòm đỏ cam. Ở 640×360, lỗ vuông trên khóa rương chỉ còn một dấu tối nhỏ trên thẻ. Rương đóng nằm hơi thấp trong vòng chi tiết Túi do dùng cùng mốc đáy với bản mở. Hình vẫn nằm trong vòng và số lượng trong lưới vẫn đọc được.

Tái chụp cùng SD-17 theo [lệnh dùng Xvfb](../../ingame/GHI-CHU-INGAME.md). Chờ duyệt ảnh và ba sprite trước khi tích hợp.
