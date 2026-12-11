# Brief Codex: vẽ sân Đền Đỉnh Gió (SD-09)

Claude đã dựng **bố cục phác khối đề xuất** và đo bằng luật thật. Việc của Codex là **vẽ toàn bộ hình
của sân** ở chất lượng tranh game hoàn chỉnh, **giữ nguyên hình học** của bản phác. Không vẽ hình
bằng code (khối phẳng tô màu đã bị người dùng chê ở sân tàu): hình phải là tranh sinh bằng công cụ
tạo ảnh, script chỉ dùng để tách nền, làm sạch alpha, đo và dựng tờ.

Mức hoàn thiện cần đạt là tranh sân của game bắn tọa độ 2D cùng thể loại: tranh vẽ tay nhiều lớp
(trời, cảnh xa, cảnh giữa, đất), chất liệu rõ, đổ bóng mềm bên trong khối, mép đi được sáng rõ, hố
khoét có viền vỡ. **Chỉ học mức hoàn thiện và cách tách lớp.** Không chép, không tô lại, không phỏng
theo hình, bố cục, kiến trúc, bảng màu hay tài nguyên của map game khác, kể cả map "Olympus" hay bất
kỳ map DDTank, Gunny nào. Đền, núi và cảnh là thiết kế của Skyline Duel.

Đợt này **chưa tích hợp**: không sửa `art/`, `battle/`, `ui/`, `tests/`, `equipment/`. Mọi kết quả
ghi vào `captures/2026-12-11/sd-09-map-goc/out/wind-temple/codex/`. Không commit.

**Hai cổng duyệt, dừng ở mỗi cổng:**
1. **Cổng A · Concept** (mục 6): tranh toàn sân và các tờ đo. Trình xong thì **dừng**, chờ người dùng duyệt.
2. **Cổng B · Bản nháp ingame** (mục 7): chỉ làm khi cổng A đã duyệt. Trình xong thì **dừng**.

## 1. Đọc trước

- [Brief hai sân](BRIEF.md): mục 2 (cột Đền Đỉnh Gió), mục 3 (D1–D4; D2 là ảnh đất PNG alpha làm nguồn duy nhất của va chạm; D3 chân núi bất hoại), mục 6 (nghiệm thu)
- [Ghi chú bố cục đền](out/wind-temple/a/GHI-CHU.md): số đo, hai điểm người dùng có thể đổi, lệnh dựng lại
- [Brief Codex sân tàu](BRIEF-CODEX-TAU.md): cùng quy trình, cùng cách tách lớp; đền làm theo đúng khuôn đó
- `docs/workflow/asset-requests.md` (hai cổng duyệt), `docs/skills/skyline-equipment-art/prompts/style-lock.md` (nét viền, ánh sáng từ trên trái; viền khoảng 1,5 px màn hình ở 1080p)
- `battle/rainbow_art.gd`, `battle/skyport_art.gd`: hai sân đang có, để thấy cỡ nhân vật và khung camera
- Ảnh nhân vật trận thật ở cỡ 1:1: `out/skytrain/a/mau-b/san-nhan-vat.png` (cùng cỡ nhân vật, khác sân)

## 2. Đầu vào: bản phác bố cục

Chỉ dùng phần **hình học**. Màu khối của bản phác không phải đích.

| Tệp | Dùng để |
| --- | --- |
| `out/wind-temple/a/huong-a/dat.png` | Mặt nạ đá khoét được (alpha): hai mỏm núi, bậc thang, cầu đá, cổng vòm, hai cột đá |
| `out/wind-temple/a/huong-a/nen-cung.png` | Mặt nạ chân núi bất hoại dưới mỗi mỏm |
| `out/wind-temple/a/huong-a/bo-cuc.json`, `chan.json` | Số đo khối, điểm đứng, khoảng x chặn có ý |
| `out/wind-temple/a/huong-a/tong-quan.png` | Bản phác có ghi số, quỹ đạo mẫu, đường đi bộ |
| `out/wind-temple/a/huong-a/kiem.png` | Va chạm sinh từ ảnh của bản phác |

Công cụ và script dùng lại: `out/cong-cu/alpha_to_terrain.py` (alpha → `Rect2`, báo lỗi),
`out/wind-temple/a/do-luot.gd` (đo bằng `MatchRules`, có ca khoét riêng cho đền),
`out/skytrain/a/chup-nhan-vat.gd` (ghép nhân vật trận thật), `out/skytrain/a/dung-to-b.py` (dựng tờ).
Chép sang `wind-temple/codex/` rồi đổi đường dẫn đầu vào và nhãn, không sửa bản gốc.

