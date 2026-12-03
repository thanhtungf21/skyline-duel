# Góc, lực và va chạm

- Ống gió dùng góc 15–80°. Chín vũ khí cơ bản có [giới hạn góc riêng](../plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận). Góc tính từ phương ngang theo hướng nhân vật nhìn. Hướng được khóa khi nhả bắn và giữ qua cả loạt.
- Giao diện hiển thị lực 0–100%. Luật nhận lực chuẩn hóa từ 0 đến 1 và nội suy vận tốc đầu 170–760 đơn vị/giây. Đạn xuất phát từ điểm nòng dựa trên vị trí chân của nhân vật.
- Bước mô phỏng cố định 1/60 giây. Trục Y tăng theo chiều xuống với gia tốc 560 đơn vị/giây². Gió gia tốc theo trục X và lấy ngẫu nhiên theo seed từ 7 mức, −3 đến +3. Mỗi mức tương ứng 15 đơn vị/giây².
- Mỗi bước xét đoạn từ vị trí cũ đến vị trí mới để lấy va chạm đầu tiên với địa hình hoặc vùng va chạm hiện tại của hai người chơi. [Dữ liệu bản đồ](../../battle/duel_map.gd) cấp tọa độ xuất phát và các hình chữ nhật chung cho va chạm đạn, di chuyển và minimap. Vũ khí có bán kính hố có thể khoét vật chắn và bệ. Mặt sàn chính vẫn chịu lực. Địa hình còn lại cập nhật va chạm, mặt đứng và minimap. Đạn ra ngoài theo phương ngang hoặc qua đáy màn chơi sẽ kết thúc phát bắn.
- Bán kính nổ là 82 đơn vị. Sát thương giảm tuyến tính về 0 theo khoảng cách đến điểm gần nhất trên vùng va chạm. Sát thương gốc là 220 ở +0, riêng Pháo là 225. Sát thương vũ khí nhân `1,10^cấp cường hóa` và làm tròn gần nhất khi tạo trận. Công nhân sát thương lên đối thủ với `1 + Công / 1.000`. Thủ giảm sát thương theo hệ số `1.000 / (1.000 + Thủ)` trước xuyên, chí mạng và Khiên. Hệ số đạo cụ, Pow và chí mạng nhân chung, tối đa ×2,5, rồi mới tới Khiên. Vụ nổ có thể gây sát thương cho cả hai bên. [Bốn thuộc tính vũ khí](../plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow)

## Đạn ba tia

x3 và Pow ba tia (Sấm Sét, Giỏ Đồ khi bật Nộ) phóng ba viên ở `góc − 6°`, `góc`, `góc + 6°`. Mỗi viên bay như một đạn vật lý riêng. Viên giữa là gốc.

- Mỗi viên bên đổi vận tốc theo `√(sin 2θ / sin 2(θ ± 6°))` để có cùng tầm bay với viên giữa trên sàn phẳng khi không gió.
- Mỗi viên bên chỉ được lệch tối đa ±17% so với vận tốc viên giữa. Khi một viên cần lệch hơn mức này, cả hai viên bên cùng chỉ nhận một phần phần bù theo cùng tỉ lệ, nên ba viên chỉ chụm một phần.
- Nhu cầu bù đối xứng quanh 45°: góc 25° cần bằng góc 65°, góc 20° cần bằng góc 70°. Vì vậy ba viên chụm đủ từ khoảng 20° đến 70°. Ở góc thấp, các đường bay gần ngang hội về một điểm. Ở 63–68°, ba đường parabol rơi về một điểm.
- Ngoài khoảng đó, ba viên tách dần. Ở 75° lực 100%, viên −6° rơi xa, viên +6° rơi gần, độ xòe khoảng 130 đơn vị. Ở 80°, khoảng 290 đơn vị. Độ xòe tăng theo `v²`, nên lực thấp vẫn gần nhau.
- Gió và chênh độ cao vẫn tách ba viên vì thời gian bay khác nhau. Ở Bến Mây, 65° gió −45 cho ba viên xòe khoảng 75 và tổng sát thương còn khoảng 80%. Tháp ở Bến Mây vẫn chặn viên thấp khi bắn góc thấp.
- Viên giữa ở 73° trở lên vẫn rơi ngắn ở Bến Mây khi lực tối đa. Tầm bắn góc cao là quyết định riêng.

[Ảnh luật đồng bộ ở mọi góc](../../screenshots/sd-08/dong-bo-3-tia/00-tong-hop.png) · [Ảnh bản bù từ 45°](../../screenshots/sd-08/dan-3-tia/0-tong-hop.png) · [Kiểm thử](../../tests/match_rules_items.gd)
