# SD-11 · Chuyển toàn bộ trang phục sang model B và dọn model cũ

Lập 2026-12-04, sau khi chốt model B (đầu ×1,35, thân ×0,75) làm hướng đi. Mục tiêu: mọi tổ hợp áo/outfit, mũ, kính, tóc đều vẽ trên model B; model ngang cũ (`art/equipment/profile/atlas-*.png`) chỉ còn là fallback tạm thời và bị bỏ khi đủ món chuyển xong.

## Trạng thái hiện tại (rà code 2026-12-10)

Một nhân vật chỉ được vẽ bằng model B khi **mọi** món đang mặc đều có trong bảng của `ProfileArt.look()` và `StyleB.applies()`. Chỉ cần một món ngoài bảng (tóc ẩn, áo lẻ chưa có thân, hồ sơ nữ) là **cả nhân vật** rơi về đường atlas cũ (`look()` trả `{}`).

| Phần | Đã lên khung B thật | Còn đường cũ hoặc tạm |
| --- | --- | --- |
| Thân | Phi công (0, `body_*.png`), Nhẫn Giả Gió (3, `StyleB.BODY_SHEETS`) | Thuyền trưởng (1), Trinh sát (2) là **thân atlas cũ co về tỷ lệ B** (`StyleB.draw_body` nhánh atlas); hai Set này đang ẩn (`Catalog.HIDDEN_SETS`). Áo lẻ ngoài `ProfileArt.KITS` (Phi công, Chỉ huy, Đa dụng) và mọi bộ nữ chạy atlas cũ |
| Đầu, mặt | Đầu nam B hai hướng, bốn biểu cảm | Chưa có đầu nữ B (MB-6) |
| Tóc | Ngắn, Bob, Vuốt, Rối nâu, Nhẫn Giả (`HAIR_LAYERS`) | Buộc, Bạc xéo chưa có lớp B, đang ẩn (MB-4) |
| Mũ | Phi công, Bưu tá, Thuyền trưởng (ẩn chờ duyệt), Mào Tù Trưởng, NY | Trinh sát, La bàn ẩn (MB-3) |
| Kính | Ba kính dùng được trên đầu B | Vẫn lấy **vùng cắt và neo từ atlas cũ** (`ProfileArt.GLASSES`, `FRONT_GLASSES`) rồi đặt theo mắt và tai đầu B, chưa vẽ trên khung đầu B |
| Tay cầm | Ảnh tay của tờ `body_hold` | Kéo giãn theo khoảng vai → chuôi vũ khí (MB-13) |
| Giới tính | Hồ sơ có `frame` | `look()` trả `{}` khi `frame != "male"`; món chưa có trường giới (MB-11) |

Bảng việc và thứ tự ở mục kế tiếp. Các danh sách "việc làm bằng code" và "việc cần vẽ" lập ngày 2026-12-04 đã được thay bằng bảng MB-1…MB-17.

## Bảng kế hoạch còn mở (cập nhật 2026-12-10)

