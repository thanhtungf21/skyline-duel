# SD-11 · MB-22 · A4 · R3 · Cổng A

Bảy món dùng chung ID cho nam và nữ. Mỗi mẫu ghép trực tiếp lên NV0e V3 ở 1200 × 1800, giữ nguyên đầu, mặt, mắt, mày và thân. Tờ so cũ mới đặt ảnh FigureStage hiện hành và mẫu V3 ở cùng tỷ lệ và mốc đầu. Bản Mào Tù Trưởng hiện hành dùng thêm khoảng phía trên để lấy trọn chóp.

| Món | So cũ mới | Ghép V3 | Phối | Hộp và neo | Thu nhỏ | Chọn khi duyệt |
| --- | --- | --- | --- | --- | --- | --- |
| Tóc Vuốt xanh | [Ảnh](hair_swept/concept/so-cu-moi.png) | [Nam](hair_swept/concept/ghep-nam.png) · [Nữ](hair_swept/concept/ghep-nu.png) | [Ảnh](hair_swept/concept/phoi.png) | [Ảnh](hair_swept/concept/hop-va-neo.png) | [Ảnh](hair_swept/concept/thu-nho.png) | Độ cao của khối vuốt sang phải, tông xanh chàm và đường chân tóc đầy ở cả hai giới |
| Tóc Rối | [Ảnh](hair_tousled/concept/so-cu-moi.png) | [Nam](hair_tousled/concept/ghep-nam.png) · [Nữ](hair_tousled/concept/ghep-nu.png) | [Ảnh](hair_tousled/concept/phoi.png) | [Ảnh](hair_tousled/concept/hop-va-neo.png) | [Ảnh](hair_tousled/concept/thu-nho.png) | Năm lọn nâu đồng và độ dài lọn giữa trán |
| Kính Lam | [Ảnh](glasses_lam/concept/so-cu-moi.png) | [Nam](glasses_lam/concept/ghep-nam.png) · [Nữ](glasses_lam/concept/ghep-nu.png) | [Ảnh](glasses_lam/concept/phoi.png) | [Ảnh](glasses_lam/concept/hop-va-neo.png) | [Ảnh](glasses_lam/concept/thu-nho.png) | Gọng chữ nhật bo góc và độ trong của tròng lam |
| Kính Dạ Hội | [Ảnh](glasses_gala/concept/so-cu-moi.png) | [Nam](glasses_gala/concept/ghep-nam.png) · [Nữ](glasses_gala/concept/ghep-nu.png) | [Ảnh](glasses_gala/concept/phoi.png) | [Ảnh](glasses_gala/concept/hop-va-neo.png) | [Ảnh](glasses_gala/concept/thu-nho.png) | Gọng đỏ mận, hai mảng cánh vàng ở góc ngoài và độ trong hồng |
| Mũ Thuyền trưởng | [Ảnh](hat_captain/concept/so-cu-moi.png) | [Nam](hat_captain/concept/ghep-nam.png) · [Nữ](hat_captain/concept/ghep-nu.png) | [Năm tóc trước/sau cắt](hat_captain/concept/phoi.png) | [Ảnh](hat_captain/concept/hop-va-neo.png) | [Ảnh](hat_captain/concept/thu-nho.png) | Chóp đỏ rượu, lưỡi trai cứng và phù hiệu cánh vàng |
| Mào Tù Trưởng | [Ảnh](hat_chieftain/concept/so-cu-moi.png) | [Nam](hat_chieftain/concept/ghep-nam.png) · [Nữ](hat_chieftain/concept/ghep-nu.png) | [Năm tóc trước/sau cắt](hat_chieftain/concept/phoi.png) | [Ảnh](hat_chieftain/concept/hop-va-neo.png) | [Ảnh](hat_chieftain/concept/thu-nho.png) | Quạt lông xanh ngọc và hổ phách, viên tím giữa đai, hai dải lông nằm sau hai bên đầu |
| Mũ lưỡi trai Mây | [Ảnh](hat_cloud_cap/concept/so-cu-moi.png) | [Nam](hat_cloud_cap/concept/ghep-nam.png) · [Nữ](hat_cloud_cap/concept/ghep-nu.png) | [Năm tóc trước/sau cắt](hat_cloud_cap/concept/phoi.png) | [Ảnh](hat_cloud_cap/concept/hop-va-neo.png) | [Ảnh](hat_cloud_cap/concept/thu-nho.png) | Đám mây trắng ngà trên chóp xanh, vành cong nhô về phía phải ảnh |

## Kết quả kiểm

Các món có 0 px ngoài hộp ở cả hai giới. Cột nét ghi trung vị theo lát quét của `tools/measure_line_width.py` trên lớp nguồn. Các cặp số theo thứ tự nam / nữ.

