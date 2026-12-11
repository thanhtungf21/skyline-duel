# SD-11 MB-14 · Cổng A Kính Dạ Hội

Kính Dạ Hội (`glasses_gala`) là thiết kế mắt mèo thay Kính Tím. Gọng đỏ mận `#8c1f3f` có viền vàng mảnh sát lỗ tròng, cánh hất ra ngoài và góc trong bo thấp về phía mũi. Mỗi cánh có một viên đá hồng nhạt 26 px, một chấm sáng trắng và một bản lề vàng. Cầu kính vàng ngắn và tròng trong suốt.

| Tờ | Nội dung |
| --- | --- |
| [Đầu ngang](glasses_gala-dau-ngang.png) | Kính Tím hiện tại và Kính Dạ Hội trên đầu chuẩn, kèm mốc mắt, tai, cầu, tâm tròng và đá đầu cánh. |
| [Đầu thẳng](glasses_gala-dau-thang.png) | Hai tròng, cầu kính, hai đầu cánh và mốc tâm đường mắt. |
| [Phối](glasses_gala-phoi.png) | Tóc Ngắn, mũ Phi công và đầu nữ tóc T1 ở góc quay phải, quay trái và chính diện. |
| [Biểu cảm](glasses_gala-bieu-cam.png) | Thường, chớp, buồn và khóc trên đầu nam và nữ B, cùng kính hiện tại để đối chiếu. |
| [Cỡ trận](glasses_gala-nho.png) | Bộ Phi công trên nền Bến Mây. Có khung 960×540 và 640×360 ở tỷ lệ 1:1, kèm ô chi tiết ×4 và đối chiếu Tròn, Lam, Dạ Hội cùng bộ phối. |
| [Ma-nơ-canh ngang](glasses_gala-side-ma-no-canh.png) · [Ma-nơ-canh thẳng](glasses_gala-front-ma-no-canh.png) | Hai ảnh ghép đầy canvas, không nhãn. |

## Kích thước và độ khớp

- Ngang 1479×1464. Lỗ tròng đo 206×140 px ở ngưỡng alpha 128. Gọng dày 30 px ở hai mép trên và dưới qua tâm (930, 803). Cầu tại (1057, 795), gọng qua tai (623, 823), đá đầu cánh (785, 760). Mắt và tai chuẩn lần lượt ở (922, 790) và (605, 862). Góc này chỉ thấy tròng gần.
- Chính diện 1705×1625. Lỗ mỗi tròng 222×151 px. Gọng dày 32 px ở hai mép trên và dưới qua tâm (687, 892) và (1017, 892). Cầu tại (852, 880), tâm đường mắt (852, 895), hai viên đá ở (573, 845) và (1131, 845). Đầu cánh nằm dưới đường mày. Bề dày tăng cục bộ ở cánh và chân cầu kính để chứa chi tiết.
- Hai góc đạt `fit_check --over-mannequin`. Kiểm pixel với alpha gọng từ 128 cho thấy mặt buồn giữ trọn nét mày ở cả hai đầu B. Tờ phối cho thấy càng kính nằm trên tóc mai và phần chụp tai Phi công phủ đoạn móc. [Kết quả fit_check](fit-check.txt)
- Ảnh ImageGen ngang 1261×1247 và chính diện 1284×1225 đều nhỏ hơn canvas. Concept được vẽ lại ở kích thước chuẩn theo dáng và chi tiết của hai ảnh sinh. Atlas Tím dùng để tham chiếu tư thế và cỡ, đồng thời dựng cột đối chiếu bản hiện tại. Kiểm RGBA xác nhận các pixel ngoài nét gọng trùng với ma-nơ-canh gốc. Tờ phối, biểu cảm và cỡ trận là ảnh ghép concept từ các lớp B hiện có. [Prompt thực tế và ảnh nguồn](../../PROMPTS.md#prompt-imagegen--sd-11-mb-14--kính-dạ-hội-glasses_gala-thay-kính-tím)

## Độ đọc ở 640×360

- Mắt vẫn đọc được qua tròng. Đá 26 px chỉ còn là một chấm hồng mờ dưới một pixel ở bản ghép cỡ trận. Chấm sáng trắng hòa vào viên đá. Nếu muốn chấm hồng hiện rõ hơn, đề xuất thử đá 34–36 px. Kích thước hiện tại dành cho bản trình duyệt.
- Kính Lam dễ phân biệt nhất nhờ viền lam ngọc và dáng hộp. Tròn nhận ra qua gọng vàng đồng và vòng tròng. Dạ Hội nhận ra chủ yếu qua dải đỏ mận và dáng cánh ở mép trên. Ở 640×360 dáng cánh và viền vàng khó đọc hơn màu gọng, nhất là dưới vành Phi công.

## Điểm cần duyệt

1. Dáng cánh mắt mèo, độ bo phía mũi và gọng đỏ mận viền vàng ở hai góc.
2. Độ đọc của gọng ở 640×360 và chọn giữ đá 26 px hay thử 34–36 px.
3. Điểm càng qua tai và phần lộ dưới tóc Ngắn, tóc T1, mũ Phi công.

**Trạng thái** · Chờ duyệt Cổng A.
