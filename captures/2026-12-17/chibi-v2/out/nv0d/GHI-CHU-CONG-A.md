# SD-11 · MB-22 · NV0d — Ghi chú cổng A

Ba chính diện trên khung A1. Điểm dừng của đợt này là duyệt vai, độ ôm đồ và hai bộ số đo nam/nữ trong các PNG dưới đây.

- [Nam áo phông](chinh-dien-nam-ao-phong.png)
- [Nam áo ba lỗ](chinh-dien-nam-ba-lo.png)
- [Nữ áo phông và váy](chinh-dien-nu.png)
- [Prompt đã dùng](PROMPTS.md)

## Mốc dọc

Đơn vị px trên canvas 1200 × 1800. Đặt [A1 nam](../../nv0c/khung/khung-avatar-A1-nam-guide.png) và [A1 nữ](../../nv0c/khung/khung-avatar-A1-nu-guide.png) lên ảnh theo tỉ lệ 1:1, trục x = 600. Mỗi ô ghi y đọc được rồi đến độ lệch có dấu so với [số đo A1](../../nv0c/khung/so-do-A1.json). Dùng mép alpha 128 cho đầu ngón và biên dưới đế. Các mốc có dấu ≈ đọc từ nét và đường bao. Ước lượng hai bên theo trung điểm khi trái và phải hơi lệch nhau.

| Mốc dọc | A1 | Nam áo phông | Nam áo ba lỗ | Nữ |
| --- | ---: | ---: | ---: | ---: |
| Đỉnh sọ dưới tóc | 200 | Che bởi tóc | Che bởi tóc | Che bởi tóc |
| Đường mắt qua tâm tròng | 550 | ≈552 (+2) | ≈552 (+2) | ≈551 (+1) |
| Cằm ở trục giữa | 700 | ≈702 (+2) | ≈702 (+2) | ≈701 (+1) |
| Đáy cổ tại viền cổ | 750 | ≈753 (+3) | ≈761 (+11) | ≈753 (+3) |
| Mỏm vai theo chỗ đường dốc chuyển sang tay | 795 | ≈792 (−3) | ≈791 (−4) | ≈790 (−5) |
| Khuỷu theo chỗ đổi hướng của mặt trong tay | 965 | ≈970 (+5) | ≈970 (+5) | ≈970 (+5) |
| Eo theo tâm đai nam, đường nối áo với đai váy nữ | 1010 | ≈1020 (+10) | ≈1020 (+10) | ≈1021 (+11) |
| Cổ tay theo đoạn hẹp trước bàn tay | 1115 | ≈1111 (−4) | ≈1111 (−4) | ≈1125 (+10) |
| Đáy quần | 1140 | ≈1137 (−3), nút giao nếp đũng | ≈1137 (−3), nút giao nếp đũng | Che bởi váy |
| Đầu ngón thấp nhất | 1230 | 1223 (−7) | 1223 (−7) | 1229 (−1) |
| Gối theo chỗ chuyển bắp chân hoặc mảng bóng gối | 1295 | ≈1285 (−10) | ≈1285 (−10) | ≈1294 (−1) |
| Cổ chân tại mép trên cổ giày | 1450 | ≈1439 (−11) | ≈1439 (−11) | ≈1441 (−9) |
| Đế giày, biên dưới | 1560 | 1560 (0) | 1560 (0) | 1560 (0) |

Mép alpha trên cùng của tóc ở y189 với hai ảnh nam và y196 với ảnh nữ. Tại y200, tóc cả ba ảnh đều phủ đoạn ngang đỉnh sọ của A1. Tóc và váy che mốc xương tương ứng nên hai mốc đó cần lớp tháo rời để đo trực tiếp.

## Bề ngang và đường bao

Bề ngang tính theo một hàng pixel từ biên trái đến biên phải, gồm viền, tại cùng y. Với nữ, vai đo theo nét áo qua lớp tóc và hông đo ở mép váy. Bề rộng thân trần A1 dùng chính PNG khung làm mốc.

