# Mẫu brief giao Codex làm tài sản hình

Dùng khi giao Codex (hoặc agent khác) tạo hay sửa trang phục, vũ khí, phụ kiện, icon đạo cụ hoặc hiệu ứng. Brief đi theo [hai cổng duyệt](asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) và dừng ở mỗi cổng.

## Cách dùng

Vũ khí có [brief điền sẵn](../skills/skyline-equipment-art/prompts/weapon-brief.md), dùng bản đó thay mẫu dưới.

1. Chép khối mẫu dưới vào `captures/<ngày>/<chủ-đề>/BRIEF.md`.
2. Điền các chỗ `<...>`. Bảng "Món" lấy từ mục **Brief cần có** của mẫu loại món. Danh sách tờ cổng A chép từ mục **Cổng A phải trình** của mẫu đó:

   | Loại | Mẫu |
   | --- | --- |
   | Áo | [outfit.md](../skills/skyline-equipment-art/prompts/outfit.md) |
   | Vũ khí | [weapon-brief.md](../skills/skyline-equipment-art/prompts/weapon-brief.md) |
   | Mũ, kính, tóc | [accessory.md](../skills/skyline-equipment-art/prompts/accessory.md) |
   | Icon đạo cụ | [skill icon đạo cụ](../skills/skyline-item-icon/SKILL.md), bước 2 và 3 |

3. Xóa những mục không dùng. Gửi Codex: "Đọc `captures/<ngày>/<chủ-đề>/BRIEF.md`, làm cổng A cho món đầu tiên rồi dừng chờ duyệt."
4. Khi Codex trình, Claude rà ảnh với code và luật trước khi người dùng duyệt.

Trước khi giao món đeo phong cách B, kiểm tra `art/equipment/body/chuan/` đã có ma-nơ-canh và `fit.json`. Nếu chưa có, cổng A tạm dùng ma-nơ-canh trong `captures/2026-12-04/phong-cach-b-demo/` và ghi rõ trong brief. Cổng B phải chờ ma-nơ-canh chuẩn.

Brief đầy đủ đã dùng cho đợt vũ khí: `captures/2026-12-04/vu-khi-gunny41/BRIEF-VU-KHI.md`.

## Mẫu

```markdown
# Brief: <tạo/sửa> <loại món> <tên món>

<Một đoạn: người dùng muốn gì, vì sao.> Đợt này **chưa tích hợp**: không sửa
`art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào
`captures/<ngày>/<chủ-đề>/out/`.

**Làm từng món, qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A của món đó đã duyệt.
Thứ tự món: <món 1>, <món 2>, ... Món sau bắt đầu cổng A khi món trước đã qua cổng A.

## 1. Đọc trước
- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md` và mẫu loại món: <outfit|weapon|accessory>.md
- `docs/skills/skyline-equipment-art/prompts/style-lock.md` (phong cách B)
- `docs/design/body-size-chuan.md` (ma-nơ-canh, khung, `fit_check`)
- Món chuẩn để so: <item_id trong equipment/catalog.json, ảnh mẫu đã duyệt>
- <Tài liệu riêng của đợt: kế hoạch, luật, nguồn Gunny kèm repo và commit>

## 2. Món
| Mục | <Món 1> | <Món 2> |
| --- | --- | --- |
| Tên, `item_id` | | |
| <các mục trong "Brief cần có" của mẫu loại món> | | |
| Sửa món cũ? Lỗi đang gặp | | |

## 3. Cổng A · Concept (`out/<id>/concept/`)
<Chép bảng "Cổng A phải trình" của mẫu loại món, thêm yêu cầu riêng nếu có.>

Yêu cầu chung:
- Món đeo vẽ trên ma-nơ-canh chuẩn, giữ nguyên khung. Ảnh lệch khung thì căn bằng
  `tools/align_to_mannequin.py`. Áo: mỗi khung nằm và khung cầm một ảnh trên ma-nơ-canh
  `art/equipment/body/chuan/fit/body_ground_N.png`, `body_hold.png`, không vẽ cả dải.
- Ảnh nguồn tạo ở cỡ bằng ma-nơ-canh hoặc lớn hơn; không phóng ảnh nhỏ lên.
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Nền là sân thật của game (<Bến Mây/Cầu Vồng>). Không thêm nhân vật, cảnh hay vật trang trí ngoài brief.
- Có bản thu nhỏ đúng cỡ 960×540 và 640×360.
- Sửa món cũ: đặt bản hiện tại cạnh bản đề xuất.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê những điểm người dùng cần chọn.

## 4. Cổng B · Bản nháp ingame (`out/<id>/ingame/`)
Chỉ làm khi cổng A của món đó đã duyệt. Vẫn không ghi vào `art/`, `equipment/`.
- Sprite nền trong suốt tách từ concept đã duyệt.
- `tools/fit_check.py` (món đeo), kết quả đưa vào thư mục. Áo: tách và ghép tờ trận bằng
  `tools/pack_body_sheet.py` (`extract`, `pack`); thân vượt khung thì sinh lại, không nén.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`)
  bằng cảnh preview tạm. Đủ tư thế đã trình ở cổng A, cả hai hướng.
- `GHI-CHU-INGAME.md`: mốc đo được trên sprite, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp theo `docs/workflow/asset-requests.md` bước 5.

## 5. Ràng buộc
- Không chép hình, tên riêng, hiệu ứng hay âm thanh của game khác. Chỉ học cơ chế.
- Không commit. Không đổi số liệu chiến đấu ngoài ngân sách đã duyệt; đề xuất thì kèm bảng trước/sau.
- <Ràng buộc riêng của đợt>
```