## 3. Mô tả sân (định hướng hình)

**Ý tưởng.** Ngôi đền gió nhỏ trên hai mỏm núi nổi giữa tầng mây cao của Skyline, lúc sáng sớm trời
trong, gió mạnh. Hai đỉnh núi là chỗ đứng của hai người chơi; bậc thang đá dẫn xuống cây cầu đá nối
hai mỏm; giữa cầu là cổng đền. Cảm giác gió nhờ cờ phướn, dải lụa, chuông gió và mây bay, còn địa
hình đứng yên.

| Phần | Mô tả |
| --- | --- |
| Mỏm núi (x 20–300 và 1140–1420) | Đá sa thạch ấm màu kem và nâu hồng, vân lớp ngang, rêu và cỏ ngắn trên mặt đỉnh, vài bụi hoa nhỏ ở mép. Sườn ngoài vát, có rễ cây và đá lởm chởm vẽ dán sát khối, không nhô quá mặt nạ. Hai mỏm có thể khác nhau ở cây cỏ trang trí, hình khối giữ đối xứng. |
| Cột đá sau lưng người (x 84–118, 1322–1356) | Cột đá chạm, đỉnh có chuông gió đồng treo (chuông là lớp trang trí, không va chạm). Bên trái tông ngọc lam, bên phải tông đỏ son để phân biệt phía. |
| Bậc thang (22 bậc 8 × 7 px) | Bậc đá phiến xếp, mép bậc có dải sáng, rêu ở kẽ. Đọc rõ là bậc ở 640 × 360. |
| Cầu đá, sàn đền (x 476–964, dày 32) | Đá lát mỏng như phiến, mặt dưới có gờ trang trí và vài rễ treo; phải đọc là **mỏng, dưới trống**. Không vẽ trụ cầu chạm xuống đáy. |
| Cổng đền giữa | Hai cột gỗ sơn son có chân đá, xà ngang chạm hoa văn mây, mái nhọn lợp ngói xanh ngọc. Treo chuông gió và dải lụa (trang trí). Kiến trúc tự nghĩ, pha đền núi châu Á và tháp gió kỳ ảo, không giống công trình trong game khác. Đây là điểm nhấn của sân. |
| Chân núi (bất hoại) | Đá tối hơn, xanh xám, có tinh thể hoặc vân phát sáng nhẹ, đáy nhọn treo lơ lửng, vài mẩu đá nhỏ trôi quanh (trang trí). Nhìn khác hẳn đá khoét được để người chơi hiểu đó là chỗ cứng. |
| Trời và cảnh xa | Trời xanh trong, sáng dần xuống chân trời, biển mây dày phía dưới, xa xa vài đỉnh núi nổi và một tháp gió nhỏ mờ theo phối cảnh khí quyển. |
| Mây gần | Dải mây trôi sát đáy, vẽ trước nhân vật, không che chân núi quá một nửa. |
| Gió | Cờ phướn trên mỏm, dải lụa, cánh hoa và vệt gió ngang mảnh bay cùng một chiều. Lớp trang trí, không va chạm. |

**Đọc được ở 640 × 360:** bậc thang, cầu mỏng, cổng, cột đá và nhân vật phải tách khỏi nền. Mép trên
của mọi mặt đi được có một dải sáng (viền nắng) để người chơi thấy chỗ đứng.

## 4. Cách xử lý hình (kỹ thuật)

Giống brief sân tàu: **một ảnh đất vừa là hình vừa là va chạm**, hố khoét xóa pixel trên chính ảnh
và vẽ viền hố lên mép vừa khoét.

| Lớp | Tệp | Va chạm | Ghi chú |
| --- | --- | --- | --- |
| Trời | `troi.png` 1440 × 810 | không | Có thể rộng hơn để cuộn parallax; ghi tỉ lệ cuộn đề xuất |
| Cảnh xa | `canh-xa.png` | không | Biển mây, núi nổi xa; parallax chậm |
| Chân núi | `nen-cung.png` 1440 × 810 | **bất hoại** | Alpha > 100 là đất |
| Đất | `dat.png` 1440 × 810 | **khoét được** | Mỏm núi, bậc, cầu, cổng, cột; alpha > 100 là đất; mép alpha cứng, không bán trong suốt lem ra ngoài viền |
| Trang trí | `trang-tri.png` | không | Chuông gió, cờ phướn, dải lụa, đá trôi |
| Mây gần | `may-gan.png` | không | Vẽ trước nhân vật |
| Viền hố | `vien-ho.png` | không | Viền đá vỡ cho mép hố; một bản cho đá núi, một bản cho gỗ cổng. Thêm bản cho hố thang Lu Gạch. |
| Ruột khối | `ruot.png` (tùy chọn) | không | Vân đá bên trong lộ ra ở thành hố, nếu viền hố không đủ |

