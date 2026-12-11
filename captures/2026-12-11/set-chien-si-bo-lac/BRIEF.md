# Brief: Set "Chiến sĩ bộ lạc" (nam, model B)

SD-11 · 2026-12-11 · **Cổng A chưa bắt đầu.** Chưa sửa `art/`, `equipment/`, rig hay luật. Mọi kết quả ghi vào `captures/2026-12-11/set-chien-si-bo-lac/out/`.

Tờ tham chiếu: `00-to-tham-chieu.png`. Ảnh gốc trong `tham-chieu/`. `tham-chieu/` không commit vì toàn bản chép từ `art/`. Máy khác dựng lại bằng `python3 -I captures/2026-12-11/set-chien-si-bo-lac/dung-tham-chieu.py` (chạy từ gốc repo).

## 1. Nguồn tham chiếu

| Nguồn | Tệp | Dùng để |
| --- | --- | --- |
| Áo "Cơn thịnh nộ Sulan" (Gunny 3.8 / DDTank41 `TemplateID 5156`, `Pic="cloth56"`, áo nam) | Mô tả gốc ở `docs/design/shirt-chieftain-brief.md`. Ảnh Gunny gốc **không có trên máy này** (`../GUNNY3.8/Resource.rar` vắng). Bản vẽ lại của dự án: `tham-chieu/01-ao-tu-truong-cuong-no-concept-2026-12-03.png` | Kiểu trang phục: thân trần da ngăm, dây chuyền nanh xanh, thắt lưng mặt thú cam, váy lá cỏ xanh viền hạt kem, dép quai |
| Mào Tù Trưởng `hat_chieftain` (đã có lớp B, đang bán) | `tham-chieu/02-mao-tu-truong-front.png`, `03-mao-tu-truong-side.png`, `04-mao-tu-truong-chan-dung.png` | Đầu của Set. **Thiết kế lại để lộ tóc** theo [mao/BRIEF-MAO.md](mao/BRIEF-MAO.md), làm trước Set |
| Set chuẩn model B | `tham-chieu/06-phi-cong-body-front-chuan.png`, `05-set-ninja-body-front-chuan.png` | Tỉ lệ đầu–thân, độ dày nét |
| Ma-nơ-canh | `tham-chieu/fit-*.png` (bản sao của `art/equipment/body/chuan/fit/`) | Vẽ áo lên, một khung mỗi lần |

Chỉ lấy ý tưởng. Không chép hình Gunny, không đưa ảnh Gunny vào repo.

## 2. Brief món

| Mục | Đề xuất | Ghi chú |
| --- | --- | --- |
| Tên, `item_id` | "Chiến sĩ bộ lạc", `outfit_male_tribal_warrior` | Tên trùng món DDTank 5327. Brief áo Sulan trước đây chọn tên riêng; cần người dùng chốt |
| Loại | Set nam (`slot_type: outfit`), thân B mới như Nhẫn Giả Gió | Năm ảnh: `body_<tên>_front`, `_ground`, `_hold` (+ `_hold_gun`, `_hold_gun_fingers` theo khuôn) |
| Đầu khi mặc Set (`SET_HEADS`) | Mào Tù Trưởng **bản mới** (lộ tóc) + tóc `hair_tousled` (Rối nâu) bản `_under_hat` | Tóc Rối nâu đã chốt (2026-12-11). Không cần lớp đầu mới ngoài Mào |
| Dáng | Chibi đầu to thân nhỏ, thân **cường tráng săn chắc**: ngực, bụng sáu múi, bắp tay vẽ bằng khối bóng và nét trong. **Không nới khung** ma-nơ-canh | Rộng kể cả tay ≤ 0,7 bề ngang đầu ở khung chính diện |
| Màu | Da ngăm nâu đồng; cam đất (yếm, thắt lưng); xanh lá (váy lá); xanh ngọc (nanh); kem (hạt) | Ăn với cam, ngọc, tím của Mào |
| Chi tiết | Dây chuyền nanh xanh ngọc; yếm da ngắn chéo một vai; thắt lưng mặt báo cam; váy lá cỏ viền hạt kem; vòng tay và vòng cổ chân hạt kem; dép quai da; vạch sơn chiến trắng–cam ở bắp tay | Ít chi tiết, đọc được ở 640×360 |
| Loại khỏi sprite | Đuốc, giáo, mặt nạ totem, áo choàng, túi to sau lưng | Vũ khí đeo sau lưng vẽ dưới thân |
| Giá, chỉ số | 320 (bằng Nhẫn Giả Gió), `slot_stats` chung của Set | |

## 3. Cổng A · Concept (`out/concept/`)

Theo `docs/skills/skyline-equipment-art/prompts/outfit.md` mục "Cổng A phải trình":

