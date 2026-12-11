# SD-11 · Búa Minotaur · A2 Cơ chế dáng A

**Chờ duyệt A2.** Búa chiến đầu bò là vũ khí ném đặc biệt nhận qua quay rương. Phát thường ném búa xoay, Pow hóa thành một đầu bò lửa bám hướng bay và khoét hố nhỏ hơn. [Brief A2](../../../BRIEF-A2-MINOTAUR.md) · [Dáng A đã chọn](../a1/DUYET.md)

| Tờ duyệt | Nội dung |
| --- | --- |
| [Vũ khí và mốc P2](minotaur-vu-khi.png) | Dáng riêng, đeo lưng, vừa rút, cầm thường và Pow. Hai hướng, cỡ 960×540 và 640×360, vùng che đầu phóng ×4. |
| [Đạn và vệt bay](minotaur-dan.png) | Thường, +ST, +1, +2, ×3, Pow và mẫu chém tím. Hai khung 640×360 cho chuyển động thường và giảm chuyển động. |
| [Nổ và hố](minotaur-no-ho.png) | Bốn pha nổ, hố, vùng sát thương, điểm tựa của nhân vật và đối chiếu nổ Sấm Sét trên Bến Mây. |
| [Nhịp ném và Pow](minotaur-pow.png) | Hai chuỗi đặt chung khung nhả để so búa với đầu bò lửa. |

## Dáng cầm, động tác và đạn

- Dùng nguyên hình A1, dài 0,76 H khi thường và 0,80 H khi Pow. H = 33 px ở lưới 960×540. Khoen da ở (−13; −13), trục đeo nghiêng 12° so với phương dọc. Cán vừa khỏi khoen nghiêng 27° xuống trước ngực. Vào dáng giữ lực, búa và Pow nằm ngang ở tâm nắm (18,16; −8,10). Điểm nhả (38; −17) tính từ chân, hướng phải. Hướng trái đổi dấu X. Góc 25° và 65° trên tờ là số ở thước ngắm.
- Tâm nắm trên hình A1 đã cắt là (376; 573) trên búa 1565×909 và (507; 554) trên Pow 1636×852. Các mốc cổ tay trong khung vung và giơ cao dùng cùng chiều dài bắp tay 0,20 H và cẳng tay 0,18 H của P2. Khung chuyển động ghép bằng Pillow trên ma-nơ-canh Phi công.
- Đề xuất rút 0,14 s, vung qua vai 0,12 s, giữ lực theo người chơi và nhả ở t₀. Với Pow, giơ cao 0,12 s, búa tan thành năng lượng trong 0,25 s, vệt chém tím hiện 0,12 s từ lúc nhả. Thời gian bay theo quỹ đạo. Nhịp kể trên là nhịp hình để duyệt.
- Búa xoay quanh tâm khoảng 2 vòng/s. Sang phải xoay thuận chiều kim đồng hồ, sang trái đảo chiều. Vòng vàng +ST giữ hướng theo màn hình. +1/+2 nhả nối tiếp cách 1 s. ×3 tỏa ba nhánh −6°/0°/+6°, ba hình tách nhau tại lát cắt trên tờ. Pow một đạn, hệ số khoảng 1,5, góc xòe 0°. Đầu bò và đuôi lửa cùng bám tiếp tuyến. Giảm chuyển động thì búa bỏ tự xoay và vệt bay ngắn lại.
- Ở 640×360, quét 360 góc theo bước 1° trên alpha ≥ 50%. Cạnh ngắn nhất của hộp bao thân đạn là **10 px thường, 8 px Pow**, tính riêng phần sprite có viền.

### Vùng đầu giao với vũ khí

Đơn vị px². Mỗi cặp là hướng phải / trái. Số đo gồm viền khử răng cưa. Với dáng đeo, giao hình đo trước khi đầu che vũ khí phía sau.

| Lưới | Đeo lưng | Vừa rút | Cầm thường | Cầm Pow |
| --- | ---: | ---: | ---: | ---: |
| 960×540 | 79 / 79 | 4 / 4 | 0 / 0 | 7 / 7 |
| 640×360 | 36 / 36 | 2 / 2 | 0 / 0 | 4 / 4 |
| ×4 | 1.226 / 1.226 | 68 / 68 | 1 / 1 | 51 / 51 |

