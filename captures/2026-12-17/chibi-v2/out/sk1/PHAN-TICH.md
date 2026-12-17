# SD-11 · MB-22 · SK1 — Khung avatar và skeleton trận

**Đề xuất duyệt cổng A.** Avatar giữ mặt NV0d ở đúng tọa độ chính diện 1200 × 1800. Dáng và đạo cụ từ cổ xuống đi theo từng Áo. Mặt trong trận theo nét B trên khung ngang Model B, giữ neo mắt, tai, cổ đang chạy. Lấy dáng từ concept và căn lại theo rig, nắm tay, điểm phóng hiện tại. Quyết định mới nhất dùng **T3r, nằm chờ và sáu dáng**. Số đo NV0 trong SK1 phục vụ đối chiếu.

| Xem duyệt | Tệp |
| --- | --- |
| Khung mặt | [Avatar chính diện](khung-mat-avatar.png) · [Mặt trong trận](khung-mat-tran.png) |
| Xương trên ảnh duyệt | [Avatar nam](chong-avatar-nam.png) · [Avatar nữ](chong-avatar-nu.png) · [Trận nam](chong-tran-nam.png) · [Trận nữ](chong-tran-nu.png) |
| Vùng và độ đọc | [Vùng vẽ avatar](vung-ve-avatar.png) · [Cỡ thật trận](co-that-tran.png) |
| Tọa độ và góc | [JSON avatar](skeleton-avatar.json) · [JSON trận](skeleton-tran.json) |
| Nguồn và cách dựng | [Brief](../../SK1-BRIEF.md) · [Thao tác](PROMPTS.md) · [Script](dung-sk1.py) |

## 1. Nguồn và mức chắc chắn

