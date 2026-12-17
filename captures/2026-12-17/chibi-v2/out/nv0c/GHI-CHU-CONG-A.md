# SD-11 · MB-22 · NV0c — Ghi chú cổng A

[Brief](../../NV0c-BRIEF.md) · [Phác nam](phac-chinh-dien-nam.png) · [Phác nữ](phac-chinh-dien-nu.png) · [Prompt từng lượt](PROMPTS.md)

## Tiêu chí duyệt

Hai avatar mặc bộ Phi công, đứng nhìn thẳng, vai dốc và thả lỏng, tải chia đều, chân hơi tách, có ngón cái và mặt cười nhẹ. Hai ảnh RGBA cùng khổ và cùng cỡ đầu ước lượng. Vị trí đế theo hình đã vẽ sau khi đổi kích thước đồng đều toàn thân.

## Nguồn và cách đo

- Nam: [concept trận mặt B](../nv0/dang-tran-nam-B.png) và [chân dung nam](../nv0/chan-dung-nam-B.png).
- Nữ: [concept trận nữ](../nv0/dang-tran-nu.png) và [chân dung nữ](../nv0b/chan-dung-nu.png).
- [Sprite trận đang dùng](../../../../../art/equipment/outfit_male_pilot_battle.png) để đối chiếu hình bóng thân và đồ Phi công. [Khóa phong cách](../nv0/style-lock-nhan-vat-v2.md) dùng cho nét, chất liệu và màu.
- Đo trên PNG. Concept dùng dáng quỳ ngoài cùng trái và dáng nằm ngoài cùng phải, lấy bên gần người xem. H concept là chênh y giữa cằm và đỉnh sọ ước lượng dưới mũ. H ảnh đứng cũng ước lượng theo sọ dưới mũ; tâm là trục qua cằm và thân, viền ngoài có thể lệch nhẹ do tóc và nét.
- Bảng dọc ghi `(y mốc − y cằm)/H`, kèm y tuyệt đối tính bằng px. Khoảng đứng trừ khoảng concept là Δ tính bằng H. Chênh y của dáng nằm chỉ cho biết vị trí trong ảnh chiếu. Bảng chiều dài đoạn riêng bên dưới dùng khoảng cách hai điểm trong mặt ảnh. Dấu “—” là mốc bị che hoặc bề ngang giải phẫu không phân giải được ở góc nguồn.
- Mỏm vai, nách, khuỷu, hông, gối và cổ chân là ước lượng dưới đồ dày. Đế là điểm thấp nhất của giày. Trên dáng quỳ và nằm, đầu ngón là mốc ở bàn tay gần người xem, kể cả khi gập ngón. Làm tròn đến 0,01H để tiện đối chiếu. Độ phân giải của bảng cao hơn độ chắc chắn của các mốc bị che một phần.

## Nam

Vai ngoài hạ theo đường cổ lông → mỏm vai → tay trên. Bản phác giữ túi, khóa và ghim cánh, còn thiếu miếng cầu vai vàng của concept.

H trên tờ quỳ: 208 px. H trên tờ nằm: 204 px. H chuẩn hóa trên ảnh đứng: 500 px.

| Mốc dọc | Đứng H (y) | Quỳ H (y) | Nằm H (y) | Δ đứng − quỳ | Δ đứng − nằm |
| --- | --- | --- | --- | --- | --- |
| Đáy cổ | 0.10 (750) | 0.14 (370) | -0.02 (491) | -0.04 | +0.12 |
| Mỏm vai | 0.19 (793) | 0.16 (374) | 0.05 (506) | +0.02 | +0.13 |
| Nách | 0.44 (918) | 0.33 (408) | 0.19 (534) | +0.11 | +0.24 |
| Khuỷu | 0.53 (964) | 0.44 (432) | 0.29 (555) | +0.09 | +0.23 |
| Eo | 0.67 (1037) | 0.59 (463) | 0.18 (531) | +0.08 | +0.50 |
| Cổ tay | 0.83 (1114) | 0.67 (479) | 0.20 (536) | +0.16 | +0.63 |
| Đầu ngón | 1.06 (1232) | 0.85 (517) | 0.11 (518) | +0.21 | +0.95 |
| Đáy quần | 0.88 (1139) | — | — | — | — |
| Gối | 1.19 (1297) | 1.00 (547) | 0.23 (541) | +0.20 | +0.97 |
| Cổ chân | 1.50 (1448) | 0.98 (543) | 0.20 (535) | +0.52 | +1.30 |
| Đế | 1.72 (1561) | 1.15 (580) | 0.41 (579) | +0.57 | +1.31 |

