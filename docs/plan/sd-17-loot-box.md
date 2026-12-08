# SD-17 · Hòm may mắn

Hòm quay trong khu Đạo cụ của [Cửa hàng](sd-16-shop.md). Người dùng chọn ngày 2026-12-08 làm phương án A trước (hòm may mắn). Phương án B (Rương Thần Tài) làm sau. Trang này ghi luật, bảng rơi và các việc còn lại.

## Quyết định đã chốt (2026-12-08)

| Chủ đề | Quyết định |
| --- | --- |
| Cơ chế | Mỗi hòm cho 1 món, chọn theo trọng số. Mỗi lần bấm mở được 1 đến 10 hòm, trong một lần ghi hồ sơ. |
| Giá | 120 Vàng một hòm, bán ở Đạo cụ › Hòm. |
| Phần thưởng | Đá, bùa, Vàng, và trang phục hiếm khoảng 3%. Trang phục đã có đổi thành 150 Vàng. |
| Bảo hiểm (pity) | Sau 9 lần mở liền không ra món hiếm, lần thứ 10 chắc chắn ra món hiếm. Ra món hiếm thì bộ đếm về 0. |
| Tỉ lệ | Màn hòm hiện công khai tỉ lệ của từng dòng thưởng. |

## Tham khảo

| Nguồn | Học được | Áp dụng |
| --- | --- | --- |
| DDTank41 `7fcb552` · `Bussiness/Managers/ItemBoxMgr.cs` → `CreateItemBox` | Dòng `IsSelect` luôn rơi. Các dòng còn lại rút một số `maxRound` trong khoảng [0, max `Random`), giữ dòng có `Random ≥ maxRound`, rồi chọn ngẫu nhiên 1 dòng. Mã âm là tiền (−100 Vàng, −200 Xu…) | Mỗi hòm 1 dòng. Dùng trọng số cộng dồn cho dễ đọc tỉ lệ. Thưởng `gold` thay cho mã −100 |
| DDTank41 · `Game.Server/Packets/Client/LotteryOpenBoxHandler.cs` | Mở hòm trừ 1 hòm, cấp món, báo "Bạn nhận được…". Túi đầy thì không mở | Giữ cách trừ hòm và cấp món trong cùng một lần ghi |
| DDTank41 · `LotteryRandomSelectHandler.cs`, `ItemBoxMgr.FindLotteryItemBoxByRand` | Rương Thần Tài: rút 18 ô từ bảng. Quay tối đa 8 lượt, lượt thứ k tốn k chìa. Món đã trúng bị gỡ khỏi vòng | Phương án B, chưa làm |
| Gunny Java `65a65c7` · `backend/src/CloudStore.java` → `giftOpen`, `giftOpenMany`; `supabase/GUNNY-ALL.sql` → `gunny_gift_open` | Máy chủ tự tung, mỗi lần mở có khóa receipt nên gửi lại không nhận hai lần. Mở nhiều trong một lần. Kho đầy thì từ chối mà không tiêu quà | Receipt trong sổ cái. Mở tối đa 10 hòm một lần |

## Bảng rơi `box_lucky`

Bảng nằm ở `loot_boxes` trong `equipment/catalog.json`. Tổng trọng số 1000.

| Thưởng | Trọng số | Tỉ lệ | Hiếm |
| --- | ---: | ---: | :---: |
| Đá cường hóa cấp 1 ×3 | 300 | 30% | |
| Đá cường hóa cấp 1 ×4 | 100 | 10% | |
| Đá Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ cấp 1 ×2 | 50 mỗi loại | 5% mỗi loại | |
| Đá cường hóa cấp 2 ×1 | 150 | 15% | |
| 40 Vàng | 120 | 12% | |
| Bùa may mắn 25% ×1 | 50 | 5% | |
| Bùa bảo vệ ×1 | 30 | 3% | ✓ |
| Đá cường hóa cấp 3 ×1 | 20 | 2% | ✓ |
| Mũ Phi công · Áo Chỉ huy | 10 mỗi món | 1% mỗi món | ✓ |
| Set Thuyền trưởng · Set Trinh sát | 5 mỗi món | 0,5% mỗi món | ✓ |