## Nổ, hố và điểm tựa

- Thường chớp tím nhạt, văng mảnh sắt, bụi tím xám rồi tan trong khoảng 0,46 s. Pow giữ lõi trắng-vàng trong khoảng 0,20 s tới trước khung tia 0,24 s, sau đó tỏa tia tím-hồng và tan khoảng 0,58 s. Cả hai dùng một sự kiện va chạm với bán kính sát thương 82 px. Hố Pow thu theo `pow_crater` 0,8, từ 20 xuống 16 px. Mảnh và tia chỉ là lớp hình.
- Mẫu Godot dùng điểm chạm (196; 549) và chân mục tiêu (200; 549). Chân hạ 8,72 px với thường, 14,87 px với Sấm Sét. Pow còn nền đỡ ở mép hố nên chân giữ ở y = 549. Luật xử lý sát thương trước khi tìm nền bên dưới. Nếu không còn nền đỡ thì mục tiêu rơi khỏi sân. [Số đo từ ca Godot](nguon/ben-may.json) · [Luật sát thương, khoét hố và rơi](../../../../../../battle/match_rules.gd#L1026)

## Số liệu trước và sau A2

Búa Minotaur là món mới. Cột sau A2 là thông số đã chốt cho concept. Sấm Sét và Lựu Đạn lấy từ catalog hiện tại. Boomerang lấy theo bản A2 đang chờ duyệt.

| Trường | Minotaur trước A2 | Minotaur sau A2 | Sấm Sét | Lựu Đạn | Boomerang A2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Công / Thủ / Nhanh / May | Món mới | 25 / 145 / 145 / 145 | 33 / 44 / 66 / 275 | 44 / 275 / 33 / 66 | 145 / 25 / 145 / 145 |
| `damage` | — | 230 | 220 | 220 | 230 |
| `angles` | — | 15–65° | 20–65° | 45–78° | 20–65° |
| `crater` thường / hố Pow | — | 20 / 16 | 24 / 16,8 | 47 / 56,4 | ≈24 / ≈24 |
| `shots` khi Pow | — | 1 | 3 | 1 | 1 |
| `pow` | — | ≈1,5 | 1,49 | 1,5 | ≈1,4 |
| `pierce` | — | 0 | 0,65 | 0 | 0 |
| Delay P8 tham chiếu | — | 5 | 4 | 2 | 5 |

Minotaur dùng Template **7037** (thuộc tính mẫu SUPER, P7 sát thương 230, P8 Delay 5), BallList **661/671** (Power 1/1,6, Radii 55/45) và số đã chốt trong brief. Hệ số 0,8 dùng trường `pow_crater` hiện có. Delay 5 là mốc thiết kế theo P8. Skyline hiện tính `turn_delay` từ Công, Nhanh và thể lực đã tiêu. [Bảng tham chiếu DDTank, hàng 19](../../../../../../docs/design/vu-khi-gunny.md) · [Catalog Skyline](../../../../../../equipment/catalog.json) · [Boomerang A2](../../../../vu-khi-boomerang/out/a2/GHI-CHU-A2.md) · [Công thức Delay Skyline](../../../../../../battle/match_rules.gd#L1265)

## Điểm cần chọn

1. Duyệt nhịp vung, 0,25 s hóa năng lượng và vệt chém tím 0,12 s, hoặc chỉ rõ nhịp muốn sửa.
2. Duyệt cỡ đạn 640×360, độ nổi của lõi và tia Pow, cùng tương quan hố 20 / 16 px với Sấm Sét.
3. Chọn Minotaur có vào danh sách demo hay không. Khi tới tích hợp, chọn rương và tỉ lệ rơi.

Tờ ghép bằng Pillow. ImageGen cung cấp hai bộ bốn khung nổ. Godot chỉ dùng để lấy nền, đối chiếu Sấm Sét và đo ba ca hố bằng luật hiện có. Dựng lại bằng `python3 dung-to.py` trong thư mục này. [Prompt ảnh](../../PROMPTS.md#a2-búa-minotaur--hiệu-ứng-va-chạm) · [Script lấy nền](chup-nen.gd)

**Dừng ở A2, chờ duyệt.**
