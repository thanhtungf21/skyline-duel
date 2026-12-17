# SD-11 · MB-22 · NV0b vòng 2 — Cổng A · Chờ duyệt

Set gốc mặt B trên nhánh `dev`. Đồ nền dùng áo phông kem, huy hiệu cánh vàng, viền mòng két với nam và san hô với nữ. Hai chân dung, bốn biểu cảm nữ và hai biểu cảm nam đã duyệt được giữ từ vòng 1. Gốc cổ của đầu ngang được cập nhật trong số đo để đặt đầu lên thân trận. Kết quả và việc cần xử lý tiếp đều nằm trong thư mục này.

## Tờ duyệt

- [Set gốc nam và nữ 1920 × 1080](set-goc.png) · [Chồng S2b và đầu ngang](chong-khung.png) · [So vai với vòng 1](so-vai.png) · [Chồng atlas Phi công](chong-khung-tran.png)
- [Sảnh 960](ghep-sanh-960.png) · [Sảnh 640](ghep-sanh-640.png) · [Túi 960](ghep-tui-960.png) · [Trận 960](ghep-tran-960.png) · [Trận 640](ghep-tran-640.png)
- [Khóa phong cách](style-lock-nhan-vat-v2.md) · [Prompt](PROMPTS.md) · [Mốc nguồn](moc-nguon.json) · [Số đo sau căn](so-do-set.json) · [Script dựng](dung-to.py)

Ảnh Sảnh, Túi và Trận là ghép 2D trên ảnh màn hình hiện hành, giữ chiều cao nhân vật như vòng 1. Tờ trận dùng hai dáng quỳ chờ ở cỡ chơi. Kiểm fit Godot thuộc cổng sau.

## R1–R2 · Chính diện S2b

Δ theo px. Dương sang phải hoặc xuống dưới. Giá trị có dấu gạch chéo là Δx/Δy. T/P chỉ phía trái/phải của người xem. H = 580 px, dung sai 17,4 px. Mốc giải phẫu đọc tay từ hình, đặc biệt mỏm vai và mép cơ delta dưới tay áo. Đỉnh sọ có tóc ước lượng theo vòm. Váy che đáy quần nữ, nên ô này chưa đo được. R1 và R2 lấy từ hai lượt paintover riêng trên cùng guide, nên phần thân có chênh về đường may và mốc. R2 chưa phải bản bỏ tóc giữ nguyên từng pixel của R1. Script dùng một hệ số chung cho cả hai trục và tịnh tiến. Số liệu theo H có trong JSON.

| Mẫu | sọ | mắt | cằm | đáy cổ | eo | đáy quần | đế |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| R1 nam | +1.8 | +0.0/-2.2 | -1.1/-9.6 | -1.1/-12.9 | +36.9 | +47.4 | -14.0 |
| R1 nữ | +38.7 | +0.0/-22.0 | +0.0/-24.5 | -4.5/-16.7 | +3.9 | che | +20.6 |
| R2 nam | +6.4 | +0.0/-14.2 | +0.0/-5.1 | -1.1/-9.4 | +34.7 | +43.3 | -12.4 |
| R2 nữ | +0.7 | +0.0/-4.8 | +0.0/-1.6 | -1.2/-3.0 | +14.8 | che | -6.1 |

| Mẫu | mỏm vai T | mỏm vai P | mép delta T | mép delta P | khuỷu T | khuỷu P | cổ tay T | cổ tay P |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| R1 nam | -12.9/-22.0 | +5.0/-20.8 | +2.0/-7.0 | -12.1/-5.9 | -5.0/+9.3 | -1.8/+8.2 | -2.2/-11.4 | -3.4/-11.4 |
| R1 nữ | -15.6/-28.2 | -1.3/-27.0 | -4.1/-13.4 | -8.2/-11.2 | -9.7/-29.1 | +4.1/-26.9 | -3.1/-35.6 | -5.9/-33.4 |
| R2 nam | -8.0/-24.0 | +9.1/-21.7 | +4.5/-10.0 | -3.4/-8.9 | -4.7/+5.7 | +9.2/+8.0 | -0.8/-14.7 | +5.3/-13.6 |
| R2 nữ | -17.8/-12.5 | +15.5/-10.2 | -3.7/+1.1 | +0.2/+1.1 | -12.9/-2.3 | +15.2/-2.3 | -9.9/-11.1 | +8.7/-11.1 |

## R3–R3b · Đầu ngang

