# SD-11 · Phi Tiêu dáng B · Cổng B

**Chờ duyệt bản nháp ingame.** Cảnh tạm dùng nền, địa hình và `MatchRules` của game (quỹ đạo, khoét hố, tầm sát thương). Hình Phi Tiêu, vệt xé gió, chớp xẹt, vết chém, bụi và khói nằm trong `captures/`. Thân và tay P2 là các lớp đã duyệt của đợt Lu Gạch. Chưa sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`. [Brief](../../BRIEF.md) · [Duyệt A2](../a2/DUYET.md)

| Tờ xem nhanh | Nội dung |
| --- | --- |
| [01 · Thường](01-thuong.png) | Đeo lưng, hai khung bò, rút kunai, giữ lực, nhả kèm xẹt, bay, chớp, vết V, bụi, khói, hố. Hai hướng. |
| [02 · Pow](02-pow.png) | Gỡ shuriken khỏi lưng, đưa ra trước, xoay chậm trên tay, giữ lực, nhả, bay xoay, chớp, vết X, bụi, khói, hố. Hai hướng. |
| [03 · Hố và sát thương](03-ho.png) | Vòng hố 18 px và tầm 82 px trên ảnh Godot, thường và Pow, hai hướng. |
| [04 · Mốc cầm](04-moc-cam.png) | Crop phóng để rà điểm đeo, tay nắm và điểm nhả. |
| [05 · Cỡ 640×360](05-cod-640.png) | Kunai và shuriken đang bay, vết V và X ở đúng điểm ảnh của 640×360. |
| [Toàn bộ khung Godot](KHUNG-GODOT.md) | 104 ảnh viewport (52 khung × hai cỡ 960×540 và 640×360). |

Nhãn và vòng bán kính là lớp phủ Pillow. Phi công mặc bộ P2 như ở đợt Lu Gạch. Đối thủ là Nhẫn Giả Gió để thấy rõ vùng chạm. [Sprite và mốc](sprites/moc.json) · [Script Godot](preview/chup.gd), [lớp hình](preview/phi-tieu.gd), [đo và ghép tờ](preview/trinh-va-do.py).

## Chỗ khác so với concept A2

- **Nền tảng đeo là dáng bò P2.** Trong trận nhân vật luôn ở tư thế bò, nên không còn khung đứng đeo (ghép thân chính diện) của A2. Điểm đeo shuriken lấy từ P2: (−13; −12), khi bò (−13; −11), nghiêng −10°. Kunai cài ở (−6; +3) so với điểm đeo, nghiêng 125°.
- **Tay cầm.** Kunai nắm ở chuôi quấn đỏ (30% chiều dài từ đuôi). Shuriken nắm ở gốc một cánh (đã nghiêng −14°), lớp tay P2 che phần gốc cánh. Tâm nắm P2 (18,16; −8,10), điểm nhả (31; −17), khớp luật.
- **Xoay chậm trên tay (Pow).** 0,25 s xoay một phần tư vòng rồi dừng ở góc cầm. Hình bốn cánh lặp mỗi 90° nên không có bước nhảy.
- **Chớp xẹt.** Làm mảnh hơn A2 (nét 2,2 và 1,3 đơn vị, dài 18 và 13) vì ở cỡ thật nét 4 đơn vị đọc như thanh gậy.
- **Chớp chạm.** Tia ngắn hơn A2 (10–18 đơn vị, Pow ×1,45) để không át hố 18.
- **Mốc thời gian hiệu ứng chạm.** Tuổi các khung đặt lại theo thời lượng: thường 0,04 / 0,16 / 0,25 / 0,36 s trên 0,40 s, Pow 0,055 / 0,22 / 0,34 / 0,50 s trên 0,55 s. Ở bản thử đầu, khung vết chém rơi trước lúc vết xuất hiện.
- **Hố và rơi.** Hố bán kính 18 và tầm 82 như luật, cả thường và Pow. Mục tiêu thử cách điểm chạm 15 px không rơi vì hố nhỏ. A2 ghi 15 px là khoảng cách trong ca đo, nay kiểm bằng MatchRules ở cả hai hướng.

## Mốc trên sprite và nhịp

Đơn vị sân (1 đơn vị = 1 px ở 960×540). Điểm trên sprite đo từ góc trái trên ảnh gốc, đã bỏ nền xanh, nền trong suốt tô màu viền để mipmap không ngả xanh.

| Sprite | Kích thước gốc | Điểm nắm | Tâm | Cỡ cầm / bay |
| --- | --- | --- | --- | --- |
| `kunai.png` | 669×235 | (195; 117) | (330; 117) | 14 / 14 |
| `shuriken.png` | 645×651 | (300; 345) | (322; 325) | 20 / 25 |

- **Cỡ ở 640×360.** Kunai 9,3 px, shuriken bay 16,7 px, shuriken cầm và đeo 13,3 px.
- **Xoay.** Shuriken 2,5 vòng/giây tính theo thời gian hiển thị. Bay trái lật sprite và quay ngược chiều, vệt cung xoáy kéo ngược chiều quay. Kunai bám tiếp tuyến, không xoay.
- **Nhịp (giây).** Thường: rút 0,14, ra đòn 0,10, thu 0,18. Pow: gỡ 0,22, xoay trên tay 0,25, ra đòn 0,10, thu 0,22. Vệt dài dần trong 0,10 s đầu kể từ lúc nhả. Thời điểm phóng vẫn do luật quyết định. [Nhịp đầy đủ](sprites/moc.json)
- **Màu.** Vệt kunai `#ffffff`, gió `#eaf4ff`. Vệt shuriken `#fff3c4` cộng lõi trắng. Chớp `#ffffff` và `#fff3c4`. Bụi `#ddab79`. Khói `#f4f0e4`.

