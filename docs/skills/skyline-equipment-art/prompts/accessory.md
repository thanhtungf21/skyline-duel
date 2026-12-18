# Mẫu: tạo hoặc sửa món ở đầu (Tóc, Nón, Kính)

Món ở đầu vẽ chính diện trên canvas 1200 × 1800, chồng 1:1 lên đầu NV0e V3 theo [quy chuẩn thiết kế mục 5](../../../design/chibi-v2-quy-chuan.md#5-món-ở-đầu). Khác Áo, món đầu cần đúng **neo**, **mức che** và **thứ tự lớp**. Dùng [khóa phong cách](style-lock.md#món-avatar-chibi-v2-áo-nón-kính-tóc-mặt-mắt-cánh-set). Mặt và Mắt theo cùng mẫu, lấy hộp và luật ở bảng 5.2.

## Brief cần có

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Ô | Tóc, Nón, Kính | Hỏi |
| Tên và `item_id` | Mũ La bàn, `hat_compass` | Hỏi |
| Hình dáng, màu | mũ lưỡi trai, xanh, viền kem | Hỏi. Tối đa ba mảng màu chính |
| Giới vẽ gốc (`designed_for`) | nữ | Để trống. Món đầu là một PNG dùng chung cho cả hai giới |
| Nón: che kín mặt? | mũ fullface: ẩn Tóc, Mặt, Mắt, Kính | Không. Nón thường cắt tóc theo vành bằng mặt nạ |
| Tóc: có lớp sau vai? | tóc dài tách Tóc sau và Tóc trước | Chỉ Tóc trước |
| Loại món | `cosmetic` hoặc đồ chỉ số (Nón) | `cosmetic` |

## Luật vẽ

Đọc mục 5 và 6 của [quy chuẩn](../../../design/chibi-v2-quy-chuan.md). Tóm tắt:

- **Một PNG cho hai giới.** Sọ, đỉnh đầu và tâm mắt hai khung trùng nhau. Mép dưới món dừng trên mày nữ (y449), tránh phần hợp của hai cửa sổ mắt nam và nữ.
- Món nằm trong hộp ô ở bảng 5.2, theo neo ở bảng 5.1 (neo nón, cầu kính, chân tóc giữa trán).
- Mức che:
  - **Nón:** mép vành không xuống dưới mép trên mày, trừ nón che kín (khi đó phải phủ hết sọ, cằm và nối xuống ổ cổ). Nón có vành sát đầu vẽ kèm mặt nạ cắt tóc, để mọi kiểu tóc không lòi ra dưới vành.
  - **Kính:** gọng ≥18 px, kính trong còn thấy ≥80% tròng, càng gác lên đỉnh tai và nằm dưới tóc mai.
  - **Tóc:** phủ hết sọ trọc tới chân tóc, mái không vào cửa sổ mắt, chừa đỉnh tai cho càng kính. Tóc dài tách Tóc sau (sau Áo) và Tóc trước, hai lớp chồng nhau ở đường cắt.
- Thứ tự từ sau ra trước: Cánh → lòng Nón → Tóc sau → Áo → đầu và cổ → Mặt → mắt → mày → Kính → Tóc trước → vành Nón.
- Chỉ vẽ chính diện, không vẽ góc ngang. Hình trong trận chờ [MB-23](../../../plan/sd-11-mb23-nhan-vat-tran.md).

## Cổng A phải trình

Theo [hai cổng duyệt](../../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Thư mục `out/<item_id>/concept/`. Một lần trình có đủ các tờ:

| Tờ | Nội dung |
| --- | --- |
| `so-cu-moi.png` | Chỉ khi sửa món cũ: bản hiện tại (chụp bằng `captures/2026-12-18/a2/chup.gd`) cạnh bản đề xuất, cùng cỡ |
| `ghep-nam.png`, `ghep-nu.png` | Cùng một PNG chồng 1:1 lên NV0e V3 hai giới |
| `phoi.png` | Nón: đội trên tóc nền và trên mọi tóc đã có. Tóc, Kính: phối với nón rộng nhất đã có. Thấy rõ phần trước và sau mặt |
| `hop-va-neo.png` | Mặt nạ alpha ≥128 vẽ đè hộp ô, cửa sổ mắt, neo của bảng 5.1 và 5.2, bằng script PIL |
| `thu-nho.png` | Thu về 1/12 (960 × 540) và 1/18 (640 × 360) theo nearest |

Kiểm trước khi trình (ghi số vào `GHI-CHU-CONG-A.md`):

- Số px ngoài hộp ô bằng 0. Mái và vành: số px lọt cửa sổ mắt, số px che lòng trắng hoặc tròng.
- Kính: % tròng còn thấy. Nón có mặt nạ: số px tóc lộ dưới vành trên từng kiểu tóc đã có.
- `python3 tools/measure_line_width.py <png>`: mỗi nhóm lệch trung vị ≤2 px so với quy chuẩn mục 3.
- Lớp đầu NV0e trùng V3 theo từng pixel.

Nhãn, thước, tọa độ vẽ đè bằng script, không để AI vẽ chữ số. Ghi prompt vào `out/PROMPTS.md`.

## Prompt tạo ảnh

Đính kèm đầu NV0e V3 (`ghep-lai-nam.png`, hoặc `troc-khong-toc-*.png` khi vẽ Tóc hay Nón che kín) và một món đã duyệt cùng ô làm mẫu nét ([danh sách ở khóa phong cách](style-lock.md#món-avatar-chibi-v2-áo-nón-kính-tóc-mặt-mắt-cánh-set)).

```
<dán khóa phong cách chibi v2>
Vẽ <tóc / nón / kính> lên đầu nhân vật ở Image 1, nhìn thẳng chính diện. <mô tả hình dáng và màu>.
Gốc (0, 0) ở góc trên trái, x sang phải, y xuống dưới. Mốc khung nam (khung nữ lấy ở bảng 5.1 quy chuẩn): trục giữa x600, đỉnh sọ y200,
mép trên mày y449–472, tâm hai tròng (529, 552) và (672, 552), đỉnh tai (435, 532) và (760, 532).
Tóc: phủ sọ tới chân tóc, mái không che mắt. Nón: vành không xuống dưới mép trên mày.
Kính: cầu kính ở (600, 552), hai tròng ôm mắt, càng gác lên đỉnh tai.
Giữ nguyên vị trí và kích thước đầu, mặt, mắt. Xuất thêm một lớp chỉ có món, nền trong suốt, cùng canvas và gốc.
```

## Prompt sửa món đang có

```
Dùng skill skyline-equipment-art. Sửa <Tóc/Nón/Kính> "<item_id>" theo quy chuẩn chibi v2.
Vấn đề: <tóc lòi dưới vành, gọng che tròng, mái che mắt, hói gáy ...>.
Chụp bản hiện tại ở Túi và Phòng bằng captures/2026-12-18/a2/chup.gd, tìm nguyên nhân, đề xuất cách sửa rồi chờ duyệt.
```

## Cổng B · Bản nháp ingame

Thư mục `out/<item_id>/ingame/`. Chỉ làm khi cổng A của món đó đã duyệt.

- Lớp PNG nền trong suốt theo ô: `toc-truoc`, `toc-sau`, `non-truoc`, `non-sau`, `mat-na-cat-toc`, `kinh`.
- Xuất qua bước hướng A (cả cụm đầu hạ 25 px) bằng [`xuat-nv1.py`](../../../../captures/2026-12-17/chibi-v2/out/nv1/cong-b/xuat-nv1.py) hoặc bản chép mở rộng, kèm `layers.json` cùng gốc với `art/equipment/nv1/layers.json`. Ghép ngược từ bản xuất phải khớp từng pixel với PNG nguồn.
- Icon Túi và Cửa hàng 192 × 192.
- Ảnh Godot Túi, thẻ Nhân vật, ghế Phòng, Cửa hàng ở 960 × 540 và 640 × 360 trên [màn hình ảo](../../../workflow/screen-capture.md), chạy với `XDG_DATA_HOME="$(mktemp -d)"`. Nón: thêm tờ đội và tháo trên mọi kiểu tóc, cả hai giới.
- `GHI-CHU-INGAME.md`: số đo, chỗ lệch so với concept, việc cần làm khi tích hợp. Mẫu: [lô R2](../../../../captures/2026-12-18/chibi-v2-rework/out/r2/GHI-CHU-CONG-B.md).

## Nơi khai báo khi tích hợp

Sau khi cổng B được duyệt:

1. Lớp vào `art/equipment/nv1/`. Món mới dùng một ảnh chung `<khóa>.png` (như `fullface.png`). Món vẽ lại qua `NV_ART` dùng `<giới>_<khóa>.png`, thêm `_back` cho lớp sau Áo và `_mask` cho mặt nạ cắt tóc của nón (kênh alpha: đục giữ, trong cắt). Icon `<khóa>_icon.png`. Bật mipmap trong `.import`, thêm gốc tọa độ vào `layers.json`. Cách đọc lớp xem chú thích `NV_ART` trong `equipment/nv1_avatar.gd`.
2. Món mới: mục trong nhóm `hair`, `hat` hoặc `glasses` của `equipment/catalog.json` với `avatar_only: true`, `avatar_layer: "<khóa>"`. Nón che kín thêm `hides_slots`. Mẫu: `hair_nv1_undercut`, `glasses_nv1_shades`.
3. Vẽ lại món cũ còn giữ chỉ số hoặc hình trận Model B: giữ `item_id`, thêm id vào `NV_ART`. Mẫu: `hair_short`, `hat_aviator`, `glasses_round` (commit A4).
4. Tăng `catalog_revision`.

## Nghiệm thu

- Mặc, tháo, tải lại hồ sơ ở cả hai giới. Nón: đội trên mọi kiểu tóc, tháo ra thì tóc hiện lại đủ. Nón che kín: ẩn đủ bốn ô, tháo ra thì hiện lại.
- `godot --headless --path . --script res://tests/avatar_stage.gd` đạt.
- Render 960 × 540 và 640 × 360 ở Túi, Nhân vật, Phòng, Cửa hàng đã xem.
