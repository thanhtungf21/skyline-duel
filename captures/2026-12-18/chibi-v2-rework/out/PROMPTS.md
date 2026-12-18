# SD-11 · MB-22 · Prompt và thao tác

## R0 · Áo Tay đua, Kính râm

Dùng các lớp NV1 đã duyệt và tọa độ có sẵn trong `art/equipment/nv1/layers.json`. Áo Tay đua giữ nguyên dáng, màu, vị trí và kênh alpha. Chỉ kéo màu viền sẫm có sẵn vào trong 1–2 px ở thân dưới, chân và xe. Với Kính râm, hòa các vệt tối mảnh vào phản quang kề bên, giữ khung và mảng kính. [Script sửa](r0/sua-nv1.py)

## R1 · Áo Phi công

Mẫu áo trọn thân, theo ngoại lệ chính diện chibi v2 trong brief. Vẽ mới bằng đường Bézier trên tọa độ nguồn NV0e V3 1200 × 1800. Thân nam và thân nữ mặc cùng thiết kế, mỗi thân đặt theo vai, khuỷu, cổ tay, hông, gối và cổ chân SK1 tương ứng. Dáng đứng, buông tay. Lấy ý tưởng và màu từ Phi công A2. Áo bay mòng két, cổ lông kem áp vai, hai đai da nâu và khóa đồng, quần mòng két, bốt da nâu có bo kem. Dùng huy hiệu cánh vàng của game, không chữ, không đạo cụ.

Khóa nét và tô theo V3. Viền vật liệu xanh sẫm hoặc nâu sẫm, nếp vải mảnh hơn viền bao. Dùng hai đến ba tông mỗi vật liệu, sáng phía trên trái. Gom lông thành mảng lớn, khóa và huy hiệu đọc được ở cỡ thu nhỏ. Vẽ cổ liền mảng tại (600, 751), giữ mép vai dưới vùng đầu, giữ đế y1560. Ghép tóc sau → Áo → các lớp đầu V3 → tóc trước. Dùng ảnh A2 để đối chiếu, tóc dài nữ NV0e và Mào Tù Trưởng hiện hành để thử phối. Vẽ bằng script, không dùng ImageGen. [Đường vẽ](r1/ve-ao.py) · [Dựng tờ](r1/dung-to.py)
