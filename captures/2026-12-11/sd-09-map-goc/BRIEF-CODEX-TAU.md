# Brief Codex: vẽ lại sân Đoàn Tàu Mây (SD-09, hướng B)

Người dùng đã chọn **bố cục hướng B · Toa hai tầng** và đã chốt số đo lối chơi. Bản màu Claude vẽ
bằng code chưa đạt: khối phẳng, thiếu chất liệu, trông như vẽ nhanh. Việc của Codex là **vẽ lại toàn
bộ hình của sân** ở chất lượng tranh game hoàn chỉnh, **giữ nguyên hình học** của bản phác.

Mức hoàn thiện cần đạt là tranh sân của game bắn tọa độ 2D cùng thể loại: tranh vẽ tay nhiều lớp
(trời, cảnh xa, cảnh giữa, đất), chất liệu rõ, đổ bóng mềm bên trong khối, mép đi được sáng rõ, hố
khoét có viền cháy xém. **Chỉ học mức hoàn thiện và cách tách lớp.** Không chép, không tô lại, không
phỏng theo hình, bố cục, đoàn tàu, bảng màu hay tài nguyên của map game khác, kể cả map "Xe lửa" của
DDTank. Thiết kế đoàn tàu, toa và cảnh là của Skyline Duel.

Đợt này **chưa tích hợp**: không sửa `art/`, `battle/`, `ui/`, `tests/`, `equipment/`. Mọi kết quả
ghi vào `captures/2026-12-11/sd-09-map-goc/out/skytrain/codex/`. Không commit.

**Hai cổng duyệt, dừng ở mỗi cổng:**
1. **Cổng A · Concept** (mục 6): tranh toàn sân và các tờ đo. Trình xong thì **dừng**, chờ người dùng duyệt.
2. **Cổng B · Bản nháp ingame** (mục 7): chỉ làm khi cổng A đã duyệt. Trình xong thì **dừng**.

## 1. Đọc trước

- [Brief hai sân](BRIEF.md): mục 3 (D1–D4 đã chốt; D2 là ảnh đất PNG alpha làm nguồn duy nhất của va chạm), mục 6 (nghiệm thu)
- [Ghi chú ba hướng](out/skytrain/a/GHI-CHU.md) và [ghi chú hướng B](out/skytrain/a/GHI-CHU-B.md): số đo, lệnh dựng lại
- `docs/workflow/asset-requests.md` (hai cổng duyệt), `docs/skills/skyline-equipment-art/prompts/style-lock.md` (nét viền, ánh sáng từ trên trái; viền khoảng 1,5 px màn hình ở 1080p)
- `battle/rainbow_art.gd`, `battle/skyport_art.gd`: hai sân đang có, để thấy cỡ nhân vật và khung camera
- Ảnh nhân vật trận thật ở cỡ 1:1: `out/skytrain/a/mau-b/san-nhan-vat.png`

## 2. Đầu vào: bản phác đã duyệt bố cục

Chỉ dùng phần **hình học** của các tệp sau. Màu và chi tiết của bản phác không phải đích.

| Tệp | Dùng để |
| --- | --- |
| `out/skytrain/a/huong-b/dat.png` | Mặt nạ đất khoét được (alpha). Đây là khuôn hình học: toa, sàn nối, dốc, vòm kính, ống khói, chòi canh. |
| `out/skytrain/a/huong-b/nen-cung.png` | Mặt nạ đất bất hoại: đệm mây dưới từng toa |
| `out/skytrain/a/huong-b/bo-cuc.json`, `chan.json` | Vị trí toa, khe, điểm đứng; khoảng x của vật chắn có ý |
| `out/skytrain/a/b/02-va-cham.png` | Bản phác có ghi số: nóc 610, nóc toa giữa 520, dốc 45°, khe 20–24, điểm đứng |
| `out/skytrain/a/mau-b/san-nhan-vat.png` | Cỡ nhân vật thật (thân 28 × 42) so với toa |
| `out/skytrain/a/01-ba-huong.png` | Ba hướng đã trình; người dùng chọn B |