| Bước | Tờ | Ma-nơ-canh |
| --- | --- | --- |
| A0 | `tribal_warrior-thiet-ke.png`: tờ thiết kế cả người, đội **Mào mới đã duyệt cổng A**, có tóc lộ dưới băng trán, chính diện và ba phần tư phải. Chốt dáng, màu trước khi vẽ lên ma-nơ-canh | Không (đính kèm tờ tham chiếu + concept Mào mới) |
| A1 | `tribal_warrior-dung.png` | `fit-body_front.png` |
| A2 | `tribal_warrior-cam.png` + bản ghép cầm Pháo 15°, 45°, 78° | `fit-body_hold.png` + `-guide` |
| A3 | `tribal_warrior-nam-bo-0/1/2.png` | `fit-body_ground_0/1/2.png` + `-guide` |
| A4 | `tribal_warrior-ghep.png`: đầu Set (Mào + tóc) hai hướng, cạnh Set Phi công và Nhẫn Giả Gió | Ghép bằng script |
| A5 | `tribal_warrior-nho.png`: thu về 960×540 và 640×360 trên nền sân | Ghép bằng script |

- **Dừng sau A0** chờ chốt thiết kế. Sau đó làm A1–A5 rồi **dừng** chờ duyệt cổng A.
- Ảnh lệch khung: `tools/align_to_mannequin.py align`, rồi `tools/pack_body_sheet.py extract`, `tools/fit_check.py --kind <canvas>`. Thân vượt khung thì sinh lại, **không nén chân, không thu đầu**.
- Nhãn cổ, vai, hông, đế giày vẽ đè bằng script.
- Ghi prompt đã dùng vào `out/PROMPTS.md`.

## 4. Prompt

### 4.0 Khóa phong cách (dán đầu mọi prompt)

```
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.
```

### 4.1 A0 · Tờ thiết kế cả Set

Đính kèm: `00-to-tham-chieu.png`, concept Mào mới đã duyệt (chính diện + ngang, `mao/out/concept/`), `06-phi-cong-body-front-chuan.png`.

```
<khóa phong cách>

Tờ thiết kế nhân vật Set "Chiến sĩ bộ lạc", nam, hai hình cạnh nhau cùng cỡ:
trái nhìn thẳng chính diện, phải ba phần tư quay phải. Đứng thẳng, hai tay buông dọc thân.

Tỉ lệ: đúng tỉ lệ chibi model B của ảnh Set Phi công đính kèm — đầu to, thân ngắn nhỏ,
thân cao khoảng 0,6 chiều cao đầu, rộng kể cả tay không quá 0,7 bề ngang đầu.
Thân cường tráng, săn chắc: ngực nở, bụng sáu múi, bắp tay và bắp chân tròn khỏe,
thể hiện bằng khối bóng và vài nét trong, KHÔNG làm thân to hay cao hơn tỉ lệ trên.

Đầu: đội nguyên mào lông vũ "Mào Tù Trưởng" bản mới đính kèm (lông cam, xanh rêu, tím, kem chỉ xòe lên trên;
băng trán xanh dương họa tiết tam giác vàng, viền hạt vàng). Giữ đúng hình và màu mào, không vẽ lại kiểu khác.
Tóc nâu rối lộ rõ dưới băng trán: mái trước trán, hai bên thái dương, quanh tai và sau gáy. Mào không trùm tóc.
Mặt chibi tròn, mắt to nâu cam, má hồng, vẻ hăng hái.

Trang phục lấy cảm hứng áo tù trưởng bộ tộc ở ảnh tham chiếu số 1:
- da ngăm nâu đồng, thân trần;
- yếm da ngắn màu cam đất chéo qua một vai, đường khâu sẫm;
- dây chuyền nanh thú xanh ngọc trên ngực;
- thắt lưng da có khóa mặt báo màu cam;
- váy lá cỏ xanh lá ngắn trên gối, viền hạt tròn màu kem;
- vòng tay và vòng cổ chân bằng hạt kem, dép quai da nâu;
- hai vạch sơn chiến trắng–cam trên bắp tay.
Màu chính: nâu đồng, cam đất, xanh lá; điểm nhấn xanh ngọc và kem, hợp với mào.

Không vũ khí, không đuốc, không giáo, không mặt nạ, không áo choàng, không túi sau lưng.
Chi tiết ít, khối rõ, đọc được khi thu nhỏ còn 40 px chiều cao.
```

### 4.2 A1 · Chính diện trên ma-nơ-canh

Đính kèm: `tham-chieu/fit-body_front.png` (ảnh vẽ lên), tờ A0 đã duyệt, `06-phi-cong-body-front-chuan.png`.

