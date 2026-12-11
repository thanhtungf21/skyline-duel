# SD-11 MB-14 · Cổng A Kính Lam

| Tờ | Nội dung |
| --- | --- |
| [Đầu ngang](glasses_lam-dau-ngang.png) | Một tròng chữ nhật bo, tâm tròng, cầu, điểm gọng qua tai và mốc đầu B. |
| [Đầu thẳng](glasses_lam-dau-thang.png) | Hai tròng chữ nhật bo, cầu mảnh cùng màu lam ngọc, bản lề vàng hai bên và tâm đường mắt. |
| [Phối](glasses_lam-phoi.png) | Tóc Ngắn, mũ Phi công và đầu nữ B tóc T1. Có góc quay phải, quay trái và chính diện. |
| [Biểu cảm](glasses_lam-bieu-cam.png) | Thường, chớp, buồn và khóc trên cả đầu nam và nữ B. |
| [Cỡ trận](glasses_lam-nho.png) | Bộ Phi công ghép trên nền Bến Mây, khung 960×540 và 640×360 ở tỷ lệ 1:1 và ô chi tiết ×4. |
| [Ma-nơ-canh ngang](glasses_lam-side-ma-no-canh.png) · [Ma-nơ-canh thẳng](glasses_lam-front-ma-no-canh.png) | Hai ảnh ghép đầy canvas, không nhãn. |

## Thiết kế và kiểm tra

- Ngang 1479×1464 px. Lỗ tròng 210×152 px ở ngưỡng alpha 128, viền 30 px tại trục. Tâm tròng (930, 803), cầu (1057, 795), gọng qua tai (623, 823). Mốc chuẩn là mắt (922, 790) và tai (605, 862).
- Chính diện 1705×1625 px. Lỗ mỗi tròng 209×166 px, viền 32 px tại trục. Tâm tròng (687, 892) và (1017, 892), cầu (852, 876), đầu gọng (533, 892) và (1171, 892). Tâm đường mắt chuẩn (852, 895).
- Cả hai góc dùng lam ngọc theo atlas ngang, với viền tối và ánh xanh ở mép trên. Tròng để trong suốt. Gọng ngang có bản lề vàng đinh tán, càng lam và đoạn móc nâu. Gọng nằm trên tóc mai; phần chụp tai của mũ Phi công phủ lên đoạn móc.
- Hai lượt ImageGen tích hợp trả ảnh 1261×1247 (ngang) và 1284×1225 (thẳng). Concept được vẽ lại ở kích thước chuẩn theo hai ảnh sinh và atlas cũ. Phép so RGBA xác nhận các pixel ngoài nét gọng trùng với ma-nơ-canh gốc. [Prompt và nguồn](../../PROMPTS.md#prompt-imagegen--sd-11-mb-14--kính-lam)
- Hai góc đều đạt `fit_check --over-mannequin`. Trên mặt buồn, gọng che khoảng 25% nét mày nam và 20% nét mày nữ, đo trên vùng mày đầu trọc với alpha gọng từ 128. [Kết quả fit_check](fit-check.txt)
- Tờ phối, biểu cảm và cỡ trận là ảnh ghép concept bằng lớp B hiện có. Các ô gọng cũ dùng vị trí từ atlas, kèm crop bản hiện tại. Ô đối chiếu nhỏ dùng Tròn đã duyệt và crop Tím hiện tại, khác bộ phối ở ô Tím.

## Điểm cần duyệt

1. Giữ hay chỉnh độ bo của tròng chữ nhật ở hai góc, nhất là cạnh hơi phồng và đáy hơi thu ở góc ngang.
2. Giữ hay chỉnh độ dày 30/32 px sau khi nhìn ở 640×360. Xem mắt còn dễ đọc và gọng lam ngọc đã đủ dễ phân biệt với Kính Tròn và Kính Tím hiện tại.
3. Giữ hay chỉnh điểm gọng qua tai và phần móc nâu lộ với tóc Ngắn, tóc T1 và mũ Phi công.

**Trạng thái** · Chờ duyệt Cổng A Kính Lam.
