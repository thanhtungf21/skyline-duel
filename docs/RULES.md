# Luật trận và ranh giới kỹ thuật

Tài liệu mô tả bản 1v1 cục bộ hiện tại. [`battle/match_rules.gd`](../battle/match_rules.gd) là nơi thực thi các luật. Cập nhật tài liệu và kiểm thử cùng commit khi thay đổi hành vi.

## Trạng thái trận

| Pha | Hành vi |
| --- | --- |
| `AIM` | Người đang lượt chọn góc, giữ–thả để bắn và dùng kỹ năng nếu đủ thể lực. |
| `FLIGHT` | Mô phỏng tiến từng bước. Từ chối lệnh bắn và dùng kỹ năng. |
| `FINISHED` | Chốt kết quả khi ít nhất một bên về 0 HP. Một bên còn máu thì bên đó thắng. Cả hai cùng 0 HP thì hòa. |

P1 bắt đầu. Khi đạn va chạm hoặc ra khỏi sân, trận còn tiếp diễn sẽ chuyển lượt sang người còn lại, tăng số lượt và lấy gió mới. Chơi lại khởi tạo trạng thái trận mới.

## Góc, lực và va chạm

- Góc ngắm từ 15° đến 80°. Góc tính từ phương ngang hướng về đối thủ. Hai bên quay vào giữa sân.
- Giao diện hiển thị lực 0–100%. Luật nhận lực chuẩn hóa từ 0 đến 1 và nội suy vận tốc đầu 170–760 đơn vị/giây. Đạn xuất phát từ điểm nòng dựa trên vị trí chân của nhân vật.
- Bước mô phỏng cố định 1/60 giây. Trục Y tăng theo chiều xuống với gia tốc 560 đơn vị/giây². Gió gia tốc theo trục X và lấy ngẫu nhiên theo seed từ 7 mức, −3 đến +3. Mỗi mức tương ứng 15 đơn vị/giây².
- Mỗi bước xét đoạn từ vị trí cũ đến vị trí mới để lấy va chạm đầu tiên với sàn, vật cản hoặc vùng va chạm của hai người chơi. Đạn ra ngoài theo phương ngang hoặc qua đáy màn chơi sẽ kết thúc phát bắn.
- Bán kính nổ là 82 đơn vị. Sát thương cơ bản giảm tuyến tính từ 60 về 0 theo khoảng cách đến điểm gần nhất trên vùng va chạm. Vụ nổ có thể gây sát thương cho cả hai bên.

## Máu, thể lực và kỹ năng

Mỗi bên bắt đầu với 100 HP và 100 thể lực. Người nhận lượt mới hồi 25 thể lực, tối đa 100.

| Kỹ năng | Chi phí | Hiệu lực |
| --- | --- | --- |
| Tăng sát thương | 40 | Nhân sát thương lên đối thủ với 1,3 cho phát bắn của lượt hiện tại. Hiệu lực hết khi phát bắn được xử lý. |
| Khiên | 35 | Nhân sát thương nhận với 0,5. Hết hiệu lực khi người bật khiên nhận lượt tiếp theo. |

Kỹ năng chỉ kích hoạt một lần mỗi loại trong một lượt. Có thể dùng cả hai nếu đủ thể lực. Khi cùng áp dụng, nhân các hệ số trước rồi làm tròn sát thương. HP thấp nhất là 0.

## Đặt mã ở đúng lớp

| Khu vực | Trách nhiệm |
| --- | --- |
| [Luật trận](../battle/match_rules.gd) | Kiểm tra pha và chi phí kỹ năng, mô phỏng đạn, tính sát thương, đổi lượt và kết quả. Dùng seed truyền vào để tái hiện ca kiểm thử. |
| [Điều khiển trận](../battle/arena.gd) | Dịch thao tác phím và nút thành lệnh trận, tích lực, cập nhật HUD và hiệu ứng. |
| [HUD](../ui/match_hud.gd) | Hiển thị trạng thái và phát tín hiệu thao tác. Đọc dữ liệu người chơi và vị trí sân từ luật trận. |
| [Sảnh](../ui/hub.gd) và [đồ họa chibi](../battle/chibi_art.gd) | Điều hướng vào chế độ chơi và trình bày nhân vật. |
| [Smoke test](../tests/ui_smoke.gd) | Xác minh luồng sảnh, điều khiển, HUD và hiệu ứng kỹ năng. |

Giữ lớp luật độc lập với scene, UI, âm thanh và mạng. Khi sửa logic, thêm hoặc cập nhật ca kiểm thử cho thay đổi quan sát được. Với mô phỏng, cố định seed và kiểm tra cả kết quả khi trúng, trượt hoặc không đủ điều kiện thao tác nếu nằm trong phạm vi thay đổi.
