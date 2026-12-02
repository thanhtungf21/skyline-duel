# SD-05 — Lượt và trận hoàn chỉnh

Mục tiêu là một trận local đủ luật để đưa lên mạng với cấu trúc trạng thái đã kiểm chứng. [Luật trận](../../battle/match_rules.gd) có di chuyển trên các vật cản `Rect2` cố định. Còn đồng hồ lượt và điều kiện kết thúc khi cả hai liên tục bắn trượt.

## Đợt địa hình cố định

- Hai sân lấy mặt đứng, vật chắn, va chạm đạn và minimap từ cùng dữ liệu bản đồ. Phát nổ giữ nguyên hình học, chơi lại đưa cả hai về điểm xuất phát.
- Trong 1v1, người đang lượt có thể đi trái/phải trong ngân sách của lượt. Chặn ở vách, đối thủ và mép sân, hạ xuống mặt đỡ khi rời bệ. Vị trí mới cập nhật nòng, vùng trúng đạn và minimap.
- Xác minh bằng kiểm thử hai hướng, xuống bục/sàn, hết quãng đường, đổi lượt, chơi lại, chặn thao tác khi đạn đang bay, và render 960×540 / 640×360. Phòng tập giữ vị trí cố định để so sánh phát bắn.

## Cần chốt trước khi làm

- **Địa hình** — Dùng địa hình cố định cho bản local đầu tiên. Sân hiện có sàn kín từ mép này tới mép kia. Sau khi vòng lượt ổn định, đánh giá thử nghiệm khoét đất riêng trước khi chốt cấu trúc cho SD-06. Xem [quyết định cần chốt](README.md#quyết-định-cần-chốt).
- **Vòng đời một lượt** — Di chuyển và ngắm trong thời gian quy định → bắn → đạn bay và nổ → cập nhật máu và hiệu ứng → phân xử thắng thua hoặc chuyển lượt. Chốt cách xử lý khi đạn còn bay lúc đồng hồ về 0 và khi cả hai cùng về 0 HP.
- **Điều kiện kết thúc ngoài 0 HP** — Giới hạn số lượt rồi phân xử theo máu còn lại hoặc vào hiệp phụ. Xử thua khi bỏ trận.

## Triển khai

1. **Xong** — Địa hình cố định và di chuyển giới hạn bằng quãng đường riêng. [Luật di chuyển](../rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định)
2. Thêm đồng hồ vào luật trận. Hết giờ ngắm thì mất lượt. Lớp luật nhận thời gian qua tham số để chạy được trên máy chủ.
3. Thêm giới hạn số lượt, xử thua khi bỏ trận và màn kết quả cho từng trường hợp.
4. Chơi thử 2 với hai người trên cùng máy. Cân nhắc camera theo đạn và âm thanh va chạm nếu chơi thử cho thấy người chơi khó theo dõi điểm rơi.
5. Sau khi chơi trọn trận local, đánh giá có cần thử khoét địa hình trên một sân trước SD-06 hay không. Nếu thử, dùng dữ liệu hố nổ (tâm, bán kính) chung cho va chạm, hiển thị và minimap, rồi kiểm tra mất chỗ đứng và rơi khỏi sân.
6. Cố định **cấu trúc trạng thái trận** gồm cấu hình bật/tắt đạo cụ, lượt, pha, người đang lượt, thời gian còn lại, gió, máu, thể lực, quãng đường còn lại, vị trí, địa hình, Nộ, hiệu lực kỹ năng và kết quả. Ghi vào [luật](../rules/README.md) làm đầu vào cho [SD-06](sd-06-room-pvp.md).

## Kiểm thử

- Ca cố định seed cho hết giờ ngắm, đạn còn bay khi hết giờ, cả hai cùng về 0 HP, chạm giới hạn lượt và bỏ trận.
- Nếu thử phá địa hình, kiểm tra hố tạo đúng chỗ, nhân vật mất chỗ đứng, một hoặc cả hai cùng rơi khỏi sân, và phát sau va chạm đúng với địa hình đã bị khoét.
- Chạy smoke test và chơi lại luồng sảnh → trận → kết quả → chơi lại.
- Tổ chức [mốc chơi thử 2](README.md#mốc-chơi-thử): hai người tự chơi hết trận trên cùng máy.
