# MB-13 · Cổng A · Tay cầm theo góc (R1)

Ảnh: `concept/sd11-tay-cam-goc.png`, dựng bằng `tools/captures/sd11_tay_cam_goc.gd`. Cảnh này chỉ dùng để xem trước, game chưa đổi gì. Thân Phi công B được phóng 2,6 lần. Chấm đỏ là vai, vòng vàng là điểm phóng đạn, chấm xanh là chỗ nắm tay.

## Phát hiện khi dựng

Với R1, vũ khí xoay quanh nắm tay, nên **khoảng vai → nắm tay gần như không đổi theo góc**. Kéo giãn tay chỉ cần thiết khi vũ khí xoay quanh đầu nòng cố định, vì khi đó vai → chuôi đổi từ 13 lên 31 đơn vị.

Hệ quả là hai mảnh tay đã duyệt (`UPPER_ARM`, `FOREARM`) giữ nguyên độ dài, chỉ gập ở khuỷu (IK hai đoạn cứng). Tay không giãn ở mọi góc, và **không cần vẽ thêm ảnh tay nào**. Các hàng A, B1 và B2 trong ảnh đều vẽ theo cách này.

## Các hàng trong ảnh

| Hàng | Nắm tay | Kết quả |
| --- | --- | --- |
| Nay | Vũ khí xoay quanh điểm phóng cố định `(31, −17)` | Tay duỗi dài, nòng cắm xuống đất từ 60° |
| A | Dưới cằm, cách vai 18, tay nâng 24° → 45° | **Loại.** Từ 45° vũ khí chui ra sau cái đầu to, tới 90° gần như không thấy |
| B1 | Trước cằm, cách vai 20,5, tay 8° → 0° | Vũ khí luôn ở trước mặt. Ở 78–90° đuôi Pháo chạm đất |
| B2 | Trước cằm, cách vai 20,5, tay 14° → 8° | Như B1, đuôi Pháo cao hơn một chút. **Đề xuất** |

Hai hàng cuối là Lựu Đạn và Sấm Sét theo B1, để kiểm một cấu hình tay dùng chung cho ba vũ khí. Lựu Đạn chạm cằm nhẹ ở 78–90° vì chuôi nằm xa trục nòng (5,9 đơn vị).

## Điểm phóng theo R1 (Pháo, cấu hình B2, đơn vị trận, gốc ở chân)

| Góc | 0° | 15° | 30° | 45° | 60° | 78° | 90° |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Nắm tay | (23,4; −10,7) | (23,5; −10,4) | (23,5; −10,0) | (23,6; −9,7) | (23,7; −9,3) | (23,8; −8,9) | (23,8; −8,6) |
| Điểm phóng | (39,6; −13,9) | (38,3; −17,6) | (36,0; −20,9) | (32,8; −23,4) | (29,0; −24,9) | (24,0; −25,4) | (20,6; −24,8) |
| Lệch so với `(31, −17)` | 9,1 | 7,3 | 6,3 | 6,6 | 8,2 | 10,9 | 13,0 |

Điểm phóng = nắm tay + vectơ nắm tay → đầu nòng của từng vũ khí, xoay theo góc ngắm. Vectơ này lấy từ ảnh vũ khí: Pháo `(16,2; −3,2)`, Lựu Đạn `(12,6; −5,9)`, Sấm Sét `(16,2; −2,4)`. Khi tích hợp, luật đọc vectơ này từ dữ liệu `combat` của vũ khí. Một công cụ sinh vectơ từ ảnh, không nhập tay.

## Cần người dùng chốt

1. **Cách làm tay.** Tay cũ gập ở khuỷu, giữ nguyên độ dài (đề xuất), hay vẫn vẽ bốn ảnh tay 0°, 30°, 60°, 90° như brief gốc? Với tay gập, MB-5 và MB-7 không phải vẽ thêm ảnh tay cho mỗi áo (khoảng 3 thay vì 6 ảnh thân). Bốn ảnh vẽ tay chỉ đẹp hơn ở phần co ngắn và nếp tay áo.
2. **Cấu hình nắm tay.** B2 (đề xuất), B1, hay chỉnh số khác?
3. **Điểm phóng dời tới 13 đơn vị** so với hiện tại (nhiều nhất ở 90°). Quỹ đạo mẫu SD-12 cần kiểm lại khi tích hợp. Chấp nhận được không?
4. **Lựu Đạn chạm cằm ở 78–90°.** Để nguyên (góc tối đa của Lựu Đạn là 78°), hay đưa nắm tay riêng của vũ khí này ra xa hơn?

Sau khi chốt, bước tiếp là cổng B: chụp cỡ trận 960×540 và 640×360 cả hai hướng, kèm một dải ngắm liên tục 15° → 78°.
