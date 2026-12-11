# SD-11 · Lu Gạch dáng A · Cổng B

**Chờ duyệt bản nháp ingame.** Cảnh tạm dùng nền và địa hình Bến Mây của game, chạy quỹ đạo, đạo cụ, khoét hố và rơi với MatchRules hiện tại. Phần hình Lu Gạch, thân ném P2 và vệt nổ được nạp riêng từ captures. [Brief cổng B](../../../BRIEF-B-LU-GACH.md) · [Mốc A2 đã duyệt](../a2/DUYET.md)

| Tờ xem nhanh | Nội dung |
| --- | --- |
| [01 · Thường](01-thuong.png) | Đeo, hai khung bò, rút, giữ lực, nhả, bay, nổ, hố. |
| [02 · Pow](02-pow.png) | Gỡ lu, rung nóng 0,25 s, ôm, ném một lu, lu vỡ, gạch văng và đeo lại. |
| [03 · Biến thể](03-bien-the.png) | +ST, +1, +2, ×3 và giảm chuyển động. |
| [04 · Hố và sát thương](04-ho.png) | So hai vòng bán kính và mục tiêu cạnh hố, hai hướng. |
| [05 · Mốc cầm](05-moc-cam.png) | Crop để rà tay gần, tay đỡ, điểm đeo và điểm nhả. |
| [Toàn bộ khung Godot](KHUNG-GODOT.md) | 132 ảnh gốc và 16 lượt thử, có mỗi khung ở 960×540 và 640×360. |

Các tờ xem nhanh dùng crop từ ảnh Godot. Nhãn, mốc, thước ngắm và vòng bán kính là lớp phủ Pillow. Phi công mặc bộ P2 như A2. Đối thủ dùng Set Nhẫn Giả Gió để phân biệt nhân vật và đọc vùng va chạm. [Ô trang bị 48 px](sprites/icon-48.png) · [Sprite và mốc](sprites/moc.json)

## Mốc và chỗ lệch A2

- Tâm nắm P2 (18,16; −8,10), tay xa đỡ (13,10; −5,20), điểm nhả (31; −17). Neo lưng lúc nghỉ (−13; −12). Khi bò, neo hạ 1 px theo trục Y (−13; −11), lu nghiêng nhẹ theo hai khung bò. Mọi X đổi dấu khi lật hướng. Góc ngắm đổi qua thước, hình giữ lực đứng yên.
- Lu Pow giữ độ cao và cỡ A2. Neo tay trên ảnh chuyển từ 30% lên 38% chiều rộng, làm lu dịch vào gần ngực khoảng 1,65 px ở 960×540 để tránh mép lọc mipmap tại điểm nhả 640×360. Tay vẫn ở nguyên tâm P2. Mốc đỡ được tính lại theo cùng dịch chuyển. Vệt bay dài dần trong 0,10 s đầu kể từ lúc nhả.
- Sprite bao đeo 884×1076, neo (539; 732). Gạch 1166×802, tay nắm (396; 561), tâm xoay (583; 401). Lu Pow 884×1092, tay nắm gần (336; 732), tay đỡ (119; 856), tâm xoay (442; 546). Số trong JSON giữ phần lẻ. Gạch cầm dài 9,9 px, bay dài 15 px. Lu Pow dài 25,41 px lúc cầm và bay. Sprite đã bỏ màu nền xanh còn dính viền trước khi tạo mipmap trong Godot.
- Nhịp hình lấy từ A2: rút khoảng 0,16 s, gỡ lu khoảng 0,12 s, rung khoảng 0,25 s, gạch xoay 2 vòng/s, lu xoay 1 vòng/s. Chế độ giảm chuyển động bám hướng bay, bỏ tự xoay và rút ngắn vệt. Các mốc động tác được chụp theo bước của cảnh duyệt, lượt bay chạy theo tick thật. [Mốc và nhịp đầy đủ](sprites/moc.json)

## Kết quả đo

Số giao vùng đầu theo hướng phải / trái, đơn vị px². Ba cột đầu tính cả viền alpha > 0. Cột cuối dùng ngưỡng 50% để phân biệt phần lu đủ đậm với viền mờ.

