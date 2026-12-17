# SD-11 · MB-22 · NV2a · Cổng A

Đồ nền nam và nữ trên skeleton T3r đã duyệt trong SK1. Cả hai giới dùng cùng sáu dáng quay phải. Nằm chờ và hai pha bò có tay liền thân. Nằm cầm, nửa và quỳ kết thúc tại mép tay áo để chừa chỗ cho MB-19.

- [Tờ tổng quan 12 dáng](tong-quan.png)
- [Tờ thân chồng guide T3r ở 50%](chong-khung.png)
- [Tờ cỡ chơi 1× trên nền tối và sáng](co-choi.png)
- [Prompt và cách dựng](PROMPTS.md) · [Số đo từng ảnh](so-do-kiem.json)

Mỗi dáng có cặp `than-<dáng>-<giới>.png` và `ghep-<dáng>-<giới>.png`. Đã kiểm 24 PNG mở được, RGBA 1400 × 800. Bản ghép đặt nguyên đầu ngang có sẵn tại (700, 1060) trên hệ nguồn đầu, H = 300 px trong bản dựng. Tờ 1× mô phỏng theo H sọ–cằm 33/22 px ứng với 960×540 và 640×360. Bản Godot là đầu ra cổng B.

## Kiểm theo khung T3r

Góc và độ dài xương từ [SK1](../sk1/skeleton-tran.json) khớp dữ liệu [khung vẽ](../../nv2/khung/so-do-T3r.json). Mốc dựng cổ, vai, khuỷu, cổ tay, hông, gối, cổ chân và mũi giày dùng trực tiếp tọa độ JSON (lệch 0 px đối với điểm dựng). Dáng cầm và ném dùng lại vai, các khớp tay vắng mặt trong thân. Độ lệch viền được đo riêng với mặt nạ alpha ≥ 128, dùng khoảng cách theo lân cận vuông. Mặt nạ chuẩn dựng lại từ ma-nơ-canh, bỏ đầu, dừng tay ở tay áo ở ba dáng cầm và ném, bỏ vùng nối da phía trên gốc cổ ở cả hai mặt nạ. Cột hụt khi ghép tiếp tục loại vùng đầu che. Số dương ở cột sàn là khe hở.

| Dáng | Đáy thân cách sàn | Điểm tì cần rà | Vượt bao lớn nhất nam/nữ | Hụt bao thân riêng nam/nữ | Hụt bao khi ghép nam/nữ |
| --- | ---: | --- | ---: | ---: | ---: |
| Nằm chờ | 1 px | Giày xa 1 px, hai khuỷu 17–21 px, nắm nằm trước cằm | 7/7 | 12/11 | 12/8 |
| Bò A | 3 px | Giày gần 3 px, nắm xa 3–5 px, khuỷu xa 32–33 px, mũi giày xa 43 px | 7/7 | 17/17 | 15/9 |
| Bò B | 3 px | Đảo chi so với A, cùng khoảng hở | 7/7 | 17/17 | 15/9 |
| Nằm cầm | 1 px | Giày gần 1 px, giày xa 5 px | 7/7 | 19/19 | 22/22 |
| Nửa | 0 px | Gối và giày gần 0 px, gối và giày xa 3 px | 6/6 | 18/18 | 11/8 |
| Quỳ | 0 px | Gối và giày cả hai bên 0 px | 6/6 | 24/24 | 10/8 |

Cả 12 thân nằm dưới trần hitbox và đáy nằm trong 4 px so với sàn. Các điểm tì chi tiết và đường bao hụt nêu trên còn vượt giới hạn 4 px và 9 px ở một số dáng. Khung nguồn đặt khuỷu và mũi giày của pha bò cao hơn sàn. Mốc xương vẫn giữ 0° chỉnh riêng để người duyệt cân nhắc việc cập nhật dáng trước cổng B.

## Màu và chỉnh hình

| Phần | Màu chính |
| --- | --- |
| Da | `#F9BF9F`, bóng `#D98980`, nét `#6B3A2E` |
| Áo | `#FFF1D6`, nét `#86664D`, mòng két nam `#278986`, san hô nữ `#E6786F` |
| Short, váy | Nam `#245B63`, đai `#784935`, khóa `#DFAA43`; váy và quần trong nữ `#28777A`; nét mòng két `#163842` |
| Giày | Thân `#286469`, đế `#EFDAB6`, dây kem nam và san hô nữ |

Viền ngoài đặt 7 px ở mẫu vẽ. Tay nữ thon 2 px, chi xa tối một bậc. Váy ly ôm theo đùi và để lộ quần short mòng két ở dưới. Chỗ vải, khóa và huy hiệu thu gọn để giữ mảng màu ở cỡ 1×. Tờ nghiên cứu ImageGen giúp chọn mảng sáng tối. Thân giao được vẽ lại bằng đường cong bám tọa độ do tờ nghiên cứu thay hình bóng và vị trí một số khớp. Gốc cổ có phần da chồng thêm khoảng 16 px theo hướng cổ. Đầu giữ nghiêng −4° ở nằm cầm theo SK1.

Dừng cổng A để duyệt sáu dáng, hình bóng đồ nền và cách xử lý điểm tì. Cổng B của Claude sẽ dùng bản đã duyệt để ghép Godot ở hai ghế và trên dốc, rồi đo gốc cổ, mốc MB-21 và điểm phóng.
