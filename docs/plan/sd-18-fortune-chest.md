# SD-18 · Rương Thần Tài

Phương án B của [SD-17](sd-17-loot-box.md#còn-lại). Ngày 2026-12-08, người dùng cho lập kế hoạch theo đề xuất: chìa 40 Vàng, vòng 18 ô có ít nhất 2 ô hiếm, tỉ lệ công khai, món đã có đổi Vàng. Quà lấy theo bảng Rương Thần Tài của DDTank 4.1, đổi sang món Skyline đang có.

Ngày 2026-12-08, người dùng **chốt theo đề xuất** (mục [Quyết định đã chốt](#quyết-định-đã-chốt-2026-12-08)). FC-1 (lớp luật) và FC-2 (màn) đã xong, Túi đã liệt kê rương và chìa. FC-3 (hình) xong cùng đợt hình Hòm may mắn: rương C′ (hòm hải tặc vàng), chìa K1 (đầu đồng xu), qua hai cổng và đã tích hợp.

## Cơ chế gốc ở DDTank 4.1

Nguồn: DDTank41 `7fcb552`.

| Bước | Mã | Cách làm |
| --- | --- | --- |
| Mở rương | `Game.Server/Packets/Client/LotteryOpenBoxHandler.cs` → `AlternateLotteryOpen` | Dùng 1 rương (`112019` Rương Thần Tài hoặc `190000` Rương phát tài). Rút 18 ô khác nhau, đều tay, từ bảng của rương (`ItemBoxMgr.FindLotteryItemBoxByRand(lotteryId, 18)`), gửi cả 18 cho người chơi xem |
| Quay | `Game.Server/Packets/Client/LotteryRandomSelectHandler.cs` | Tối đa 8 lượt (`Lottery >= 8` thì "Bạn đã hết lượt mở rương."). Lượt thứ k cần và trừ **k chìa** (`RemoveTemplate(templateId, Lottery)`): 8 lượt hết 36 chìa. Chọn 1 ô trong các ô còn lại bằng `CreateItemBox`, ô trúng bị gỡ khỏi vòng (`RemoveLotteryItems`) |
| Chìa | `Tank.Request/TemplateAlllist.xml` | `11444` Chìa Vạn Phúc mở Rương Thần Tài, `190001` Chìa Thiên Phúc mở Rương phát tài. Cả hai "Dùng để mở rương!" |
| Trọng số | `Bussiness/Managers/ItemBoxMgr.cs` → `CreateItemBox` | Đọc trường `Random` trong bảng hòm của máy chủ. Bản xuất cho client (`Tank.Request/LoadBoxTemp.xml`, nén zlib) **không có trường này**, nên tỉ lệ gốc không biết được |

### Bảng quà gốc

`Tank.Request/LoadBoxTemp.xml` (giải nén zlib), hai rương cùng **80 dòng**, mỗi dòng ×1, hạn 7 ngày. Tên lấy từ `Tank.Request/TemplateAlllist.xml`. `IsTips="1"` là món được làm nổi bật khi trúng.

| Nhóm | Số dòng | Món | IsTips |
| --- | ---: | --- | :---: |
| Áo (CategoryID 5, chất lượng 4) | 7 | 4 nam: Áo giáp hoàng đế, Cơn thịnh nộ Sulan, Áo giáp Minotaure, Chiến sĩ dũng cảm. 3 nữ: Áo khoác hoàng đế, Bảo vệ rừng xanh, Tiểu ma tiên | ✓ |
| Châu báu, đá đặc biệt | 4 | Châu báu chúc phúc công kích, phòng ngự, thuộc tính; Đá tăng bậc (chất lượng 5) | ✓ |
| Trang sức (CategoryID 8, 9) | 27 | Chúc phúc, Tinh xảo, Ác ma, Vĩnh cửu, Thiên Vũ, Cỏ bốn lá, Lam hải, Nhẫn chữ P, Lãng mạn, mỗi món +1, +2, +3 | Lãng mạn +3 |
| Đá thuộc tính | 16 | Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ cấp 1–4 | |
| Đá cường hóa | 5 | Cấp 1–5 | cấp 5 |
| Bùa | 3 | Bùa may mắn 15%, Bùa may mắn 25%, Bùa ma thuật | |
| Nước kinh nghiệm | 5 | Cấp 1–5 | cấp 5 |
| Thẻ | 3 | Thẻ x2 công trạng, Thẻ x2 kinh nghiệm, Card biến sắc | |
| VIP | 1 | VIP·Lục Bảo Thạch | |
| Vũ khí WOW (chất lượng 5) | 9 | Pháo, Lựu đạn, Phi tiêu, Sấm sét, Lu gạch, Giỏ đồ, Tủ thuốc, Túi vũ khí, TV tủ lạnh | WOW-Pháo |

## Đổi sang Skyline

Skyline chưa có trang sức, thẻ x2, VIP hay vũ khí WOW. Món nào chưa có thì đổi sang thứ cùng vai trò.

| Nhóm DDTank | Skyline | Lý do |
| --- | --- | --- |
| Áo hiếm | 6 dòng trang phục đang bán: Mũ Phi công, Áo Tay đua và Áo Cổ động viên (thay Áo Chỉ huy đã ẩn, SD-11 MB-22 A1, 2026-12-18), Tóc Vuốt xanh, hai dòng Set Nhẫn Giả Gió (thay Set Thuyền trưởng và Trinh sát đã ẩn ngày 2026-12-10; trúng dòng thứ hai khi đã có thì đổi 150 Vàng) | Cùng vai trò "đồ đẹp hiếm". Kính chưa có hình model B nên chưa vào |
| Châu báu, Đá tăng bậc | Bùa may 50%, Bùa bảo vệ | Cùng vai trò "đồ hỗ trợ rèn hiếm" |
| Trang sức +1/+2/+3 | Vàng 60 / 150 / 400 | Chưa có trang sức. Ba bậc giữ nhịp nhỏ, vừa, to |
| Đá thuộc tính 1–4 | Đá Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ C1–C4 | Có sẵn, cùng tên |
| Đá cường hóa 1–5 | Đá cường hóa C1–C5 | Có sẵn. C5 là món "trúng lớn" |
| Bùa 15%, 25% | `charm_lucky_15`, `charm_lucky` | Có sẵn, hoặc đang làm ở SD-11 |
| Nước kinh nghiệm 1–5 | Kinh nghiệm 50 / 150 / 500, cộng thẳng vào `profile.xp` | Thắng 1v1 cùng cấp 10 được khoảng 45 kinh nghiệm (`CharacterLevel.duel_xp`) |
| Vũ khí WOW | 300 Xu khóa | Ba vũ khí demo đã tặng sẵn. 300 Xu khóa mua được 1 Set |
| Thẻ x2, VIP | Bỏ | Skyline chưa có các hệ này |

## Đề xuất

| Mục | Đề xuất |
| --- | --- |
| Rương | Món mới `chest_fortune` "Rương Thần Tài", 100 Vàng ở Đạo cụ › Hòm. Mở rương tốn 1 rương, chưa tốn chìa |
| Chìa | Món mới `key_fortune` "Chìa Thần Tài", 40 Vàng ở Đạo cụ › Hòm |
| Vòng | Rút 18 ô khác nhau, đều tay, từ bảng 40 dòng. Vòng có dưới 2 ô **Hiếm** thì rút lại |
| Quay | Tối đa 8 lượt. Lượt thứ k tốn k chìa, quay đủ 8 lượt hết 36 chìa (1.440 Vàng). Ô trúng bị gỡ khỏi vòng. Dừng lúc nào cũng được; rương đã mở không mở lại |
| Món đã có | Trang phục hoặc vũ khí đã có đổi 150 Vàng, như Hòm may mắn |
| Công khai | Mỗi ô hiện tỉ lệ trúng ở lượt kế tiếp (trọng số ô chia tổng trọng số các ô còn lại), cập nhật sau mỗi lượt |
| Lưu giữa chừng | Vòng đang quay lưu trong hồ sơ (`profile.fortune`: 18 ô, số lượt đã quay). Thoát game vẫn quay tiếp được |

### Bảng quà `chest_fortune`

Ba bậc: **Thường**, **Khá** và **Hiếm**. Bậc Hiếm là các món DDTank đánh `IsTips` hoặc tương đương. Giá trị quy Vàng theo giá shop. Đá C4 và C5 tính bằng 4 viên cấp dưới (`MERGE_COUNT`). Kinh nghiệm và Xu khóa không quy ra Vàng.

| Thưởng | Bậc | Trọng số | Giá trị (Vàng) |
| --- | --- | ---: | ---: |
| Đá cường hóa C1 ×3 | Thường | 100 | 90 |
| Đá cường hóa C2 ×1 | Thường | 100 | 150 |
| Đá Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ C1 ×2 (4 dòng) | Thường | 100 mỗi dòng | 80 |
| Đá Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ C2 ×1 (4 dòng) | Thường | 100 mỗi dòng | 180 |
| Bùa may 15%, Bùa may 25% (2 dòng) | Thường | 100 mỗi dòng | 120 · 200 |
| 60 Vàng · 150 Vàng (2 dòng) | Thường | 100 mỗi dòng | 60 · 150 |
| 50 kinh nghiệm | Thường | 100 | — |
| Đá cường hóa C3 ×1 | Khá | 15 | 600 |
| Đá Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ C3 ×1 (4 dòng) | Khá | 12 mỗi dòng | 750 |
| 400 Vàng | Khá | 30 | 400 |
| 150 kinh nghiệm | Khá | 40 | — |
| Đá cường hóa C4 ×1 | Khá | 4 | 2.400 |
| Bùa bảo vệ | Khá | 30 | 300 |
| Đá Chu Tước, Huyền Vũ, Thanh Long, Bạch Hổ C4 ×1 (4 dòng) | Hiếm | 3 mỗi dòng | 3.000 |
| Đá cường hóa C5 ×1 | Hiếm | 1 | 9.600 |
| Bùa may 50% | Hiếm | 25 | 600 |
| 500 kinh nghiệm | Hiếm | 35 | — |
| 300 Xu khóa | Hiếm | 35 | — |
| Mũ Phi công, Tóc Vuốt xanh, Set Nhẫn Giả Gió ×2 (4 dòng) | Hiếm | 35 mỗi dòng | 150 nếu đã có |
| Áo Tay đua, Áo Cổ động viên (chia đôi dòng Áo Chỉ huy cũ, 2026-12-18) | Hiếm | 18 và 17 | 150 nếu đã có |
| Búa Minotaur, Boomerang (2 dòng, thêm 2026-12-11) | Hiếm | 3 mỗi dòng | 150 nếu đã có |

Bảng có 40 dòng, 16 dòng Hiếm (từ 2026-12-18; trước đó 39 và 15). Búa Minotaur và Boomerang là vũ khí đặc biệt chỉ có trong rương: không bán, không tặng cùng bộ vũ khí cơ bản, và có cờ `acquisition: "chest"` nên khách mới cũng không được tặng. Ghế người chơi ở phòng thường và Túi chỉ hiện chúng khi đã trúng; Phòng Công bằng vẫn cho chọn để chơi thử. Người dùng chọn trọng số 3, ngang đá C4: mỗi món trúng khoảng 2 % mỗi rương quay đủ 8 lượt, trung bình khoảng 50 rương mới có một món. Mỗi vòng trung bình có khoảng 6 ô Hiếm, ít nhất 2.

### Mô phỏng

40.000 vòng cho mỗi số lượt quay, bảng và luật như trên. Chạy lại 2026-12-11 với 39 dòng: giá trị kỳ vọng lệch dưới 2 % so với bảng 37 dòng (trong sai số mô phỏng), nên giữ số cũ; hai vũ khí tính 0 Vàng.

| Quay tới lượt | Tổng chìa | Chi phí (Vàng, kể cả rương) | Giá trị kỳ vọng (Vàng) | Ra ≥1 món Hiếm | Ra Minotaur hoặc Boomerang |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 1 | 140 | 177 | 15% | 0,4% |
| 2 | 3 | 220 | 364 | 29% | 0,7% |
| 4 | 10 | 500 | 749 | 54% | 1,6% |
| 6 | 21 | 940 | 1.185 | 73% | 2,7% |
| 8 | 36 | 1.540 | 1.668 | 87% | 4,4% |

Tỉ lệ ra món Hiếm ở riêng từng lượt tăng dần, từ 15% ở lượt 1 lên 27% ở lượt 8, vì các ô thường trọng số cao bị gỡ trước. Lượt đầu rẻ và có lời; lượt cuối đắt (8 chìa, 320 Vàng) nhưng dễ trúng Hiếm hơn. Đó là nhịp của DDTank: càng quay càng đắt, càng gần món mình nhắm.

Giá trị kỳ vọng hơi cao hơn chi phí, chưa kể kinh nghiệm và Xu khóa. Muốn rương "ăn" Vàng hơn thì hạ trọng số đá C3, C4 hoặc tăng giá chìa.

## Giao diện (theo ui-flow khi làm)

- Đạo cụ › Hòm có thêm thẻ Rương Thần Tài và Chìa Thần Tài. Bấm thẻ rương mở màn **Rương Thần Tài**, cùng khung gỗ với màn Hòm may mắn.
- Giữa màn: vòng 18 ô quanh rương. Ô Hiếm có viền vàng. Ô đã trúng tối đi và có dấu tích.
- Bên phải: lượt đang ở (1–8), số chìa lượt kế tiếp cần, số chìa đang có, nút **Quay** và nút **Mua chìa**. Rê chuột vào ô hiện tên món và tỉ lệ lượt kế tiếp.
- Quay: đèn chạy quanh vòng, chậm dần và dừng ở ô trúng (khoảng 1,5 giây, bấm để bỏ qua). Ô trúng nảy lên, món bay vào ô "Đã nhận" phía dưới.
- Chưa có rương: màn hiện vòng mẫu mờ và nút Mua rương.
- Hình rương và chìa qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau), giống hình Hòm may mắn. Trước khi duyệt dùng hình vẽ bằng code.

## Mã dự kiến

| Việc | Tệp |
| --- | --- |
| Bảng `fortune_chests` (37 dòng, `min_rare`, `slots`, `spins`, `refund_gold`) và hai món bán | `equipment/catalog.json` |
| `chest_fortune`, `key_fortune` là stack như hòm | `equipment/forge_stones.gd` (`BOXES`) |
| `open_chest(receipt)`, `spin(receipt)`, `ring(profile)`, `next_cost`, `chance(profile, slot)`. Dùng lại cách cấp món, đổi Vàng và receipt của `LootBox._open` | `equipment/fortune_chest.gd` (mới), tách phần cấp món dùng chung từ `equipment/loot_box.gd` |
| Thưởng kinh nghiệm và Xu khóa | Thêm dòng `xp` và `bound` vào hàm cấp món dùng chung |
| `profile.fortune` và kiểm tra hồ sơ | `equipment/profile.gd` |
| Màn Rương Thần Tài | `ui/shop_panel.gd` hoặc `ui/fortune_panel.gd` (mới) nếu `shop_panel.gd` quá dài |
| Kiểm thử | `tests/fortune_chest.gd` (mới), thêm một luồng trong `tests/ui_smoke.gd` |
| Ảnh kiểm tra | `tools/captures/sd18_fortune_chest.gd` |

## Các bước

1. **FC-1 · Luật.** Bảng, mở rương, quay, chi phí k chìa, gỡ ô, bảo đảm 2 ô Hiếm, receipt, lưu giữa chừng. Kiểm thử lớp luật. **Xong.**
2. **FC-2 · Màn.** Vòng 18 ô, quay, tỉ lệ công khai, mua rương và chìa. UI smoke và ảnh 960×540, 640×360. **Xong, chờ chơi thử.**
3. **FC-3 · Hình.** Rương và chìa qua hai cổng. Người dùng chốt gộp với đợt hình Hòm may mắn (2026-12-08). Brief `captures/2026-12-08/sd17-hom/BRIEF-sd18.md`: rương dùng lại ba dáng của cổng A Hòm may mắn, đổi sang vàng chủ, sơn đỏ thẫm và khóa đồng xu; chìa hai phương án đầu đồng xu. Hướng rương phải khác hướng hòm. Cổng A (2026-12-08, tờ `out/sd18/concept/cong-a-ruong-chia.png`): người dùng chọn rương **C′ · Hòm hải tặc vàng** vì ở 18 px khác hẳn Hòm may mắn, chìa **K1 · Đầu đồng xu** vì gọn hơn K2 ở 18 px; Hòm may mắn chọn hướng A. Cổng B duyệt cùng ngày (`out/sd18/ingame/`). Đã tích hợp: `art/items/stones/chest_fortune.png`, `chest_fortune_open.png`, `key_fortune.png`; vòng quay vẽ rương 110 px trên bệ bằng `S.box_sprite`, bản mở khi đèn chạy và sau khi trúng. **Xong.**

## Tiêu chí nghiệm thu

1. Đạo cụ › Hòm bán Rương Thần Tài 100 Vàng và Chìa Thần Tài 40 Vàng.
2. Mở rương tốn 1 rương và hiện 18 ô khác nhau, có ít nhất 2 ô Hiếm.
3. Lượt thứ k trừ đúng k chìa và cấp đúng món của ô trúng. Ô trúng không trúng lại. Quá 8 lượt hoặc thiếu chìa thì nút Quay khóa, kèm lý do.
4. Tỉ lệ từng ô bằng trọng số chia tổng trọng số các ô còn lại, cộng lại đúng 100%.
5. Gửi lại receipt cũ không trừ chìa và không cấp thêm. Thoát game giữa chừng rồi vào lại vẫn quay tiếp đúng vòng.
6. Trang phục đã có đổi 150 Vàng.
7. Không cắt hoặc chồng chữ ở 960×540 và 640×360. `fortune_chest`, `loot_box`, `ui_smoke` đạt.

## Quyết định đã chốt (2026-12-08)

| Chủ đề | Quyết định |
| --- | --- |
| Giá | Rương 100 Vàng, chìa 40 Vàng |
| Nguồn chìa và rương | Chỉ mua bằng Vàng ở Đạo cụ. Chưa rơi từ Hòm may mắn hay sau trận |
| Trọng số | Giữ bảng trên: quay đủ 8 lượt có 86% ra món Hiếm, giá trị ≈ 108% chi phí |
| Bảo đảm | Không ép lượt 8 ra món Hiếm, như DDTank. Chỉ bảo đảm vòng có ít nhất 2 ô Hiếm |
| Kinh nghiệm, Xu khóa | Giữ trong rương |

## FC-1 · Lớp luật (xong 2026-12-08)

- `equipment/fortune_chest.gd`: `draw_ring`, `open`, `spin`, `close`, `next_cost`, `remaining`, `chance`, `spun`, `open_problem`, `spin_problem`. Không phụ thuộc giao diện.
  - Mở rương: rút 18 ô bằng `RandomNumberGenerator` có seed; rút lại khi vòng có dưới 2 ô Hiếm (quá 50 lần thì thay ô thường cuối bằng ô Hiếm).
  - Đang có rương chưa quay hết thì không mở rương mới ("Rương đang quay…", như "Rương đang hoạt động!" của DDTank). `close` kết thúc sớm, bỏ các lượt còn lại.
  - Mỗi lần mở và mỗi lượt quay là một lần ghi hồ sơ có receipt: `fortune_open` (ghi vòng 18 ô) và `fortune_spin` (lượt, số chìa, ô trúng, món).
  - Vòng đang quay lưu ở `profile.fortune` `{chest, ring, won, spins, receipt}`. Dữ liệu hỏng thì coi như chưa mở rương.
- `equipment/loot_box.gd`: tách `pay` (cấp một dòng thưởng) và `settle` (ghi đá, tiền, kinh nghiệm và một dòng sổ cái) để Hòm may mắn và Rương Thần Tài dùng chung. Thêm dòng thưởng `bound` (Xu khóa) và `xp` (kinh nghiệm). `is_box` chỉ đúng với hòm có bảng `loot_boxes`.
- `equipment/catalog.json`: bảng `fortune_chests` › `chest_fortune` và hai món bán `chest_fortune`, `key_fortune`. `equipment/forge_stones.gd`: hai món là stack trong `BOXES`.
- `tests/fortune_chest.gd`: bảng 40 dòng và 16 dòng Hiếm (từ 2026-12-18; 39 và 15 từ 2026-12-11, gồm hai vũ khí trọng số 3, trúng lần hai đổi 150 Vàng), 300 vòng đều có 18 ô khác nhau và ít nhất 2 ô Hiếm, lượt k trừ k chìa (36 chìa cho 8 lượt), ô trúng rời vòng, tỉ lệ còn lại cộng đúng 100%, không có lượt 9, receipt, kinh nghiệm, Xu khóa, trang phục đổi 150 Vàng, vòng còn đọc đúng sau khi lưu JSON, kết thúc sớm.
- Rương và chìa đã bán được trong Đạo cụ › Hòm và nằm trong kho, nhưng **chưa có màn để mở và quay** (FC-2). Hình đang là viên đá vẽ bằng code.

## FC-2 · Màn (xong 2026-12-08)

`ui/fortune_panel.gd` (mới), mở khi bấm thẻ Rương Thần Tài ở Đạo cụ › Hòm. Cùng khung gỗ, bảng màu và nút với màn Hòm may mắn; `ui/shop_panel.gd` chỉ thêm chỗ mở, mua qua hộp xác nhận chung, Escape và ghi chú thẻ.

- **Vòng:** 18 ô 56 px xếp quanh viền lưới 6×5, theo chiều kim đồng hồ, rương ở giữa trên bệ gỗ. Mỗi ô có hình món, số lượng ở góc và **dải tỉ lệ của lượt kế tiếp** ngay dưới (tỉ lệ thấy trước khi tiêu chìa, không giấu sau nút "?"). Ô Hiếm nền vàng, viền đỏ, có sao (không chỉ dựa vào màu). Ô đã trúng tối đi, có dấu tích, không còn tỉ lệ.
- **Cột phải:** dải 8 lượt, mỗi ô ghi số chìa của lượt (lượt xong có tích, lượt kế sáng), tổng chìa còn cần để quay hết; số chìa đang có; nút **Quay · k chìa**; lý do khi khóa ("Lượt 3 cần 3 Chìa Thần Tài, đang có 1", "Đã hết lượt quay"); **Mua n chìa** (n là số chìa lượt kế còn thiếu, ít nhất 1); **Kết thúc sớm** bấm hai lần (lần đầu ghi số lượt sẽ mất); thẻ giấy giải thích luật, hoặc tên, bậc, tỉ lệ của ô đang rê chuột hay focus, hoặc món vừa trúng (kèm "đổi 150 Vàng" nếu đã có).
- **Quay:** lượt được lưu trước, rồi đèn chạy qua các ô còn lại, chậm dần (0,03 → 0,17 giây mỗi bước, ít nhất 18 bước, khoảng 1,5 giây) và dừng ở ô trúng. Trong lúc chạy, nút đổi thành **Bỏ qua**; Escape cũng bỏ qua. Ô trúng nảy lên, món bay vào dải **Đã nhận**, tỉ lệ các ô còn lại cập nhật sau khi đèn dừng. Đèn không làm "suýt trúng" có chủ ý.
- **Mở rương:** các ô lật ra theo chiều kim đồng hồ (0,025 giây mỗi ô). Chưa có rương: vòng mẫu mờ, nút **Mua rương · 100 Vàng**. Quay đủ 8 lượt: nút **Mở rương mới · còn n**.
- **Bàn phím:** Tab qua các nút và 18 ô (focus hiện thẻ thông tin), Enter/Space bấm, Escape bỏ qua rồi đóng.
- Rương trên bệ: bản đóng khi chờ (làm nhạt khi chưa có rương), bản mở khi đèn chạy và sau khi trúng, cao 110 px. Lượt quay đầu của mỗi vòng có nắp bật như Hòm may mắn (nhún 0,12 giây rồi bung); các lượt sau rương đã mở sẵn.
- Kiểm thử: `tests/ui_smoke.gd` mua rương, mở vòng, thiếu chìa có lý do, mua chìa, quay, bỏ qua, 17 tỉ lệ còn lại cộng 100%, Escape đóng. Ảnh `captures/2026-12-08/sd18-ruong-than-tai/` (kịch bản `tools/captures/sd18_fortune_chest.gd`): chưa có rương, vòng mới, đang quay, sau 5 lượt, quay đủ 8, ở 960×540 và 640×360.
- Lệch nhỏ: khi đèn đang chạy, dải lượt và số chìa đã nhảy sang lượt kế (lượt đã lưu), chỉ vòng và dải Đã nhận chờ đèn dừng.

### Túi (xong 2026-12-08)

- Túi › Đạo cụ thêm bộ lọc **Hòm** (sau Cường hóa). Hòm may mắn, Rương Thần Tài và Chìa Thần Tài hiện ở Tất cả và Hòm khi có ít nhất 1. Ô chi tiết ghi loại "Hòm", số lượng, công dụng.
- Nút chi tiết: **Mở hòm**, **Mở rương**, **Dùng ở rương**. Bấm thì mở Cửa hàng › Đạo cụ › Hòm ở đúng màn (chìa mở màn rương), không mở thẳng trong Túi, để tỉ lệ luôn hiện trước khi tiêu.
- Bộ lọc nằm ở hàng riêng dưới ô tìm của Túi mới (SD-15); sáu bộ lọc vừa một hàng. Lần đầu làm trên Túi cũ (`86d4fe7`, ô tìm thu còn 222 px), cùng ngày chuyển sang Túi mới khi merge.
- Hòm may mắn trong Túi từng dùng ô đỏ "?" giữ chỗ (`S.box_mark`, nay chỉ còn làm dự phòng khi thiếu ảnh). Từ FC-3, cả ba món dùng hình đã duyệt; `S.material` canh giữa theo vùng có hình nên hòm và rương đóng nằm giữa ô.
- Sửa kèm: Cửa hàng đã ẩn mà màn hòm còn mở thì không nuốt phím Escape nữa.
- Kiểm thử: `tests/ui_smoke.gd` (lọc Hòm đủ ba món, bộ lọc vừa hàng, chìa mở màn rương, hòm mở màn hòm). Ảnh Túi mới `captures/2026-12-08/sd18-hom-tui-moi/` (kịch bản `tools/captures/sd18_bag_boxes.gd`).

## Đồ còn thiếu so với bảng DDTank

Bảng gốc có 80 dòng; Skyline đang thay những món chưa có bằng Vàng, kinh nghiệm hoặc Xu khóa. Làm đủ các món dưới đây thì thay lại dòng tương ứng trong `fortune_chests` (và có thể thêm vào `loot_boxes` của Hòm may mắn). Mỗi món có hình đều qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

| # | Món DDTank | Số dòng gốc | Skyline đang thay bằng | Cần làm để có đủ |
| ---: | --- | ---: | --- | --- |
| 1 | Áo nữ: Áo khoác hoàng đế, Bảo vệ rừng xanh, Tiểu ma tiên | 3 | Không có (chỉ 5 trang phục nam) | Nhân vật nữ và ma-nơ-canh nữ model B, rồi áo nữ |
| 2 | Áo nam hiếm: Áo giáp hoàng đế, Cơn thịnh nộ Sulan, Áo giáp Minotaure, Chiến sĩ dũng cảm | 4 | Mũ, Áo, Tóc, hai Set đang bán | Thêm áo hoặc Set hiếm **chỉ có trong rương** (không bán), để trúng có giá trị riêng |
| 3 | Kính | 0 (Skyline có) | Chưa vào bảng | `glasses_mist`, `glasses_red` có dữ liệu nhưng chưa có hình model B (`Catalog.can_equip` sai) |
| 4 | Trang sức: Chúc phúc, Tinh xảo, Ác ma, Vĩnh cửu (nhẫn) và Thiên Vũ, Cỏ bốn lá, Lam hải, Nhẫn chữ P, Lãng mạn (vòng), mỗi món +1/+2/+3 | 27 | 60 / 150 / 400 Vàng | Ô trang sức mới trong Túi, chỉ số từng món, cường hóa hoặc bậc +1/+2/+3, icon |
| 5 | Châu báu chúc phúc công kích, phòng ngự, thuộc tính | 3 | Bùa bảo vệ, Bùa may 50% | Luật dùng châu báu trong Xưởng (tra `Game.Server` của DDTank41 trước khi chốt), icon |
| 6 | Đá tăng bậc | 1 | Bùa bảo vệ, Bùa may 50% | Hệ nâng bậc trang bị, icon |
| 7 | Bùa ma thuật | 1 | Không có | Tra công dụng trong DDTank41, rồi thêm bùa thứ năm vào `Stones.CHARMS` và icon |
| 8 | Nước kinh nghiệm 1–5 | 5 | 50 / 150 / 500 kinh nghiệm cộng thẳng | Món dùng được trong Túi (hiện cộng ngay khi trúng). Cần nút Dùng trong Túi và icon |
| 9 | Thẻ x2 công trạng, Thẻ x2 kinh nghiệm | 2 | Bỏ | Hệ buff có thời hạn: nhân kinh nghiệm hoặc công trạng sau trận |
| 10 | Card biến sắc | 1 | Bỏ | Hệ đổi màu trang phục |
| 11 | VIP·Lục Bảo Thạch | 1 | Bỏ | Hệ VIP |
| 12 | Vũ khí WOW: Pháo, Lựu đạn, Phi tiêu, Sấm sét, Lu gạch, Giỏ đồ, Tủ thuốc, Túi vũ khí, TV tủ lạnh | 9 | 300 Xu khóa | Bản vũ khí hiếm của ba vũ khí demo (luật và hình riêng), sáu vũ khí còn lại cần luật bắn, đạn, nổ, Pow |
| 13 | Hạn 7 ngày (`ItemValid="7"` ở mọi dòng) | — | Món trúng là vĩnh viễn | Quyết định có dùng hạn cho món trúng không. Shop đã có `days` cho món thuê |
| 14 | Hình Rương Thần Tài, Chìa Thần Tài | — | Xong (FC-3, 2026-12-08) | — |

Ưu tiên gợi ý: 2 và 3 (dùng lại quy trình trang phục sẵn có) → 7 và 8 (nhỏ, chỉ thêm món) → 4, 12 (hệ lớn) → 1, 9, 10, 11 (cần hệ mới).