```
<khóa phong cách>

Paint the outfit on the grey body of the supplied canvas. Keep the bald head, the canvas size and every pixel outside the body unchanged. Keep the whole body inside the blue frame; the feet stay on the green line.

Vẽ Set "Chiến sĩ bộ lạc" nhìn thẳng chính diện đúng như tờ thiết kế đã duyệt, lên thân xám của ma-nơ-canh.
Cằm đè lên mép trên yếm và dây chuyền; đế dép nằm trên đường đế (y = 1787).
Thân cường tráng bằng khối bóng (ngực, bụng sáu múi, bắp tay), không nới rộng thân hay tay ra ngoài ma-nơ-canh.
Yếm cam đất chéo vai, dây chuyền nanh xanh ngọc, thắt lưng mặt báo cam, váy lá xanh viền hạt kem,
vòng hạt kem ở cổ tay và cổ chân, dép quai da nâu, sơn chiến trắng–cam trên bắp tay.
Không vẽ mũ, tóc, kính, vũ khí. Đầu trọc giữ nguyên.
```

### 4.3 A2 · Khung cầm

Đính kèm: `tham-chieu/fit-body_hold.png` (ảnh vẽ lên), `fit-body_hold-guide.png`, tờ A0, tờ A1 đã duyệt.

```
<khóa phong cách>

Paint the outfit on the grey body of the supplied canvas. Keep the bald head, the canvas size and every pixel outside the body unchanged. Keep the whole body inside the blue frame; the feet stay on the green line.

Vẽ Set "Chiến sĩ bộ lạc" lên ba phần rời của ma-nơ-canh cầm, ba phần tư quay phải:
thân (không tay), cánh tay trên rời, cẳng tay kèm nắm tay rời. Mỗi phần nằm trọn trong khung xanh của nó.
Vai, khuỷu, cổ tay đúng các chấm cam trong ảnh guide.
Thân: da ngăm cơ bắp, yếm cam đất, dây chuyền nanh xanh ngọc, thắt lưng mặt báo, váy lá viền hạt kem, dép quai.
Cánh tay trên: bắp tay tròn khỏe, vạch sơn chiến trắng–cam. Cẳng tay: vòng hạt kem ở cổ tay, nắm tay da ngăm.
Lưng gọn, không áo choàng hay túi, để vũ khí đeo sau lưng không bị che.
Không vẽ mũ, tóc, kính, vũ khí.
```

### 4.4 A3 · Nằm và bò (chạy ba lần: `_0`, `_1`, `_2`)

Đính kèm: `tham-chieu/fit-body_ground_<n>.png` (ảnh vẽ lên), `fit-body_ground_<n>-guide.png`, tờ A1 và A2 đã duyệt.

```
<khóa phong cách>

Paint the outfit on the grey body of the supplied canvas. Keep the bald head, the canvas size and every pixel outside the body unchanged. Keep the whole body inside the blue frame; the feet stay on the green line.

Vẽ Set "Chiến sĩ bộ lạc" lên thân xám đang <nằm chờ | bò bước A | bò bước B>, ba phần tư quay phải,
giữ đúng tư thế, khớp và đường viền của ma-nơ-canh.
Cùng màu và chi tiết với tờ chính diện đã duyệt: da ngăm cơ bắp, yếm cam đất, dây chuyền nanh xanh ngọc,
thắt lưng mặt báo, váy lá viền hạt kem, vòng hạt, dép quai.
Váy lá ôm theo hông, không vượt khung xanh. Cổ áo chạm mép đầu.
Không vẽ mũ, tóc, kính, vũ khí.
```

## 5. Cổng B · Bản nháp ingame (`out/ingame/`)

Chỉ làm khi cổng A đã duyệt. Vẫn không ghi `art/`, `equipment/`.

- `pack_body_sheet.py extract` từng khung → `fit_check.py` (bốn khung nằm, cầm, `--kind outfit_front`) → `pack --name tribal`.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo, chép cách thay ảnh của `tools/captures/sd11_nhan_gia_gio_b.gd`: nằm, bò A/B, trúng đòn, khóc, ngắm Pháo 15° → 78° hai hướng, chính diện ở Túi và HUD, tờ mười bốn vũ khí cạnh Phi công. Kiểm riêng Mào với khung cắt chân dung.
- `GHI-CHU-INGAME.md`: kết quả `fit_check`, chỗ lệch so với concept.
- **Dừng** chờ duyệt. Sau đó tích hợp: `StyleB.BODY_SHEETS`, `ProfileArt.SETS`, `SET_HEADS` (`hat_chieftain`), món và `offers` trong `catalog.json`, tăng `catalog_revision`; chạy `avatar_layers`, `body_fit`, `ui_smoke`.

## 6. Ràng buộc

- Không commit. Không tự chạy Codex; người dùng chạy prompt và gửi ảnh lại.
- Chỉ bộ nam. Bộ nữ ("Cô gái bộ lạc") chờ MB-7.
