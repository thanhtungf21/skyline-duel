# SD-11 · Chuyển toàn bộ trang phục sang model B và dọn model cũ

Lập 2026-12-04, sau khi chốt model B (đầu ×1,35, thân ×0,75) làm hướng đi. Mục tiêu: mọi tổ hợp áo/outfit, mũ, kính, tóc đều vẽ trên model B; model ngang cũ (`art/equipment/profile/atlas-*.png`) chỉ còn là fallback tạm thời và bị bỏ khi đủ món chuyển xong.

## Trạng thái hiện tại

`StyleB.applies()` nhận `body in [0, 1, 2]` (Phi công, Thuyền trưởng, Trinh sát), `hair in [0, 1, 2]` (Tóc ngắn, Nâu cúp, Vuốt xanh), `hat in [0, 1, 2, 3]` (không mũ, Phi công, Bưu tá, Thuyền trưởng). Tổ hợp ngoài bảng này vẫn có đường vẽ atlas cũ.

Danh mục theo `equipment/catalog.json`:

| Slot | Số món | Trên model B |
| --- | --- | --- |
| Outfit (bộ, nam + nữ) | 10 | Phi công ✓, Thuyền trưởng ✓, Trinh sát ✓; 7 bộ còn lại dùng atlas cũ |
| Áo (stat_gear) | 5 | Phi công + Chỉ huy + Dã ngoại ✓ (theo bộ); 4 áo lẻ cần thân B |
| Mũ | 5 | Phi công ✓, captain ✓, courier ✓; Mây/La bàn/Thuyền trưởng lẻ cần vẽ |
| Kính | 7 | Tất cả gắn lại trên đầu B (cơ chế mắt–tai) ✓ |
| Tóc | 6 | Tóc ngắn, Nâu cúp, Vuốt xanh và Rối nâu đã dùng model B. Tóc Buộc và Tóc Bạc xéo còn ẩn. |

## Việc làm bằng code (không cần art mới)

1. ~~**Bảng tra thay `applies()` cứng**~~ **Đã làm:** `StyleB` nhận `body in [0,1,2]`, `hat in [0,1,2,3]`; thân atlas cũ được co về tỉ lệ B.
2. ~~**Kính**~~ **Đã làm:** 7 cặp dùng cơ chế `_draw_side_glasses` trên đầu B, kể cả bộ Trinh sát và Thuyền trưởng.
3. **Khuôn fit**: mở rộng `art/equipment/body/chuan/fit/zones` cho từng món mới khi có art.
4. **Kiểm thử**: `tests/avatar_layers.gd` thêm ca mặc từng món mới khi tích hợp.

## Việc cần vẽ art mới (hai cổng, làm bằng Codex theo brief)

Mỗi món qua cổng A (concept đủ cơ chế, vẽ trên ma-nơ-canh) rồi cổng B (sprite + render 960×540/640×360 trong `captures/`) mới tích hợp. Danh sách brief:

- 4 mũ: Mây, Trinh sát, La bàn, Thuyền trưởng.
- 4 thân áo: Giáp vai (Trinh sát), Chần xanh, Dã ngoại, Chỉ huy.
- 9 bộ outfit không phải Phi công (nam: Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng; nữ: Phi công, Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng).
- 3 tóc còn ẩn: Rối, Buộc, Bạc xéo. Tiếp tục căn concept Rối nâu theo [tọa độ model B](../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b).

Lưu ý: torso B dùng `body_ground`/`body_hold`/`body_front` ba tư thế + `GROUND_FRAMES`/`HOLD_*` mốc; brief phải yêu cầu đủ ba tư thế và mốc khớp khung chuẩn.

## Bảng kế hoạch còn mở (cập nhật 2026-12-10)

Trạng thái thực tế hơn mục "Trạng thái hiện tại" bên trên: Set Nhẫn Giả Gió đã có thân model B riêng (`StyleB.BODY_SHEETS`), Tóc Rối nâu đã xong, mũ Thuyền trưởng đã có sprite nhưng còn ẩn. Mỗi hạng mục dùng mã `MB-n`; hình mới đi qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

