# SD-07 · Dùng đạo cụ là dùng ngay, khóa món chồng chéo

Phản hồi chơi thử 2026-12-15. Trạng thái: **đã chốt D1–D7b và đã làm (2026-12-15), chưa commit, còn chơi thử.** [Kết quả](#kết-quả-triển-khai)

Hiện tại người chơi có thể bấm lại ô đạo cụ hoặc Pow để bỏ chọn và nhận lại thể lực. Yêu cầu mới bỏ cơ chế này. Bấm một món là dùng ngay và không hoàn tác được. Sau khi dùng Pow, Bay, Băng hoặc Hạt nhân, các món chồng chéo phải bị khóa theo cách DDTank41 làm.

## Hiện trạng Skyline

Mô hình hiện tại là "chọn loadout rồi bắn". Chọn món chỉ đặt cờ, đến lúc bắn mới chốt.

| Hành vi | Code | Ghi chú |
| --- | --- | --- |
| Chọn món trừ thể lực, bấm lại thì hoàn | `MatchRules.toggle_item`, [battle/match_rules.gd](../../battle/match_rules.gd) (`can_toggle_item`, `toggle_item`) | Món tăng sát thương nằm trong `damage_items`. +1/+2 dùng `extra_shots`, x3 dùng `spread`, Băng/Bay/Hạt nhân dùng `ammo`. |
| Đổi món thay vì khóa | cùng hàm | Chọn +2 khi đang có +1 thì đổi món và hoàn +1. Chọn Bay khi đang có Băng thì đổi và hoàn Băng. |
| Bật/hủy Pow | `toggle_rage` | Q hoặc nút Nộ bật rồi hủy. Thanh Nộ chỉ bị trừ khi bắn (`fire`). |
| Bỏ lượt hoặc hết giờ thì hoàn | `_next_turn(timed_out)` → `_refund_items` | Món đã chọn được hoàn thể lực. Delay chỉ tính phần còn lại. |
| Lần dùng, hồi chiêu, món thưởng | `fire()` | Lần mua của Băng/Bay/Hạt nhân, hồi Bay 2 lượt và món miễn phí từ bóng thưởng chỉ bị trừ khi bắn. |
| Giao diện | [battle/arena.gd](../../battle/arena.gd) `_toggle_item`, `_toggle_rage`, phím F và Q. [ui/match_hud.gd](../../ui/match_hud.gd) đặt ô ở trạng thái "đang chọn" bằng `item_selected` và làm mờ ô bằng `can_toggle_item`. | Dòng phản hồi có câu "Đã bỏ …" và "Đã hủy Nộ.". |

Luật loại trừ hiện hành ([luật đạo cụ](../rules/health-and-skills.md#đạo-cụ)):

- +1 và +2 loại trừ nhau. x3 dùng kèm được với +1 hoặc +2.
- Các mức tăng sát thương cộng dồn với nhau, với +1/+2/x3 và với Pow.
- Băng, Bay và Hạt nhân là món đổi loại đạn. Ba món này không đi cùng +1, +2, x3, món tăng sát thương hay Pow.
- Pow và x3 loại trừ nhau theo cả hai thứ tự (G5).
- Khiên dùng được với mọi món.

## DDTank41 làm thế nào

Nguồn: [DDTank41 · `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924). Mã món theo [bảng đạo cụ](../design/so-sanh-co-che-tran-ddtank-gunny.md#7-đạo-cụ-trận-ddtank41-cách-triển-khai): 10001 +2, 10002 +1, 10003 x3, 10004–10008 tăng sát thương, 10015 Băng, 10016/10025 Bay, 10022 Nguyên tử, 10024 POW.

**Không có hoàn tác.** Client gửi lệnh dùng món ngay khi bấm. Máy chủ trừ thể lực (`Property4`), cộng Delay (`Property5`) và áp hiệu ứng ngay. Không có lệnh bỏ dùng. Bỏ lượt hoặc hết giờ cũng không hoàn.

- `Game.Logic/Cmd/PropUseCommand.cs` → `HandleCommand`
- `Game.Logic/Phy/Object/Player.cs:2784` → `UseItem(item, place)`
- POW: `Player.cs:2851` → `UseSpecialSkill` đặt đạn đặc biệt và `SetDander(0)` ngay lúc dùng.

**Khóa ở máy chủ.**

- **Đạn đặc biệt khóa gần hết đạo cụ.** `Player.CanUseItem` (`Player.cs:537`) từ chối mọi món ngoài `AllowedItems` (`Player.cs:116`: hồi máu, ẩn thân, kích nộ, chống đào hố) khi đạn đang nạp là đạn đặc biệt. Băng (đạn 1), Bay (đạn 3) và POW của vũ khí đều là đạn đặc biệt (`SqlDataProvider/Data/BallInfo.cs:49` → `IsSpecial`). Vì vậy sau POW, Băng hoặc Bay thì không dùng được +1, +2, x3 hay tăng sát thương.
- **Nguyên tử không khóa gì.** `ABombSpell` đặt đạn 4. Đạn 4 không nằm trong `IsSpecial`, nên trước hay sau Nguyên tử vẫn dùng được +1, +2, x3 và tăng sát thương. Đạn giữ nguyên cho mọi phát trong lượt và chỉ trở về đạn thường ở lượt sau (`Player.cs:2132`), nên Nguyên tử + x3 bắn ba viên nguyên tử.
- **Nhóm +1/+2/x3 tối đa hai lần dùng.** `Player.CheckCanUseItem` (`Player.cs:605`) và client `pushUseProp` (`LocalPlayer.as:681`) cho dùng tổng cộng hai lần trong nhóm, ví dụ +1 với +2, +1 với x3, +2 với x3. Hai bên cũng cho dùng cùng một món +1 hoặc +2 hai lần. Hiệu ứng cộng dồn: `ShootCount` cộng số lượt bắn thêm, hệ số mỗi viên nhân 0,9 cho +1 và 0,6 cho +2 (`AddAttackSpell`). x3 chỉ dùng một lần.
- **POW, Bay với x3.** `CheckCanUseItem` chặn x3 khi đã dùng POW (10024) hoặc Bay (10025), và chặn Bay khi đã dùng x3 hoặc POW.
- **+1, +2, x3 khóa Bay.** `PropUseCommand` đặt `CanFly = false` khi dùng một trong ba món này.
- **Món dùng sau có thể xóa món dùng trước.** Băng (10015) hoặc Bay (10016) đặt lại `ShootCount = 1` và `BallCount = 1`, nên dùng +1 rồi Băng thì +1 mất phí. Băng, Bay hoặc POW dùng sau Nguyên tử thì thay đạn, Nguyên tử mất phí.

**Khóa ở client** (`Source Flash/src/game/model/LocalPlayer.as`):

| Dùng món | Ô bị khóa ngay | Hàm |
| --- | --- | --- |
| POW | POW, Bay, x3 | `useSpellKillImp` :793 |
| x3 | x3, POW | `useThreeKillImp` :773 |
| Bay | Bay, thanh đạo cụ phải, POW | `useFlyImp` :434 |
| Lần dùng thứ hai trong nhóm +1/+2/x3 | Cả ba món | `pushUseProp` :681 → `sendProp`, `RightPropBar.__setEnable` |
| Bất kỳ món nào | Ô thiếu thể lực bị mờ | `RightPropBar.as:163` |

Đầu mỗi lượt, `LocalPlayer.isAttacking` (:379) bật lại các ô.

**Tóm lại.** DDTank41 khóa theo thứ tự dùng. POW, Băng và Bay khóa mọi món tấn công dùng sau chúng. Các món dùng trước vẫn giữ hiệu lực, trừ các trường hợp mất phí ở trên.

## Quyết định

| Mã | Câu hỏi | Kết quả |
| --- | --- | --- |
| D1 | Pow cũng bỏ hoàn tác? | **Đã chốt.** Pow trừ hết thanh Nộ ngay khi bật, như `UseSpecialSkill`. Phát bắn vẫn cộng 10 Nộ như cũ. |
| D2 | Sau Pow có khóa +1, +2 và tăng sát thương không? | **Đã chốt: không khóa** (người dùng đổi so với DDTank41). Sau Pow chỉ khóa x3 trong nhóm món tấn công; +1, +2 và +% dùng trước hay sau Pow đều được. Băng, Bay, Hạt nhân vẫn loại trừ Pow theo cả hai thứ tự. |
| D3 | Bỏ lượt hoặc hết giờ có hoàn không? | **Đã chốt: không hoàn.** Delay của lượt tính cả thể lực đã dùng. Thanh Nộ đã tiêu thì mất. |
| D4 | Lần mua, hồi Bay và món thưởng bị trừ lúc nào? | **Đã chốt: lúc dùng.** Hồi Bay 2 lượt tính từ lượt dùng. |
| D5 | Có hỏi xác nhận trước khi dùng không? | **Đã chốt: không.** Bấm ô, F hoặc Q là dùng ngay. |
| D6 | Hạt nhân có còn là "món đạn" loại trừ mọi món? | **Đã chốt: như DDTank41.** Hạt nhân dùng kèm được +1, +2, x3, +% theo thứ tự bất kỳ. Mọi viên trong lượt là đạn hạt nhân, mỗi viên vẫn nhân hệ số +1/+2/x3. Hạt nhân vẫn loại trừ Băng, Bay và Pow theo cả hai thứ tự, để không có món dùng sau làm mất món dùng trước. |
| D7 | +1 và +2 có dùng cùng nhau? | **Đã chốt: như DDTank41.** Nhóm +1/+2/x3 cho tối đa hai món trong một lượt: +1 với +2, +1 với x3, hoặc +2 với x3. +1 với +2 bắn 4 phát, mỗi viên × 0,9 × 0,6 = 0,54. **D7b đã chốt: như DDTank41**, +1 hoặc +2 được dùng hai lần (+1 hai lần: 3 lượt bắn × 0,81; +2 hai lần: 5 lượt × 0,36). |

## Luật mới

1. **Dùng là chốt.** Bấm ô hoặc phím thì trừ thể lực, ghi món vào lượt và cập nhật Delay dự kiến ngay. Bấm lại ô đã dùng thì không có tác dụng. HUD hiện ô ở trạng thái **Đã dùng**. Pow trừ Nộ ngay (D1). Bỏ lượt hoặc hết giờ không hoàn (D3). Lần mua, hồi Bay và món thưởng bị trừ lúc dùng (D4). Không hỏi xác nhận (D5).
2. **Không đổi món.** Bỏ cách đổi +1↔+2 và đổi giữa các món đạn. Dùng một món thì khóa món loại trừ với nó.
3. **Khóa ngay khi dùng.** Áp dụng khi dùng Pow, Băng, Bay, Hạt nhân hoặc món thứ hai của nhóm +1/+2/x3. Không bao giờ để người chơi dùng một món làm mất hiệu lực món đã dùng trước đó.
4. **Hiển thị.** Ô bị món đã dùng khóa chuyển đen trắng và có ổ khóa ở góc phải trên, tooltip ghi món gây khóa. Ô thiếu thể lực, hết lần hoặc đang hồi chỉ mờ đi. Ô đã dùng giữ viền chọn.

Ma trận khóa. Mỗi dòng là món vừa dùng, mỗi cột là món còn dùng được hay không trong lượt đó. ✓ là dùng được, ✗ là bị khóa, — là chính món đó (đã dùng).

| Đã dùng ↓ / Muốn dùng → | +1 | +2 | x3 | +% sát thương | Pow | Băng | Bay | Hạt nhân | Khiên |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| +1 | — | ✓¹ | ✓¹ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ |
| +2 | ✓¹ | — | ✓¹ | ✓ | ✓ | ✗ | ✗ | ✓ | ✓ |
| x3 | ✓¹ | ✓¹ | — | ✓ | ✗ | ✗ | ✗ | ✓ | ✓ |
| +% sát thương | ✓ | ✓ | ✓ | ✓ mức khác | ✓ | ✗ | ✗ | ✓ | ✓ |
| Pow | ✓ | ✓ | ✗ | ✓ | — | ✗ | ✗ | ✗ | ✓ |
| Băng | ✗ | ✗ | ✗ | ✗ | ✗ | — | ✗ | ✗ | ✓ |
| Bay | ✗ | ✗ | ✗ | ✗ | ✗ | ✗ | — | ✗ | ✓ |
| Hạt nhân | ✓ | ✓ | ✓ | ✓ | ✗ | ✗ | ✗ | — | ✓ |
| Khiên | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | — |

¹ Chỉ khi nhóm +1/+2/x3 chưa đủ hai lần dùng. +1 và +2 cũng dùng lại được chính nó (D7b), x3 chỉ một lần.

Mỗi mức tăng sát thương (10/20/30/40/50%) dùng được một lần mỗi lượt, các mức khác nhau cộng dồn như hiện nay. Ô còn bị khóa khi thiếu thể lực, hết lần dùng, Bay đang hồi, hoặc phòng tắt đạo cụ.

So với luật hiện hành:

- +1 và +2 dùng cùng nhau, hoặc một món dùng hai lần (D7, D7b).
- Hạt nhân dùng kèm +1, +2, x3, +% được (D6).
- Bỏ hoàn tác, bỏ đổi món, bỏ hoàn thể lực khi hết giờ.

**Ngân sách và cân bằng.** Thể lực đầy là 240, cộng thêm theo Nhanh nhẹn (`stamina_for_agility`). Các tổ hợp mới đều trong khung sát thương mỗi lượt đã có:

| Tổ hợp | Thể lực | Hệ số tổng nếu trúng hết |
| --- | --- | --- |
| +1 + +2 (mới) | 220 | 4 phát × 0,54 = 2,16 |
| +2 + x3 (đang có) | 220 | 3 phát × 3 viên × 0,6 × 0,5 = 2,7 |
| Hạt nhân + +1 (mới) | 260 | 2 phát × 0,9, mỗi phát vùng nổ hạt nhân |
| Hạt nhân + +% thấp (mới) | 200–230 | 1 phát hạt nhân × (1 + %) |

Hạt nhân kèm +1, +2 hoặc x3 cần thể lực từ 260, nên chỉ làm được khi có thêm Nhanh nhẹn hoặc khi Hạt nhân là món thưởng miễn phí từ bóng. Đây là tổ hợp cần chơi thử để cân bằng.

## Thay đổi (đã làm)

**Luật trận** ([battle/match_rules.gd](../../battle/match_rules.gd), không phụ thuộc giao diện):

- Đổi `can_toggle_item`/`toggle_item` thành `can_use_item`/`use_item`. `use_item` chỉ thêm món, không bỏ món, không đổi món và không hoàn. `item_selected` đổi thành `item_used` (đã dùng trong lượt).
- Thay `extra_shots` (0/1/2) bằng danh sách món bắn thêm đã dùng. Số phát thêm là tổng, hệ số viên là tích 0,9 và 0,6 (D7). Cập nhật `_volley_scale`, `rounds_left`, `_lock_shot_buffs` và HUD đọc `extra_shots`.
- Bỏ điều kiện "món đạn không đi cùng" cho Hạt nhân (D6). Kiểm mọi phát và mọi viên x3 trong lượt đều dùng vùng nổ và hố hạt nhân.
- Đổi `can_toggle_rage`/`toggle_rage` thành `can_use_rage`/`use_rage`. `use_rage` trừ Nộ ngay (D1) và khóa món theo D2.
- Viết lại điều kiện theo ma trận. Thêm `item_block_reason(item)` trả lý do khóa cho HUD: đã dùng, loại trừ với món nào, đã đủ hai món trong nhóm, thiếu thể lực, hết lần, đang hồi.
- Chuyển phần trừ lần mua, hồi Bay và món thưởng từ `fire()` sang `use_item` (D4).
- Bỏ `_refund_items` khỏi `_next_turn(timed_out)` (D3). `set_skills_enabled` và `reset_target` của phòng tập vẫn nạp lại thể lực và xóa món như cũ.
- Khi lên mạng, mỗi lần dùng là một lệnh riêng như DDTank41 lệnh 32. Máy chủ không phải kiểm cả loadout gửi kèm phát bắn.

**Điều khiển và HUD:**

- [battle/arena.gd](../../battle/arena.gd): đổi `_toggle_item`/`_toggle_rage` thành dùng món. Bỏ câu "Đã bỏ …" và "Đã hủy Nộ.". F và Q chỉ dùng món, không hủy.
- [ui/match_hud.gd](../../ui/match_hud.gd) (ô đạo cụ ở :780 và :1332, nút Nộ ở :686, buff ở :1115):
  - Ô đã dùng hiện trạng thái **Đã dùng** và không bấm lại được.
  - Ô bị khóa hiện lý do trong tooltip.
  - Buff hiện được cả +1 và +2 cùng lúc.
  - Nhánh `sd-02/hud-pha-4` chưa merge cũng sửa `match_hud.gd` nhưng chỉ đổi bản đồ nhỏ, không đụng ô đạo cụ. Vẫn cần merge trước hoặc rebase sau để tránh xung đột.

**Test:** [tests/match_rules_items.gd](../../tests/match_rules_items.gd) có khoảng 150 chỗ gọi toggle, hoàn thể lực và đổi món. Viết lại theo ma trận và thêm các test sau:

- Từng ô ✗ và ✓ theo cả hai thứ tự dùng.
- +1 với +2 bắn 4 phát, hệ số 0,54. Món thứ ba của nhóm bị khóa.
- Hạt nhân với +1 và với x3, mọi viên có vùng nổ hạt nhân.
- Hết giờ không hoàn (D3).
- Trừ lần mua và hồi Bay lúc dùng (D4).

Sửa cả [tests/ui_smoke.gd](../../tests/ui_smoke.gd) và [tests/hud_ruler_readout.gd](../../tests/hud_ruler_readout.gd).

**Tài liệu cập nhật cùng đợt:**

- [Luật đạo cụ](../rules/health-and-skills.md#đạo-cụ): mục chọn món, kết hợp, Hạt nhân và Nộ.
- [Diễn biến trận](../rules/match-flow.md): câu "không được hoàn khi bỏ chọn".
- [SD-07](sd-07-items.md): bước 1, chọn món trừ ngay, bỏ chọn hoàn.
- Câu "Skyline cho bỏ chọn và hoàn; nên giữ" trong [so sánh cơ chế](../design/so-sanh-co-che-tran-ddtank-gunny.md#điểm-triển-khai-đáng-học).

## Nghiệm thu

- Bấm ô đã dùng, hoặc bấm lại F hay Q, thì không có tác dụng và không hoàn thể lực. Ô hiện **Đã dùng**.
- Mọi ô ✗ trong ma trận bị mờ ngay sau khi dùng món ở dòng tương ứng, và tooltip ghi đúng lý do. Kiểm cả hai thứ tự dùng của mỗi cặp.
- Sau Băng hoặc Bay chỉ còn Khiên dùng được. Sau Pow vẫn dùng được +1, +2, +% và Khiên; x3, Băng, Bay, Hạt nhân bị khóa.
- +1 với +2 bắn 4 phát. Hạt nhân đi kèm +1, +2, x3 thì mọi viên đều là đạn hạt nhân.
- Bỏ lượt hoặc hết giờ sau khi dùng món thì không hoàn, và Delay tính đúng thể lực đã dùng.
- Lần mua, hồi Bay và món thưởng bị trừ lúc dùng.
- `match_rules_items`, `ui_smoke`, `hud_ruler_readout` đạt. Có bản render Xvfb thanh đạo cụ ở trạng thái Đã dùng và bị khóa, ở 960×540 và 640×360.

## Kết quả triển khai

Làm 2026-12-15 trên nhánh `fix/phan-hoi-choi-thu-20261214`, chưa commit.

- **Luật** ([battle/match_rules.gd](../../battle/match_rules.gd)): `use_item`, `can_use_item`, `item_block` (enum `Block`: PHASE, OFF, USED, CHARGES, CONFLICT, STAMINA), `item_conflicts`, `item_used`, `item_uses`, `extra_group_uses`, `extra_shot_scale`; `use_rage`, `can_use_rage`, `rage_block`, `rage_conflicts`. `extra_items` giữ từng lần dùng +1/+2, `extra_shots` là tổng lượt bắn thêm. Bỏ `_refund_items`.
- **Điều khiển** ([battle/arena.gd](../../battle/arena.gd)): `_use_item`, `_use_rage`; dòng phản hồi "Đã dùng …".
- **HUD** ([ui/match_hud.gd](../../ui/match_hud.gd), [ui/item_icon.gd](../../ui/item_icon.gd), [ui/grayscale.gdshader](../../ui/grayscale.gdshader)): `ItemIcon.set_locked` đổi ảnh sang đen trắng bằng shader và vẽ ổ khóa góc phải trên, co theo cỡ ô. Tooltip lấy lý do từ `item_block`. Tooltip Nộ ghi không hủy được và món gây khóa. Hướng dẫn trong trận cập nhật chữ.
- **Test:** `match_rules_items`, `ui_smoke`, `hud_ruler_readout`, `hud_readable_sizes`, `hud_seats_hp`, `hud_wind_clock` đạt. Thêm test +1 với +2 (4 lượt, 0,54), +1 hai lần (0,81), nhóm đầy khóa x3, Hạt nhân kèm +1 và x3 với mọi viên là đạn hạt nhân, Pow trừ thanh ngay và không hủy, bỏ lượt và hết giờ không hoàn.
- **Ảnh render:** `tools/captures/sd07_dao_cu_khoa.gd` chụp ba tình huống (Pow + +1, +1 + +2, Băng) ở 960×540 và 640×360 vào `captures/2026-12-15/sd07-dao-cu-khoa/`. Ở 640 ổ khóa nhỏ (khoảng 6 px) nhưng ô đen trắng vẫn tách rõ khỏi ô chỉ mờ.
- **Còn:** chơi thử cảm giác bấm là chốt và cân bằng tổ hợp mới (+2 hai lần, Hạt nhân kèm +1/x3 khi đủ thể lực).