| Món | Hình học trên alpha ≥128 | Nét trên canvas |
| --- | --- | --- |
| Tóc Vuốt xanh | Phủ kín phần sọ y200–430 theo phép đo Tóc Ngắn R2, 0 px giao hộp mắt. Dáng gáy ngắn dùng một lớp trước. | Viền 8,5 / 8 px, nét trong 6 / 6,5 px. [Số đo](hair_swept/concept/so-do.json) |
| Tóc Rối | 0 px hở sọ y200–430 và 0 px giao hộp mắt. Năm lát qua lọn rộng 56, 58, 90, 65, 60 px. Bốn lát qua khe ngoài rộng 45, 55, 46, 43 px ở cả hai giới. Các đường đo có trên tờ hộp. | Viền 9 px, nét trong 6 px ở cả hai giới. [Số đo](hair_tousled/concept/so-do.json) |
| Kính Lam | Gọng thiết kế 18 px. Thấy 100% vùng tròng mắt trên năm kiểu tóc mỗi giới, 0 px đè mí trên hoặc đáy tròng. Càng về đúng đỉnh tai V3 và nằm dưới tóc mai. | Lát ngang qua gọng 19 px, nét sáng trong 5,5 px ở cả hai giới. [Số đo](glasses_lam/concept/so-do.json) |
| Kính Dạ Hội | Gọng thiết kế 18 px. Thấy 100% vùng tròng mắt trên năm kiểu tóc mỗi giới, 0 px đè mí trên hoặc đáy tròng. Hai cánh gom thành hai mảng riêng. | Lát ngang qua gọng 19 / 21 px, nét trong 5 / 7 px. [Số đo](glasses_gala/concept/so-do.json) |
| Mũ Thuyền trưởng | Vành y450 / y438. Vành và lòng nón cùng giao 0 px hộp mắt. Tóc lộ 0 px ở mọi bộ phối sau cắt. | Viền trước 10 / 9 px, viền sau 10,5 px. Nét trong trước 6 px, sau 7 px. [Số đo](hat_captain/concept/so-do.json) |
| Mào Tù Trưởng | Viền đỉnh y48, cách mép trên hộp y45 ba pixel. Hộp bao alpha là (319, 48, 881, 572), theo dạng x đầu, y đầu, x cuối loại trừ, y cuối loại trừ. Cả hai giới dùng hộp (315, 45, 575, 710). Vành y449 / y437, 0 px giao hộp mắt ở cả hai lớp. Tóc lộ 0 px. | Viền trước 11 px, sau 8 px. Nét trong 7 px ở hai lớp. [Số đo](hat_chieftain/concept/so-do.json) |
| Mũ lưỡi trai Mây | Vành y454 / y442. Vành và lòng nón cùng giao 0 px hộp mắt. Tóc lộ 0 px ở mọi bộ phối sau cắt. | Viền 8 px ở hai lớp, nét trong trước 7 px, sau 8 px. [Số đo](hat_cloud_cap/concept/so-do.json) |

## Lớp và mặt nạ

Thứ tự ghép từ sau lên là Nón sau → Tóc sau → Áo → các lớp đầu NV0e → Kính → Tóc trước → Nón trước. Tóc Vuốt xanh và Tóc Rối có gáy ngắn nên mỗi món dùng lớp Tóc trước như Tóc Ngắn. Càng hai kính đi tới đỉnh tai dưới Tóc trước.

Mỗi mặt nạ dùng phần chóp trước alpha 255 lùi 3 px theo phép lọc của R2. Trắng giữ tóc, đen cắt tóc. Áp cùng một mặt nạ lên Tóc sau và Tóc trước. Phép so ảnh RGBA khi đội nón có tóc đã cắt với khi đội nón trên đầu trống chênh 0 px ở cả 30 phối. Kiểm thêm `female_hair_back` từ gốc NV1 hiện hành cùng tóc trước V3 trên cả ba nón nữ cũng chênh 0 px. Tờ phối tóc và kính dùng Mũ Phi công lấy trực tiếp từ PNG và gốc cổng B, đặt ngược 25 px về V3 và xác nhận khớp pixel cổng A R2.

| Nón | Mặt nạ nam | Mặt nạ nữ |
| --- | --- | --- |
| Mũ Thuyền trưởng | [PNG](hat_captain/concept/mau-mat-na-cat-toc-nam.png) | [PNG](hat_captain/concept/mau-mat-na-cat-toc-nu.png) |
| Mào Tù Trưởng | [PNG](hat_chieftain/concept/mau-mat-na-cat-toc-nam.png) | [PNG](hat_chieftain/concept/mau-mat-na-cat-toc-nu.png) |
| Mũ lưỡi trai Mây | [PNG](hat_cloud_cap/concept/mau-mat-na-cat-toc-nam.png) | [PNG](hat_cloud_cap/concept/mau-mat-na-cat-toc-nu.png) |

Ảnh hiện trạng được chụp bằng FigureStage trên Xvfb với `XDG_DATA_HOME` từ `mktemp -d`. Mẫu đề xuất ở cỡ 1/12 và 1/18 dùng nearest. [Kịch bản chụp](chup-hien-trang.gd) · [Đường vẽ](ve-phu-kien.py) · [Dựng tờ và đo](dung-concept.py) · [Prompt R3](../PROMPTS.md#r3--cổng-a)

Dừng tại cổng A và chờ duyệt theo từng dòng trong cột **Chọn khi duyệt**.
