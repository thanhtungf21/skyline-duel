# Mẫu: tạo hoặc sửa phụ kiện (mũ, kính, tóc)

Phụ kiện là sprite gắn lên đầu qua các neo như `brow`, `eyes`, `crown`. Khác áo, chúng cần **vùng che** và **thứ tự lớp** đúng. Dùng cùng [khóa phong cách](style-lock.md).

## Brief cần có

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Loại | mũ, kính, tóc | Hỏi |
| Tên và `appearance_id` | Mũ La bàn, `hat_compass` | Hỏi |
| Hình dáng, màu | mũ lưỡi trai, màu xanh, viền kem | Hỏi |
| Mũ: có trùm kín không | trùm kín thì phải ẩn tóc | Không trùm, tóc bị cắt theo vành |
| Chỉ số | `agility: 8` | Một chỉ số, theo mốc phụ kiện cùng loại |

## Cổng A phải trình

Theo [hai cổng duyệt](../../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Một lần trình có đủ các tờ dưới.

| Tờ | Nội dung |
| --- | --- |
| `<id>-dau.png` | Món trên ma-nơ-canh `head_side`, nhìn ngang. Đánh dấu điểm tiếp xúc: sọ và vành (mũ), cầu kính và hai tròng (kính), chân tóc, đỉnh, gáy (tóc). |
| `<id>-phoi.png` | Món ghép với 2–3 bộ khác nhau: mũ trên 2 kiểu tóc, kính dưới 1 mũ và 1 tóc, tóc dưới 1 mũ. Thấy rõ phần ở trước hay sau mặt. |
| `<id>-vung-che.png` | Chỉ với mũ: vùng che cùng khung, và phần tóc còn lộ ra |
| `<id>-nho.png` | Nhân vật đủ bộ ở đúng cỡ 960×540 và 640×360. Hai mắt phải đọc được khi đeo kính hoặc mũ. |

Mốc và nhãn vẽ đè bằng script. Nếu là sửa món cũ, thêm bản hiện tại cạnh bản đề xuất.

## Prompt tạo ảnh

```
<dán khóa phong cách>
<Mũ/Kính/Kiểu tóc> cho nhân vật chibi, đặt đúng vị trí đeo trên đầu trống, ba phần tư quay phải.
<mô tả hình dáng và màu>. Chỉ vẽ phụ kiện, không vẽ đầu, mặt hay thân.
Với mũ: thấy rõ vành và lòng mũ. Với kính: thấy cầu kính, hai tròng và gọng. Với tóc: thấy chân tóc, đỉnh và gáy.
```

## Phong cách B: vẽ trên ma-nơ-canh

Đính kèm ảnh ma-nơ-canh của ô (`art/equipment/body/chuan/`) và dùng chế độ sửa ảnh. Tóc, mũ hay kính to tùy ý nhưng phải nằm trong khung. Chi tiết ở [body size chuẩn](../../../design/body-size-chuan.md).

```
<dán khóa phong cách>
Edit Image 1 only by adding <a hairstyle / a hat / glasses>. Keep the mannequin head, face, ear,
outline, canvas size and position pixel-identical. <mô tả hình dáng và màu>.
Keep everything inside the canvas with clear space to every edge. Do not cover the face below the brow.
```

Chạy `tools/fit_check.py ẢNH --over-mannequin --fit art/equipment/body/chuan/fit.json --kind <hair_side|hat_side|glasses_side>` và đưa kết quả vào preview. Lỗi chặn thì sinh lại. Mũ cần thêm ảnh vùng che cùng khung.

## Điểm cần đo khi tích hợp (atlas hiện tại)

Lấy mốc trên bản ghép đã duyệt theo [skill](../SKILL.md#đặt-món-theo-mẫu-thiết-kế): mũ lấy điểm tiếp xúc với sọ và đường vành, kính lấy cầu kính cùng tâm hai tròng, tóc lấy đường chân tóc, đỉnh sọ và gáy. Chốt phần ở trước hay sau mặt và vùng cắt tóc qua các bộ phối đại diện. Mũ trùm kín cần ẩn hẳn tóc: `hides` mới nằm trong [đề xuất thiết kế](../../../design/avatar-layering-and-animation.md), chưa có trong danh mục. Làm cách nào thì hỏi người dùng và ghi quyết định trước.

## Nơi khai báo khi tích hợp

1. Ảnh vào sheet tương ứng trong `art/equipment/` (`hat.png`, `glasses.png`, `hair.png`).
2. Mục `art` trong `equipment/catalog.json`: `region`, `anchor`, `scale`, các đa giác cắt.
3. Món `stat_gear` (mũ) hoặc `cosmetic` (kính, tóc) trong nhóm tương ứng, cùng `offers` nếu bán.
4. Tăng `catalog_revision`.

## Nghiệm thu

- Thử trên bộ đang lỗi và ít nhất một bộ có kiểu tóc hoặc mũ khác, cả hai hướng.
- Không xuyên lớp, không hở viền alpha, hai mắt đọc được khi đeo kính hoặc mũ.
- `tests/avatar_layers.gd` và `tests/ui_smoke.gd --fixed-fps 60` đạt, render 960×540 và 640×360 đã xem.
