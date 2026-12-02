# SD-05 — Lượt và trận hoàn chỉnh

Mục tiêu: một trận local đủ luật để đưa lên mạng mà không phải đổi cấu trúc trạng thái. Hiện [luật trận](../../battle/match_rules.gd) có sàn phẳng, vật cản `Rect2` cố định, chưa có đồng hồ lượt, di chuyển hay điều kiện kết thúc khi cả hai liên tục bắn trượt.

## Cần chốt trước khi làm

- **Địa hình phá hủy** — Có làm hay giữ sàn cứng theo chủ đề mái nhà. Nếu làm, chốt phần nào bị khoét, nhân vật đứng và rơi ra sao, và khi nào rơi bị tính là thua. Xem [quyết định cần chốt](README.md#quyết-định-cần-chốt).
- **Vòng đời một lượt** — Di chuyển và ngắm trong thời gian quy định → bắn → đạn bay và nổ → cập nhật địa hình, vị trí, máu → chờ mọi thứ ổn định → phân xử thắng thua hoặc chuyển lượt. Chốt cách xử lý khi đạn còn bay lúc đồng hồ về 0 và khi cả hai cùng rơi hoặc cùng về 0 HP.
- **Điều kiện kết thúc ngoài 0 HP** — Giới hạn số lượt rồi phân xử theo máu còn lại hoặc vào hiệp phụ. Xử thua khi bỏ trận.

## Triển khai

1. Thêm đồng hồ lượt vào luật trận. Hết giờ ngắm thì mất lượt. Lớp luật nhận thời gian qua tham số để chạy được trên máy chủ.
2. Thêm di chuyển giới hạn mỗi lượt, có thể dùng thể lực hoặc quãng đường riêng.
3. Nếu chốt làm địa hình phá hủy, lưu địa hình bằng **danh sách hố nổ (tâm, bán kính)** áp lên hình sân gốc. Va chạm, hiển thị và bản đồ nhỏ đọc chung dữ liệu này. Dữ liệu nhỏ, tính lại được, và khi kết nối lại chỉ cần gửi lại danh sách hố. Tránh sửa ảnh bitmap toàn sân mỗi khung hình vì bản web mặc định chạy một luồng.
4. Xử lý nhân vật mất chỗ đứng, rơi xuống điểm thấp hơn hoặc rơi khỏi sân.
5. Thêm giới hạn số lượt, xử thua khi bỏ trận và màn kết quả cho từng trường hợp.
6. Cố định **cấu trúc trạng thái trận**: lượt, pha, người đang lượt, thời gian còn lại, gió, máu, thể lực, vị trí, địa hình, hiệu lực kỹ năng và kết quả. Ghi vào [luật](../rules/README.md) làm đầu vào cho [SD-06](sd-06-room-pvp.md).
7. Thêm camera theo đạn và âm thanh va chạm nếu mốc chơi thử 1 cho thấy người chơi khó theo dõi điểm rơi.

## Kiểm thử

- Ca cố định seed cho: hết giờ ngắm, đạn còn bay khi hết giờ, rơi khỏi sân, cả hai cùng về 0 HP, cả hai cùng rơi, chạm giới hạn lượt, bỏ trận.
- Nếu có địa hình phá hủy: hố tạo đúng vị trí, nhân vật rơi khi mất chỗ đứng, phát sau va chạm đúng với địa hình đã bị khoét.
- Chạy smoke test và chơi lại luồng sảnh → trận → kết quả → chơi lại.
- Tổ chức [mốc chơi thử 2](README.md#mốc-chơi-thử): hai người tự chơi hết trận trên cùng máy.
