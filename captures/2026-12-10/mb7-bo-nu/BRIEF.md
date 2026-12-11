# Brief: năm bộ outfit nữ trên model B (SD-11 MB-7)

Năm bộ nữ (Phi công, Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng) chỉ có ảnh atlas cũ (`outfits_female.png`). Vì `look()` trả `{}` khi `frame != "male"`, nhân vật nữ luôn rơi về rig cũ.

Theo [phương án A](../../../docs/plan/sd-11-model-b-migration.md#mb-6--phương-án-a-dùng-chung-thân-b-khác-đầu-và-đồ-rời), nam và nữ dùng chung ma-nơ-canh thân B và chỉ khác ở đầu, mặt và đồ.

Rà bản cũ ([`tham-chieu/00-nam-nu-atlas-cu.png`](tham-chieu/00-nam-nu-atlas-cu.png)). Người dùng chốt ngày 2026-12-10:

| Bộ nữ | So với bộ nam | Thân B | Mũ khi mặc Set | Tóc khi mặc Set |
| --- | --- | --- | --- | --- |
| Phi công | Giống, chỉ khác tóc (bím thấp) | **Dùng chung** thân Phi công B (thân 0) | `hat_aviator` | Tóc nữ MB-6, đề xuất T1 (bob hai búi) |
| Trinh sát | Giống. Có thêm dây đeo chéo, áo trong đỏ cam | **Dùng chung** thân Trinh sát B (MB-5) | Không | Đề xuất T2 (đuôi ngựa) |
| Thợ máy | Giống, dáng gọn hơn | **Dùng chung** thân Thợ máy B (MB-5) | Kính bảo hộ `hat_mechanic_goggles` (MB-5) | Đề xuất T1 |
| Bưu tá Mây | Váy ngắn tím, tất đen, nơ cổ, túi đeo chéo | **Tờ thân nữ riêng** `courier_female`, vẽ trên cùng ma-nơ-canh | `hat_courier` (dùng chung với nam) | Đề xuất T0 (bob) |
| Thuyền trưởng | Áo ngắn cài hai hàng khuy, váy xếp ly đỏ rượu, tất đen | **Tờ thân nữ riêng** `captain_female`, vẽ trên cùng ma-nơ-canh | `hat_captain` (dùng chung với nam) | Đề xuất T1 |

- **Tờ thân nữ riêng** vẫn dùng đúng khung, cổ, đế và khớp tay của ma-nơ-canh B. Rig, neo và hoạt ảnh không đổi. Chỉ có thêm một số thân trong `StyleB.BODY_SHEETS`.
- **Tóc**: chỉ dùng các kiểu tóc nữ MB-6 đã qua duyệt, không vẽ tóc riêng cho từng Set. Cách gán ở bảng trên là đề xuất. Chốt khi MB-6 biết kiểu nào qua cổng.
- **Mũ** dùng lại lớp B của bộ nam, không vẽ mũ nữ.

Brief này chỉ vẽ **hai tờ thân nữ riêng**. Ba bộ dùng chung thân thì không vẽ gì, chỉ gán khi tích hợp (mục 5).

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Kết quả ghi vào `captures/2026-12-10/mb7-bo-nu/out/`.

**Làm từng món, qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

1. Cổng A · Concept: đủ các tờ ở mục 3.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A của món đó đã duyệt.

**Thứ tự và điều kiện bắt đầu.**

| Món | Bắt đầu cổng A khi |
| --- | --- |
| `courier_female` | Bưu tá Mây nam (MB-5) đã qua cổng A, để áo nữ theo đúng thiết kế đã duyệt |
| `captain_female` | Thuyền trưởng nam (MB-5) đã qua cổng A |

- Tờ ghép cần đầu nữ MB-6. Nếu MB-6 chưa qua cổng A, tạm dùng đầu B hiện tại cộng `hair_bob` và ghi rõ trên tờ.
- Cổng B cần MB-6 xong cổng B.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/outfit.md` (mục "Phong cách B: vẽ trên ma-nơ-canh"), `prompts/style-lock.md`
- `docs/design/body-size-chuan.md`, mục "Thân nằm và thân cầm (MB-17)"
- `captures/2026-12-10/mb5-bo-nam/BRIEF.md` và concept đã duyệt của bộ nam cùng tên trong `captures/2026-12-10/mb5-bo-nam/out/`
- `captures/2026-12-10/dau-nu-b/BRIEF.md` (đầu và tóc nữ MB-6)
- `docs/design/set-nhan-gia-gio.md`: các chỗ lệch cần tránh (đầu thu nhỏ, chân bị nén)

## 2. Món

Giữ nguyên `item_id`, giá và chỉ số.

| Mục | Bưu tá Mây nữ | Thuyền trưởng nữ |
| --- | --- | --- |
| `item_id` | `outfit_female_courier` | `outfit_female_captain` |
| Tên tờ thân | `body_courier_female_{ground,hold,front}.png` | `body_captain_female_{ground,hold,front}.png` |
| Ảnh cũ | `tham-chieu/outfit_female_courier-atlas-cu.png` | `tham-chieu/outfit_female_captain-atlas-cu.png` |
| Giữ từ bản nam MB-5 | Áo kem, cầu vai tím, ống tay tím, ủng tím, màu và nét | Áo xanh tím than viền vàng, cầu vai, ống tay đỏ rượu, ủng |
| Phần riêng nữ | Váy ngắn tím trên đầu gối, tất đen, nơ cổ đỏ tím, túi thư đeo chéo trước bụng | Áo ngắn hai hàng khuy có thắt lưng, váy xếp ly đỏ rượu viền vàng, tất đen |

## 3. Cổng A · Concept (`out/<item_id>/concept/`)

Theo mục "Cổng A phải trình" của `prompts/outfit.md`:

| Tờ | Nội dung |
| --- | --- |
| `<id>-cam.png` | Trên `fit/body_hold.png`: thân, bắp tay, cẳng tay ở đúng chỗ trong tờ. Thêm bản ghép đủ đầu cầm Pháo ở 15°, 45°, 78°: tay gập ở khuỷu |
| `<id>-nam-bo-0.png`, `-1`, `-2` | Trên `fit/body_ground_0.png`, `_1`, `_2`, mỗi khung một ảnh. Váy nằm trọn trong khung xanh. Ở khung nằm và bò, váy rủ theo trọng lực, không bay lên |
| `<id>-dung.png` | Trên `fit/body_front.png`: cằm đè cổ áo, đế giày trên đường đế, rộng kể cả tay không quá 0,7 bề ngang đầu |
| `<id>-ghep.png` | Ghép đầu nữ (mặt và tóc MB-6) với mũ của Set, cả hai hướng. Đặt cạnh bản nam MB-5 và bản atlas nữ cũ |
| `<id>-nho.png` | Thu về 960×540 và 640×360 trên nền Bến Mây, cạnh nhân vật nam cùng bộ. Kiểm nhận ra giới ở cỡ chơi |

Yêu cầu chung:

- Một ma-nơ-canh mỗi lần, kèm `-guide.png` cùng tên, ảnh concept nam MB-5 đã duyệt và ảnh atlas nữ cũ. Thêm vào prompt: "Paint the outfit on the grey body of the supplied canvas. Keep the bald head, the canvas size and every pixel outside the body unchanged. Keep the whole body inside the blue frame; the feet stay on the green line."
- Không đổi dáng thân: không thu eo, không thu vai, không kéo dài chân. Nét nữ đến từ váy, tất, nơ và đầu.
- Căn ảnh bằng `tools/align_to_mannequin.py align`, rồi chạy `tools/pack_body_sheet.py extract` và `tools/fit_check.py --kind <canvas>`. Nếu thân hoặc váy vượt khung thì sinh lại. Không nén.
- Không vẽ mũ, tóc hay vũ khí lên thân. Không thêm gì phủ lưng, vì vũ khí đeo sau lưng nằm dưới thân.
- Nhãn và mốc vẽ đè bằng script (PIL). Ghi prompt vào `out/PROMPTS.md`.

Trình xong thì **dừng** chờ duyệt.

## 4. Cổng B · Bản nháp ingame (`out/<item_id>/ingame/`)

Chỉ làm khi cổng A của món đó đã duyệt, và MB-6 đã có đầu nữ qua cổng B.

- `pack_body_sheet.py extract` từng khung. Chạy `fit_check.py` cho bốn khung và khung chính diện `--kind outfit_front`. Rồi `pack --name courier_female` hoặc `captain_female`.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo bằng cảnh preview tạm, theo cách thay ảnh trên GPU của `tools/captures/sd11_nhan_gia_gio_b.gd`. Đủ các tư thế: nằm, bò A và B, trúng đòn, khóc, ngắm Pháo 15° → 78° cả hai hướng, chính diện ở Túi và HUD. Kèm tờ mười bốn vũ khí cạnh bản nam.
- Ghi `GHI-CHU-INGAME.md`: kết quả `fit_check`, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt.

## 5. Tích hợp (Claude làm, sau cổng B và sau MB-6, MB-11)

- `StyleB.BODY_SHEETS`: thêm hai số thân nữ. `ProfileArt.SETS` gán:
  - Phi công nữ → 0
  - Trinh sát nữ, Thợ máy nữ → số thân của bộ nam MB-5
  - Bưu tá Mây nữ, Thuyền trưởng nữ → số thân nữ mới
- `SET_HEADS` của năm bộ nữ: mũ như bảng đầu trang, tóc nữ MB-6 đã duyệt. Mặt nữ lấy theo `frame`.
- Giữ `item_id` riêng cho bộ nữ, để hồ sơ cũ không phải migrate. Giới của món ghi bằng trường `gender` của MB-11.
- Bỏ đường atlas của từng bộ nữ. Xóa `outfits_female.png` và `courier_front.png` để dành cho MB-9.
- Chạy `avatar_layers`, `body_fit`, `ui_smoke`.

## 6. Ràng buộc

- Không chép hình hay tên riêng của game khác. Thiết kế lấy từ bản atlas cũ của dự án và concept MB-5 đã duyệt.
- Không commit. Không đổi giá, chỉ số hay `item_id`.
