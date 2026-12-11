# Brief: vẽ icon minh họa cho dock Sảnh (Nhân vật, Túi, Cửa hàng, Xưởng)

Dock đáy phải của Sảnh đang dùng biểu tượng Godot vẽ bằng đa giác (`Hud.glyph` trong
`ui/lobby_hud.gd`), chỉ là bản tạm để chốt bố cục. Tranh đảo và công trình thì vẽ chi tiết nên
dock lạc tông. Người dùng muốn icon minh họa cùng độ chi tiết với tranh đảo. Đợt này **chưa tích
hợp**: không sửa `art/`, `ui/`, `equipment/`. Mọi kết quả ghi vào
`captures/2026-12-09/dock-icon/out/`.

**Làm qua hai cổng duyệt, làm cả bốn icon một đợt vì phải đọc được như một bộ.** Dừng ở mỗi cổng,
trình người dùng và chờ trả lời.
1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt.

## 1. Đọc trước
- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/workflow/brief-tai-san-hinh.md` (mẫu brief)
- `docs/design/lobby-map-brief.md` mục 9 (HUD dạng biểu tượng, phông, màu chữ)
- `ui/lobby_hud.gd` (`dock_tile`, `glyph`: bản tạm hiện tại, màu ô, viền `INK` #3b2414)
- `ui/player_menu.gd` hằng `DOCK` và chỗ gọi `dock_tile` (vị trí, màu ô)
- Ảnh hiện tại: `captures/2026-12-09/sanh-chinh-nho/sanh-hien-tai-960.png` và `-640.png`
- Ảnh tham chiếu phong cách: `art/lobby_map/forge.png`, `art/lobby_map/market.png`,
  `art/equipment/outfit_male_pilot_battle.png` (độ dày nét viền, mức chi tiết, bóng đổ)

## 2. Icon
| Mục | Nhân vật | Túi | Cửa hàng | Xưởng |
| --- | --- | --- | --- | --- |
| Khóa dock (`DOCK`, `person_tile`) | `person` | `bag` | `shop` | `forge` (glyph `anvil`) |
| Màu ô nền (code vẽ, giữ nguyên) | xanh `#4f8fd8` | cam `#e0913a` | đỏ `#d9574a` | xanh ngọc `#3fa39a` |
| Hình đề xuất | Bán thân chibi phi công: mũ da, kính bay đẩy lên trán, đang mỉm cười | Ba lô thám hiểm có nắp, hai khóa, quai da, một góc lộ ra đồ | Quầy hàng mái vải sọc đỏ kem như Chợ Mây, thùng và rổ trước quầy | Đe với búa gác lên, vài tia lửa vàng, nhìn như Xưởng Rèn |
| Món đề xuất khác nếu cần | | | | |

Mỗi icon phải đọc được ngay ở kích thước nhỏ nhất, đứng một mình, không cần nhãn.

## 3. Cổng A · Concept (`out/concept/`)
Trình các tờ sau:
1. **Tờ bốn icon**, bản lớn 1024×1024 mỗi icon, nền hồng sen `#ff00ff` để tách nền.
2. **Tờ cỡ thật**: mỗi icon ở 128 px (cỡ gốc 2x), 36 px (cỡ chơi ở 960×540) và 24 px (cỡ ở
   640×360), đặt trên đúng ô màu của nó và trên nền trắng. Ghép bằng script PIL, không để AI vẽ.
3. **Ghép dock thử**: cắt dải dock từ ảnh Godot hiện tại, thay glyph bằng icon mới ở cỡ chơi,
   cạnh ảnh hiện tại. Cả 960 và 640. Nhãn chữ vẫn do Godot vẽ, không đưa vào icon.
4. **Bản tạm cạnh bản mới**: bốn glyph hiện tại và bốn icon mới cùng hàng để so.

Yêu cầu chung:
- Viền ngoài tối nâu `#3b2414` dày đều, tô phẳng một lớp bóng, sáng từ trên trái. Đồng bộ với
  tranh công trình, không phẳng hơn, không tả thực hơn.
