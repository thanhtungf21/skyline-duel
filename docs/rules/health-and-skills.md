# Máu, thể lực, kỹ năng và đạo cụ

Thang số tham chiếu cấu trúc của Gunny: máu tính bằng hàng nghìn, thể lực là ngân sách mỗi lượt và đạo cụ tốn thể lực. Nguồn và cách diễn giải ở [kế hoạch SD-07](../plan/sd-07-items.md#tham-chiếu).

Mỗi bên bắt đầu với **1000 HP**. Ống gió có sát thương gốc **220**. Sát thương trúng thẳng còn phụ thuộc Công của người bắn và Thủ của mục tiêu. Chí mạng có tỷ lệ `0,75 × May / (800 + May)`, nhân sát thương với 1,4 và dùng luồng ngẫu nhiên tách khỏi gió. HP thấp nhất là 0.

## Thể lực

Người nhận lượt có đầy **240 thể lực**, mức thể lực gốc của nhân vật Gunny. Thể lực không cộng dồn qua lượt. Kỹ năng và đạo cụ trừ vào cùng ngân sách, và mỗi điểm đã tiêu cộng 6 [Delay](match-flow.md). Quãng đường đi giữ riêng như [luật di chuyển](match-flow.md#di-chuyển-trên-địa-hình-cố-định). Phòng tập hồi đầy sau mỗi phát.

## Kỹ năng

| Kỹ năng | Phím | Thể lực | Hiệu lực |
| --- | --- | --- | --- |
| Tăng sát thương | 1 | 100 | Nhân sát thương lên đối thủ với 1,3 cho mọi viên của phát hiện tại. Hết khi loạt đạn kết thúc. |
| Khiên | 2 | 85 | Nhân sát thương nhận với 0,5. Hết khi người bật khiên thật sự nhận lượt tiếp theo, kể cả khi lượt bị bỏ vì đóng băng. |

Mỗi kỹ năng kích hoạt một lần trong một lượt và không hoàn lại. Khi cùng áp dụng, nhân hệ số của viên, Tăng sát thương hoặc Nộ, rồi Khiên, sau đó làm tròn sát thương của từng vụ nổ.

## Đạo cụ

Cấu hình trận 1v1 cho phép bật hoặc tắt cả năm đạo cụ cho hai người. Khi tắt, luật từ chối lệnh chọn đạo cụ trước khi tính chi phí. Tăng sát thương, Khiên và Nộ vẫn dùng được. Chơi lại dùng cùng cấu hình. Phòng tập dùng công tắc kỹ năng của riêng nó.

| Đạo cụ | Phím | Thể lực | Hiệu lực |
| --- | --- | --- | --- |
| +1 | 3 | 70 | Bắn 2 lượt liên tiếp cùng góc, lực, gió. Mỗi viên 90% sát thương. |
| +2 | 4 | 130 | Bắn 3 lượt liên tiếp. Mỗi viên 60% sát thương. |
| x3 | 5 | 120 | Mỗi lượt bắn tỏa 3 tia ở −6°, 0°, +6°. Mỗi tia bên lệch tối đa ±17% vận tốc để rơi cùng chỗ với tia giữa, nên ba tia chụm từ khoảng 20° đến 70° và tách dần ngoài khoảng đó. Mỗi tia 50% sát thương. [Quỹ đạo ba tia](ballistics.md#đạn-ba-tia) |
| Băng | 6 | 150 | Đạn không gây sát thương. Đối thủ trong vùng nổ bỏ 2 lượt. 1 lần mỗi trận. |
| Bay | 7 | 150 | Đạn máy bay giấy không gây sát thương. Người bắn tới chỗ đạn đáp. Góc mở rộng 0–90°. 1 lần mỗi trận. |

- Chọn đạo cụ trong pha ngắm trừ thể lực ngay. Bỏ chọn trước khi bắn thì hoàn lại. Chọn +2 khi đang có +1 (hoặc Bay khi đang có Băng) sẽ đổi món và tính lại chi phí. Số lần dùng chỉ trừ khi bắn. Chơi lại cấp lại số lần.
- **Kết hợp:** +1 và +2 loại trừ nhau. x3 dùng kèm được +1 hoặc +2. +2 cùng x3 tốn 250, vượt ngân sách 240 nên chưa dùng được. Băng và Bay thay loại đạn, không đi cùng +1, +2, x3, Tăng sát thương hay Nộ. Khiên dùng được với mọi đạo cụ.
- **Bắn nhiều viên:** lượt bắn kế tiếp rời nòng khi mọi tia của lượt trước đã nổ hoặc ra ngoài sân. Mỗi vụ nổ tính sát thương và Nộ riêng. Có người về 0 HP thì hủy các viên còn lại và phân xử ngay. Lượt chỉ đổi khi cả loạt kết thúc.
- **Bay:** thử chỗ đáp từ điểm rơi, lùi dần về phía người bắn mỗi 2 đơn vị, tối đa 120. Chỗ hợp lệ có mặt đỡ tại hoặc dưới điểm rơi, thân nhân vật không chồng địa hình hay đối thủ. Đạn trúng đỉnh vật cản thì đứng trên đỉnh đó. Không có chỗ hợp lệ hoặc đạn ra khỏi sân thì đứng nguyên.
- **Băng:** đối thủ có thân trong vùng nổ bị đóng băng 2 lượt. Mỗi lượt bị bỏ vẫn tăng số lượt và đổi gió. Người đang bị băng nhận vụ nổ có sát thương thì chịu đủ sát thương rồi tan băng. Sau khi tan, người đó miễn nhiễm Băng đến hết lượt kế tiếp của đối thủ. Băng không tác động lên người bắn.
- Phòng tập chỉ có +1, +2, x3, dùng được khi công tắc kỹ năng bật. Một loạt nhiều viên tính là một phát và tối đa một lần trúng.

## Nộ

Trong 1v1, mỗi người bắt đầu với 0 Nộ. Cứ 4 HP thực mất do đạn của đối thủ cộng 1 điểm Nộ, tính theo từng vụ nổ, tối đa 100. [Bỏ lượt](match-flow.md#bỏ-lượt-và-hết-giờ) chủ động cộng 20 Nộ. Khoảng 2 phát trúng thẳng làm đầy thanh. Khiên làm giảm cả sát thương nhận và Nộ thu được. Tự bắn trúng mình không sinh Nộ.

Khi đầy thanh, dùng nút **Nộ** hoặc phím **Q** trong lúc ngắm để bật hoặc hủy Nộ. Phát bắn đã bật Nộ tiêu hết thanh ngay khi rời nòng, kể cả nếu trượt. Ống gió nhân sát thương lên đối thủ với 1,2. Chín mẫu cơ bản dùng [hệ số Pow riêng](../plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận). Sấm Sét và Giỏ Đồ có Pow ba tia. Sấm Sét xuyên một phần giáp khi bật Pow. Nộ dùng được cùng Khiên, +1, +2, x3. Mỗi phát chỉ chọn một trong Nộ hoặc Tăng sát thương. Chơi lại đặt cả hai thanh về 0. Phòng tập không có Nộ.

Các số trên là thông số thử. Đo thời lượng trận và tần suất dùng từng món ở mốc chơi thử 2, với một ván bật và một ván tắt đạo cụ.