H = 732 px, dung sai 22 px. Ảnh `fit/head_side.png` và ảnh trọc vòng 1 đều có viền đầu liền. Điểm cổ là gốc đặt rig nằm trong vùng da dưới hàm. Gốc cũ là (753,7, 1064,1) ở nam và (762,5, 1074,7) ở nữ. Gốc mới (700, 1060) có alpha 253 trên cả hai đầu trọc. R3 dùng lớp tóc ImageGen trên đầu R3b, nên giữ hệ tọa độ đầu nền. Mép tóc nam còn hở một dải da mỏng ở sau đầu. Tóc nữ chồng qua vùng thái dương và gáy.

| Mẫu | sọ | mắt | cằm | cổ | tai |
| --- | ---: | ---: | ---: | ---: | ---: |
| R3 nam | -2.1 | +0.0/+0.0 | -2.1 | +0.0/+0.0 | -4.5/-11.9 |
| R3 nữ | +2.6 | +0.0/+0.0 | +2.6 | +0.0/+0.0 | +1.0/-7.6 |
| R3b nam | -2.1 | +0.0/+0.0 | -2.1 | +0.0/+0.0 | -4.5/-11.9 |
| R3b nữ | +2.6 | +0.0/+0.0 | +2.6 | +0.0/+0.0 | +1.0/-7.6 |

## R4 · Biểu cảm

Nam đủ thường, chớp, khóc và buồn. Hai ô mới dùng vùng biểu cảm từ hai lượt ImageGen áp lên đúng đầu trọc nam. Nữ giữ nguyên tờ đã duyệt.

## R5 · Dáng trận

Mỗi giới dùng đúng một ảnh đầu R3, đặt riêng theo gốc cổ và hệ số của từng dáng. Các đế khớp đường sàn atlas. Phần trăm V < 0,10 đo trên alpha ≥ 128. Váy đo theo pixel mòng két trong đa giác vùng váy, cùng phương pháp vòng 1. Atlas dùng alpha ≥ 128, nở 2 px theo lân cận vuông. Script tô đỏ vùng váy vượt ban đầu, giới hạn alpha vùng đó và đo lại. Cột toàn dáng bao gồm cả tóc, thân và giày.

| Giới | Dáng | Gần đen | Váy vượt trước → sau giới hạn alpha | Pixel vượt toàn dáng |
| --- | --- | ---: | ---: | ---: |
| Nam | Quỳ chờ | 1.888% | — | 80 |
| Nam | Bò A | 2.006% | — | 5536 |
| Nam | Bò B | 1.949% | — | 5260 |
| Nam | Nằm cầm | 2.126% | — | 94 |
| Nữ | Quỳ chờ | 0.245% | 96 → 0 | 705 |
| Nữ | Bò A | 0.252% | 776 → 0 | 7494 |
| Nữ | Bò B | 0.274% | 29 → 0 | 3493 |
| Nữ | Nằm cầm | 0.239% | 0 → 0 | 294 |

Cả tám dáng đạt tiêu chí dưới 3% gần đen. Dáng bò A nữ còn là nơi váy gốc phồng rõ nhất. Mép váy trình duyệt ở dáng này phụ thuộc vào mặt nạ atlas. Hai dáng bò vẫn có vùng toàn hình vượt biên do vị trí đầu/tóc và độ lệch thân. Bốn khung `fit/body_ground_0..2.png` và `fit/body_hold.png` hiện kèm trên tờ chồng để đối chiếu. Phép đo 2 px ở đây dùng atlas Phi công theo brief. Fit giữ tọa độ rig riêng.

## Điểm mở trước NV1

- Trên guide S2b, nhãn chung “eo · khuỷu” nằm ở y = 1035, còn tâm khuỷu trong JSON là 1017,8. Hai mốc cách nhau 17,4 px, bằng dung sai chính diện. Nên kẻ hai đường và chấm riêng mỏm vai, tâm khuỷu và cổ tay ngay trên guide. Cung delta của ma-nơ-canh có một gợn nhỏ ở chỗ nối dốc cơ thang. Tờ vẽ dùng vai tròn và một đường chuyển vai liên tục, nên cần giữ chấm giải phẫu để đọc vị trí dưới tay áo.
- Chính diện nữ có váy phủ đáy quần. Cần mốc lớp quần trong nếu muốn kiểm độc lập điểm này ở NV1.
- Mốc lệch lớn nhất của từng ảnh chính diện R1 nam đáy quần 47.4 px, R1 nữ sọ 38.7 px, R2 nam đáy quần 43.3 px, R2 nữ mỏm vai T 17.8 px.
- Dáng bò vẫn cần qua kiểm hình bóng trước khi dùng để cắt sprite. Cần sửa luôn đường rủ của váy bò A nếu muốn đạt biên bằng nét vẽ gốc.
- Đủ các ô theo danh sách. Các số đo vượt dung sai và phần hình bóng còn lệch được đánh dấu trong bảng và tờ chồng.

Dừng ở Cổng A chờ duyệt theo phạm vi chỉ ghi trong `out/nv0b-v2/`.