## Kết quả đo

Số giao vùng đầu theo hướng phải / trái (hai hướng bằng nhau), đơn vị px². Ô đầu tính cả viền alpha > 0, ô sau dùng ngưỡng 50%. [CSV](do-vung-dau.csv)

| Cỡ | Đeo lưng | Cầm kunai | Cầm shuriken |
| --- | ---: | ---: | ---: |
| 960×540 | 24 / 9 | 0 / 0 | 62 / 36 |
| 640×360 | 15 / 5 | 0 / 0 | 35 / 15 |
| ×4 | 176 / 127 | 0 / 0 | 697 / 580 |

- Alpha của vũ khí tại điểm nhả (31; −17) bằng **0** ở cả ba cỡ, cả hai hướng, cho kunai và shuriken. Khoảng hở ở điểm nhả sạch.
- Đạn bay theo đúng cấu hình `weapon_dart`: một đạn, một va chạm, góc 37°. Godot ghi hố **18** và tầm **82** cả thường, Pow và +ST. Điểm chạm (318; 549) khi bắn phải, (1121; 549) khi bắn trái. [Nhật ký MatchRules](preview/luat.json)
- Số giao vùng đầu của shuriken cầm lớn hơn A2 (62/36 so với 26/28 ở 960×540) vì A2 đo ở thân P2 ghép Pillow còn B đo ở khung Godot thật. Theo quyết định 2026-12-11, che mặt không còn là lỗi nếu tư thế hợp lý.

## Khi được duyệt tích hợp

