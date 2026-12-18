# SD-11 · MB-23 · D1 · Tờ trình dummy trận

Nhánh `sd-11/mb23-dummy`. Chờ duyệt cỡ thân, sáu dáng và cách xử lý dải máu trước D2.

| Tờ | 960 × 540 | 640 × 360 |
| --- | --- | --- |
| Ba mức thân và Model B cùng vị trí, sạch, có ô phóng 3× | [960](ba-muc-960.png) | [640](ba-muc-640.png) |
| Sáu dáng k = 0,60, hai hướng trên Đền Đỉnh Gió | [960](sau-dang-k060-960.png) | [640](sau-dang-k060-640.png) |
| Sáu dáng k = 0,72, hai hướng trên Đền Đỉnh Gió | [960](sau-dang-k072-960.png) | [640](sau-dang-k072-640.png) |
| Sáu dáng k = 0,85, hai hướng trên Đền Đỉnh Gió | [960](sau-dang-k085-960.png) | [640](sau-dang-k085-640.png) |

[Dải máu 3×](dai-mau.png) · [Đảo ghế P1 nữ, P2 nam](doi-ghe.png) · [Neo đầu C0a](dau-neo.png) · [PNG gốc và số đo Godot](godot/) · [Script dựng tờ](dung-to.py)

## 1. FK đối chiếu T3r

Sai lệch Euclid lớn nhất của từng dáng, sau khi quy `khop_H` và FK về chung gốc hông. Phép so diễn ra trước khi đặt đáy capsule lên đường tì. Ngưỡng 0,01 H.

| Dáng | Khớp lệch nhất | Sai lệch (H) |
| --- | --- | ---: |
| Nằm chờ | `khuyu_x` | 0.00077 |
| Bò A | `vai_x` | 0.00093 |
| Bò B | `vai_x` | 0.00093 |
| Nằm cầm | `goi_x` | 0.00076 |
| Nửa | `goc_co` | 0.00059 |
| Quỳ | `goi_x` | 0.00049 |

Ở 0,60 dùng `xuong` làm chuẩn đối chiếu. Tích trực tiếp `xuong_nv0d × 0,60` cho đùi 0,234 H, cẳng chân 0,186 H và bàn chân 0,216 H. T3r lần lượt lưu 0,24, 0,19 và 0,26 H. Hai mức 0,72 và 0,85 dùng tích trực tiếp cho cổ, thân và chân. Tay, nắm, giày và bề dày giữ như T3r.

## 2. Neo đầu C0a

Neo đặt ở dưới tai, phía sau đáy hàm và ngay trên hàng cằm. Gốc ảnh ở góc trên trái. Gốc xoay đặt đúng `goc_co`, tức (0, 0) so với cổ. Tâm được đo theo trọng số alpha ở góc đầu 0°, dùng để so với tâm oval NV2 (3,30, −14,80). Dòng nữ có cả số đo giới hạn ở vùng sọ–cằm để thấy ảnh hưởng của đuôi tóc.

| Đầu | Neo trên C0a (px) | Neo trong PNG 4× (px) | Tâm tương đối với cổ | Lệch tâm oval |
| --- | --- | --- | --- | ---: |
| Nam | (596, 684) | (69,94, 130,69) | (+0,11, −15,17) | 3,21 |
| Nữ, đủ tóc | (619, 687) | (75,09, 129,89) | (−3,28, −9,92) | 8,19 |
| Nữ, tới sau hàng cằm 5 px | (619, 687) | (75,09, 129,89) | (−1,47, −14,97) | 4,77 |

Tóc lùi kéo tâm ra sau ở cả hai đầu. Đuôi tóc nữ kéo tâm xuống thêm khoảng 5 đơn vị. Giữ neo giải phẫu để đầu quay quanh điểm nối cổ. PNG thu Lanczos theo H sọ–cằm = 132 px và Godot vẽ 0,25× với lọc linear.

## 3. Hình bao trên sàn phẳng

