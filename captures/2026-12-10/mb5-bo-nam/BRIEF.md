# Brief: vẽ lại bốn bộ outfit nam trên model B (SD-11 MB-5)

Bốn bộ nam (Bưu tá Mây, Thợ máy, Thuyền trưởng, Trinh sát) vẫn vẽ bằng atlas ngang cũ.

- Bưu tá Mây và Thợ máy chưa có thân B. Khi mặc một trong hai bộ này, cả nhân vật rơi về rig atlas cũ, gồm cả lỗi tay duỗi và thần công cao quá đầu.
- Thuyền trưởng (thân 1) và Trinh sát (thân 2) là ảnh atlas cũ co về tỷ lệ B. Hai Set này đang ẩn (`Catalog.HIDDEN_SETS`).

Mỗi bộ cần vẽ lại đủ bốn khung thân trên ma-nơ-canh B, như Phi công và Nhẫn Giả Gió. Giữ nguyên thiết kế, màu và chi tiết nhận diện của bản cũ (xem `tham-chieu/00-bon-bo-nam-atlas-cu.png`), chỉ đổi tỷ lệ sang model B.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-10/mb5-bo-nam/out/`.

**Làm từng món, qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A của món đó đã duyệt.

Thứ tự món: **Bưu tá Mây, Thợ máy, Thuyền trưởng, Trinh sát**. Hai bộ đầu đang hiện trong game và kéo cả nhân vật về rig cũ. Thuyền trưởng có sẵn mũ B (MB-1). Trinh sát cuối vì Set đang ẩn và mũ Trinh sát chưa có lớp B (MB-3). Món sau bắt đầu cổng A khi món trước đã qua cổng A.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/outfit.md` (mục "Phong cách B: vẽ trên ma-nơ-canh")
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`
- `docs/design/body-size-chuan.md`, mục "Thân nằm và thân cầm (MB-17)"
- `docs/design/set-nhan-gia-gio.md`: Set gần nhất đã qua cả hai cổng, gồm cả các chỗ lệch cần tránh (đầu thu nhỏ, chân bị nén)
- Món chuẩn để so: `outfit_male_pilot`, ảnh `art/equipment/body/chuan/body_front.png`, `body_ground.png`, `body_hold.png`
- `docs/plan/sd-11-model-b-migration.md`, hàng MB-5 và MB-13 (tay cầm gập ở khuỷu, không thêm ảnh tay theo góc)

## 2. Món

Giữ nguyên `item_id`, giá và chỉ số. Đây là vẽ lại món cũ, không phải món mới.

| Mục | Bưu tá Mây | Thợ máy | Thuyền trưởng | Trinh sát |
| --- | --- | --- | --- | --- |
| `item_id` | `outfit_male_courier` | `outfit_male_mechanic` | `outfit_male_captain` | `outfit_male_scout` |
| Ảnh cũ | `tham-chieu/outfit_male_courier-atlas-cu.png` | `…mechanic-atlas-cu.png` | `…captain-atlas-cu.png` | `…scout-atlas-cu.png` |
| Màu chính, phụ | Kem, tím; viền vàng | Xám than đậm; vàng cam, đồng | Xanh tím than, đỏ rượu; viền vàng | Xanh ô liu, nâu; khăn cam |
| Chi tiết giữ | Áo kem cài chéo, cầu vai tím, túi thư tím có phong bì, quần và ủng tím | Quần yếm, bánh răng ở ngực, móc treo, ống tay vàng cam, ốp gối, giày nâu | Áo khoác dài đuôi tôm, cầu vai vàng, gi-lê kem, cà vạt đỏ, ủng đen | Gi-lê nhiều túi, khăn cam buộc cổ, áo nâu xắn tay, quần túi hộp, giày nâu |
| Đầu khi mặc Set (`SET_HEADS`) | Mũ `hat_courier` (đã có B), tóc `hair_swept` | Tóc `hair_tousled`, kính bảo hộ `hat_mechanic_goggles` đẩy lên trán (lớp đầu riêng của Set, không bán riêng) | Mũ `hat_captain` (đã có B), tóc `hair_swept` | Tóc `hair_short` |
| Lỗi đang gặp | Rơi về rig cũ: tay duỗi khi ngắm cao, thần công trên đầu | Như Bưu tá Mây | Thân atlas co, tay `ProfileArt.draw_arm` còn kéo giãn | Như Thuyền trưởng |

## 3. Cổng A · Concept (`out/<item_id>/concept/`)

Theo mục "Cổng A phải trình" của `prompts/outfit.md`:

| Tờ | Nội dung |
| --- | --- |
| `<id>-cam.png` | Áo trên `fit/body_hold.png`: thân, bắp tay, cẳng tay ở đúng chỗ trong tờ; thấy rõ cổ, hai vai, khuỷu. Thêm một bản ghép đủ đầu đang cầm Pháo ở góc 15°, 45° và 78°: tay gập ở khuỷu, không duỗi dài. |
| `<id>-nam-bo-0.png`, `-1`, `-2` | Áo trên `fit/body_ground_0.png`, `_1`, `_2`, mỗi khung một ảnh |
| `<id>-dung.png` | Áo nhìn thẳng trên `fit/body_front.png`: cằm đè cổ áo, đế giày trên đường đế, rộng kể cả tay không quá 0,7 bề ngang đầu |
| `<id>-ghep.png` | Ghép với đầu của Set (hàng "Đầu khi mặc Set"), cả hai hướng; đặt cạnh Set Phi công B và bản atlas cũ của chính bộ đó |
| `<id>-nho.png` | Các khung trên thu về đúng cỡ 960×540 và 640×360 trên nền Bến Mây |

Yêu cầu chung:

- Đưa imagegen **một ma-nơ-canh mỗi lần**, kèm ảnh `-guide.png` cùng tên và ảnh atlas cũ của bộ đó làm tham chiếu thiết kế. Thêm vào prompt: "Paint the outfit on the grey body of the supplied canvas. Keep the bald head, the canvas size and every pixel outside the body unchanged. Keep the whole body inside the blue frame; the feet stay on the green line."
- Ảnh lệch khung thì căn bằng `tools/align_to_mannequin.py align`. Rồi chạy `tools/pack_body_sheet.py extract` và `tools/fit_check.py --kind <canvas>`. Lỗi chặn (thân vượt khung) thì sinh lại, **không nén chân hay thu đầu**. Đây là hai lỗi của Nhẫn Giả Gió.
- Ảnh nguồn tạo ở cỡ bằng ma-nơ-canh hoặc lớn hơn; không phóng ảnh nhỏ lên.
- Áo đuôi tôm của Thuyền trưởng phải nằm trọn trong khung ở cả ba khung nằm. Nếu vượt khung thì rút ngắn đuôi áo, không nén cả thân.
- Không vẽ mũ, kính, tóc hay vũ khí lên thân. Đầu B trọc giữ nguyên.
- Vũ khí đeo sau lưng được vẽ dưới thân: không thêm áo choàng hay túi to phủ lưng. Túi thư của Bưu tá Mây đặt bên hông, phía trước.
- Nhãn cổ, vai, hông, đế giày vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Mỗi tờ đặt bản atlas cũ cạnh bản đề xuất.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê những điểm người dùng cần chọn.

### Đã chốt (người dùng duyệt 2026-12-10)

1. **Thứ tự** Bưu tá Mây, Thợ máy, Thuyền trưởng, Trinh sát.
2. **Kính bảo hộ Thợ máy là lớp đầu riêng** `hat_mechanic_goggles`, chỉ đi kèm Set, không bán riêng (như `hair_ninja`). Vẽ theo mẫu phụ kiện (`prompts/accessory.md`) trên `fit/head_side.png` và `fit/head_front.png`, đẩy lên trán, nằm trên tóc `hair_tousled`, dây kính vòng ra sau đầu. Cổng A của Thợ máy thêm tờ `outfit_male_mechanic-kinh.png`: kính trên đầu trọc và trên tóc Rối nâu, hai hướng, bốn biểu cảm (mắt không bị che). Cổng B chạy `fit_check.py --kind hat_side`, `hat_front` và cắt bằng `tools/align_to_mannequin.py crop` để ghi gốc, cỡ vào `layers.json`; tóc dùng bản `_under_hat` nếu kính che đỉnh tóc.
3. **Mũ Trinh sát.** Bản atlas cũ không đội mũ. Giữ `SET_HEADS` chỉ có tóc `hair_short`, mũ làm riêng ở MB-3.

## 4. Cổng B · Bản nháp ingame (`out/<item_id>/ingame/`)

Chỉ làm khi cổng A của món đó đã duyệt. Vẫn không ghi vào `art/`, `equipment/`.

- Tách lớp: `pack_body_sheet.py extract` cho từng khung, `fit_check.py` cả bốn khung nằm, cầm và khung chính diện `--kind outfit_front`, rồi `pack --name <tên>` ra `body_<tên>_ground.png`, `body_<tên>_hold.png`. Thân chính diện đúng khổ `body_front.png`.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo bằng cảnh preview tạm. Có thể chép cách thay ảnh trên GPU của `tools/captures/sd11_nhan_gia_gio_b.gd`. Chụp nằm, bò A và B, trúng đòn, khóc, ngắm Pháo 15° → 78° hai hướng, chính diện ở Túi và HUD. Kèm tờ mười bốn vũ khí đeo và cầm cạnh Phi công.
- `GHI-CHU-INGAME.md`: kết quả `fit_check`, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp: thêm số thân vào `StyleB.BODY_SHEETS`, `ProfileArt.SETS`, `SET_HEADS`, bỏ nhánh atlas của bộ đó, rồi chạy `avatar_layers`, `body_fit`, `ui_smoke`.

## 5. Ràng buộc

- Không chép hình, tên riêng của game khác. Thiết kế lấy từ bản atlas cũ của chính dự án.
- Không commit. Không đổi giá, chỉ số hay `item_id`.
- Chỉ làm phần nam. Bộ nữ thuộc MB-7, chờ đầu nữ B (MB-6).