| Bề ngang | Đứng px / H | Quỳ px / H | Nằm px / H | Δ đứng − quỳ | Δ đứng − nằm |
| --- | --- | --- | --- | --- | --- |
| Cổ | 92 / 0.18 | — | — | — | — |
| Giữa hai mỏm vai | 331 / 0.66 | — | — | — | — |
| Vai ngoài | 391 / 0.78 | — | — | — | — |
| Ngực | 273 / 0.55 | — | — | — | — |
| Eo | 274 / 0.55 | — | — | — | — |
| Hông | 275 / 0.55 | — | — | — | — |
| Một đùi gần thân | 140 / 0.28 | — | — | — | — |
| Rộng cả tay | 572 / 1.14 | 230 / 1.11 (hình chiếu) | — | +0.04 | — |

| Đoạn trong mặt ảnh | Đứng H | Quỳ H | Nằm H | Δ đứng − quỳ | Δ đứng − nằm |
| --- | --- | --- | --- | --- | --- |
| Mỏm vai → eo | 0.50 | 0.56 | 0.36 | -0.06 | +0.14 |
| Mỏm vai → khuỷu | 0.35 | 0.29 | 0.24 | +0.06 | +0.11 |
| Khuỷu → cổ tay | 0.30 | 0.26 | 0.36 | +0.04 | -0.06 |
| Cổ tay → đầu ngón | 0.24 | 0.26 | 0.27 | -0.02 | -0.04 |
| Mỏm vai → khuỷu → cổ tay | 0.65 | 0.55 | 0.60 | +0.10 | +0.05 |
| Hông → gối | 0.40 | 0.30 | 0.28 | +0.10 | +0.12 |
| Gối → cổ chân | 0.30 | 0.46 | 0.38 | -0.16 | -0.08 |
| Hông → gối → cổ chân | 0.70 | 0.76 | 0.66 | -0.06 | +0.04 |

Mốc trên PNG concept theo thứ tự `x,y` để kiểm lại phép đo.

| Mốc | Quỳ | Nằm |
| --- | --- | --- |
| Đỉnh sọ | (204, 132) | (1961, 291) |
| Cằm | (253, 340) | (2009, 495) |
| Đáy cổ | (222, 370) | (1940, 491) |
| Mỏm vai | (144, 374) | (1903, 506) |
| Nách | (165, 408) | (1921, 534) |
| Khuỷu | (128, 432) | (1903, 555) |
| Eo | (219, 463) | (1834, 531) |
| Cổ tay | (155, 479) | (1974, 536) |
| Đầu ngón | (193, 517) | (2027, 518) |
| Đáy quần | — | — |
| Gối | (207, 547) | (1733, 541) |
| Cổ chân | (111, 543) | (1655, 535) |
| Đế | (101, 580) | (1611, 579) |
| Khớp hông | (174, 494) | (1789, 529) |

## Nữ

Vai theo mép xanh mòng két bên trong tóc, tóc dài vẫn lộ dưới mũ. Cầu vai vàng, ghim cánh và cổ lông giữ theo concept.

H trên tờ quỳ: 228 px. H trên tờ nằm: 219 px. H chuẩn hóa trên ảnh đứng: 500 px.

| Mốc dọc | Đứng H (y) | Quỳ H (y) | Nằm H (y) | Δ đứng − quỳ | Δ đứng − nằm |
| --- | --- | --- | --- | --- | --- |
| Đáy cổ | 0.14 (768) | 0.11 (386) | 0.00 (515) | +0.03 | +0.13 |
| Mỏm vai | 0.19 (793) | 0.12 (389) | 0.04 (523) | +0.07 | +0.14 |
| Nách | 0.44 (918) | 0.30 (430) | 0.13 (543) | +0.14 | +0.30 |
| Khuỷu | 0.54 (972) | 0.38 (448) | 0.23 (565) | +0.17 | +0.31 |
| Eo | 0.66 (1030) | 0.51 (479) | 0.13 (543) | +0.15 | +0.53 |
| Cổ tay | 0.85 (1124) | 0.59 (497) | 0.16 (549) | +0.26 | +0.69 |
| Đầu ngón | 1.12 (1258) | 0.75 (534) | 0.09 (533) | +0.36 | +1.03 |
| Đáy quần | 0.90 (1148) | — | — | — | — |
| Gối | 1.27 (1335) | 0.86 (559) | 0.18 (554) | +0.41 | +1.09 |
| Cổ chân | 1.59 (1496) | 0.84 (553) | 0.16 (549) | +0.75 | +1.43 |
| Đế | 1.82 (1610) | 1.01 (593) | 0.36 (593) | +0.81 | +1.46 |

| Bề ngang | Đứng px / H | Quỳ px / H | Nằm px / H | Δ đứng − quỳ | Δ đứng − nằm |
| --- | --- | --- | --- | --- | --- |
| Cổ | 81 / 0.16 | — | — | — | — |
| Giữa hai mỏm vai | 308 / 0.62 | — | — | — | — |
| Vai ngoài | 382 / 0.76 | — | — | — | — |
| Ngực | 250 / 0.50 | — | — | — | — |
| Eo | 246 / 0.49 | — | — | — | — |
| Hông | 283 / 0.57 | — | — | — | — |
| Một đùi gần thân | 147 / 0.29 | — | — | — | — |
| Rộng cả tay | 555 / 1.11 | 210 / 0.92 (hình chiếu) | — | +0.19 | — |

