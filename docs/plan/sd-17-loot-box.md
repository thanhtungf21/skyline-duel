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

### Khảo sát mọi cơ chế hòm trong hai repo (2026-12-08)

Đọc mã tại DDTank41 `7fcb552` và Gunny Java `65a65c7`, chưa chạy máy chủ. Riêng phần tung lại hũ của Sao may mắn đã đọc lại trực tiếp trong mã. **Cả hai repo đều không có pity.** "Bảng xui xẻo" của DDTank41 chỉ đếm số lần mở hòm để xếp hạng và không bù thưởng. Pity của SD-17 là cơ chế riêng của Skyline Duel.

**DDTank41 dùng hai cách tung chung:**

- **Tung theo ngưỡng** (`ItemBoxMgr.CreateItemBox`): dùng cho hộp quà, rương, quà VIP, Gà đập hộp và đồ rơi trong trận. Cột `Random` là ngưỡng giữ dòng, không phải trọng số, nên tỉ lệ thật khó đọc từ bảng.
- **Giới hạn rơi toàn máy chủ** (`Game.Logic/DropInfoMgr.CanDrop`): mỗi món có số lượng rơi tối đa trong một khung thời gian. Đạt giới hạn thì máy chủ bỏ qua món đó. Chỉ áp dụng cho đồ rơi trong trận và phó bản.

| Cơ chế | Cách nhận và chi phí | Cách tung | Nguồn |
| --- | --- | --- | --- |
| Mở hộp quà trong túi | Dùng vật phẩm hộp, mở nhiều hộp một lần | Tung theo ngưỡng cho từng hộp. Dòng `IsTips` báo toàn máy chủ "Chúc mừng…". Túi đầy thì gửi thư | `Game.Server/Packets/Client/OpenUpArkHandler.cs` |
| Rương may mắn (caddy) | Một số rương cần thêm 4 chìa, hoặc 2 chìa khi có buff trả phí | Ra 1 món vào túi riêng CaddyBag. Túi đầy thì từ chối. Mỗi lần mở cộng 1 vào bộ đếm xui | `LotteryOpenBoxHandler.cs`, `LotteryFinishBoxHandler.cs` |
| Bảng xui xẻo | — | Không tung, không thưởng. Chỉ xếp hạng theo số lần mở caddy | `RequestBadLuckHandler.cs`, `WorldMgr.UpdateCaddyRank` |
| Rương Thần Tài | Vật phẩm rương và chìa | Rút 18 ô không trùng. Quay tối đa 8 lượt, lượt thứ k tốn k chìa. Món đã trúng bị gỡ khỏi vòng | `LotteryRandomSelectHandler.cs` |
| Rương thời gian / cấp | Miễn phí, theo số phút online hoặc khi lên cấp | Tung theo ngưỡng | `UserGetBoxHandler.cs`, `Managers/UserBoxMgr.cs` |
| Rương vàng mua nhanh | N × giá Xu | Chỉ tung 1 lần rồi nhân số Vàng với N | `QuickBuyGoldBoxHandler.cs` |
| Quà VIP hằng ngày | Mỗi ngày một lần | Tung theo ngưỡng trên hộp của cấp VIP | `DailyAwardHandler.cs` |
| Gà đập hộp | Làm mới bảng sớm tốn Xu. Mỗi lần lật sau đắt hơn lần trước. "Mắt đại bàng" cho xem trước | Bảng 18 món không trùng, xáo vị trí. Mỗi bảng 5 lượt lật và 5 lượt xem | `ChickenBoxHandler.cs`, `GameUtils/PlayerActives.cs` |
| Sao may mắn (vòng quay) | 2500 Xu để vào, mỗi lượt quay tốn 1 Sao và cách nhau ít nhất 7 giây | Bảng 14 món, tung theo trọng số thật. Hũ Xu khởi điểm 500 và tăng 15 mỗi lượt. Khi trúng hũ, máy chủ tung lại sang món khác với xác suất 96% (`rand.Next(100) > 3`). Người trúng được báo cho mọi máy chủ | `PlayerActives.GetAward` |
| Hộp rơi trong trận | Miễn phí, bắn trúng hộp để nhặt | Tung theo ngưỡng, kèm giới hạn rơi toàn máy chủ | `BaseGame.CreateBox`, `Player.OpenBox` |
| Lật thẻ cuối trận | 1 lượt miễn phí. Lật thêm tốn 486 Xu (VIP 437) | PvP và PvE dùng hai bảng rơi riêng | `PVPGame.TakeCard`, `PVEGame` |
| Thẻ chưa lật ở PvE và hòm lớn sau boss | Thẻ chưa lật chỉ để hiển thị. Hòm lớn hiện khi màn chơi bật cờ | Thẻ chưa lật chia cố định 10% / 30% / 60% theo bậc hiếm | `PVEGame.SendShowCards`, `PVEGame.ShowBigBox` |