Đo riêng đầu nam ở P1 và nữ ở P2 trên Tàu Mây, cả hai ghế có độ dốc 0°. X quy về hướng phải và gốc tiếp xúc. Hình bao lấy thân kể cả viền 0,7 và vùng alpha đầu từ 32/255. Chiều cao và phần vượt tính từ mức tì và trần hitbox 42. Hở HP = đỉnh vùng alpha đầu trừ mép dưới thanh HP theo trục y hướng xuống. Số âm nghĩa là hai vùng lấn nhau theo chiều cao.

| k | Dáng | X P1 | Cao P1 | Vượt P1 | Hở HP P1 | X P2 | Cao P2 | Vượt P2 | Hở HP P2 |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0,60 | Nằm chờ | -20.77…33.31 | 45.44 | 3.44 | +5.56 | -20.77…30.28 | 45.25 | 3.25 | +5.75 |
| 0,60 | Bò A | -21.16…34.91 | 48.52 | 6.52 | +2.48 | -21.16…34.91 | 48.32 | 6.32 | +2.68 |
| 0,60 | Bò B | -21.16…34.91 | 48.52 | 6.52 | +2.48 | -21.16…34.91 | 48.32 | 6.32 | +2.68 |
| 0,60 | Nằm cầm | -20.47…32.10 | 46.22 | 4.22 | +4.78 | -20.47…29.03 | 45.92 | 3.92 | +5.08 |
| 0,60 | Nửa | -21.29…28.19 | 54.06 | 12.06 | -3.06 | -21.29…28.19 | 53.86 | 11.86 | -2.86 |
| 0,60 | Quỳ | -17.00…18.98 | 59.23 | 17.23 | -8.23 | -18.29…18.98 | 59.03 | 17.03 | -8.03 |
| 0,72 | Nằm chờ | -22.82…36.37 | 46.94 | 4.94 | +4.06 | -22.82…33.34 | 46.74 | 4.74 | +4.26 |
| 0,72 | Bò A | -23.35…37.66 | 49.60 | 7.60 | +1.40 | -23.35…37.66 | 49.40 | 7.40 | +1.60 |
| 0,72 | Bò B | -23.35…37.66 | 49.60 | 7.60 | +1.40 | -23.35…37.66 | 49.40 | 7.40 | +1.60 |
| 0,72 | Nằm cầm | -22.47…35.13 | 47.82 | 5.82 | +3.18 | -22.47…31.93 | 47.52 | 5.52 | +3.48 |
| 0,72 | Nửa | -23.35…29.97 | 57.60 | 15.60 | -6.60 | -23.35…29.97 | 57.40 | 15.40 | -6.40 |
| 0,72 | Quỳ | -17.34…19.08 | 63.74 | 21.74 | -12.74 | -18.19…19.08 | 63.54 | 21.54 | -12.54 |
| 0,85 | Nằm chờ | -25.33…39.69 | 48.71 | 6.71 | +2.29 | -25.33…36.65 | 48.52 | 6.52 | +2.48 |
| 0,85 | Bò A | -26.05…40.63 | 51.85 | 9.85 | -0.85 | -26.05…40.63 | 51.66 | 9.66 | -0.66 |
| 0,85 | Bò B | -26.05…40.63 | 51.85 | 9.85 | -0.85 | -26.05…40.63 | 51.66 | 9.66 | -0.66 |
| 0,85 | Nằm cầm | -24.91…38.42 | 49.72 | 7.72 | +1.28 | -24.91…35.22 | 49.42 | 7.42 | +1.58 |
| 0,85 | Nửa | -25.89…31.90 | 61.60 | 19.60 | -10.60 | -25.89…31.90 | 61.40 | 19.40 | -10.40 |
| 0,85 | Quỳ | -18.78…19.18 | 68.84 | 26.84 | -17.84 | -18.78…19.18 | 68.65 | 26.65 | -17.65 |

Đuôi tóc nữ vượt đường tì ở bốn dáng thấp. Ở 0,72, hai dáng bò vượt 3,85 và hai dáng nằm vượt 6,42–6,51 đơn vị. Phần mặt và sọ vẫn trên đường tì ở sàn phẳng. Giữ đuôi tóc C0a nguyên trong D1 để nhìn đúng mức che thân của nguồn đã duyệt.