### Quyết định của người dùng (2026-12-10)

1. **Bỏ hẳn thân cũ.** Không sửa lỗi tay duỗi hay thần công trên atlas ngang cũ; mọi trang phục chuyển sang model B rồi xóa atlas cũ (MB-9). Lỗi tay/thần công ở Thợ máy, Phi công nữ, Áo mặc định hết hiệu lực khi các bộ này có thân B.
2. **Model nữ B thuộc phạm vi demo**, làm theo kế hoạch này (MB-6, MB-7).
3. **Trang phục cũ phải rework cho khớp model B**: không chỉ đổi thân mà kiểm lại tỷ lệ, cổ, vai, tay áo, ba tư thế (MB-5, MB-10).
4. **Cân nhắc cơ chế phân biệt trang phục theo giới tính** (MB-11).

### Hiện trạng giới tính trong code

- Hồ sơ có trường `frame` (`"male"` hoặc `"female"`, kiểm bằng `Wardrobe.MODELS`), lưu trong loadout; `avatar_rig.gd` chọn mặt nữ/nam theo `frame`.
- Món trang phục chưa có trường giới tính riêng trong `catalog.json`; chỉ phân biệt bằng ID (`outfit_male_*`) và `wardrobe_set`. `ui/equipment.gd:1242` tự gán `frame` khi mặc bộ.
- Hai atlas cũ `art/equipment/outfits_male.png`, `outfits_female.png` vẫn là nguồn của bộ nữ; `profile_avatar_art.gd:140` chỉ vẽ model B khi `frame == "male"`.
- Hệ quả: nhân vật nữ hiện luôn rơi về đường vẽ atlas cũ. Đây là lý do MB-6 phải xong trước khi xóa atlas.

### Bảng

