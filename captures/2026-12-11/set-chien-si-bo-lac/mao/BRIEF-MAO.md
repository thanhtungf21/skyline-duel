# Brief: thiết kế lại Mào Tù Trưởng để lộ tóc (`hat_chieftain`, model B)

SD-11 · 2026-12-11 · **Cổng A chưa bắt đầu.** Chưa sửa `art/`, `layers.json`, `catalog.json`. Kết quả ghi vào `captures/2026-12-11/set-chien-si-bo-lac/mao/out/`.

Làm trước Set "Chiến sĩ bộ lạc", vì tờ thiết kế A0 của Set dùng Mào mới.

## 1. Vấn đề

Mào hiện tại đã bật `hair_under_hat: true` (vẽ tóc bản cắt dưới mũ), nhưng hình mào phủ gần hết phần tóc đó:

| Góc | Tóc dưới mũ bị che | Phần che |
| --- | --- | --- |
| Chính diện | 47% | Hai chùm lông rủ qua thái dương, tai, xuống ngang cằm |
| Ngang phải | 64% | Băng trán đội lệch xuống tai; đuôi lông dài phủ toàn bộ gáy và tóc sau |

Đổi tóc nào trông cũng như trọc. Xem `01-vung-toc-phai-lo.png`, số đo do script tính trên đúng `layers.json` và ảnh tóc `*_under_hat`.

## 2. Hướng thiết kế mới: vẽ đè, không trùm

- **Băng trán** vòng ngang đầu, mép dưới nằm **ngay trên vạch xanh** của tờ đo (mép trên tóc dưới mũ): chính diện y ≈ 622, ngang y ≈ 428 trên khung ma-nơ-canh. Băng che đúng đường cắt tóc nên không lộ vệt cắt.
- **Lông vũ chỉ mọc lên trên và ra sau** băng trán, xòe quạt trên đỉnh đầu. **Không có lông nào rủ xuống dưới vạch**: không chùm thái dương, không dải dọc má, không đuôi phủ gáy.
- **Góc ngang:** băng ôm đỉnh sọ, gần nằm ngang, kết thúc trước vành tai. Quạt lông ngả về sau, đuôi lông chĩa ra sau-lên, ra ngoài bóng đầu, không cụp xuống gáy.
- **Gọn hơn:** quạt rộng tối đa khoảng 1,25 lần bề ngang đầu (bản cũ khoảng 1,8). Vừa khung chân dung HUD mà không phải thu nhỏ riêng (phương án C ở `captures/2026-12-10/sd11-mao-tu-truong/sd11-mao-chan-dung.png`).
- **Giữ nhận diện:** băng xanh dương họa tiết tam giác vàng, viền hạt vàng hai mép, lông cam ở giữa, xanh rêu, tím, kem ở hai bên.
- Có thể thêm hai sợi dây hạt ngắn rủ sau tai, **chỉ nếu** nằm ngoài vùng đỏ. Mặc định không có.

## 3. Cổng A phải trình (`out/concept/`)

Theo `docs/skills/skyline-equipment-art/prompts/accessory.md`:

| Tờ | Nội dung |
| --- | --- |
| `hat_chieftain-dau-thang.png`, `-dau-ngang.png` | Mào mới trên `fit-head_front.png` và `fit-head_side.png`. Mốc đỉnh, hai mép quạt, mép dưới băng, vạch tóc vẽ bằng script |
| `hat_chieftain-vung-che.png` | Như `01-vung-toc-phai-lo.png` nhưng với Mào mới: mục tiêu che dưới 10% vùng đỏ |
| `hat_chieftain-phoi.png` | Mào mới trên tóc Ngắn, Nâu cúp, Vuốt, Rối, tóc nữ mặc định, hai hướng; đặt cạnh bản cũ |
| `hat_chieftain-nho.png` | Nhân vật đủ bộ ở 960×540, 640×360 và khung chân dung HUD |

**Dừng** chờ duyệt cổng A. Cổng B: tách lớp, `tools/align_to_mannequin.py crop`, `tools/fit_check.py --kind hat_front`, `hat_side`, chụp Godot, rồi dừng chờ duyệt. Tích hợp thì thay `hat_chieftain_front.png`, `hat_chieftain_side.png` và `origin`, `size` trong `layers.json`. Giữ `item_id` và giá. Xét lại cờ `hide_side_ear` vì tóc giờ lộ quanh tai.

## 4. Prompt

Chạy **riêng từng góc**. Ảnh trong `tham-chieu/` chưa có thì dựng lại bằng `python3 -I captures/2026-12-11/set-chien-si-bo-lac/dung-tham-chieu.py`. Tờ đo dựng lại bằng `mao/dung-vung-toc.py`; script này cũng đo % che của Mào mới (xem đầu tệp). Đính kèm theo thứ tự:

1. Ma-nơ-canh của góc: `tham-chieu/fit-head_front.png` hoặc `fit-head_side.png`.
2. Mào hiện tại cùng góc: `tham-chieu/02-mao-tu-truong-front.png` hoặc `03-mao-tu-truong-side.png`, để giữ màu và chi tiết.
3. Tờ đo `mao/01-vung-toc-phai-lo.png`.

Chạy góc chính diện trước. Khi chạy góc ngang, đính kèm thêm bản chính diện đã duyệt.

### Chính diện

```
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.

Edit Image 1 by adding a hat to the approved mannequin on head_front.png (1705×1625 px).
The origin is (0, 0) at the top left. X increases rightward and Y increases downward.
Eye line centre (852, 895). Use these as references for position and scale.

The hat is a compact tribal feather headdress, redesigned from Image 2 so the hair stays visible.
- A headband wraps around the head horizontally. Its LOWER edge sits at y = 622 across the forehead,
  just above the red "hair must stay visible" zone shown in Image 3. Blue band with yellow triangle
  pattern, a row of round golden beads along both edges, exactly as in Image 2.
- Feathers grow ONLY upward and slightly outward from the top of the band, as a fan above the skull:
  orange feathers in the centre, then moss green, purple and cream towards the sides.
- Nothing hangs below y = 622: no feather clusters at the temples, over the ears or along the cheeks.
- The whole fan is at most 1.25 × the head width. Fewer, larger feathers that read clearly at 40 px.
Preserve the mannequin pixels where visible and the position of the entire head.
Keep a fitted composite and a transparent item layer at the same full size and origin.
```

### Ngang quay phải

```
<cùng khối khóa phong cách>

Edit Image 1 by adding a hat to the approved mannequin on head_side.png (1479×1464 px),
three-quarter view facing right. The origin is (0, 0) at the top left. X increases rightward and Y increases downward.
Neck (700, 1060), skull top y = 366, eye (922, 790), ear (605, 862). Use these as references for position and scale.

Draw the same headdress as the approved front view (Image 4), seen from the side.
- The headband hugs the top of the skull, almost level. Its LOWER edge stays at or above y = 428 everywhere,
  and it ends in front of the ear: it does not slope down to the ear.
- The feather fan rises from the band and leans backward. The trailing feathers point back and up,
  extending outside the back of the head silhouette. They do not droop over the nape, the back hair or the ear.
- Nothing is drawn inside the red "hair must stay visible" zone of Image 3.
- Same colours, beads and triangle pattern as the front view. At most 1.25 × the head width overall.
Preserve the mannequin pixels where visible and the position of the entire head.
Keep a fitted composite and a transparent item layer at the same full size and origin.
```