| Cỡ | Đeo lưng | Cầm gạch | Ôm lu Pow | Ôm lu Pow · alpha ≥ 50% |
| --- | ---: | ---: | ---: | ---: |
| 960×540 | 63 / 63 | 1 / 1 | 122 / 122 | 90 / 90 |
| 640×360 | 27 / 27 | 3 / 3 | 56 / 56 | 40 / 40 |
| ×4 | 505 / 505 | 0 / 0 | 1538 / 1538 | 1408 / 1408 |

Ở 640×360, lu Pow giao **56 px²** tính cả viền và **40 px²** ở ngưỡng 50% theo mỗi hướng. A2 đo 29 px² trên ảnh ghép Pillow. B dùng vị trí lu dịch ngang và lấy mẫu bằng Godot. Alpha của lu tại điểm nhả ở 640×360 là **16/255** cả hai hướng, chỉ còn viền mờ. Bao đeo ở lớp sau thân, số đo đeo lưng là giao hình học. [CSV vùng đầu và điểm nhả](do-vung-dau.csv)

- Kiểm lưới 360 góc cho mỗi hướng và mỗi sprite bằng SubViewport Godot. Tại 640×360 với alpha ≥ 50%, gạch dài ít nhất **10 px**, lu ít nhất **16 px** theo cả hai hướng. [CSV kích thước đạn](do-dan-640.csv)
- Bắn Pow theo đúng cấu hình một lu, một va chạm, hệ số 1,38. Godot ghi bán kính hố **32 px** và bán kính sát thương **82 px** ở cả thường và Pow. Ca cố định gần mép hố cho độ rơi **11,14 px** ở cả hai hướng và cả hai dạng. Mảnh văng chỉ lấy từ sprite hiệu ứng.
- +1/+2 có 2/3 lần nhả, các khung đo ghi t = 0, 1,05, 2,05 s theo đồng hồ bước chụp và nhịp cập nhật đạn của game. ×3 có ba đạn đồng thời ở mốc chụp sau khi tách, giữ hệ số hố 0,70 của đạo cụ. +ST có vòng hở màu vàng cố định theo màn hình. [Nhật ký MatchRules](preview/luat.json)
- UI smoke với `--fixed-fps 60` đạt. Bản B dùng cấu hình `combat` hiện tại. [Dữ liệu hiện tại](../../../../../../equipment/catalog.json#L55)

## Khi được duyệt tích hợp

| Tệp | Việc cần làm |
| --- | --- |
| `art/equipment/arsenal/` | Đưa sprite đã duyệt vào kho game: bao đeo, gạch cầm/bay, lu Pow, icon, vệt và hai bộ nổ. |
| `equipment/catalog.json` · `weapon_brick` | Nối sprite cùng mốc, giữ ID, thuộc tính, góc, sát thương, bán kính hố và cấu hình Pow. |
| `equipment/battle_avatar.gd` và `equipment/battle_weapon_art.gd` | Nối khung ném P2 với lớp tay áo tương ứng, nhịp rút/gỡ và điểm đỡ. Thay hình chữ nhật của nhánh gạch bằng sprite đã duyệt. |
| `battle/arena.gd` · hình đạn và sự kiện `blast` | Nối vệt, vòng +ST và thời lượng hiệu ứng từng dạng. Lu vỡ và gạch văng là các khung hình trong đúng một sự kiện va chạm. |

Giữ `pow_crater` mặc định 1 và vùng sát thương 82 px. Ca thử hiện tại không cần luật riêng.

## Điểm chờ duyệt

1. Tay đỡ và khoảng hở ở điểm nhả với mốc lu dịch ngang ở B. Xem thêm khung bò để chốt vị trí đeo.
2. Độ đọc gạch, lu, vòng +ST và ba viên ×3 tại 640×360.
3. Màu vệt và độ sáng chớp Pow, mảnh lu vỡ và thời điểm đeo lại.

[Lệnh chụp và nguồn](../../PROMPTS.md#b-lu-gạch--chụp-bản-nháp-godot)
