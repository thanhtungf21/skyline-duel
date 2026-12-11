# SD-11 · Lu Gạch A2 · Dáng A, lu tròn

**Chờ duyệt A2.** Bắn thường rút một viên gạch từ lu và ném một tay. Khi Pow, nhân vật gỡ lu khỏi lưng, đỡ lu trước ngực bằng hai tay rồi ném cả lu thành một đạn. Gạch và mảnh gốm văng ra ở hiệu ứng va chạm. [Brief A2](../../../BRIEF-A2-LU-GACH.md)

| Tờ duyệt | Nội dung |
| --- | --- |
| [Vũ khí và tư thế P2](lu-gach-vu-khi.png) | Dáng riêng, đeo lưng, cầm gạch và ôm lu. Hai hướng, mốc tiếp xúc và khung 960×540, 640×360. |
| [Đạn và vệt bay](lu-gach-dan.png) | Thường, +ST, +1, +2, ×3 và Pow. Hai khung 640×360 gồm chuyển động thường và giảm chuyển động. |
| [Va chạm và hố](lu-gach-no-ho.png) | Chớp, mảnh, bụi, khói tan và hố trên nền Bến Mây render bằng Godot. |
| [Nhịp thao tác](lu-gach-pow.png) | Rút hoặc gỡ, giữ lực, nhả, bay, chạm, hố và đeo lại. Hai dạng cùng mốc nhả. |

## Điểm cầm và nhịp

- **Khung P2.** Bắp tay 0,20 H, cẳng tay 0,18 H. Vật cầm giữ góc 0°, thước bên cạnh đổi theo góc ngắm. Tâm nắm gần (18,16; −8,10), tay xa đỡ ở (13,10; −5,20), neo đeo (−13; −12), điểm nhả (31; −17), tính từ chân ở hệ 960×540. Khi quay trái đổi dấu X. Giữ độ cao lu ở A1, dịch mốc tiếp xúc ngang từ 22% sang 30% chiều rộng sprite để điểm nhả nằm ngoài hình lu. Hai nắm tay nằm ở lớp trước lu.
- **Mốc trên sprite đã cắt**, đơn vị px đo từ góc trái trên. Lu đeo 884×1076, neo đeo (539; 732). Gạch 1166×802, điểm nắm (396; 561). Lu Pow 884×1092, điểm nắm gần (265; 732), điểm đỡ khoảng (48; 857). Cả hai đạn xoay quanh giữa sprite. Lu cầm và lu bay dài 25,41 px ở hệ 960×540. Gạch cầm dài 9,9 px, gạch bay dài 15 px để giữ độ đọc.
- **Động tác.** Thường rút gạch khoảng 0,16 s. Pow gỡ lu khoảng 0,12 s, rung và nóng lên trong 0,25 s. Giữ lực theo người chơi, nhả tại t₀. Thời gian bay tùy quỹ đạo. Các mốc động tác là nhịp hình đề xuất, thời điểm phóng vẫn theo luật.
- **Khi bay.** Đề xuất gạch 2 vòng/s, lu 1 vòng/s. Bay sang phải xoay theo chiều kim đồng hồ, bay sang trái đảo chiều. +ST có vòng vàng đứng theo màn hình. +1/+2 nhả lần lượt cách 1 s. ×3 tỏa −6°/0°/+6° và đọc thành ba viên sau đoạn tách. Giảm chuyển động thì sprite bỏ tự xoay, bám tiếp tuyến đường bay và rút vệt ngắn. Kiểm 360 góc ở 640×360 cho thấy cạnh dài nhất luôn đạt ít nhất 9 px với gạch và 16 px với lu, tính trên vùng alpha từ 50%.
- **Khi chạm.** Thường chớp cam, vụn gạch rồi bụi đất nung trong khoảng 0,46 s. Pow chớp lõi vàng trắng, gốm vỡ và ba viên gạch nóng văng ra, bụi tan trong khoảng 0,60 s. Vòng hố 32 px và vùng sát thương 82 px của mỗi ca đều lấy từ một sự kiện va chạm. Với điểm chạm (196; 549), chân mục tiêu (211; 549) hạ 11,14 px xuống nền đỡ kế tiếp ở cả hai ca. Sát thương vụ nổ tính trước bước rơi. Nếu phía dưới hết nền đỡ thì luật tính rơi khỏi sân. [Dữ liệu ca đo](nguon/ben-may.json) · [Luật rơi](../../../../../../battle/match_rules.gd#L1111)

### Vùng đầu giao với sprite

Mỗi ô là phải/trái, đơn vị px². Dùng mặt nạ đầu MB-17, tính cả viền khử răng cưa. Khi đeo, số đo là giao của hình bao với mặt nạ, bao được vẽ ở sau nhân vật.

| Cỡ | Đeo lưng | Cầm gạch | Ôm lu Pow |
| --- | ---: | ---: | ---: |
| 960×540 | 23 / 23 | 0 / 0 | 68 / 68 |
| 640×360 | 12 / 12 | 0 / 0 | 29 / 29 |
| ×4 | 382 / 382 | 0 / 0 | 1.044 / 1.044 |

## Số liệu trước và sau

| Trường | Trước A2 | Sau A2 |
| --- | ---: | ---: |
| Công / Thủ / Nhanh / May | 198 / 143 / 33 / 44 | 198 / 143 / 33 / 44 |
| Góc | 20–75° | 20–75° |
| Sát thương gốc | 220 | 220 |
| Hệ số Pow | 1,38 | 1,38 |
| Viên Pow / độ xòe Pow | 1 / 0° | 1 / 0° |
| Xuyên giáp | 0 | 0 |
| Bán kính hố thường / Pow | 32 / 32 | 32 / 32 |
| Bán kính sát thương thường / Pow | 82 / 82 | 82 / 82 |

Lu Gạch dùng hệ số hố Pow mặc định 1 và một lần va chạm. Giữ bảng hiện tại. Hệ số +ST cộng theo công thức hiện có. [Catalog](../../../../../../equipment/catalog.json#L55) · [Hệ số sát thương](../../../../../../battle/match_rules.gd#L488) · [Bán kính](../../../../../../battle/match_rules.gd#L1014)

## Điểm duyệt

1. Vị trí ôm lu và hai nắm tay. Đề xuất giữ độ cao hiện tại và dùng mốc tiếp xúc ngang mới.
2. Nhịp xoay gạch 2 vòng/s, lu 1 vòng/s và rung Pow 0,25 s. Đề xuất giữ các mốc đang trình.
3. Độ sáng chớp vàng trắng và độ nóng của bụi Pow so với phát thường.

Tờ duyệt là ảnh ghép Pillow. Godot render riêng nền Bến Mây và ca khoét hố. Chạy `python3 dung-to.py` trong thư mục A2 để dựng lại bốn tờ. [Prompt ImageGen](../../PROMPTS.md#a2-lu-gạch--hiệu-ứng-va-chạm) · [Kịch bản lấy nền và hố Godot](chup-nen.gd)