| Đoạn trong mặt ảnh | Đứng H | Quỳ H | Nằm H | Δ đứng − quỳ | Δ đứng − nằm |
| --- | --- | --- | --- | --- | --- |
| Mỏm vai → eo | 0.48 | 0.54 | 0.33 | -0.06 | +0.15 |
| Mỏm vai → khuỷu | 0.37 | 0.26 | 0.19 | +0.11 | +0.18 |
| Khuỷu → cổ tay | 0.30 | 0.25 | 0.34 | +0.06 | -0.03 |
| Cổ tay → đầu ngón | 0.27 | 0.24 | 0.26 | +0.03 | +0.01 |
| Mỏm vai → khuỷu → cổ tay | 0.67 | 0.51 | 0.53 | +0.17 | +0.14 |
| Hông → gối | 0.47 | 0.27 | 0.25 | +0.19 | +0.21 |
| Gối → cổ chân | 0.32 | 0.41 | 0.33 | -0.09 | -0.01 |
| Hông → gối → cổ chân | 0.79 | 0.69 | 0.58 | +0.10 | +0.21 |

Mốc trên PNG concept theo thứ tự `x,y` để kiểm lại phép đo.

| Mốc | Quỳ | Nằm |
| --- | --- | --- |
| Đỉnh sọ | (205, 134) | (1955, 295) |
| Cằm | (276, 362) | (2012, 514) |
| Đáy cổ | (234, 386) | (1942, 515) |
| Mỏm vai | (146, 389) | (1903, 523) |
| Nách | (178, 430) | (1922, 543) |
| Khuỷu | (140, 448) | (1900, 565) |
| Eo | (231, 479) | (1833, 543) |
| Cổ tay | (167, 497) | (1972, 549) |
| Đầu ngón | (206, 534) | (2027, 533) |
| Đáy quần | — | — |
| Gối | (212, 559) | (1730, 554) |
| Cổ chân | (118, 553) | (1658, 549) |
| Đế | (104, 593) | (1610, 593) |
| Khớp hông | (176, 508) | (1785, 545) |

## Quyết định khi xoay ra chính diện

- Dùng dáng quỳ để đối chiếu độ đầy của cổ lông, vai áo và thân áo. Dùng dáng nằm để kiểm chiều dài cánh tay theo hai đoạn và đọc từ hông tới cổ chân. Hông, nách, cổ chân nằm dưới trang phục nên có sai số. Dáng quỳ gập gối, còn dáng nằm xoay hông và gập cánh tay chống cằm; vị trí theo y và chiều dài chiếu vì vậy thay đổi giữa hai ảnh.
- Chọn cổ và vai nữ hẹp hơn nam, vai hạ tròn theo đường may tay áo. Ước bề ngang ngực, eo, hông và đùi từ thể tích áo quần thấy ở góc nghiêng. Bề ngang eo lấy ở hàng khóa, hông ở vùng đầy ngay dưới đai, đùi đo một bên phía trên túi, rộng cả tay lấy theo ngoài hai cổ tay áo. Góc nghiêng chỉ cho đọc đường bao ngoài toàn tay ở dáng quỳ; số chiếu không xác định được khoảng ngang thật khi xoay chính diện.
- Thả ngón và xoay lòng bàn tay về phía đùi, giữ khe hẹp ở cạnh hông. Chọn khoảng cách hai bàn chân và độ chếch nhẹ của mũi giày từ tư thế đứng trong brief. Lấy bề dày giày, cổ áo và cổ tay theo vật liệu và hình bóng concept.
- Ở bản nam, tổng đoạn hông → gối → cổ chân nằm giữa hai dáng chiếu. Ở bản nữ, đoạn đó dài hơn 0,10H so với dáng quỳ và 0,21H so với dáng nằm, chủ yếu ở đoạn hông → gối. Đoạn vai → khuỷu → cổ tay cũng dài hơn số chiếu của concept ở cả hai bản. Sai số do góc nghiêng và điểm khớp ẩn dưới trang phục chưa được định lượng.

## Khổ và alpha

| Ảnh | Canvas | Tâm x | Sọ ước lượng / cằm | H | Hộp alpha (trái, trên, phải, dưới) | Lề đáy |
| --- | --- | --- | --- | --- | --- | --- |
| Nam | 1200 × 1800 RGBA | 600 | 200 / 700 | 500 | (310, 156, 886, 1562) | 238 px |
| Nữ | 1200 × 1800 RGBA | 600 | 200 / 700 | 500 | (301, 170, 892, 1611) | 189 px |

Xuất PNG bằng một hệ số đồng nhất cho cả hai trục ở mỗi nhân vật, rồi đặt lên canvas trong suốt. Bỏ nhiễu alpha dưới 8/255 ngoài biên. H = 500 theo mốc sọ ước lượng, vì đỉnh sọ nằm dưới mũ.

Dừng chờ duyệt cổng A.
