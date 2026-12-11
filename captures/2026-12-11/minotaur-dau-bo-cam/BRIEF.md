# Brief: tạo hiệu ứng Pow "đầu bò cầm tay" của Búa Minotaur

Mã task: SD-11 (MB-19, dải ném). Ngày 2026-12-11. Hai cổng duyệt theo [quy trình trang bị](../../../docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). **Dừng ở mỗi cổng, chờ người dùng duyệt.**

## Vì sao làm

Búa Minotaur đã vào dải ném MB-19 (nhánh `sd-11/minotaur-nem`, chưa merge). Khi tích lực Pow, búa rời lưng là búa, tới tay thì hóa đầu bò (cờ `pow_morph`). Hiện ảnh cầm tay dùng chung `art/equipment/arsenal/minotaur/dau_bo.png`, vốn là **ảnh bay**: lửa kéo dài ra sau theo hướng bay. Cầm trên tay thì trông như đang bay ngang. Người dùng chốt (2026-12-11): **cầm tay và bay phải khác nhau**. Ảnh bay giữ nguyên.

## Món

| Mục | Giá trị |
| --- | --- |
| Tên | Đầu bò cầm tay (Pow Búa Minotaur) |
| Tệp dự kiến | `art/equipment/arsenal/minotaur/dau_bo_cam.png` (một khung). Nếu chọn lửa động: `dau_bo_cam_0..2.png`, mỗi khung ~0,1 s, lặp |
| Dùng ở | `hold.hand.held_pow` của `weapon_minotaur` trong `equipment/catalog.json`, vẽ bằng `HandLayer.draw_held` |
| Lúc hiện | Từ khi búa tới tay (cuối khung Rút, ~0,23 s) qua Ngắm, Lấy đà 1, Lấy đà 2 (giữ tới khi thả). Thả là đạn bay `dau_bo.png` |
| Giữ nguyên | Mặt bò của `dau_bo.png`: sừng ngà cong, mõm vuông kem, mắt vàng, thân đỏ tía, lửa hồng–kem, viền tím than dày. Cùng một con bò, chỉ khác dáng lửa |
| Cỡ trong trận | Cạnh dài ~20–24 đơn vị trận (ảnh bay 26,4). Đọc rõ ở 640×360 |

## Khác biệt bắt buộc giữa cầm và bay

- **Bay** (`dau_bo.png`, không đổi): lửa thuôn dài ra phía sau, khung ngang 237×123, mõm hướng tiến.
- **Cầm**: lửa **không kéo dài theo một hướng ngang**. Khung gần vuông, gọn. Lửa bốc **lên trên** (như ngọn đuốc) hoặc ôm sát gáy. Gốc lửa có một điểm rõ để **nắm tay** (lõi năng lượng hoặc cán búa).

## Ba hướng cần trình ở A1 (chọn một)

Đã có ảnh phác ghép thô từ `dau_bo.png` (chỉ để chốt hướng, không dùng làm ảnh cuối): `phac/p1-duoc.png`, `phac/p2-gon.png`, đặt vào khung ném thật ở `godot/dau-bo-cam-phac.png`. Dựng lại bằng `phac-huong.py` và `chup-phac.gd`.

1. **P1 · Đuốc**: đầu bò quay phải, lửa từ gáy bốc thẳng lên trên-sau như ngọn đuốc, chân lửa thu về một lõi sáng dưới cằm để nắm.
2. **P2 · Gọn**: lửa chỉ còn một quầng ngắn ôm sát gáy và sừng, khung nhỏ nhất, ít che mặt nhất.
3. **P3 · Cán búa hóa bò**: tay vẫn nắm **cán búa quấn da** của `bua.png`, đầu búa sắt đã tan thành đầu bò lửa, lửa bốc lên. Liền mạch với "búa tan thành năng lượng" của A2 (`BRIEF-A2-MINOTAUR.md`). Cần kiểm thêm: cán có còn bay theo không (không: lúc thả chỉ đầu bò bay).

## Điểm kỹ thuật phải xử lý (Claude rà ở cổng B)

- `draw_held` xoay ảnh theo góc cầm (−30°) cộng `swivel` của khung lấy đà. Ở hai khung lấy đà, đầu bò quay ngang (sừng chỉ ra sau), thấy rõ trong ảnh phác. Hai cách, chốt ở cổng B:
  - Vẽ ảnh sẵn theo hướng trong tay (nghiêng sẵn bù góc).
  - Thêm cờ `held_upright` cho ảnh Pow để không xoay theo khung, chỉ tịnh tiến theo nắm tay. Khuyến nghị: cách này, vì lửa luôn bốc lên trên.