## 4. Góc và thứ tự vẽ

Giữ sáu bộ góc T3r. Chạm sàn bằng đáy khối trước khi vẽ đầu. Thân dùng màu ghế HUD P1 `#72e1ce`, P2 `#ffc17d`. Chi xa tối hơn 35%. Đầu C0a là một sprite gồm cả tóc. Lớp chỉ dẫn dùng hitbox luật, đường tì, xương, khớp và điểm phóng từ Arena. Dải máu luôn đi qua đường vẽ của Arena, kể cả trên bản sạch.

## 5. Kiểm điểm phóng, dữ liệu cầm và ảnh

Cả ba mức đạt phép so `fixed_pose()` với Model B ở từng ghế và phép so `MatchRules.muzzle_at()` với mốc ghi trước khi thay rig. Kiểm trên cả hai sân, theo từng hướng đã chụp. Dốc P1 ở Đền Đỉnh Gió là 38,07°. P1 ở x = 273 trên Tàu Mây đứng sát mép toa. Các bản `quay-trai` đổi hướng hai ghế và dùng ngay điểm phóng luật tương ứng.

292 PNG gồm bản có chỉ dẫn, bản sạch, bộ đảo ghế ở 0,72 và bốn ảnh Model B cùng vị trí. Chụp qua Xvfb. `check_archive_refs` đạt. `ui_smoke_battle` đạt.

## 6. Đọc hình ở 640 × 360

- **0,60**: thân nam lọt thỏm dưới đầu ở dáng nghỉ. Ở đầu nữ, đuôi tóc che gần hết chỗ nối đầu–thân. Cẳng tay và gối gần giúp phân biệt bò A/B, nhưng hai dáng vẫn dễ nhầm trong một ảnh tĩnh.
- **0,72**: thấy đoạn lưng giữa đầu và chân rõ hơn ở cả hai ghế. Hai dáng bò vẫn có gần như cùng hình bao. Khi đặt cạnh nhau, thấy rõ khác biệt ở gối và giày gần/xa, nhất là P1. Nằm chờ có tay thu dưới đầu, nằm cầm có nắm tay đưa ra trước. Đầu nữ làm khác biệt này kém rõ hơn.
- **0,85**: tay gần, gối và lưng đều rõ hơn. Dải máu bắt đầu cắt đỉnh tóc cả ở hai dáng bò trên sàn phẳng. Thân nữ cũng dễ thấy hơn nhưng đuôi tóc vẫn che một phần.

## 7. Đề xuất để duyệt

- **Q1** chọn **0,72**. Mức này cho thêm lưng và chân dễ đọc so với 0,60, trong khi hai dáng bò vẫn còn 1,40–1,60 đơn vị hở dải máu trên sàn phẳng.
- **Sáu dáng** giữ các góc đang trình. Đọc bò A/B thêm bằng nhịp chuyển giữa hai khung khi dựng skeleton và hoạt ảnh.
- **Q4** nâng dải máu theo đỉnh hình bao. Ở 0,72 trên sàn phẳng, dáng nửa đè 6,40–6,60 và dáng quỳ đè 12,54–12,74 đơn vị theo chiều cao. Đo đỉnh hình bao sau xoay dốc rồi cộng khoảng hở cho cả cụm tên và máu. Cách này giữ được khác biệt hình dáng giữa nửa và quỳ.

## 8. Tệp thay đổi

- Thêm `tools/captures/sd11_mb23_dummy.gd` và UID chuyển từ bản NV2.
- Xóa `tools/captures/sd11_nv2_dummy.gd` và đường dẫn UID cũ.
- Cập nhật dòng MB-23 trong `docs/STATUS.md`, mục Dummy trận NV2 trong `docs/design/chibi-v2.md` và các dòng D1 trong `docs/plan/sd-11-mb23-nhan-vat-tran.md`.
- Thêm tờ trình, `dung-to.py`, hai đầu gốc và hai PNG 4× kèm tọa độ neo trong `nguon/`, PNG gốc và số đo trong `godot/`.