Có lớp dữ liệu Treasure, QiYuan, Pyramid, Dice và CloudBuyLottery nhưng không thấy mã máy chủ nào dùng. Phần vé số trong `ActivityPackageHandler` đã bị chú thích bỏ.

**Gunny Java không có vòng quay, trứng hay gacha.**

| Cơ chế | Cách tung | Ghi chú | Nguồn |
| --- | --- | --- | --- |
| Mở quà: Hòm cấp N, Túi quà phó bản, Thẻ VIP cũ | Máy chủ tự tung. Cấu hình mặc định cho đá 10–35 viên và 10% ra thẻ VIP 1–9 | Có receipt. Khi mở nhiều, máy chủ kiểm tra trước và từ chối khi kho đầy mà không tiêu quà. Popup "Bạn nhận được…" hiện 4 món mỗi trang, không có hoạt ảnh | `backend/src/CloudStore.java` → `giftOpen`, `giftOpenMany`; `client/src/GiftBag.java` |
| Lật thẻ PvP | 9 thẻ chọn 1. Trận đội có 18 thẻ chọn 2. Trận thường chỉ ra Xu. Trận đội: Xu 50%, đá cấp 1 25%, cấp 2 10%, cấp 3 5%, thẻ EXP 8%, VIP 2% | Phải thắng hoặc gây sát thương. Mỗi thẻ chỉ một người lấy | `PvpCardReward`, `PvpCardRules` |
| Lật thẻ phó bản | Tỉ lệ bậc đá theo độ khó. Dễ 65/25/8/2/0, Thường 25/35/25/12/3, Khó 5/15/30/35/15 | Bảng sửa được trong trang quản trị, tổng phải là 100 và được chốt cho từng trận | `ExpeditionCards`, SQL `gunny_stone_grade` |
| Bộ thẻ phó bản Bộ tộc | Xáo bộ thẻ. Độ khó Khó cài sẵn thẻ cánh và thẻ thương | Mỗi lần nhận thêm 1 bùa may | SQL `gunny_tribal` |
| Lộ thẻ chưa lật và tự chọn | Sau khi mọi người đã chọn, các thẻ còn lại được tung chỉ để hiển thị. Quá 12 giây, máy chủ tự chọn giúp | Thẻ lật trong 700 ms (7 khung). Có màn xem trước tỉ lệ từng món | `DeckReveal`, `AutoRewards793`, `client/src/RewardCards780.java`, `DungeonRewardPreview.java` |
| Hòm nhiệm vụ: Hòm đá, Hòm xu, Hòm EXP, Lì xì | Rải đều trong khoảng [min, max] theo seed. Không lặp giá trị cho tới khi đi hết khoảng | Tối đa 96 ô chứa. Vượt sức chứa thì từ chối mà không tiêu quà | `QuestGifts`, `QuestBook`, `docs/QUEST-UI.md` |

Bốn hàm SQL mà `CloudStore.java` gọi không có trong repo, gồm `gunny_gift_open_config` và `gunny_claim_pvp_hf49`. Logic của các luồng này chỉ đọc được qua bản trong bộ nhớ `CloudStore.Memory`. Hàm `gunny_gift_open` trong `GUNNY-ALL.sql` là bản cũ: cho 20–70 đá và cắt bớt khi kho đầy thay vì từ chối.

**Rút ra cho Skyline Duel:**

