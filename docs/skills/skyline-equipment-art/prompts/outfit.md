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
| `<id>-cam.png` | Áo trên ma-nơ-canh `fit/body_hold.png` (thân, bắp tay, cẳng tay ở đúng chỗ trong tờ): thấy rõ cổ, hai vai, khuỷu. Thêm một bản ghép có vũ khí. |
| `<id>-nam-bo-0.png`, `-1`, `-2` | Áo trên ma-nơ-canh `fit/body_ground_0.png`, `_1`, `_2`: mỗi khung nằm và bò một ảnh, không vẽ cả dải |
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

| Khung | Ma-nơ-canh | Mốc cần giữ khi tạo ảnh |
| --- | --- | --- |
| Nằm, bò | `fit/body_ground_0.png`, `_1`, `_2` | Thân nằm trọn trong khung xanh, đế trên đường xanh lá, cổ áo chạm mép đầu (xem `-guide.png`) |
| Cầm | `fit/body_hold.png` | Như trên; vai, khuỷu, cổ tay ở các chấm cam |
| Đứng thẳng | `fit/body_front.png` | Khung 1705×2150, cằm y=1222, đường đế y=1787 |

Đưa imagegen **một ma-nơ-canh mỗi lần**, kèm ảnh `-guide.png` cùng tên để thấy khung và mốc. Đầu B trên ma-nơ-canh là mốc cố định: giữ nguyên đầu, chỉ vẽ áo lên thân xám. Thêm vào prompt: “Paint the outfit on the grey body of the supplied canvas. Keep the bald head, the canvas size and every pixel outside the body unchanged. Keep the whole body inside the blue frame; the feet stay on the green line.” Nếu thân dài hơn khung, sinh lại; không thu nhỏ hay nén sau.

Đưa ảnh vào game theo [thân nằm và thân cầm](../../../design/body-size-chuan.md#thân-nằm-và-thân-cầm-mb-17): `align_to_mannequin.py` → `pack_body_sheet.py extract` → `fit_check.py` → `pack_body_sheet.py pack`. `fit_check.py --kind outfit_front` kiểm khung chính diện.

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

1. Ảnh vào `art/equipment/` (cùng sheet `outfits_male.png`, hoặc tệp riêng như `outfit_male_pilot_battle.png`). Tờ `outfits_female.png` đã vào lưu trữ ở SD-11 MB-22 A3, không thêm ảnh vào đó.
2. Mục `art` trong `equipment/catalog.json`: sao một áo cùng bộ làm khuôn, đổi `region`, `anchor`, `scale`, `neck`, `shoulder`, `hand`, `pivot` và các đa giác `back`, `head`, `arm`, `far_arm`. Đo `anchor` theo [công thức trong skill](../SKILL.md#đặt-món-theo-mẫu-thiết-kế).
3. Món trong nhóm `shirt`, và `offers` nếu bán ở cửa hàng. Nếu áo thuộc Set gồm nhiều mảnh, kiểm tra `Wardrobe.parts` ở `equipment/wardrobe_art.gd`.
4. `ARMOR_KITS` trong `equipment/catalog.gd` và `SETS` trong `equipment/profile_avatar_art.gd` khi áo cần ánh xạ sang bộ nhân vật.
5. Tăng `catalog_revision`.

## Nghiệm thu

- Hai vai khớp bản ghép đã duyệt khi ẩn vũ khí.
- Thử với ít nhất hai bộ phối khác nhau (một có mũ, một không) và cả hai hướng.
- `tests/avatar_layers.gd` và `tests/avatar_stage.gd`, `tests/ui_smoke_battle.gd --fixed-fps 60` đạt, render 960×540 và 640×360 đã xem.
