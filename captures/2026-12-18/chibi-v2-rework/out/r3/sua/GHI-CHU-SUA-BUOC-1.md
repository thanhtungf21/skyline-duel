# SD-11 · MB-22 · A4 · R3 · Sửa bước 1

Cả bảy món R3 cổng A chưa được duyệt. Đợt sửa làm từng cặp. Bước 1 gồm Tóc Vuốt xanh và Mũ Thuyền trưởng. Mỗi món đi qua ba bước:

1. Duyệt hướng sửa trong ghi chú này. Ghi thêm nhận xét riêng của bạn vào cuối tệp.
2. Codex vẽ lại theo hướng đã duyệt và trình lại cổng A.
3. Duyệt bản vẽ lại, rồi mới chuyển sang cặp kế tiếp.

Ảnh trong thư mục này chỉ khoanh lỗi trên bản R3 và ghép thử quy tắc cắt tóc. Ảnh không chứa nét vẽ mới. [Script](buoc-1.py)

## Tóc Vuốt xanh

![Lỗi Tóc Vuốt xanh](toc-vuot-xanh-loi.png)

| Số | Lỗi | Hướng sửa |
| --- | --- | --- |
| 1 | Chân tóc chạy thành một đường ngang thẳng trên trán, nhìn như mũ bảo hiểm. Bản nữ lộ rõ nhất. | Thay đường ngang bằng ba hoặc bốn mái nhọn rủ xuống trán, so le nhau. Giữ khe chẻ lệch như bản hiện hành. Đầu mái dừng trên mốc mày y471 với nam và y449 với nữ, không chạm hộp mắt. |
| 2 | Mất các chóp vuốt nhọn hất lên, chỉ còn một khối tròn mềm. | Lấy lại ba hoặc bốn chóp nhọn hất lên và sang phải. Đỉnh cao hơn bản R3 và đường viền răng cưa rõ. Kiểm dáng chóp vẫn đọc được ở cỡ 1/18. |
| 3 | Màu sáng hơn bản hiện hành: #39578b so với #2c3b6e. | Dùng xanh chàm #2c3b6e làm tông giữa, tông tối gần #1a2246. Mảng sáng làm mảnh và ít hơn bản R3. |

Phần giữ nguyên:

- Một lớp Tóc trước.
- Phủ kín sọ y200 đến y430.
- Gáy ngắn.
- Nam và nữ dùng chung kiểu.

## Mũ Thuyền trưởng

### 1. Mặt nạ cắt tóc cho nón hở

![So cách cắt](mu-thuyen-truong-cat-toc.png)

Bản R3 dùng quy tắc của Mũ Phi công: chỉ giữ tóc nằm trong chóp. Mũ Phi công trùm kín đầu nên quy tắc này đúng với nó. Mũ Thuyền trưởng là nón hở, nên áp quy tắc đó vào thì mọi kiểu tóc thành đầu trọc, xem cột R3. Lỗi này đến từ prompt R3 Claude viết, không phải lỗi vẽ.

Quy tắc nón hở thử ở cột "Nón hở":

- Chỉ cắt tóc nằm trên đáy vành trước, lùi lên 6 px để mép tóc nằm dưới vành.
- Ra ngoài hai mép nón, đường cắt kéo phẳng theo độ cao đáy vành ở mép.
- Tóc dưới vành, tóc mai, tóc dài và tóc sau giữ nguyên.
- Phần tóc lòi trên chóp vẫn bị cắt.

![Mặt nạ nón hở](mu-thuyen-truong-mat-na.png)

Mặt nạ: trắng giữ tóc, đen cắt tóc. Xem PNG đủ khung: [nam](mat-na-non-ho-thuyen-truong-nam.png) · [nữ](mat-na-non-ho-thuyen-truong-nu.png).

Khi tích hợp, code hiện coi mọi chỗ ngoài khung mặt nạ là vùng cắt. Có hai cách xử lý:

- Khung mặt nạ nón hở phải trùm tới đáy tóc dài.
- Hoặc Claude thêm cờ "nón hở" vào code để ngoài khung được tính là vùng giữ.

Claude chọn ở bước tích hợp. Phần vẽ không đổi theo cách nào.

### 2. Lớp nón sau lộ cạnh tai

![Nón sau lộ](mu-thuyen-truong-non-sau.png)

Vòng 1 và 2 chỉ hai mảng nâu sẫm của lớp nón sau. Hai mảng này thò xuống dưới vành, ngay cạnh tai. Với tóc ngắn, chúng trông như tóc mai giả, xem hàng Ngắn ở cột "Nón hở". Hướng sửa có hai lựa chọn:

- Thu hai mảng này vào trong vành.
- Hoặc cắt chúng bằng đáy vành trước.

### 3. Phần giữ nguyên

Chóp đỏ rượu, lưỡi trai sẫm, dây đai vàng, phù hiệu cánh vàng, vành y450 với nam và y438 với nữ.

## Nhận xét của bạn

Bạn chưa duyệt món nào nên có thể còn lỗi Claude chưa thấy, ví dụ về dáng, màu hay tỷ lệ. Ghi thêm vào đây trước khi giao Codex.

- Tóc Vuốt xanh:
- Mũ Thuyền trưởng:
