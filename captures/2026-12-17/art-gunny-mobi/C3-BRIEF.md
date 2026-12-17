# Brief C3: icon dock và cột phải theo khóa phong cách v2 (SD-02)

Vẽ lại icon của dock và cột phải Sảnh theo phong cách v2, để icon hợp với khung C2. Lộ trình ở
`docs/design/art-gunny-mobi.md`.

**Chỉ bắt đầu khi C2 đã qua cổng A.** Icon phải nằm vừa ô dock và nút tròn đã duyệt.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `docs/`. Mọi kết quả ghi vào
`captures/2026-12-17/art-gunny-mobi/out/c3/`.

**Qua hai cổng duyệt.** Làm từng nhóm: dock trước, cột phải sau.

## 1. Đọc trước

- `out/c0/style-lock-v2.md`, ghi chú duyệt C0 và C2, `out/c2/concept/to-manh.png`
- Icon hiện tại: `art/ui/dock/*.png`, `art/ui/side/*.png` (128×128)
- `ui/player_menu.gd` dòng 161–210: icon nào dùng ở đâu, cỡ hiển thị

## 2. Icon

| Nhóm | Icon | Ý nghĩa | Trạng thái trong game |
| --- | --- | --- | --- |
| Dock | `dock_person` | Nhân vật | Mở |
| Dock | `dock_bag` | Túi | Mở |
| Dock | `dock_shop` | Cửa hàng | Mở |
| Dock | `dock_forge` | Xưởng | Mở |
| Dock | `dock_quest` | Nhiệm vụ | Sắp có |
| Dock | `dock_friends` | Bạn bè | Sắp có |
| Dock | `dock_mail` (mới) | Thư | Sắp có |
| Cột phải | `side_event` | Sự kiện | Sắp có |
| Cột phải | `side_ranking` | Xếp hạng | Sắp có |
| Cột phải | `side_settings` (mới) | Cài đặt | Mở |

- 128×128, nền trong suốt, vật chiếm khoảng 80% ô, được tràn khỏi ô dock một chút như khay của C2.
- Không vẽ trạng thái xám. Code làm xám và gắn ổ khóa.
- Mỗi icon là một vật dễ nhận ở 40 px: ba lô, rương hàng, đe và búa, cuộn giấy nhiệm vụ… Không dùng chữ.

## 3. Cổng A · Concept (`out/c3/concept/`)

- `to-icon.png`: mỗi icon 2 phương án, mỗi phương án ở 128 px và 40 px, đặt trong ô dock hoặc nút tròn của C2.
  Có cả bản hiện tại để so.
- `ghep-sanh-960.png`, `ghep-sanh-640.png`: icon mới trong HUD C2 trên tranh Sảnh, có 2 icon ở trạng thái khóa
  (xám, ổ khóa) do script làm.
- `PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê icon nào cần chọn phương án.

## 4. Cổng B · Bản nháp ingame (`out/c3/ingame/`)

- `icons/<tên>.png` 128×128, đúng tên tệp ở bảng mục 2.
- Chụp Godot 960×540 và 640×360 qua cảnh preview tạm của C2, gồm trạng thái thường, rê chuột, khóa.
- `GHI-CHU-INGAME.md`.

Trình xong thì **dừng**. Sau đó Claude thay vào `art/ui/dock/`, `art/ui/side/`.

## 5. Ràng buộc

- Không chép icon của Gunny Mobi, DDTank hay game khác.
- Không commit. Không sửa ngoài `captures/2026-12-17/art-gunny-mobi/out/c3/`.
