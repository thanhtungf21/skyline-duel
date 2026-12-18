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

## R3 · Cổng A

Vẽ bảy phụ kiện chính diện trên khung trong suốt 1200 × 1800, tọa độ nguồn V3, cho cả hai giới theo neo NV0e. Dùng ảnh FigureStage hiện hành để giữ ý tưởng và bảng màu. Vẽ Bézier và tô mảng bằng script theo R2, ánh sáng từ trên trái, viền đậm theo vật liệu, nét lọn và nếp mảnh hơn viền. Dùng hai đến ba tông cho từng vật liệu và tối đa ba màu chính mỗi món. Giữ nguyên các lớp đầu, mặt, mắt và thân NV0e. Vẽ nhãn và mốc bằng script. Dừng ở cổng A chờ duyệt từng món trước bước dựng nháp cổng B.

- **Tóc Vuốt xanh** giữ khối xanh chàm đưa lên và vuốt sang phải, hai mảng sáng lớn, gáy ngắn. Một lớp Tóc trước. Phủ kín sọ đến chân tóc như Tóc Ngắn và chừa cửa sổ mắt.
- **Tóc Rối** gom khối nâu đồng thành năm lọn sẫm sáng. Lát qua mỗi lọn ≥54 px, khe ≥36 px. Giữ lọn giữa ở khe mắt và mai bên dưới chân tóc. Một lớp Tóc trước.
- **Kính Lam** làm hai gọng chữ nhật bo góc màu lam sẫm và tròng trong lam nhạt.
- **Kính Dạ Hội** làm gọng đỏ mận, tròng trong hồng nhạt và hai cánh vàng lớn ở góc ngoài. Cả hai kính dùng gọng 18 px, càng tới đỉnh tai nằm dưới tóc mai, giữ ≥80% tròng và tránh mí trên, đáy tròng.
- **Mũ Thuyền trưởng** làm chóp đỏ rượu, lưỡi trai cứng sẫm, dây đai và phù hiệu cánh vàng.
- **Mào Tù Trưởng** dựng quạt lông xanh ngọc và hổ phách, đai có một viên tím, hai dải lông sau bên đầu. Giữ đỉnh gần y45 và toàn bộ món trong hộp (315, 45, 575, 710) cho cả hai giới.
- **Mũ lưỡi trai Mây** làm chóp xanh, vành cong và một huy hiệu đám mây trắng ngà. Huy hiệu dùng hình mây thuần.

Dùng thứ tự lớp và mặt nạ R2 trên cả ba nón. Vành trước dừng trên mốc mày y471 nam và y449 nữ. Cả lòng và vành giao 0 px với hai hộp mắt. Giữ tóc trong phần đặc của chóp lùi 3 px. Kiểm tóc nền NV0e gồm `female_hair_back`, Tóc Ngắn, Tóc Nâu cúp, Tóc Vuốt xanh và Tóc Rối trước và sau cắt. Phối tóc và kính với Mũ Phi công từ cổng B R2 đã đưa về gốc V3 và Mào Tù Trưởng R3. Xuất tờ kiểm cả hai giới, thu nearest 1/12 và 1/18, so với ảnh Godot chụp trên Xvfb với hồ sơ tạm. [Tờ duyệt và số đo](r3/GHI-CHU-CONG-A.md)

## R3 · Sửa bước 1 · Cổng A lần 2

Bước này vẽ lại hai món theo [ghi chú sửa bước 1](r3/sua/GHI-CHU-SUA-BUOC-1.md), đã duyệt ngày 2026-12-18: Tóc Vuốt xanh và Mũ Thuyền trưởng. Năm món R3 còn lại để nguyên, sửa ở các bước sau.

**Quy tắc mới: trang phục không phân giới.** Mỗi món vẽ đúng một bản và dùng chung cho cả hai khung NV0e. Bản vẽ không có biến thể nam hay nữ. Bản dùng chung đặt cùng gốc [x, y] trên canvas V3 cho cả hai khung, vì sọ, đỉnh đầu và tâm mắt hai khung trùng nhau. Vì vậy:

- Hộp món lấy phần giao của hai giới. Tóc dùng hộp (290, 145, 910, 1110), nón dùng (315, 45, 890, 755).
- Mép dưới của mái và vành dừng trên mốc mày nữ y449, là mốc cao hơn.
- Vật thể tránh phần hợp của hai hộp mắt: (436, 444, 763, 606).
- Script dựng phải kiểm lớp dùng cho nam và lớp dùng cho nữ trùng từng byte.

