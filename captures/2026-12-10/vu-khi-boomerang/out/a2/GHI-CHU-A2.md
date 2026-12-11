# SD-11 · Boomerang · A2 cơ chế

**Người dùng đã duyệt cổng A ngày 2026-12-11, gồm vũ khí, hiệu ứng bắn, nổ, Pow và tay T1 sửa theo MB-18 P2.** Đây là tờ concept ghép bằng Pillow.

| Tờ | Nội dung duyệt |
| --- | --- |
| [Đạn](boomerang-dan.png) | Thường, +ST, +1, +2, ×3 và Pow. Có khung Bến Mây 640×360 ở tỉ lệ thật, cùng hình bóng phóng ×3. |
| [Nổ và hố](boomerang-no-ho.png) | Bốn pha cho mỗi dạng và một hố chung trên Bến Mây. |
| [Nhịp Pow](boomerang-pow.png) | Rút, bung cánh, nhả, bay, chạm, hố. Hai dạng được đặt cùng thước ở nhịp nhả. |
| [Dáng và mốc P2](boomerang-vu-khi.png) | Dáng nguồn để đặt thẳng trong ô, điểm nắm, điểm phóng và đề xuất đeo sau lưng. |

## Số đo trên tờ

- Dùng H = 33 px ở lưới 960×540 theo A1. Cạnh dài nhất trước khi xoay là 24,42 px cho Thường (0,74 H) và 26,07 px cho Pow khi bay (0,79 H). Pow khi cầm dùng 20,856 px (0,632 H).
- Ở 640×360, quét 360 góc bước 1° trên alpha ≥ 128. Cạnh ngắn nhất của hộp bao thân đạn là **15 px** cho Thường và **16 px** cho Pow. Giữ viền tối từ nguồn A1. Ba thân đạn ×3 có các khoảng dọc tách nhau trên khung thật.
- Đề xuất xoay thuận chiều kim đồng hồ khi bay sang phải, lật chiều khi bay sang trái. Thường khoảng 2 vòng/s, Pow khoảng 4 vòng/s. Vòng vàng +ST và quầng Pow đứng yên theo hệ trục màn hình. +1/+2 là các phát cách 1 s theo đồng hồ hiện hành. ×3 là ba nhánh đồng thời, lệch ±6° theo luật hiện hành. Các đường cung trên tờ để minh họa.
- Dáng cầm dùng trực tiếp bản ghép T1 trong tờ concept P2 của Phi công: Thường 80°, Pow −27°. Bung trong 0,2–0,3 s ngay trước ngực, rồi nhả từ (31, −17) tính từ chân hướng phải. Chấm xanh ở khung nhả là tâm phóng và vật ném được đặt tiến ra sau khi rời tay để dễ đọc cả hai dạng.
- Nổ Thường dùng pháo hoa hồng nhỏ. Nổ Pow giữ lõi trắng-vàng trong nhịp chớp đầu 0,10–0,25 s rồi tỏa tia hồng-vàng. Một hố bán kính 24 px cho cả hai dạng, với thước sát thương 82 px tại lưới 960×540. Tỉ lệ theo `crater` trong brief và `BLAST_RADIUS` trong luật hiện hành.

## Số liệu chuyển cho Claude khi tích hợp

| Trường | Mức đề xuất trong brief |
| --- | --- |
| `attributes` | Công 145, Thủ 25, Nhanh 145, May 145 |
| `damage` | 230 |
| `angles` | 20–65° |
| `crater` | Khoảng 24 cho Thường và Pow |
| `shots`, `pierce` | 1 và 0 |
| `pow` | Khoảng 1,4 |

Nguồn số Boomerang và tiêu chí duyệt nằm trong [brief](../../BRIEF.md). Số đạn và góc xòe trên tờ ×3 minh họa đạo cụ, còn Pow sử dụng một viên.

## Sửa tay theo concept MB-18 P2

Bản A2 đầu dùng khung ném nháp của vòng 2b. Tờ sửa lấy trực tiếp cách ghép vai, khuỷu, cổ tay và nắm tay từ concept P2 đã duyệt. Vai đến tâm nắm dài 0,45 H, cẳng tay gập về ngực, tay gần giữ đầu một cánh. Tờ dáng đặt hai hướng đối diện để dễ rà điểm nắm; tờ nhịp Pow dùng cùng khung tay ở nhịp rút, bung và nhả. Người dùng đã duyệt bản sửa tay. [Concept vật ném T1](../../../mb18-tay-ngan/out/a-p2/02-vat-nem-t1.png)

Kiểm lại bằng mặt nạ đầu P2 trên ảnh ghép: 12/12 ca chồng 0 px (Thường và Pow, hai hướng, ở 960, 640 và ×4). Vòng 2b sẽ kiểm riêng trên bản ingame.

Chạy `python3 dung-to.py --tay` từ thư mục này để dựng lại hai tờ có tay. Các PNG đạn và nổ/hố giữ nguyên bản đã trình.

[Tờ ImageGen gốc](nguon-no-a2.png) · [Prompt đã dùng](../PROMPTS.md#đợt-1--a2-cơ-chế) · [Script dựng tờ](dung-to.py)