- Mỗi icon nằm gọn trong hình vuông có lề 8%; trọng tâm thị giác ở giữa, bốn icon cùng cỡ thị giác.
- Không chữ, không số, không logo, không nền ô (ô màu do Godot vẽ). Nhìn thẳng, không phối cảnh sâu.
- Không dùng màu hồng sen `#ff00ff` trên icon.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê những điểm người dùng cần chọn (ví dụ giữ bán thân phi công hay
chỉ dùng hình đầu, Túi dạng ba lô hay túi xách).

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)
Chỉ làm khi cổng A đã duyệt. Vẫn không ghi vào `art/`, `ui/`.
- Bốn PNG nền trong suốt 128×128, đặt tên `dock_person.png`, `dock_bag.png`, `dock_shop.png`,
  `dock_forge.png`, tách từ concept đã duyệt, mép sạch, không viền hồng sen.
- Cảnh preview tạm trong `captures/` dựng dock thật (ô màu + icon + nhãn Baloo) rồi chụp Godot
  960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`). Đủ ba trạng thái:
  thường, rê chuột (ô nhô 3 px, nhãn vàng), đang chọn.
- `GHI-CHU-INGAME.md`: kích thước, điểm đặt trong ô (hiện glyph đặt lệch lên 3 px), chỗ lệch so với
  concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp: sprite vào `art/ui/dock/`, thay
`Hud.glyph` trong `dock_tile` bằng `draw_texture_rect`, xóa glyph `person`, `bag`, `shop`, `anvil`
nếu không còn nơi dùng, cập nhật bảng Màn hiện hành và tài liệu.

## 5. Ràng buộc
- Không chép hình, tên riêng hay icon của game khác. Chỉ học cơ chế bố cục (icon minh họa cho dock).
- Không đổi vị trí, màu ô và nhãn dock. Chỉ đổi hình bên trong ô.
- Cột phải (Nhiệm vụ, Sự kiện, Xếp hạng, Bạn bè) ngoài phạm vi, làm đợt sau nếu dock được duyệt.

## 6. Sửa cổng A, lượt 2 (2026-12-09, sau review)
Cổng A lượt 1 được duyệt có điều kiện. Làm lại các mục sau rồi trình lại tờ cổng A, vẫn dừng chờ duyệt:
1. **Cửa hàng: đơn giản hóa.** Mái sọc đỏ kem là điểm nhận diện chính, cho mái chiếm phần lớn icon
   (khoảng hai phần ba chiều cao). Giữ quầy gỗ nhỏ bên dưới, bỏ thùng, rổ táo và khe tối; chỉ giữ
   cột vàng nếu vẫn đọc được ở 24 px. Ít chi tiết nhỏ hơn, mảng lớn hơn.
2. **Lề 8% mỗi cạnh.** Nhân vật (đang chiếm 92%, lề trên khoảng 5%) và Túi (89%) thu nhỏ vào đúng
   mức 84% chiều dài lớn nhất. Kiểm lại cả bốn icon cùng cỡ thị giác.
3. **Tia lửa Xưởng** lớn hơn một bậc để còn thấy ở 24 px.
4. **Tương phản Túi và Cửa hàng trên ô ấm: không vẽ lại màu icon.** Godot sẽ vẽ một mảng kem nhạt
   tròn phía sau icon trong ô (làm ở bước tích hợp). Vì vậy tờ ghép dock và tờ cỡ thật phải mô phỏng
   mảng này: đĩa tròn kem `#fff4db` độ mờ 0,85, đường kính khoảng 86% chiều rộng ô, nằm sau icon,
   cho cả bốn ô. Trình cạnh bản không có đĩa để so.
5. Mọi tờ cổng A khác giữ như lượt 1, cập nhật cho khớp. Ghi thay đổi vào `out/PROMPTS.md`.

Cổng B (khi cổng A duyệt): ngoài các mục ở phần 4, phải **khử viền hồng (despill)** ở mép sprite,
không chỉ tách nền. Kiểm bằng cách đặt sprite lên ô xanh, cam, đỏ, ngọc và nền trắng.