Vẽ bằng script Bézier như R3, tức sửa `ve-phu-kien.py`. Ánh sáng từ trên trái. Viền đậm theo vật liệu, nét lọn và nếp mảnh hơn viền.

**Tóc Vuốt xanh**

- Bỏ đường chân tóc ngang thẳng. Thay bằng ba hoặc bốn mái nhọn rủ xuống trán, so le nhau, kèm một khe chẻ lệch như bản FigureStage hiện hành. Đầu mái dừng trên y449.
- Lấy lại ba hoặc bốn chóp vuốt nhọn hất lên và sang phải. Đỉnh cao hơn bản R3, đường viền răng cưa đọc rõ ở cỡ 1/18.
- Màu về xanh chàm: tông giữa #2c3b6e, tông tối gần #1a2246. Mảng sáng mảnh và ít hơn R3.
- Giữ một lớp Tóc trước, gáy ngắn, phủ kín sọ y200 đến y430 và 0 px vào hộp mắt.

**Mũ Thuyền trưởng**

- Giữ chóp đỏ rượu, lưỡi trai sẫm, dây đai vàng và phù hiệu cánh vàng.
- Một bản cho cả hai khung. Vành dừng trên y449.
- Thu hai mảng lớp nón sau đang thò xuống dưới vành cạnh tai vào trong vành, hoặc cắt chúng bằng đáy vành trước. Sau khi sửa, lớp nón sau không còn pixel nào dưới đáy vành trước. [Ảnh khoanh](r3/sua/mu-thuyen-truong-non-sau.png)
- Đổi sang mặt nạ nón hở theo `open_hat_keep` trong [script bước 1](r3/sua/buoc-1.py). Mặt nạ chỉ cắt tóc nằm trên đáy vành trước, lùi lên 6 px. Ra ngoài hai mép nón, đường cắt kéo phẳng. Mặt nạ phủ đủ canvas: trắng giữ tóc, đen cắt tóc.
- Bỏ phép kiểm "tóc lộ 0 px" của R3. Thay bằng hai phép kiểm, chạy trên năm kiểu tóc (tóc nền NV0e, Tóc Ngắn, Tóc Nâu cúp, Tóc Vuốt xanh bản mới, Tóc Rối R3) ở cả hai khung:
  - Dưới đường cắt, tóc sau khi đội nón chênh 0 px so với tóc chưa cắt.
  - Trên chóp nón, nhìn ra ngoài viền nón trước, tóc lộ 0 px.

**Tờ trình** đặt trong `r3/sua/hair_swept/concept/` và `r3/sua/hat_captain/concept/`:

- So cũ mới: bản hiện hành FigureStage, R3 cổng A và bản sửa, đặt cạnh nhau ở cùng tỷ lệ và mốc đầu.
- Ghép lên khung nam và khung nữ, dùng cùng một lớp.
- Hộp và neo, có vạch y449 và hai hộp mắt.
- Thu nhỏ nearest 1/12 và 1/18.
- Với tóc: phối Tóc Vuốt xanh mới với Mũ Phi công R2 và Mũ Thuyền trưởng mới.
- Với nón: tờ ba cột chưa cắt, cắt và hiệu, cho năm kiểu tóc ở hai khung.
- Ghi số đo vào `so-do.json` và viết `r3/sua/GHI-CHU-CONG-A-BUOC-1.md`, có cột **Chọn khi duyệt**.

Ảnh hiện trạng chụp FigureStage trên Xvfb với `XDG_DATA_HOME` từ `mktemp -d`. Không sửa `art/`, `equipment/` hay code game. Không đọc `archive/` hay `art/archive/`.

**Dừng tại cổng A** và chờ duyệt từng món. Sau khi cả hai món được duyệt, cổng B xuất một PNG dùng chung cho mỗi lớp. Tên tệp không có tiền tố `male_` hay `female_`: `hair_swept.png`, `hat_captain.png`, `hat_captain_back.png`, `hat_captain_mask.png`, kèm icon 192. Ghi gốc theo canvas NV1 sau khi dịch cụm đầu xuống 25 px theo hướng A. Chụp Túi, Nhân vật, Phòng và Cửa hàng ở 960 × 540 và 640 × 360 cho cả hai khung, rồi dừng chờ duyệt cổng B. Claude tích hợp sau khi cổng B được duyệt.
