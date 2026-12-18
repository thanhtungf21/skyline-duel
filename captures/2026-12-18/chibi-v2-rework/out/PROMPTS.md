# SD-11 · MB-22 · Prompt và thao tác

## R0 · Áo Tay đua, Kính râm

Dùng các lớp NV1 đã duyệt và tọa độ có sẵn trong `art/equipment/nv1/layers.json`. Áo Tay đua giữ nguyên dáng, màu, vị trí và kênh alpha. Chỉ kéo màu viền sẫm có sẵn vào trong 1–2 px ở thân dưới, chân và xe. Với Kính râm, hòa các vệt tối mảnh vào phản quang kề bên, giữ khung và mảng kính. [Script sửa](r0/sua-nv1.py)

## R1 · Áo Phi công

Mẫu áo trọn thân, theo ngoại lệ chính diện chibi v2 trong brief. Vẽ mới bằng đường Bézier trên tọa độ nguồn NV0e V3 1200 × 1800. Thân nam và thân nữ mặc cùng thiết kế, mỗi thân đặt theo vai, khuỷu, cổ tay, hông, gối và cổ chân SK1 tương ứng. Dáng đứng, buông tay. Lấy ý tưởng và màu từ Phi công A2. Áo bay mòng két, cổ lông kem áp vai, hai đai da nâu và khóa đồng, quần mòng két, bốt da nâu có bo kem. Dùng huy hiệu cánh vàng của game, không chữ, không đạo cụ.

Khóa nét và tô theo V3. Viền vật liệu xanh sẫm hoặc nâu sẫm, nếp vải mảnh hơn viền bao. Dùng hai đến ba tông mỗi vật liệu, sáng phía trên trái. Gom lông thành mảng lớn, khóa và huy hiệu đọc được ở cỡ thu nhỏ. Vẽ cổ liền mảng tại (600, 751), giữ mép vai dưới vùng đầu, giữ đế y1560. Ghép tóc sau → Áo → các lớp đầu V3 → tóc trước. Dùng ảnh A2 để đối chiếu, tóc dài nữ NV0e và Mào Tù Trưởng hiện hành để thử phối. Vẽ bằng script, không dùng ImageGen. [Đường vẽ](r1/ve-ao.py) · [Dựng tờ](r1/dung-to.py)

### R1 · Xuất cổng B

Giữ nét và bảng màu đã duyệt. Thay riêng tab cổ vuông bằng mảng bo thu hẹp dưới cằm, xử lý các điểm x554/x646 ở y717 và hai dải nhỏ tại y728–735. Kéo đỉnh tab lên 18 px từ bản đã làm sạch. Dùng lớp đầu NV1 đã dịch xuống 25 px, giữ đáy tab, cổ lông và thân áo ở tọa độ cũ. Cắt lớp theo hộp bao thật, ghi gốc tương thích layers.json NV1. Dùng crop thân trên làm icon Túi và Cửa hàng 192 × 192. Chụp bốn màn ở hai cỡ, mỗi giới một bộ, với hồ sơ tạm trên Xvfb. Dừng chờ duyệt B. [Script xuất](r1/xuat-cong-b.py) · [Script chụp](chup-nhap.gd)

## R2 · Cổng A lô thử

Dựng Bézier và tô mảng trực tiếp trên canvas 1200 × 1800 trong suốt, áp khóa nét V3 và ánh sáng trên trái. Giữ các lớp đầu, mặt, mắt, mày và thân V3 đúng pixel. Dùng ảnh Godot A2 của từng món để lấy ý tưởng và bảng màu. Dùng Mào Tù Trưởng hiện hành để thử phối tóc, kính. Xuất tờ ghép, so cũ mới, phối, hình học và hai cỡ nearest. Mẫu hai giới vì danh mục hiện hành cho phép cả hai giới dùng bốn ID. Dừng ở concept để duyệt từng món trước khi xuất ingame.

- **Tóc Ngắn.** Khối nâu hạt dẻ gọn, hai mảng sáng vuốt chéo từ trái. Mái ba lọn lớn, lọn giữa ở khe hai cửa sổ mắt. Phủ kín sọ trên chân tóc, tóc mai dừng cạnh đỉnh tai. Một lớp Tóc trước.
- **Tóc Nâu cúp.** Nâu ấm, tóc chẻ lệch, mái và hai lọn cúp ôm má rồi dừng ở vai. Tóc sau làm khối gáy dưới Áo, hai lọn trước đè lên vai và gọng kính. Chừa chồng lớp quanh cổ và vai.
- **Mũ Phi công.** Chóp da nâu, kính bay xanh trên trán, vành lông kem. Tách lòng mũ và hai miếng ôm tai ra phía sau đầu, chóp và vành phía trước. Hạ vành nam 18 px theo mốc mày của giới. Mặt nạ giữ tóc là phần trong chóp đặc, lùi 3 px so với mép alpha kín. Áp lên cả Tóc sau và Tóc trước khi đội. Thử trên tóc nền, Tóc Ngắn và Tóc Nâu cúp.
- **Kính Tròn.** Hai vòng tròn gọng nâu đồng 18 px, tròng trong hơi ánh lam, càng gác tai dưới tóc. Dựng tâm và kích thước riêng theo mắt nam/nữ. Đo giao với mí trên và tròng trên lớp gọng riêng.

[Đường vẽ](r2/ve-phu-kien.py) · [Script ghép và đo](r2/dung-concept.py) · [Tờ duyệt](r2/GHI-CHU-CONG-A.md)

### R2 · Xuất cổng B

Dùng PNG nguồn của bốn món đã duyệt ngày 2026-12-18. Giữ hình, nét, màu và cách tách lớp. Dịch cụm đầu xuống 25 px theo hướng A, cắt lớp theo alpha và ghi gốc [x, y] trên canvas NV1. Cắt mặt nạ theo vùng trắng, giữ đen bên trong hộp và coi ngoài hộp là vùng cắt. Xuất icon 192 dùng chung cho Túi và Cửa hàng. Ghép lại từ PNG xuất để kiểm pixel, đo nét và hộp ô, kiểm vành, tròng và cả sáu phối tóc đội mũ.

Mặc Áo Phi công đã tích hợp, chụp Túi, Nhân vật, Phòng và Cửa hàng ở 960 × 540 và 640 × 360, hai giới, trên Xvfb với hồ sơ tạm. Gắn lớp trong bộ nhớ. Dựng thêm hai cỡ đủ lớp theo tỉ lệ Túi và Phòng, cùng tờ đội và tháo mũ có mặt nạ trên cả hai lớp tóc. Dừng chờ duyệt B. [Script xuất](r2/xuat-cong-b.py) · [Script Godot](r2/chup-cong-b.gd) · [Tờ bốn màn](r2/dung-to-cong-b.py)
