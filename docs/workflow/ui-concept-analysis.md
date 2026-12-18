# Phân tích ảnh concept giao diện và prompt chuẩn để sửa theo concept

Áp dụng mỗi khi có ảnh concept giao diện: ảnh người dùng gửi (game khác, bản vẽ, ảnh chụp), hoặc ảnh concept do trợ lý tự dựng để trình duyệt. Mục tiêu là trước khi sửa code, mọi người thấy rõ concept có gì, khác bản hiện tại ở đâu, và có một prompt đủ thông tin để giao cho người hay agent làm. Người dùng chốt quy tắc này ngày 2026-12-09.

Bản phân tích ghi vào tài liệu thiết kế của màn (ví dụ [Phòng chờ](../design/room-rework.md#phân-tích-concept-theo-mẫu)), không chỉ để trong khung chat. Ảnh người dùng gửi vẫn lưu vào `tham-chieu/` trước theo `AGENTS.md`.

## Sáu mục bắt buộc

### 1. Giao diện gồm gì

Chia ảnh thành vùng (thanh đầu, cột, khung dưới, lớp phủ) và liệt kê thành phần trong từng vùng: nút, ô, thẻ, nhãn, tranh, biểu tượng. Ghi cả chữ trên ảnh. Nếu có nhiều ảnh cho nhiều trạng thái, so từng vùng giữa các ảnh.

### 2. Chức năng ra sao

Với mỗi thành phần có tương tác: bấm vào thì gì xảy ra, có những trạng thái nào (thường, rê chuột, bấm, khóa, đang chờ), ai được dùng (chủ phòng, khách, mọi người), phím tắt. Thành phần chỉ hiển thị thì ghi dữ liệu lấy từ đâu. Suy luận không chắc thì ghi "đoán" và lý do.

### 3. Có khớp thiết kế hiện tại không

Bảng bốn cột:

| Chức năng trong concept | Skyline hiện tại | Lệch | Ghi chú |
| --- | --- | --- | --- |
| … | Tệp, hàm hoặc màn đang làm việc này, hay "chưa có" | **Có sẵn**, **Khác** (có nhưng khác cách), **Thiếu** (chưa có chức năng), **Không làm** (ngoài phạm vi) | Phụ thuộc: luật trận, mạng SD-06, kinh tế… |

Tra [bảng Màn hiện hành](ui-refactor.md#màn-hiện-hành) để biết màn đang chạy ở tệp nào. Chức năng **Thiếu** phụ thuộc hệ thống chưa có (mạng, luật 2v2) thì không làm giả trong giao diện; để chỗ hoặc ghi "Sắp có".

### 4. Đồ họa concept làm bằng cách nào

Đoán cách dựng từng lớp hình để biết Skyline cần làm loại tài sản nào:

| Dấu hiệu | Cách dựng | Skyline làm bằng |
| --- | --- | --- |
| Khung có vân, cạnh vát, đinh tán, giãn mà không méo | Ảnh 9 mảnh (9-slice) vẽ tay | [Bộ khung giao diện](../design/ui-kit-brief.md) qua hai cổng duyệt, `StyleBoxTexture` |
| Mảng màu phẳng, bo góc đều, viền đều | Vẽ bằng code hoặc vector | `StyleBoxFlat`, [`ui/room_kit.gd`](../../ui/room_kit.gd) |
| Nhân vật, vật phẩm có nét viền tối dày, bóng một lớp | Tranh vẽ (2D raster) | Rig `equipment/avatar_rig.gd`, icon theo skill icon đạo cụ |
| Tranh lớn (VS, nền) | Tranh minh họa riêng | Quy trình tranh, [hai cổng duyệt](asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) |
| Chữ có viền dày, đổ bóng | Font + outline, hoặc chữ vẽ sẵn | Baloo 2 + `outline_size` |
| Phát sáng, lấp lánh, chuyển động | Hoạt họa sprite hoặc tween | Tween Godot (scale, vị trí, độ mờ) |

### 5. Màu sắc và phong cách

- Bảng màu: lấy mẫu 6–10 màu chính bằng script (ví dụ `PIL.Image.quantize`), ghi mã hex và tỉ lệ. Đối chiếu với hằng `BAG_*` trong [`ui/equipment.gd`](../../ui/equipment.gd): màu nào đã có, màu nào mới.
- Phong cách: gọi tên (ví dụ "casual cartoon, chất liệu gỗ và giấy, nổi khối"), độ dày nét, hướng sáng, mật độ, font (có chân, không chân, viền).
- Nêu rõ: concept khác Skyline vì **phong cách** khác hay vì **cách dựng** khác (xem [khung giao diện so với tranh vẽ](../design/ui-style-gap.md)).

### 6. Prompt chuẩn để sửa giao diện theo concept

Điền khối dưới đây, ghi vào tài liệu thiết kế của màn. Prompt phải tự đủ: người nhận không đọc khung chat. Nếu concept cần tài sản hình mới (khung, icon, tranh), viết thêm brief theo [mẫu brief tài sản hình](brief-tai-san-hinh.md); prompt này chỉ lo phần code.

```markdown
# Sửa <tên màn> theo concept <mã concept, ngày duyệt>

## Mục tiêu
<Một đoạn: người chơi sẽ thấy gì khác, vì sao.>

## Đọc trước
- AGENTS.md, docs/workflow/ui-refactor.md (bảng Màn hiện hành, dọn bản cũ)
- <tài liệu thiết kế của màn>, mục phân tích concept
- Ảnh concept: <đường dẫn từng ảnh và trạng thái nó thể hiện>
- Code hiện tại: <tệp, hàm chính>

## Phạm vi
- Làm: <danh sách vùng và chức năng, theo mục 3 cột "Thiếu"/"Khác">
- Không làm: <chức năng "Không làm", phụ thuộc chưa có, tài sản hình chưa duyệt>

## Trạng thái và hành vi
<Bảng: vai · trạng thái · thành phần · nhãn · bật/khóa · phím. Chép từ mục 2.>

## Bố cục
<Khung 960×540: tọa độ hoặc tỉ lệ từng vùng. Cỡ chữ tối thiểu 12 px ở 960×540.>

## Phong cách
- Màu: dùng hằng <BAG_* hoặc tệp token>; màu mới: <hex, tên hằng đề xuất>.
- Khung, nút: <StyleBoxFlat qua room_kit / StyleBoxTexture từ UI kit đã duyệt>.
- Chữ: <font, cỡ, viền>.
- Chuyển động: <danh sách, mỗi cái 150–300 ms, chỉ scale/vị trí/độ mờ, lý do>.

## Kiểm tra
- Test logic: <tệp test, ca cần có>.
- `godot --headless --path . --script res://tests/ui_smoke_client.gd` (màn ngoài trận) hoặc `tests/ui_smoke_battle.gd` (trận, HUD), theo [bảng chọn test](git-sync.md#chọn-test-theo-thay-đổi)
- Chụp <kịch bản trong tools/captures/> ở 960×540 và 640×360 qua `tools/capture-script.sh`, so với concept từng trạng thái, ghi chỗ lệch.

## Dọn bản cũ và tài liệu
Xóa code, test, kịch bản chụp của bản cũ. Cập nhật bảng Màn hiện hành, tài liệu thiết kế, STATUS, MEMORY.

## Dừng
Không commit. Báo tệp đã đổi, ảnh chụp và chỗ lệch so với concept, chờ duyệt.
```

## Thứ tự làm

1. Lưu ảnh vào `tham-chieu/` (nếu là ảnh người dùng gửi).
2. Viết sáu mục vào tài liệu thiết kế của màn.
3. Trình người dùng: tóm tắt mục 3 (lệch gì) và mục 5 (phong cách hay cách dựng), kèm 2–3 phương án theo skill `ui-flow`.
4. Người dùng chọn rồi mới dùng prompt ở mục 6 để làm hoặc giao việc.