| Nguồn | Cách dùng |
| --- | --- |
| [Ba ảnh NV0d](../nv0d/GHI-CHU-CONG-A.md) | Đo mép áo, viền cổ, trục chi, đế và vị trí đầu. Tâm khớp dưới vải ước lượng khoảng ±5–12 px, tăng khi tóc hay váy che. |
| [Phác NV0c](../nv0c/GHI-CHU-CONG-A.md) và [A1](../../nv0c/khung/so-do-A1.json) | Đối chiếu chính diện và lập Δ theo bảng xương A1. Khi hai nguồn lệch, dùng thân NV0d. |
| [Mốc đầu NV0e vòng 1](../nv0e/GHI-CHU-CONG-A.md) | Mốc tạm cho SK1. Đo lại phần đầu khi vòng 2 được duyệt, nhất là đỉnh tai, mũi và mày nữ dưới mái. |
| [Concept trận nam](../nv0/dang-tran-nam-B.png), [nữ](../nv0/dang-tran-nu.png) | Đo bốn dáng nhìn phải. Hộp sọ dưới nón, tâm vai/hông và chi xa là ước lượng chiếu 2D. |
| [Chân dung B nam](../nv0/chan-dung-nam-B.png), [nữ](../nv0/chan-dung-nu-B.png) | Mẫu mắt, má và nét miệng. Chân dung ba phần tư dùng đối chiếu nhận diện. |
| [Thiết kế chibi v2](../../../../../docs/design/chibi-v2.md#quyết-định-đã-chốt) và [T3r](../../nv2/khung/so-do-T3r.json) | Tách luật avatar và trận. T3r dùng làm khung thân NV2a đã chốt; SK1 giữ số đo NV0 để đối chiếu với neo vận hành. |

## 2. Avatar A1.1

### 2.1. Khớp, độ dài và lệch A1

Gốc trên trái, x sang phải, y xuống dưới. Trái/phải theo phía người xem. Đế mặc định y1560 nằm ngay dưới hàng alpha ≥128 cuối. Sọ y200 lấy theo neo tạm, cao hơn cằm 502 px ở nam và 501 px ở nữ.

| Mốc | Nam áo phông / Δ A1 | Nam ba lỗ / Δ A1 | Nữ / Δ A1 |
| --- | --- | --- | --- |
| Đỉnh sọ | (600, 200) / (+0, +0) | (600, 200) / (+0, +0) | (600, 200) / (+0, +0) |
| Cằm | (600, 702) / (+0, +2) | (600, 702) / (+0, +2) | (600, 701) / (+0, +1) |
| Cổ, giữa miệng Áo | (600, 751) / (+0, +1) | (600, 757) / (+0, +7) | (600, 751) / (+0, +1) |
| Vai trái | (451, 810) / (+1, +0) | (450, 810) / (+0, +0) | (459, 806) / (-1, -4) |
| Vai phải | (746, 810) / (-4, +0) | (745, 810) / (-5, +0) | (740, 806) / (+0, -4) |
| Khuỷu trái | (393, 971) / (-7, +6) | (393, 971) / (-7, +6) | (429, 970) / (+19, +5) |
| Khuỷu phải | (803, 970) / (+3, +5) | (803, 970) / (+3, +5) | (771, 969) / (-19, +4) |
| Cổ tay trái | (386, 1109) / (-4, -6) | (386, 1109) / (-4, -6) | (400, 1124) / (+5, +9) |
| Cổ tay phải | (807, 1110) / (-3, -5) | (807, 1110) / (-3, -5) | (801, 1124) / (-4, +9) |
| Đầu ngón trái | (394, 1223) / (-1, -7) | (394, 1223) / (-1, -7) | (400, 1229) / (+0, -1) |
| Đầu ngón phải | (799, 1223) / (-6, -7) | (799, 1223) / (-6, -7) | (802, 1229) / (+2, -1) |
| Eo | (599, 1020) / (-1, +10) | (599, 1020) / (-1, +10) | (600, 1021) / (+0, +11) |
| Hông trái | (533, 1090) / (+0.5, -10) | (533, 1090) / (+0.5, -10) | (534, 1091) / (+1.5, -9) |
| Hông phải | (666, 1090) / (-1.5, -10) | (666, 1090) / (-1.5, -10) | (666, 1091) / (-1.5, -9) |
| Đáy quần | (599, 1137) / Δy -3 | (599, 1137) / Δy -3 | ≈(600, 1143) / Δy +3 |
| Gối trái | (522, 1286) / (+2, -9) | (522, 1286) / (+2, -9) | (530, 1294) / (+7.5, -1) |
| Gối phải | (676, 1286) / (-4, -9) | (676, 1286) / (-4, -9) | (670, 1294) / (-7.5, -1) |
| Cổ chân trái | (511, 1442) / (-1.5, -8) | (511, 1442) / (-1.5, -8) | (524, 1440) / (+9, -10) |
| Cổ chân phải | (684, 1442) / (-3.5, -8) | (684, 1442) / (-3.5, -8) | (675, 1441) / (-10, -9) |
| Đế trái | (486, 1560) / Δy 0 | (486, 1560) / Δy 0 | (520, 1560) / Δy 0 |
| Đế phải | (712, 1560) / Δy 0 | (712, 1560) / Δy 0 | (681, 1560) / Δy 0 |

Đáy quần nữ bị váy che. (600, 1143) là mốc dựng dưới váy, sai số khoảng ±18 px, đặt theo tỉ lệ hông–gối của hai bản nam. Nam ba lỗ có viền cổ áo thấp hơn, còn ổ đặt đầu dùng chung (600, 751).

| Xương chiếu trên chính diện | Nam áo phông T / P | Nam ba lỗ T / P | Nữ T / P |
| --- | ---: | ---: | ---: |
| Vai–khuỷu | 171.1 px (0.341H) / 169.8 px (0.338H) | 170.8 px (0.340H) / 170.2 px (0.339H) | 166.7 px (0.333H) / 165.9 px (0.331H) |
| Khuỷu–cổ tay | 138.2 px (0.275H) / 140.1 px (0.279H) | 138.2 px (0.275H) / 140.1 px (0.279H) | 156.7 px (0.313H) / 157.9 px (0.315H) |
| Hông–gối | 196.3 px (0.391H) / 196.2 px (0.391H) | 196.3 px (0.391H) / 196.2 px (0.391H) | 203.0 px (0.405H) / 203.0 px (0.405H) |
| Gối–cổ chân | 156.4 px (0.311H) / 156.2 px (0.311H) | 156.4 px (0.311H) / 156.2 px (0.311H) | 146.1 px (0.292H) / 147.1 px (0.294H) |

| Đối chiếu lát cắt | A1 nam / nữ | Nam phông / ba lỗ / nữ NV0d | Sửa A1.1 |
| --- | --- | --- | --- |
| Tâm đường mắt | y550 | y554,25 / y554,25 / y549,75 | Dùng hai tròng riêng theo giới, đo lại sau NV0e vòng 2. |
| Vai ngoài ở y795 | 370 / 338 px | 333 / 331 / ≈305 px | Theo cung vai NV0d. Vai nữ đo theo tay áo dưới tóc. |
| Eo ở y1010 | 220 / 190 px | 235 / 235 / ≈190 px | Dùng tiết diện NV0d, tâm đai y1020 / y1021. |
| Hông ở y1100 | 272 / 281 px | 258 / 258 / 315 px | Tách mốc hông giải phẫu khỏi bề rộng áo quần. 315 px là hình bao váy. |
| Cằm tới đế mặc định | 860 px | 858 / 858 / 859 px | Theo ảnh nguồn. Áo ngồi có thể dùng hình bao khác. |

Giữ độ dài chi của nam áo phông và nữ khi dựng dáng. Chi có thể gập, xoay và ngắn lại trong hình chiếu. Dùng đường vai, eo và hông NV0d làm chuẩn mặc định. Áo được đổi hình bóng, dáng ngồi, đạo cụ và độ phồng từ cổ xuống, với đầu và ổ đặt cổ cố định.

### 2.2. Khung mặt chính diện

Dùng [bảng neo đo trên NV0e V3](NEO-DAU-NV0E-V3.md) cho NV1. Bảng dưới lưu số đo SK1 trước lần cập nhật.

| Neo hoặc vùng | Nam | Nữ | Dùng để |
| --- | --- | --- | --- |
| Sọ, cằm, ổ đặt cổ | (600, 200), (600, 702), (600, 751) | (600, 200), (600, 701), (600, 751) | Tóc, trục đầu và chỗ nối Áo. |
| Chân tóc giữa trán | (600, 509), lọn tới (600, 527) | (600, 484) | Mái, kiểm vành và mặt nạ cắt tóc. |
| Hai tròng T/P | (532, 554), (669, 554.5) | (528.5, 550), (672, 549.5) | Căn tròng theo lòng trắng và mi. |
| Cầu kính | (600.5, 554.25) | (600.25, 549.75) | Tâm hai tròng. Gọng chạm tai theo dáng mặt. |
| Mũi / miệng | (600, 579) / (600, 634) | (600, 578) / (600, 635) | Mũi là neo đề xuất. Miệng theo nét cười mặc định. |
| Đỉnh tai T/P | (436, 529), (759, 528) | (446, 543), (758, 544) | Điểm dựng bù dưới tóc cho nón và càng kính. |
| Dái tai T/P | ≈(458, 635), ≈(745, 635) | ≈(461, 634), ≈(738, 636) | Khuyên và điểm kết thúc càng. |
| Mép mày T/P | ≈(535, 472), (688, 474) | (517, 449), (682, 449) | Mép Nón căn theo mày và chân tóc. Mày trái nữ được dựng bù. |
| Cửa sổ mắt T/P | (463, 467, 116, 139) / (625, 467, 116, 139) | (436, 444, 141, 160) / (622, 444, 141, 160) | Giữ mi, lòng trắng, tròng, đốm sáng và mày trong cửa sổ. |
| Vùng biểu cảm | (466, 575, 270, 102) | (467, 578, 266, 100) | Hộp trang trí Mặt mở tới hai tai (391, 450, 421, 230), đặt dưới mi và kính. |

### 2.3. Vùng vẽ và thứ tự chính diện

Hộp ghi theo (x, y, rộng, cao) trên canvas nguồn. Alpha nằm trong hộp. Mặt nạ cắt tóc vẽ riêng theo từng nón.

| Ô | Nam | Nữ | Điều kiện |
| --- | --- | --- | --- |
| Nón | (315, 45, 575, 710) | (310, 45, 585, 710) | Phần trước và lòng mũ có cùng gốc. Mũ che kín kiểm đường cằm và cổ. |
| Kính | (390, 467, 420, 165) | (405, 445, 390, 175) | Tâm theo hai tròng, càng tới tai và dưới tóc mai. |
| Tóc | (290, 140, 620, 970) | (285, 145, 630, 970) | Tóc dài có lớp sau vai và lọn trước vai. Cho hai lớp chồng ở đường cắt. |
| Cánh | (20, 555, 1160, 920) | Như nam | Gắn theo ổ lưng bộ Áo hay Set đang hiện, dùng cờ ẩn Cánh. |
| Áo | (20, 716, 1160, 1024) | Như nam | Trọn từ cổ xuống, gồm giày và đạo cụ. Rà cả dáng ngồi xe Tay đua. |
| Cấm tay và đạo cụ Áo | (310, 175, 580, 551) | Như nam | Chỉ mép cổ áo được chồng ở (542, 716, 116, 38). |
| Set | Canvas avatar | Như nam | Ảnh vẽ trọn. Chừa chỗ cho Cánh sau Set. |

| Trạng thái | Thứ tự từ sau ra trước |
| --- | --- |
| Bình thường | Cánh → lòng Nón → Tóc sau → Áo → đầu và cổ → trang trí Mặt → miệng/má mặc định hoặc biểu cảm → lòng trắng/mi → tròng nhuộm → điểm sáng → mày → Kính → Tóc trước → vành Nón. |
| Nón có mặt nạ cắt tóc | Áp mặt nạ vùng sát vành. Tóc sau giữ phần gáy và sau vai ở ngoài vùng bị che. |
| Nón che kín mặt | Khi Nón hiện, cờ hide_slots ẩn Tóc trước/sau, Mặt, Mắt và Kính. Lớp đầu nền giữ khối; Nón, Áo, Cánh còn theo lớp. Tháo hoặc ẩn Nón khôi phục các ô theo lựa chọn người dùng. |
| Set đang hiện | Cánh → ảnh Set vẽ trọn. Ô đang đeo vẫn lưu và hiện lại khi ẩn hoặc tháo Set. |
| Chân dung | Cắt theo khung mặt chính diện. Hiện Mặt và Mắt theo luật avatar. |

## 3. Trận

### 3.1. Mặt B và xương thân theo H

H tính theo trục y từ đỉnh sọ dưới nón đến cằm. Khung ngang **1479 × 1464**, H = 732 px trên tờ gốc, tương đương **33,002 đơn vị trận**. Tỉ lệ **1 : khoảng 1,2** là đối chiếu thân đứng trong tài liệu Model B. Khung T3r chọn đầu cùng H, rút thân và chân còn 0,6 lần NV0d, tay theo MB-19. Hình bao nằm/bò đo riêng vì đầu và thân chồng nhau theo tư thế. NV0d cằm–đế khoảng **1,71H**, dùng cho avatar.

| Mốc mặt ngang | Nam | Nữ | Hợp đồng |
| --- | --- | --- | --- |
| Sọ / cằm | y366 / y1098 | Như nam | Hai đường y khóa H. Tọa độ x trên hình là điểm dẫn hướng. |
| Mắt gần, tai, cổ | (922, 790), (605, 862), (700, 1060) | Như nam | Neo cố định giữa các trạng thái. Lật nguyên cụm khi đổi hướng. |
| Chân tóc / mép mày | (883, 655) / (904, 668) | (908, 633) / (908, 640) | Neo đề xuất để rà vành và gọng kính. |
| Mũi, miệng, má | (1040, 823), (944, 938), (978, 885) | (978, 821), (932, 926), (807, 874) | Dùng khi vẽ nét B trong hình bao Model B. |
| Lòng trắng và mi | (812, 699, 163, 177) | (804, 699, 181, 167) | Một mắt gần, cao khoảng 0,23–0,24H. Giữ bề dày mi trên. |
| Tròng | (878, 720, 96, 152) | (880, 720, 80, 146) | Tròng và đồng tử xám cắt theo mi, đốm trắng tách riêng. |
| Biểu cảm | Thường, chớp, khóc, buồn | Cùng hệ neo | Chớp đóng mi và ẩn tròng/đốm. Buồn có mẫu; lần thay art giữ bộ điều phối đang chạy. |

| Xương trên concept | Khoảng chi gần đo được | Dài mẫu dựng | Khi áp vào trận |
| --- | ---: | ---: | --- |
| Cổ–hông | 0,630–0,875H | 0,70H | Gốc cổ theo từng ô atlas. |
| Vai–khuỷu | 0,234–0,334H | 0,30H | Dải tay MB-19 dùng chiều dài danh nghĩa 0,19H. |
| Khuỷu–cổ tay | 0,208–0,582H | 0,24H | Nằm cầm concept vươn mạnh. MB-19 dùng 0,21H, tầm tối đa cả tay 0,40H. |
| Hông–gối | 0,302–0,453H | 0,37H | Giữ điểm tì và hình bao chiếu của từng atlas. |
| Gối–cổ chân | 0,240–0,360H | 0,29H | Đế sát sàn. Góc gập đổi qua hai pha bò. |
| Cổ chân–mũi giày | 0,104–0,249H | 0,19H | Canh đáy giày với sàn chuẩn. |

Độ dài dựng trong bảng trên chỉ dùng so sánh NV0 trong SK1. Khi vẽ thân NV2a, dùng ma-nơ-canh T3r và [brief NV2a](../../NV2-BRIEF.md). Sáu dáng dùng chung cho nam/nữ, ba dáng nằm cầm/nửa/quỳ có thân không tay để MB-19 ghép lên.

| Xương T3r | Dài theo H | Mốc dùng để vẽ |
| --- | ---: | --- |
| Cổ / thân | 0,06 / 0,42 | Gốc cổ khóa theo từng dáng để đầu nối kín. |
| Vai / bắp tay / cẳng tay | 0,07 / 0,19 / 0,21 | Dáng cầm lấy đúng tay MB-19 theo cơ chế. |
| Đùi / cẳng chân / bàn chân | 0,24 / 0,19 / 0,26 | Khung thân 1400 × 800, H300, sàn y700. Khớp ≤9 px, điểm tì ≤4 px, khung bao ra ngoài ≤12 px và hụt vào ≤9 px. |
| Cao đỉnh sọ trên sàn | 1,35H nằm chờ · 1,43H bò A/B · 1,37H nằm cầm · 1,60H nửa · 1,75H quỳ | Ở 640 tương ứng khoảng 29,7 / 31,5 / 30,1 / 35,2 / 38,5 px theo số đo khung. Bản render cần cộng mũ/tóc, kiểm tiếp xúc thật. |

NV2a dùng T3r cho thân. Phân tích NV0 và tờ ghép SK1 phục vụ so dáng/độ đọc; lúc vẽ NV2a lấy ảnh ma-nơ-canh và đồ nền NV0d theo brief riêng. Tay rời dự phòng của StyleB.arm_lengths() có hai đoạn **9,27 / 11,98 đơn vị**, tay xa nhân 0,92. Đây là nhánh riêng với dải MB-19.

### 3.2. Góc từng dáng

Góc độ thuận chiều kim đồng hồ từ +x, y xuống. Mỗi dãy dưới ghi **cổ→hông / vai→khuỷu / khuỷu→cổ tay / hông→gối / gối→cổ chân / cổ chân→mũi giày**, làm tròn. JSON có cả chi xa, góc tương đối, tọa độ và độ dài. Góc này là hướng dựng hình; atlas chọn ảnh theo dáng trong runtime. Với MB-19, điểm cuối đoạn tay trên bảng dựng quy chiếu theo nắm giữ vũ khí.

| Dáng | Góc chi gần nam | Góc chi gần nữ | Nguồn và cách dùng |
| --- | --- | --- | --- |
| Quỳ chờ | 102 / 107 / 48 / 111 / -175 / 138 | 103 / 100 / 50 / 111 / -173 / 135 | Concept để đối chứng. T3r dùng nằm chờ. |
| Bò A | -175 / 127 / 30 / 118 / -178 / 141 | -176 / 123 / 34 / 124 / -176 / 137 | Concept; thay bề mặt trên khung đất 1, giữ tiếp xúc. |
| Bò B | -171 / 122 / -2 / 77 / 158 / 137 | -171 / 116 / -4 / 75 / 162 / 120 | Concept; khung đất 2, đảo pha gần/xa khi bò. |
| Nằm cầm | 168 / 138 / -12 / 169 / 179 / 140 | 165 / 135 / -12 / 169 / -179 / 141 | Concept với hai nắm trống; tham chiếu khối thân trước khi tách tay. |
| Nằm chờ | 151 / 113 / 6 / 108 / -175 / 140 | Dùng chung mẫu rig | Khung đất 0 Model B. Nằm chờ là dáng mặc định đã chốt. |
| Thân cầm súng | 141 / -46 / 37 / 164 / 180 / 153 | Dùng chung mẫu rig | Thân cầm không tay và tay MB-19. Giữ nắm súng hiện tại. |
| Ném nửa | 139 / 54 / -30 / 112 / -162 / 149 | Dùng chung mẫu rig | Khung MB-21 đang có, ước lượng các khớp dưới thân. |
| Quỳ lấy đà | 74 / 51 / 24 / 83 / -167 / 153 | Dùng chung mẫu rig | Khung MB-21 đang có, giữ cổ riêng. Tay và vũ khí theo khung ném. |

Góc dựng T3r dùng trong NV2a theo thứ tự của bảng nguồn. Dãy thân đo từ hông lên cổ, còn bảng NV0 trên đo từ cổ về hông. Tay là bắp tay/cẳng tay/nắm; chân là đùi/cẳng chân/bàn chân. [Tờ sáu dáng T3r](../../nv2/khung/t3r-dang-tran.png)

| Dáng T3r | Thân / cổ / đầu | Tay gần | Chân gần |
| --- | --- | --- | --- |
| Nằm chờ | -6 / -40 / 0 | 60 / -80 / -70 | 133 / 230 / 150 |
| Bò A | -8 / -45 / 0 | 35 / 15 / 10 | 100 / 185 / 160 |
| Bò B | -8 / -45 / 0 | 100 / 10 / 0 | 150 / 200 / 150 |
| Nằm cầm | -6 / -45 / -4 | 95 / -20 / -10 | 130 / 180 / 160 |
| Nửa | -50 / -75 / 0 | -150 / -110 / -90 | 130 / 180 / 180 |
| Quỳ ném | -88 / -90 / 0 | -160 / -120 / -100 | 90 / 180 / 180 |

### 3.3. Độ đọc ở cỡ chơi

| Nội dung | 960 × 540 | 640 × 360 | Kết luận |
| --- | --- | --- | --- |
| P1 ảnh Godot Cầu Vồng đã lưu, nằm chờ | ≈45 px | ≈30 px | Đo trực tiếp mép tóc đến đáy thân có tiếp xúc địa hình, sai số đọc mép khoảng 1–2 px. Đây là mốc đối chứng ở đúng pixel màn hình. |
| H sọ–cằm quy đổi từ rig | 33,0 px | 22,0 px | Camera chỉ tịnh tiến, khung logic 960×540. Viewport 640 thu 2/3. |
| Concept nam ở cùng H, quỳ chờ / bò A / nằm cầm | 78,3 / 52,0 / 53,5 px | 52,2 / 34,7 / 35,7 px | Concept quỳ chờ cao hơn P1 đang chạy 22–33 px ở cùng H. Dùng như đối chứng hình bóng. |
| Concept nữ ở cùng H, quỳ chờ / bò A / nằm cầm | 75,7 / 50,5 / 50,6 px | 50,5 / 33,7 / 33,7 px | Dáng bò thấp gần hơn mốc hiện tại. Giữ đầu và hạ gốc thân theo atlas khi triển khai. |
| Một mắt mở, cao theo cửa sổ đề xuất | ≈7,5–8 px | ≈5 px | Đọc được hướng mặt, mảng sáng/tối và màu chính. Đốm phụ dễ mất ở 640. |
| Tròng, rộng theo khung mẫu | ≈3,6–4,3 px | ≈2,4–2,9 px | Dùng khối màu và một đốm sáng; tránh đòi người chơi phân biệt màu tương cận. |
| Nón và kính | Khối nón và kính bay trên trán đọc được. Kính tròn cũ rộng ≈24 px kể càng. | Vành và khối nón còn rõ. Kính ≈16 px kể cả càng, gọng đậm dễ lẫn vào mi và tóc. | Giữ Nón. Căn tâm mắt/tai, thử gọng đơn giản khi vẽ Kính trận, ưu tiên còn thấy mắt. Ẩn riêng mẫu quá nhỏ cho tới khi có bản ngang đọc được. |

[Cỡ thật](co-that-tran.png) đặt ảnh Godot đã có ở 1×, kèm concept thu theo H = 33/22 và phép thử kính tròn thật của dự án đặt theo mắt chung. Kích thước concept là ghép 2D. Bản mặt SK1 cần một lượt render engine sau khi vẽ art và đưa vào rig.

### 3.4. Lớp trận và nhánh ngoại hình

| Thành phần | Cách ghép |
| --- | --- |
| Lớp sau và thân | Cánh → lòng Nón → Tóc sau → vũ khí đeo (nếu có) → tay xa → thân và Áo. Áo trận dùng hình bóng và bảng màu của bộ, các nhịp đi theo ảnh thân chuẩn. |
| Tay và vũ khí | Vũ khí cầm → tay gần → ngón ôm. Giữ hợp đồng MB-19 và MB-21. Duy trì khóa độ sâu over_head hoặc kneel_over_head của món tương ứng. |
| Lớp đầu | Da đầu → mặt chung theo trạng thái (miệng, má) → lòng trắng/mi → tròng xám nhân màu → đốm trắng → mày → kính nếu đọc được → Tóc trước → Nón trước. |
| Ngoại hình giản lược | Đạo cụ dính Áo, khuyên, hình xăm, hình dán và biểu cảm Mặt mặc của avatar bỏ khỏi trận. Kính có thể bỏ ở từng món nếu mất độ đọc ở 640. Mắt chỉ mang màu tròng và mày khi có bản ngang. |
| Nón che kín mặt | Ẩn Tóc, Mặt, Mắt và Kính theo mũ đang hiện. Tư thế đầu và gốc cổ vẫn hoạt động; phần vỏ Nón lên trên. |
| Set | Cánh → thân/đầu hoặc khung hành động Set vẽ trọn theo rig → vũ khí và tay nếu hợp đồng lớp của dáng yêu cầu. Không ghép đồ đầu và màu tròng của người chơi vào Set. |

### 3.5. Đối chiếu hợp đồng đang chạy

| Điểm kiểm | Mốc trên nhánh đang mở | Hướng áp SK1 |
| --- | --- | --- |
| Cỡ, hitbox và địa hình | FIGHTER_SIZE = (28, 42), HITBOX gốc (−14, −42), GROUND_SINK = 2,0 đơn vị dọc pháp tuyến. | Giữ cả ba và gốc chân. Đo chồng mặt dốc hai hướng với atlas đã có. Hình bao quỳ cao của NV0 vượt khung hiện tại, không chọn làm tư thế nghỉ mặc định. [Luật trận](../../../../../battle/match_rules.gd) · [Rig](../../../../../equipment/avatar_rig.gd) |
| Cổ và vai | StyleB.neck() = (4, −14,58), vai cầm ≈(3,49, −5,75), gốc đặt sprite đầu ≈(3,52, −11,75). MB-21 cổ nửa (3,25, −15,90), quỳ (−10,07, −24,65). | Giữ riêng mốc nối thân và gốc vẽ đầu. Thay hình dưới transform hiện có. Dùng đúng biến thể theo từng thân MB-21. [StyleB](../../../../../equipment/style_b_art.gd) · [Dữ liệu tay](../../../../../art/equipment/body/chuan/hand/hand_layer.json) |
| Nắm tay được brief gọi hold_fist | Nhánh này lấy nắm từ BattleAvatar.fixed_pose() / HandLayer.fist(), thông qua near_fist. Bắn (15,03, −5,09), ném nằm (14,90, −7,58), ngắm ném nửa (15,00, −10,20). | Giữ neo nắm và nòng theo từng lane, crop tay vẫn có gốc chân chung. Kiểm tay dự phòng với StyleB.arm_joints(). [BattleAvatar](../../../../../equipment/battle_avatar.gd) · [HandLayer](../../../../../equipment/hand_layer.gd) |
| Phóng đạn | MatchRules.muzzle_at() lấy điểm phóng catalog hoặc dự phòng (31, −17), Bay dự phòng (21,4, −6,6); ví dụ Lựu Đạn (26,44, −14,3), Sấm Sét (29,0102, −16,7902), Pháo catalog (21,4, −8,6). Phi công có điểm nhả ném quỳ MB-21 (15, −24,25). | Giữ đường truyền điểm phóng của Arena về renderer. Giữ phép lật hướng và xoay theo dốc của offset có khai báo hoặc Bay. Đo riêng điểm nhả MB-21, loạt đạn và flare. [Luật trận](../../../../../battle/match_rules.gd) · [Sân](../../../../../battle/arena.gd) · [Catalog](../../../../../equipment/catalog.json) |
| Biểu cảm và dữ liệu lớp | StyleB.draw_head() dùng canvas ngang và gốc riêng. Bộ điều phối hiện có bình thường, chớp và khóc; KO dùng mắt nhắm. Buồn có texture để preview. | Thêm các lớp mắt và cờ ẩn ở đường ghép. Giữ timing và reset biểu cảm cũ khi thay sprite, giữ Buồn cho preview ở lượt này. [StyleB](../../../../../equipment/style_b_art.gd) · [Bảng lớp](../../../../../art/equipment/body/chuan/layers.json) |

### 3.6. Khung hoạt cảnh

| Hoạt cảnh | Khung áp dụng | Rà khi tích hợp |
| --- | --- | --- |
| Nghỉ và ngắm chưa tích lực | Nằm chờ, vũ khí gắn lưng. Đầu như hiện tại, chớp độc lập. | Dáng quỳ chờ là đối chứng NV0. Giữ khung đất 0 và thực hiện dáng nằm chờ trên T3r. |
| Bò | A/B theo dấu stride, dùng cùng đầu và ô Áo. | Đế và tay tì, lặp và lật hướng, dốc lên/xuống, ngắt bước giữa nhịp. |
| Dùng đạo cụ thường | Khung nghỉ + hiệu ứng và màu của AvatarRig.play_item(). | Đủ cho đạo cụ không cần cử chỉ tay riêng. Bay giữ chuẩn tay giữ máy bay, nhả, bay, tiếp đất đang có. |
| Rút súng, ngắm, bắn, thu | Thân cầm không tay + dải bắn MB-19, animation khoảng lùi và hồi. | Kiểm giật, nòng, ngón ôm, hết lực, hủy lực và phát tiếp trong loạt. |
| Ném, ngồi thấp, quỳ, nằm | Nhánh ném MB-19/21 dùng nằm cầm, nửa, hai nhịp lấy đà, quỳ nhả, hồi về. | Đủ khung cho cơ chế ném. Giữ khung trung gian nửa và phần tay/wind-up, tránh gộp với quỳ chờ. |
| Trúng đòn, hụt, gục | Transform nghiêng/lùi của rig, nháy màu, mặt khóc; KO nhắm mắt và xám. | Đủ để thay art. Kiểm hit nhẹ/mạnh/chí mạng, đóng Băng, ngã khỏi mép và giữ vị trí đất sau hiệu ứng. |
| Thắng/thua | Giữ nhánh finished/winner hiện hành, mặt thường/KO, khung nghỉ. | Thắng kiểu giơ tay hoặc mặt vui mới cần trạng thái và khung riêng. Chưa nằm trong skeleton này. |

## 4. Trình tự áp vào game sau duyệt

| Bước | Tệp và thao tác | Điều kiện chuyển bước |
| --- | --- | --- |
| 0 · Khóa dữ liệu nguồn | Duyệt hình và vùng SK1. Dùng neo đầu đo lại trên [NV0e V3](NEO-DAU-NV0E-V3.md). Chụp trước thay đổi ở bốn vị trí tại hai cỡ. Lưu mốc cổ, gốc chân, hình bao chuẩn và các tọa độ nắm/phóng, dùng cùng loadout. Tra nhánh công việc và [màn hiện hành](../../../../../docs/workflow/ui-refactor.md#màn-hiện-hành) trước khi sửa. | Bản hiện tại có đối chứng về hình và tọa độ. |
| 1 · Thêm pipeline song song | Đưa tài sản đã duyệt vào vùng riêng của art/equipment/body, chuẩn hóa canvas, crop, timing và độ nét. Thêm nhánh schema theo hướng trong art/equipment/body/chuan/layers.json và đọc qua head_layers.gd. Giữ kiểu origin, size, scale cho atlas cũ. Tạo ảnh kiểm thử, chạy fit_check cho vùng hỗ trợ. | Metadata trỏ đến đủ layer và biểu cảm; đường nối cổ và vùng cấm qua kiểm. |
| 2 · Gộp ngoại hình | equipment/catalog.json và catalog.gd thêm ngoại hình Áo trọn bộ, neo chính diện theo giới, Mặt/Mắt và cờ hide_slots của Nón. Dùng khóa Set mới qua alias outfit. Giải bộ ba shirt/pants/boots cũ thành một ngoại hình hiển thị và giữ ID sở hữu, thuộc tính, cường hóa, Hợp thành và từng ô gear cũ trong adapter. Trang bị một Áo mới ghi SKU ngoại hình đầy đủ; số liệu đồ chiến đấu vẫn đọc như trước đợt này. Xử lý Profile/loadout cũ theo phiên bản và chạy được sau khi đọc lặp. | Hồ sơ cũ tải lại đúng, Túi chỉ thấy một ô Áo ngoại hình, số liệu trước/sau giống nhau. Ẩn Nón và Set chỉ tác động khi món đang hiện. |
| 3 · Bật ở avatar và chân dung | equipment/avatar_rig.gd và các helper style_b_art.gd, profile_avatar_art.gd, head_layers.gd, wardrobe_art.gd dựng từ cùng bảng lớp chính diện. Mọi Áo đặt cổ lên socket cố định. Chuyển thẻ Nhân vật, Túi, ghế Phòng và chân dung qua chung đường gọi. Khung riêng có thể tuỳ viền crop, gốc đầu thuộc một hệ. | Hai Áo cùng giới dưới cùng đầu khớp cả pixel. Mũ fullface, Mặt/Mắt, Ẩn Set và Cánh qua kiểm. Khi đổi UI, bỏ đường cũ tương ứng sau khi thay đã qua smoke. |
| 4 · Bật trong trận | equipment/battle_avatar.gd và style_b_art.gd dùng atlas ngang mới và bộ điều phối mặt đang có. art/equipment thêm sáu thân T3r theo atlas, tóc/Nón hai lớp và lòng trắng/tròng/đốm/mày. Giữ thông số MB-19/21. battle/arena.gd chỉ đổi wiring/look nếu cần để đi qua đúng nhánh renderer. Giữ luồng ground_contact, muzzle_world và MatchRules. | Chồng nắm và đầu nòng với đối chứng ở mặt phẳng/dốc, hai hướng. Đế giữ điểm tì, đủ tư thế và các đường phát bắn hiện tại. |
| 5 · Chuyển mặc định | Bật bộ mặc định nam phông hoặc ba lỗ theo loadout, nữ phông và váy/quần trong. Thử Nón che kín, Áo dáng riêng, Set nguyên hình và Cánh. So sánh dữ liệu hồ sơ cũ, tài liệu, sau đó bỏ nhánh hiển thị cũ theo quy trình thay màn và kiểm lại cổng B. | Đạt bảng kiểm phía dưới trước khi hợp nhất phụ thuộc vào game. |

| Nhóm kiểm ở lượt tích hợp | Lệnh hoặc thao tác | Nghiệm thu |
| --- | --- | --- |
| Xếp lớp | godot --headless --path . --script res://tests/avatar_layers.gd | Áo đổi trọn, đầu 1:1, tắt Mặt/Mắt đúng fullface, Set và Cánh chạy, gương trái/phải đúng thứ tự, thử cả hai giới. |
| Mật độ art | godot --headless --path . --script res://tests/art_density.gd | Viền và mật độ atlas khớp, gốc crop đúng, đầu/mi/tròng cùng tỉ lệ và tránh rìa alpha. |
| Import | godot --headless --path . --script res://tests/art_import.gd | Texture mới import được, mipmap và phần trong suốt giữ đúng. |
| UI smoke | godot --headless --path . --script res://tests/ui_smoke.gd | Chọn món, hồ sơ cũ, cửa sổ avatar, thẻ phòng và trận chạy mạch lạc. |
| Phép đo render | 960 × 540 và 640 × 360 trên màn hình ảo. [Quy trình chụp](../../../../../docs/workflow/screen-capture.md) | Thẻ Nhân vật ở ui/player_menu.gd, Túi ở ui/equipment.gd, ghế Phòng ở ui/hub.gd, trận ở battle/arena.gd. Có bộ nền, Tay đua hoặc Áo dáng riêng, Cổ động viên, fullface, Cánh+Set và các dáng nghỉ/bò/cầm. So hai giới, hai hướng, cả mặt sàn phẳng lẫn dốc. |
| Luật khi chạm phần nối | tests/match_rules_items.gd và các kiểm thử hiện có về nhắm, vũ khí, vị trí. | Điểm phóng, kích thước va chạm, Bay, hủy lực và loạt đạn đối chiếu với bước 0. Nếu chỉ thay renderer, kiểm đầu nòng ở cùng vị trí với MatchRules.muzzle_at(). |

| Rủi ro | Phát hiện và xử lý | Cách lùi |
| --- | --- | --- |
| NV0e vòng 2 đổi hộp sọ, tai, mày | Đo lại trục đầu trên PNG duyệt mới. Rà chồng Nón, Tóc, Kính ở cả hai giới. | Giữ ảnh NV0d làm chứng và cập nhật phần neo đầu, thân A1.1 vẫn theo NV0d. |
| Áo tay đua che đầu hoặc crop sai trong ghế | So alpha đạo cụ với vùng cấm, xem cả Túi và ghế 640. Dùng một crop chung cho từng màn. | Tắt Áo mới riêng lẻ và giữ bộ hiển thị cũ qua adapter lúc chuyển. |
| Gộp ngoại hình làm mất đồ, đổi lực chiến hoặc ẩn nhầm | Thử fixture hồ sơ đã mặc ba món có nâng cấp, có Set và từng cờ ẩn. So loadout trước/sau khi lưu lại hai lần. | Giữ hồ sơ cũ nguyên ID và lưu snapshot. Đổi resolver về đọc cũ. |
| Kính che mắt, cắt tóc hở | Thử gọng ở 640, chồng đầu lớp trước/sau, kiểm tắt/bật mũ, quét viền dưới alpha ≥128. | Giữ lớp phụ kiện cũ với đầu cũ, ẩn riêng Kính trận thiếu mẫu phù hợp. |
| Núi/dốc làm lệch cổ tay, vũ khí hoặc hitbox | Phủ mốc chân và nắm trên capture trước/sau. Giữ phép xoay theo dốc và bước world→screen từ Arena. | Bật lại renderer trận cũ độc lập với avatar; reset mapping atlas và giữ nguyên MatchRules. |
| Set mới thiếu khung nửa/quỳ | Chạy toàn chuỗi ném, cầm súng và chết trên đúng Set. Đối chiếu vị trí đeo Cánh. | Dùng Set cũ cho các cơ chế thiếu khung tới khi art có đủ. |

Trong SK1, kiểm JSON, nguồn, tờ PNG và số đo từ ảnh đã lưu. Dừng chờ duyệt **khung mặt avatar, skeleton trận và kế hoạch áp game**.
