# SD-05 — Lượt và trận hoàn chỉnh

Mục tiêu là một trận local đủ luật để đưa lên mạng với cấu trúc trạng thái đã kiểm chứng. [Luật trận](../../battle/match_rules.gd) có di chuyển trên các vật cản `Rect2` cố định. Còn đồng hồ lượt và điều kiện kết thúc khi cả hai liên tục bắn trượt.

## Đợt địa hình cố định

- Hai sân lấy mặt đứng, vật chắn, va chạm đạn và minimap từ cùng dữ liệu bản đồ. Phát nổ giữ nguyên hình học, chơi lại đưa cả hai về điểm xuất phát.
- Trong 1v1, người đang lượt có thể đi trái/phải trong ngân sách của lượt. Chặn ở vách, đối thủ và mép sân, hạ xuống mặt đỡ khi rời bệ. Vị trí mới cập nhật nòng, vùng trúng đạn và minimap.
- Xác minh bằng kiểm thử hai hướng, xuống bục/sàn, hết quãng đường, đổi lượt, chơi lại, chặn thao tác khi đạn đang bay, và render 960×540 / 640×360. Phòng tập giữ vị trí cố định để so sánh phát bắn.

## Luật đã duyệt cho demo

- **Địa hình** — Sân cố định làm đối chứng. SD-09 thử khoét trên Bến Mây, rồi đưa mặt nạ vào trước khi khóa trạng thái SD-06.
- **Vòng đời một lượt** — Có 20 giây trong pha ngắm. Nhả trước hạn thì giải hết loạt. Hết giờ, bỏ chủ động và bị Băng bỏ đều kết thúc lượt theo luật Delay.
- **Kết thúc** — Tối đa 30 số lượt, so % HP nếu chưa có KO hoặc rơi. Đầu hàng hoặc mất kết nối có lý do kết quả riêng. [Luật gameplay đã duyệt](sd-08-gunny-core-systems.md) · [Cấu hình và dữ liệu demo](sd-05-demo-data.md)

## Triển khai

1. **Xong** — Địa hình cố định và di chuyển giới hạn bằng quãng đường riêng. [Luật di chuyển](../rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định)
2. Thêm đồng hồ vào luật trận. Hết giờ ngắm thì mất lượt. Lớp luật nhận thời gian qua tham số để chạy được trên máy chủ.
3. Thêm giới hạn số lượt, xử thua khi bỏ trận và màn kết quả cho từng trường hợp.
4. Kiểm tra trọn trận local với SD-08. Nghiệm thu mốc chơi thử 2 sau SD-09, SD-10 và cân lại SD-07.
5. SD-09 thử khoét Bến Mây, dùng hình học chung cho va chạm, chỗ đứng, Bay và minimap. Kiểm tra mất chỗ đứng, rơi khỏi sân và đặt lại sân.
6. Cố định **cấu hình trận, trạng thái và sự kiện** cho [SD-06](sd-06-room-pvp.md), gồm phiên bản luật/sân, chỉ số, Delay, hạn lượt, HP, địa hình, đạn đang bay, hiệu ứng và lý do kết quả. [Mô hình dữ liệu](sd-05-demo-data.md#mô-hình-dữ-liệu)

## Kiểm thử

- Ca cố định seed cho hết giờ ngắm, đạn còn bay khi hết giờ, cả hai cùng về 0 HP, chạm giới hạn lượt và bỏ trận.
- Nếu thử phá địa hình, kiểm tra hố tạo đúng chỗ, nhân vật mất chỗ đứng, một hoặc cả hai cùng rơi khỏi sân, và phát sau va chạm đúng với địa hình đã bị khoét.
- Chạy smoke test và chơi lại luồng sảnh → trận → kết quả → chơi lại.
- Tổ chức [mốc chơi thử 2](README.md#mốc-chơi-thử): hai người tự chơi hết trận trên cùng máy.
