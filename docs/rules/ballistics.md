# Góc, lực và va chạm

- Góc ngắm từ 15° đến 80°. Góc tính từ phương ngang hướng về đối thủ. Hai bên quay vào giữa sân.
- Giao diện hiển thị lực 0–100%. Luật nhận lực chuẩn hóa từ 0 đến 1 và nội suy vận tốc đầu 170–760 đơn vị/giây. Đạn xuất phát từ điểm nòng dựa trên vị trí chân của nhân vật.
- Bước mô phỏng cố định 1/60 giây. Trục Y tăng theo chiều xuống với gia tốc 560 đơn vị/giây². Gió gia tốc theo trục X và lấy ngẫu nhiên theo seed từ 7 mức, −3 đến +3. Mỗi mức tương ứng 15 đơn vị/giây².
- Mỗi bước xét đoạn từ vị trí cũ đến vị trí mới để lấy va chạm đầu tiên với địa hình hoặc vùng va chạm hiện tại của hai người chơi. [Dữ liệu bản đồ](../../battle/duel_map.gd) cấp tọa độ xuất phát và các hình chữ nhật chung cho va chạm đạn, di chuyển và minimap. Vụ nổ giữ nguyên các hình chữ nhật địa hình. Đạn ra ngoài theo phương ngang hoặc qua đáy màn chơi sẽ kết thúc phát bắn.
- Bán kính nổ là 82 đơn vị. Sát thương cơ bản giảm tuyến tính từ 220 về 0 theo khoảng cách đến điểm gần nhất trên vùng va chạm. Vụ nổ có thể gây sát thương cho cả hai bên.
