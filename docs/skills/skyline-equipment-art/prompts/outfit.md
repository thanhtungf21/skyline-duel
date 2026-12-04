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

## Cổng A phải trình

Theo [hai cổng duyệt](../../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Một lần trình có đủ các tờ dưới. Không trình riêng một hình áo đứng.

| Tờ | Nội dung |
| --- | --- |
| `<id>-cam.png` | Áo trên ma-nơ-canh `body_hold`: tư thế cầm vũ khí, thấy rõ cổ, hai vai, khuỷu. Một bản có vũ khí, một bản ẩn vũ khí để xem vai. |
| `<id>-nam-bo.png` | Áo trên ma-nơ-canh `body_ground`, đủ 3 khung nằm và bò |
| `<id>-dung.png` | Áo nhìn thẳng trên ma-nơ-canh `body_front` (đầu B2, khung 1705×2150): cằm đè cổ áo, đế giày y 1787 (D1.3), rộng kể cả tay ≤ 0,7 bề ngang đầu. Dùng cho sảnh, Túi, phòng, HUD |
| `<id>-ghep.png` | Áo ghép cùng đầu, 2 bộ phối (một có mũ, một không), nhìn cả hai hướng. Đặt cạnh áo hiện có cùng bậc. |
| `<id>-nho.png` | Cùng các khung trên thu về đúng cỡ 960×540 và 640×360 trên nền sân |

Nhãn cổ, vai, hông, đế giày vẽ đè bằng script. Nếu là sửa áo cũ, thêm bản hiện tại cạnh bản đề xuất ở mỗi tờ.

## Prompt tạo ảnh

```
<dán khóa phong cách>
Áo trọn thân cho nhân vật <nam/nữ>, đứng thẳng, hai tay buông dọc thân, ba phần tư quay phải.
Màu chủ đạo <màu>, viền <màu>. Chi tiết: <liệt kê>.
Giữ nguyên hai vai, cổ và khớp tay cùng vị trí và độ rộng như áo tham chiếu.
Không mũ, không kính, không vũ khí.
```

## Phong cách B: vẽ trên ma-nơ-canh

Đính kèm ma-nơ-canh thân đúng tư thế. Các mốc hiện dùng lấy từ `equipment/style_b_art.gd`, đo từ góc trên trái của tờ gốc:

| Khung | Mốc cần giữ khi tạo ảnh |
| --- | --- |
| `body_ground` | Cổ ba tư thế lần lượt (454, 271), (1156, 271), (1863, 271). Đường đế y=519. |
| `body_hold` | Cổ (681, 203), vai cầm (670, 395), đường đế y=520. |
| `body_front` | Khung 1705×2150, cằm y=1222, đường đế y=1787. |

Thêm vào prompt: “Paint on the supplied pose canvas. Preserve its size, top-left origin, neck, joints and sole line. Export the body layer in the same coordinate system.” Dùng cùng lớp thân để ghép bản xem trước. `fit_check.py --kind outfit_front` kiểm được khung chính diện. Với hai tờ trận, đối chiếu các mốc trên bản ghép Godot. Chi tiết ở [body size chuẩn](../../../design/body-size-chuan.md).

Áo có thể che hoặc để lộ các phần của ma-nơ-canh theo thiết kế; đánh giá độ khớp và chuyển động theo ma-nơ-canh, không áp đặt phải lộ bộ phận cụ thể.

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
