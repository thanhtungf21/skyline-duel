# SD-11 · MB-19 · Đầu bò Pow cầm tay

- [Ba hướng cạnh ảnh bay, cỡ lớn và cỡ chơi](dau-bo-cam-huong.png)
- [Dải ném Godot · góc xoay hiện tại](dau-bo-cam-tay.png)
- [Dải ném Godot · thử giữ đầu bò đứng thẳng](dau-bo-cam-tay-dung.png)
- [Prompt ImageGen](PROMPTS.md) · [Mốc nắm](moc.json) · [Số đo theo khung](che-mat.json)

**Đề xuất P2 · Gọn, một khung tĩnh.** Quầng lửa sát gáy giữ được cụm sừng, mắt và mõm ở cỡ 640×360. Hướng này phân biệt rõ với đuôi lửa dài của đạn bay và ít phụ thuộc vào chiều của ngọn lửa khi cổ tay xoay. P1 thể hiện tích lực rõ nhất ở cỡ lớn. P3 cho thấy tay giữ cán, trong khi lúc nhả chỉ đầu bò bay. P3 che ít da mặt hơn P2 trong các mẫu chụp theo góc xoay hiện tại.

## Cỡ và mốc nắm

Dấu xanh trên tờ concept là mốc nắm. Tọa độ tính từ góc trên trái của ảnh RGBA đã thu mép trong suốt. `scale` là số đơn vị trận trên mỗi pixel ảnh.

| Hướng | Ảnh (px) | Grip (px) | Scale | Cạnh dài (đv trận) | Cỡ 960 / 640 (px, làm tròn) |
| --- | --- | --- | ---: | ---: | ---: |
| Bay | 237×123 | — | — | 26,4 | 26 / 18 |
| P1 | 795×996 | (391, 894), tâm lõi | 0,024096 | 24 | 24 / 16 |
| P2 | 773×769 | (376, 678), tâm lõi | 0,028461 | 22 | 22 / 15 |
| P3 | 1045×1181 | (495, 973), giữa phần cán quấn da | 0,020322 | 24 | 24 / 16 |

Ba hướng ImageGen giữ bảng màu và đặc điểm nhận dạng. Hình sừng, mõm và mảng bóng có sai khác nhẹ so với ảnh bay gốc. P3 dùng lượt tạo lại với cán ngắn để phần đầu đọc được ở kích thước chơi.

## Che mặt trong hai khung lấy đà

Mỗi ô là số pixel da mặt ước tính bị che ở Lấy đà 1 / Lấy đà 2. Script lọc vùng da trong ảnh đối chứng chỉ ẩn vật cầm, rồi đếm pixel đổi ít nhất 24 mức ở một kênh màu. Số này dùng để so các hướng trong cùng một bộ đồ và cỡ render. Mắt, tóc và khăn nằm ngoài phép đếm.

| Tư thế vật cầm | Phi công 960 | Phi công 640 | Nhẫn Giả Gió 960 | Nhẫn Giả Gió 640 |
| --- | ---: | ---: | ---: | ---: |
| Ảnh bay, xoay hiện tại | 77 / 61 | 37 / 25 | 40 / 33 | 15 / 13 |
| P1, xoay hiện tại | 50 / 2 | 21 / 0 | 49 / 22 | 18 / 9 |
| P2, xoay hiện tại | 65 / 2 | 28 / 0 | 55 / 24 | 19 / 9 |
| P3, xoay hiện tại | 55 / 2 | 23 / 0 | 47 / 14 | 16 / 5 |
| P1, đứng thẳng | 132 / 91 | 49 / 34 | 64 / 55 | 27 / 20 |
| P2, đứng thẳng | 133 / 96 | 60 / 36 | 79 / 58 | 33 / 19 |
| P3, đứng thẳng | 131 / 95 | 55 / 40 | 76 / 53 | 30 / 21 |

Ở cấu hình hiện tại góc vật cầm lần lượt là −62° và −85° ở hai khung lấy đà. Giữ thẳng làm tăng độ che da mặt ở cả ba hướng. Với P2, đề xuất dùng góc hiện tại làm mốc so sánh ở cổng B rồi thử giới hạn góc xoay nếu hướng mặt bò khó đọc khi xem chuyển động.

## Nghiệm thu cổng A

- Ba dáng cầm phân biệt được với ảnh bay ở 960×540 và 640×360. Mỗi dáng có điểm nắm rõ và cạnh dài trong khoảng 20–24 đơn vị trận.
- Dải ném có Phi công nam và Nhẫn Giả Gió, theo các khung thực của MB-19 ở góc 45°. Ngắm 0,17 s còn cầm búa vì chưa tới mốc biến hình. Hai khung lấy đà hiện đầu bò. Nhả 1 chỉ còn đạn Pow gốc ở vị trí so sánh.
- Chụp bằng Xvfb từ bản sao tạm của nhánh `sd-11/minotaur-nem` (`669adf2` và các thay đổi đang làm của nhánh). Script chỉ đổi dữ liệu vẽ trong bộ nhớ. Thử góc đứng bằng cách bù `swivel` trong ảnh đối chiếu.
- Chờ chọn P1, P2 hoặc P3 và xác nhận một khung tĩnh hay lửa động. Nếu chọn lửa động, trình ba khung và GIF lặp ở cổng A trước khi sang cổng B.

## Dựng lại ảnh

Chạy `python3 -I can-moc.py` trong thư mục này. Chép `chup-phac.gd` vào `tools/captures/` của bản sao nhánh Minotaur rồi chạy `tools/capture-script.sh res://tools/captures/chup-phac.gd <đường-dẫn-tuyệt-đối-đến-thư-mục-a>`. Chạy `python3 -I trinh-bay.py` để ghép các tờ duyệt và xuất số đo.
