---
name: skyline-item-icon
description: Vẽ mới, vẽ lại hoặc tích hợp icon đạo cụ trận Skyline Duel (+1, ×3, Băng, Bay, Khiên, Hồi máu…) theo phong cách SD-07 đã duyệt. Dùng khi người dùng nói "vẽ icon đạo cụ …", "làm lại icon …", "thêm hình cho đạo cụ …", kể cả khi chỉ nói ngắn.
---

# Icon đạo cụ trận Skyline Duel

Icon chỉ là hình. Luật của đạo cụ (tác dụng, số lượng, giá) thuộc [luật trận](../../rules/health-and-skills.md#đạo-cụ) và đi theo quy trình riêng. Danh sách món, nguồn đối chiếu Gunny và lịch sử duyệt ở [danh mục đạo cụ](../../design/dao-cu-gunny.md).

## Yêu cầu ngắn của người dùng

Khi người dùng chỉ nói "vẽ icon Hút máu" hay "làm lại icon Khiên", tự điền brief theo bảng dưới, hỏi những mục ghi "Hỏi", rồi làm đủ các bước. Không thay tệp trong `art/items/illustrated/` khi preview chưa được duyệt.

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Món và tên tệp | Hút máu, `lifesteal.png` | Tên tệp hiện có của món; món mới thì hỏi |
| Chủ thể | lọ máu đỏ | Theo icon hiện tại hoặc hình Gunny cùng công dụng |
| Dấu hiệu công dụng | dòng máu chảy từ đối thủ về lọ | Hỏi nếu không suy ra được từ luật |
| Ghi chữ trên hình | `+30%` | Không chữ, trừ khi chữ là cách duy nhất để phân biệt (họ +10%…+50%) |
| Họ icon cần đồng bộ | +10% → +50% | Không |

## Phong cách đã khóa

Mẫu chuẩn là bộ Bay, Băng và Ẩn thân bản thứ hai: [Bay](../../../art/items/illustrated/teleport.png) · [Băng](../../../art/items/illustrated/freeze.png) · [Ẩn thân](../../../art/items/illustrated/stealth.png).

- **Hình và màu.** Chibi 2D, viền xanh than bo mềm dày khoảng 3–4% bề rộng hình. 3–4 tông chính, một mảng bóng và một cạnh sáng để thể hiện chất liệu. Hình nhận ra được qua đường bao. Không khung huy chương, viền vàng trang trí, cảnh nền, hào quang hay hạt sáng rời.
- **Công dụng.** Một chủ thể chính và một dấu hiệu cho biết tác dụng, chọn từ hành động người chơi cần hiểu. Ví dụ: hai viên đạn ở +1, ba viên cùng hướng ở +2, ba viên xòe chung gốc ở ×3; Bay có cung bay và điểm đáp; Băng đặt phi công trong khối băng; Ẩn thân cho nửa người thành đường viền; Kích nộ có kim đồng hồ chỉ vùng nộ cao và ngọn lửa; Hồi máu là lọ hình tim với dấu cộng.
- **Họ icon.** Món cùng họ dùng chung chủ thể và bảng màu, chỉ đổi phần phân biệt. Họ +10% → +50% dùng dấu va chạm hổ phách và số kem viền xanh than.
- **Đọc được ở 19 px.** Đây là cỡ trên cột đạo cụ và dải buff. Chi tiết không đọc được ở cỡ này thì bỏ.

## Quy trình

1. **Đọc.** Trang này, [mẫu prompt](prompt.md), mục của món trong [danh mục đạo cụ](../../design/dao-cu-gunny.md), icon hiện tại (nếu có) và một icon mẫu chuẩn.
2. **Cổng A · Concept.** Theo [hai cổng duyệt](../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Đưa vào ImageGen hai ảnh theo thứ tự: icon hiện tại hoặc hình tham chiếu công dụng, rồi một icon đã duyệt làm mẫu nét. Dùng [mẫu prompt](prompt.md). Lưu ảnh và prompt đã dùng ở `captures/<ngày>/sd07-<chủ-đề>/`. Trình bảng so sánh gồm hình hiện tại và bản thử, ở cỡ chi tiết và ở khoảng 19 px trên nền xanh than của HUD. Với họ icon, đặt cả họ cạnh nhau. **Dừng chờ người dùng duyệt chủ thể và dấu hiệu công dụng.**
3. **Cổng B · Bản nháp ingame.** Từ concept đã duyệt, xuất PNG RGBA vuông nền trong suốt thật, cắt vào ô 192×192 (đoạn mã dưới), giữ ở `captures/`. Render Godot ở 960×540 và 640×360 qua [màn hình ảo](../../workflow/screen-capture.md): HUD cho món có luật, Túi → Đạo cụ → Trận cho mọi món. **Dừng chờ người dùng duyệt.**
4. **Tích hợp bản đã duyệt.**
   - Cắt biên trong suốt, giữ tỷ lệ, căn giữa trên ô 192×192 với khoảng 6 px mỗi bên theo chiều dài nhất (đoạn mã dưới).
   - Ghi đè đúng đường dẫn đang dùng trong `art/items/illustrated/`. Món mới đặt tên tệp theo id món, chữ thường, gạch dưới.
   - Trong `.png.import`, bật `mipmaps/generate=true`. Không nén ảnh trong `art/` bằng `tools/compress_images.py`.
   - Món mới: thêm mục `preview_<id>` vào `ui/combat_item_gallery.gd` (tên, tác dụng, trạng thái "Đang thiết kế" nếu chưa có luật) và tăng số món mong đợi trong `tests/combat_item_gallery.gd`. Món có luật trong trận: thêm vào `ICONS` và `COLORS` của `ui/item_icon.gd`.
5. **Kiểm.** Chạy `tests/combat_item_gallery.gd`, `tests/ui_smoke_battle.gd` và `tests/match_rules_items.gd` nếu chạm luật. Xem lại ảnh đã nhập ở cỡ nhỏ trong Godot.
6. **Ghi lại.** Cập nhật bảng và mục duyệt trong [danh mục đạo cụ](../../design/dao-cu-gunny.md), [tiến độ](../../STATUS.md) và bộ nhớ. Hỏi người dùng trước khi commit.

```python
from PIL import Image
icon = Image.open(src).convert("RGBA")
icon = icon.crop(icon.getchannel("A").getbbox())
side = 192 - 2 * 6
icon.thumbnail((side, side), Image.LANCZOS)
cell = Image.new("RGBA", (192, 192))
cell.paste(icon, ((192 - icon.width) // 2, (192 - icon.height) // 2))
cell.save(dst)
```

## Danh sách kiểm khi duyệt

- [ ] Nhận ra món ở 19 px, phân biệt được với các món cạnh nó trên cột đạo cụ.
- [ ] Đếm được số viên hoặc đọc được dấu hiệu công dụng.
- [ ] Viền, số tông màu và bóng khớp mẫu chuẩn; không hào quang, hạt sáng, khung trang trí.
- [ ] Nền trong suốt thật, không viền trắng hay lem màu quanh hình.
- [ ] Cả họ icon đồng bộ màu và bố cục.
- [ ] Đã xem render Godot 960×540 và 640×360.