Công cụ và script dùng lại: `out/cong-cu/alpha_to_terrain.py` (alpha → `Rect2`, báo lỗi),
`out/skytrain/a/do-luot.gd` (đo bằng `MatchRules`), `chup-nhan-vat.gd` (ghép nhân vật trận thật),
`dung-to-b.py` (dựng tờ). Chép sang thư mục `codex/` rồi đổi đường dẫn đầu vào, không sửa bản gốc.

## 3. Mô tả sân (định hướng hình)

**Ý tưởng.** Một đoàn tàu hơi nước nhỏ, đồ chơi mà sang, chạy trên những đệm mây xuyên qua tầng trời
Skyline lúc nắng chiều sớm. Người chơi đứng trên nóc toa. Cảm giác đang chạy nhờ mây xa trôi, vệt gió
và khói, còn địa hình đứng yên.

| Phần | Mô tả |
| --- | --- |
| Đầu máy (trái, x 20–290) | Tông đỏ san hô và đồng thau. Nồi hơi có vòng đai đinh tán, ống khói loe miệng (vật chắn sau lưng P1), đèn pha tròn, cabin ô kính phía sau. Có thể thêm mũi gạt nhỏ ở mép trái nếu công cụ vẫn báo 0 lỗi. |
| Toa khách 2 (x 314–560) | Tông xanh trời. Gỗ sơn có nẹp, ô cửa bo góc phản sáng, rèm. |
| Toa hai tầng giữa (x 584–856) | Tông vàng mật ong. Hai hàng cửa sổ, hai đầu là **cầu thang dốc 45°** lát ván có tay vịn vẽ dán sát dốc (không nhô ra khỏi khối), nóc phẳng y 520, vòm kính nhỏ trên đỉnh. Đây là điểm nhấn của sân. |
| Toa khách 4 (x 880–1126) | Tông xanh bạc hà, cùng kiểu toa 2. |
| Toa cuối (phải, x 1150–1420) | Tông tím oải hương. Chòi canh có cửa sổ (vật chắn sau lưng P2, đối xứng ống khói), đèn đuôi đỏ. |
| Sàn nối mỗi đầu toa | Ván gỗ dày 16 px, nhô 36 px, đọc rõ là chỗ mỏng, dưới là khoảng trống. |
| Bánh, gầm | Bánh thép có nan, khung gầm tối, ray mảnh trên đệm mây. |
| Đệm mây dưới từng toa (bất hoại) | Mây dày đặc, đáy bo, bóng tím nhạt; nhìn khác mây trời để người chơi hiểu là chỗ cứng. Không vươn qua khe. |
| Trời và cảnh xa | Trời xanh chuyển vàng cam nhạt gần chân trời, mặt trời thấp sau mây, biển mây xa nhiều tầng, vài đảo nổi rất xa mờ đi theo phối cảnh khí quyển. |
| Mây gần | Dải mây trôi sát đáy, vẽ trước nhân vật, không che đệm mây quá một nửa. |
| Khói, vệt gió | Khói ống khói kéo về sau, vệt gió ngang mảnh. Lớp trang trí, không va chạm. |

**Đọc được ở 640 × 360:** khe, sàn nối, dốc, nóc toa giữa và nhân vật phải tách khỏi nền. Mép trên
của mọi mặt đi được có một dải sáng (viền nắng) để người chơi thấy chỗ đứng.

## 4. Cách xử lý hình (kỹ thuật)

Giống cách các game cùng thể loại làm sân: **một ảnh đất vừa là hình vừa là va chạm**, hố khoét xóa
pixel trên chính ảnh và vẽ viền hố lên mép vừa khoét.

| Lớp | Tệp | Va chạm | Ghi chú |
| --- | --- | --- | --- |
| Trời | `troi.png` 1440 × 810 | không | Có thể rộng hơn để cuộn parallax; ghi tỉ lệ cuộn đề xuất |
| Cảnh xa | `canh-xa.png` | không | Biển mây, đảo nổi xa; parallax chậm |
| Đệm mây | `nen-cung.png` 1440 × 810 | **bất hoại** | Alpha > 100 là đất |
| Đất | `dat.png` 1440 × 810 | **khoét được** | Đoàn tàu; alpha > 100 là đất; mép alpha cứng, không bán trong suốt lem ra ngoài viền |
| Trang trí | `trang-tri.png` | không | Khói, cờ, đèn sáng |
| Mây gần | `may-gan.png` | không | Vẽ trước nhân vật |
| Viền hố | `vien-ho.png` | không | Vòng viền cháy xém cho mép hố; cổng B dùng để vẽ lên mép sau khi xóa pixel. Thêm bản cho hố thang Lu Gạch. |
| Ruột khối | `ruot.png` (tùy chọn) | không | Màu và vân bên trong thân toa lộ ra ở thành hố, nếu viền hố không đủ |

