# Kho lưu trữ ảnh

Ảnh bỏ khỏi game nhưng giữ lại để tra cứu. Godot bỏ qua thư mục này (`.gdignore`), không import.

| Thư mục | Nội dung | Ngày | Lý do |
| --- | --- | --- | --- |
| `ong-gio/weapon.png` | Tờ năm Ống gió (Mây, Đồng, Đất nung, Bạc, Cuộn). Vùng cắt cũ ở lịch sử Git của `equipment/catalog.json` (`art.weapon_standard`…`weapon_coil`) | 2026-12-11 | Người dùng bỏ ống gió, Sấm Sét thành vũ khí mặc định |
| `sanh-cu/` | Tranh nền sảnh chibi `lobby_chibi.webp`, sảnh đảo cũ `lobby_island.webp`, boong khí cầu `lobby_deck.webp`, tờ nhân vật quay `courier_turn.png` | 2026-12-11 | Sảnh bản đồ đảo nổi (`ui/lobby.tscn`) đã thay; không còn code dùng. Phòng chờ đổi nền sang tranh Sảnh làm mờ |
| `map-cu/` | Mã, cảnh, shader và ảnh của Mái nhà hoàng hôn, Bến Mây, Cầu Vồng | 2026-12-14 | Người dùng chốt Đền Đỉnh Gió làm map hoàn chỉnh, hai sân ảnh còn lại; ba sân code là bản thử ([đánh giá](../../docs/design/map-danh-gia-2026-12-14.md)) |
| `avatar-cu/a3/` | Tờ năm Set nữ `outfits_female.png` và tờ Bưu tá Mây nữ chính diện `courier_front.png`. Vùng cắt ở [`archive/avatar-cu/a3/`](../../archive/avatar-cu/a3/README.md) | 2026-12-18 | SD-11 MB-22 A3: lưu trữ 21 món avatar ẩn hoặc lệch chuẩn chibi v2 |

Code, test, công cụ và id món bị thay lưu ở [`archive/`](../../archive/README.md). Không nạp hay sao chép từ hai kho khi người dùng chưa yêu cầu; `tools/check_archive_refs.py` chặn tham chiếu.
