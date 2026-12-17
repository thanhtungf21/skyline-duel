# SD-02 · C0b · Cổng A chờ duyệt

Mở [tờ so sánh](to-so-sanh-V25.png), [bản ghép 640×360](ghep-nen-V25-640.png) và [bản ghép 960×540](ghep-nen-V25-960.png). Hai bản ghép dùng HUD và nhãn từ ảnh Godot C0. Dải HUD V2.5 là mẫu riêng trên tờ.

## Rà ở cỡ chơi

- So với V2, nét tối ở cột và mái Sân Đấu nhẹ hơn thấy rõ. Mái tím xen kem, cờ xanh và cổng sáng vẫn nhận ra. Xưởng Rèn đỏ cam đậm hơn, còn khói, lửa và đe. Hoa lẻ, vệt rim, ánh xanh trong bóng và từng nét phân mảng nhỏ hòa vào mảng lớn ở 640.
- So với Sảnh hiện tại, khác biệt lớn nhất là tán cây dày, cỏ có vùng sáng tối, vách đá sâu và chân vách có sương. Ở cỡ 640, nền nhiều chi tiết hơn nhưng vẫn đọc được các nhãn. Hai đầu đường, vùng cỏ quanh bãi tập và mép vách còn xê dịch nhẹ so với WebP. Mép nối với ảnh Sảnh hiện tại thấy rõ nhất ở phía phải. Đây là phần cần rà tọa độ nếu vẽ lại toàn đảo.
- Trên [tờ kiểm nhân vật](kiem-nhan-vat.png), xanh ngọc, vàng và sáng trên-trái hợp tông. Viền sẫm của phi công vẫn dày hơn đáng kể cạnh đá tô mềm V2.5 ở mức phóng 6×. Khung avatar có nền xanh tối giúp đầu phi công đọc rõ. Giữ sprite gốc đợt này.

## Ước lượng cho C1

Ước lượng ngày công minh họa và rà ảnh, từ bố cục Skyline có sẵn đến tờ duyệt 960 và 640. Cả hai mức đều tính vẽ toàn đảo và đủ chín công trình, chưa tính tích hợp, HUD C2 hoặc thời gian chờ duyệt.

| Hạng mục | V2 | V2.5 |
| --- | ---: | ---: |
| Toàn đảo | 1–2 ngày | 2–3 ngày |
| Chín công trình | 2–3 ngày | 2,5–4 ngày |
| Ghép, rà nhãn và cỡ nhỏ | 0,5–1 ngày | 0,5–1 ngày |
| Tổng | 3,5–6 ngày | 5–8 ngày |

Phần tăng chủ yếu nằm ở vẽ lại và khớp đường, tán cây, vách đá giữa các vùng, sau đó rà mép sáng và số vàng riêng từng công trình. Hai mẫu đã làm có thể dùng làm mốc chất liệu và màu.

## Các điểm cần chọn

1. Duyệt mật độ tán, màu cỏ và độ sương như mẫu, hay hạ mật độ hoa và bụi ở quanh nhãn.
2. Duyệt viền gần mất như mẫu, hay thêm chút nét màu ở cạnh khuất để gần chất nét của chibi.
3. Giữ Sân Đấu tím–kem với S trung vị 41,59% do mảng đá kem lớn, hay yêu cầu tăng diện tích màu bão hòa để tiến gần dải 65–75%.
4. Giữ HUD nút cam đỏ và gờ vàng mảnh ở 13,10%, hay đưa HUD lên dải 15–25% theo brief.

[Khóa phong cách](style-lock-v25.md) · [Số đo thực](do-so.txt) · [Prompt ImageGen](PROMPTS.md)
