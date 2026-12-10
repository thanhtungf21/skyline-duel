# SD-16 · Cửa hàng phòng thử

Làm lại Cửa hàng theo phương án B mà người dùng chọn ngày 2026-12-08. Giao diện theo ảnh concept người dùng gửi (cửa hàng kiểu Gunny): khung gỗ nâu, tab cam, giấy kem, ba cột Phòng thử · lưới hàng · Ưu đãi hôm nay. Chỉ học bố cục và tông màu, không dùng hình hay logo của Gunny. Mua cả giỏ trong một giao dịch. Trang này thay phần Cửa hàng của [SD-11](sd-11-equipment.md#preview-ghép-từng-món-và-túi-rộng).

## Quyết định đã chốt (2026-12-08)

| Chủ đề | Quyết định |
| --- | --- |
| Bố cục | Theo concept. Trái: Phòng thử, năm ô ngoại hình đứng hai bên nhân vật (Mũ, Tóc, Kính · Áo, Set); khung xem trước không cầm vũ khí, giỏ hàng, "Hiện tại bạn có" với ba số dư, nút Về sảnh và Mua. Giữa: tab Nổi bật, Trang phục, Vũ khí, Đạo cụ; bộ lọc dạng nút cam; ô tìm; lưới thẻ ngang 2 cột × 4 hàng, mỗi thẻ có nút Mua riêng; phân trang « ‹ 1/3 › ». Phải: Ưu đãi hôm nay gồm Set của ngày và 3 món giảm giá, đồng hồ đổi lượt. |
| Thông tin món | Không hiện bảng so chỉ số. Rê chuột hoặc focus vào món thì một thẻ hiện ngay, ghi tên, loại, thời hạn, chỉ số và giá. |
| Chỉ số trang phục | Mọi Mũ, Áo, Kính, Tóc và Set đều cộng **Công, Thủ, Nhanh, May +5**. Mũ và Áo cộng thêm **Hộ giáp 60**. Bảng đặt ở `slot_stats` trong `equipment/catalog.json` và thay chỉ số riêng từng món trước đây, ví dụ Áo Chỉ huy Công +20. Quần và giày không cộng gì vì đã nằm trong Áo trọn bộ. |
| Hộ giáp | Hiện ở thẻ thông tin, tính vào [Lực chiến](sd-10-stats.md#lực-chiến) và **giảm sát thương nhận trong trận** từ 2026-12-10 ([luật](../rules/health-and-skills.md#giảm-sát-thương-hộ-giáp-và-phòng-thủ)). |
| Vũ khí | Giữ bốn thuộc tính riêng theo Gunny WoW và các mốc +10/+12, không áp quy tắc +5. |
| Hàng và tiền | Trang phục và vũ khí bán bằng Xu khóa. Đá cường hóa và bùa bán bằng Vàng. Chưa có món bán bằng Xu. |
| Nổi bật | Mỗi ngày một Set làm món chính và 3 món trang phục giảm 20%, luôn hiện ở cột phải. Tab Nổi bật lọc Hot (Set và món giảm giá trước, rồi mọi trang phục và vũ khí) hoặc Ưu đãi. Lượt xoay đổi lúc 0 giờ theo giờ máy, cùng ngày thì mọi người thấy như nhau. |

## Danh sách hàng

Giá nằm ở `offers` trong `catalog.json`. Món không có hình model B (`Catalog.can_equip` sai) hoặc vũ khí ngoài danh sách demo vẫn giữ dữ liệu nhưng không hiện trong shop.

| Khu | Món | Giá |
| --- | --- | --- |
| Trang phục | Mũ Phi công · Áo Chỉ huy · Tóc Vuốt xanh | 90 · 150 · 100 Xu khóa |
| Trang phục | Set Thuyền trưởng · Set Trinh sát | 300 · 260 Xu khóa |
| Vũ khí | Pháo · Lựu Đạn · Sấm Sét | 400 Xu khóa. Người chơi mới vẫn được tặng sẵn (`"starter": true`) |
| Đạo cụ | Đá cường hóa C1–C5 | 30 · 150 · 600 · 2.400 · 9.600 Vàng |
| Đạo cụ | Đá hợp thành Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ C1–C5 | 40 · 180 · 750 · 3.000 · 12.000 Vàng |
| Đạo cụ | Bùa may mắn 25% · Bùa bảo vệ | 200 · 300 Vàng, khớp giá ở Xưởng |

Hai Set đem bán không còn nằm trong gói khởi đầu: hồ sơ mới chỉ có Set Phi công. Hồ sơ cũ giữ mọi Set đã nhận.

**Khu Đạo cụ** (đổi tên từ Cường hóa ngày 2026-12-08) gom mọi món tiêu hao: đá, bùa, và Hòm may mắn ([SD-17](sd-17-loot-box.md)).

**2026-12-09 · Đá đủ cấp.** Bán đá C4, C5 cho cả năm họ (giá ×4 mỗi cấp), tăng `catalog_revision`. Lọc "Đá thuộc tính" đổi tên **Đá hợp thành**. Thẻ ghi cấp ở dòng dưới tên ("Hợp thành · cấp 4") vì năm cấp cùng tên. Giá từ 10.000 trên thẻ rút gọn "12K" cho vừa trước nút Mua; tooltip, giỏ và hộp xác nhận vẫn ghi đủ. Ảnh kiểm `captures/2026-12-09/admin-shop/` (kịch bản `tools/captures/sd16_admin_shop.gd`, hồ sơ tạm).

**Chưa làm:** đạo cụ trận (đang mua 50 Vàng ở phòng 1v1), món bán bằng Xu, quà miễn phí hằng ngày và tặng bạn (phương án C, cần SD-06).

## Cách hoạt động

- Chỉ ngoại hình (Mũ, Tóc, Kính, Áo, Set) mới mặc thử được. Bấm một vũ khí thì thêm vào giỏ, bấm lại thì bỏ; vũ khí không lên khung xem trước.
- Bấm một món trang phục để mặc thử. Nếu chưa có món đó, nó được thêm vào giỏ. Bấm lại thì bỏ thử và bỏ khỏi giỏ. Món đã có chỉ được mặc thử.
- Bấm một đá hoặc bùa để thêm 1 vào giỏ, tối đa 999 mỗi dòng (`Shop.MAX_STACK`).
- Nút **Mua** trên thẻ đá, bùa hoặc hòm mở hộp **Chọn số lượng** (2026-12-10): gõ số, − / +, nút +10 +50 +100, **Tối đa** (theo Vàng đang có, chỗ trong kho và trần 999), tổng tiền đổi theo từng phím, thiếu tiền thì khóa Mua và ghi lý do. Enter xác nhận, ↑↓ ±1, PgUp/PgDn ±10, Esc đóng. Sau đó qua hộp xác nhận; không đụng tới giỏ. Thẻ trang phục và vũ khí vẫn mua ngay 1 cái.
- Dòng giỏ của đá và bùa có ô gõ số, +10, +50 và **Max** (trừ tiền các dòng khác trong giỏ). Gõ số chỉ cập nhật tổng, không dựng lại dòng nên ô vẫn giữ focus. `Shop.max_count` giữ luật tính số tối đa ở tầng luật.
- Bấm ô trong phòng thử để bỏ món đang thử ở ô đó. Ô trống thì mở khu hàng của ô.
- Giỏ hàng như trang mua hàng: mỗi dòng có ảnh, tên, đơn giá, nút − số + cho đá và bùa (− ở 1 thì bỏ dòng), thành tiền và nút bỏ. Đổi số lượng là tổng cập nhật ngay.
- Hộp **Xác nhận đơn hàng** liệt kê từng dòng (ảnh, tên, loại, đơn giá, SL, thành tiền) và theo từng loại tiền: đang có, trả, còn lại.
- Nút **Mua N món** dưới Phòng thử mở hộp xác nhận ghi danh sách và tổng tiền theo từng loại. Chỉ một lần ghi hồ sơ: trừ từng loại tiền một lần, cấp mọi món (Áo kèm quần, giày; Set kèm các mảnh) và ghi một dòng `shop` vào sổ cái.
- Nếu giá đổi giữa lúc xác nhận và lúc ghi (qua 0 giờ), giao dịch bị từ chối và không trừ tiền. Thiếu tiền thì nút bị khóa, kèm dòng báo thiếu bao nhiêu.
- Mặc thử không đổi bộ đồ đã lưu. Muốn mặc món vừa mua thì vào Túi, có nút **Xem trong Túi** sau khi mua.

## Mã

- `equipment/shop.gd`: khu hàng, lượt xoay Nổi bật, giá giảm, `quote`, `problem`, `buy`. Không phụ thuộc giao diện.
- `ui/shop_panel.gd`: màn Cửa hàng, mở từ `ui/player_menu.gd` (`menu.shop`). Chế độ Cửa hàng cũ trong `ui/equipment.gd` (`is_shop`, `_build_shop`, phân trang thẻ) đã xóa ngày 2026-12-08; Túi chỉ còn gia hạn món hết hạn.
- `Catalog.item_stats`, `Catalog.stats` đọc `slot_stats`. `Economy.combat_power` cộng Hộ giáp vào Lực chiến.

## Tiêu chí nghiệm thu

1. Toolbar và Chợ Mây mở Cửa hàng toàn màn ở Nổi bật, bố cục ba cột theo concept, ẩn dock và ví của sảnh. Esc đóng hộp xác nhận trước, rồi mới về sảnh.
2. Nổi bật hiện Set của ngày, 3 món giảm giá và đồng hồ đếm đến lượt xoay kế tiếp. Từ 2026-12-10 các món này nằm đầu lưới Nổi bật (lọc Hot, Ưu đãi), đồng hồ nằm trên hàng lọc; cột phải là Mua nhiều.
3. Phòng thử giữ cùng lúc nhiều món khác ô mà không đổi bộ đồ đã lưu.
4. Rê chuột hoặc focus một món hiện thẻ chỉ số: Mũ và Áo có Hộ giáp 60, các món khác chỉ có bốn chỉ số +5.
5. Một lần mua trừ đúng từng loại tiền một lần, cấp mọi dòng và ghi một dòng sổ cái. Món đã có không bị tính tiền lần hai. Giá cũ bị từ chối mà không trừ tiền.
6. Không cắt hoặc chồng chữ ở 960×540 và 640×360.
7. `ui_smoke`, `combat_power` và các bộ kiểm thử luật đạt.

Trạng thái 2026-12-08: đã tích hợp local. 7 bộ kiểm thử đạt. Bản đầu dùng theme navy của Túi; người dùng yêu cầu làm theo ảnh concept nên đã làm lại giao diện. Ảnh kiểm tra ở `captures/2026-12-08/sd16-cua-hang-v2/` (chưa commit), kịch bản `tools/captures/sd16_shop.gd`. Chờ người dùng chơi thử và duyệt ảnh trước khi lưu ảnh nghiệm thu vào `screenshots/sd-16/`.

## Giao diện theo concept (2026-12-10)

Người dùng thấy Cửa hàng còn lệch ảnh concept ở cả hình và bố cục. Đã duyệt bản đánh giá và chốt ba điều: cột phải đổi thành **Mua nhiều**, **bỏ Tặng**, đổi **cả Túi, Xưởng và Cửa hàng** theo concept. Ảnh concept `tham-chieu/sd-16/02-gunny-cua-hang-goc.png` (tệp `01` lưu nhầm bảng cường hóa, xem [sổ ảnh](../../tham-chieu/README.md)). Ảnh so sánh và ảnh sau khi sửa: `captures/2026-12-10/sd16-doi-chieu-concept/` và `captures/sau/` trong worktree nhánh `sd-16/giao-dien-concept`.

### 1. Giao diện gồm gì

- **Phòng thử** (trái, khoảng 1/3): mái hiên sọc xanh ngọc và hồng mang chữ "Phòng thử", thanh tên (tên, xếp hạng), giấy trắng với nhân vật ở giữa và bốn ô đồ mỗi bên, nút Lưu hình ảnh, Ngẫu nhiên; tab Túi tiền / Bảng chỉnh màu; "Hiện tại bạn có" với hai thanh tiền và nút xe đẩy lớn; hai nút thép Tặng, Mua.
- **Shop** (phải, khoảng 2/3, một cửa sổ): mái hiên sọc nâu cam mang chữ "Shop", ô tìm và nút Tìm đỏ ở góc. Bốn tab vàng (tab đang chọn đỏ), chọn tiền Xu / Xu khóa. Ruộng kaki khâu viền chứa ba chip xanh ngọc (Hot, Mới, Ưu đãi) và lưới thẻ 2 × 4: ô icon tối, dải "Hot" đỏ, tên, giá kèm icon tiền, nút Tặng xanh và Mua cam. Nút trang vàng có mũi tên, ô số trang tối. Bên phải lưới là tab **Mua nhiều** với 5 dòng (icon, tên, giá, Tặng, Mua). Dưới cùng: chọn Nữ/Nam và thanh dock của sảnh.

### 2. Chức năng

Tab đổi khu hàng; chip lọc trong khu; thẻ bấm để thử, Mua mua ngay; Mua nhiều là đồ tiêu hao mua theo số lượng; xe đẩy và Mua mua giỏ; Tặng gửi quà (cần bạn bè, máy chủ). Xu / Xu khóa lọc theo loại tiền (đoán, vì nằm cạnh tab).

### 3. Đối chiếu với Skyline

| Chức năng trong concept | Skyline | Lệch | Ghi chú |
| --- | --- | --- | --- |
| Hai cửa sổ, Mua nhiều nằm trong cửa sổ Shop | `ui/shop_panel.gd` `_build_center`, `_build_bulk` | **Có sẵn** (2026-12-10) | Trước đó là ba khung rời |
| Mua nhiều 5 dòng | `BULK`: đá cường hóa C1, bùa may 25%, bùa bảo vệ, Hòm may mắn, Rương Thần Tài | **Có sẵn** | Mua mở hộp Chọn số lượng |
| Set của ngày và món giảm giá | Đầu lưới Nổi bật, dải "Hot" / "-20%" | **Khác** | Bỏ cột Ưu đãi hôm nay theo quyết định |
| Tặng | — | **Không làm** | Người dùng bỏ; cần SD-06 |
| Chọn Xu / Xu khóa, Nữ/Nam, Lưu hình ảnh, Ngẫu nhiên, Bảng chỉnh màu | — | **Không làm** | Chưa có món bán bằng Xu; giới tính theo nhân vật |
| Giỏ hàng | Tab Giỏ hàng với danh sách dòng | **Khác** | Giữ: rõ hơn nút xe đẩy |
| Bốn ô đồ mỗi bên | Ba ô trái, hai ô phải | **Khác** | Chỉ năm ô ngoại hình thử được |

### 4. Đồ họa dựng bằng cách nào

Khung gỗ, mái hiên, dải Hot, nút bóng trong concept là ảnh 9 mảnh vẽ tay. Skyline vẽ bằng code trong [`ui/wood_kit.gd`](../../ui/wood_kit.gd): khung gỗ có đường ván và đinh tán, mái hiên sọc có mép vỏ sò, ruộng kaki có đường khâu đứt, ô icon tối, dải đỏ, nút có gờ và vệt bóng, mũi tên trang vẽ bằng đa giác. Khi [bộ khung vẽ tay](../design/ui-kit-brief.md) qua hai cổng, chỉ cần thay `draw_frame`, `draw_awning`, `field_style` và `TONES`.

### 5. Màu và phong cách

Gỗ nâu nhạt `#8a6236`, ruộng kaki `#a8874f`, thẻ nâu `#7a5a32`, ô icon `#3f2712`, giấy `#f6eedb`. Tab vàng `#f2c62c` / đỏ `#e4521d`, chip xanh ngọc `#2e9f94`, nút thép `#6f7477`, mái hiên xanh ngọc `#1f8f8a` + hồng `#e3aaa4` và nâu `#6b3f1c` + cam `#d98b3c`. Chữ tiêu đề trắng viền nâu đậm (Baloo 2). Phong cách casual cartoon, gỗ và vải khâu, nổi khối nhẹ. Concept khác Skyline chủ yếu ở **cách dựng** (ảnh vẽ tay so với code), không phải phong cách.

### 6. Prompt chuẩn

```markdown
# Sửa Cửa hàng, Túi, Xưởng theo concept cửa hàng Gunny (duyệt 2026-12-10)

## Mục tiêu
Ba màn có chung khung gỗ nâu nhạt, mái hiên sọc mang tiêu đề trắng viền, ruộng kaki khâu viền, tab vàng/đỏ,
chip xanh ngọc, nút bóng. Cửa hàng có hai cửa sổ (Phòng thử, Cửa hàng); cột phải là Mua nhiều. Không có Tặng.

## Đọc trước
- AGENTS.md, docs/workflow/ui-refactor.md
- docs/plan/sd-16-shop.md, mục Giao diện theo concept
- Ảnh concept: tham-chieu/sd-16/02-gunny-cua-hang-goc.png
- Code: ui/wood_kit.gd, ui/shop_panel.gd, ui/equipment.gd (bag_window, bag_title, bag_close, bag_button,
  _bag_plate, _build_filters), ui/forge_panel.gd, ui/player_menu.gd (_make_bag_page)

## Làm
- Mọi khung, nút, tab lấy từ ui/wood_kit.gd; không thêm màu cứng mới ngoài kit.
- Luật mua giữ ở equipment/shop.gd.

## Kiểm
- godot --headless --path . --script res://tests/ui_smoke.gd
- Chụp tools/captures/sd16_shop.gd, sd15_bag_info.gd, sd11_forge_tabs.gd ở 960×540 và 640×360; không chồng chữ.
```

### Tiêu chí nghiệm thu

1. Cửa hàng có hai cửa sổ với mái hiên "Phòng thử" (xanh ngọc, hồng) và "Cửa hàng" (nâu, cam); ô tìm và nút Tìm nằm trên mái hiên.
2. Cột Mua nhiều có 5 dòng `BULK`; Mua mở hộp Chọn số lượng; không còn cột Ưu đãi hôm nay; Set của ngày và món giảm giá vẫn đứng đầu Nổi bật.
3. Không có nút Tặng ở đâu.
4. Túi, Xưởng, Nhân vật, Cài đặt dùng cùng khung gỗ, mái hiên, nút × đỏ; Túi có tab dọc vàng/đỏ, lọc xanh ngọc; Xưởng có tab vàng/đỏ, hai ruộng kaki.
5. Chữ tối trên tab vàng không có viền; chữ trắng trên tab đỏ có viền.
6. Không cắt hoặc chồng chữ ở 960×540 và 640×360; `ui_smoke` đạt.

Trạng thái 2026-12-10: đã làm trên nhánh `sd-16/giao-dien-concept` (worktree `../skyline-duel-shop-concept`), `ui_smoke`, `loot_box`, `fortune_chest`, `admin_tools` đạt. Người dùng đồng ý, commit `aa1979a`. Phòng chờ đổi theo trong commit sau: `ui/room_kit.gd` mượn khung ván, mái hiên nâu, tấm giấy và tone của `ui/wood_kit.gd`; tab loại phòng vàng/đỏ, nút chọn sân, luật chỉ số và P1/P2 xanh ngọc; ảnh `captures/sau/hub/` trong worktree.
