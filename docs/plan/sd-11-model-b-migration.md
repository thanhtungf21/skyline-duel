# SD-11 · Chuyển toàn bộ trang phục sang model B và dọn model cũ

Lập 2026-12-04, sau khi chốt model B (đầu ×1,35, thân ×0,75) làm hướng đi. Mục tiêu: mọi tổ hợp áo/outfit, mũ, kính, tóc đều vẽ trên model B; model ngang cũ (`art/equipment/profile/atlas-*.png`) chỉ còn là fallback tạm thời và bị bỏ khi đủ món chuyển xong.

## Trạng thái hiện tại (rà code 2026-12-10)

Một nhân vật chỉ được vẽ bằng model B khi **mọi** món đang mặc đều có trong bảng của `ProfileArt.look()` và `StyleB.applies()`. Chỉ cần một món ngoài bảng (tóc ẩn, áo lẻ chưa có thân, hồ sơ nữ) là **cả nhân vật** rơi về đường atlas cũ (`look()` trả `{}`).

| Phần | Đã lên khung B thật | Còn đường cũ hoặc tạm |
| --- | --- | --- |
| Thân | Phi công (0, `body_*.png`), Nhẫn Giả Gió (3, `StyleB.BODY_SHEETS`) | Thuyền trưởng (1), Trinh sát (2) là **thân atlas cũ co về tỷ lệ B** (`StyleB.draw_body` nhánh atlas); hai Set này đang ẩn (`Catalog.HIDDEN_SETS`). Áo lẻ ngoài `ProfileArt.KITS` (Phi công, Chỉ huy, Đa dụng) và mọi bộ nữ chạy atlas cũ |
| Đầu, mặt | Đầu nam B và đầu nữ B (mặt F2, MB-6) hai hướng, bốn biểu cảm | — |
| Tóc | Ngắn, Bob, Vuốt, Rối nâu, Nhẫn Giả (`HAIR_LAYERS`) | Buộc, Bạc xéo chưa có lớp B, đang ẩn (MB-4) |
| Mũ | Phi công, Bưu tá, Thuyền trưởng (ẩn chờ duyệt), Mào Tù Trưởng, NY | Trinh sát, La bàn ẩn (MB-3) |
| Kính | Ba kính dùng được trên đầu B | Vẫn lấy **vùng cắt và neo từ atlas cũ** (`ProfileArt.GLASSES`, `FRONT_GLASSES`) rồi đặt theo mắt và tai đầu B, chưa vẽ trên khung đầu B |
| Tay cầm | Bắp tay, cẳng tay của tờ `body_hold` | Giữ độ dài vẽ, chỉ gập ở khuỷu tới nắm tay của luật (MB-13) |
| Giới tính | Hồ sơ có `frame`; Set có trường `gender` (MB-11); `Catalog.PLAYABLE_FRAMES` có cả `male`, `female` (MB-6); `look()` gắn `female` để `StyleB` chọn đầu nữ | Bộ nữ chưa có hình B nên vẫn ẩn (MB-7) |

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
- Set có trường `gender` trong `catalog.json` (MB-11); món khác dùng chung. Mặc đồ không còn đổi `frame`; chỉ Thẻ đổi giới (MB-12, `equipment/gender_change.gd`) đổi `frame`.
- Hai atlas cũ `art/equipment/outfits_male.png`, `outfits_female.png` vẫn là nguồn của bộ nữ. Từ MB-6, nhân vật nữ mặc áo, mũ, kính, tóc model B được vẽ bằng model B với đầu nữ; chỉ Set nữ (chưa có hình B, đang ẩn) còn rơi về atlas cũ cho tới MB-7.

### Bảng