| Hàng đo | A1 nam | Nam áo phông | Nam áo ba lỗ | A1 nữ | Nữ |
| --- | ---: | ---: | ---: | ---: | ---: |
| Vai · y795 | 370 | 333 (−37) | 331 (−39) | 338 | ≈305 (−33) |
| Eo · y1010 | 220 | 235 (+15) | 235 (+15) | 190 | 226 (+36) |
| Hông · y1100 | 272 | 258 (−14) | 258 (−14) | 281 | 315 (+34) |

Vai đi từ cổ xuống theo một cung tròn, áo tay ngắn nằm sát đầu vai. Qua ảnh chồng, cung vai hẹp hơn A1. Ở y965, tâm mảng da cánh tay nữ khoảng x433 và x768, lệch vào trong khoảng 23 và 22 px so với hai tâm khuỷu A1 x410 và x790. Mép da trong của nữ vượt đường bao A1 khoảng 19 px tại y965, đến khoảng 18 px ở y985. Mảng da ngoài cẳng tay trái nam vượt đường bao khoảng 7 px tại y985. Cần rà các sai số ngang này khi duyệt hình.

## Độ trùng hai ảnh nam

So RGBA từng pixel trên cả canvas. Mọi sai khác nằm trong hộp bao x371–827, y720–940, quanh cổ áo, vai, tay áo và phần cánh tay trên vừa lộ ra ở bản ba lỗ. Ngoài vùng đổi áo, độ dịch và số pixel RGBA khác nhau đều bằng **0**, đạt ngưỡng 4 px. Đầu, cẳng tay, bàn tay, đai, quần, chân và giày dùng chung pixel.

## Bảng màu

Màu mục tiêu đọc từ [set gốc NV0b](../nv0b/set-goc.png). Khi xuất, cân các mảng chính về màu mẫu, giữ chênh độ sáng ở bóng, phản sáng và mép khử răng cưa. Tròng nữ vẫn có sai số RGB sau nội suy, dùng `#208982` làm màu mục tiêu.

| Chất liệu | Hex |
| --- | --- |
| Da, bóng da, má | `#F9BF9F` · `#D98980` · `#EE8D91` |
| Tóc hạt dẻ | `#874530` |
| Tròng nam, tròng nữ | `#C5761B` · `#208982` |
| Áo kem | `#FFF1D6` |
| Viền nam, viền và dây giày nữ | `#278986` · `#E6786F` |
| Quần short nam, váy nữ | `#245B63` · `#28777A` |
| Quần trong nữ | `#28777A`, dùng bóng mòng két ở phần lộ dưới gấu |
| Thân giày, đế | `#286469` · `#EFDAB6` |
| Đai, khóa và huy hiệu | `#784935` · `#DFAA43` |
| Nét da, tóc, vải kem, vải mòng két, san hô và vàng | `#6B3A2E` · `#4F271E` · `#86664D` · `#163842` · `#8B453F` · `#79501F` |

## Chỗ tự quyết

- Giữ cười nhẹ và hướng mắt từ NV0c. Hoàn thiện chỏm và mai tóc nam, để tóc nữ gợn sau vai, cho thấy gấu áo.
- Chọn áo ba lỗ quai rộng, giày cổ thấp dây kem cho nam và dây san hô cho nữ. Quần trong nữ lộ một dải mảnh dưới gấu váy để đọc được hai lớp.
- Căn toàn ảnh bằng tỉ lệ đều 1,088 cho nam và 1,0725 cho nữ rồi tịnh tiến. Rút đùi và cẳng chân nữ trong lượt vẽ lại, trước bước căn. Đế nam và nữ cùng y1560.
- Bản ba lỗ dùng chung ảnh nam ở ngoài phần sửa cổ, nách và đầu cánh tay. Ảnh nguồn dùng ImageGen tích hợp với ảnh dự án.

Chờ duyệt cổng A.