- Màn xem trước tỉ lệ của Gunny Java cùng hướng với việc SD-17 công khai tỉ lệ. Trọng số cộng dồn dễ hiện tỉ lệ đúng hơn cách tung theo ngưỡng.
- Đã áp dụng receipt và kiểm tra kho trước khi tiêu hòm.
- Phương án B có ba ứng viên:
  - Rương Thần Tài: món đã trúng bị gỡ khỏi vòng, lượt sau đắt hơn lượt trước.
  - Gà đập hộp: lật thẻ trên bảng 18 ô, có lượt xem trước.
  - Sao may mắn: vòng quay có hũ tích lũy. Không nên chép cách tung lại 96% vì gần như vô hiệu hóa hũ.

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
| Mũ Phi công | 10 | 1% | ✓ |
| Áo Tay đua · Áo Cổ động viên (thay Áo Chỉ huy đã ẩn, SD-11 MB-22 A1, 2026-12-18) | 5 mỗi món | 0,5% mỗi món | ✓ |
| Set Nhẫn Giả Gió (hai dòng, thay Set Thuyền trưởng và Trinh sát đã ẩn ngày 2026-12-10) | 5 mỗi dòng | 1% cả hai dòng | ✓ |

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

1. **Hình hòm.** Hiện là ô đỏ có dấu "?" để giữ chỗ. Hình thật phải qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau): duyệt concept, rồi duyệt bản nháp trong game. Hoạt ảnh mở nắp làm cùng lúc với hình. Brief cổng A: `captures/2026-12-08/sd17-hom/BRIEF.md` (ba hướng: rương khí cầu, hộp quà nơ, hòm hải tặc trời; bản đóng và bản mở nắp). Cổng A (2026-12-08): người dùng chọn **hướng A · Rương khí cầu**; cổng B duyệt cùng ngày (`out/ingame/`). **Đã tích hợp:** `art/items/stones/box_lucky.png` và `box_lucky_open.png`; sân khấu vẽ hòm cao 130 px bằng `S.box_sprite`, bản đóng khi chờ (làm nhạt khi hết hòm), bản mở khi các món bay ra. Thẻ Cửa hàng, ô kết quả và Túi dùng `S.material`. **Nắp bật** (phương án A, 2026-12-08): bản đóng nhún xuống 0,12 giây (dẹt 0,88, bè 1,08), đổi sang bản mở khi vươn cao 1,1, nảy về dáng thường trong 0,25 giây (`S.lid_scale`, `S.lid_open`), co giãn quanh đáy. Thay cú rung cũ. Các món bay ra khi nắp bung. Ảnh từng khung: `captures/2026-12-08/nap-bat/` (kịch bản `tools/captures/sd17_lid_pop.gd`).
2. **Túi.** Xong 2026-12-08 cùng SD-18: Túi › Đạo cụ có bộ lọc **Hòm** liệt kê Hòm may mắn, Rương Thần Tài và Chìa Thần Tài. Nút **Mở hòm** đưa sang màn hòm trong Cửa hàng, nơi tỉ lệ hiện trước khi mở; Túi không tự mở hòm.
3. **Phương án B · Rương Thần Tài**: kế hoạch ở [SD-18](sd-18-fortune-chest.md). Theo DDTank 4.1: vòng 18 ô, tối đa 8 lượt quay, lượt thứ k tốn k chìa, món đã trúng bị gỡ khỏi vòng. Cần thêm món Chìa khóa, màn vòng quay và bảng rơi riêng. Gà đập hộp và Sao may mắn là hai ứng viên khác, xem [khảo sát](#khảo-sát-mọi-cơ-chế-hòm-trong-hai-repo-2026-12-08).

## Tiêu chí nghiệm thu

1. Đạo cụ › Hòm bán hòm giá 120 Vàng. Thẻ hiện số hòm đang có.
2. Màn hòm hiện đủ 15 dòng thưởng, tỉ lệ cộng lại đúng 100% và dòng hiếm có đánh dấu.
3. Mở 1 hoặc Mở 10 trừ đúng số hòm, cấp đúng món, ghi một dòng sổ cái. Gửi lại receipt cũ không mở thêm.
4. Sau 9 lần liền không ra món hiếm, lần thứ 10 ra món hiếm. Trang phục đã có đổi thành 150 Vàng.
5. Không cắt hoặc chồng chữ ở 960×540 và 640×360.
6. `loot_box`, `ui_smoke` và các bộ kiểm thử khác đạt.

Trạng thái 2026-12-08: đã tích hợp local, 8 bộ kiểm thử đạt. Hình hòm đã qua hai cổng và tích hợp. Chờ người dùng chơi thử và duyệt ảnh.
