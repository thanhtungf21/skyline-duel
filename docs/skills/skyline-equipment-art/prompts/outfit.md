# Mẫu: tạo hoặc sửa áo

Áo ở Skyline Duel là áo **trọn thân**: một sprite thay cả thân, gồm hai vai và khớp tay. Dùng cùng [khóa phong cách](style-lock.md).

## Brief cần có

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Tên và `item_id` | Áo Phi công Rêu, `shirt_moss` | Hỏi |
| Bộ | nam hoặc nữ | Nam |
| Màu chủ đạo, phụ | xanh rêu, viền kem | Hỏi |
| Chi tiết | cầu vai, túi ngực, cổ đứng, huy hiệu | Ít chi tiết, đọc được ở 640×360 |
| Chỉ số | `defence: 12` | Chỉ cộng một chỉ số, theo mốc áo hiện có trong `catalog.json` |
| Giá bán | 150 | Theo áo cùng bậc |

## Prompt tạo ảnh

```
<dán khóa phong cách>
Áo trọn thân cho nhân vật <nam/nữ>, đứng thẳng, hai tay buông dọc thân, ba phần tư quay phải.
Màu chủ đạo <màu>, viền <màu>. Chi tiết: <liệt kê>.
Giữ nguyên hai vai, cổ và khớp tay cùng vị trí và độ rộng như áo tham chiếu.
Không mũ, không kính, không vũ khí.
```

## Phong cách B: vẽ trên ma-nơ-canh

Đính kèm ma-nơ-canh thân của ô (`body_ground` ba khung nằm hoặc `body_hold`) và yêu cầu sửa trực tiếp trên ảnh, giữ nguyên khung, vị trí cổ, vai, hông và đế giày. Chạy `tools/fit_check.py` với `--kind` tương ứng trước khi trình preview. Chi tiết ở [body size chuẩn](../../../design/body-size-chuan.md).

## Prompt sửa áo đang có

```
Dùng skill skyline-equipment-art. Sửa áo "<item_id>".
Vấn đề: <vai lệch khi ngắm, cổ hở đầu, viền alpha, xuyên lớp, màu tối ...>.
Tư thế và hướng gặp lỗi: <đứng/ngắm/bắn/bò, trái/phải>.
Chụp bản render hiện tại đúng tư thế đó, tìm nguyên nhân, đề xuất cách sửa rồi chờ duyệt.
```

## Nơi khai báo khi tích hợp

Sau khi preview được duyệt:

1. Ảnh vào `art/equipment/` (cùng sheet `outfits_male.png` hoặc `outfits_female.png`, hoặc tệp riêng như `outfit_male_pilot_battle.png`).
2. Mục `art` trong `equipment/catalog.json`: sao một áo cùng bộ làm khuôn, đổi `region`, `anchor`, `scale`, `neck`, `shoulder`, `hand`, `pivot` và các đa giác `back`, `head`, `arm`, `far_arm`. Đo `anchor` theo [công thức trong skill](../SKILL.md#đặt-món-theo-mẫu-thiết-kế).
3. Món trong nhóm `shirt`, và `offers` nếu bán ở cửa hàng. Nếu áo thuộc Set gồm nhiều mảnh, kiểm tra `Wardrobe.parts` ở `equipment/wardrobe_art.gd`.
4. `ARMOR_KITS` trong `equipment/catalog.gd` và `SETS` trong `equipment/profile_avatar_art.gd` khi áo cần ánh xạ sang bộ nhân vật.
5. Tăng `catalog_revision`.

## Nghiệm thu

- Hai vai khớp bản ghép đã duyệt khi ẩn vũ khí.
- Thử với ít nhất hai bộ phối khác nhau (một có mũ, một không) và cả hai hướng.
- `tests/avatar_layers.gd` và `tests/ui_smoke.gd --fixed-fps 60` đạt, render 960×540 và 640×360 đã xem.