Yêu cầu ảnh:
- Cỡ thật 1:1 cho sân 1440 × 810. Sinh ảnh lớn hơn rồi thu nhỏ, không phóng ảnh nhỏ lên. Không có
  chi tiết nhỏ hơn 2 px ở cỡ thật.
- Ánh sáng từ trên trái, viền tối đều như khóa phong cách, độ dày viền hợp với nhân vật đứng trên.
- Đất và đệm mây tách nền sạch (tạo trên nền `#00ff00` rồi tách, hoặc vẽ thẳng lớp trong suốt). Viền
  lem xanh thì sinh lại.
- Không chữ, không logo, không nhân vật trong ảnh lớp.

## 5. Hình học phải giữ

Ảnh mới là nguồn va chạm, nên các số dưới đo lại bằng `alpha_to_terrain.py` trên ảnh mới, không sửa
tay `terrain.json`.

| Mục | Giá trị | Sai số |
| --- | --- | --- |
| Sân | 1440 × 810 | 0 |
| Năm khối toa (x) | 20–290, 314–560, 584–856, 880–1126, 1150–1420 | ±4 |
| Nóc toa thường, chỗ đứng | y 610 | ±2 |
| Nóc toa giữa | y 520, rộng phẳng x 674–766 | ±4 |
| Dốc toa giữa | 45°, mỗi cột 4 px lên ≤ 7 px | công cụ báo 0 lỗi |
| Khe nối toa | 20–24 px, thông xuống đáy ảnh | ≥ 20, ≤ 28 |
| Sàn nối | dày 16, nhô 36 mỗi đầu toa, dưới trống | dày ±2 |
| Vật chắn | ống khói x 84–118 tới y 548; chòi canh x 1322–1356 tới y 548; vòm kính x 692–748 tới y 482 | ±4, đối xứng |
| Điểm đứng | P1 (200; 610), P2 (1240; 610) | 0 |
| Đối xứng chức năng | lệch lực trúng hai phía ≤ 2% mọi góc, gió 0 và ±4 | đo bằng `do-luot.gd` |

Chi tiết nhô trên mặt đi được (đinh tán, nẹp) không cao quá 3 px; công cụ phải vẫn báo 0 bậc > 7 px
ngoài `chan.json`.

## 6. Cổng A · Concept (`codex/a/`)

1. **Tranh toàn sân** `00-concept.png` 1440 × 810, đủ lớp ghép, hai nhân vật ở điểm đứng (ghép bằng
   `chup-nhan-vat.gd` sau khi tách lớp, không để AI vẽ nhân vật).
2. **Tờ so bản phác** `01-so-phac.png`: tranh mới cạnh `out/skytrain/a/mau-b/san-nhan-vat.png`, và
   viền va chạm bản phác vẽ đè lên tranh mới. Ghi chỗ lệch quá sai số mục 5.
3. **Lớp tách** `02-lop.png`: từng lớp ở mục 4 trên nền caro, kèm `vien-ho.png` thử trên ba hố r28 và
   một hố thang ở nóc toa 2 và dốc toa giữa (vẽ bằng script: xóa pixel rồi dán viền).
4. Các tờ 02–06 như bản phác (`dung-to-b.py`): va chạm sinh từ ảnh mới, báo lỗi công cụ, cỡ chơi
   960 × 540 và 640 × 360 với minimap, lượt bắn và đi bộ (`do-luot.gd` trên `terrain.json` mới), thẻ sảnh 296 × 150.
5. `GHI-CHU.md`: prompt đã dùng (chép vào `codex/PROMPTS.md`), số đo, bảng sai số mục 5, điểm cần người dùng chọn.

Nhãn, số, thước, quỹ đạo vẽ bằng script. **Dừng** chờ duyệt.

## 7. Cổng B · Bản nháp ingame (`codex/b/`)

