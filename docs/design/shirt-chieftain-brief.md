# Áo Tù trưởng Cuồng Nộ — brief đã duyệt

**Trạng thái** — Brief duyệt ngày 2026-12-03. Chờ người dùng gửi ảnh sinh từ prompt dưới đây. Chưa đổi `art/`, `equipment/catalog.json` hay rig. Làm theo [quy trình yêu cầu](../workflow/asset-requests.md) và [mẫu áo](../skills/skyline-equipment-art/prompts/outfit.md).

## Nguồn tham chiếu

Áo "Cơn thịnh nộ Sulan" của Gunny 3.8: `Request.rar` → `Request/TemplateAlllist.xml` (`TemplateID 5156`, `Pic="cloth56"`, `CategoryID 5`, `NeedSex 1`) và `Resource.rar` → `Resource/image/equip/m/cloth/cloth56/`. Chỉ dùng làm tham chiếu thiết kế. **Không đưa ảnh Gunny vào repo.** Ngoại hình gốc: tù trưởng bộ tộc, thân trần da ngăm, dây chuyền nanh xanh, thắt lưng mặt thú màu cam, váy lá cỏ xanh viền hạt kem, dép quai, kèm đuốc lửa và mặt nạ totem.

## Brief

| Mục | Quyết định |
| --- | --- |
| Tên, `item_id` | Áo Tù trưởng Cuồng Nộ, `shirt_chieftain` (tên riêng, không dùng nguyên tên Gunny) |
| Loại, bộ | `shirt` (áo có chỉ số), nam |
| Màu | Da ngăm, cam đất (thắt lưng, yếm), xanh lá (váy cỏ), kem (hạt) |
| Chi tiết | Dây chuyền nanh xanh, thắt lưng mặt thú, váy lá, viền hạt, thêm yếm da ngắn trước ngực để vai đọc rõ ở 640×360. Vẫn mặc được cùng mũ và tóc hiện có. |
| Loại khỏi sprite áo | Đuốc lửa (vũ khí, lớp riêng) và mặt nạ totem (mũ hoặc phụ kiện, làm sau nếu cần) |
| Chỉ số | `attack: 20`, bằng Áo Chỉ huy |
| Giá | 150 |
| Giữ nguyên | Hai vai, cổ và khớp tay cùng vị trí và độ rộng như áo Phi công. Đủ các tư thế quỳ, bò, nằm bắn như `outfit_male_pilot_battle.png`. |

## Prompt tạo ảnh

Đính kèm `art/equipment/outfit_male_pilot_battle.png` làm tham chiếu phong cách.

```
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ. Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ,
bảng màu bão hòa vừa, ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00, không dùng màu này trên đối tượng.

Áo trọn thân cho nhân vật nam, tư thế quỳ, hai tay buông, ba phần tư quay phải.
Phong cách tù trưởng bộ tộc: da ngăm, yếm da ngắn màu cam đất, dây chuyền nanh xanh,
thắt lưng mặt thú màu cam, váy lá cỏ xanh viền hạt kem, dép quai. Chi tiết ít, đọc được ở 640×360.
Giữ nguyên hai vai, cổ và khớp tay cùng vị trí và độ rộng như áo tham chiếu.
Không mũ, không kính, không vũ khí, không đuốc, không mặt nạ.
```

## Việc còn lại sau khi có ảnh

1. Dựng preview tách khỏi dữ liệu đang dùng (concept, áo Phi công để so, bản đề xuất, crop vai và cổ, khung 960×540) rồi chờ duyệt.
2. Tích hợp: ảnh vào `art/equipment/`, mục `art` và món `shirt_chieftain` trong `equipment/catalog.json`, `offers` giá 150, tăng `catalog_revision`.
3. Kiểm tra: `tests/avatar_layers.gd`, `tests/ui_smoke.gd --fixed-fps 60`, render 960×540 và 640×360. Nén ảnh preview trước khi commit.
4. Ghi prompt đã dùng vào `<details>` của [thiết kế xếp lớp](avatar-layering-and-animation.md).
