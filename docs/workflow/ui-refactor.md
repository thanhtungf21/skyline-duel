# Thay giao diện mà không để lại bản cũ

Khi một màn được làm lại, bản cũ phải biến mất khỏi code, test, kịch bản chụp và tài liệu trong cùng đợt. Nếu còn sót, người làm sau (người hay agent) dễ sửa nhầm vào bản cũ. Ví dụ 2026-12-08: Lực chiến được đặt lên Túi cũ trên `main` vì Túi Pha D còn nằm ở nhánh SD-15 chưa merge, và chế độ Cửa hàng cũ (`is_shop`) vẫn nằm trong `ui/equipment.gd` dù Cửa hàng đã chuyển sang `ui/shop_panel.gd`.

## Màn hiện hành

Trước khi sửa một màn, tra bảng này để biết tệp nào đang chạy và kế hoạch nào mô tả nó. Khi thay màn hoặc đổi nhánh chứa màn, cập nhật bảng trong cùng commit.

| Màn | Tệp đang dùng | Kế hoạch hoặc thiết kế | Ghi chú |
| --- | --- | --- | --- |
| Sảnh chính (bản đồ đảo nổi) | `ui/lobby.tscn`, `ui/lobby.gd`, `ui/lobby_hud.gd`, `ui/lobby_map.json` | [Sảnh và HUD](../design/hub-and-hud.md#sảnh-chính) | Màn mở đầu (`run/main_scene`). Sảnh chibi và sảnh boong khí cầu đã bị thay. Dock đáy dùng icon vẽ tay trần (không ô, không đĩa) `art/ui/dock/dock_*.png` (cắt bằng `tools/cut_dock_icons.py`), các glyph cũ `bag`, `shop`, `anvil` đã xóa khỏi `Hud.glyph`. Nhiệm vụ, Bạn bè (`dock_quest`, `dock_friends`) và cột phải Sự kiện, Xếp hạng (`art/ui/side/side_*.png`, `Hud.side_button`, icon trần thay huy hiệu tròn `round_button`) có hình từ 2026-12-15; glyph `scroll`, `gift`, `trophy`, `friends` và đĩa glyph dự phòng đã xóa. |
| Phòng chờ (Trận đơn, Khiêu chiến, Phòng tập) | `ui/hub.tscn`, `ui/hub.gd`, `ui/room_state.gd`, `ui/room_kit.gd` | [Rework phòng chờ](../design/room-rework.md) | `hub` là Phòng, không phải Sảnh. Từ 2026-12-15 không còn cột giữa: một hàng 4 ghế (70%), dải Sân và Luật dưới ghế, nút chính vuông. Nền là tranh Sảnh `art/lobby_map.webp` phóng vào công trình và làm mờ (2026-12-11). Luật vai và chuẩn bị ở `room_state.gd`; khung vẽ bằng code ở `room_kit.gd`, mượn màu và khung của `wood_kit.gd` (concept cửa hàng, 2026-12-10), chờ [UI kit](../design/ui-kit-brief.md). Bản 2026-12-08 (dải Túi chiến đấu, thẻ VS toàn màn) đã bị thay. |
| Thẻ Nhân vật, chồng trang, Cài đặt | `ui/player_menu.gd` | [SD-15 Pha D](../plan/sd-15-bag-info-ui.md#pha-d--trang-thông-tin-cá-nhân-theo-concept-gunny) | Mở trang bằng `open` hoặc `open_from_dock`; đóng bằng `close_page`. Dock sáu ô dùng chung cho Sảnh và Phòng (`compact`, `dock_origin`; `DOCK` mở trang, `SOON` là Nhiệm vụ, Bạn bè khóa đen trắng); trên Túi và Cửa hàng dock xuống dải đáy, thu 0,85 (`_place_dock`). Cột phải `SIDE`: Sự kiện, Xếp hạng (`Hud.side_button`). |
| Túi | `ui/equipment.gd`, `ui/slot_glyphs.gd`, `ui/bag_confirm.gd`, `equipment/gear_rank.gd`, `ui/wood_kit.gd` | [SD-15 Pha F](../plan/sd-15-bag-info-ui.md#pha-f--cả-cửa-sổ-theo-số-đo-concept-02-và-công-tắc-ẩn) (thay Pha E) | Cửa sổ 768×474 theo số đo concept 02 (`_c`), đáy ở y 482 để dock nằm ở dải dưới. 9 tab trên (chỉ Thông tin cá nhân mở; tám tab kia và Mật mã khóa xám có ổ khóa, tooltip "Tính năng đang được phát triển"), dải tên hai hàng, 16 ô đeo + 3 ô giữa, khối Ẩn (Mũ, Kính, Set, Cánh, lưu ngay vào `hidden_slots`). Lưới 7×7 không tìm và lọc; tab Trang bị / Đạo cụ / Thời trang theo `kind`. Chân: ví 2×2, Sắp xếp và ba nút khóa. Chi tiết món là tooltip và menu nổi cạnh ô. Mặc là lưu ngay. Hòm, rương, chìa trong Đạo cụ mở sang Cửa hàng (SD-17, SD-18). Hộp hỏi Gia hạn và Đổi giới là `BagConfirm` theme gỗ, không dùng `ConfirmationDialog` xám của Godot. |
| Cửa hàng | `ui/shop_panel.gd`, `ui/wood_kit.gd` | [SD-16](../plan/sd-16-shop.md#giao-diện-theo-concept-2026-12-10) | Toàn màn, hai cửa sổ theo concept: Phòng thử (giỏ hàng), Cửa hàng (lưới 2 × 3 và cột Mua nhiều), cao tới y 484 để dock nằm ở dải đáy ([dock dùng chung](../design/hub-and-hud.md#thanh-dock-trên-các-trang-đối-chiếu-ddtank41)). Không có Tặng, không còn cột Ưu đãi hôm nay. Hòm may mắn ([SD-17](../plan/sd-17-loot-box.md)) nằm trong tệp này. |
| Rương Thần Tài | `ui/fortune_panel.gd` | [SD-18](../plan/sd-18-fortune-chest.md) | Mở từ Cửa hàng. |
| Xưởng | `ui/forge_panel.gd` | [SD-11 · Cường hóa theo gunny-online](../plan/sd-11-equipment.md#cường-hóa-theo-gunny-online) | Năm tab Cường hóa, Hợp thành, Khảm nạm, Dát vàng, Di chuyển; Khảm nạm và Dát vàng là bố cục "Sắp có" chưa thao tác được. Dung luyện và Ghép Kính Lam không còn tab: Dung luyện ẩn nhưng giữ code, Ghép Kính Lam chỉ mở từ túi hoặc cửa hàng. Cùng kiểu bàn rèn với hai lưới kho. Khung, tab vàng/đỏ, hai ruộng kaki và nút vàng theo `ui/wood_kit.gd` (2026-12-10); trong bàn rèn còn bảng màu `S` (SAND, PAPER). Icon đá và bùa ở `art/items/stones/`, vẽ qua `S.material`. |
| HUD trận | `ui/match_hud.gd`, `battle/arena.tscn` | [Sảnh và HUD](../design/hub-and-hud.md) | |
| Bảng quản trị | `ui/admin_panel.gd` | [SD-14](../plan/sd-14-admin-panel.md) | Ctrl+Shift+D. |

## Trước khi bắt đầu sửa một màn

1. Tra bảng trên và [tiến độ](../STATUS.md). Hạng mục giao diện đang nằm trên nhánh chưa merge phải ghi tên nhánh trong cột Trạng thái.
2. Kiểm tra có nhánh nào làm lại màn đó mà chưa vào nhánh đang làm:

   ```sh
   git branch -a --no-merged HEAD
   git log --oneline HEAD..<nhánh> -- ui/<tệp-màn>.gd
   ```

   Nếu có, merge nhánh đó trước (hỏi người dùng) rồi mới sửa, đừng sửa lên bản cũ.
3. Chụp màn hiện tại bằng kịch bản trong `tools/captures/` và so với ảnh nghiệm thu mới nhất của kế hoạch. Khác nhau thì dừng lại hỏi.

## Khi thay một màn

Làm trong cùng nhánh, cùng đợt commit với màn mới:

- **Code.** Xóa chế độ, nhánh `if`, hằng, hàm, tín hiệu chỉ màn cũ dùng. Grep từng tên trong `ui/`, `equipment/`, `battle/`, `tests/`, `tools/` trước khi xóa. Không giữ cờ kiểu `is_shop` để "phòng khi cần": Git giữ lịch sử.
- **Test.** Xóa hoặc sửa các bước smoke dành cho màn cũ. Chạy `tests/ui_smoke_client.gd` hoặc `tests/ui_smoke_battle.gd` theo màn, và mọi test liên quan ([bảng chọn test](git-sync.md#chọn-test-theo-thay-đổi)).
- **Kịch bản chụp.** Sửa hoặc xóa kịch bản trong `tools/captures/` không còn chạy với màn mới.
- **Tài liệu.**
  - Trong kế hoạch của màn cũ, ghi "Đã thay bởi …" kèm link sang kế hoạch mới. Không xóa lịch sử quyết định.
  - Trong [tiến độ](../STATUS.md), đổi trạng thái dòng cũ thành "Đã thay bởi …".
  - Sửa đường dẫn trong `AGENTS.md`, [Sảnh và HUD](../design/hub-and-hud.md) và bảng "Màn hiện hành" ở trên.
  - Sửa dòng tương ứng trong [bộ nhớ](../../MEMORY.md) để phiên sau không đọc mô tả cũ.
- **Ảnh.** Không xóa ảnh `thiết-kế`, `duyệt`, `chi-tiết` của màn cũ ([quy tắc ảnh](screenshots.md)). Chỉ đổi link trong tài liệu sang ảnh mới.

### Ngoại lệ: avatar chibi v2 lưu trữ thay vì xóa

Người dùng chốt ngày 2026-12-18: khi thay avatar cũ bằng chibi v2 ([kế hoạch](../plan/sd-11-mb22-thay-avatar-cu.md#3-quy-ước-lưu-trữ)), phần bị thay được chuyển vào lưu trữ, không xóa. Ảnh vào `art/archive/avatar-cu/<đợt>/`. Code, đoạn catalog, test, kịch bản chụp, công cụ vào `archive/avatar-cu/<đợt>/`. Id món gỡ khỏi catalog ghi vào `archived_ids.txt`. Các bước khác của mục trên vẫn áp dụng: code đang chạy không còn nhánh, hàm hay test của bản cũ. Chạy `python3 -I tools/check_archive_refs.py` trước khi commit. [Kho lưu trữ](../../archive/README.md)

## Khi merge nhánh giao diện

- Gỡ xung đột theo hướng giữ màn mới và mang tính năng của nhánh kia sang màn mới. Không giữ song song hai bản.
- Sau merge, chạy lại bước "Khi thay một màn" cho phần code cũ còn sót, rồi chụp lại các màn bị đụng.