Chỉ làm khi cổng A đã duyệt.
- Cảnh preview Godot tạm trong `captures/` nạp các lớp ảnh, va chạm `terrain.json` sinh từ ảnh,
  `MatchRules` thật. Camera cuộn như trận, parallax theo tỉ lệ đề xuất.
- Khoét hố trên ảnh: mỗi vụ nổ xóa pixel `dat.png` theo đúng hình hố của luật (tròn, thang), dán
  `vien-ho.png`, cập nhật vùng texture một lần. Sau 6 hố, ảnh đất còn lại và `Rect2` của luật lệch
  ≤ 1 cột 4 px.
- Chụp 960 × 540 và 640 × 360 trên màn hình ảo (`docs/workflow/screen-capture.md`): đầu trận hai
  phía, giữa trận sau 6 hố, một ca rơi ở sàn nối, minimap. GIF một lượt bắn mỗi phía.
- Bench như `tools/captures/sd09_ddtank_bench.gd`: ms mỗi px đi, mỗi nhịp đạn, mỗi lần khoét (luật
  và ảnh riêng), một khung vẽ có parallax.
- `GHI-CHU-INGAME.md`: lệch so với concept, số đo, việc cần làm khi tích hợp.

**Dừng** chờ duyệt. Tích hợp vào game do Claude làm sau.

## 8. Nghiệm thu

- Tranh đạt mức hoàn thiện mục 3–4: chất liệu, đổ bóng trong khối, viền nắng mặt đi được, nhiều lớp
  chiều sâu; người dùng duyệt.
- Bố cục, đoàn tàu và cảnh là thiết kế riêng, không giống map game khác.
- Va chạm sinh hoàn toàn từ ảnh, công cụ báo 0 lỗi; số đo trong sai số mục 5.
- Lệch lực hai phía ≤ 2%; đi bộ lên nóc toa giữa; khoét r28 dưới chân trên sàn nối thì rơi.
- Khe, sàn nối, dốc, nhân vật đọc được ở 640 × 360.
- Cổng B: nhịp đạn nặng nhất < 2 ms, một khung vẽ cả sân < 4 ms trên máy dev.

## 9. Ràng buộc

- Không chép hình, bố cục, tên riêng, ảnh, hiệu ứng hay âm thanh của game khác. Không mở hay dùng ảnh
  map DDTank, Gunny làm tham chiếu vẽ; `07-so-1026.png` chỉ để kiểm khác bố cục.
- Không sửa `art/`, `battle/`, `ui/`, `tests/`, `equipment/`; không đổi luật, vũ khí, thể lực.
- Không commit. Không sửa Bến Mây, Mái nhà, Cầu Vồng.
- Dừng đúng ở hai cổng.

## 10. Prompt mẫu (lớp đất)

```
Tranh nền game 2D bắn tọa độ, góc nhìn ngang, cỡ 2880 x 1620 (thu về 1440 x 810).
Một đoàn tàu hơi nước nhỏ năm khối trên các đệm mây riêng, đúng bố cục ảnh khuôn đính kèm
(giữ nguyên vị trí, độ cao nóc, khe hở giữa các toa, sàn nối mỏng hai đầu toa, toa giữa hai tầng
có cầu thang dốc 45 độ hai bên và vòm kính trên đỉnh, ống khói bên trái, chòi canh bên phải).
Đầu máy đỏ san hô đồng thau, toa xanh trời, toa giữa vàng mật ong, toa xanh bạc hà, toa cuối tím
oải hương. Chất liệu rõ: gỗ sơn có nẹp, kim loại đinh tán, kính phản sáng; bóng mềm bên trong khối,
dải sáng nắng ở mép trên các mặt đứng được. Ánh sáng từ trên trái, nét viền tối đều, phong cách
casual vẽ tay tươi sáng, hợp nhân vật chibi.
Chỉ vẽ đoàn tàu và đệm mây, không trời, không chữ, không logo, không nhân vật.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên tranh.
```

Đính kèm: `huong-b/dat.png` + `huong-b/nen-cung.png` ghép làm ảnh khuôn, và `mau-b/san-nhan-vat.png` để
thấy cỡ nhân vật. Trời, cảnh xa, mây gần, khói, viền hố sinh bằng prompt riêng, ghi vào `PROMPTS.md`.