| Mã | Hạng mục | Hiện trạng | Bước tiếp | Tiêu chí nghiệm thu | Phụ thuộc |
| --- | --- | --- | --- | --- | --- |
| MB-1 | Mũ Thuyền trưởng | Concept F đã duyệt; sprite `hat_captain_{side,front}.png` và nhánh vẽ `StyleB` đã vào `2261793`; mũ còn trong `Catalog.HIDDEN_HATS` | Chụp `tools/captures/sd11_captain_hat.gd` (chạy `--import` trước), trình ảnh chi tiết, 960×540 và 640×360 để duyệt cổng B | Sau duyệt: bỏ khỏi `HIDDEN_HATS`, thêm `"hat": "hat_captain"` vào `SET_HEADS`, `avatar_layers` và `ui_smoke` đạt, mũ không tụt ở trận, sửa dòng atlas trong [body size chuẩn](../design/body-size-chuan.md) | Không |
| MB-2 | Mũ Bưu tá | Concept B và tọa độ đã duyệt; code ở nhánh nháp `draft/sd-11-mu-buu-ta` (`eb6e6c5`); mũ còn tụt trong trận (`_atlas_hat`) | Sau MB-1: chuyển nhánh nháp, chụp `tools/captures/sd11_courier_hat.gd`, duyệt ảnh; hỏi người dùng rồi đưa commit sang nhánh làm việc | Mũ đúng vị trí ở Túi, Sảnh và trận cả hai cỡ; bỏ khỏi `HIDDEN_HATS`; `avatar_layers`, `ui_smoke` đạt; xóa nhánh nháp khi đã đưa sang | MB-1 (cùng quy trình chụp) |
| MB-3 | Mũ Trinh sát và La bàn | Còn ẩn; chưa có lớp đầu B, chưa có brief | Viết brief mũ theo mẫu của loại món, qua cổng A (concept chính diện và góc ngang) | Hai cổng đã duyệt; vị trí theo [tọa độ model B](../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b); bỏ khỏi `HIDDEN_HATS`; test đạt | Không (làm song song) |
| MB-4 | Tóc Buộc và Tóc Bạc xéo | Còn ẩn; Rối nâu đã xong làm mẫu | Brief tóc theo [hợp đồng tọa độ](../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b), cổng A | Hai cổng đã duyệt; cắt đúng dưới mũ; đuôi tóc nằm sau thân; hiện lại trong Túi và Cửa hàng; test đạt | Không (làm song song) |
| MB-5 | Bảy bộ outfit còn dùng atlas cũ, phần nam | Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng (nam) | Chốt thứ tự; mỗi bộ vẽ lại ba tư thế `body_ground`, `body_hold`, `body_front` theo MB-10 | Mỗi bộ qua hai cổng, bỏ đường fallback atlas cũ của bộ đó, `avatar_layers` đạt | MB-10 |
| MB-6 | Model nữ B | Chưa có. Nhân vật nữ đang rơi về atlas cũ (`profile_avatar_art.gd:140`). Hướng đề xuất: [phương án A](#mb-6--phương-án-a-dùng-chung-thân-b-khác-đầu-và-đồ-rời) | Viết brief đầu nữ B (mặt, tóc mặc định) trên ma-nơ-canh đầu B hiện có; cổng A | Đầu nữ B đủ hai hướng và các biểu cảm, cùng khung và gốc với đầu nam; dùng chung thân B; `StyleB.applies()` nhận `frame == "female"`; một nhân vật nữ mặc bộ Phi công B được ở Túi, Sảnh, trận hai cỡ | Không |
| MB-7 | Bộ outfit nữ trên model B | Phi công, Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng (nữ) | Theo phương án A: rà từng bộ nữ, phần nào dùng chung với bộ nam (áo, quần, giày) thì gộp, chỉ vẽ phần khác giới (váy, cổ áo, phụ kiện tóc) | Mỗi bộ qua hai cổng, bỏ fallback atlas cũ, test đạt; ghi rõ món nào `unisex`, món nào riêng | MB-6, MB-10 |
| MB-8 | ~~Sửa thân cũ lệch tay và thần công~~ | **Hủy 2026-12-10:** bỏ thân cũ, không sửa | Không | Lỗi tự hết khi MB-5 và MB-7 thay thân cũ | MB-5, MB-7 |
| MB-9 | Dọn model cũ | Chưa làm | Theo mục "Dọn model cũ" bên dưới, PR riêng | Chỉ làm khi MB-1 đến MB-7 và MB-10 xong; xóa `art/equipment/profile/atlas-*.png`, `outfits_male.png`, `outfits_female.png` nếu không còn dùng, và mã atlas trong `ProfileArt`; `avatar_layers`, `ui_smoke` đạt | MB-1 đến MB-7, MB-10 |
| MB-10 | Rework trang phục cũ cho khớp model B | Áo lẻ (Giáp vai, Chần xanh, Dã ngoại, Chỉ huy) và bộ cũ được vẽ cho tỷ lệ ngang cũ, thân B dùng bản co lại | Rà từng món theo danh sách: cổ nằm trong cổ áo, vai, tay áo che cổ tay, hai chân, ba tư thế; lập danh sách món cần vẽ lại và món chỉ cần chỉnh tọa độ; gửi brief | Mỗi món cũ có kết luận "giữ", "chỉnh" hoặc "vẽ lại"; món "vẽ lại" qua hai cổng; ảnh trước/sau ở `captures/`; áo thay trọn thân khớp body size chuẩn | Không |
| MB-11 | Cơ chế phân biệt trang phục theo giới tính | Hồ sơ có `frame`; món chưa có trường giới tính, chỉ có ID `outfit_male_*` | Thiết kế trường `gender` (`male`, `female`, `unisex`) trong `catalog.json`, kèm quy tắc: món khớp giới tính mới mặc được; mũ, kính, tóc dùng chung mặc định `unisex` nhưng có thể có bản riêng theo thân | Quyết định rõ cho đổi giới tính (MB-12): đồ không hợp được tháo hay cất; Túi và Cửa hàng lọc theo giới tính, Cửa hàng không bán món sai giới cho hồ sơ hiện tại (hoặc cho thử); `Profile` từ chối mặc sai giới; hồ sơ cũ migrate đúng; test hồ sơ và Túi | MB-6 |
| MB-12 | Đổi giới tính | Chưa có | Thiết kế luồng (ở đâu, giá, giữ đồ không hợp), luật hồ sơ | Đổi `frame`, giữ đồ hợp, tháo hoặc cất đồ sai giới theo MB-11; có biên nhận sổ cái nếu thu phí; test hồ sơ; giao diện qua hai cổng | MB-6, MB-11 |
| MB-13 | Tay cầm vũ khí theo góc | Tay cầm đang **kéo giãn** giữa vai, khuỷu và bàn tay: model B ở `style_b_art.gd` (`stretch` trong hàm vẽ cánh tay, khoảng dòng 431), rig chung ở `avatar_rig.gd` `_reach_arm` (giãn 0,85–1,45). Ở góc ngắm cao (78°) tay duỗi dài bất thường | Concept tờ tay cầm vẽ sẵn ở 4 góc 0°, 30°, 60°, 90° trên khung `body_hold` của thân B, cùng gốc `HOLD_ORIGIN` và vai `HOLD_SHOULDER`; Pháo làm mẫu. Qua hai cổng | Mỗi góc là một ảnh cùng khung thân cầm; rig chọn ảnh gần góc ngắm nhất, chỉ xoay nhẹ trong ±15° để khớp góc thật, **không kéo giãn**; tay không dài hơn cánh tay thật ở mọi góc 0–90°; chuôi vũ khí nằm trong bàn tay ở cả bốn góc; đổi góc không giật hình khi ngắm liên tục; `avatar_layers` có ca 0°, 45°, 78°, 90°; chụp trước/sau ở 960×540 và 640×360 | Không; nên xong trước MB-5 vì quy định số tư thế mỗi áo phải vẽ |

Thứ tự làm đề xuất: MB-1 và MB-2 (mũ đã có sẵn, chỉ cần duyệt), MB-10 (rà chọn việc) và MB-13 (chốt số tư thế thân cầm) làm ngay; MB-6 và MB-11 song song vì quyết định hình dáng và dữ liệu; sau đó MB-5, MB-7; MB-3, MB-4 chen khi có lượt Codex; MB-12; MB-9 cuối cùng.

### MB-6 · Phương án A: dùng chung thân B, khác đầu và đồ rời

**Người dùng chốt 2026-12-10.**

**Căn cứ.** DDTank 4.1 dùng chung bộ khung và tỷ lệ chibi cho nam và nữ. Khác biệt nằm ở đầu và tóc (nữ tóc dài tới vai, hai bím, mắt xanh lục); thân nữ chỉ nhỏ hơn một chút, không có váy hay dáng eo riêng; giày và tất đổi bằng đồ. Ảnh: [`tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png`](../../tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png), [`05-ddtank41-nhan-vat-nu-sprite.png`](../../tham-chieu/sd-11/05-ddtank41-nhan-vat-nu-sprite.png), ghép phóng to [`06-ddtank41-nam-nu-phong-to.png`](../../tham-chieu/sd-11/06-ddtank41-nam-nu-phong-to.png). Nguồn `DDTank41` `7fcb552`, `Source Flash/FlashSV1/ui/vietnam/img/trainer/character/{male,female}.png` (sprite 33 khung: nằm bò, đứng, ngắm, gục).

**Nội dung.**

1. **Một thân B chung** cho cả hai giới: ba tư thế `body_ground`, `body_hold`, `body_front`, cùng neo cổ, vai, tay, điểm đeo vũ khí. Không làm ma-nơ-canh thân nữ riêng.
2. **Đầu nữ B** trên cùng khung đầu B (`fit/head_side.png`, `fit/head_front.png`), cùng gốc, tỷ lệ và điểm cổ dưới hàm. Khác ở mặt (mắt, lông mi, má) và tóc mặc định. Tóc bob đã có (`hair_bob_*`) là điểm khởi đầu.
3. **Khác biệt trang phục do đồ rời quyết định**: váy, cổ áo, nơ, phụ kiện tóc là món riêng giới; áo, quần, giày, mũ, kính mặc định `unisex` nếu ôm được cả hai đầu.
4. **`frame` chỉ đổi đầu và mặt**, không đổi rig. `StyleB.applies()` bỏ điều kiện `frame == "male"`.

**Lợi.** Một rig, một bộ neo, một bộ hoạt ảnh; khối lượng vẽ MB-7 giảm vì phần lớn áo dùng chung; MB-11 chỉ cần lọc món theo `gender`, không cần hai bảng neo; MB-9 xóa được cả `outfits_female.png`.

**Đánh đổi.** Không có dáng eo, vai hẹp hay váy dính thân như atlas nữ cũ; nét nữ phải đọc được qua đầu, tóc và đồ ở cỡ chơi nhỏ. Nếu thử ở cổng A mà nhân vật nữ khó nhận ra ở 640×360, thêm biến thể thân nhỏ hơn (thu ×0,95 theo chân, cùng neo) trước khi tính tới thân riêng.

**Phương án B (không đề xuất):** thân nữ B riêng có bảng số đo, ma-nơ-canh, `fit.json` và neo riêng trong `art/equipment/body/<dáng>/` theo [mở rộng nhiều dáng người](../design/body-size-chuan.md#mở-rộng-nhiều-dáng-người). Gấp đôi việc vẽ áo và kiểm thử.

**Kiểm ở cổng A.** Tờ so sánh nam B và nữ B cạnh nhau ở chính diện, góc ngang, nằm và cầm, cùng bộ Phi công; thu về 960×540 và 640×360 để xem nhận ra giới ở cỡ chơi.

#### Cơ chế avatar của DDTank 4.1 (đọc mã 2026-12-10)

Nguồn: `DDTank41` `7fcb552`, thư mục `Source Flash/src/ddt/view/character/` và `ddt/manager/PathManager.as`.

| Điểm | DDTank 4.1 | Skyline hiện tại |
| --- | --- | --- |
| Đơn vị ghép | Mỗi món là một **tờ sprite trọn bộ khung** đã vẽ sẵn, cùng lưới 114×95 px mỗi khung (`GameCharacter`: `setCharacterSize(114,95)`; `BaseCharacter.createFrames` cắt lưới). Ghép bằng chồng thẳng `copyPixels` cùng gốc, **không có điểm neo hay xương**. | Rig xương và neo (`skeleton` trong `catalog.json`, `avatar_rig.gd` `pose()`), model B dùng khung đầu, khung thân và gốc chung (`style_b_art.gd`). |
| Chuyển động | Bảng số khung theo hành động (`GameCharacter.STAND_FRAME_1`…, `PlayerAction`). Mỗi món phải vẽ đủ mọi khung: nằm bò, đứng, ngắm, khóc, gục. | Tư thế tính bằng xoay và dời xương; sprite chỉ cần ba tư thế thân và hai hướng đầu. |
| Thứ tự lớp trong trận | `GameCharacterLoader.drawNormal` gộp sẵn ba tấm: vũ khí đeo lưng (`_faceDown`), mặt và mắt (`_face`), rồi tóc → áo → hiệu ứng → mũ → kính (`_faceup`). Mỗi khung chồng ba tấm đó. | Thứ tự lớp theo rãnh, mũ có vùng che tóc. |
| Avatar ngoài trận | Ảnh **riêng** `show.png` lớn 250×342 cho từng món (`ShowCharacter.BIG_WIDTH/HEIGHT`, `ShowCharacterLoader`), không lấy từ sprite trận. Thứ tự chồng ở `drawCharacter`. | Avatar dùng cùng sprite và phép đặt với trận, thu phóng cả hình. |
| Ba bộ ảnh mỗi món | `icon_N.png`, `show.png`, `game.png` (thêm `game<trạng thái>.png` cho thân) theo `PathManager.solveGoodsPath`. | Một sprite cho mọi màn, icon cắt riêng. |
| Giới tính | Mỗi món có `NeedSex` (0 chung, 1 nam, 2 nữ) và thư mục ảnh `m/` hoặc `f/` (`solveGoodsPath`, tham số `param3`). Áo chứa cả thân nên **nam và nữ là hai tờ thân riêng** cùng lưới và tỷ lệ. Trạng thái đặc biệt cũng lệch theo giới (`MALE_STATES`, `FEMALE_STATES`). Cửa hàng đổi model xem trước theo `NeedSex` (`ShopLeftView`) và có nút lọc giới (`genderGroup`). | `frame` trong hồ sơ; món chưa có trường giới tính. |
| Tóc dưới mũ | Mũ khai `Property1`; `PlayerInfo.getHairType` dựa vào đó chọn tóc bản `A` hoặc `B` (đường dẫn `.../hair/<pic>/<lớp>/A|B/`). Mỗi tóc vẽ hai bản. | Tóc dưới mũ là ảnh khoét theo vùng che của từng mũ. |
| Đổi màu | `Property8` liệt kê lớp màu; `BaseLayer.initColors` tô `ColorTransform` rồi phủ `HARDLIGHT`. | Chưa có nhuộm màu. |
| Set | `getShowSuits()`: chỉ vẽ Set, vũ khí và cánh, bỏ mọi món khác; Set có bản thường và bản thấp máu. | `SET_HEADS`: Set che cả đầu. |

Ảnh `tham-chieu/sd-11/04` và `05` chính là tờ trận đã ghép: 13 × 3 khung 114×95 = 1482×285.

**Hệ quả cho phương án A.** DDTank không dùng chung thân: áo nữ là tờ thân nữ riêng, nhưng cùng lưới, cùng tỷ lệ và cùng bảng khung, nên không cần rig riêng. Phương án A của Skyline đi xa hơn một bước (một thân chung, khác đầu và đồ rời) để giảm số ảnh vẽ, vì Skyline có rig xương và không phải vẽ trọn bộ khung cho từng món. Phần lấy theo DDTank: trường `NeedSex` (0/1/2) cho MB-11, Cửa hàng đổi model xem trước theo giới của món, và lọc giới. Nếu sau này cần áo nữ có dáng riêng, cho phép áo khai báo thân `female` thay thế trên cùng khung và neo, như DDTank chọn thư mục `f/`.


### So sánh cơ chế DDTank 4.1 và Skyline, hướng đi (2026-12-10)

Người dùng nêu vấn đề: avatar Skyline hay lệch, còn DDTank vẽ sẵn trên khung lưới nên không lệch và tự khớp model. Phân tích dưới tách cơ chế DDTank thành hai phần.

**Phần nên lấy: mọi món vẽ trên cùng khung và gốc, ghép bằng chồng thẳng.** Không có neo riêng từng món nên không có gì để lệch; người vẽ thấy đúng thứ người chơi thấy; ghép rẻ khi chạy.

**Phần không lấy: vẽ sẵn từng khung chuyển động cho mỗi món.**

| Nhược điểm | Chi tiết |
| --- | --- |
| Khối lượng vẽ | DDTank mỗi món khoảng 33 khung trận, thêm ảnh `show` 250×342 và icon, nhân hai giới, tóc thêm hai bản A/B. Skyline mỗi món 3 tư thế thân và 2 hướng đầu |
| Ảnh AI khó đồng nhất | Skyline vẽ bằng Codex/ImageGen; giữ một món giống nhau qua 33 khung là việc AI làm kém nhất. DDTank có họa sĩ vẽ tay |
| Thêm động tác | Mỗi động tác mới phải vẽ lại mọi món đã có |
| Không chuyển động liên tục | Góc ngắm, giật súng, nhịp bò theo quãng đều phải là khung vẽ sẵn; luật trận Skyline cần góc ngắm liên tục |
| Độ phân giải cố định | 114×95 px, nên DDTank phải có bộ ảnh `show` riêng cho avatar lớn |

**Nguồn lệch của Skyline nằm ngoài phần model B.** Model B đã theo nguyên tắc khung chung (xem [body size chuẩn](../design/body-size-chuan.md)).

| Lỗi đã gặp | Nguyên nhân | Hướng xử lý |
| --- | --- | --- |
| Mũ Bưu tá, Thuyền trưởng tụt; Tóc Buộc to hơn 17% | Món atlas cũ đặt theo neo và tỷ lệ riêng (`_atlas_hat`, bảng atlas trong `profile_avatar_art.gd`) | Vẽ lại trên khung B (MB-1 đến MB-4), xóa atlas (MB-9) |
| Tay duỗi dài khi ngắm 78°, thần công cao quá đầu | Thân atlas cũ co về tỷ lệ B, cộng rig kéo giãn tay | Bỏ thân cũ (MB-5, MB-7), tay cầm theo góc (MB-13) |
| Ảnh AI lệch khung, phải căn lại | Không vẽ đè trực tiếp lên ma-nơ-canh | Brief bắt buộc vẽ trên ma-nơ-canh, `align_to_mannequin.py`, `fit_check` |

**Hướng đi đã chốt: lai, gần DDTank hơn hiện nay.**

1. **Mỗi tư thế là một khung cố định**: đầu hai khung (ngang, thẳng), thân ba khung (nằm, cầm, chính diện). Mọi món vẽ đè lên ma-nơ-canh của khung đó, không có điểm neo riêng. Xóa atlas ở MB-9 hoàn tất việc này.
2. **Rig chỉ di chuyển cả khung** (gật đầu, thở, nảy mũ), không kéo giãn phần trong khung.
3. **Tay cầm vẽ sẵn theo vài góc** (MB-13): chỗ duy nhất học "vẽ sẵn khung" của DDTank, vì kéo giãn tay là nguồn lệch còn lại trong model B.
4. **Một sprite cho mọi màn**: ảnh model B đủ độ phân giải, không cần bộ `show` riêng.

Hệ quả cho MB-5 và MB-7: mỗi áo vẽ thêm tay cầm ở bốn góc (tổng khoảng 6 ảnh thân thay vì 3), nên MB-13 phải chốt trước khi giao brief các bộ.

## Dọn model cũ

1. Khi một món có bản B đã duyệt, bỏ đường fallback atlas cũ của món đó.
2. Chỉ khi cả 10 bộ + 4 mũ + 4 tóc đã có bản B, mới xóa `art/equipment/profile/atlas-*.png` và mã vẽ atlas trong `ProfileArt` (giữ lại hàm phép chiếu `battle_space`, `BATTLE_SCALE`, bảng GLASSES vì style B đang dùng lại).
3. Xóa theo PR riêng, sau khi `avatar_layers` + `ui_smoke` đạt, để dễ hồi phục.

## Thứ tự đề xuất tiếp theo

1. Hoàn thiện concept Rối nâu trên mannequin B.
2. Chuẩn bị brief các mẫu còn lại theo nhóm mũ, thân áo, tóc và bộ nữ.
3. Mỗi lượt duyệt xong mở rộng `HAIR_IDS`/`HAT_IDS`/`SETS`, chụp render, chạy test, commit.
4. Chỉ xóa atlas ngang cũ bằng PR riêng khi tất cả bộ đã chuyển.
