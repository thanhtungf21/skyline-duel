# Brief: vẽ icon minh họa Nhiệm vụ, Bạn bè (dock) và Sự kiện, Xếp hạng (cột phải Sảnh)

Từ 2026-12-15 dock có sáu ô: Nhân vật · Túi · Cửa hàng · Xưởng · **Nhiệm vụ · Bạn bè** (danh sách
`SOON` trong `ui/player_menu.gd`), hiện cả ở Sảnh, Phòng chờ và trên các trang. Hai ô mới đang vẽ tạm
bằng đĩa màu + glyph (`Hud.dock_tile` khi không có texture). Cột phải Sảnh còn **Sự kiện, Xếp hạng**
(`SIDE`), là huy hiệu tròn do Godot vẽ (`Hud.round_button` + `Hud.glyph`). Bốn tính năng **chưa
có**: icon hiện **đen trắng, khóa (disabled)** (`ui/grayscale.gdshader` trên cả ô, có ổ khóa) cho
tới khi tính năng làm xong, nhưng vẫn vẽ màu đầy đủ để sau này bật lên.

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
- `ui/lobby_hud.gd` (`round_button`, `dock_tile`, `lock_badge`, `DOCK_ICONS`), `ui/player_menu.gd`
  (`SOON` cho hai ô dock, `SIDE` cho cột phải với tâm huy hiệu `(918, 116 + 68 × i)` trên khung 960×540)
- `ui/grayscale.gdshader` (cách game làm xám icon khóa: độ sáng × 0,8)
- Ảnh tham chiếu phong cách: `art/ui/dock/*.png`, `art/lobby_map/market.png`, `art/lobby_map/forge.png`
- Tham chiếu bố cục (chỉ học cơ chế, không chép hình): `tham-chieu/sd-02/03-gunny-sanh-mobile.jpg`,
  cột phải "Hàng Ngày, Cộng Đồng, Tính Năng, Phúc Lợi"

## 2. Icon
| Mục | Nhiệm vụ | Bạn bè | Sự kiện | Xếp hạng |
| --- | --- | --- | --- | --- |
| Chỗ đặt | Ô dock thứ 5 | Ô dock thứ 6 | Cột phải, nút 1 | Cột phải, nút 2 |
| Khóa | `quest` (`SOON`) | `friends` (`SOON`) | `event` (`SIDE`) | `ranking` (`SIDE`) |
| Tên tệp | `dock_quest.png` | `dock_friends.png` | `side_event.png` | `side_ranking.png` |
| Cỡ chơi (960×540 / 640×360) | 46 px, 39 px khi dock thu 0,85 / 31 px, 26 px | như Nhiệm vụ | 40 px / 27 px | như Sự kiện |
| Màu chủ đạo (gợi ý) | xanh dương `#4f8fd8` | xanh lá `#4fae5c` | hồng `#e0607a` | tím `#9b6bd6` |
| Hình đề xuất | Cuộn giấy da mở một nửa, dây buộc đỏ, có dấu tích lớn | Hai nhân vật chibi tựa vai (một mũ phi công, một khăn quàng), hoặc hai bàn tay đập tay | Hộp quà có nơ to, vài ngôi sao/ánh lấp lánh lớn | Cúp vàng hai quai, đế gỗ, ngôi sao trên thân |

Mỗi icon phải đọc được ở cỡ nhỏ nhất, đứng một mình, **kể cả khi đã xám** (hình dáng phải tự đủ
nghĩa, không dựa vào màu). Nhiệm vụ và Bạn bè đứng cạnh bốn icon dock nên phải cùng cỡ thị giác,
cùng kiểu icon trần như chúng.