Mỗi hạng mục dùng mã `MB-n`; hình mới đi qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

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
| MB-1 | Mũ Thuyền trưởng | **Xong 2026-12-10**: người dùng duyệt cổng B (ảnh `captures/2026-12-10/sd11-mu-thuyen-truong/`, kịch bản `tools/captures/sd11_captain_hat.gd` sửa sang mặc đủ kit Chỉ huy hoặc Phi công vì Set che đầu). Bỏ khỏi `HIDDEN_HATS`, thêm vào `SET_HEADS` của Set Thuyền trưởng (Set vẫn ẩn) | Không | Đạt: `avatar_layers`, `ui_smoke`, `loot_box`, `fortune_chest` đạt | Không |
| MB-2 | Mũ Bưu tá | **Xong 2026-12-10**: người dùng duyệt, bản `eb6e6c5` đã đưa vào nhánh làm việc (`37a3d74`, lớp `hat_courier_*` trong `style_b_art.gd`, bỏ `_atlas_hat`); nhánh nháp đã xóa | Không | Đạt: đúng vị trí ở Túi, Sảnh, trận; `avatar_layers`, `ui_smoke` đạt | Không |
| MB-3 | Mũ Trinh sát và La bàn | Còn ẩn; chưa có lớp đầu B, chưa có brief | Viết brief mũ theo mẫu của loại món, qua cổng A (concept chính diện và góc ngang) | Hai cổng đã duyệt; vị trí theo [tọa độ model B](../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b); bỏ khỏi `HIDDEN_HATS`; test đạt | Không (làm song song) |
| MB-4 | Tóc Buộc và Tóc Bạc xéo | Còn ẩn; Rối nâu đã xong làm mẫu | Brief tóc theo [hợp đồng tọa độ](../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b), cổng A | Hai cổng đã duyệt; cắt đúng dưới mũ; đuôi tóc nằm sau thân; hiện lại trong Túi và Cửa hàng; test đạt | Không (làm song song) |
| MB-5 | Bảy bộ outfit còn dùng atlas cũ, phần nam | Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng (nam) | Chốt thứ tự; mỗi bộ vẽ lại ba tư thế `body_ground`, `body_hold`, `body_front` theo MB-10 | Mỗi bộ qua hai cổng, bỏ đường fallback atlas cũ của bộ đó, `avatar_layers` đạt | MB-10 |
| MB-6 | Model nữ B | Chưa có. Nhân vật nữ đang rơi về atlas cũ (`profile_avatar_art.gd:140`). Hướng đề xuất: [phương án A](#mb-6--phương-án-a-dùng-chung-thân-b-khác-đầu-và-đồ-rời) | Viết brief đầu nữ B (mặt, tóc mặc định) trên ma-nơ-canh đầu B hiện có; cổng A | Đầu nữ B đủ hai hướng và các biểu cảm, cùng khung và gốc với đầu nam; dùng chung thân B; `StyleB.applies()` nhận `frame == "female"`; một nhân vật nữ mặc bộ Phi công B được ở Túi, Sảnh, trận hai cỡ | Không |
| MB-7 | Bộ outfit nữ trên model B | Phi công, Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng (nữ) | Theo phương án A: rà từng bộ nữ, phần nào dùng chung với bộ nam (áo, quần, giày) thì gộp, chỉ vẽ phần khác giới (váy, cổ áo, phụ kiện tóc) | Mỗi bộ qua hai cổng, bỏ fallback atlas cũ, test đạt; ghi rõ món nào `unisex`, món nào riêng | MB-6, MB-10 |
| MB-8 | ~~Sửa thân cũ lệch tay và thần công~~ | **Hủy 2026-12-10:** bỏ thân cũ, không sửa | Không | Lỗi tự hết khi MB-5 và MB-7 thay thân cũ | MB-5, MB-7 |
| MB-9 | Dọn model cũ | Chưa làm | Theo mục "Dọn model cũ" bên dưới, PR riêng | Chỉ làm khi MB-1 đến MB-7, MB-10 và MB-14 xong; xóa `art/equipment/profile/atlas-*.png`, `outfits_male.png`, `outfits_female.png` nếu không còn dùng, và mã atlas trong `ProfileArt`; `avatar_layers`, `ui_smoke` đạt | MB-1 đến MB-7, MB-10, MB-14 |
| MB-10 | Rework trang phục cũ cho khớp model B | Áo lẻ (Giáp vai, Chần xanh, Dã ngoại, Chỉ huy) và bộ cũ được vẽ cho tỷ lệ ngang cũ, thân B dùng bản co lại | Rà từng món theo danh sách: cổ nằm trong cổ áo, vai, tay áo che cổ tay, hai chân, ba tư thế; lập danh sách món cần vẽ lại và món chỉ cần chỉnh tọa độ; gửi brief | Mỗi món cũ có kết luận "giữ", "chỉnh" hoặc "vẽ lại"; món "vẽ lại" qua hai cổng; ảnh trước/sau ở `captures/`; áo thay trọn thân khớp body size chuẩn | Không |
| MB-11 | Cơ chế phân biệt trang phục theo giới tính | Hồ sơ có `frame`; món chưa có trường giới tính, chỉ có ID `outfit_male_*` | Thiết kế trường `gender` (`male`, `female`, `unisex`) trong `catalog.json`, kèm quy tắc: món khớp giới tính mới mặc được; mũ, kính, tóc dùng chung mặc định `unisex` nhưng có thể có bản riêng theo thân | Quyết định rõ cho đổi giới tính (MB-12): đồ không hợp được tháo hay cất; Túi và Cửa hàng lọc theo giới tính, Cửa hàng không bán món sai giới cho hồ sơ hiện tại (hoặc cho thử); `Profile` từ chối mặc sai giới; hồ sơ cũ migrate đúng; test hồ sơ và Túi | MB-6 |
| MB-12 | Đổi giới tính | Chưa có | Thiết kế luồng (ở đâu, giá, giữ đồ không hợp), luật hồ sơ | Đổi `frame`, giữ đồ hợp, tháo hoặc cất đồ sai giới theo MB-11; có biên nhận sổ cái nếu thu phí; test hồ sơ; giao diện qua hai cổng | MB-6, MB-11 |
| MB-13 | Tay cầm vũ khí theo góc | Tay cầm đang **kéo giãn** giữa vai, khuỷu và bàn tay: model B ở `style_b_art.gd` (`stretch` trong hàm vẽ cánh tay, khoảng dòng 431), rig chung ở `avatar_rig.gd` `_reach_arm` (giãn 0,85–1,45). Ở góc ngắm cao (78°) tay duỗi dài bất thường. **Nguyên nhân gốc (đo 2026-12-10):** luật phóng đạn từ điểm cố định `MatchRules.MUZZLE_OFFSET = (31, −17)` và vũ khí xoay quanh đầu nòng, nên vai → chuôi Pháo tăng từ 13 lên 31 đơn vị theo góc (tay thật khoảng 21). **Đã chốt R1 (2026-12-10):** vũ khí xoay quanh bàn tay, điểm phóng đi theo đầu nòng; sửa `MatchRules.muzzle()`, kiểm lại quỹ đạo mẫu SD-12, tia đỏ admin, `match_rules_items` và cập nhật luật trận. (R2 giữ điểm phóng cố định bị loại vì đạn bay ra lệch đầu nòng tới 10 đơn vị.) Brief: `captures/2026-12-10/tay-cam-goc/BRIEF.md` | Concept tờ tay cầm vẽ sẵn ở 4 góc 0°, 30°, 60°, 90° trên khung `body_hold` của thân B, cùng gốc `HOLD_ORIGIN` và vai `HOLD_SHOULDER`; Pháo làm mẫu. Qua hai cổng | Mỗi góc là một ảnh cùng khung thân cầm; rig chọn ảnh gần góc ngắm nhất, chỉ xoay nhẹ trong ±15° để khớp góc thật, **không kéo giãn**; tay không dài hơn cánh tay thật ở mọi góc 0–90°; chuôi vũ khí nằm trong bàn tay ở cả bốn góc; điểm phóng đạn trùng đầu nòng nhìn thấy ở mọi góc (R1), test luật cập nhật theo điểm phóng mới; đổi góc không giật hình khi ngắm liên tục; `avatar_layers` có ca 0°, 45°, 78°, 90°; chụp trước/sau ở 960×540 và 640×360 | Không; nên xong trước MB-5 vì quy định số tư thế mỗi áo phải vẽ |
| MB-14 | Kính vẽ trên khung đầu B | Ba kính (Tròn, Lam, Tím) lấy vùng cắt và neo của atlas cũ (`ProfileArt.GLASSES`, `FRONT_GLASSES`), khớp theo mắt và tai đầu B trong `_draw_side_glasses`, `_draw_front_glasses` (L6) | Brief kính theo mẫu của loại món: vẽ đè lên ma-nơ-canh đầu B hai hướng (`fit/head_side.png`, `fit/head_front.png`), qua hai cổng | Ba kính là lớp ảnh trên khung đầu B, cùng gốc cắt chung, không có neo riêng; khớp mắt ở bốn biểu cảm và dưới mọi mũ đang mở; nằm đúng ở đầu nữ B; xóa `GLASSES`, `FRONT_GLASSES` và hai hàm khớp mắt–tai; `avatar_layers`, `ui_smoke` đạt; ảnh 960×540 và 640×360 | Không; phải xong trước MB-9 |
| MB-15 | Lớp đầu thành dữ liệu: thêm món không sửa code vẽ | **Đã làm 2026-12-10:** bảng `art/equipment/body/chuan/layers.json` đọc qua `equipment/head_layers.gd`; `StyleB.draw_head`, `draw_front` vẽ tóc, mũ bằng một đường chung đọc bảng; `applies()`, tóc cắt dưới mũ, ẩn tai đọc từ bảng; `ProfileArt.HAIR_IDS`, `HAT_IDS` lấy từ bảng (giữ số, chưa đổi sang appearance id vì atlas cũ còn tra theo số); lệnh `tools/align_to_mannequin.py crop` ghi gốc, cỡ. Ảnh trước/sau trùng pixel (30 tổ hợp mũ × tóc, hai hướng, 960×540 và 640×360); `avatar_layers` có kiểm bảng và mũ giả; `body_fit`, `ui_smoke`, `loot_box`, `fortune_chest` đạt. Các mục hiện có là số chuyển từ hằng cũ (cắt lại NY qua `crop` ra đúng gốc, cỡ, pixel). Trước đó: gốc cắt từng món là hằng gõ tay trong `style_b_art.gd`: `CAPTAIN_*_ORIGIN`, `COURIER_*`, `NY_*`, `CHIEFTAIN_*`, `HAIR_LAYERS[HAIR_NINJA]` `side_origin`/`front_origin` (L7). Mỗi mũ còn có `preload`, nhánh `elif` riêng trong `draw_head` và `draw_front`, và phải thêm tay vào `applies()`, `_hair_under_hat()` (L10) | Theo [kế hoạch chi tiết](#mb-15-và-mb-17--nhận-concept-imagegen-không-lệch): công cụ cắt (cạnh `align_to_mannequin.py`) ghi gốc và cỡ vào bảng lớp; `StyleB` vẽ mọi tóc, mũ bằng một vòng lặp đọc bảng; bỏ hằng gốc và nhánh riêng | Mọi lớp tóc, mũ có gốc lấy từ bảng do công cụ sinh, không còn hằng gốc hay nhánh riêng từng món trong code; `applies()` và việc chọn tóc cắt dưới mũ đọc từ bảng; thêm một mũ chỉ cần ảnh, một dòng bảng và mục `catalog.json` (test dùng mũ giả để chứng minh, không sửa `.gd`); test kiểm mỗi dòng: tệp tồn tại, gốc cộng cỡ nằm trong khung đầu chung, cỡ khớp ảnh thật, không trùng id; ảnh trước/sau trùng pixel ở mọi mũ, tóc đang mở, hai hướng, 960×540 và 640×360; `avatar_layers` đạt | Không; nên làm trước khi tích hợp món mới của MB-3, MB-4, MB-14 |
| MB-16 | Rig không làm méo khung | `AvatarRig.pose()` co dẹt khi nằm (thân `(0.64, 1.07)`, đầu `(0.86, 0.83)`), ép dẹt khi trúng (`PRONE_FLATTEN`); `battle_avatar.gd` thở bằng giãn dọc (`PROFILE_BREATH_LIFT`). Chưa xác minh nhánh B dùng phép co khi nằm hay không (L8) | Đo trên nhánh B: liệt kê mọi phép biến đổi không đều tác động lên khung B ở từng trạng thái; đề xuất mức giữ, chờ người dùng duyệt | Khung B chỉ chịu dời, xoay và co đều; co không đều chỉ còn cho thở và trúng đạn, không quá 5% mỗi trục; khung nằm không bị co thêm vì đã vẽ sẵn; test trong `avatar_layers` kiểm tỷ lệ trục ở nằm, cầm, trúng; ảnh trước/sau ở hai cỡ | Không |
| MB-17 | Ma-nơ-canh và bộ kiểm cho thân nằm, thân cầm | **Đã làm 2026-12-10** (chưa thay ảnh nào trong game): ma-nơ-canh `fit/body_ground_{0,1,2}.png`, `fit/body_hold.png` kèm ảnh hướng dẫn `-guide.png` và vùng đầu `zones/<khung>-đầu.png`; bốn loại kiểm trong `fit.json`; `tools/pack_body_sheet.py` (`build`, `split`, `extract`, `pack`); `tools/body_fit_layout.gd` xuất bố cục từ `StyleB`; test `tests/body_fit.gd`. Trước đó Nhẫn Giả Gió phải căn tay: đầu thu 0,84–0,89, chân nén còn 0,65 (L9) | Dùng cho brief MB-5, MB-7 và khung tay theo góc của MB-13 | Đạt: tách tờ Phi công rồi ghép lại trùng pixel (cả hai tờ); `--self-test` của `pack_body_sheet.py` và `fit_check.py` đạt; `body_fit` đạt; Phi công và Nhẫn Giả đạt `fit_check` cả bốn khung; khung nằm gốc của Nhẫn Giả đặt theo cổ và đế bị `fit_check` chặn (677 px rộng so với khung 660, 2295 px ngoài khung) thay vì nén âm thầm; ảnh giả lập imagegen (phóng 1,37 lần, dời) căn lại đúng tỉ lệ 0,730 với sai số 2,31 | Không |

Thứ tự làm đề xuất: MB-1, MB-2, MB-15 và MB-17 đã xong; MB-10 (rà chọn việc), MB-13 (chốt số tư thế thân cầm) và MB-16 (đo phép co của rig) làm ngay; MB-6 và MB-11 song song vì quyết định hình dáng và dữ liệu; sau đó MB-5, MB-7 (cần MB-13 xong); MB-3, MB-4, MB-14 chen khi có lượt Codex; MB-12; MB-9 cuối cùng.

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

### Lệch giữa code avatar và hướng đã chốt

Rà `equipment/style_b_art.gd`, `avatar_rig.gd`, `battle_avatar.gd`, `profile_avatar_art.gd` ngày 2026-12-10, đối chiếu bốn điểm của hướng lai. Mỗi dòng ứng với một task trong bảng; L6 đến L8 được người dùng chốt thêm ngày 2026-12-10 thành MB-14 đến MB-16; L9, L10 thêm cùng ngày khi rà khả năng nhận concept tạo bằng imagegen (MB-17, MB-15).

| # | Nguyên tắc bị lệch | Code hiện tại | Cần sửa | Task |
| --- | --- | --- | --- | --- |
| L1 | Rig không kéo giãn phần trong khung | Tay cầm kéo giãn ba nơi: `StyleB._limb` (biến `stretch`, gọi từ `StyleB.draw_arm`), `AvatarRig._reach_arm` (0,85–1,45), `ProfileArt.draw_arm` cho thân atlas | Thay bằng ảnh tay vẽ sẵn 0°, 30°, 60°, 90°: chọn ảnh gần góc nhất, xoay quanh vai tối đa ±15°, tỷ lệ luôn 1. Xóa ba hàm kéo giãn khi xong | MB-13 |
| L2 | Tay quyết định chỗ cầm, không phải ngược lại | `battle_avatar.gd` đặt vũ khí theo đầu nòng (`options.muzzle`, mặc định `(31, -17)`) và hướng ngắm, rồi kéo tay tới chuôi | Đổi chiều: ảnh tay cho vị trí bàn tay, vũ khí xoay quanh tay. Điểm phóng của luật đổi theo đầu nòng (đã chốt R1, xem dòng MB-13) | MB-13 |
| L3 | Mỗi tư thế là một khung cố định, mọi thân vẽ trên ma-nơ-canh | Thân 1 (Thuyền trưởng), 2 (Trinh sát) và áo lẻ là ảnh atlas cũ co về tỷ lệ B (`StyleB.draw_body` nhánh atlas, `ProfileArt.OUTFITS`, `ACTION_BODIES`, `KITS`) | Mỗi bộ có tờ `body_<tên>_{ground,hold,front}` (và tay theo góc) như `BODY_SHEETS[BODY_NINJA]`; bỏ nhánh atlas | MB-5, MB-7, MB-10, MB-9 |
| L4 | Một sprite, một đường vẽ cho mọi màn | `ProfileArt.look()` trả `{}` khi có một món chưa lên B hoặc `frame != "male"`, khiến cả nhân vật chuyển sang đường atlas (`ProfileArt.draw_head/body/arm/front` trong `battle_avatar.gd`, `avatar_rig.gd`) | Sau MB-9 chỉ còn đường B. Món thiếu bản B thì ẩn món đó (hoặc không bán), không đổi cả nhân vật | MB-9 |
| L5 | Nam và nữ cùng thân, `frame` chỉ đổi đầu | Điều kiện `frame == "male"` trong `ProfileArt.look()`; món chưa có trường giới | Bỏ điều kiện khi có đầu nữ B; thêm `gender` cho món | MB-6, MB-11 |
| L6 | Không có neo riêng từng món | Kính lấy vùng cắt và neo của atlas cũ (`ProfileArt.GLASSES`, `FRONT_GLASSES`) rồi khớp theo mắt và tai đầu B (`_draw_side_glasses`, `_draw_front_glasses`) | Vẽ lại ba kính trên khung đầu B hai hướng, qua hai cổng; bỏ bảng `GLASSES` khỏi `ProfileArt` | MB-14 |
| L7 | Gốc cắt là dữ liệu đo, không phải số chỉnh tay (đã sửa ở MB-15) | Gốc cắt từng món là hằng trong code: `CAPTAIN_*_ORIGIN`, `COURIER_*`, `NY_*`, `CHIEFTAIN_*`, `HAIR_LAYERS[HAIR_NINJA].side_origin` | Công cụ cắt ghi gốc vào tệp dữ liệu cạnh sprite; `StyleB` đọc từ đó; test kiểm gốc và cỡ nằm trong khung đầu chung. Gốc chỉ được sinh từ công cụ cắt, không chỉnh tay | MB-15 |
| L8 | Rig chỉ dời và xoay cả khung | `AvatarRig.pose()` co dẹt khi nằm (thân `(0.64, 1.07)`, đầu `(0.86, 0.83)`), dẹt khi trúng (`PRONE_FLATTEN`); `battle_avatar.gd` thở bằng giãn dọc (`PROFILE_BREATH_LIFT`). Chưa xác minh nhánh B có dùng co dẹt khi nằm hay không | Xác minh trên nhánh B; giữ co nhẹ vài phần trăm cho thở và trúng như hiệu ứng, bỏ mọi co lớn hơn vì khung nằm đã vẽ sẵn | MB-16 |
| L9 | Mọi món vẽ đè lên ma-nơ-canh của khung | Chỉ thân đứng có ma-nơ-canh (`fit/body_front.png`). Thân nằm và thân cầm không có, nên ảnh tạo bằng imagegen không có gì để vẽ đè và `align_to_mannequin.py` không có gì để căn; phải đo cổ và đế bằng tay | Ma-nơ-canh từng khung, loại kiểm trong `fit.json`, công cụ ghép tờ thân | MB-17 |
| L10 | Thêm món là thêm dữ liệu (đã sửa ở MB-15) | Mỗi mũ cần `preload`, hằng gốc, nhánh `elif` trong `draw_head` và `draw_front`, thêm vào `applies()` và `_hair_under_hat()` | Bảng lớp đầu, một vòng lặp vẽ chung | MB-15 |

Phần đã đúng hướng: đầu, tóc, mũ B dùng chung khung đầu và điểm cổ dưới hàm; thân Phi công và Nhẫn Giả Gió dùng chung khung thân; avatar Túi, Sảnh và trận dùng cùng sprite. Vũ khí là vật rời nên giữ neo riêng (`grip`, `mount_turn`, `side_turn`), nhưng neo phải đo trên sprite vũ khí, không chỉnh bằng mắt.

### MB-15 và MB-17 · Nhận concept imagegen không lệch

Lập 2026-12-10. Mục tiêu: ảnh tạo bằng imagegen đi qua công cụ là vào được game, không phải căn tay hay sửa code vẽ. Đồ đầu đã gần đạt nhờ ma-nơ-canh đầu, `align_to_mannequin.py` và `fit_check`; thiếu ở hai chỗ: thân nằm, thân cầm chưa có ma-nơ-canh (MB-17) và mỗi món đầu vẫn phải sửa code (MB-15).

**MB-17 · Ma-nơ-canh thân nằm và thân cầm**

Đã làm 2026-12-10. Cách dùng ở [body size chuẩn](../design/body-size-chuan.md#thân-nằm-và-thân-cầm-mb-17).

1. **Một canvas cho mỗi khung, có đầu B làm mốc.** Bốn canvas: ba khung nằm (`body_ground_0`…`2`) và khung cầm (`body_hold`, gồm thân, bắp tay, cẳng tay ở đúng chỗ trong tờ). Ma-nơ-canh là thân Phi công làm xám, cộng đầu B trọc đặt đúng như `StyleB.draw_head` đặt lên `draw_body` (cùng phép biến đổi `profile_world`; tỉ lệ đầu so với thân 0,767 ở khung nằm, 0,980 ở khung cầm). Đầu không đổi khi imagegen vẽ áo nên `align_to_mannequin.py` căn theo đầu, và đầu cho imagegen thấy tỉ lệ thân thật. Không vẽ cả dải ba khung trong một ảnh.
2. **Bố cục lấy từ code.** `tools/body_fit_layout.gd` xuất khung, cổ, đế, khớp tay và chỗ đặt đầu từ `StyleB`; `pack_body_sheet.py build` dựng ma-nơ-canh, ảnh hướng dẫn (khung xanh, đế xanh lá, cổ đỏ, khớp cam), vùng đầu và mục `fit.json` từ đó. `tests/body_fit.gd` báo khi `fit.json` lệch `StyleB`.
3. **Loại kiểm thân trong `fit_check.py`.** FAIL khi quá 20 px nằm ngoài khung (game cắt mất: chân dài phải vẽ lại, không nén); cảnh báo khi điểm thấp nhất lệch đường đế quá 12 px, khi thân không chạm mép đầu (dưới 3% vòng quanh vùng đầu; Phi công và Nhẫn Giả khoảng 10%), khi khớp tay không có hình.
4. **Tách thân khỏi ảnh đã căn.** `extract` giữ phần trong khung, xóa vùng đầu rồi lấp lại một dải 16 px dưới mép đầu bằng màu thân bên cạnh, vì đầu nhích theo nhịp thở và xoay tới 0,16 rad khi trúng đạn. Ghép thử ở góc xoay đó không lộ khe, chỉ có vệt mờ nhỏ ở cổ áo.
5. **Ghép tờ.** `pack` ghi `body_<tên>_ground.png`, `body_<tên>_hold.png` đúng bố cục `StyleB.BODY_SHEETS`, thu ×2 có trọng số alpha (khối 2×2 giống nhau giữ nguyên điểm ảnh). `split` làm chiều ngược lại.

Bỏ so với kế hoạch: bản phóng ×4 của ma-nơ-canh (imagegen tự chọn cỡ ảnh ra, `align` căn mọi cỡ); canvas riêng cho bắp tay và cẳng tay (nằm chung canvas `body_hold` để có đầu làm mốc); kiểm phủ điểm cổ (cổ nằm dưới đầu, thay bằng kiểm thân chạm đầu).

Phối hợp với MB-13: khung tay cầm theo bốn góc là thêm canvas vào `body_fit_layout.gd` khi `StyleB` có khung đó, rồi chạy lại `build`.

**MB-15 · Lớp đầu thành dữ liệu**

Đã làm 2026-12-10. Khác kế hoạch dưới đây: bảng xếp theo món (mỗi món một mục có `index`, `items`, cờ thiết kế, rồi một dòng cho mỗi hướng) thay vì danh sách phẳng từng lớp; mỗi mục có thêm `scale` (pixel khung trên mỗi pixel ảnh, 2 cho tóc thu nửa, 1 cho mũ đủ phân giải); bước 4 giữ số vì atlas cũ (`ProfileArt.FRONT_HATS`, `icon_region`) còn tra theo số tới MB-9. Kính chưa vào bảng (MB-14). `ProfileArt.look` còn một luật riêng của Mào Tù Trưởng (chỉ đội trên thân 0–2); để lại vì là luật mặc, không phải code vẽ.

1. **Bảng lớp.** Tệp `art/equipment/body/chuan/layers.json`, mỗi dòng một lớp của một món theo một hướng: `id` (appearance id), `slot` (`hair`, `hat`), `view` (`side`, `front`), `texture`, `origin`, `size`. Thêm cờ do người thiết kế khai: mũ có `hair_under_hat` (dùng tóc cắt dưới mũ) và `hide_side_ear`; tóc có `under_hat_texture`. Thứ tự lớp đi theo `slot`, không khai riêng.
2. **Công cụ ghi bảng.** Thêm lệnh `crop` vào `align_to_mannequin.py` (hoặc công cụ cạnh đó): nhận ảnh đã căn trên khung đầu đầy đủ, cắt sát hình, ghi ảnh và cập nhật dòng `origin`, `size` trong bảng. Gốc và cỡ chỉ được sinh từ công cụ; cờ thiết kế giữ nguyên khi cắt lại.
3. **Code vẽ.** `StyleB.draw_head` và `draw_front` thay các nhánh `elif` từng mũ và hằng `*_ORIGIN` bằng một vòng lặp đọc bảng; `HAIR_LAYERS` chuyển vào bảng. `applies()` nhận món khi bảng có đủ hai hướng; `_hair_under_hat()` đọc cờ. Mũ Phi công cũ (`hat_side.png`, `hat_front.png`, vẽ xen giữa tóc và kính) cũng vào bảng; giữ thứ tự kính đúng như hiện nay cho tới MB-14.
4. **Chỉ số mũ, tóc.** `ProfileArt.HAT_IDS`, `HAIR_IDS` đang đổi id món sang số. Đổi sang dùng appearance id nếu không đụng dữ liệu lưu (hồ sơ lưu id món nên dự kiến không cần migrate); nếu đụng, giữ số và lấy từ bảng.
5. **Kiểm.** `avatar_layers` thêm: mỗi dòng bảng hợp lệ (tệp có, cỡ khớp ảnh, gốc cộng cỡ trong khung đầu, không trùng); một mũ giả chỉ có ảnh và dòng bảng mặc được và vẽ đúng chỗ. Chụp trước/sau mọi mũ, tóc đang mở, hai hướng, 960×540 và 640×360, so trùng pixel.

Không thuộc MB-15: thân áo (đã là `BODY_SHEETS` theo số thân, gom vào bảng khi MB-17 xong nếu thấy cần) và kính (MB-14 vẽ lại xong mới đưa vào bảng).

## Dọn model cũ

1. Khi một món có bản B đã duyệt, bỏ đường fallback atlas cũ của món đó.
2. Chỉ khi cả 10 bộ + 4 mũ + 4 tóc đã có bản B, mới xóa `art/equipment/profile/atlas-*.png` và mã vẽ atlas trong `ProfileArt` (giữ lại hàm phép chiếu `battle_space`, `BATTLE_SCALE`; bảng `GLASSES` chỉ giữ đến khi kính được vẽ lại trên khung đầu B, xem L6).
3. Xóa theo PR riêng, sau khi `avatar_layers` + `ui_smoke` đạt, để dễ hồi phục.

## Thứ tự đề xuất tiếp theo

Theo đoạn "Thứ tự làm đề xuất" dưới bảng MB-1…MB-17 và các bước sửa code ở mục [Lệch giữa code avatar và hướng đã chốt](#lệch-giữa-code-avatar-và-hướng-đã-chốt).