Tính theo giá shop, giá trị kỳ vọng khoảng 118 Vàng mỗi hòm (tính trang phục bằng 150 Vàng), gần bằng giá 120 Vàng. Tổng món hiếm là 8%: không có pity thì trung bình 12,5 hòm ra một món hiếm, có pity thì tối đa 10 hòm.

## Cách hoạt động

- Đạo cụ có thêm bộ lọc **Hòm**. Thẻ hòm hiện số hòm đang có ("Có N"). Nút Mua trên thẻ mua 1 hòm qua hộp xác nhận như các món khác.
- Bấm thẻ hòm mở màn **Hòm may mắn**. Bên trái là hình hòm, số hòm đang có, thanh bảo hiểm 10 nấc, nút **Mở 1** và **Mở N** (tối đa 10), cùng ô kết quả. Bên phải là danh sách thưởng kèm tỉ lệ, dòng hiếm tô vàng và có nhãn "Hiếm". Nút **Mua 1 hòm** mở hộp xác nhận mua.
- Khi mở, hòm rung 0,3 giây rồi từng món hiện lần lượt, cách nhau 60 ms. Món hiếm có viền đỏ. Món đã có hiện số Vàng được đổi. Rê chuột vào ô để xem tên món.
- Esc đóng hộp xác nhận trước, rồi tới màn hòm, rồi mới về sảnh.
- Mỗi lần mở là một dòng `box_open` trong sổ cái, có receipt, danh sách món và số đá thay đổi. Gửi lại cùng receipt không mở thêm. Bộ đếm pity lưu ở `profile.box_pity`.

## Mã

- `equipment/loot_box.gd`: bảng, `roll_index`, `problem`, `open`, `opened`. Không phụ thuộc giao diện.
- `equipment/forge_stones.gd`: `BOXES`. Hòm là món cộng dồn trong `profile.stones`, nên giỏ hàng, kiểm tra hồ sơ và sổ cái dùng lại được.
- `ui/shop_panel.gd`: màn hòm (`_build_box_view`, `_show_box`, `_open_boxes`).
- `tests/loot_box.gd`: bảng, pity, đổi Vàng, receipt. `tests/ui_smoke.gd` mua và mở một hòm bằng chuột.
- Ảnh kiểm tra: kịch bản `tools/captures/sd17_loot_box.gd`, ảnh ở `captures/2026-12-08/sd17-hom-may-man/` (chưa commit).

## Còn lại

1. **Hình hòm.** Hiện là ô đỏ có dấu "?" để giữ chỗ. Hình thật phải qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau): duyệt concept, rồi duyệt bản nháp trong game. Hoạt ảnh mở nắp làm cùng lúc với hình.
2. **Túi.** Túi chưa liệt kê hòm, nên hiện chỉ mở được hòm trong Cửa hàng.
3. **Phương án B · Rương Thần Tài** theo DDTank 4.1: vòng 18 ô, tối đa 8 lượt quay, lượt thứ k tốn k chìa, món đã trúng bị gỡ khỏi vòng. Cần thêm món Chìa khóa, màn vòng quay và bảng rơi riêng.

## Tiêu chí nghiệm thu

1. Đạo cụ › Hòm bán hòm giá 120 Vàng. Thẻ hiện số hòm đang có.
2. Màn hòm hiện đủ 15 dòng thưởng, tỉ lệ cộng lại đúng 100% và dòng hiếm có đánh dấu.
3. Mở 1 hoặc Mở 10 trừ đúng số hòm, cấp đúng món, ghi một dòng sổ cái. Gửi lại receipt cũ không mở thêm.
4. Sau 9 lần liền không ra món hiếm, lần thứ 10 ra món hiếm. Trang phục đã có đổi thành 150 Vàng.
5. Không cắt hoặc chồng chữ ở 960×540 và 640×360.
6. `loot_box`, `ui_smoke` và các bộ kiểm thử khác đạt.

Trạng thái 2026-12-08: đã tích hợp local, 8 bộ kiểm thử đạt. Hình hòm vẫn là ô giữ chỗ. Chờ người dùng chơi thử và duyệt ảnh.
