# Quy chuẩn thiết kế avatar chibi v2 (SD-11 · MB-22)

Mọi món mới cho avatar chính diện vẽ theo trang này: Áo, Nón, Kính, Tóc, Mặt, Mắt, Cánh. Bản gốc là bộ mặc định [NV0e V3](../../captures/2026-12-17/chibi-v2/out/nv0e-v3/GHI-CHU-CONG-A.md) (nam áo phông, nữ áo phông và váy). Bộ này duyệt cổng A ngày 2026-12-17. Số đo lấy từ [SK1](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md), [neo đầu V3](../../captures/2026-12-17/chibi-v2/out/sk1/NEO-DAU-NV0E-V3.md) và bản tích hợp [NV1](../../captures/2026-12-17/chibi-v2/out/nv1/cong-b/GHI-CHU-CONG-B.md).

Nhân vật trong trận không theo trang này. Khi dựng nhân vật trận, chỉ đọc số T3r trong `skeleton-tran.json` ([Dummy trận NV2](chibi-v2.md#dummy-trận-nv2)).

Mỗi quy định có một mức:

- **Chốt**: người dùng đã duyệt hoặc đã chạy trong game.
- **Đo**: số đo lấy từ bản đã duyệt, dùng làm chuẩn cho món sau.
- **Đề xuất**: chờ người dùng duyệt. Các mục ngưỡng chi tiết và mức che đã được duyệt ngày 2026-12-18.

Tọa độ dùng gốc ở góc trên trái, x sang phải, y xuống dưới. Trái và phải tính theo người xem. Hộp ghi theo dạng (x, y, rộng, cao). H là khoảng từ đỉnh sọ tới cằm, bằng 502 px.

## 1. Khung tranh và mốc dọc

| Mục | Nam | Nữ | Sai số | Mức |
| --- | --- | --- | --- | --- |
| Canvas nguồn | 1200 × 1800 | 1200 × 1800 | 0 | Chốt |
| Trục giữa | x600 | x600 | 0 | Chốt |
| Đỉnh sọ | y200 | y200 | 0 | Chốt |
| Cằm | y702 | y701 | 0 | Chốt |
| Ổ cổ (chỗ ghép Áo) | (600, 751) | (600, 751) | 0 | Chốt |
| Đế (hàng alpha ≥128 cuối) | y1560 | y1560 | 0 | Chốt |
| Cằm tới đế | 858 px, đế ở 1,72H | 859 px | ±2 px | Đo |

Nam và nữ dùng chung mốc dọc. Hai giới chỉ khác bề ngang và độ dài từng đốt chi ([mục 2](#2-thân)). Đầu là phần khóa chặt: mọi lớp đầu giữ nguyên chỗ và cỡ của V3, không co giãn, không xoay. Một Áo có thể đổi dáng, nhưng không được dời đầu.

## 2. Thân

Thân avatar khóa lỏng: Áo được tự chọn dáng, độ phồng và đạo cụ, miễn giữ đúng các điều sau.

### 2.1. Khớp mặc định

Lấy trên NV0d và V3. Sai số tâm khớp dưới vải khoảng ±5–12 px.

| Khớp | Nam | Nữ |
| --- | --- | --- |
| Vai T / P | (451, 810) / (746, 810) | (459, 806) / (740, 806) |
| Khuỷu T / P | (393, 971) / (803, 970) | (429, 970) / (771, 969) |
| Cổ tay T / P | (386, 1109) / (807, 1110) | (400, 1124) / (801, 1124) |
| Đầu ngón T / P | (394, 1223) / (799, 1223) | (400, 1229) / (802, 1229) |
| Eo | (599, 1020) | (600, 1021) |
| Hông T / P | (533, 1090) / (666, 1090) | (534, 1091) / (666, 1091) |
| Đáy quần | (599, 1137) | ≈(600, 1143), bị váy che, ±18 px |
| Gối T / P | (522, 1286) / (676, 1286) | (530, 1294) / (670, 1294) |
| Cổ chân T / P | (511, 1442) / (684, 1442) | (524, 1440) / (675, 1441) |

### 2.2. Độ dài đốt chi (Chốt)

Khi đổi dáng, chi được gập, xoay hoặc ngắn lại theo hình chiếu. Độ dài thật của mỗi đốt giữ như bảng dưới.

| Đốt | Nam | Nữ |
| --- | ---: | ---: |
| Vai–khuỷu | 0,34H (≈170 px) | 0,33H (≈166 px) |
| Khuỷu–cổ tay | 0,28H (≈139 px) | 0,31H (≈157 px) |
| Hông–gối | 0,39H (≈196 px) | 0,41H (≈203 px) |
| Gối–cổ chân | 0,31H (≈156 px) | 0,29H (≈147 px) |

Tay và chân nữ có độ dài khác nam, nên mỗi Áo khóa theo một giới hoặc vẽ riêng cho từng giới.

### 2.3. Bề ngang thân dưới đồ mỏng (Đo)

| Lát cắt | Nam | Nữ |
| --- | ---: | ---: |
| Vai ngoài ở y795 | 333 px | ≈305 px |
| Eo ở y1010 | 235 px | ≈190 px |
| Hông ở y1100 | 258 px | 315 px (hình bao váy) |

Đồ dày (bomber, giáp) được phồng ra ngoài các số này. Không bó thân vào trong các số này.

### 2.4. Vùng vẽ Áo và vùng cấm (Chốt)

- Áo gồm toàn bộ trang phục từ cổ xuống, kể cả giày và đạo cụ dính bộ. Phải nằm gọn trong hộp (20, 716, 1160, 1024).
- Tay và đạo cụ của Áo không vào vùng đầu (310, 175, 580, 551). Chỉ mép cổ áo được chồng lên vùng (542, 716, 116, 38).
- Phần cổ nằm dưới lớp đầu (đoạn cổ khuất sau cằm, mục 6) không tính là lấn vùng đầu.
- **Ngoại lệ cần admin duyệt** (người dùng chốt 2026-12-18): Áo được chèn qua đầu, tóc hay mặt, ví dụ tay giơ cao hay đạo cụ cạnh mặt, nếu admin duyệt riêng món đó. Luật này chỉ áp cho Áo có phần lấn; Áo nằm trong hộp không cần bước duyệt riêng, chỉ qua hai cổng như mọi món.
  - **Admin là người dùng.** Duyệt ở cổng A trên tờ `hop-va-neo.png`, xác nhận lại ở cổng B trên ảnh Godot.
  - Món phải trình kèm ảnh phối với tóc dài và nón rộng nhất đang bán, và ghi rõ phần nào lấn.
  - Khi duyệt, ghi món vào bảng dưới **và** vào danh sách `approved` của [`art/equipment/nv1/fit.json`](../../art/equipment/nv1/fit.json) theo `item_id`. Hai nơi phải khớp nhau.
- **Set không theo quy chuẩn này** (người dùng chốt 2026-12-18): Set là nhân vật trọn vẹn vẽ riêng (đầu, mặt, mắt, tóc, trang phục), không theo khung V3, neo đầu hay hộp ô. Đầu và thân không cần giữ bố cục đứng, đầu được dời, nghiêng, xoay theo dáng. Chỉ giữ canvas 1200 × 1800, điểm chạm đất y1560 và cỡ đầu bằng bộ mặc định ±10%. Hình trận của Set thiết kế riêng theo concept, vẫn theo rig trận. [Thiết kế Set](set-idol-va-cau-thu.md)
- **Kiểm bằng script.** `tools/fit_check.py` báo FAIL khi Áo lấn vùng đầu hoặc ra ngoài hộp mà không có trong `approved`:

  ```bash
  # Cổng A, ảnh hoặc mặt nạ 1200 × 1800 theo tọa độ nguồn V3
  python3 tools/fit_check.py mat-na-nguon-nam.png --fit art/equipment/nv1/fit.json --kind ao --item-id shirt_x
  # Cổng B và sau tích hợp, lớp đã cắt theo layers.json (đã áp hướng A)
  python3 tools/fit_check.py ao-nam.png --fit art/equipment/nv1/fit.json --kind ao_xuat_nam \
    --layers layers.json --item-id shirt_x
  ```

  Loại `ao_xuat_nam`, `ao_xuat_nu` dời vùng đầu theo hướng A (đỉnh y200, cằm y727, cổ nối từ y698) và bỏ qua phần bị lớp đầu của giới đó che. Món có `--item-id` trong `approved` chỉ nhận dòng NOTE.

| Món | Phần chèn | Ngày duyệt |
| --- | --- | --- |
| Áo Cổ động viên (`shirt_nv1_cheerleader`) | Hai pom-pom cạnh đầu, chồng lên tóc và đầu | 2026-12-17 (cổng A và B NV1) |
- Không vẽ phụ kiện gắn lên ngực, hông hay tay như một ô riêng. Món cầm theo bộ vẽ chung lớp Áo.

## 3. Nét và tô

Mực nét lấy theo vật liệu, không dùng đen. Nét tóc là màu tóc giảm sáng, nét da `#6B3A2E`, nét vải là màu vải giảm sáng ([Khóa nét chung](chibi-v2.md#khóa-nét-chung-với-sảnh)). Ánh sáng chiếu từ trên trái. Mép nhận sáng nhạt dần hoặc mất nét, có rim light hẹp. Tô 2–3 tầng, chuyển mềm.

Bề dày nét đo trên ảnh ghép V3 ở canvas 1200 × 1800 (Đo). Quét ngang mỗi 10 hàng. Viền ngoài là dải pixel tính từ mép alpha vào trong, tối hơn 0,72 lần độ sáng nền bên trong. Nét trong là dải tối hơn 0,6 lần nền xung quanh. [Script đo](../../tools/measure_line_width.py)

| Nét | Nam | Nữ | Chuẩn cho món mới |
| --- | --- | --- | --- |
| Viền ngoài đầu và tóc, trung vị | 11 px (tứ phân vị 8–19) | 9 px (9–11) | 8–11 px |
| Viền ngoài thân và tay | 8 px (7–9) | 8 px (7–10) | 7–10 px |
| Viền ngoài chân và giày | 8 px (8–9) | 8 px (8–8) | 7–9 px |
| Nét trong (nếp vải, lọn tóc, mi) | 7 px (4–7) | 7 px (5–8) | 4–7 px, mảnh hơn viền ngoài |

Ghi chú:

- Bản thực tế có viền ngoài dày khoảng 1,2–2 lần nét trong. Tỉ lệ "gấp đôi" trong khóa cũ chỉ là mức trên.
- Mép tóc có chỗ đo được 19 px. Đó là lọn tóc tối chồng lên viền, không phải viền dày.
- Món mới đo bằng cùng script. Mỗi nhóm có trung vị lệch quá ±2 px so với bảng thì phải sửa trước khi trình cổng A.

## 4. Cỡ hiển thị và ngưỡng chi tiết

Avatar vẽ bằng `equipment/nv1_avatar.gd` (`PIXEL` = 59/1380 nhân hệ số khung của `FigureStage`). Đo trên ảnh Godot NV1 ở 640 × 360 (Đo):

| Màn | Đầu, đỉnh sọ tới cằm | 1 px màn hình bằng |
| --- | ---: | ---: |
| Túi, 640 × 360 | ≈27–28 px | ≈18 px canvas |
| Phòng, 640 × 360 | ≈27–28 px | ≈18 px canvas |
| Hai màn trên, 960 × 540 | ≈41 px | ≈12 px canvas |

Từ đó đặt ngưỡng cho món mới (Chốt 2026-12-18):

| Loại chi tiết | Cỡ nhỏ nhất trên canvas | Ở 640 |
| --- | ---: | ---: |
| Chi tiết người chơi phải nhận ra (hình trên áo, khóa nón, gọng kính, biểu tượng) | 54 px (3 px màn hình) | 3 px |
| Chi tiết phụ, mất ở 640 cũng được (đường chỉ, vân vải, đốm phụ) | 18 px | 1 px |
| Khoảng hở giữa hai mảng màu cần tách bạch | 36 px | 2 px |
| Chữ, số | Không dùng | — |

- Một mắt mở rộng khoảng 116 px canvas, tức khoảng 6 px ở 640. Tròng rộng khoảng 70–80 px, tức khoảng 4 px. Màu Mắt phải khác hẳn về sắc độ, không chỉ khác nhau một chút.
- Mỗi món có tối đa ba mảng màu chính, cộng thêm sáng và tối của từng mảng. Hoa văn nhỏ hơn ngưỡng sẽ nhòe thành một màu ở 640.
- Kiểm cổng B bằng ảnh Godot ở cả 960 × 540 và 640 × 360, trên ít nhất Túi và Phòng.

## 5. Món ở đầu

Mỗi món vẽ trên canvas 1200 × 1800, theo tọa độ nguồn V3. Bộ xuất game tự áp [độ dời nối cổ](#6-ghép-đầu-vào-áo). Không tự dời món khi vẽ.

### 5.1. Neo đầu (Chốt)

| Neo | Nam | Nữ |
| --- | --- | --- |
| Tâm tròng T / P | (529, 552,5) / (671,5, 552,5) | (530, 548,5) / (672,5, 549) |
| Mép trên mày T / P | (516, 472) / (687,5, 471) | (509, 449) / (690, 449) |
| Đỉnh tai T / P (ước lượng) | (435, 532) / (760, 532) | (442, 542) / (750, 542) |
| Dái tai T / P (ước lượng) | (451, 632) / (741, 632) | (458, 632) / (735, 632) |
| Cầu kính | (600,25, 552,5) | (601,25, 548,75) |
| Neo nón | (600, 471) | (600, 449) |
| Chân tóc giữa trán | lọn tới (600, 527) | mái tại (600, 484) |
| Sọ trọc rộng nhất | 416 px ở y385 | 416 px ở y389 |

### 5.2. Từng ô

| Ô | Hộp vẽ, nam / nữ | Neo bắt buộc | Mức che (Chốt 2026-12-18) | Lớp |
| --- | --- | --- | --- | --- |
| Nón | (315, 45, 575, 710) / (310, 45, 585, 710) | Neo nón và biên sọ | Mép vành không xuống dưới mép trên mày, trừ mũ che kín. Nón che kín mặt bật cờ `hides_slots` để ẩn Tóc, Mặt, Mắt, Kính (Chốt). Khi đó phải phủ hết sọ, cằm và nối xuống ổ cổ. | Lòng nón sau Tóc sau, vành trước Tóc trước. Nón có vành sát đầu thì vẽ kèm mặt nạ cắt tóc. |
| Kính | (390, 467, 420, 165) / (405, 445, 390, 175) | Cầu kính, càng tới đỉnh tai, nằm dưới tóc mai | Kính trong: gọng không cắt mí trên, không chạm đáy tròng, còn thấy ít nhất 80% tròng. Kính râm được che kín tròng, nhưng tròng kính phải ôm trong cửa sổ mắt. | Trên mày, dưới Tóc trước. |
| Tóc | (290, 140, 620, 970) / (285, 145, 630, 970) | Trục x600, chân tóc giữa trán | Mái không vào cửa sổ mắt (nam (463, 467, 116, 139) và (625, 467, 116, 139), nữ (436, 444, 141, 160) và (622, 444, 141, 160)). Chừa đỉnh tai cho càng kính. Tóc dài tách lớp sau vai và lọn trước vai, hai lớp chồng nhau ở đường cắt. | Tóc sau nằm sau Áo, Tóc trước trên Kính. |
| Mặt | Hộp biểu cảm nam (466, 575, 270, 102), nữ (467, 578, 266, 100). Trang trí mở tới hai tai (391, 450, 421, 230). | Mũi (600, 579 / 578), miệng (600, 634 / 635) | Không đè lòng trắng, mi, tròng. Chỉ hiện ở avatar và chân dung, không vẽ bản trận (Chốt). | Trên đầu, dưới lòng trắng. |
| Mắt | Theo cửa sổ mắt | Tâm tròng | Tròng vẽ xám để nhuộm, trung vị xám khoảng 170–180. Lõi đồng tử tối đa 39, có một đốm sáng. Mày là lớp riêng (Chốt). | Lòng trắng → tròng → sáng → mày. |
| Cánh | (20, 555, 1160, 920) | Ổ lưng của Áo hoặc Set | Không lấn vùng đầu khi nhìn chính diện. | Sau cùng. |

Thứ tự đầy đủ từ sau ra trước: Cánh → lòng Nón → Tóc sau → Áo → đầu và cổ → trang trí Mặt → miệng/má hoặc biểu cảm → lòng trắng/mi → tròng nhuộm → điểm sáng → mày → Kính → Tóc trước → vành Nón (Chốt, [SK1 §2.3](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md#23-vùng-vẽ-và-thứ-tự-chính-diện)).

### 5.3. Độ chi tiết theo ô (Chốt 2026-12-18)

| Ô | Được có | Tránh |
| --- | --- | --- |
| Nón | Một khối hình rõ, viền và một điểm nhấn (huy hiệu, khóa) ≥54 px | Họa tiết lặp nhỏ, chữ, logo thật |
| Kính | Gọng dày ≥18 px (≥1 px ở 640), tròng kính một màu có phản quang | Gọng mảnh dưới 18 px vì sẽ lẫn vào mi và tóc |
| Tóc | Các lọn lớn nhóm theo khối, 2–3 tầng sáng, nét lọn 4–7 px | Sợi tóc rời mảnh hơn 18 px ở mép |
| Mặt | Một hai dấu chính (má dán, vệt, khuyên) ≥36 px | Chi tiết sát mi làm nhòe mắt |
| Mắt | Màu tròng, đốm sáng | Hai màu Mắt gần nhau về sắc độ |

## 6. Ghép đầu vào Áo

Hướng A đã chốt khi tích hợp NV1 (Chốt). Trong bản xuất game, phần cổ của sprite thân kéo lên 18 px sau cằm. Cả cụm đầu hạ 25 px, gồm đầu, mặt, mắt, mày, kính, tóc và nón. Đỉnh sọ trong game nằm ở y225 (`HEAD_RECT` trong `equipment/nv1_avatar.gd`). Thân, tay, đạo cụ và ổ cổ áo giữ tọa độ nguồn.

Quy ước (người dùng chốt 2026-12-18): **vẽ theo tọa độ nguồn V3**, giữ hướng A ở bước xuất; không vẽ lại bản gốc với đầu ở y225. Kịch bản xuất ([`xuat-nv1.py`](../../captures/2026-12-17/chibi-v2/out/nv1/cong-b/xuat-nv1.py), `CHOICES["a"]`) áp độ dời. Nhờ vậy mọi món dùng chung một bộ neo. Áo mới phải có đoạn cổ dài ít nhất 18 px khuất sau cằm.

## 7. Kiểm trước khi trình

| Cổng | Kiểm | Cách |
| --- | --- | --- |
| A | Món nằm trong hộp ô, không vào vùng cấm | Mặt nạ alpha ≥128 so với các hộp ở mục 2.4 và 5.2. Áo: `tools/fit_check.py --kind ao` (mục 2.4) |
| A | Đầu không dời | Lớp đầu và neo trùng V3 theo từng pixel |
| A | Độ dài đốt chi (Áo) | Đo khớp trên ảnh, lệch ≤12 px so với mục 2.2 |
| A | Bề dày nét | `python3 tools/measure_line_width.py <png>`, mỗi nhóm lệch trung vị ≤2 px so với mục 3 |
| A | Đọc ở cỡ nhỏ | Thu ảnh về 1/18 (640) và 1/12 (960) theo nearest, xem còn nhận ra món theo mục 4 |
| B | Khớp lớp trong game | `tools/fit_check.py` (Áo: `--kind ao_xuat_nam` hoặc `ao_xuat_nu` kèm `--layers`), ảnh Godot Nhân vật, Túi, Phòng ở 960 × 540 và 640 × 360 |
| B | Che ô | Nón che kín: ẩn đủ bốn ô, tháo ra thì hiện lại |

## Còn mở

1. Màu nét theo vật liệu mới là quy tắc bằng lời. Cần đo màu nét trung bình theo da, tóc, vải trên V3 nếu muốn kiểm bằng script.
2. ~~Viết lại style-lock theo mục 3 và 4.~~ Xong 2026-12-18: [khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md), mẫu [Áo](../skills/skyline-equipment-art/prompts/outfit.md), [Tóc, Nón, Kính](../skills/skyline-equipment-art/prompts/accessory.md) và [mẫu brief](../workflow/brief-tai-san-hinh.md) đã trỏ về trang này.
