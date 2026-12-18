# Mẫu brief giao Codex làm tài sản hình

Dùng khi giao Codex (hoặc agent khác) tạo hay sửa trang phục, vũ khí, phụ kiện, icon đạo cụ hoặc hiệu ứng. Brief đi theo [hai cổng duyệt](asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) và dừng ở mỗi cổng.

## Cách dùng

Vũ khí có [brief điền sẵn](../skills/skyline-equipment-art/prompts/weapon-brief.md), dùng bản đó thay mẫu dưới.

1. Chép khối mẫu dưới vào `captures/<ngày>/<chủ-đề>/BRIEF.md`.
2. Điền các chỗ `<...>`. Bảng "Món" lấy từ mục **Brief cần có** của mẫu loại món. Danh sách tờ cổng A chép từ mục **Cổng A phải trình** của mẫu đó:

   | Loại | Mẫu |
   | --- | --- |
   | Áo, Set | [outfit.md](../skills/skyline-equipment-art/prompts/outfit.md) |
   | Vũ khí | [weapon-brief.md](../skills/skyline-equipment-art/prompts/weapon-brief.md) |
   | Tóc, Nón, Kính, Mặt, Mắt | [accessory.md](../skills/skyline-equipment-art/prompts/accessory.md) |
   | Icon đạo cụ | [skill icon đạo cụ](../skills/skyline-item-icon/SKILL.md), bước 2 và 3 |

3. Xóa những mục không dùng. Gửi Codex: "Đọc `captures/<ngày>/<chủ-đề>/BRIEF.md`, làm cổng A cho món đầu tiên rồi dừng chờ duyệt."
4. Khi Codex trình, Claude rà ảnh với code và luật trước khi người dùng duyệt.

Món avatar (Áo, Set, Tóc, Nón, Kính, Mặt, Mắt, Cánh) vẽ chính diện theo [quy chuẩn chibi v2](../design/chibi-v2-quy-chuan.md), chồng 1:1 lên NV0e V3 trong `captures/2026-12-17/chibi-v2/out/nv0e-v3/`. Không vẽ góc ngang hay bản trận: nhân vật trận chờ [MB-23](../plan/sd-11-mb23-nhan-vat-tran.md). Vũ khí và sửa hình trong trận vẫn theo rig Model B và [body size chuẩn](../design/body-size-chuan.md).

Brief mẫu đã dùng: món avatar `captures/2026-12-18/chibi-v2-rework/BRIEF.md`, vũ khí `captures/2026-12-04/vu-khi-gunny41/BRIEF-VU-KHI.md`.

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

## 0. Cơ chế loại món
<Chép nguyên dòng của loại món từ `docs/skills/skyline-equipment-art/co-che-loai-mon.md`:
avatar vẽ gì, theo khung mẫu không, theo giới không, trong trận, cổng A riêng, không làm.
Trả lời năm câu ở mục "Kiểm brief trước khi gửi Codex" của trang đó trước khi gửi.>

## 1. Đọc trước
- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md` và mẫu loại món: <outfit|weapon|accessory>.md
- `docs/skills/skyline-equipment-art/prompts/style-lock.md` (khối đúng loại món)
- Món avatar: `docs/design/chibi-v2-quy-chuan.md` (khung, mốc, hộp ô, nét, cỡ nhỏ, mục 7 kiểm trước khi trình)
- Vũ khí, hình trong trận: `docs/design/body-size-chuan.md` (ma-nơ-canh Model B, `fit_check`)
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
- Món avatar: canvas 1200 × 1800, nền trong suốt, tọa độ nguồn V3 (sọ y200, cằm y702 nam / y701 nữ,
  ổ cổ (600, 751), đế y1560). Chồng 1:1 lên NV0e V3, không tự dời đầu theo hướng A. Chạy đủ mục 7
  của quy chuẩn chibi v2 và ghi số vào `GHI-CHU-CONG-A.md`.
- Vũ khí, hình trong trận: vẽ trên ma-nơ-canh Model B, giữ nguyên khung. Ảnh lệch khung thì căn bằng
  `tools/align_to_mannequin.py`.
- Ảnh nguồn tạo ở cỡ bằng canvas chuẩn hoặc lớn hơn; không phóng ảnh nhỏ lên.
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Vũ khí: nền là sân thật của game (<Bến Mây/Cầu Vồng>). Không thêm nhân vật, cảnh hay vật trang trí ngoài brief.
- Có bản thu nhỏ đúng cỡ 960×540 và 640×360.
- Sửa món cũ: đặt bản hiện tại cạnh bản đề xuất.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê những điểm người dùng cần chọn.

## 4. Cổng B · Bản nháp ingame (`out/<id>/ingame/`)
Chỉ làm khi cổng A của món đó đã duyệt. Vẫn không ghi vào `art/`, `equipment/`.
- Sprite nền trong suốt tách từ concept đã duyệt.
- Món avatar: xuất qua bước hướng A (`captures/2026-12-17/chibi-v2/out/nv1/cong-b/xuat-nv1.py`
  hoặc bản chép mở rộng) kèm `layers.json`. Áo chạy `tools/fit_check.py --fit art/equipment/nv1/fit.json`
  với `--kind ao_xuat_nam`/`ao_xuat_nu --layers`. Icon 192 × 192. Chụp Godot Túi, Nhân vật, Phòng,
  Cửa hàng với `XDG_DATA_HOME="$(mktemp -d)"`.
- Vũ khí: `tools/fit_check.py` nếu gắn lên thân, chụp đủ tư thế đã trình ở cổng A, cả hai hướng.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`)
  bằng cảnh preview tạm.
- `GHI-CHU-INGAME.md`: mốc đo được trên sprite, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp theo `docs/workflow/asset-requests.md` bước 5.

## 5. Ràng buộc
- Không chép hình, tên riêng, hiệu ứng hay âm thanh của game khác. Chỉ học cơ chế.
- Không commit. Không đổi số liệu chiến đấu ngoài ngân sách đã duyệt; đề xuất thì kèm bảng trước/sau.
- <Ràng buộc riêng của đợt>
```
