# SD-11 · Boomerang · A1 Chọn dáng

[Tờ duyệt](boomerang-dang.png) · [Khung 640 × 360](boomerang-640.png) · [Sáu prompt ảnh](../PROMPTS.md)

| Mẫu | Dạng thường | Dạng Pow | Nhận xét ở 20 px |
| --- | --- | --- | --- |
| A · Chữ V cổ điển | Một khuỷu vàng, hai nhánh gỗ mở về phải. 0,72 H. | Bốn cánh gấp góc ghép quanh lõi trắng-vàng. 0,79 H. | Khoảng hở chữ V và bốn cánh Pow đều rõ. |
| B · Ba cánh chữ Y | Ba nhánh thẳng gặp nhau ở một khuỷu. 0,74 H. | Bánh xe bốn thùy rộng, bốn rãnh chữ U. 0,79 H. | Đếm được ba nhánh thường và bốn thùy Pow. Cả hai đều có dáng tỏa tâm nên chuyển dạng kém rõ hơn A. |
| C · Lưỡi liềm | Một dải gỗ cong dài, đầu phải vươn cao. 0,78 H. | Ba cánh cong quanh lõi tròn thành bánh xe xoáy. 0,79 H. | Dạng Pow có ba khe rõ. Dạng thường mảnh nhất, đường cong dễ chìm khi thu nhỏ trên nền sân. |

**Khuyến nghị chọn A.** Chữ V nhận ra ngay khi nhìn hình bóng. Bốn cánh gấp góc của Pow nhắc lại khuỷu V mà vẫn tạo một hình khép quanh tâm, đọc được ở 20 px. Ở dáng cầm, cả hai nhánh thường vươn ra phía trước nắm tay và ít che mặt nhất trong ba mẫu.

Tờ duyệt có dáng riêng, thước cạnh dài nhất theo H, dáng cầm ghép từ `body_hold`, ô lớn và ô vuông 48 px giữ hướng ngang, cùng hình màu và hình bóng ở 20 px. So cả sáu dáng với `dart.png` và `grenade.png` theo cùng thước H, lấy cỡ hai món hiện hành từ `carry_size` 25 và 28. Quy đổi concept dùng H = 33 px ở khung 960 × 540 trước khi thu về 640 × 360. Khung 640 × 360 là bản ghép tĩnh trên nền Bến Mây. `dung-to.py` ghép ảnh và vẽ nhãn bằng Pillow, ảnh ImageGen gốc ở `nguon/`.

Người dùng chọn **B · Ba cánh chữ Y** ở lượt A1 ban đầu. Dạng thường là ba nhánh thẳng gặp nhau ở một khuỷu (0,74 H). Các bảng và nhận xét phía trên ghi lại vòng so sánh A, B, C trước lần sửa này.

## Sửa B Pow

- Thử ba bản ImageGen. Lấy bản thứ ba vì vành khép kín tạo ba lỗ rõ nhất ở 20 px. Ba vùng rỗng lần lượt có 23, 17 và 16 px khi nhị phân hóa alpha ở ngưỡng 128. B Thường có hình Y mở, không có lỗ kín.
- Pow mới giữ ba đầu cánh thẳng và tròn tù có sọc hồng/vàng, một đầu hướng ngang sang phải, lõi tròn trắng-vàng và viền xanh đen. Bản vẽ vẫn có mảng cam đào trên vành và ba lỗ hơi lệch cỡ so với đối xứng 120° lý tưởng.
- Đo cạnh dài nhất trên tờ duyệt bằng thước Pillow. B Pow mới chiếm 149 px khi H = 188 px, tương đương 0,79 H và dưới giới hạn 0,8 H. B Thường giữ ảnh nguồn và cỡ 0,74 H. Lưu B Pow cũ thành `nguon/b-pow-v1.png` và đặt mờ cạnh Pow mới trên tờ duyệt.
- Dùng lại `body_hold` và đưa nắm tay cùng vũ khí ra trước mặt. Kiểm bằng mặt nạ vùng đầu của ma-nơ-canh cho cả B Thường và B Pow mới cho kết quả 0 px chồng lấp ở hai cỡ ghép. Khung 640 × 360 có cả hai hướng, nhãn ngoài nhân vật và bốn vùng tay phóng ×3 từ chính khung này.
- [Tờ duyệt B](boomerang-dang.png) · [Khung B 640 × 360](boomerang-640.png) · [Prompt B Pow v2](../PROMPTS.md#b-pow-v2)

## Chốt B Pow v1

- Ngày 2026-12-10, người dùng chọn **B Pow v1 bốn thùy**. Ảnh gốc v1 được đổi tên thành `nguon/b-pow.png`. Bản v2 ba thùy bị loại, lưu tại `nguon/b-pow-v2.png` và hiện mờ với nhãn “không chọn” trên tờ duyệt. Ảnh B Thường giữ nguyên.
- Trên thước Pillow với H = 188 px, B Thường có cạnh dài nhất 139 px (0,74 H) và B Pow v1 có cạnh dài nhất 149 px (0,79 H). B Pow v1 giữ cỡ này khi cầm.
- Dáng cầm dùng `body_hold` và giữ vị trí nắm tay đưa ra trước. Kiểm mọi pixel có alpha của vũ khí với mặt nạ vùng đầu cho kết quả **0 px chồng lấp** ở cả hai hướng và hai cỡ ghép ×1, ×3, cho cả B Thường và B Pow v1.
- [Tờ duyệt B](boomerang-dang.png) · [Khung Bến Mây 640 × 360 và vùng tay ×3](boomerang-640.png)

## Dáng cầm theo sprite ma-nơ-canh

- Dựng lại từ khớp vai của `body_hold`. Bắp tay và cẳng tay dùng nguyên hai lớp sprite, xoay quanh vai và khuỷu, cùng tỉ lệ với thân. Hai đoạn tay đo khoảng 9,3 và 12,0 px ở cỡ ghép 960 × 540. Nắm tay nằm gần thân hơn dáng trước.
- Vũ khí lớn được phép nằm trước và che mặt theo tư thế cầm. Dáng mới đặt B Thường và B Pow v1 trước phần mặt gần nắm tay. Tờ duyệt và khung 640 × 360 cho thấy phần che ở cả hai hướng. Tiêu chí 0 px chồng vùng đầu ở lượt trước đã được thay thế.
- Đối chiếu với `StyleB.arm_lengths()` và `StyleB.arm_joints()`: rig giữ chiều dài hai đoạn, thay góc khuỷu theo điểm đích của nắm tay. Quy đổi trên tờ duyệt cho cùng chiều dài khi làm tròn một chữ số. Dáng trước vươn 18,4 px từ vai đến nắm tay, gần tầm 18 px mà `BattleAvatar._draw_action()` dùng khi giữ Phi Tiêu. Dáng gập mới của Boomerang còn 14,1 px, giảm khoảng 23%. Hai dáng vẫn dùng cùng khớp vai và cùng kích thước vũ khí. [Tờ đối chiếu khớp tay](doi-chieu-tay.png)

**Trạng thái** · Chờ duyệt dáng cầm và khung 640 trước khi sang A2.
