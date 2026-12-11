# SD-11 · Cổng A · Duyệt năm dáng đá Hợp thành

## Chỉ dẫn tạo hình

Vẽ một mẫu dùng chung cho mỗi cấp. Dùng cùng ba tông xám trung tính trên cả năm viên để có thể duyệt cấp bằng đường bao, hướng vỡ và độ mài. Mỗi mẫu chừa một mặt chính đủ rộng để đặt dấu khắc sau khi duyệt dáng. Giữ viền xanh than bo nhẹ, mảng màu phẳng và một cạnh trắng bắt sáng từ trên trái.

- **C1 · Đá thô.** Khối thấp và bè, chu vi có nhiều mép mẻ nhỏ, chỉ dựng vài mặt vỡ lớn.
- **C2 · Tinh thể thô.** Kéo khối cao và nghiêng, có đỉnh tinh thể rõ, chân còn gãy.
- **C3 · Mài nửa mặt.** Bắt đầu có mặt phẳng và cạnh vát phía trên, giữ đường gãy lệch ở đáy.
- **C4 · Mài đệm.** Mặt chính rộng, viên thấp, các góc được cắt gọn và các dải vát bao quanh.
- **C5 · Mài khiên.** Đường bao rộng vai, thu về đỉnh và mũi, có mặt giữa lớn dành cho dấu khắc.

Dựng bằng PIL. Tờ trình có năm dáng ở 192, 56, 32 và 19 px, với cả nền HUD và Túi ở 19 px. Bên dưới là từng cặp Hợp thành và Cường hóa cùng cấp, rồi đến hàng Chu Tước gốc để đối chiếu. Nhãn nằm ngoài hình viên đá.

## Nguồn đối chiếu trực tiếp

- **DDTank41 · `7fcb552`.** Trong `Tank.Request/TemplateAlllist.xml`, lọc `CategoryID=11` và `Property1=1`. Các trường `TemplateID`, `Level`, `Pic` và `Property3` xác nhận bốn họ từ C1 đến C5. `Pic` lần lượt có tiền tố `zhuque`, `xuanwu`, `qinglong`, `baihu`. Nhóm C1–C4 là ID `11001–11016`; nhóm C5 là `11030–11033`. [Danh mục DDTank 4.1](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Tank.Request/TemplateAlllist.xml)
- **Gunny PC/VNG.** Đối chiếu trực quan năm ảnh `image/unfrightprop/zhuque1/icon.png` đến `zhuque5/icon.png` từ `resstagging.gn.zing.vn` dựa trên mã `Pic`. Học nhịp từ mảnh vỡ qua tinh thể vươn nhọn đến viên có mặt mài lớn. Ảnh gốc chỉ nằm ở hàng tham chiếu. [Bảng ảnh C2–C4 của VNG](https://gunny.360game.vn/tin-tuc/hang-ngay/dau-truong-dung-sy-thay-doi-gia-ve-va-giai-thuong.html) · [Bảng bốn họ C5 của VNG](https://gunnypc.vnggames.com/su-kien/phien-ban-moi-truy-tim-manh-ghep/phan-thuong-lat-bai-pb-khieu-chien-truong-ga.html)
- **gunny-online-main · `65a65c7`.** `client/src/StoneShop.java`, `NAMES` và `icon(int type)`, trỏ tới `craft-material-0`…`4` cho năm đá cường hóa. Đã đối chiếu hình trong thư mục `ref/` của brief cường hóa. Bộ năm cấp này là tham chiếu tiến trình cường hóa của dự án Java. Tờ duyệt dùng bộ Skyline Cường hóa lượt 3 ở hàng so cùng cấp. [StoneShop.java](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/StoneShop.java)

## Điểm duyệt

Dừng để duyệt năm dáng. Sau khi chốt, cả bốn họ dùng lại đúng đường bao, tỉ lệ và mặt cắt của từng cấp. Đổi bảng màu theo họ và thêm ký hiệu khắc trên mặt chính theo brief. Tờ phối màu đủ 20 viên sẽ trình duyệt riêng.