## 3. Cổng A · Concept (`out/concept/`)
Trình các tờ sau:
1. **Tờ bốn icon** bản lớn 1024×1024 mỗi icon, nền hồng sen `#ff00ff` để tách nền.
2. **Tờ cỡ thật** (ghép bằng script PIL, không để AI vẽ): mỗi icon ở 128 px và các cỡ chơi ở mục 2,
   mỗi cỡ hai bản **màu** và **xám khóa** (công thức của
   `grayscale.gdshader`: độ sáng Rec.601 × 0,8, có ổ khóa nhỏ ở góc trên phải giống `lock_badge`).
   Đặt trên nền tranh đảo cắt từ ảnh Sảnh và trên nền trắng.
3. **Ghép thử**: cắt dải dock sáu ô (Sảnh và Phòng chờ) và dải cột phải từ ảnh Godot hiện tại (960
   và 640), thay hình tạm bằng icon mới **bản xám khóa**, nhãn chữ giữ nguyên do Godot vẽ. Nhiệm vụ và
   Bạn bè là icon trần như dock. Riêng cột phải trình hai phương án cạnh nhau:
   - **A · Icon trần** (như dock): không đĩa, bóng nền mờ dưới chân.
   - **B · Huy hiệu tròn**: icon đặt trên đĩa đồng viền vàng như `round_button` hiện tại.
4. **Bản tạm cạnh bản mới**: bốn hình tạm hiện tại và bốn icon mới cùng hàng, cạnh bốn icon dock để
   so độ đồng bộ.

Yêu cầu chung:
- Viền ngoài nâu tối `#3b2414` dày đều, tô phẳng một lớp bóng, sáng từ trên trái. Cùng độ chi tiết
  với icon dock, không phẳng hơn, không tả thực hơn.
- Mỗi icon nằm gọn trong hình vuông lề 8%, chiều dài lớn nhất khoảng 84%, trọng tâm ở giữa.
- Không chữ, không số, không logo, không nền ô. Nhìn thẳng, không phối cảnh sâu.
- Không dùng hồng sen `#ff00ff` trên icon. Không chép hình icon của game khác.
- Độ tương phản sáng tối trong icon đủ để bản xám vẫn tách khối (kiểm ở tờ 2).
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê điểm người dùng cần chọn: phương án A hay B cho cột phải ở tờ 3, Bạn bè dạng hai
nhân vật hay đập tay, Nhiệm vụ cuộn giấy hay bảng ghim.

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)
Chỉ làm khi cổng A đã duyệt. Vẫn không ghi vào `art/`, `ui/`.
- Bốn PNG nền trong suốt 128×128 theo tên ở mục 2, mép sạch, **khử viền hồng (despill)**.
- Cảnh preview tạm trong `captures/` dựng dock sáu ô và cột phải thật (icon + nhãn Baloo + trạng thái khóa) rồi
  chụp Godot 960×540 và 640×360 trên màn hình ảo (`docs/workflow/screen-capture.md`). Đủ ba trạng
  thái: khóa thường (xám, ổ khóa, nhãn mờ), khóa khi rê chuột/focus (vẫn xám, nhãn vàng, thẻ
  "Sắp có · <tên>"), và mở (màu đầy đủ, để duyệt trước cho lúc bật tính năng).
- `GHI-CHU-INGAME.md`: cỡ đặt, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp: `dock_quest.png`, `dock_friends.png` vào
`art/ui/dock/` và thêm vào `DOCK_ICONS` (ô dock tự vẽ texture thay đĩa tạm); `side_event.png`,
`side_ranking.png` vào `art/ui/side/` (bật mipmaps), `round_button` vẽ texture thay `glyph`. Icon khóa
giữ `grayscale.gdshader`, ổ khóa, thẻ "Sắp có", bàn phím và `accessibility_name`; xóa glyph `scroll`,
`gift`, `trophy`, `friends` nếu không còn nơi dùng; cập nhật bảng Màn hiện hành và tài liệu.

## 5. Ràng buộc
- Không đổi vị trí, thứ tự, nhãn của sáu ô dock và hai nút cột phải. Bốn mục mới vẫn khóa, bấm không mở gì.
- Chỉ học cơ chế cột icon từ ảnh Gunny, không chép hình, tên hay màu đặc trưng.
