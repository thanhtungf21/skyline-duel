# Brief: vẽ icon Hòm may mắn (`box_lucky`)

Hòm may mắn (SD-17, `docs/plan/sd-17-loot-box.md`) đã chạy trong Cửa hàng › Đạo cụ › Hòm, commit `5063424`. Hình hòm đang là **ô đỏ có dấu "?"** vẽ bằng code (`_draw_box_art` trong `ui/shop_panel.gd`). Đợt này vẽ hình thật: hòm đóng và hòm mở nắp cho lúc mở.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-08/sd17-hom/out/`.

**Làm qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: tờ ở mục 3. Sửa theo góp ý tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt.

## 1. Đọc trước

- `docs/plan/sd-17-loot-box.md`: luật hòm, màn hòm, chỗ hình xuất hiện.
- Ảnh màn hiện tại (ô "?" giữ chỗ): `captures/2026-12-08/sd17-hom-may-man/01-dao-cu-hom-960.png` (thẻ hòm trong lưới), `03-mo-1-960.png` (màn hòm, sân khấu tròn gỗ), `04-mo-10-960.png` (mười ô kết quả).
- `docs/workflow/asset-requests.md`, mục hai cổng duyệt.
- `docs/skills/skyline-item-icon/SKILL.md` và `prompt.md` cùng thư mục: phong cách icon đã khóa, cỡ 192×192, kiểm ở cỡ nhỏ.
- Icon mẫu nét đã duyệt: `art/items/illustrated/teleport.png`, `freeze.png`, `stealth.png`.
- Bùa đã qua cổng A: `captures/2026-12-08/sd11-bua/out/concept/cong-a-bua-v2.png`. Hòm phải khác hẳn bùa và đá.
- Tham khảo cơ chế: DDTank41 `7fcb552` `Bussiness/Managers/ItemBoxMgr.cs`, Gunny Java `65a65c7` `backend/src/CloudStore.java` → `giftOpen`. **Chỉ học cơ chế**, không chép hình hòm của Gunny.

## 2. Món

| Mục | Hòm may mắn |
| --- | --- |
| id trong kho | `box_lucky` (stack trong `profile.stones`) |
| Tên tệp | `box_lucky.png` (đóng), `box_lucky_open.png` (mở nắp) |
| Công dụng | Mở ra 1 món ngẫu nhiên; 8% món hiếm, lần thứ 10 chắc chắn hiếm |
| Màu chủ | Đỏ cam `#c4411b` như ô giữ chỗ, viền và khóa vàng đồng. Khác Bùa may 15% (giấy đỏ): hòm là khối gỗ/kim loại, không phải giấy |
| Chữ trên hình | Không |
| Nét | Phong cách Skyline: viền xanh than bo mềm, 3–4 tông phẳng mỗi màu, một mảng bóng, một cạnh sáng, sáng từ trên trái. Không quầng sáng, tia sáng hay hạt sáng rời ở bản đóng |

**Ba hướng cho cổng A** (vẽ cả ba, người dùng chọn một):

| Hướng | Mô tả |
| --- | --- |
| A · Rương khí cầu | Rương gỗ đỏ nắp vòm, hai đai đồng, ổ khóa hình đám mây. Gợi bầu trời của Skyline |
| B · Hộp quà nơ | Hộp vuông đỏ, ruy băng vàng chéo chữ thập, nơ to trên nắp. Dễ đọc là "quà" ở cỡ nhỏ |
| C · Hòm hải tặc trời | Rương gỗ tối đai sắt, góc bọc đồng, khóa tròn có dấu "?" khắc nổi (hình, không phải chữ) |

**Bản mở nắp**: cùng hòm, nắp bật lên khoảng 60°, trong lòng có ánh vàng phẳng (mảng màu, không hạt sáng). Dùng khi các món bay ra. Cần khớp vị trí đáy với bản đóng để đổi hình không giật.

## 3. Cổng A · Concept (`out/concept/`)

Một tờ PNG `cong-a-hom.png`:
- Ba hướng, mỗi hướng hai bản (đóng, mở) ở cỡ chi tiết khoảng 192 px.
- Mỗi hướng ở các cỡ trong game: **130 px** (sân khấu màn hòm), **56 px** (thẻ lưới), **32 px** (giỏ hàng, ô kết quả), **18 px** (dòng tỉ lệ).
- Các cỡ nhỏ đặt trên hai nền của Cửa hàng: giấy `#f6e9cb` viền `#b98d55`, và gỗ `#4a2a14`.
- Bản 130 px đặt lên sân khấu tròn gỗ (`#5a3112` và `#7a4218`, đường kính 124 và 88 px) như `03-mo-1-960.png`.
- Một hàng so: ô "?" hiện tại (cắt từ `03-mo-1-960.png`), Bùa may 15% (từ `cong-a-bua-v2.png`) và đá cường hóa C1 ở 56 và 18 px, để thấy hòm khác hẳn.
- Nhãn và cỡ chữ trên tờ vẽ bằng script (PIL), không để AI vẽ chữ.
- Lưu prompt đã dùng vào `out/concept/prompt.md`.

**Dừng chờ người dùng chọn hướng và duyệt bản đóng, bản mở.**

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)

Chỉ làm khi cổng A đã duyệt.
- Xuất hai PNG RGBA nền trong suốt thật, cắt vào ô 192×192, chừa 6 px mỗi bên (đoạn mã trong `docs/skills/skyline-item-icon/SKILL.md`). Đáy hòm ở cùng dòng y trong hai tệp.
- Render Godot 960×540 và 640×360 qua màn hình ảo (`docs/workflow/screen-capture.md`), không ghi đè `art/`. Nạp ảnh từ `captures/` bằng `Image.load_from_file` trong một kịch bản chụp riêng, dùng `tools/captures/sd17_loot_box.gd` làm mẫu, rồi chụp:
  - Đạo cụ › Hòm: thẻ hòm trong lưới;
  - màn hòm khi chưa có hòm (bản đóng làm nhạt), khi có hòm, và sau Mở 10 (bản mở nắp, mười ô kết quả).
- `GHI-CHU-INGAME.md`: cỡ đo được, chỗ lệch so với concept.

**Dừng chờ người dùng duyệt.**

## 5. Sau duyệt (Claude làm, không thuộc đợt này)

- Chép vào `art/items/boxes/`, bật mipmaps.
- Thay `_draw_box_art` bằng ảnh; bản đóng khi chờ, bản mở khi các món bay ra; hết hòm làm nhạt bằng `modulate`.
- Chạy `tests/ui_smoke.gd`, `tests/loot_box.gd`, chụp lại bằng `tools/captures/sd17_loot_box.gd`.

## 6. Ràng buộc

- Không chép hình, tên riêng hay hiệu ứng của Gunny hay game khác. Chỉ học cơ chế.
- Không commit. Không đổi bảng rơi, giá hay luật hòm.

## 7. Gộp đợt SD-18

Người dùng gộp hình Rương Thần Tài và Chìa Thần Tài vào đợt này (2026-12-08). Xem `BRIEF-sd18.md` cùng thư mục, kết quả ở `out/sd18/`.

## 8. Kết quả cổng A (2026-12-08)

Người dùng duyệt **hướng A · Rương khí cầu**, cả bản đóng và bản mở trong `out/concept/cong-a-hom.png`. Làm cổng B (mục 4) với hướng A, cùng lượt với cổng B của `BRIEF-sd18.md`.
