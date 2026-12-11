# MB-6 · Mặt nữ B · Cổng A

| Phương án | Nét mặt |
| --- | --- |
| F0 | Mặt B hiện hành làm đối chứng. Bộ B3 cung cấp các biểu cảm hiện có. |
| F1 | Hai sợi mi ngắn ở mỗi đuôi mắt thấy được, chân mày mảnh và cong, mắt hổ phách, má hồng theo ma-nơ-canh. |
| F2 | Nét F1 với tròng mắt màu lục ngọc. Nhắm và khóc dùng chung nét F1 vì tròng mắt khuất. |

- Hai tờ đầu dùng tọa độ của ma-nơ-canh ở 1479 × 1464 (ngang) và 1705 × 1625 (thẳng). Các bản ghép nguyên khung trong [khung-goc](khung-goc/) giữ cùng pixel alpha. Kiểm sai khác RGB với ma-nơ-canh cho thấy thay đổi nằm trong phần mặt, giữ viền đầu, tai và cằm. Các mốc và nhãn vẽ bằng Pillow.
- Tờ phối dùng thứ tự lớp và vị trí đeo hiện hành của rig model B. So tóc bob với mũ Phi công, Kính Tròn và cả hai cùng lúc. Tờ cỡ nhỏ dùng ba tư thế của cùng thân Phi công B, Pháo và nền Bến Mây. Nam dùng tóc ngắn, ba mẫu nữ dùng tóc bob. Godot chụp các khung trên màn hình Wayland ảo riêng.
- Ở tỷ lệ rig hiện tại, khung 960 × 540 đo được 53 px khi đứng, 46 px khi nằm và 45 px khi cầm Pháo. Khung 640 × 360 tương ứng 36, 32 và 31 px. Các số đo tính theo biên ảnh gồm đồ đang đeo, với tư thế cầm Pháo ở 35°. Hai tờ con giữ cỡ hiển thị gốc. Dưới mũ ở 640 × 360, nét mi và mày của F1 khá khó thấy, màu của F2 rõ hơn.

Bản nháp ingame là Cổng B và cần duyệt trước khi tích hợp.

[Prompt đã dùng](../../PROMPTS.md)

## Kết quả cổng A (2026-12-10)

Người dùng chọn **F2, mắt lục ngọc**. Trước cổng B phải sửa: ở `mat-nu-bieu-cam.png`, ba trạng thái nhắm, khóc, buồn còn ô vuông màu da lệch tông quanh mắt (vết dán nét B3). Mặt ingame phải liền màu với da ma-nơ-canh.

Đã sửa ba trạng thái F2 trên da gốc của ma-nơ-canh. Chỉ ba ô tương ứng ở hàng F2 được cập nhật trên tờ biểu cảm. Kiểm tra alpha ở cả ba ảnh khung gốc cho kết quả trùng ma-nơ-canh.
