# Brief vũ khí điền sẵn

Chép khối dưới vào `captures/<ngày>/<chủ-đề>/BRIEF.md`, thay phần trong `<...>`, xóa mục không dùng. Gửi agent: "Đọc `<đường dẫn BRIEF.md>`, làm A1 rồi dừng chờ duyệt." Nội dung từng tờ và prompt ảnh nằm ở [mẫu vũ khí](weapon.md), brief chỉ ghi phần riêng của món.

```markdown
# Brief: <tạo | rework> vũ khí <tên>

<Người dùng muốn gì, người chơi đang thấy gì chưa ổn.>

Chưa tích hợp: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào
`captures/<ngày>/<chủ-đề>/out/`.

## Điểm dừng
1. **A1 · Chọn dáng** → trình rồi dừng.
2. **A2 · Cơ chế** → chỉ làm khi A1 đã chọn dáng; trình rồi dừng.
3. **B · Nháp ingame** → chỉ làm khi A2 đã duyệt; trình rồi dừng.

## Đọc trước
- `docs/skills/skyline-equipment-art/prompts/weapon.md` (nội dung từng tờ, prompt ảnh)
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`
- `docs/design/body-size-chuan.md`
- Món tham chiếu: <item_id, đường dẫn ảnh>

## Món
| Mục | Dạng thường | Dạng Pow |
| --- | --- | --- |
| Tên, `item_id` | | |
| Vai trò | | |
| Hình dáng | | |
| Màu | | |
| Cách đeo khi nghỉ | | |
| Động tác | | |
| Số liệu (`combat`) và nguồn | | |

## Rework: giữ và đổi
- Giữ: <...>
- Đổi: <...>

## A1 (`out/a1/`)
Làm đúng mục "A1 · Chọn dáng" của mẫu vũ khí. Yêu cầu riêng: <...>.
Trình xong, nêu khuyến nghị chọn phương án nào và vì sao, rồi **dừng**.

## A2 (`out/a2/`)
Làm đúng mục "A2 · Cơ chế" và "Quy tắc tay cầm súng ở góc ngang 2D" của mẫu vũ khí. Yêu cầu riêng: <...>. Dùng nắm tay chibi tròn hoặc bầu nhẹ, một mảng có viền, bỏ vạch ngón và mảnh ngón rời.
Trình xong, liệt kê điểm cần người dùng chọn, rồi **dừng**.

## B (`out/b/`)
- Sprite nền trong suốt tách từ concept đã duyệt.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`) bằng cảnh
  preview tạm, đủ tư thế đã trình, cả hai hướng.
- `GHI-CHU-INGAME.md`: mốc đo trên sprite, chỗ lệch concept, việc cần làm khi tích hợp.

## Ràng buộc
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.
- Không chép hình, tên riêng, hiệu ứng hay âm thanh của game khác. Chỉ học cơ chế.
- Không commit. Không đổi số liệu chiến đấu ngoài ngân sách đã duyệt.
```