| Mã | Hạng mục | Hiện trạng | Bước tiếp | Tiêu chí nghiệm thu | Phụ thuộc |
| --- | --- | --- | --- | --- | --- |
| MB-1 | Mũ Thuyền trưởng | **Xong 2026-12-10**: người dùng duyệt cổng B (ảnh `captures/2026-12-10/sd11-mu-thuyen-truong/`, kịch bản `tools/captures/sd11_captain_hat.gd` sửa sang mặc đủ kit Chỉ huy hoặc Phi công vì Set che đầu). Bỏ khỏi `HIDDEN_HATS`, thêm vào `SET_HEADS` của Set Thuyền trưởng (Set vẫn ẩn) | Không | Đạt: `avatar_layers`, `ui_smoke`, `loot_box`, `fortune_chest` đạt | Không |
| MB-2 | Mũ Bưu tá | **Xong 2026-12-10**: người dùng duyệt, bản `eb6e6c5` đã đưa vào nhánh làm việc (`37a3d74`, lớp `hat_courier_*` trong `style_b_art.gd`, bỏ `_atlas_hat`); nhánh nháp đã xóa | Không | Đạt: đúng vị trí ở Túi, Sảnh, trận; `avatar_layers`, `ui_smoke` đạt | Không |
| MB-3 | Mũ Trinh sát và La bàn | Còn ẩn; chưa có lớp đầu B, chưa có brief | Viết brief mũ theo mẫu của loại món, qua cổng A (concept chính diện và góc ngang) | Hai cổng đã duyệt; vị trí theo [tọa độ model B](../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b); bỏ khỏi `HIDDEN_HATS`; test đạt | Không (làm song song) |
| MB-4 | Tóc Buộc và Tóc Bạc xéo | Còn ẩn; Rối nâu đã xong làm mẫu | Brief tóc theo [hợp đồng tọa độ](../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b), cổng A | Hai cổng đã duyệt; cắt đúng dưới mũ; đuôi tóc nằm sau thân; hiện lại trong Túi và Cửa hàng; test đạt | Không (làm song song) |
| MB-5 | Bốn bộ outfit nam còn dùng atlas cũ | Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng (nam). Bưu tá Mây và Thợ máy chưa có thân B nên kéo cả nhân vật về rig cũ; Thuyền trưởng (thân 1), Trinh sát (thân 2) là atlas co về tỷ lệ B. Với MB-10, cả bốn bộ kết luận "vẽ lại". **Brief cổng A viết 2026-12-10:** `captures/2026-12-10/mb5-bo-nam/BRIEF.md`, ảnh atlas cũ ở `tham-chieu/` | Giao Codex brief, cổng A Bưu tá Mây trước. Người dùng duyệt 2026-12-10: thứ tự Bưu tá Mây, Thợ máy, Thuyền trưởng, Trinh sát; kính bảo hộ Thợ máy là lớp đầu riêng `hat_mechanic_goggles` chỉ đi kèm Set | Mỗi bộ qua hai cổng; `fit_check` đạt bốn khung thân và khung chính diện, không nén chân hay thu đầu; thêm vào `StyleB.BODY_SHEETS`, `ProfileArt.SETS`, `SET_HEADS`; bỏ đường atlas của bộ đó; Thuyền trưởng và Trinh sát bỏ khỏi `HIDDEN_SETS` khi đủ đầu; `avatar_layers`, `body_fit`, `ui_smoke` đạt | MB-17 (xong); MB-10 chỉ cho áo lẻ |
| MB-6 | Model nữ B | **Đã tích hợp 2026-12-10** ([chi tiết](#mb-6--phương-án-a-dùng-chung-thân-b-khác-đầu-và-đồ-rời)): phương án A, mặt **F2** (mi, mày mảnh, mắt lục ngọc) và tóc mặc định **T1** (bob vàng mật ong, lọn xoắn sau tai) qua hai cổng; `female` vào `PLAYABLE_FRAMES`. Brief và tờ duyệt: `captures/2026-12-10/dau-nu-b/` | Tóc lắc quanh điểm buộc khi bò, trúng đòn (việc riêng). Nút Nam/Nữ cho model thử ở Cửa hàng (phần còn lại của MB-11) | Đạt: đầu nữ cùng khung, gốc và viền với đầu nam (alpha lệch 0 pixel), dùng chung thân B; `StyleB` chọn đầu theo `look.female`; nữ mặc bộ Phi công B ở Túi, Sảnh, trận hai cỡ; `wardrobe_gender`, `gender_change`, `ui_smoke`, `avatar_layers`, `body_fit` và mọi test khác đạt | Không |
| MB-7 | Bộ outfit nữ trên model B | Phi công, Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng (nữ). **Rà và chốt 2026-12-10** (ảnh `captures/2026-12-10/mb7-bo-nu/tham-chieu/00-nam-nu-atlas-cu.png`): Phi công, Trinh sát, Thợ máy nữ **dùng chung thân** của bộ nam; Bưu tá Mây và Thuyền trưởng nữ có váy nên có **tờ thân nữ riêng** (`courier_female`, `captain_female`) vẽ trên cùng ma-nơ-canh, cùng khung và neo; mũ dùng lại lớp B của bộ nam; tóc khi mặc Set lấy từ tóc nữ MB-6, không vẽ tóc riêng. Brief: `captures/2026-12-10/mb7-bo-nu/BRIEF.md` | Cổng A `courier_female` khi Bưu tá Mây nam (MB-5) qua cổng A, `captain_female` khi Thuyền trưởng nam qua cổng A; cổng B chờ đầu nữ MB-6 | Hai tờ thân nữ qua hai cổng, `fit_check` đạt bốn khung và khung chính diện, không thu eo, vai hay nén chân; năm bộ nữ có trong `ProfileArt.SETS` và `SET_HEADS` (giữ `item_id` riêng, giới ghi bằng `gender` của MB-11); bỏ đường atlas nữ; `avatar_layers`, `body_fit`, `ui_smoke` đạt | MB-5, MB-6, MB-11 |
| MB-8 | ~~Sửa thân cũ lệch tay và thần công~~ | **Hủy 2026-12-10:** bỏ thân cũ, không sửa | Không | Lỗi tự hết khi MB-5 và MB-7 thay thân cũ | MB-5, MB-7 |
| MB-9 | Dọn model cũ | Chưa làm | Theo mục "Dọn model cũ" bên dưới, PR riêng | Chỉ làm khi MB-1 đến MB-7, MB-10 và MB-14 xong; xóa `art/equipment/profile/atlas-*.png`, `outfits_male.png`, `outfits_female.png` nếu không còn dùng, và mã atlas trong `ProfileArt`; `avatar_layers`, `ui_smoke` đạt | MB-1 đến MB-7, MB-10, MB-14 |
| MB-10 | Rework trang phục cũ cho khớp model B | **Đã rà 2026-12-10** ([kết quả](#mb-10--rà-trang-phục-cũ-trên-model-b)): giữ Phi công, Nhẫn Giả Gió; vẽ lại thân 1, 2 (kéo theo Áo Chỉ huy, Dã ngoại), Bưu tá Mây, Thợ máy theo brief MB-5, bộ nữ theo MB-7; không món nào chỉ cần chỉnh tọa độ. Áo Giáp vai, Chần xanh để ngừng dùng (người dùng chọn 2026-12-10). Trước đó: áo lẻ (Giáp vai, Chần xanh, Dã ngoại, Chỉ huy) và bộ cũ được vẽ cho tỷ lệ ngang cũ, thân B dùng bản co lại | Bổ sung brief MB-5 (áo lẻ đi theo thân 1, 2). Ban đầu: rà từng món theo danh sách: cổ nằm trong cổ áo, vai, tay áo che cổ tay, hai chân, ba tư thế; lập danh sách món cần vẽ lại và món chỉ cần chỉnh tọa độ; gửi brief | Mỗi món cũ có kết luận "giữ", "chỉnh" hoặc "vẽ lại"; món "vẽ lại" qua hai cổng; ảnh trước/sau ở `captures/`; áo thay trọn thân khớp body size chuẩn | Không |
| MB-11 | Cơ chế phân biệt trang phục theo giới tính | **Đã thay 2026-12-18 bằng `designed_for`, không chặn mặc.** Bản cũ: **đã làm 2026-12-10, phương án như DDTank** ([chi tiết](#mb-11--phân-biệt-trang-phục-theo-giới-tính)): Set có `gender`, `Catalog.fits`, `playable_loadout` bỏ Set sai giới, `Profile` từ chối lưu, mặc đồ không đổi giới, Túi hiện đồ sai giới và khóa nút Mặc, Cửa hàng ghi giới từ dữ liệu. MB-6 đã bật `female` (2026-12-10). Còn lại: nút Nam/Nữ cho model thử ở Cửa hàng. Trước đó: hồ sơ có `frame`; món chưa có trường giới tính, chỉ có ID `outfit_male_*` | Làm nút giới cho model thử ở Cửa hàng. Ban đầu: thiết kế trường `gender` (`male`, `female`, `unisex`) trong `catalog.json`, kèm quy tắc: món khớp giới tính mới mặc được; mũ, kính, tóc dùng chung mặc định `unisex` nhưng có thể có bản riêng theo thân | Quyết định rõ cho đổi giới tính (MB-12): đồ không hợp được tháo hay cất; Túi và Cửa hàng lọc theo giới tính, Cửa hàng không bán món sai giới cho hồ sơ hiện tại (hoặc cho thử); `Profile` từ chối mặc sai giới; hồ sơ cũ migrate đúng; test hồ sơ và Túi | MB-6 |
| MB-12 | Đổi giới tính | **Đã làm 2026-12-10, Thẻ đổi giới như DDTank** ([chi tiết](#mb-12--đổi-giới-tính-bằng-thẻ)): thẻ xếp chồng `card_gender` giá 100 Xu ở Cửa hàng, nút Dùng thẻ ở Túi mở hộp xác nhận liệt kê Set sẽ tháo; đổi `frame`, tháo Set sai giới về Túi, trừ thẻ và ghi sổ cái trong một lần ghi. Đã bật cùng MB-6 (2026-12-10): Cửa hàng bán thẻ, Túi cho dùng. Người dùng chốt 2026-12-10: đổi sang nữ thì tháo tóc đang đeo về Túi để đội tóc mặc định T1 | Kiểm bằng người chơi thật ở Túi, Sảnh, trận. Thẻ đang vẽ bằng ô đá màu; icon thẻ riêng (nếu muốn) đi qua hai cổng | Đạt: đổi `frame`, giữ đồ hợp, tháo Set sai giới theo MB-11; biên nhận sổ cái `gender_change`; `tests/gender_change.gd`, `ui_smoke` đạt. Giao diện chỉ dùng thành phần sẵn có (ô đá màu, hộp hỏi `BagConfirm` theme gỗ của Túi), không có hình mới nên không qua hai cổng | MB-6 (để bật), MB-11 |
| MB-13 | Tay cầm vũ khí theo góc | **Đã làm 2026-12-10; phần xoay theo góc sẽ bị MB-18 (P2, dáng cố định) thay.** Trước đó tay kéo giãn vì luật phóng đạn từ điểm cố định `(31, −17)` và vũ khí xoay quanh đầu nòng, nên vai → chuôi Pháo đổi từ 13 lên 31 đơn vị theo góc. Chốt R1: vũ khí xoay quanh nắm tay. Khi đó vai → nắm tay gần như không đổi, nên người dùng chọn **gập hai mảnh tay cũ ở khuỷu** thay cho bốn ảnh tay vẽ sẵn, cấu hình nắm tay B2 (cách vai 20,5, tay nâng 14° → 8°). Luật: `MatchRules.hold_fist`, `hold_muzzle`, `muzzle(angle)`; dữ liệu `hold` của từng vũ khí trong catalog. Avatar: `StyleB.arm_joints`, bỏ kéo giãn trong `StyleB._limb`. Concept và bản nháp: `captures/2026-12-10/tay-cam-goc/out/` | Hai cổng đã duyệt 2026-12-10 (concept `CONCEPT.md`, bản nháp `ingame/GHI-CHU-INGAME.md`) | Đạt: tay giữ độ dài ở mọi góc 0–90°, nắm tay nằm trên chuôi cả hai hướng; điểm phóng trùng đầu nòng; dải ngắm 15° → 78° mỗi 3° không nhảy hình; `avatar_layers` kiểm vai, vectơ chuôi → nòng của 14 vũ khí so với ảnh, nắm tay ở 0°, 15°, 45°, 65°, 78°, 90° cho bốn vũ khí cầm tay; `match_rules_items` và `ui_smoke` cập nhật lực trúng thẳng (45° còn 44%). Ảnh: [concept](../../screenshots/SD-11/tay-cam-goc/01-concept-cau-hinh-tay-1400.png), [trước/sau](../../screenshots/SD-11/tay-cam-goc/02-truoc-sau-960.png), [sau tích hợp](../../screenshots/SD-11/tay-cam-goc/04-sau-tich-hop-960.png), [dải ngắm](../../screenshots/SD-11/tay-cam-goc/06-dai-ngam-15-78-960.png) | Không |
| MB-14 | Kính vẽ trên khung đầu B | **Cả ba kính đã tích hợp 2026-12-10** (hai cổng qua; bảng `glasses` trong `layers.json`, `HeadLayers`, `StyleB`): Tròn, Lam và **Kính Dạ Hội `glasses_gala`** (thay Kính Tím, mắt mèo đỏ mận). `StyleB` đã bỏ atlas và hai hàm khớp mắt–tai; `ProfileArt.GLASSES`, `FRONT_GLASSES`, `glasses_mount` còn vì Style A cũ dùng, xóa cùng MB-9. **Brief cổng A viết 2026-12-10:** `captures/2026-12-10/mb14-kinh/BRIEF.md` (local, thứ tự Tròn, Lam, Tím); người dùng chốt Kính Lam xanh lam ngọc cả hai góc, giữ thiết kế cũ, nét dày ngang tóc B; bản hiện tại chụp bằng `tools/captures/sd11_kinh_hien_tai.gd`. Ba kính (Tròn, Lam, Tím) lấy vùng cắt và neo của atlas cũ (`ProfileArt.GLASSES`, `FRONT_GLASSES`), khớp theo mắt và tai đầu B trong `_draw_side_glasses`, `_draw_front_glasses` (L6) | Brief kính theo mẫu của loại món: vẽ đè lên ma-nơ-canh đầu B hai hướng (`fit/head_side.png`, `fit/head_front.png`), qua hai cổng | Ba kính là lớp ảnh trên khung đầu B, cùng gốc cắt chung, không có neo riêng; khớp mắt ở bốn biểu cảm và dưới mọi mũ đang mở; nằm đúng ở đầu nữ B; xóa `GLASSES`, `FRONT_GLASSES` và hai hàm khớp mắt–tai; `avatar_layers`, `ui_smoke` đạt; ảnh 960×540 và 640×360 | Không; phải xong trước MB-9 |
| MB-15 | Lớp đầu thành dữ liệu: thêm món không sửa code vẽ | **Đã làm 2026-12-10:** bảng `art/equipment/body/chuan/layers.json` đọc qua `equipment/head_layers.gd`; `StyleB.draw_head`, `draw_front` vẽ tóc, mũ bằng một đường chung đọc bảng; `applies()`, tóc cắt dưới mũ, ẩn tai đọc từ bảng; `ProfileArt.HAIR_IDS`, `HAT_IDS` lấy từ bảng (giữ số, chưa đổi sang appearance id vì atlas cũ còn tra theo số); lệnh `tools/align_to_mannequin.py crop` ghi gốc, cỡ. Ảnh trước/sau trùng pixel (30 tổ hợp mũ × tóc, hai hướng, 960×540 và 640×360); `avatar_layers` có kiểm bảng và mũ giả; `body_fit`, `ui_smoke`, `loot_box`, `fortune_chest` đạt. Các mục hiện có là số chuyển từ hằng cũ (cắt lại NY qua `crop` ra đúng gốc, cỡ, pixel). Trước đó: gốc cắt từng món là hằng gõ tay trong `style_b_art.gd`: `CAPTAIN_*_ORIGIN`, `COURIER_*`, `NY_*`, `CHIEFTAIN_*`, `HAIR_LAYERS[HAIR_NINJA]` `side_origin`/`front_origin` (L7). Mỗi mũ còn có `preload`, nhánh `elif` riêng trong `draw_head` và `draw_front`, và phải thêm tay vào `applies()`, `_hair_under_hat()` (L10) | Theo [kế hoạch chi tiết](#mb-15-và-mb-17--nhận-concept-imagegen-không-lệch): công cụ cắt (cạnh `align_to_mannequin.py`) ghi gốc và cỡ vào bảng lớp; `StyleB` vẽ mọi tóc, mũ bằng một vòng lặp đọc bảng; bỏ hằng gốc và nhánh riêng | Mọi lớp tóc, mũ có gốc lấy từ bảng do công cụ sinh, không còn hằng gốc hay nhánh riêng từng món trong code; `applies()` và việc chọn tóc cắt dưới mũ đọc từ bảng; thêm một mũ chỉ cần ảnh, một dòng bảng và mục `catalog.json` (test dùng mũ giả để chứng minh, không sửa `.gd`); test kiểm mỗi dòng: tệp tồn tại, gốc cộng cỡ nằm trong khung đầu chung, cỡ khớp ảnh thật, không trùng id; ảnh trước/sau trùng pixel ở mọi mũ, tóc đang mở, hai hướng, 960×540 và 640×360; `avatar_layers` đạt | Không; nên làm trước khi tích hợp món mới của MB-3, MB-4, MB-14 |
| MB-16 | Rig không làm méo khung | **Đã làm 2026-12-10, phương án A.** Người dùng đổi hướng: bỏ thở, chỉ phân biệt sống/gục, mọi nhân vật như nhau. Bỏ `PRONE_FLATTEN`, `PRONE_BREATH_PITCH`, `prone_breath`, `PROFILE_BREATH_*`, mặt `sad` và `tired`, tùy chọn `low_health`; thêm vòng đứng yên 3,6 s (lắc đầu một lần, nháy hai lần) và khóc 1,2 s sau mỗi lần trúng (`AvatarRig.idle_head_turn`, `is_blinking`, `is_crying`, `cry_tremble`); hướng chính diện qua `AvatarRig.front_actor`. Trước đó trúng đòn ép dẹt khung B tới (1,055; 0,890), thở giãn dọc 1,5–2,25%, mặt khóc chỉ 0,25–0,4 s ([đo](#mb-16--đo-phép-co-của-rig-trên-khung-b)) | Theo [DDTank 4.1 `STAND`, `CRY`](#mb-16--đo-phép-co-của-rig-trên-khung-b) | Đạt: khung B không co không đều ở đứng yên, bò, trúng nặng, bạo kích, cầm vũ khí (`avatar_layers` đo qua `fit_probe`, sai số 0); vòng đứng yên nháy đúng hai lần, lắc đầu trong 0,64 s; khóc hết sau 1,2 s; hướng chính diện bỏ phép co của gốc thân; `ui_smoke` đạt. Khác tiêu chí cũ: không còn co 5% cho thở và trúng, vì người dùng bỏ cả hai. Ảnh trước/sau 960×540 và 640×360: `captures/mb16/truoc`, `captures/mb16/sau` | Không |
| MB-17 | Ma-nơ-canh và bộ kiểm cho thân nằm, thân cầm | **Đã làm 2026-12-10** (chưa thay ảnh nào trong game): ma-nơ-canh `fit/body_ground_{0,1,2}.png`, `fit/body_hold.png` kèm ảnh hướng dẫn `-guide.png` và vùng đầu `zones/<khung>-đầu.png`; bốn loại kiểm trong `fit.json`; `tools/pack_body_sheet.py` (`build`, `split`, `extract`, `pack`); `tools/body_fit_layout.gd` xuất bố cục từ `StyleB`; test `tests/body_fit.gd`. Trước đó Nhẫn Giả Gió phải căn tay: đầu thu 0,84–0,89, chân nén còn 0,65 (L9) | Dùng cho brief MB-5, MB-7 và khung tay theo góc của MB-13 | Đạt: tách tờ Phi công rồi ghép lại trùng pixel (cả hai tờ); `--self-test` của `pack_body_sheet.py` và `fit_check.py` đạt; `body_fit` đạt; Phi công và Nhẫn Giả đạt `fit_check` cả bốn khung; khung nằm gốc của Nhẫn Giả đặt theo cổ và đế bị `fit_check` chặn (677 px rộng so với khung 660, 2295 px ngoài khung) thay vì nén âm thầm; ảnh giả lập imagegen (phóng 1,37 lần, dời) căn lại đúng tỉ lệ 0,730 với sai số 2,31 | Không |
| MB-18 | Tay ngắn theo tỉ lệ DDTank 4.1 | **Mở 2026-12-10** ([phân tích](#mb-18--tay-ngắn-theo-tỉ-lệ-ddtank-41)): người dùng thấy tay dài khi rà dáng cầm Boomerang. Tay B duỗi khoảng 0,65 H; DDTank khoảng 0,35–0,4 H, nắm tay to, cầm ngang ngực. **Cổng A (tỉ lệ) duyệt 2026-12-10:** tay T1; chọn **P2, dáng cầm cố định như DDTank** ([quyết định](#quyết-định-cổng-a-2026-12-10)). **Cổng A của P2 duyệt 2026-12-10** ([quyết định](#quyết-định-cổng-a-của-p2-2026-12-10)) | **Cổng B duyệt 2026-12-10 cho Pháo, Lựu Đạn, Sấm Sét** ([kết quả vòng 2](#cổng-b-vòng-2-2026-12-10)); tiếp: vòng 2b Boomerang (task 7 `BRIEF-B2.md`, chờ Codex). **Ba súng đã tích hợp** trên nhánh `sd-11/mb18-tich-hop` (2026-12-10; mười hai bộ test đạt, chờ chơi thử và hỏi trước khi merge vào `main`, [chi tiết](#tích-hợp-ba-súng-2026-12-10)); 11 món ẩn tạm hoãn ([phạm vi](#cổng-b-vòng-1-và-phạm-vi-2026-12-10)) | Hai cổng đã duyệt; `UPPER_ARM`, `FOREARM`, `HOLD_*` đổi hoặc bỏ cùng đợt; vẽ lại tay áo trên `body_hold` của Phi công, Nhẫn Giả Gió và ma-nơ-canh; vũ khí ở dáng cố định không chồng vùng đầu; điểm phóng cố định cho 14 vũ khí; thước ngắm cạnh nhân vật; `avatar_layers`, `body_fit`, `match_rules_items`, `ui_smoke` đạt | Chặn cổng A tay áo của MB-5, MB-7 và dáng cầm Boomerang |
| MB-19 | Lớp tay đè theo cơ chế ném và bắn | **Mở 2026-12-11** ([phân tích](#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn)). Vòng 2b Boomerang đạt số đo nhưng tay dài, mảnh. Người dùng chọn tách tay thành lớp đè dùng chung theo cơ chế. Mẫu: ném của Pháo, bắn của Sấm Sét | [Bản 2](../../captures/2026-12-11/mb19-tay-de/BRIEF-V2.md) gồm Phi công, Pháo và Sấm Sét. A đạt 30/30 lớp. [Nháp B](../../captures/2026-12-11/mb19-tay-de/v2/b/GHI-CHU-INGAME.md) đã chụp Godot 2026-12-11: 24 ca ngắm, 24 đường bay, 3 tư thế, 0 lỗi. Chờ người dùng duyệt cổng B | Xem [tiêu chí MB-19](#tiêu-chí-nghiệm-thu) | Thay tay liền của MB-18. Chặn tích hợp Boomerang, Minotaur và tay ném của Lu Gạch |
| MB-21 | Quỳ khi ném | **V3 đã tích hợp** trên `sd-11/mb21-quy-nem` cho Phi công với Lu Gạch, Búa Minotaur, Boomerang và Pháo. | Claude chụp Cảnh thử chuẩn bằng Arena thật, trình duyệt ảnh. Mốc cầm tay xoay theo dốc, Y trong loadout cộng 2,0 để khớp độ lún khi vẽ. | Thân quỳ 90° ± 3°, thân nửa 49,58°, mốc ném cách nắm nhả ≤ 2 đơn vị, giữ nhả đạn ngay khi thả. Kiểm Cầu Vồng hai ghế ở 960 và 640, Thường/Pow, độ hở vật cầm, HUD và thước ngắm. Kiểm Phi công dùng mốc V3 và Nhẫn Giả Gió dùng mốc MB-19 trong cả hai loại phòng. | [Hợp đồng MB-21](../design/body-size-chuan.md#dáng-quỳ-mb-21) |
| MB-22 | Nhân vật chibi v2 theo Gunny Mobi | Người dùng quyết định 2026-12-17: mặt B cả game, thân avatar theo skeleton A1 dựng từ bản phác NV0c đã duyệt (thân trận xử lý sau), trận giữ tỉ lệ. NV0d bản mặc định đã duyệt (thân avatar theo ảnh, A1 sửa theo; avatar đầu chặt thân linh hoạt, trận khung chặt) | NV0e vòng 2 cân tay đã chốt; đo lại neo đầu SK1. Lộ trình: avatar làm trọn trước (NV0e vòng 3, NV1, áp SK1 bước 0–3); ingame dừng ở dummy (mức T3r 0,6 đã chụp trên hai sân), chạy thêm hai mức, chọn cỡ trận rồi mới vẽ NV2. SK1 skeleton avatar, trận và kế hoạch áp game đã duyệt; [dummy NV2](../design/chibi-v2.md#dummy-trận-nv2) đã dựng sáu dáng trong bản chụp Arena; NV2a thân trận đã duyệt (đầu trận ở NV2b, sau NV0e vòng 2; cổng B kèm duyệt tương thích với sân); rồi NV1 ma-nơ-canh mới, đầu và mặt, NV2 thân, NV3 tóc mũ kính, NV4 tích hợp theo lô | Chính diện: mốc đầu A1 chặt, thân theo NV0d (đế 1,72H, nam nữ chung mốc dọc); dáng trận giữ tỉ lệ, rig, hitbox, điểm phóng; tâm mắt nhìn ngang (922, 790); viền trận 1,2–2,0 px màu theo vật liệu; đọc được ở 960×540 và 640×360; không tích hợp món lẻ trước NV4 | [Thiết kế](../design/chibi-v2.md) · [NV0e vòng 2 cân tay](../../captures/2026-12-17/chibi-v2/out/nv0e-v2-can-tay/GHI-CHU-CONG-A.md) · [SK1 skeleton](../../captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md) |
| MB-23 | Nhân vật trong sân đấu theo chibi v2 | **Mở 2026-12-18** ([kế hoạch C0–D6](sd-11-mb23-nhan-vat-tran.md)). Thiết kế lại từ concept bản ngang (C0), duyệt rồi bóc tách dummy (D1), ghép skeleton SK1 (D2), dummy vào trận (D3), rồi art màu (D4). Avatar và chân dung HUD vẫn theo chibi v2. | C0a: Codex vẽ bản ngang chuẩn theo [brief C0](../../captures/2026-12-18/mb23-tran/C0-BRIEF.md), chờ người dùng ra lệnh chạy | Mỗi chặng C0 qua cổng A; D1–D3 duyệt ảnh Godot; D4 qua cổng B. Luật trận, hitbox, điểm phóng không đổi | MB-22 NV0e V3, SK1; A7 và A9 trước D6 |

Thứ tự làm đề xuất: MB-1, MB-2, MB-13, MB-15, MB-16 và MB-17 đã xong; MB-10 đã rà xong; MB-11 đã làm phần dữ liệu, luật và Túi; MB-6 đã tích hợp và bật MB-12; tiếp theo MB-18 cổng B (chặn phần tay áo của MB-5, MB-7), rồi MB-5, MB-7; MB-3, MB-4, MB-14 chen khi có lượt Codex; MB-9 cuối cùng.

### MB-6 · Phương án A: dùng chung thân B, khác đầu và đồ rời

**Người dùng chốt 2026-12-10.**

**Căn cứ.** DDTank 4.1 dùng chung bộ khung và tỷ lệ chibi cho nam và nữ. Khác biệt nằm ở đầu và tóc (nữ tóc dài tới vai, hai bím, mắt xanh lục); thân nữ chỉ nhỏ hơn một chút, không có váy hay dáng eo riêng; giày và tất đổi bằng đồ. Ảnh: [`tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png`](../../tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png), [`05-ddtank41-nhan-vat-nu-sprite.png`](../../tham-chieu/sd-11/05-ddtank41-nhan-vat-nu-sprite.png), ghép phóng to [`06-ddtank41-nam-nu-phong-to.png`](../../tham-chieu/sd-11/06-ddtank41-nam-nu-phong-to.png). Nguồn `DDTank41` `7fcb552`, `Source Flash/FlashSV1/ui/vietnam/img/trainer/character/{male,female}.png` (sprite 33 khung: nằm bò, đứng, ngắm, gục). Số đo tỉ lệ nam nữ từ ảnh màn chọn nhân vật Gunny Java: [tỉ lệ tham chiếu](../design/nam-nu-ti-le-tham-chieu.md).

**Nội dung.**

1. **Một thân B chung** cho cả hai giới: ba tư thế `body_ground`, `body_hold`, `body_front`, cùng neo cổ, vai, tay, điểm đeo vũ khí. Không làm ma-nơ-canh thân nữ riêng.
2. **Đầu nữ B** trên cùng khung đầu B (`fit/head_side.png`, `fit/head_front.png`), cùng gốc, tỷ lệ và điểm cổ dưới hàm. Khác ở mặt (mắt, lông mi, má) và tóc mặc định. Tóc bob đã có (`hair_bob_*`) là điểm khởi đầu.
3. **Khác biệt trang phục do đồ rời quyết định**: váy, cổ áo, nơ, phụ kiện tóc là món riêng giới; áo, quần, giày, mũ, kính mặc định `unisex` nếu ôm được cả hai đầu.
4. **`frame` chỉ đổi đầu và mặt**, không đổi rig. `StyleB.applies()` bỏ điều kiện `frame == "male"`.

**Lợi.** Một rig, một bộ neo, một bộ hoạt ảnh; khối lượng vẽ MB-7 giảm vì phần lớn áo dùng chung; MB-11 chỉ cần lọc món theo `gender`, không cần hai bảng neo; MB-9 xóa được cả `outfits_female.png`.

**Đánh đổi.** Không có dáng eo, vai hẹp hay váy dính thân như atlas nữ cũ; nét nữ phải đọc được qua đầu, tóc và đồ ở cỡ chơi nhỏ. Nếu thử ở cổng A mà nhân vật nữ khó nhận ra ở 640×360, thêm biến thể thân nhỏ hơn (thu ×0,95 theo chân, cùng neo) trước khi tính tới thân riêng.

**Phương án B (không đề xuất):** thân nữ B riêng có bảng số đo, ma-nơ-canh, `fit.json` và neo riêng trong `art/equipment/body/<dáng>/` theo [mở rộng nhiều dáng người](../design/body-size-chuan.md#mở-rộng-nhiều-dáng-người). Gấp đôi việc vẽ áo và kiểm thử.

**Kiểm ở cổng A.** Tờ so sánh nam B và nữ B cạnh nhau ở chính diện, góc ngang, nằm và cầm, cùng bộ Phi công; thu về 960×540 và 640×360 để xem nhận ra giới ở cỡ chơi.

**Đã tích hợp (2026-12-10).** Cổng A chọn mặt F2 (chỉ F2 còn nhận ra nữ ở 960×540 khi mũ Phi công che tóc) và tóc T1 (lọn vàng lộ dưới mũ ở cả hai góc); cổng B duyệt sprite và ảnh Godot.

- Ảnh: `art/equipment/body/chuan/head_female_{side,front}.png`, `face_female_side_{blink,cry,sad}.png` cùng cỡ và alpha với ảnh nam; `hair_female_default_*.png`, mục `hair_female_default` (số 5) trong `layers.json`, vùng cắt chính diện nới riêng `(335, 301)` 1044×930 cho hai lọn.
- `ProfileArt.look()` nhận `frame` `male` và `female`, gắn `female: true`; ô tóc trống thì đầu nữ đội T1 (`ProfileArt.FEMALE_DEFAULT_HAIR`), đầu nam đội Tóc Ngắn như cũ. T1 là lớp đầu, không phải món bán.
- `StyleB.side_face_texture()` và `front_layers()` chọn đầu nữ theo `look.female`; mũ, kính, tóc, thân, rig không đổi.
- `Catalog.PLAYABLE_FRAMES = ["male", "female"]`, nên Thẻ đổi giới (MB-12) được bán và dùng. Test giả lập bản một model bằng `PLAYABLE_FRAMES.assign(["male"])`.
- Kiểm: `tests/wardrobe_gender.gd` thêm phần đầu nữ (cờ `female`, tóc mặc định, viền trùng nam, đầu chính diện, vùng cắt T1). Ảnh: `captures/2026-12-10/mb6-dau-nu-b-tich-hop/` (kịch bản `tools/captures/sd11_dau_nu_b.gd`).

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
| Tay duỗi dài khi ngắm 78°, thần công cao quá đầu | Thân atlas cũ co về tỷ lệ B, cộng rig kéo giãn tay | Bỏ thân cũ (MB-5, MB-7); thân B đã hết kéo giãn tay (MB-13) |
| Ảnh AI lệch khung, phải căn lại | Không vẽ đè trực tiếp lên ma-nơ-canh | Brief bắt buộc vẽ trên ma-nơ-canh, `align_to_mannequin.py`, `fit_check` |

**Hướng đi đã chốt: lai, gần DDTank hơn hiện nay.**

1. **Mỗi tư thế là một khung cố định**: đầu hai khung (ngang, thẳng), thân ba khung (nằm, cầm, chính diện). Mọi món vẽ đè lên ma-nơ-canh của khung đó, không có điểm neo riêng. Xóa atlas ở MB-9 hoàn tất việc này.
2. **Rig chỉ di chuyển cả khung** (gật đầu, thở, nảy mũ), không kéo giãn phần trong khung.
3. **Tay cầm không kéo giãn** (MB-13): ban đầu định vẽ sẵn tay theo vài góc như DDTank. Khi vũ khí xoay quanh nắm tay (R1), khoảng vai → nắm tay gần như cố định, nên hai mảnh tay cũ chỉ cần gập ở khuỷu.
4. **Một sprite cho mọi màn**: ảnh model B đủ độ phân giải, không cần bộ `show` riêng.

Hệ quả cho MB-5 và MB-7: mỗi áo vẫn chỉ vẽ tờ nằm và tờ cầm như hiện tại (bắp tay, cẳng tay đặt trên tờ cầm), không thêm ảnh tay theo góc.

### Lệch giữa code avatar và hướng đã chốt

Rà `equipment/style_b_art.gd`, `avatar_rig.gd`, `battle_avatar.gd`, `profile_avatar_art.gd` ngày 2026-12-10, đối chiếu bốn điểm của hướng lai. Mỗi dòng ứng với một task trong bảng; L6 đến L8 được người dùng chốt thêm ngày 2026-12-10 thành MB-14 đến MB-16; L9, L10 thêm cùng ngày khi rà khả năng nhận concept tạo bằng imagegen (MB-17, MB-15).

| # | Nguyên tắc bị lệch | Code hiện tại | Cần sửa | Task |
| --- | --- | --- | --- | --- |
| L1 | Rig không kéo giãn phần trong khung | Thân B đã hết kéo giãn (MB-13): `StyleB.draw_arm` gập hai mảnh ở khuỷu, tỷ lệ 1. Còn kéo giãn ở `ProfileArt.draw_arm` (thân atlas 1, 2) và `AvatarRig._reach_arm` (rig chính diện, 0,85–1,45) | Bỏ cùng thân atlas cũ và rig ghép lớp | MB-5, MB-7, MB-9 |
| L2 | Tay quyết định chỗ cầm, không phải ngược lại | **Đã đóng (MB-13), ba súng đổi sang dáng cố định (MB-18).** Luật cho nắm tay theo góc, súng cầm tay đặt chuôi lên nắm tay, điểm phóng theo đầu nòng; Pháo, Lựu Đạn, Sấm Sét nay có điểm phóng cố định ở dáng cầm | — | MB-13, MB-18 |
| L3 | Mỗi tư thế là một khung cố định, mọi thân vẽ trên ma-nơ-canh | Thân 1 (Thuyền trưởng), 2 (Trinh sát) và áo lẻ là ảnh atlas cũ co về tỷ lệ B (`StyleB.draw_body` nhánh atlas, `ProfileArt.OUTFITS`, `ACTION_BODIES`, `KITS`) | Mỗi bộ có tờ `body_<tên>_{ground,hold,front}` (và tay theo góc) như `BODY_SHEETS[BODY_NINJA]`; bỏ nhánh atlas | MB-5, MB-7, MB-10, MB-9 |
| L4 | Một sprite, một đường vẽ cho mọi màn | `ProfileArt.look()` trả `{}` khi có một món chưa lên B hoặc `frame != "male"`, khiến cả nhân vật chuyển sang đường atlas (`ProfileArt.draw_head/body/arm/front` trong `battle_avatar.gd`, `avatar_rig.gd`) | Sau MB-9 chỉ còn đường B. Món thiếu bản B thì ẩn món đó (hoặc không bán), không đổi cả nhân vật | MB-9 |
| L5 | Nam và nữ cùng thân, `frame` chỉ đổi đầu | **Đã đóng (MB-6).** `ProfileArt.look()` nhận cả hai giới, `StyleB` chọn đầu theo `look.female` | — | MB-6 |
| L6 | Không có neo riêng từng món | Kính lấy vùng cắt và neo của atlas cũ (`ProfileArt.GLASSES`, `FRONT_GLASSES`) rồi khớp theo mắt và tai đầu B (`_draw_side_glasses`, `_draw_front_glasses`) | Vẽ lại ba kính trên khung đầu B hai hướng, qua hai cổng; bỏ bảng `GLASSES` khỏi `ProfileArt` | MB-14 |
| L7 | Gốc cắt là dữ liệu đo, không phải số chỉnh tay (đã sửa ở MB-15) | Gốc cắt từng món là hằng trong code: `CAPTAIN_*_ORIGIN`, `COURIER_*`, `NY_*`, `CHIEFTAIN_*`, `HAIR_LAYERS[HAIR_NINJA].side_origin` | Công cụ cắt ghi gốc vào tệp dữ liệu cạnh sprite; `StyleB` đọc từ đó; test kiểm gốc và cỡ nằm trong khung đầu chung. Gốc chỉ được sinh từ công cụ cắt, không chỉnh tay | MB-15 |
| L8 | Rig chỉ dời và xoay cả khung | **Đã sửa (MB-16).** Nhánh B không dùng co khi nằm của rig cũ; trúng đòn từng ép dẹt khung B và thở giãn dọc | Bỏ thở và ép dẹt; khung chỉ dời, xoay | MB-16 |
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

Phối hợp với MB-13: tay cầm không có khung riêng theo góc; hai mảnh tay vẫn nằm trên canvas `body_hold`.

**MB-15 · Lớp đầu thành dữ liệu**

Đã làm 2026-12-10. Khác kế hoạch dưới đây: bảng xếp theo món (mỗi món một mục có `index`, `items`, cờ thiết kế, rồi một dòng cho mỗi hướng) thay vì danh sách phẳng từng lớp; mỗi mục có thêm `scale` (pixel khung trên mỗi pixel ảnh, 2 cho tóc thu nửa, 1 cho mũ đủ phân giải); bước 4 giữ số vì atlas cũ (`ProfileArt.FRONT_HATS`, `icon_region`) còn tra theo số tới MB-9. Kính chưa vào bảng (MB-14). `ProfileArt.look` còn một luật riêng của Mào Tù Trưởng (chỉ đội trên thân 0–2); để lại vì là luật mặc, không phải code vẽ.

1. **Bảng lớp.** Tệp `art/equipment/body/chuan/layers.json`, mỗi dòng một lớp của một món theo một hướng: `id` (appearance id), `slot` (`hair`, `hat`), `view` (`side`, `front`), `texture`, `origin`, `size`. Thêm cờ do người thiết kế khai: mũ có `hair_under_hat` (dùng tóc cắt dưới mũ) và `hide_side_ear`; tóc có `under_hat_texture`. Thứ tự lớp đi theo `slot`, không khai riêng.
2. **Công cụ ghi bảng.** Thêm lệnh `crop` vào `align_to_mannequin.py` (hoặc công cụ cạnh đó): nhận ảnh đã căn trên khung đầu đầy đủ, cắt sát hình, ghi ảnh và cập nhật dòng `origin`, `size` trong bảng. Gốc và cỡ chỉ được sinh từ công cụ; cờ thiết kế giữ nguyên khi cắt lại.
3. **Code vẽ.** `StyleB.draw_head` và `draw_front` thay các nhánh `elif` từng mũ và hằng `*_ORIGIN` bằng một vòng lặp đọc bảng; `HAIR_LAYERS` chuyển vào bảng. `applies()` nhận món khi bảng có đủ hai hướng; `_hair_under_hat()` đọc cờ. Mũ Phi công cũ (`hat_side.png`, `hat_front.png`, vẽ xen giữa tóc và kính) cũng vào bảng; giữ thứ tự kính đúng như hiện nay cho tới MB-14.
4. **Chỉ số mũ, tóc.** `ProfileArt.HAT_IDS`, `HAIR_IDS` đang đổi id món sang số. Đổi sang dùng appearance id nếu không đụng dữ liệu lưu (hồ sơ lưu id món nên dự kiến không cần migrate); nếu đụng, giữ số và lấy từ bảng.
5. **Kiểm.** `avatar_layers` thêm: mỗi dòng bảng hợp lệ (tệp có, cỡ khớp ảnh, gốc cộng cỡ trong khung đầu, không trùng); một mũ giả chỉ có ảnh và dòng bảng mặc được và vẽ đúng chỗ. Chụp trước/sau mọi mũ, tóc đang mở, hai hướng, 960×540 và 640×360, so trùng pixel.

Không thuộc MB-15: thân áo (đã là `BODY_SHEETS` theo số thân, gom vào bảng khi MB-17 xong nếu thấy cần) và kính (MB-14 vẽ lại xong mới đưa vào bảng).

### MB-16 · Đo phép co của rig trên khung B

Đo 2026-12-10 trên thân khởi đầu (Phi công, model B), bằng lớp con của `BattleAvatar` đọc ma trận thật lúc vẽ: thân và đầu qua `fit_probe` (`carry_local` so với `local`), tay qua `_draw_prone_arm`. Tỷ lệ trục là độ dài trục x, y của ma trận khung chia cho của ma trận gốc; quét theo thời gian, lấy điểm lệch nhất.

| Trạng thái | Trục x | Trục y | Nguồn |
| --- | --- | --- | --- |
| Nằm, thở thường | 1,000 | 1,015 | `PROFILE_BREATH_LIFT` 0,015 × nhịp thở |
| Nằm, thở thấp máu | 1,000 | 1,023 | Nhịp thở sâu ×1,5 |
| Bò | 1,000 | 1,015 | Như thở; thở tắt dần khi bò |
| Trúng nhẹ | 1,034 | 0,933 | `prone_root`: `PRONE_FLATTEN` (0,05; 0,1) × đường bao trúng |
| Trúng nặng | 1,040 | 0,922 | Như trên |
| Bạo kích | 1,055 | 0,890 | Như trên, × `HIT_CRIT_POWER` 1,4 |
| Trúng nặng, giảm chuyển động | 1,020 | 0,960 | Như trên, × 0,5 |
| Cầm vũ khí (rút, giữ, bắn) | 1,000 | 1,000–1,010 | Khi cầm, `profile_world` bỏ `p.root`; chỉ còn nhịp thở lúc vừa bắn |

Đầu B dùng `profile_head = profile_world` dời lên, nên chịu đúng tỷ lệ của thân: bạo kích ép mặt dẹt 11% (ảnh `captures/mb16/hien-tai-b.png`, ô Bạo kích).

Các điểm còn lại:

- **Co khi nằm của rig cũ không chạm khung B (đóng L8).** Thân `(0,64; 1,07)` và đầu `(0,86; 0,83)` nằm trong `p.body`, `p.head`; nhánh B đặt `p.body` về đơn vị và vẽ đầu từ `profile_head`, nên khung nằm vẽ sẵn không bị co thêm. Phép co này chỉ còn cho rig ghép lớp cũ, bỏ cùng MB-9.
- **Hướng chính diện (Phòng chờ, Trang bị).** `AvatarRig.draw` đưa `world * root` vào `StyleB.draw_front`; `root` có co khi trúng (1,063; 0,937), khi bay (1,095; 0,886), khi rơi (1,093; 0,889). Các màn này không gọi trúng, bay, rơi nên hiện không thấy, nhưng hợp đồng chưa chặn.
- **Tay cầm kéo giãn theo chiều dài.** `StyleB._limb` co giãn bắp tay, cẳng tay dọc chiều dài, giữ bề ngang: khi đã giữ súng, hệ số 0,62–1,50 tùy góc (góc 80° giãn 1,5); lúc đang rút có nhịp co còn 0,29. Đây là khớp tay, không phải khung; MB-13 đã bỏ kéo giãn bằng cách gập hai mảnh tay ở khuỷu.
- **Ngoài phạm vi:** vũ khí đeo lưng lật qua `scaled_local(1, carry_turn)` (sprite vũ khí, không phải thân); thân atlas cũ (số thân ngoài `BODY_SHEETS`) co không đều để khớp chiều cao, bỏ cùng MB-9.

**Hướng người dùng chốt (2026-12-10).** Bỏ cơ chế thở. Hoạt ảnh trong trận chỉ phân biệt còn sống hay đã hạ, giống nhau cho mọi nhân vật: mặc định vài giây có một động tác cho sinh động (lắc đầu, nháy mắt); trúng đòn thì khóc hoặc đau. Tham khảo DDTank 4.1 và gunny-online.

**Tham khảo DDTank 4.1** ([DDTank41 · `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924), client AS3 trong `Source Flash/src`; số khung tính ở 25 khung/giây):

| Hành vi | Mã nguồn | Cách làm |
| --- | --- | --- |
| Đứng yên | `ddt/view/character/GameCharacter.as` → `STAND`, `STAND_FRAME_1` | Vòng 90 khung (3,6 s), thân đứng một khung, không thở. Trong vòng: một lần lắc đầu (khung 6→9→6, 16 khung, 0,64 s) và hai lần nhắm mắt (khung 10, mỗi lần 6 khung, 0,24 s). Mỗi nhân vật bắt đầu ở chỉ số ngẫu nhiên (`_index = 90 * Math.random()`) nên không nháy cùng lúc |
| Trúng đòn | `game/objects/GamePlayer.as` → `__bloodChanged`; `GameCharacter.CRY` | Mỗi lần mất máu (còn sống) chạy `CRY`: 30 khung (1,2 s), ba khung khóc 16, 17, 18 luân phiên mỗi 2 khung; cánh chuyển `GAME_WING_CRY`. Không co giãn thân. Hết `CRY` quay về đứng (33% vào dáng thấp máu nếu đang thấp máu) |
| Thấp máu | `GameCharacter.STAND_LACK_HP`, `game/model/Player.as` | Dáng riêng: mặt cúi, hiệu ứng lặp; chen vào vòng đứng với xác suất 33% |
| Lắc đầu riêng | `GameCharacter.SHAKE` | 14 khung (0,56 s), cùng khung 6→9→6 của vòng đứng |
| Mỗi tầng đầu | `ddt/view/character/GameCharacterLoader.as` | Mặt trên, mặt, mặt dưới, thân là các lớp riêng; khung chọn theo chỉ số, nên khóc, nhắm mắt là ảnh vẽ sẵn, không biến dạng |

**Tham khảo gunny-online** ([Gunny Java · `65a65c7`](https://github.com/khang001108/gunny-online-main/tree/65a65c7c599a550249f15be5bfb136cac5163145)): `client/src/PhoneCanvas.java` → `drawUnitRaw` chỉ có khung đi và nhấp 1 px mỗi 6 khung; trúng đòn và buff dùng hiệu ứng nổ, chữ (`flashTicks`), không có mặt khóc hay nháy mắt. Bản J2ME quá thô để học hoạt ảnh mặt; chỉ xác nhận thân không thở.

**Khoảng cách với Skyline (khung B):**

| Hiện tại | DDTank | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Thở: giãn dọc thân, đầu 1,5% (thấp máu 2,25%, nhanh ×2) | Không thở | Bỏ | Cao: nguồn của co không đều |
| Trúng: ép dẹt tới 11% thân và đầu, trượt, giật đầu, chớp trắng, mặt `cry` chỉ trong 0,25–0,4 s | Mặt khóc 1,2 s, ba khung luân phiên, không biến dạng | Bỏ ép dẹt; kéo dài mặt khóc; thiếu khung khóc động | Cao |
| Nháy mắt mỗi 5,6 s (0,12 s) | Vòng 3,6 s: lắc đầu một lần, nhắm mắt hai lần | Thiếu lắc đầu khi đứng yên trên khung B (`head_rot` không tới `StyleB.draw_head`) | Vừa |
| Mặt `sad` khi thấp máu | Dáng thấp máu riêng | Người dùng chỉ muốn sống/hạ: bỏ `sad` | Thấp |

**Phương án A, người dùng chọn 2026-12-10 và đã làm.** Theo nhịp DDTank, dùng ảnh mặt có sẵn, không vẽ thêm khung khóc:

1. Bỏ thở ở mọi đường vẽ trong trận (atlas, đầu B, rig ghép lớp), bỏ nhịp thở thấp máu, mặt `sad` của đầu B và mặt `tired` của rig ghép lớp. Ảnh `face_side_sad.png` và mục `face_tired` trong `catalog.json` còn nằm trong repo nhưng không còn đường vẽ dùng.
2. Đứng yên: vòng 3,6 s lệch pha theo ghế; lắc đầu từ 0,6 s trong 0,64 s (hai nhịp, tối đa 0,1 rad quanh cổ), nháy mắt ở 2,36 s và 3,36 s, mỗi lần 0,24 s. Không lắc khi cầm vũ khí hoặc bị Băng.
3. Trúng đòn: giữ chớp trắng, trượt và giật đầu; mặt khóc 1,2 s, đầu run 7 nhịp/giây biên độ 0,035 rad tắt dần; bỏ ép dẹt ở khung nằm và hướng chính diện.
4. Kiểm: `avatar_layers` thêm `_check_idle_and_hit`, `_check_b_frame_aspect` (đo khung B qua `fit_probe` trong lúc vẽ thật; thử lại ép dẹt 5%/10% thì test báo lệch 0,1). Kịch bản chụp `tools/captures/sd11_dung_yen_trung_don.gd` thay `sd11_tho_va_trung_don.gd`.

Lắc đầu 0,06 rad (bản đầu) gần như không thấy ở cỡ trận nên tăng lên 0,1 rad. Hướng chính diện ở Phòng chờ, Trang bị chưa có vòng đứng yên; ngoài phạm vi trận.

### MB-18 · Tay ngắn theo tỉ lệ DDTank 4.1

Mở 2026-12-10, khi rà dáng cầm Boomerang (`captures/2026-12-10/vu-khi-boomerang/out/a1/doi-chieu-tay.png`). Người dùng thấy tay đang dài.

**DDTank 4.1 làm tay thế nào** (`DDTank41` `7fcb552`, `Source Flash/src`):

| Điểm | Mã nguồn | Cách làm |
| --- | --- | --- |
| Không có xương | `ddt/view/character/GameCharacter.as` → `initSizeAndPics` | Khung 114×95 px, lưới 3×13. Tay nằm sẵn trong từng khung của lớp áo |
| Vũ khí là một lớp ảnh | `ddt/view/character/GameCharacterLoader.as` → `initLayers` (slot 7 = `EquipType.ARM`, `gunBack` true); `ddt/manager/PathManager.as` → `solveGoodsPath` (`image/arm/<pic>/1/1/game.png`) | Mỗi vũ khí vẽ đủ lưới khung, khớp tay đã vẽ ở từng khung. Không có điểm gắn vào bàn tay |
| Hai bộ dáng cầm | `GameCharacter.as`: `SHOWGUN` 19–21, `SHOT` 22, 23, 26, 27; `SHOWTHROWS` 28–30, `THROWS` 31–35 | Súng và vật ném có dãy khung riêng |
| Hiệu ứng lúc bắn | `game/objects/GamePlayer.as` → `weaponMovie`; `GameCharacter.weaponX/weaponY` (`-w/2 - 5`, `-h + 12`); `ddt/manager/BallManager.as` → `createShootMovieMovie` | Đặt ở điểm cố định của khung, không theo tay |

**Tỉ lệ tay** (ước lượng trên [sprite nam](../../tham-chieu/sd-11/04-ddtank41-nhan-vat-nam-sprite.png) và [nữ](../../tham-chieu/sd-11/05-ddtank41-nhan-vat-nu-sprite.png), dáng đứng phóng ×4):

| Mục | DDTank 4.1 | Skyline B hiện tại |
| --- | --- | --- |
| Vai → nắm tay khi duỗi | Khoảng 0,35–0,4 chiều cao đầu | Bắp tay 9,3 + cẳng tay 12,0 px ở 960×540, khoảng 0,65 H (H = 33 px) |
| Hình tay | Gần như chỉ còn nắm tay tròn kiểu găng, cẳng tay rất ngắn, khó thấy khuỷu | Hai đoạn dài rõ, nắm tay nhỏ |
| Nắm tay | Khoảng 1/4 bề ngang đầu | Nhỏ hơn |
| Chỗ cầm | Ngang ngực hoặc dưới cằm, không lên ngang mặt | `HOLD_REACH` 20,5 từ vai, nâng 14° → 8°. Vũ khí to như Boomerang Pow che mặt |
| Dáng nằm | Hai nắm tay chống cằm | Tay vươn ra trước |

**Hướng đi (lúc mở, đã thay bằng P2 ở [quyết định cổng A](#quyết-định-cổng-a-2026-12-10)).** Giữ rig IK của MB-13 (vũ khí xoay quanh nắm tay, góc ngắm liên tục) và chỉ học tỉ lệ, chỗ cầm:

1. Tay khoảng 0,4 H tới nắm tay: bắp tay khoảng 0,18 H, cẳng tay khoảng 0,15 H. Nắm tay khoảng 0,22–0,25 H. Số chốt ở cổng A.
2. Nắm tay ngang ngực hoặc dưới cằm. Vũ khí không chồng vùng đầu (`zones/<khung>-đầu.png`) ở mọi góc 0–90°, cả hai hướng. **Nới 2026-12-11 cho vật ném và vũ khí lớn (người dùng):** che mặt được chấp nhận miễn tư thế cầm hợp lý; vẫn đo và ghi số px.
3. Hai bộ dáng như DDTank: súng (nắm thấp, ôm ngang) và vật ném (vung qua vai lúc ném, nắm sát người lúc nghỉ).

**Những gì phải đổi theo:**

| Phần | Đổi gì | Vì sao |
| --- | --- | --- |
| Luật trận | `MatchRules.HOLD_REACH`, `HOLD_ARM_DEGREES`, có thể `HOLD_SHOULDER` | Điểm phóng = nắm tay + vectơ chuôi → nòng (MB-13). Tay ngắn thì đầu nòng dời vào, đường đạn đổi. `match_rules_items`, `ui_smoke` phải cập nhật số |
| Tay áo mọi bộ | Mảnh bắp tay, cẳng tay trên `body_hold` (vùng `StyleB.UPPER_ARM`, `FOREARM`) của Phi công, Nhẫn Giả Gió và ma-nơ-canh `fit/body_hold.png` | Mọi áo dùng chung vùng cắt tay trên tờ cầm |
| Tay khi nằm | `_draw_prone_arm` (`battle_avatar.gd`, `avatar_rig.gd`) | Dùng cùng mảnh tay; xem có đổi sang dáng chống cằm không |
| Thân chính diện | `body_front` của từng bộ | Tay vẽ liền trong thân; kiểm ở cổng A, chỉ vẽ lại nếu lệch tỉ lệ mới |
| Vũ khí cầm tay (8 món) | `hold.muzzle_from_grip` trong `catalog.json` | Đo lại nếu chuôi đổi chỗ trong ảnh hoặc cỡ cầm đổi |
| Vũ khí ném cố định (6 món) | Không đổi luật (`MUZZLE_OFFSET`) | Chỉ đổi hình tay lúc ném |
| Mũ, tóc, kính, đầu | Không đổi | Ngoài phần tay |
| Brief đang chạy | MB-5, MB-7 (`captures/2026-12-10/mb5-bo-nam/`, `mb7-bo-nu/`), dáng cầm Boomerang | Dừng phần tay áo và dáng cầm tới khi MB-18 qua cổng A. Thân, quần, giày vẫn làm tiếp |

#### Quyết định cổng A (2026-12-10)

Concept: `captures/2026-12-10/mb18-tay-ngan/out/a/DUYET.md` (local). Tay ngắn đưa nắm tay về dưới cằm của thân nằm bò, nên vũ khí xoay đủ góc sẽ đi qua mặt: ở 78°, Pháo chồng 64 px, Lựu Đạn 103 px; đổi độ cao nắm tay (thử 101 mức) không đưa về 0. DDTank không gặp vì hình vũ khí không xoay theo góc: `GameLocalPlayer.__gunangleChanged` chỉ xoay kim `hand` của thước ngắm `TakeAimAsset`, vũ khí giữ dáng khung `SHOT`, `THROWS`.

Người dùng chọn (2026-12-10). Ban đầu chọn P1 (hình vũ khí dừng nghiêng ở 45°), sau khi so chi phí thì **đổi sang P2**:

1. **Tay T1**: vai → tâm nắm 0,45 H, bắp tay 0,20 H, cẳng tay 0,18 H, nắm tay 0,22 H, nắm dưới cằm.
2. **P2 · Dáng cầm cố định như DDTank.** Hình vũ khí không xoay theo góc ngắm. Mỗi vũ khí có một dáng cầm cố định trong một trong hai bộ dáng: súng (ôm ngang) và vật ném. Góc ngắm hiện bằng **thước ngắm cạnh nhân vật** (mới) và `angle_dial` ở HUD. Lý do: vũ khí mới chỉ cần kiểm một tư thế, mở rộng đỡ tốn.
3. **Luật**: điểm phóng là một điểm cố định cho mỗi vũ khí (đầu nòng ở dáng cố định), hướng bay theo góc ngắm. Bỏ `hold_fist`, `hold_muzzle` theo góc; gộp nhánh cầm tay với nhánh `launch: fixed`. Phần "vũ khí xoay quanh nắm tay theo góc" của MB-13 hết hiệu lực; test quét góc và số lực trúng trong `match_rules_items`, `ui_smoke` làm lại.
4. **Tay** có thể vẽ liền vào tờ thân cầm của từng áo (không ghép IK), chốt ở cổng A cùng số khung thêm cho dáng ném.
5. Tiêu chí 0 px chồng vùng đầu áp cho dáng cố định của từng vũ khí. Boomerang cầm ở đầu một cánh. **Từ 2026-12-11 tiêu chí này không còn bắt buộc** (người dùng: che mặt không sao, miễn tư thế cầm hợp lý); giữ số đo làm tham khảo. Xem [mẫu vũ khí](../skills/skyline-equipment-art/prompts/weapon.md#a1--chọn-dáng).
6. Dáng nằm chống cằm và nắm tay chính diện (0,14–0,15 H so với 0,22 H) chốt ở cổng A của P2.

Brief cổng A của P2: `captures/2026-12-10/mb18-tay-ngan/BRIEF-P2.md` (local).

#### Quyết định cổng A của P2 (2026-12-10)

Concept: `captures/2026-12-10/mb18-tay-ngan/out/a-p2/DUYET.md`, `DIEM-PHONG-P2.md`, `HUD-THUOC-NGAM.md` (local). Người dùng duyệt theo đề xuất:

1. **Độ nghiêng cố định của súng**: Pháo 0°; Lựu Đạn, Sấm Sét, Ống gió Mây 15°; Ống gió Đồng 25°, Đất nung 15°, Bạc 0°, Cuộn 15°. Chỗ cầm dời ra phần sau thân súng. Mọi dáng đạt 0 px chồng vùng đầu ở hai hướng, lưới 960 và ×4.
2. **Vật ném** giữ trước ngực. Boomerang Thường cầm đầu cánh, xoay 80°. **Boomerang Pow v1 khi cầm thu còn 0,632 H** (bản 0,79 H chồng đầu hoặc chạm sàn); hình khi bay giữ cỡ cũ. **Tivi Tủ Lạnh xách quai, nghiêng 80°.**
3. **Tay vẽ liền**: mỗi áo có hai khung thân cầm (súng và ném), không ghép mảnh tay. MB-5, MB-7 và ma-nơ-canh `fit/` theo hai khung này.
4. **Điểm phóng**: tám súng có điểm riêng ở đầu nòng của dáng cố định; sáu món `launch: fixed` giữ `(31, −17)`. Hướng bay theo góc ngắm.
5. **Thước ngắm**: cung có kim cạnh nhân vật, chỉ hiển thị; `angle_dial` ở dock vẫn là chỗ chỉnh. Kim vàng cam khi lượt mình, xanh nhạt khi xem đối thủ. Không thêm nhánh giảm chuyển động.
6. **Sửa ở cổng B**: thử dời chỗ cầm Pháo để đạt 8–10° mà vẫn 0 px (miệng nòng ở 0° chỉ cao 7,5 từ chân); phóng to vật ném khi cầm (Phi Tiêu ở 960 chỉ còn một vạch); bỏ mẩu tay thừa ở gáy trên tờ thân tay liền; ảnh nghiệm thu phải chụp từ Godot.

Brief cổng B: `captures/2026-12-10/mb18-tay-ngan/BRIEF-B.md` (local).

#### Cổng B vòng 1 và phạm vi (2026-12-10)

Nháp `captures/2026-12-10/mb18-tay-ngan/out/b/` (local), Claude chụp Godot 142 ảnh: vùng đầu 0 px ở 960/640 cho 16 món; hình vũ khí không đổi theo góc; thước 0 px che nhân vật. Còn lỗi: Ống gió Đất nung, Bạc chồng 2/1 px ở lưới ×4; điểm phóng Lựu Đạn lọt trong miệng 4 px (Sấm Sét 2 px); tay liền ghép từ hai mảnh cũ, còn đường nối vai.

Người dùng chọn (2026-12-10):

- **Phạm vi: làm xong 3 vũ khí đang hiển thị** (`Catalog.DEMO_WEAPONS`: Pháo, Lựu Đạn, Sấm Sét). **Cập nhật 2026-12-10: thêm hai Boomerang** (Thường, Pow v1) vào vòng 2; A2 cơ chế của Boomerang làm cùng đợt (`captures/2026-12-10/vu-khi-boomerang/BRIEF.md`). Boomerang chưa vào catalog nên cổng B là nháp ingame. **Chốt 2026-12-10: Boomerang vào `Catalog.DEMO_WEAPONS` khi tích hợp (sau hai cổng duyệt); không thêm `pow_crater`, hố Pow bằng hố thường.** **Bậc đặc biệt 145/145/145/25, nhận qua quay rương, không bán** (rương cụ thể và tỉ lệ rơi chốt khi tích hợp, xem [SD-18](sd-18-fortune-chest.md), [SD-17](sd-17-loot-box.md)). Vòng sửa: `captures/2026-12-10/mb18-tay-ngan/BRIEF-B2.md`.
- **Dáng nằm giữ vũ khí đeo lưng** như bản hiện tại.
- **Tạm hoãn** (giữ dữ liệu nháp vòng 1, làm tiếp khi món được mở lại): năm ống gió, Lu Gạch, Phi Tiêu, Tủ Thuốc, Túi Vũ Khí, Tivi Tủ Lạnh, Giỏ Đồ. Đã chốt cho lúc làm tiếp: Túi Vũ Khí, Giỏ Đồ, Tủ Thuốc cầm **hình món** (túi, giỏ, tủ thu nhỏ) thay vì viên đạn; Phi Tiêu giữ que ×1,5; Đất nung, Bạc dời chỗ cầm cho đạt 0 px ở ×4.

#### Cổng B vòng 2 (2026-12-10)

Nháp `captures/2026-12-10/mb18-tay-ngan/out/b2/` (local; Codex dựng, Claude chụp Godot bằng `tools/captures/sd11_mb18_p2_ingame.gd`). **Người dùng duyệt cổng B cho Pháo, Lựu Đạn, Sấm Sét.** Đo Godot 0 ca cần xem: vùng đầu 162 ca (960, 640, ×4), dáng cố định và lòng tay 162, thước chồng nhân vật 108, HUD 22, miệng nòng và đường bay 36 (15°/45°/78°, khoảng hở mép nòng ≤ 1,19 px), vũ khí lưng khi nằm 36. Tay vẽ liền hết đường nối vai. Ba món đều dùng khung súng; khung ném chưa lộ trong game.

Điểm phóng mới (hướng phải, lưới 960×540, tính từ chân): Pháo 9° (42,158; −10,316), Lựu Đạn 15° (41,222; −14,443), Sấm Sét 15° (35,659; −12,043).

Còn: **vòng 2b Boomerang** (task 7 của `BRIEF-B2.md`, Codex chưa làm), rồi tích hợp ba súng: luật điểm phóng, tờ thân cầm Phi công, Nhẫn Giả Gió và ma-nơ-canh `fit/`, thước ngắm HUD, test `avatar_layers`, `body_fit`, `match_rules_items`, `ui_smoke`.

#### Tích hợp ba súng (2026-12-10)

Nhánh `sd-11/mb18-tich-hop` (tách từ `sd-11/boomerang-mb18`). Người dùng bảo không cần chụp lại; kiểm bằng test và số đo của cổng B vòng 2.

| Phần | Thay đổi |
| --- | --- |
| Dữ liệu | `catalog.json`: Pháo, Lựu Đạn, Sấm Sét có `hold.pose` (`frame` "gun", `tilt` 9°/15°/15°, `fist`, `grip`, `bounds`) và `hold.launch_point`; bỏ `muzzle_from_grip` của ba món |
| Luật | `MatchRules.muzzle_offset(index, angle)` dùng `launch_point` khi có; năm ống gió còn `hold_muzzle` theo nắm tay (MB-13); món `launch: fixed` giữ `MUZZLE_OFFSET`. [Điểm phóng](../rules/ballistics.md#điểm-phóng) |
| Hình | `StyleB.HOLD_GUN_SHEETS`, `draw_hold_gun` với tờ thân `body_hold_gun*.png` và `body_ninja_hold_gun*.png` (tay vẽ liền) và ma-nơ-canh `fit/body_hold_gun*.png`; `BattleAvatar.fixed_pose()`, `_draw_fixed_hold` (thân P2 → súng → ngón); `StyleB` thêm bảng vẽ ở `style_b_art.gd` |
| HUD | `Arena._draw_aim_gauge`: cung 0–90° có kim và nhãn cạnh người ngắm, thay nét đứt từ nòng; giữ vạch Rải. [Thước ngắm](../design/hub-and-hud.md#thước-ngắm-cạnh-nhân-vật-mb-18) |
| Test | `avatar_layers` kiểm dáng cố định (nắm tay trên tay vẽ, phóng từ `launch_point`); `ui_smoke` đổi kỳ vọng Admin tính bắn từ 30°/0,46 sang 31°/0,48 vì điểm phóng Pháo mới; `body_fit`, `match_rules_items` đạt |

Kiểm lại 2026-12-10 trong worktree `../skyline-duel-mb18`: `ui_smoke`, `avatar_layers`, `body_fit`, `match_rules_items`, `admin_tools`, `character_level`, `combat_power`, `fortune_chest`, `gender_change`, `loot_box`, `room_state`, `wardrobe_gender` đạt. `combat_item_gallery` quá 200 giây khi chạy trong lượt kiểm này, chưa rõ lỗi hay chậm.

Còn mở:

- Chơi thử tay (dáng cầm, thước ngắm, lực trúng thẳng mới của Pháo).
- **Vòng 2b Boomerang** và A2 (Codex), tích hợp Boomerang vào `DEMO_WEAPONS`.
- Năm ống gió và các món tạm hoãn theo dáng cố định; khi đó bỏ `StyleB.UPPER_ARM`, `FOREARM`, `HOLD_*`, `MatchRules.hold_fist`, `hold_muzzle` và `muzzle_from_grip`.
- MB-5, MB-7: tay áo của mọi bộ nay làm theo hai khung thân cầm (súng, ném), không còn chặn.
- **Từ 2026-12-11, tay cầm chuyển sang [MB-19](#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn)**: thay tay vẽ liền trên tờ thân bằng lớp tay đè dùng chung theo cơ chế.

### MB-19 · Lớp tay đè theo cơ chế ném và bắn

**Mở 2026-12-11.** Vòng 2b Boomerang được chụp ngày 2026-12-11 và đạt mọi số đo trong `captures/2026-12-10/mb18-tay-ngan/out/b2/boomerang/`, với 0 ca lỗi ở bốn nhóm: vùng đầu, thước ngắm, dáng cố định, đường bay. Người dùng vẫn thấy tay dài và mảnh.

Quyết định của người dùng ngày 2026-12-11:

- Tay tách khỏi tờ thân thành **lớp tay đè** riêng trên avatar. Một bộ khung tay được dùng chung theo **cơ chế** cho mọi trang phục. Có hai cơ chế: **ném** và **bắn**. Cách này giúp làm hiệu ứng ném và bắn dễ hơn.
- Làm lại tay của sáu vũ khí trong **cùng một đợt**: Pháo, Lựu Đạn, Sấm Sét, Lu Gạch, Boomerang và Búa Minotaur.
  - Hình vũ khí, đạn, nổ và Pow của Boomerang và Minotaur **đã duyệt**. Hai món này chỉ làm lại cơ chế ném và tay ném.
- Phương án 1 của vòng 2b (vẽ dày tay) không vẽ lại trên tờ tay liền cũ. Số đo của phương án này dùng làm số đo cho lớp tay mới (bảng bên dưới).
- **Chỉ duyệt bản cuối.** Concept và nháp ingame làm liền nhau, Claude tự kiểm theo tiêu chí. Người dùng duyệt **một lần** ở bản nháp ingame cuối.
- **Cỡ thân** (chốt cùng ngày): avatar được co giãn theo trang phục trong một khoảng cố định. Trong trận, thân giữ một cỡ cố định: trang phục chủ yếu đổi màu, còn cơ chế và hoạt ảnh phần thân dưới dùng chung. Xem [luật cỡ thân](../design/body-size-chuan.md#avatar-co-giãn-trong-trận-cố-định-chốt-2026-12-11).
- Mẫu hiệu ứng: dùng **ném của Pháo** và **bắn của Sấm Sét**.

#### Đối chiếu DDTank 4.1 và Gunny Java

Nguồn: [DDTank41 `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924) và ảnh `tham-chieu/sd-11/04`, `05`, `06`, `10`. Ảnh cầm tay Gunny Java nằm trong `captures/gunny-vu-khi-tham-khao/` và không commit.

| Nguồn | Kết quả |
| --- | --- |
| `Source Flash/src/ddt/view/character/GameCharacter.as`, các hằng `PlayerAction` | Thân có dải khung riêng cho từng cơ chế. Bắn: `SHOWGUN [19,20,21,21,21]`, `SHOT [22,23,26,27]`, `STOPSHOT [23]`, `HIDEGUN [27]`. Ném: `SHOWTHROWS [28,29,30,30,30]`, `THROWS [31,32,33,34,35]`, `STOPTHROWS [34]`, `HIDETHROWS [35]`. `STAND` là khung nằm chống cằm. Mỗi khung thân rộng 114×95, xếp lưới 3×13 (`initSizeAndPics`) |
| `game/actions/PrepareShootAction.as:75`, `ShootBombAction.as:62-63` | Dải khung được chọn theo `BallInfo.ActionType`: giá trị 0 là ném, giá trị khác là bắn. Vũ khí là một movie riêng tạo bằng `BallManager.createShootMovieMovie`, chạy đồng bộ theo các nhãn `start`, `shot`, `end` (`GamePlayer.setWeaponMoiveActionSyc`) |
| `game/objects/GamePlayer.as:803-804`, `GameCharacter.weaponX/weaponY` | Movie vũ khí gắn vào **một mốc chung** của thân tại (−width/2 − 5, −height + 12), tức (−62, −83). Mốc này không đổi theo vũ khí |
| `Tank.Request/BallList.xml` với `bombconfig.xml` (`ActionType`) | **Ném:** Pháo 7015, Lu gạch 7019, Boomerang 7024, Búa Minotaure 7027, Phi tiêu 7017, Giỏ đồ 7020, Tủ thuốc 7021, TV 7023, Búa phá đá 7001. **Bắn:** Lựu đạn 7016, Sấm sét 7018, Túi vũ khí 7022, Tên nỏ 7002, AK-48 7003 |
| Ảnh `04`, `05`, đo trên lưới 5 px | Khung cầm: H (đỉnh sọ đến cằm) khoảng 35 px. Nắm tay rộng 10–11 px (khoảng 0,30 H). Từ vai đến tâm nắm khoảng 12 px (0,35 H). Cẳng tay dày 4–5 px (0,13 H). Khung ném: tay trước duỗi khoảng 0,38 H, tay sau co nắm lên ngang má. Nam và nữ dùng cùng khung tay, chỉ khác đầu, tóc và áo. Vệt xanh ở hàng 1 là nước mắt (`CRY`), không phải hiệu ứng ném |
| Gunny Java, ảnh `cam-tay.png` | Ảnh cầm chỉ có vũ khí, không có tay. Vũ khí ném có 4 khung, vũ khí bắn có 100 khung theo góc. Tay thuộc về thân |

Kết luận:

- Cả hai game đều để tay theo cơ chế và tách vũ khí thành một lớp gắn vào một mốc.
- Skyline đi xa hơn: tách luôn tay khỏi thân. Như vậy một bộ khung tay dùng được cho mọi trang phục, không phải vẽ lại tay cho từng bộ như ở MB-18.

#### Lớp và thứ tự vẽ

1. **Tay xa**, lấy theo khung của cơ chế. Lớp này nằm dưới thân, chỉ phần nắm thò ra trước ngực.
2. **Thân B không tay.** Tờ thân cầm hiện có bỏ phần tay. Riêng khung nằm chống cằm giữ nguyên.
3. **Vũ khí.** Dùng sprite đã duyệt, đặt `grip` của vũ khí vào mốc nắm của khung. Vũ khí không xoay theo góc ngắm, giữ như P2.
4. **Tay gần**, gồm tay áo và nắm tay.
5. **Ngón gần** ôm chuôi, một lớp mỏng.

Đầu giữ thứ tự vẽ như hiện tại.

Màu tay áo:

- Vẽ tay áo bằng thang xám chuẩn, rồi tô theo bảng ba màu (nền, bóng, viền) do từng trang phục khai báo.
- Nắm tay lấy màu da của đầu. Găng tay tô theo bảng màu riêng nếu trang phục có găng.
- Ma-nơ-canh dùng bảng xám.

#### Vị trí và kích thước

Hợp đồng pixel (canvas, mốc từng khung, ma-nơ-canh, tay mẫu, bộ kiểm `fit_check`) nằm ở [hợp đồng lớp tay](../design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19). Bảng dưới là phần tóm tắt.

H = 33 px ở lưới 960×540. Tọa độ tính từ chân, nhân vật quay phải. Vai gần giữ ở (3,5; −5,75).

| Mốc | T1 (MB-18) | DDTank đo | MB-19 |
| --- | --- | --- | --- |
| Vai đến tâm nắm, khi cầm | 0,45 H | 0,35 H | **0,35 H** (11,6 px) |
| Đường kính nắm | 0,22 H | 0,30 H | **0,28–0,30 H** (9,2–9,9 px, còn 6,1–6,6 px ở 640×360) |
| Độ dày cẳng tay và tay áo | mảnh | 0,13 H | **0,14 H** (4,6 px) |
| Tay trước khi nhả (ném) | — | 0,38 H | **0,40 H** |
| Tay sau khi lấy đà (ném) | — | nắm ngang má | tâm nắm ngang má, lùi sau vai 0,10 H |

Tâm nắm cầm đề xuất:

- Bắn: khoảng (15,0; −5,1).
- Ném: khoảng (14,9; −7,6).

Hai điểm này giữ hướng của T1 và rút tầm với từ 0,45 H xuống 0,35 H. Đo lại trên concept.

Điểm phóng:

- **Bắn:** đầu nòng của từng súng (`hold.launch_point`). Phải tính lại vì nắm lùi khoảng 3,3 px.
- **Ném:** một mốc chung cho mọi vũ khí ném, đặt tại nắm trước ở khung nhả. Mốc này thay cho (31; −17).

Khi tích hợp, cập nhật [điểm phóng](../rules/ballistics.md#điểm-phóng) và kỳ vọng Admin tính bắn trong `ui_smoke`.

#### Dải khung theo cơ chế

Thời lượng giữ theo bảng `BattleAvatar.MOTION` (rút, nhả, thu) và chia lại cho từng khung. Vũ khí không có số riêng dùng số của mẫu cùng cơ chế.

**Bắn (mẫu Sấm Sét: rút 0,18 s, nhả 0,09 s, thu 0,18 s):**

| Khung | DDTank | Tay | Vũ khí và hiệu ứng | Thời lượng |
| --- | --- | --- | --- | --- |
| Rút | `SHOWGUN` 19, 20, 21 | Hai nắm rời cằm, đưa ra trước ngực. Nắm gần tới mốc cầm | Từ lưng ra tay (giữ cách di chuyển `travel` hiện có) | 0,18 s |
| Ngắm | 21 | Đứng yên | Dáng cố định, thước cung cạnh nhân vật | khi tích lực |
| Bắn 1 | `SHOT` 22 | Nắm và súng giật lùi 0,06 H theo trục nòng | Chớp nòng tại `launch_point`: tia điện trắng-xanh, 2 khung. Pow có 3 tia | 0,09 s |
| Giữ khi đạn bay | `STOPSHOT` 23 | Nắm trở lại một nửa độ giật | Chớp tàn | đến khi hết đạn bay |
| Thu | 26, 27, `HIDEGUN` 27 | Về chống cằm | Về lưng | 0,18 s |

Lựu Đạn và Túi Vũ Khí dùng cùng dải này, chỉ đổi chớp nòng.

**Ném (mẫu Pháo: rút 0,23 s, nhả 0,13 s, thu 0,25 s):**

| Khung | DDTank | Tay | Vũ khí và hiệu ứng | Thời lượng |
| --- | --- | --- | --- | --- |
| Rút | `SHOWTHROWS` 28, 29, 30 | Nắm gần đưa vật ra trước ngực | Vật từ lưng ra tay | 0,23 s |
| Ngắm | 30 | Đứng yên | Vật cầm trước ngực | khi tích lực |
| Lấy đà | `THROWS` 31, 32 | Nắm gần lùi lên ngang má, sau vai. Tay xa đẩy ra trước để giữ thăng bằng | Vật đi theo nắm, xoay ngược 30–60° | 0,05 s |
| Nhả | 33 | Nắm gần vung ra trước, duỗi 0,40 H | Vệt vung: 3 nét cung trắng mờ trong 2 khung. Đạn sinh tại mốc ném. Nếu đạn chính là vật (Pháo, Lu Gạch, Boomerang, Minotaur) thì vật trên tay ẩn đi | 0,08 s |
| Theo đà | `STOPTHROWS` 34 | Tay duỗi rồi hạ dần | Tay không | đến khi hết đạn bay |
| Thu | `HIDETHROWS` 35 | Về chống cằm | Vật hiện lại ở lưng | 0,25 s |

**Nhịp ra đạn N1** (người dùng chốt 2026-12-11, khi bàn đường tay xoay của Lu Gạch theo gunny-online): hai khung lấy đà chạy ở **cuối lúc tích lực**, trước khi thả. Khi thả, tay vào khung nhả và đạn sinh **ngay**, giữ `MatchRules.fire` không trễ và không đổi đồng bộ mạng. Không theo gunny-online (thả xong lấy đà 200 ms rồi mới ra đạn). Lu Gạch gắn vào dải ném này sau khi MB-19 qua cổng B: chỉ thêm `grip` và góc xoay của viên gạch theo từng khung. So sánh ba game ở [vũ khí Gunny](../design/vu-khi-gunny.md#nhịp-bắn-và-ném-sấm-sét-lu-gạch-tra-2026-12-11).

Pow của vũ khí ném thêm quầng sáng ở nắm trong khung lấy đà. Nhịp riêng đã duyệt của Boomerang (bung cánh) và Minotaur (giơ búa, chém tím) được gắn vào khung lấy đà và khung nhả, không thêm khung tay mới.

#### Phạm vi, dữ liệu và phần bỏ

- **Đợt này:**
  - Pháo đổi từ khung `gun` sang **ném**, theo `ActionType` 0 của DDTank. Cảm giác bắn của Pháo đổi, nên phải ghi vào luật.
  - Lựu Đạn và Sấm Sét: **bắn**.
  - Lu Gạch, Boomerang và Minotaur: **ném**.
- **Tạm hoãn:** năm ống gió, Phi Tiêu, Tủ Thuốc, Túi Vũ Khí, Tivi Tủ Lạnh, Giỏ Đồ. Khi làm, các món này nhận dải khung theo `ActionType` trong bảng đối chiếu.
- **Dữ liệu:**
  - `hold.pose.frame` được thay bằng `hold.action` (`"shot"` hoặc `"throw"`).
  - Giữ `grip`, `tilt` và `launch_point` cho súng.
  - Vũ khí ném dùng mốc chung của khung nhả.
  - Bảng màu tay áo khai báo theo trang phục.
- **Bỏ cùng đợt** ([quy trình thay giao diện](../workflow/ui-refactor.md)):
  - Tờ thân: `body_hold_gun*.png`, `body_ninja_hold_gun*.png` và ma-nơ-canh `fit/body_hold_gun*`.
  - Code: `StyleB.HOLD_GUN_SHEETS`, `HOLD_GUN_RECT`, `draw_hold_gun`.
  - Khung ném nháp `out/b2/sprite/*-throw*` và kịch bản chụp, test gắn với tay liền.

#### Tiêu chí nghiệm thu

- Một bộ khung tay dùng cho ma-nơ-canh, Phi công, Nhẫn Giả Gió, cả nam và nữ. Tay áo đổi màu theo bảng của từng bộ.
- Số đo nằm trong ±0,02 H so với bảng. Nắm rộng ít nhất 6 px ở 640×360.
- Dáng ngắm không đổi giữa các góc 15°, 45° và 78° (0 px khác biệt). Lòng tay chạm chuôi ở cả sáu vũ khí.
- Đường bay không cắt vũ khí sau điểm phóng và không chạm sàn trong 20 bước. Thước ngắm chồng nhân vật 0 px. Vùng đầu chỉ ghi số để tham khảo.
- Có tờ nhịp và ảnh động của hai mẫu Pháo và Sấm Sét. Có ảnh Godot đủ các khung của hai cơ chế ở 960 và 640, hai hướng, cả nam và nữ.
- `avatar_layers`, `body_fit`, `match_rules_items`, `ui_smoke` đạt.

Brief: [`captures/2026-12-11/mb19-tay-de/BRIEF.md`](../../captures/2026-12-11/mb19-tay-de/BRIEF.md).

### MB-10 · Rà trang phục cũ trên model B

Rà 2026-12-10. Kịch bản `tools/captures/sd11_ra_trang_phuc_cu.gd` vẽ mỗi áo lẻ và bộ nam cạnh Phi công B ở bốn khung: nằm, bò, cầm Pháo 45°, chính diện. Tóc `hair_short`, không mũ (Set vẫn đội đầu của `SET_HEADS`). Ảnh: `captures/mb10/truoc/sd11-ra-trang-phuc-cu-tren-b.png` (món đi đường B) và `-ngoai-b.png` (món rơi về rig ghép lớp). Độ dài đo bằng mũi giày sau so với Phi công ở cỡ ×1,6.

**Món nào vẽ bằng thân nào.** Áo lẻ không có thân riêng mà mượn thân của một Set qua `ProfileArt.KITS` (đường B) hoặc `Catalog.ARMOR_KITS` (quần, giày đi kèm). Vẽ lại thân của Set là áo lẻ dùng chung thân đó cũng được thay theo.

| Món | Thân, đường vẽ | Mặc được | Cổ, cổ áo | Vai, tay áo | Chân, độ dài | Kết luận |
| --- | --- | --- | --- | --- | --- | --- |
| Áo Phi công, Set Phi công | Thân 0, tờ B | Có | Đạt | Đạt | Chuẩn | **Giữ** |
| Set Nhẫn Giả Gió | Thân 3, tờ B | Có | Đạt | Đạt | Đạt | **Giữ** |
| Áo Chỉ huy, Set Thuyền trưởng (ẩn) | Thân 1, atlas co về B | Áo có, Set ẩn | Đạt: đầu B che cổ áo | Tay áo che cổ tay; tay cầm vẽ bằng `ProfileArt.draw_arm`, còn kéo giãn (L1) | Dài hơn Phi công 6,6 đơn vị khi nằm, 9 khi bò, 24 khi cầm (thân cầm dài khoảng 1,5 lần); nét mảnh, nhiều chi tiết hơn tờ B | **Vẽ lại**: tờ `body_captain_{ground,hold,front}`, theo brief MB-5 |
| Áo Dã ngoại, Set Trinh sát (ẩn) | Thân 2, atlas co về B | Áo có, Set ẩn | Đạt | Như thân 1 | Như thân 1 | **Vẽ lại**: tờ `body_scout_*`, theo brief MB-5 |
| Bưu tá Mây · Nam | Rig ghép lớp, tỷ lệ ngang cũ | Không (`SETS` không có) | Đầu cũ nhỏ, mũ cắt một đường ngang qua trán | Tay cầm lệch khỏi chuôi | Thân dẹt kiểu atlas cũ | **Vẽ lại** (MB-5) |
| Thợ máy · Nam | Như Bưu tá Mây | Không | Như Bưu tá Mây | Như Bưu tá Mây | Như Bưu tá Mây | **Vẽ lại** (MB-5) |
| Áo Giáp vai | Rig ghép lớp, chỉ có áo; quần, giày mượn bộ Thuyền trưởng | Không, đã ngừng dùng | Chính diện không có cổ, tóc mặc định trùm vai | Khi cầm, miếng vai và tay áo trôi khỏi thân, chồng lên mặt | Chỉ có thân trên | **Để ngừng dùng** (người dùng chọn 2026-12-10) |
| Áo Chần xanh | Như Giáp vai; quần, giày mượn bộ Thợ máy | Không, đã ngừng dùng | Như Giáp vai | Tay áo trôi khỏi thân khi cầm | Như Giáp vai | **Để ngừng dùng** (người dùng chọn 2026-12-10) |
| Năm bộ nữ | Atlas nữ cũ | Không (chưa có hình B) | — | — | — | **Vẽ lại** theo MB-6, MB-7 |

Không món nào ở mức **chỉnh** (chỉ sửa tọa độ). Đã cân nhắc cắt khung nằm và chính diện của thân 1, 2 từ atlas sang tờ B bằng `pack_body_sheet.py`, chỉ vẽ lại khung cầm, rồi bỏ: khung cầm dài 1,5 lần nên vẫn phải vẽ lại; ba khung lấy từ hai nguồn sẽ lệch nét và màu; MB-9 xóa atlas nên đằng nào cũng mất nguồn.

**Brief.** Bốn bộ nam đã có brief MB-5 ở `captures/2026-12-10/mb5-bo-nam/BRIEF.md`, thứ tự Bưu tá Mây, Thợ máy, Thuyền trưởng, Trinh sát. Brief cần thêm một ý: tờ thân Thuyền trưởng cũng là thân của Áo Chỉ huy, tờ Trinh sát cũng là thân của Áo Dã ngoại, nên ảnh `-ghep.png` phải có thêm hai áo lẻ này (đầu thường, không mũ Set) và `KITS` trỏ sang tờ mới khi tích hợp. Giáp vai và Chần xanh chưa có trong brief nào.

**Áo Giáp vai, Áo Chần xanh: để ngừng dùng (người dùng chọn 2026-12-10).** Cả hai đã ngừng dùng: `Catalog.can_equip` trả `false` vì không có trong `KITS`, Túi và Cửa hàng ẩn đi dù hồ sơ còn giữ (`ui_smoke` kiểm "The bag hides retired clothing"). Món vẫn còn trong `catalog.json` (`stat_gear`) và vùng cắt trong atlas áo. Hai hướng:

1. **Vẽ lại** thành áo lẻ trên thân B: mỗi áo cần thân riêng ba tờ như một Set (áo thay trọn thân), quần, giày giữ của bộ đang mượn. Thêm hai mục vào brief MB-5 sau Trinh sát, rồi bỏ khỏi danh sách ngừng dùng.
2. **Để ngừng dùng**: giữ như hiện nay; MB-9 xóa vùng cắt atlas và mục `art` của hai áo, giữ mục món để hồ sơ cũ không lỗi.

Người dùng chọn hướng 2: thân B đã có ba áo lẻ (Phi công, Chỉ huy, Dã ngoại), không cần thêm hai thân riêng.

### MB-11 · Phân biệt trang phục theo giới tính

**Đã thay 2026-12-18 (SD-11 · MB-22):** bỏ khóa giới. Món, kể cả Set, mang `designed_for` (`male`, `female` hoặc không ghi) chỉ để ghi chú, không chặn mặc. Túi và Cửa hàng hiện dòng "Thiết kế cho nam · nữ mặc được" khi món vẽ cho giới kia (`Catalog.cross_wear_note`). `Catalog.gender`, `Catalog.fits` và khóa nút Mặc đã xóa. [Quyết định](../design/chibi-v2.md#quyết-định-đã-chốt)

Rà và làm 2026-12-10. Người dùng chọn giao diện như DDTank.

**Hiện trạng code trước MB-11.**

- Hồ sơ lưu `frame` trong loadout (`Profile._set_loadout`, kiểm `Wardrobe.MODELS`).
- `Catalog.playable_loadout` và `fitting_look` luôn ghi đè `frame = "male"`, nên hiện chưa ai chơi được nhân vật nữ.
- Mọi bộ nữ có `can_equip` false (không nằm trong `ProfileArt.SETS`), Túi và Cửa hàng ẩn chúng như đồ ngừng dùng.
- Giới của món chỉ suy ra từ ID (`Wardrobe.model()` đọc chữ `female` trong tên Set).
- Mặc một Set ở Túi tự đổi `frame` theo Set (`ui/equipment.gd`, nhánh `kit`).

**Tham khảo.**

- **DDTank 4.1** (`DDTank41` `7fcb552`):
  - Mỗi món có `NeedSex`: 0 dùng chung, 1 nam, 2 nữ.
  - Túi vẫn hiện đồ sai giới. Bấm mặc thì báo lỗi và không mặc (`bagAndInfo/bag/BagView.as`, kiểm `NeedSex != 0 && NeedSex != sex`; `ddt/data/player/SelfInfo.as`).
  - Cửa hàng hiện mọi món, có nút chọn giới cho model thử đồ (`shop/view/ShopRightView.as` `_genderGroup`). Bấm vào món khác giới thì model thử tự đổi giới (`itemClick` → `setCurrentSex`).
  - Phần thưởng sự kiện bỏ qua món sai giới (`Game.Server/GamePlayer.cs`, `SendEventLiveRewards`).
  - Đổi giới bằng thẻ (`ChangeSexHandler.cs`, vật phẩm 11569).
- **MapleStory** ([tin bù món khóa giới](https://maplestory.nexon.net/news/68891/ssb-gender-locked-item-issue-update), [bộ lọc Nam/Nữ/Chung của meowdb](https://meowdb.com/msclassic/item-db/cosmetic?subtype=Cash+Cape)):
  - Có món khóa giới. Gói nào mặc được cả hai giới thì ghi rõ trong tin.
  - Người chơi bị nhầm khi nhãn không rõ, nên Nexon phải bù.
- **The Sims 4** ([hướng dẫn EA](https://help.ea.com/en/articles/the-sims/the-sims-4/gender-romance-attraction-guide/)): kho đồ lọc theo giới làm mặc định, người chơi bỏ bộ lọc để xem tất cả.

| Hiện tại | Tham khảo | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Giới đoán từ ID | Trường `NeedSex` riêng | Thiếu dữ liệu; Set mới đặt tên sai là mặc sai | Cao |
| Mặc Set tự đổi giới nhân vật | Giới chỉ đổi bằng thẻ, không đổi khi mặc | Mặc đồ không được phép đổi giới (MB-12 mới đổi) | Cao |
| Đồ sai giới ẩn khỏi Túi như đồ ngừng dùng | Túi hiện, khóa nút mặc, nói lý do | Người chơi tưởng mất đồ đã mua | Vừa |
| Cửa hàng ẩn món không mặc được | DDTank hiện tất cả, đổi model thử; Sims lọc mặc định | Chưa có nhãn giới, chưa có bộ lọc | Vừa |

**Dữ liệu và luật (đã làm).**

1. **Trường `gender`** trong `catalog.json`: `"male"`, `"female"`, hoặc không ghi nghĩa là dùng chung (như `NeedSex` 0).
   - Chỉ Set ghi giới, vì Set che cả đầu bằng tóc của giới đó (`SET_HEADS`). Món lẻ của Set (`piece_<set>_<slot>`) dùng chung: Áo Phi công mượn quần, giày của Set nên món lẻ không được khóa giới.
   - Áo lẻ, mũ, kính, tóc, vũ khí mặc định dùng chung, theo phương án A: một thân B, khác đầu.
2. **Luật mặc.** `Catalog.fits(id, frame)`. `playable_loadout` bỏ món không hợp `frame` (món vẫn còn trong hồ sơ). `Profile._set_loadout` từ chối loadout có món sai giới, vì loadout đó khác `playable_loadout`.
3. **Mặc đồ không đổi giới.** Bỏ dòng tự gán `frame` khi mặc Set. Chỉ MB-12 được đổi `frame`.
4. **Đổi giới (quyết định cho MB-12).** Món đang mặc mà sai giới thì tự tháo, vẫn nằm trong Túi, như DDTank. Không hoàn tiền, không xóa.
5. **Hồ sơ cũ.** Không cần đổi phiên bản tệp: `frame` đã có, món sai giới chỉ rơi khỏi loadout khi đọc.
6. **Giới chơi được.** `Catalog.frame()` chỉ trả giới có trong `Catalog.PLAYABLE_FRAMES`, giới khác về nam. MB-6 đã thêm `female` (2026-12-10).

**Giao diện (người dùng chọn phương án như DDTank, 2026-12-10).**

- **Túi** (đã làm): vẫn hiện Set của giới kia, dòng loại ghi "· Nam" hoặc "· Nữ" lấy từ `Catalog.GENDER_NAMES`; nút Mặc Set khóa, dòng trạng thái và chú thích thẻ ghi "Chỉ nhân vật nam mặc được." (hoặc nữ); bấm hay chuột phải cũng không mặc. Set đang mặc vẫn tháo được.
- **Cửa hàng**: hiện mọi món như cũ, dòng loại lấy giới từ dữ liệu ("Set nam", "Set nữ"); mua được món khác giới. **Còn làm (MB-6 đã có đầu nữ):** nút Nam/Nữ cho model thử và tự đổi model khi bấm món khác giới (`ShopRightView._genderGroup`, `itemClick`), Hiện bộ nữ vẫn ẩn vì chưa có hình B (`can_equip`), nên chưa có món khác giới nào hiện ra.
- Áo lẻ, món lẻ của Set, mũ, kính, tóc, vũ khí dùng chung. Váy, nơ hay phụ kiện riêng giới về sau chỉ cần ghi `gender` trong `catalog.json`.

**Kiểm.** `tests/wardrobe_gender.gd` (mới): mọi Set khai đúng giới, món lẻ và món khác dùng chung, `fits`, `frame` ép nam khi chưa có đầu nữ, `playable_loadout` bỏ Set sai giới và giữ áo, tóc dùng chung khi bật `female`, `_set_loadout` từ chối Set sai giới. `ui_smoke` thêm kiểm Túi với model nữ: Set nam vẫn hiện, có nhãn, nút khóa, bấm không mặc. `avatar_layers`, `body_fit`, `loot_box`, `fortune_chest`, `combat_power`, `admin_tools`, `character_level`, `room_state`, `match_rules_items` đạt. `catalog_revision` 15 → 16. Chưa chụp render: chưa có món khác giới hiện được ở Túi nếu không bật `female` bằng test.

### MB-12 · Đổi giới tính bằng thẻ

**Sửa 2026-12-18:** món nào cũng mặc được ở cả hai giới, nên thẻ chỉ còn tháo tóc khi đổi sang nữ (để hiện tóc nữ mặc định T1). Set giữ nguyên trên người.

Người dùng chọn 2026-12-10: **Thẻ đổi giới** như DDTank, trả bằng **Xu thật** (`premium`).

**Tham khảo.**

| Nguồn | Cách làm | Áp dụng |
| --- | --- | --- |
| DDTank 4.1 (pnkl1999/DDTank41 @7fcb552): `Game.Server/Packets/Client/ChangeSexHandler.cs`, `Source Flash/src/bagAndInfo/bag/BagView.as` → `startupChangeSex` | Thẻ 11569 trong Túi; dùng thẻ mở hộp "Bạn muốn chuyển giới? Chuyển xong sẽ hủy quan hệ vợ chồng"; server đảo `Sex` (`SP_Users_ChangSexByCard`) rồi trừ 1 thẻ; báo "Chuyển giới thành công, hãy đăng nhập lại" | Học luồng thẻ trong Túi, hộp xác nhận, trừ thẻ cùng lúc đổi giới. Không bắt đăng nhập lại. Chưa tra giá bán của thẻ (dữ liệu shop nén zlib) |
| [MapleSEA Gender Change Coupon](https://maplesea.com/news/view/GenderChangeCoupon/) | Bán ở Cash Shop; phải tự tháo đồ khóa giới trước; tóc và mặt về mặc định; đổi lại không giới hạn | Không bắt tự tháo (MB-11 tự tháo giúp), nhưng hộp xác nhận nói trước món nào sẽ tháo. Sang nữ thì tóc về mặc định T1 như Maple (người dùng chốt 2026-12-10); sang nam giữ tóc |
| Lost Ark ([dexerto](https://www.dexerto.com/lost-ark/can-you-change-your-class-gender-in-lost-ark-1749188/)) | Không cho đổi giới; đổi ngoại hình tốn vé | Đổi giới là dịch vụ trả phí |

**Luật** (`equipment/gender_change.gd`, không phụ thuộc giao diện).

1. Thẻ `card_gender` là món xếp chồng trong `profile.stones` (`Stones.CARDS`), như hòm và chìa: giỏ hàng, kiểm hồ sơ, sổ cái dùng chung đường cũ.
2. `problem()`: chưa có giới thứ hai trong `PLAYABLE_FRAMES` thì "Chưa mở đổi giới tính."; không có thẻ thì "Cần 1 Thẻ đổi giới.".
3. `use(to)` ghi một lần: mọi loadout đổi `frame` sang `to`, gỡ ô có món sai giới (Set về Túi, `set_overlay` tắt); sang nữ thì gỡ cả ô tóc (tóc về Túi, ô trống đội T1), trừ 1 thẻ (hết thẻ thì xóa chồng), ghi sổ cái `gender_change` kèm `from`, `to`, `removed`, `stones`. `to` là giới người chơi đã xác nhận: hồ sơ đổi trong lúc đó thì từ chối, không trừ thẻ.
4. Cửa hàng chỉ bán thẻ (`Shop._sellable`) và chỉ hiện chip "Thẻ" khi có giới thứ hai. Giá trong `catalog.json` `offers`: 100 `premium`. `catalog_revision` 16 → 17.

**Giao diện.**

- **Túi, mục Đạo cụ:** thẻ hiện ở Tất cả, loại "Thẻ", nút "Dùng thẻ". Khi chỉ có một giới chơi được (trước MB-6), nút khóa, dòng trạng thái "Chưa mở đổi giới tính.".
- **Hộp xác nhận "Đổi giới tính":** "Dùng 1 Thẻ đổi giới để đổi nhân vật từ nam sang nữ?", rồi "Tự tháo về Túi: …" (hoặc "Đồ đang mặc đều giữ nguyên."), rồi "Đổi lại cần thêm 1 thẻ.". Nút "Đổi giới" và "Hủy". Hộp riêng, không dùng chung hộp gia hạn.
- **Sau khi đổi:** dòng trạng thái "Đã đổi sang nhân vật nữ. Đã tháo 1 món về Túi.".
- **Cửa hàng:** chip "Thẻ" trong Đạo cụ, mua xong báo "Thẻ đổi giới nằm trong Túi, mục Đạo cụ.".
- Chưa làm: icon thẻ riêng (đang là ô đá màu tím hồng), bộ lọc "Thẻ" trong Túi (thẻ chỉ có ở Tất cả). Hộp xác nhận dùng giao diện mặc định của Godot như hộp gia hạn.

**Kiểm.** `tests/gender_change.gd` (mới): khóa bán và dùng trước MB-6, giá 100 Xu, liệt kê Set sẽ tháo, từ chối xác nhận cũ mà không trừ thẻ, đổi giới tháo Set nhưng giữ trong Túi và giữ tóc, xóa chồng thẻ rỗng, biên nhận, hồ sơ đọc lại được, đổi lại cần thẻ thứ hai. `ui_smoke` thêm: thẻ trong Túi khóa trước MB-6, Cửa hàng ẩn chip "Thẻ", bật `female` thì hộp xác nhận nêu Set Phi công, xác nhận thì đổi giới và báo đúng. `wardrobe_gender`, `loot_box`, `fortune_chest`, `admin_tools`, `combat_power`, `character_level`, `avatar_layers`, `body_fit` đạt. Ảnh kiểm: `captures/2026-12-10/mb12-the-doi-gioi/` (kịch bản `tools/captures/sd11_the_doi_gioi.gd`).

### MB-20 · Đồng bộ độ nét lớp hình trong trận

Mở 2026-12-11. Người dùng thấy độ nét nhân vật và vật phẩm không đều: có nhân vật nét, có nhân vật mờ. Nguyên nhân chính: mọi canvas vẽ với `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`, nhưng 41 ảnh PNG trong `art/equipment` và `art/items` nhập không có mipmap (Godot mặc định tắt). Các ảnh này bị thu nhỏ mạnh trong trận nên răng cưa, cạnh các lớp đã bật mipmap thì mềm. Gồm thân Nhẫn Giả Gió, khung cầm MB-18, mũ Thuyền trưởng, Bưu tá, Tù trưởng, NY, tóc ninja, vũ khí, icon và 5 icon đạo cụ 1254 px. Nguyên nhân phụ: mật độ texel mỗi đơn vị khác nhau giữa các lớp (đầu profile thu khoảng 3,5 lần thân; icon 1254 px so với 192 px cùng hiện 19 px), và độ dày viền tính theo pixel ảnh gốc.

**Bước 1 (xong 2026-12-11, nhánh `sd-11/mb20-mipmap`).** Bật `mipmaps/generate=true` cho 41 tệp `.import`, không đổi pixel. Test `tests/art_import.gd` chặn PNG mới tắt mipmap. Quy chuẩn ghi ở [quy trình trang bị](../workflow/asset-requests.md). Ảnh trước/sau: `captures/2026-12-11/mb20-do-net/` (`tools/captures/sd11_mb20_do_net.gd`, canvas 960×540 trên cửa sổ 1920×1080).

Tiêu chí nghiệm thu bước 1: mọi PNG trong `art/equipment`, `art/items` có mipmap; `art_import`, `avatar_layers`, `body_fit`, `ui_smoke` đạt; người dùng duyệt ảnh so sánh.

**Bước 2 (xong 2026-12-11, nhánh `sd-11/mb20-mu-scale2`).** Đo bằng `tools/captures/sd11_mb20_do_texel.gd` (shader dò `dFdx` của texel trên canvas, ghi `texel.json`): ở 1080p, đầu, tóc, kính, mũ Phi công cùng 5,5 texel mỗi pixel màn hình trong trận và 1,81 ở Túi; thân, vũ khí 4,3–5,4. Chỉ 4 mũ Bưu tá, Thuyền trưởng, Tù trưởng, NY lệch: tích hợp với `scale: 1` trong `layers.json` nên dày gấp đôi (11,1 và 3,62). Thử thu nhỏ trước bằng Lanczos: ở mức khoảng 5 không khác mipmap, chỉ có lợi khi trên 10, nên không đụng thân, vũ khí, atlas cũ. Giảm nửa 8 ảnh mũ bằng `halve()` của `tools/align_to_mannequin.py`, đổi 4 mục sang `scale: 2`, đổi vùng icon và Style A của `hat_cloud_cap`, `hat_chieftain` trong `catalog.json`. Sau sửa mũ nghiêng 5,54, mũ chính diện 1,81, bằng đầu; khung bao nhân vật trước/sau trùng từng pixel. Ảnh: `captures/2026-12-11/mb20-mu/` (`tools/captures/sd11_mb20_mu.gd`). Cùng đợt bật mipmap cho 25 ảnh Lu Gạch, Búa Minotaur vào `main` sau bước 1.

Quy chuẩn: lớp đầu Model B (tóc, mũ, kính) crop bằng `tools/align_to_mannequin.py crop --scale 2`; `scale: 1` trong `layers.json` là sai chuẩn.

**Bước 3 (xong 2026-12-11, nhánh `sd-11/mb20-vien`).** Viền vẽ sẵn trong ảnh, chưa có chuẩn. `tools/measure_outline.py` đo độ dày viền ở mép (px ảnh gốc), chia cho tỉ lệ texel ra px màn hình. Trong trận ở 1080p: đầu, mặt 2,9 px; tóc, mũ 0,9–2,4; thân 1,2–1,3; Pháo, Lựu Đạn, Sấm Sét 0,7–1,5; vật ném TV, Thuốc, Phi Tiêu, Trái Cây, Kho Đạn 0,4–0,5; icon 1254 px 0,4–0,6 (ảnh và bảng: `captures/2026-12-11/mb20-vien/`). Chuẩn chốt: viền trong trận khoảng 1,5 px màn hình (chấp nhận 1,2–2,0), tức độ dày ảnh gốc = 1,5 × tỉ lệ texel (khoảng 8 px ở mật độ đầu). `tools/thicken_outline.py` làm đậm viền vào trong cho 7 ảnh `arsenal/` (tv, dart, medicine, fruit, arsenal, lightning, cannon), không đổi cỡ ảnh, `region`, `anchor`, `grip`, bỏ qua chi tiết mảnh. 5 icon 1254 px (lifesteal, angle_lock, burn, seal, weaken) đưa về ô 192 px lề 6 px như skill icon; không làm đậm viền icon vì ô nền tối và thử làm đậm làm mất chi tiết mảnh. Người dùng duyệt ảnh so sánh.

**Bước 4 (xong 2026-12-11, nhánh `sd-11/mb20-kiem-tra`).** Test `tests/art_density.gd` (headless, khoảng 1 giây) chặn: lớp đầu trong `layers.json` khác `scale: 2`; icon đạo cụ khác ô 192×192; vũ khí `arsenal/` hiện ngoài 4–6,5 texel mỗi pixel màn hình ở 1080p (tính từ `scale` trong `catalog.json`: 1 / (2 × scale)); viền vũ khí ngoài 1,2–2,0 px màn hình (cùng cách đo với `tools/measure_outline.py`). Test bắt Lu Gạch, Búa Minotaur viền 1,1 px; đã làm đậm lên khoảng 1,5 px bằng `tools/thicken_outline.py`, người dùng duyệt ảnh `captures/2026-12-11/mb20-kiem-tra/`. Thân, tóc, đầu chỉ đo được khi render: chạy tay `tools/captures/sd11_mb20_do_texel.gd` khi thêm loại lớp mới. Atlas `weapon` kiểu A miễn kiểm đến khi dọn model cũ; ảnh đạn (`arsenal/shots/`, `brick/`, `minotaur/`) chưa kiểm.

**Bước 5 (xong 2026-12-11, nhánh `sd-11/mb20-vien-dau`).** Viền đầu 16 px ảnh gốc (2,9 px màn hình) làm mảnh còn 8 px (1,5 px), gần bằng thân (7 px), cho 10 ảnh `head_{side,front}`, `head_female_{side,front}`, `face_side_*`, `face_female_side_*`. `tools/thin_outline.py` bóc viền vào trong, giữ alpha nên tóc, mũ, kính vẫn khớp; phần bóc tô bằng màu da bên cạnh; nét trong (tai, mày, mi, miệng) giữ nguyên vì thử làm mảnh thì nét vỡ; nét tai chính diện nối tiếp tới viền mới. `tests/art_density.gd` thêm kiểm viền đầu, mặt ở tỉ lệ 5,54. Người dùng duyệt ảnh `captures/2026-12-11/mb20-vien-dau/`. Còn núm nhỏ ở chỗ nối tai chính diện (khoảng 3 px ảnh gốc), không thấy ở cỡ chơi.

**Bước 6 (xong 2026-12-11, nhánh `sd-11/mb20-vien-toc`).** Viền tóc, mũ về khoảng 8,3 px ảnh gốc (1,5 px màn hình), đo theo màu viền vì `measure_outline.py` đo theo độ sáng sai với lớp màu tối. Làm mảnh bằng `tools/thin_outline.py`: tóc Ninja (13 → 9 px), tóc Vuốt 4 ảnh kể cả dưới mũ (12–14,5 → 9–10). Làm đậm bằng `tools/thicken_edge.py` (chỉ mép đã có viền, mép cắt tóc dưới mũ giữ nguyên, bỏ qua lỗ nhỏ, chỗ mảnh viền thu theo bề dày): mũ Tù trưởng (3,2 → 9), NY (5 → 9–11), Thuyền trưởng, Bưu tá chính diện (6,4 → 8,2). Giữ nguyên: tóc Bob, Rối, nữ mặc định, Phi công; mũ Phi công; mặt nghiêng Thuyền trưởng, Bưu tá. Người dùng duyệt ảnh `captures/2026-12-11/mb20-vien-toc/`. Hạn chế: tóc Vuốt sáng hơn chút (bóng sát mép bị bóc cùng viền); viền mũ NY khó thấy trên nền xanh đậm. `art_density` chưa kiểm tóc, mũ: đo theo màu không ổn với tóc, mũ Phi công (chỉ 25–55% mép có viền tối).

**Thay logo mũ NY (xong 2026-12-11, nhánh `sd-11/mu-may`).** Mũ `hat_cloud_cap` mang logo "NY" thật của New York Yankees. Mặt chính diện `hat_ny_front.png` xóa logo (giữ đường may, viền vành), thay bằng đám mây trắng hợp id món; tên món thành "Mũ lưỡi trai Mây", `catalog_revision` 20. Mặt nghiêng không thấy logo nên giữ nguyên. Người dùng chọn phương án Mây trong ba (Mây, SD, Sao) và duyệt bản nháp ingame: [ghi chú](../../captures/2026-12-11/ny-logo/GHI-CHU.md).

**Ghi chú.** ảnh bước 2 thiếu mũ Bưu tá ở Túi do kịch bản chụp dùng Set `outfit_male_courier`, chưa có bản Model B nên không mặc được (`Catalog.can_equip`), `fitting_look` thay bằng bộ Phi công không mũ. Mũ lẻ `piece_outfit_male_courier_hat` hiện đúng ở Túi và trong trận; `tools/captures/sd11_mb20_mu.gd` đã đổi sang mũ lẻ.

## Dọn model cũ

1. Khi một món có bản B đã duyệt, bỏ đường fallback atlas cũ của món đó.
2. Chỉ khi cả 10 bộ + 4 mũ + 4 tóc đã có bản B, mới xóa `art/equipment/profile/atlas-*.png` và mã vẽ atlas trong `ProfileArt` (giữ lại hàm phép chiếu `battle_space`, `BATTLE_SCALE`; bảng `GLASSES` chỉ giữ đến khi kính được vẽ lại trên khung đầu B, xem L6).
3. Xóa theo PR riêng, sau khi `avatar_layers` + `ui_smoke` đạt, để dễ hồi phục.

## Thứ tự đề xuất tiếp theo

Theo đoạn "Thứ tự làm đề xuất" dưới bảng MB-1…MB-17 và các bước sửa code ở mục [Lệch giữa code avatar và hướng đã chốt](#lệch-giữa-code-avatar-và-hướng-đã-chốt).