| Tệp | Việc cần làm |
| --- | --- |
| `art/equipment/arsenal/` | Thay `dart.png` (bao tím) bằng `shuriken.png` đeo. Thêm `kunai.png` cho kunai cầm, cài dây và bay. Giữ viền ~1,5 px, bật `mipmaps/generate=true` trong tệp `.import`. Chạy `godot --headless --path . --script res://tests/art_import.gd`. |
| `equipment/battle_weapon_art.gd` | `ITEMS.dart`: đổi `style` và `size`. Nhánh `"dart"` của `projectile`: vẽ kunai bằng sprite. Thêm đạn Pow shuriken xoay, nhánh vệt riêng thay `flight_trail`, chớp xẹt và vết V/X thay chớp ba tia. Mã mẫu: [phi-tieu.gd](preview/phi-tieu.gd). |
| `battle/arena.gd` | Truyền góc xoay theo thời gian hiển thị cho đạn Phi Tiêu Pow (hiện `spin` chỉ cho Lựu Đạn). Đảo dấu khi bay trái. Đổi đạn Pow thành shuriken khi bật Nộ. |
| `equipment/battle_avatar.gd` · `catalog.json` | Chuyển `hold` của `weapon_dart` từ `launch: "fixed"` sang ném tay có điểm đeo, điểm nhả (31; −17). Đổi vật cầm khi Pow chưa có, cần mã ở avatar. Chỉnh bằng công cụ `weapon-fit-editor`. Tăng `catalog_revision`. |
| `equipment/catalog.json` | Giữ `weapon_dart`, chỉ số và `combat`. Mô tả món nên đổi cho khớp kunai và shuriken. |

Giữ `pow_crater` mặc định 1 và vùng sát thương 82. Không cần đổi `match_rules.gd`.

## Điểm chờ duyệt

1. Kunai cầm chỉ dài 14 px, ở 640×360 còn 9 px: đọc như một nét nhọn nhỏ, khía và vòng đuôi không thấy. Giữ cỡ này, hay tăng lên 16–18 px cho tay cầm?
2. Độ đậm của vệt xé gió trên các nền Bến Mây khác (mái nhà, cầu vồng) chưa thử. Kiểm khi tích hợp.
3. Chớp Pow hơi sáng so với vết chạm, so với hố 18 là rõ. Giữ, hay giảm 20%?
4. Tay nắm gốc cánh shuriken che một phần cánh ở khung giữ lực. Chấp nhận, hay dịch điểm nắm ra ngoài hơn?

## GIF chuyển động (thêm 2026-12-11)

Chụp liên tục như GIF Lựu Đạn: [preview/gif.gd](preview/gif.gd) mô phỏng một lượt bằng `MatchRules` thật trên Bến Mây,
phát lại 50 khung/giây; đạn ở vị trí luật (bước 25 Hz) như `arena.gd`, góc xoay shuriken theo thời gian hiển thị.
Ghép bằng `python3 -I preview/ghep-gif.py`. Clip cận cảnh phát chậm ×0,5; clip toàn lượt đúng tốc độ.

| Clip | Thường | Pow |
| --- | --- | --- |
| Toàn lượt ×2 | [gif/phi-tieu-thuong-toan.gif](gif/phi-tieu-thuong-toan.gif) | [gif/phi-tieu-pow-toan.gif](gif/phi-tieu-pow-toan.gif) |
| Nhân vật ×4 | [gif/phi-tieu-thuong-nhan-vat.gif](gif/phi-tieu-thuong-nhan-vat.gif) | [gif/phi-tieu-pow-nhan-vat.gif](gif/phi-tieu-pow-nhan-vat.gif) |
| Đạn bay ×4, camera bám đạn | [gif/phi-tieu-thuong-dan-bay.gif](gif/phi-tieu-thuong-dan-bay.gif) | [gif/phi-tieu-pow-dan-bay.gif](gif/phi-tieu-pow-dan-bay.gif) |
| Va chạm ×4 | [gif/phi-tieu-thuong-va-cham.gif](gif/phi-tieu-thuong-va-cham.gif) | [gif/phi-tieu-pow-va-cham.gif](gif/phi-tieu-pow-va-cham.gif) |

Lượt mẫu: góc 37°, lực 0,17, không gió; đạn bay 0,65 s rồi chạm (318; 549). Khi chạm, bản đồ đổi sang trạng thái đã
khoét hố nên vài chi tiết trang trí mặt sàn tắt; đây là cách `skyport_art.gd` vẽ ô bị khoét, không phải lỗi preview.