- Khung Lấy đà 1, 2 vẽ đè lên đầu (`over_head`). Đo phần che mặt ở 960 và 640 (tham khảo, người dùng đã chốt che mặt chấp nhận được nếu tư thế hợp lý).
- Mốc nắm (`grip`, px trong ảnh) và `scale` ghi kèm ảnh, đo bằng script.

## Cổng A · Concept (làm ở `captures/2026-12-11/minotaur-dau-bo-cam/a/`)

1. **`dau-bo-cam-huong.png`**: ba hướng P1, P2, P3 cỡ lớn, cạnh `dau_bo.png` bay để thấy khác biệt. Mỗi hướng có bản thu nhỏ đúng cỡ trận ở 960 và 640.
2. **`dau-bo-cam-tay.png`**: mỗi hướng đặt vào dải ném thật (Ngắm, Lấy đà 1, Lấy đà 2, Nhả 1), Phi công nam và Nhẫn Giả Gió, chụp bằng `chup-phac.gd` (thay ảnh trong `OPTIONS`).
3. **Nếu chọn lửa động**: ba khung lửa cạnh nhau và GIF lặp.
4. Phần chữ: hướng khuyến nghị, cỡ, mốc nắm, số px che mặt, câu hỏi còn mở.

**Dừng chờ duyệt A.** Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit.

## Cổng B · Bản nháp ingame (chỉ sau khi A duyệt)

Sprite nền trong suốt, viền ~1,5 px màn hình (`tools/measure_outline.py`), ghi mốc nắm. Chụp Godot 960×540 và 640×360, dải ném Thường và Pow, GIF ném tốc độ thật và chậm 4 lần (đường dẫn gửi người dùng tự mở). Ghi chỗ lệch so với concept. **Dừng chờ duyệt B.** Sau đó mới đưa ảnh vào `art/` (bật mipmap), đổi `held_pow` trong catalog và commit cùng dải ném Minotaur.

## Prompt ImageGen

Đính kèm ảnh 1 `art/equipment/arsenal/minotaur/dau_bo.png` (mẫu chỉnh sửa), ảnh 2 `art/equipment/arsenal/minotaur/bua.png` (mẫu nét, và cán búa cho P3).

```text
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.
```

- **P1 · Đuốc**: `Đầu bò lửa của Búa Minotaur lúc đang cầm trên tay, không phải lúc bay. Ảnh 1 là mẫu chỉnh sửa: giữ nguyên mặt bò, sừng ngà cong, mõm vuông kem, mắt vàng, màu đỏ tía và hồng kem, viền tím than dày. Chỉ đổi lửa: lửa không kéo dài ra sau mà bốc thẳng lên trên từ gáy và đỉnh đầu như ngọn đuốc, ba bốn lưỡi lửa nhọn cao bằng sừng. Dưới cằm có một lõi năng lượng hồng sáng tròn nhỏ để bàn tay nắm. Khung gần vuông, gọn. Đầu bò quay phải ba phần tư. Đọc rõ hình ở 20 px.`
- **P2 · Gọn**: `… (cùng câu giữ nguyên như P1) … Chỉ đổi lửa: lửa thu ngắn thành một quầng sát gáy và quanh gốc sừng, không có đuôi. Dưới cằm có một lõi năng lượng hồng nhỏ để bàn tay nắm. Khung nhỏ gọn gần vuông. Đọc rõ hình ở 20 px.`
- **P3 · Cán búa hóa bò**: `… (cùng câu giữ nguyên như P1) … Đầu bò lửa nằm ở đầu cán búa quấn da của ảnh 2, thay cho khối sắt đầu búa, cán búa thẳng đứng bên dưới, lửa bốc lên trên từ gáy. Một vật duy nhất. Đọc rõ hình ở 20 px.`

Ghi prompt đã dùng vào `PROMPTS.md` cùng thư mục. Nhãn, thước, số vẽ đè bằng Pillow, không để AI vẽ chữ số.

## Ràng buộc

- Ảnh Gunny chỉ đối chiếu nhịp, không chép hình, không đính cho AI.
- Không đổi `dau_bo.png` (đạn bay), không đổi nổ, luật, chỉ số.
- Giao Codex: "Đọc `captures/2026-12-11/minotaur-dau-bo-cam/BRIEF.md`, làm cổng A rồi dừng chờ duyệt."
