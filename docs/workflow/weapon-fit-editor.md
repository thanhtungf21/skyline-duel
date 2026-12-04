# Chỉnh vị trí súng bằng kéo thả

Dùng khi một khẩu súng đeo lệch trên lưng, rút ra sai đường hoặc tay không nằm trên báng. Kéo
các điểm trên nhân vật thật, xem ngay ở cỡ game, rồi lưu. Không cần nhờ agent vẽ lại hay chụp lại.

## Mở

- Trong Godot: mở `tools/weapon_fit_editor.tscn`, bấm F6.
- Từ dòng lệnh: `godot --path . res://tools/weapon_fit_editor.tscn`.

## Màn hình

| Khung | Tư thế | Điểm kéo |
| --- | --- | --- |
| 1 · Đeo lưng | Súng nằm trên lưng khi bò và nằm chờ | Đỏ: điểm đeo; đỏ nối dây: hướng nòng khi đeo |
| 2 · Đang rút | Nửa đường rút súng | Tím: điểm giữa; tím nối dây: hướng nòng lúc đó |
| 3 · Cầm ngắm | Súng ở góc ngắm hiện tại | Xanh lá: tay cầm (báng); cam: tay đỡ. Chỉ có ở súng nòng dài (`barrel`, `staff`) |

Hàng dưới lặp rút → ngắm → bắn ở cỡ game ×1, ×2 và quay trái, để xem chuyển động sau khi kéo.

## Phím

| Phím | Việc |
| --- | --- |
| 1–9 | Chọn súng |
| ← / → | Đổi góc ngắm (trong khoảng góc của súng) |
| + / − | To, nhỏ súng |
| F | Bật, tắt lật súng khi đeo (báng quay vào người) |
| Ctrl+S | Lưu vào `equipment/weapon_fit.json` |
| Ctrl+R | Đọc lại tệp, bỏ các chỉnh chưa lưu |
| Del | Bỏ mọi chỉnh của súng đang chọn, về mặc định theo kiểu súng |

## Dữ liệu

`equipment/weapon_fit.json` chỉ ghi súng đã được chỉnh; súng không có trong tệp dùng mặc định
theo kiểu (`style`) trong `equipment/battle_weapon_art.gd`. Khóa của mỗi súng:

| Khóa | Nghĩa |
| --- | --- |
| `size` | Cạnh dài của súng trong trận, đơn vị rig |
| `carry_flip` | Lật súng theo nòng khi đeo, rồi xoay về lúc rút |
| `mount_turn`, `mount_shift` | Góc và độ lệch điểm đeo so với điểm đeo mặc định |
| `side_turn`, `side_shift` | Góc và vị trí giữa đường rút, tính từ vai |
| `hand`, `brace` | Tay cầm và tay đỡ trên súng, theo cỡ súng, tính từ điểm nòng |

Tệp này thuộc thay đổi game: sau khi lưu, chạy các test trong `tests/` và hỏi trước khi commit
như mọi thay đổi khác. Chỉnh vị trí là bước bản nháp ingame (cổng 2) của
[hai cổng duyệt](asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

Chưa có: chỉnh vị trí súng ở tư thế đứng nhìn thẳng (sảnh, Túi) và ma-nơ-canh khung vẽ súng.