Yêu cầu ảnh:
- Cỡ thật 1:1 cho sân 1440 × 810. Sinh ảnh lớn hơn rồi thu nhỏ, không phóng ảnh nhỏ lên. Không có
  chi tiết nhỏ hơn 2 px ở cỡ thật.
- Ánh sáng từ trên trái, viền tối đều như khóa phong cách, độ dày viền hợp với nhân vật đứng trên.
- Đất và chân núi tách nền sạch (tạo trên nền `#00ff00` rồi tách, hoặc vẽ thẳng lớp trong suốt).
  Viền lem xanh thì sinh lại. Tránh màu xanh lá thuần trong tranh (rêu, ngói nghiêng về xanh ngọc,
  vàng rêu) để không bị tách nhầm.
- Không chữ, không logo, không nhân vật trong ảnh lớp.

## 5. Hình học phải giữ

Ảnh mới là nguồn va chạm, nên các số dưới đo lại bằng `alpha_to_terrain.py` trên ảnh mới, không sửa
tay `terrain.json`.

| Mục | Giá trị | Sai số |
| --- | --- | --- |
| Sân | 1440 × 810 | 0 |
| Mặt đỉnh hai mỏm, chỗ đứng | y 470, phẳng x 20–300 và 1140–1420 | ±2 |
| Bậc thang | x 300–476 và 964–1140; mỗi cột 4 px lên ≤ 7 px | công cụ báo 0 lỗi |
| Cầu đá | mặt y 624, dày 32, x 476–964, dưới trống tới đáy ảnh | mặt ±2, dày ±2 |
| Cổng vòm | chân cột x 650–682 và 758–790; xà tới y 448; đỉnh mái y 412 | ±4, đối xứng |
| Cột đá sau lưng | x 84–118 và 1322–1356, đỉnh y 410 | ±4, đối xứng |
| Chân núi bất hoại | dưới mỗi mỏm, từ y 696; không lan sang dưới cầu | ±8 |
| Điểm đứng | P1 (200; 470), P2 (1240; 470) | 0 |
| Đối xứng | hình khối đối xứng gương; lệch lực trúng hai phía ≤ 2% mọi góc, gió 0 và ±4 | đo bằng `do-luot.gd` |
| Khoét | một hố r28 trên cầu chưa thủng, hai hố chồng thì rơi; hố r28 trên mỏm không rơi | `do-luot.gd` |

Chi tiết nhô trên mặt đi được (cỏ, rêu, mép bậc) không cao quá 3 px; công cụ phải vẫn báo 0 bậc > 7
px ngoài `chan.json`. Cỏ cao, hoa, cờ đặt ở lớp trang trí.

## 6. Cổng A · Concept (`codex/a/`)

1. **Tranh toàn sân** `00-concept.png` 1440 × 810, đủ lớp ghép, hai nhân vật ở điểm đứng (ghép bằng
   bản chép của `chup-nhan-vat.gd` sau khi tách lớp, không để AI vẽ nhân vật).
2. **Tờ so bản phác** `01-so-phac.png`: tranh mới cạnh `huong-a/tong-quan.png`, và viền va chạm bản
   phác vẽ đè lên tranh mới. Ghi chỗ lệch quá sai số mục 5.
3. **Lớp tách** `02-lop.png`: từng lớp ở mục 4 trên nền caro, kèm `vien-ho.png` thử trên ba hố r28 và
   một hố thang ở mặt mỏm, bậc thang và chân cột cổng (vẽ bằng script: xóa pixel rồi dán viền).
4. Các tờ 02–06 như sân tàu (bản chép của `dung-to-b.py`): va chạm sinh từ ảnh mới, báo lỗi công cụ,
   cỡ chơi 960 × 540 và 640 × 360 với minimap, lượt bắn và đi bộ (`do-luot.gd` trên `terrain.json`
   mới), thẻ sảnh 296 × 150. Không có tờ so map game khác (repo không có mặt nạ Olympus).
5. `GHI-CHU.md`: prompt đã dùng (chép vào `codex/PROMPTS.md`), số đo, bảng sai số mục 5, điểm cần người dùng chọn.

Nhãn, số, thước, quỹ đạo vẽ bằng script. **Dừng** chờ duyệt.

