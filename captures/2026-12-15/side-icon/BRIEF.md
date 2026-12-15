# Brief: vẽ icon minh họa cho cột phải Sảnh (Nhiệm vụ, Sự kiện, Xếp hạng, Bạn bè)

Cột phải của Sảnh đang dùng huy hiệu tròn do Godot vẽ (`Hud.round_button` + `Hud.glyph` trong
`ui/lobby_hud.gd`, danh sách `SIDE` trong `ui/player_menu.gd`). Dock đáy đã có icon minh họa
(`art/ui/dock/`), nên cột phải lạc tông. Bốn tính năng **chưa có**: icon phải hiện **đen trắng,
khóa (disabled)** cho tới khi tính năng làm xong, nhưng vẫn vẽ màu đầy đủ để sau này bật lên.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`. Mọi kết quả ghi vào
`captures/2026-12-15/side-icon/out/`.

**Làm qua hai cổng duyệt, cả bốn icon một đợt vì phải đọc như một bộ (và cùng bộ với dock).**
Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt.

## 1. Đọc trước
- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/design/hub-and-hud.md` mục "Sảnh chính" và "Concept icon dock SD-02" (bài học: icon trần,
  không ô, không đĩa)
- `captures/2026-12-09/dock-icon/BRIEF.md` và `out/PROMPTS.md`: **dùng lại nguyên đoạn phong cách
  chung** của bốn icon dock để hai bộ đồng bộ
- `ui/lobby_hud.gd` (`round_button`, `dock_tile`, `lock_badge`), `ui/player_menu.gd` (`SIDE`, tâm
  huy hiệu `(918, 116 + 68 × i)` trên khung 960×540)
- `ui/grayscale.gdshader` (cách game làm xám icon khóa: độ sáng × 0,8)
- Ảnh tham chiếu phong cách: `art/ui/dock/*.png`, `art/lobby_map/market.png`, `art/lobby_map/forge.png`
- Tham chiếu bố cục (chỉ học cơ chế, không chép hình): `tham-chieu/sd-02/03-gunny-sanh-mobile.jpg`,
  cột phải "Hàng Ngày, Cộng Đồng, Tính Năng, Phúc Lợi"

## 2. Icon
| Mục | Nhiệm vụ | Sự kiện | Xếp hạng | Bạn bè |
| --- | --- | --- | --- | --- |
| Khóa (`SIDE`) | `quest` | `event` | `ranking` | `friends` |
| Tên tệp | `side_quest.png` | `side_event.png` | `side_ranking.png` | `side_friends.png` |
| Màu chủ đạo (gợi ý, khớp màu `SIDE`) | xanh dương `#4f8fd8` | hồng `#e0607a` | tím `#9b6bd6` | xanh lá `#4fae5c` |
| Hình đề xuất | Cuộn giấy da mở một nửa, dây buộc đỏ, có dấu tích lớn | Hộp quà có nơ to, vài ngôi sao/ánh lấp lánh lớn | Cúp vàng hai quai, đế gỗ, ngôi sao trên thân | Hai nhân vật chibi tựa vai (một mũ phi công, một khăn quàng), hoặc hai bàn tay đập tay |

Mỗi icon phải đọc được ở cỡ nhỏ nhất, đứng một mình, **kể cả khi đã xám** (hình dáng phải tự đủ
nghĩa, không dựa vào màu). Bốn icon cùng cỡ thị giác với nhau và với dock.

## 3. Cổng A · Concept (`out/concept/`)
Trình các tờ sau:
1. **Tờ bốn icon** bản lớn 1024×1024 mỗi icon, nền hồng sen `#ff00ff` để tách nền.
2. **Tờ cỡ thật** (ghép bằng script PIL, không để AI vẽ): mỗi icon ở 128 px, 40 px (cỡ chơi ở
   960×540) và 27 px (640×360), mỗi cỡ hai bản **màu** và **xám khóa** (công thức của
   `grayscale.gdshader`: độ sáng Rec.601 × 0,8, có ổ khóa nhỏ ở góc trên phải giống `lock_badge`).
   Đặt trên nền tranh đảo cắt từ ảnh Sảnh và trên nền trắng.
3. **Ghép cột thử**: cắt dải cột phải từ ảnh Godot Sảnh hiện tại (960 và 640), thay huy hiệu glyph
   bằng icon mới **bản xám khóa**, nhãn chữ giữ nguyên do Godot vẽ. Trình hai phương án cạnh nhau:
   - **A · Icon trần** (như dock): không đĩa, bóng nền mờ dưới chân.
   - **B · Huy hiệu tròn**: icon đặt trên đĩa đồng viền vàng như `round_button` hiện tại.
4. **Bản tạm cạnh bản mới**: bốn glyph hiện tại và bốn icon mới cùng hàng, cạnh bốn icon dock để
   so độ đồng bộ.

Yêu cầu chung:
- Viền ngoài nâu tối `#3b2414` dày đều, tô phẳng một lớp bóng, sáng từ trên trái. Cùng độ chi tiết
  với icon dock, không phẳng hơn, không tả thực hơn.
- Mỗi icon nằm gọn trong hình vuông lề 8%, chiều dài lớn nhất khoảng 84%, trọng tâm ở giữa.
- Không chữ, không số, không logo, không nền ô. Nhìn thẳng, không phối cảnh sâu.
- Không dùng hồng sen `#ff00ff` trên icon. Không chép hình icon của game khác.
- Độ tương phản sáng tối trong icon đủ để bản xám vẫn tách khối (kiểm ở tờ 2).
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê điểm người dùng cần chọn: phương án A hay B ở tờ 3, Bạn bè dạng hai
nhân vật hay đập tay, Nhiệm vụ cuộn giấy hay bảng ghim.

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)
Chỉ làm khi cổng A đã duyệt. Vẫn không ghi vào `art/`, `ui/`.
- Bốn PNG nền trong suốt 128×128 theo tên ở mục 2, mép sạch, **khử viền hồng (despill)**.
- Cảnh preview tạm trong `captures/` dựng cột phải thật (icon + nhãn Baloo + trạng thái khóa) rồi
  chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`). Đủ ba trạng
  thái: khóa thường (xám, ổ khóa, nhãn mờ), khóa khi rê chuột/focus (vẫn xám, nhãn vàng, thẻ
  "Sắp có · <tên>"), và mở (màu đầy đủ, để duyệt trước cho lúc bật tính năng).
- `GHI-CHU-INGAME.md`: cỡ đặt, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp: sprite vào `art/ui/side/` (bật mipmaps),
`round_button` vẽ texture thay `glyph`, icon khóa dùng `grayscale.gdshader`, giữ ổ khóa, thẻ gợi ý,
bàn phím và `accessibility_name`; xóa glyph `scroll`, `gift`, `trophy`, `friends` nếu không còn nơi
dùng; cập nhật bảng Màn hiện hành và tài liệu.

## 5. Ràng buộc
- Không đổi vị trí, thứ tự, nhãn bốn nút. Bốn nút vẫn khóa, bấm không mở gì.
- Chỉ học cơ chế cột icon từ ảnh Gunny, không chép hình, tên hay màu đặc trưng.
