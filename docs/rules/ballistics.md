# Góc, lực và va chạm

- Ống gió dùng góc 15–80°. Chín vũ khí cơ bản có [giới hạn góc riêng](../plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận). Góc tính từ phương ngang theo hướng nhân vật nhìn. Hướng được khóa khi nhả bắn và giữ qua cả loạt.
- Giao diện hiển thị lực 0–100%. Luật nhận lực chuẩn hóa từ 0 đến 1 và nội suy vận tốc đầu 170–760 đơn vị/giây. Đạn xuất phát từ điểm nòng dựa trên vị trí chân của nhân vật.
- Bước mô phỏng cố định 1/60 giây. Trục Y tăng theo chiều xuống với gia tốc 560 đơn vị/giây². Gió gia tốc theo trục X và lấy ngẫu nhiên theo seed từ 7 mức, −3 đến +3. Mỗi mức tương ứng 15 đơn vị/giây².
- Mỗi bước xét đoạn từ vị trí cũ đến vị trí mới để lấy va chạm đầu tiên với địa hình hoặc vùng va chạm hiện tại của hai người chơi. [Dữ liệu bản đồ](../../battle/duel_map.gd) cấp tọa độ xuất phát và các hình chữ nhật chung cho va chạm đạn, di chuyển và minimap. Vũ khí có bán kính hố có thể khoét vật chắn và bệ. Mặt sàn chính vẫn chịu lực. Địa hình còn lại cập nhật va chạm, mặt đứng và minimap. Đạn ra ngoài theo phương ngang hoặc qua đáy màn chơi sẽ kết thúc phát bắn.
- Bán kính nổ là 82 đơn vị. Sát thương giảm tuyến tính từ sát thương gốc của vũ khí về 0 theo khoảng cách đến điểm gần nhất trên vùng va chạm. Ống gió có sát thương gốc 220. Vụ nổ có thể gây sát thương cho cả hai bên.