## 7. Cổng B · Bản nháp ingame (`codex/b/`)

Chỉ làm khi cổng A đã duyệt. Giống mục 7 brief sân tàu:
- Cảnh preview Godot tạm trong `captures/` nạp các lớp ảnh, va chạm `terrain.json` sinh từ ảnh,
  `MatchRules` thật. Camera cuộn như trận, parallax theo tỉ lệ đề xuất.
- Khoét hố trên ảnh: mỗi vụ nổ xóa pixel `dat.png` theo đúng hình hố của luật (tròn, thang), dán
  `vien-ho.png` đúng chất liệu, cập nhật vùng texture một lần. Sau 6 hố, ảnh đất còn lại và `Rect2`
  của luật lệch ≤ 1 cột 4 px.
- Chụp 960 × 540 và 640 × 360 trên màn hình ảo (`docs/workflow/screen-capture.md`): đầu trận hai
  phía, giữa trận sau 6 hố (có cổng bị khoét), một ca rơi thủng cầu, minimap. GIF một lượt bắn mỗi phía.
- Bench như `tools/captures/sd09_ddtank_bench.gd`: ms mỗi px đi, mỗi nhịp đạn, mỗi lần khoét (luật
  và ảnh riêng), một khung vẽ có parallax.
- `GHI-CHU-INGAME.md`: lệch so với concept, số đo, việc cần làm khi tích hợp.

**Dừng** chờ duyệt. Tích hợp vào game do Claude làm sau.

## 8. Nghiệm thu

- Tranh đạt mức hoàn thiện mục 3–4: chất liệu đá, gỗ, ngói rõ, đổ bóng trong khối, viền nắng mặt đi
  được, nhiều lớp chiều sâu; người dùng duyệt.
- Bố cục, đền và cảnh là thiết kế riêng, không giống map game khác.
- Va chạm sinh hoàn toàn từ ảnh, công cụ báo 0 lỗi; số đo trong sai số mục 5.
- Lệch lực hai phía ≤ 2%; đi bộ xuống bậc tới chân cổng; khoét đúng ba ca mục 5.
- Bậc, cầu mỏng, cổng, nhân vật đọc được ở 640 × 360.
- Cổng B: nhịp đạn nặng nhất < 2 ms, một khung vẽ cả sân < 4 ms trên máy dev.

## 9. Ràng buộc

- Không chép hình, bố cục, kiến trúc, tên riêng, ảnh, hiệu ứng hay âm thanh của game khác. Không mở
  hay dùng ảnh map DDTank, Gunny làm tham chiếu vẽ.
- Không sửa `art/`, `battle/`, `ui/`, `tests/`, `equipment/`; không đổi luật, vũ khí, thể lực.
- Không commit. Không sửa Bến Mây, Mái nhà, Cầu Vồng, Đoàn Tàu Mây.
- Dừng đúng ở hai cổng.

## 10. Prompt mẫu (lớp đất)

```
Tranh nền game 2D bắn tọa độ, góc nhìn ngang, cỡ 2880 x 1620 (thu về 1440 x 810).
Hai mỏm núi đá nổi giữa trời hai bên, nối bằng cây cầu đá mỏng, đúng bố cục ảnh khuôn đính kèm
(giữ nguyên vị trí, độ cao mặt đỉnh, bậc thang đá nhỏ đều từ mỗi đỉnh xuống cầu, cầu mỏng dưới trống,
cổng đền giữa cầu với hai cột gỗ son, xà chạm mây và mái nhọn ngói xanh ngọc, một cột đá chạm sau
mỗi đỉnh). Đá sa thạch kem nâu hồng có vân lớp, rêu vàng và cỏ ngắn trên mặt đỉnh, rễ cây ở sườn.
Chất liệu rõ, bóng mềm bên trong khối, dải sáng nắng ở mép trên các mặt đứng được và mép từng bậc.
Ánh sáng từ trên trái, nét viền tối đều, phong cách casual vẽ tay tươi sáng, hợp nhân vật chibi.
Chỉ vẽ núi, bậc, cầu, cổng và cột, không trời, không chữ, không logo, không nhân vật.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên tranh.
```

Chân núi bất hoại sinh bằng prompt riêng theo `nen-cung.png`. Đính kèm `huong-a/dat.png` +
`huong-a/nen-cung.png` ghép làm ảnh khuôn, và `out/skytrain/a/mau-b/san-nhan-vat.png` để thấy cỡ nhân
vật. Trời, cảnh xa, mây gần, trang trí, viền hố sinh bằng prompt riêng, ghi vào `PROMPTS.md`.
