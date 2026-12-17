# SD-11 · MB-22 · NV0e v3 theo tỉ lệ Phi công

**Bản thử lưu đối chiếu.** Người dùng chốt lại [NV0e vòng 2 cân tay](../nv0e-v2-can-tay/GHI-CHU-CONG-A.md) làm bộ nguồn.

Nguồn đo là hai ảnh Phi công **đứng chính diện** đã duyệt ở NV0c. Mốc khớp dưới áo bomber, găng và ủng có sai số. Dùng H = 500 px từ sọ đến cằm trên canvas 1200 × 1800. Trên NV0e dùng ổ đặt cổ SK1 (600, 751) và lấy độ dài thân, tay, chân riêng theo từng bản Phi công. Đế nữ vì vậy thấp hơn đế nam khoảng 49 px trên canvas. [Nguồn đo NV0c](../nv0c/GHI-CHU-CONG-A.md) · [Áo và ổ cổ SK1](../sk1/PHAN-TICH.md)

| Ảnh duyệt | Nam | Nữ |
| --- | --- | --- |
| Phi công, NV0e trước sửa, thân mới có mốc, bản ghép | [Tờ nam](so-ti-le-nam.png) | [Tờ nữ](so-ti-le-nu.png) |
| Chính diện RGBA | [Nam đủ lớp](ghep-lai-nam.png) | [Nữ đủ lớp](ghep-lai-nu.png) |
| Thân khi ẩn Tóc | [Nam ẩn Tóc](troc-khong-toc-nam.png) | [Nữ ẩn Tóc](troc-khong-toc-nu.png) |

## Đo thân và các chi

Y tăng xuống dưới. Mốc Phi công lấy từ báo cáo NV0c và kiểm lại trên ảnh. Mốc NV0e mới là điểm đặt của lưới. Dòng đầu ngón và đế dùng hàng alpha ≥128 cuối trên bản trước/sau. Các tỷ số đoạn chi dùng khoảng cách trong mặt ảnh qua tâm khớp, vì thế khác lấy hiệu y.

| Mốc y | Phi công nam | NV0e nam trước → sau | Phi công nữ | NV0e nữ trước → sau |
| --- | ---: | ---: | ---: | ---: |
| Vai | 793 | 810 → 793 | 793 | 806 → 793 |
| Khuỷu | 964 | 971 → 964 | 972 | 970 → 972 |
| Eo | 1037 | 1020 → 1037 | 1030 | 1021 → 1030 |
| Cổ tay | 1114 | 1109 → 1114 | 1124 | 1124 → 1124 |
| Đầu ngón | ≈1232 | 1223 → 1232 ở cả hai tay | ≈1258 | 1229 → 1258 ở cả hai tay |
| Hông, ước lượng | ≈1099 | 1090 → 1099 | ≈1102 | 1091 → 1102 |
| Gối | 1297 | 1286 → 1297 | 1335 | 1294 → 1335 |
| Cổ chân | 1448 | 1442 → 1448 | 1496 | 1440 → 1496 |
| Đế nhìn thấy | 1560 | 1559 → 1560 | 1609 | 1559 → 1608 |

| Tỉ lệ | Phi công nam | NV0e v3 nam | Phi công nữ | NV0e v3 nữ |
| --- | ---: | ---: | ---: | ---: |
| Cằm tới đế | 1,72H | 1,72H | 1,82H | 1,82H |
| Vai tới eo, theo y | 0,49H | 0,49H | 0,47H | 0,47H |
| Vai → khuỷu → cổ tay | 0,65H | 0,65H | 0,67H | 0,67H |
| Cổ tay → đầu ngón | 0,24H | 0,24H | 0,27H | 0,27H |
| Hông → gối | 0,40H | 0,40H | 0,47H | 0,47H |
| Gối → cổ chân | 0,30H | 0,30H | 0,32H | 0,32H |

Vai nam mở theo trục hai mỏm vai 330 px, vai nữ 308 px. Thân áo được nới vừa đủ cho bộ đồ nền. Chiều rộng áo khoác ngoài, cổ lông và bo dày của Phi công chỉ dùng để suy khớp bên dưới. Tay nam bớt tạo góc gãy ở khuỷu. Tay nữ đưa đầu ngón xuống 29 px, đồng thời chỉnh bề ngang cẳng tay và bàn tay. Chân nữ dài thêm chủ yếu ở đùi, khoảng 30 px theo đoạn hông–gối, và khoảng 15 px ở đoạn gối–cổ chân. Thế chân rộng ra theo bản Phi công.

## Cách dựng và kiểm tra

[Phác ImageGen](phac-ngoai-hinh.png) dùng hai ảnh Phi công chính diện làm mẫu dáng và hai lớp áo NV0e làm mẫu đồ. Prompt đề nghị giữ áo nền, vẽ lại vai, tay, hông, chân theo bảng mốc của từng giới trên nền trong suốt. Bản phác làm đối chứng cho hình khối. Tệp ghép cuối dùng [lưới căn ảnh bằng Pillow](dung-theo-phi-cong.py) trên lớp Áo NV0e để bám mốc 1:1 và giữ chi tiết vải. Mỗi hàng lưới chuyển trọng số giữa thân và tay, nên cổ tay có thể dịch độc lập với eo. Mọi lớp mặt và tóc lấy từ bản NV0e đã tách.

Kiểm 1200 × 1800, ổ cổ trùng từng pixel, đầu ngón chênh hai bên 0 px, đế sai số tối đa 1 px so với ảnh Phi công. Bao ngoài và khớp dưới quần áo vẫn được rà bằng ảnh; các số ở hông là điểm đặt ước lượng.
