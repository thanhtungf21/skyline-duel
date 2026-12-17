# Cơ chế trận: Skyline Duel so với DDTank41 và gunny-online

Tra ngày 2026-12-14 trên [DDTank41 · `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924) và [gunny-online · `65a65c7`](https://github.com/khang001108/gunny-online-main/tree/65a65c7c599a550249f15be5bfb136cac5163145), đối chiếu với [`battle/match_rules.gd`](../../battle/match_rules.gd) trên `dev` (`2d34da7`). Cách mở hai repo ở [hướng dẫn tra mã](gunny-reference-sources.md#tra-hai-repo-bằng-codex-hoặc-claude).

Trang này chỉ ghi tham chiếu. Phần nào được chọn để làm thì chốt trong [SD-12](../plan/sd-12-gunny-mechanics.md) hoặc [SD-07](../plan/sd-07-items.md), rồi mới cập nhật [luật hiện hành](../rules/README.md).

**Nguồn số liệu.** Thông số đạo cụ DDTank41 lấy từ bản sao lưu `GameAdmin/Backup/XMLReader/XMLImport/TemplateAlllist.xml`. Dữ liệu chạy thật nằm trong tệp `.bak` của SQL Server nên có thể khác. Bản sao lưu `BallList.xml` không có cột `Delay` của đạn. `Property8` (Delay của vũ khí) bằng 0 ở mọi vũ khí trong bản sao lưu.

Viết tắt trong liên kết: **D** là DDTank41, **G** là gunny-online. Đường dẫn DDTank41 bắt đầu từ `Game.Logic/`.

## 1. Tóm tắt khác biệt

| Cơ chế | DDTank41 | gunny-online | Skyline hiện tại |
| --- | --- | --- | --- |
| Thứ tự lượt | Delay | Xoay vòng, không có Delay | Delay |
| Delay của đạo cụ | Cộng ngay lúc bấm, mỗi món một mức (`Property5`) | – | `6 × thể lực đã tiêu`, cộng lúc nhả |
| Delay khi bỏ lượt | +100 | – | Cộng nguyên Delay gốc như bắn thường |
| Delay theo thời gian ngắm | +20 mỗi giây, tối đa `timeType × 20` | – | Không có |
| +1/+2 | Mỗi món tối đa 2 lần, cộng dồn số lượt bắn | +2 tối đa 2 lần | Loại trừ nhau, mỗi món 1 lần |
| Băng trúng người bắn | Có | Không | Không |
| Người đang bị Băng bị bắn | Mất 0 HP, tan băng | Mất ½, tan băng | Mất đủ, tan băng |
| Sát thương ở mép vùng nổ | Còn 75% | Còn 35% | Còn 0% |
| Tự trúng hoặc trúng đồng đội | Tối đa còn 1 HP | Chết được | Tối đa còn 1 HP (2026-12-15) |
| Cả hai về 0 cùng loạt | Người đang bắn thắng | Hòa | Người bắn thắng (2026-12-15) |
| Trần sát thương | Không có | 80% HP tối đa mỗi lượt khi hai bên tương đương | Không có (bỏ trần hệ số ×2,5 ngày 2026-12-16) |
| Góc bắn trên dốc | Không cộng dốc | Cộng góc dốc 0–65° | Đo theo phương ngang sân |
| Hoàn đạo cụ | Không, bấm là mất thể lực và Delay | Không | Bỏ chọn trước khi nhả thì hoàn |

## 2. Delay (DDTank41)

### Công thức gốc

`GetTurnDelay = (int)(1600 − 1200 × Nhanh / (Nhanh + 1200) + Công / 10)`. [D `Phy/Object/TurnedLiving.cs:161`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/TurnedLiving.cs#L161)

Skyline dùng cùng công thức (`turn_delay`), nhưng Công lấy từ `(attack_multiplier − 1) × 1000`.

### Các lần cộng Delay trong một lượt

Mọi khoản đi qua `AddDelay`. [D `TurnedLiving.cs:132`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/TurnedLiving.cs#L132)

| Thời điểm | Cộng | Mã |
| --- | --- | --- |
| Đầu trận | Đặt Delay bằng `GetTurnDelay()`, nên người Nhanh cao hoặc Công thấp đi trước | [`TurnedLiving.Reset` :119](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/TurnedLiving.cs#L119) |
| Bắt đầu lượt của mình | `+GetTurnDelay()` | [`Player.StartAttacking` :2640](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2640) |
| Bấm một đạo cụ | `+Property5` của món, cộng ngay và không hoàn | [`Player.UseItem` :2784](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2784) |
| Bắt đầu tích lực (lệnh 96) | `+min(số giây đã ngắm, timeType) × 20` | [`Player.PrepareShoot` :2169](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2169) |
| Viên cuối của loạt rời nòng | `+Delay của đạn + Property8 của vũ khí` | [`Player.Shoot` :2493](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2493) |
| Bỏ lượt (lệnh 12) | `+100`, kèm +20 Nộ | [`Player.Skip` :2546](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2546) |
| Lượt bị bỏ vì Băng | `+GetTurnDelay()` | [`TurnedLiving.PrepareSelfTurn` :144](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/TurnedLiving.cs#L144) |

**Giới hạn thời gian ngắm** dùng `GetTurnWaitTime()`. Hàm này trả về `m_timeType` (1–6), không phải số giây, nên khoản cộng tối đa chỉ 20–120. [D `BaseGame.cs:1594`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L1594). Có thể đây là lỗi: hàm cùng tên có tham số ở dòng 1580 trả về số giây.

### Chọn người đi kế

[D `BaseGame.FindNextTurnedLiving` :491](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L491)

1. Lấy ngẫu nhiên một người còn sống làm mốc.
2. Duyệt danh sách, đổi sang người có Delay **nhỏ hơn hẳn**. Khi bằng nhau, người được lấy ngẫu nhiên giữ lượt nếu thuộc nhóm thấp nhất; nếu không, người đứng trước trong danh sách giữ lượt.
3. `MinusDelays(current.Delay)` trừ Delay của người được chọn khỏi tất cả. [D `PVPGame.cs:618`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L618)
4. Gió chỉ đổi khi người nhận lượt có `VaneOpen` (cấp ≥ 9 hoặc bot).

### So với Skyline

- Trong 1v1, cộng Delay gốc ở đầu lượt hay cuối lượt cho cùng kết quả. Skyline cộng sau loạt, DDTank cộng lúc bắt đầu lượt.
- Hòa Delay: Skyline cho người vừa được chọn nhường lượt, không có ngẫu nhiên.
- **Thứ tự lượt là phép tính ẩn (rà 2026-12-15).** DDTank41 giữ Delay ở máy chủ. Gói sang lượt `BaseGame.SendGameNextTurn` chỉ gửi người đang đi, gió, giờ ngắm, máu, thể lực, nộ, số lần bay và `TurnIndex`, không gửi Delay hay thứ tự lượt. Khi một người được đi liền, máy chủ gửi tin "Người chơi X nhận được thêm 1 lần tấn công" sau khi việc đã xảy ra. Client có hiện "lượt/tối đa" trên thanh tiêu đề minimap, nhưng số này lấy từ dữ liệu màn PvE (`MissionInfo`), chưa xác minh trận PvP có hiện không. gunny-online 7.9.22 không có Delay: `Battle.next()` chuyển sang người kế còn sống, gói đồng bộ chỉ gửi `turn` và `active`. Skyline làm theo: HUD chỉ hiện số lượt, không dự báo ai đi tiếp. Khi cùng một ghế ngắm hai lượt liền, băng "Đến lượt" ghi thêm "Được thêm một lượt" ([SD-02 pha 3](hub-and-hud.md#số-lượt-và-thứ-tự-lượt-ẩn-sd-02-pha-3-2026-12-15)). [D `BaseGame.cs:2190`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BaseGame.cs#L2190) · [D `PVPGame.cs:612`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L612) · [D `SmallMapTitleBar.as:192`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/smallMap/SmallMapTitleBar.as#L192) · [G `Battle.java:456`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L456)
- **Bỏ lượt:** DDTank cộng gốc + 100, còn bắn cộng gốc + Delay của đạn. Bỏ lượt vì vậy rẻ hơn bắn. Skyline cộng gốc như nhau nên bỏ lượt không có lợi gì về thứ tự lượt.
- **Đạo cụ:** DDTank cộng Delay ngay lúc bấm và không hoàn. Skyline cho bỏ chọn và hoàn thể lực trước khi nhả, rồi mới tính Delay.

So sánh Delay của từng món (Skyline tính `6 × thể lực`):

| Món | Thể lực | Delay DDTank41 | Delay Skyline |
| --- | --- | --- | --- |
| +1 | 110 | 500 | 660 |
| +2 | 110 | 600 | 660 |
| x3 | 110 | 600 | 660 |
| +50% | 85 | 400 | 510 |
| +40% | 80 | 340 | 480 |
| +30% | 70 | 200 | 420 |
| +20% | 55 (Skyline 60) | 150 | 360 |
| +10% | 50 | 70 | 300 |
| Băng | 150 | 700 | 900 |
| Bay | 150 | 200 | 900 |
| Hạt nhân | 110 (Skyline 150) | 700 | 900 |

Chênh nhiều nhất ở Bay (×4,5) và các mức tăng sát thương nhỏ. Muốn bám DDTank thì thêm bảng `ITEM_DELAYS` cạnh `ITEM_COSTS` và cộng theo món thay cho `DELAY_STAMINA_WEIGHT`.

## 3. +1 và +2 (DDTank41)

**Dữ liệu.** 10001 (+2) và 10002 (+1) cùng có `Property1 = 14` (ADDATTACK), 110 thể lực. `Property2` là số lượt bắn thêm. Delay lần lượt 600 và 500.

**Hiệu ứng** ([D `Spells/FightingSpell/AddAttackSpell.cs`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Spells/FightingSpell/AddAttackSpell.cs)):

- Tăng `ShootCount` thêm `Property2`.
- Nhân `CurrentShootMinus` với 0,6 cho +2 hoặc 0,9 cho +1. Hệ số này **nhân dồn**: dùng +1 hai lần còn 0,81, dùng +2 hai lần còn 0,36.
- Khi đạn đang nạp là Băng (1), Bay (3) hoặc đạn hồi máu (5), món không cộng lượt mà đặt lại `ShootCount = 1`.

**Giới hạn tổ hợp** ([D `Player.CheckCanUseItem` :605](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L605)):

| Món | Bị chặn khi |
| --- | --- |
| +2 | Đã dùng +2 hai lần, hoặc đã dùng cả x3 và +1 |
| +1 | Đã dùng +1 hai lần, hoặc đã dùng cả x3 và +2 |
| x3 | Đã có POW (10024) hoặc Bay (10025), hoặc đã dùng cả +1 và +2 |
| Bay 10025 | Đã có x3 hoặc POW |

- Bộ đếm `ItemFightBag` chỉ tạo một lần khi khởi tạo người chơi ([:463](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L463)) và không thấy chỗ xóa. Theo mã, giới hạn "2 lần" vì vậy tính **cho cả trận**, không phải mỗi lượt. Chưa rõ đây là chủ ý hay lỗi. `CheckCanUseItem` còn tăng bộ đếm trước khi kiểm thể lực.
- Dùng +1, +2 hoặc x3 thì tắt Bay trong lượt (`CanFly = false`). [D `Cmd/PropUseCommand.cs:68`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/PropUseCommand.cs#L68)
- Đầu lượt đặt lại `ShootCount = 1` và `BallCount = 1` ([`Player.cs:2123`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2123)). `PrepareNewTurn` đặt lại `CurrentDamagePlus` và `CurrentShootMinus` về 1 ([`Living.cs:1570`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L1570)).

**Bắn nhiều lượt.** Mỗi lệnh bắn từ client trừ `m_shootCount` một lần. Chỉ khi về 0 mới kết thúc lượt, cộng Delay của đạn và +20 Nộ, nên một loạt chỉ tính một lần nhả. [D `Player.Shoot` :2414](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2414). Máy chủ không kiểm khoảng cách giữa các lượt bắn. Nhịp 1.000 ms do client giữ, như Skyline đã làm ở GM-14.

**x3 (10003, ADDBALL)** ([D `AddBallSpell.cs`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Spells/FightingSpell/AddBallSpell.cs)):

- Đặt `BallCount = 3` và nhân `CurrentDamagePlus` với 0,5.
- Các mức tăng sát thương lại **cộng** vào `CurrentDamagePlus`, nên thứ tự bấm đổi kết quả: +50% rồi x3 cho `(1 + 0,5) × 0,5 = 0,75`, còn x3 rồi +50% cho `0,5 + 0,5 = 1,0`.
- Ba viên trong `Living.ShootImp`: viên 0 giữ lực và góc; viên 1 lực ×0,9, góc −5°; viên 2 lực ×1,1, góc +5°. [D `Living.cs:1761`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L1761)

**So với Skyline.** Skyline chỉ cho một trong +1/+2, mỗi món một lần. +1/+2 tính theo bảng `EXTRA_SHOT_SCALE` cố định, x3 nhân 0,5 riêng, nên không phụ thuộc thứ tự bấm (lệch có chủ ý, chốt 2026-12-16: x3 với +50% luôn ra 0,75 mỗi tia). Pow nhân với tổng `1 + Σ%` như DDTank `StuntCommand` (đổi 2026-12-16). Ba tia Skyline lệch ±6° và chỉnh vận tốc để rơi cùng chỗ. Nếu muốn mở cho dùng +1/+2 hai lần, phải chốt trần số lượt bắn: DDTank cho tối đa 1 + 2 + 2 = 5 lượt, gunny-online cũng dừng ở 5.

## 4. Đạn Băng (DDTank41)

**Dữ liệu.** 10015, `Property1 = 2` (FROST), 150 thể lực, Delay 700. Hiệu ứng nạp đạn số 1 bằng `SetBall(1)` ([D `Spells/NormalSpell/FrostSpell.cs`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Spells/NormalSpell/FrostSpell.cs)). Đạn 1 thuộc loại `FORZEN` và là đạn đặc biệt (`BallInfo.IsSpecial`), nên không đào hố.

**Khi nổ** ([D `SimpleBomb.cs:118`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L118)):

- Gọi `IceFronzeEffect(2).Start` cho **mọi người chơi trong bán kính**, kể cả người bắn và đồng đội. Đạn Băng không gây sát thương. [:145](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L145)
- Người đang bị Băng mà trúng thêm Băng thì chỉ đặt lại bộ đếm về 2. Không có miễn Băng.

**Đếm lượt** ([D `Effects/IceFronzeEffect.cs`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Effects/IceFronzeEffect.cs)):

- Mỗi lần tới lượt người bị Băng, `PrepareSelfTurn` cộng `GetTurnDelay()` trước. Sau đó `BeginSelfTurn` trừ bộ đếm, và hiệu ứng dừng khi bộ đếm < 0.
- Bộ đếm 2 đi qua 2 → 1 (bỏ lượt) → 0 (bỏ lượt) → −1 (tan, được đánh), nên mất đúng 2 lượt.
- Ở lượt tan băng, người đó vẫn bị cộng Delay của lượt bỏ, rồi `StartAttacking` cộng thêm Delay gốc lần nữa.
- `PVPGame` chỉ gọi `StartAttacking` khi `!IsFrost`. Lượt bị bỏ không có thể lực, không bắn, không đi. [D `PVPGame.cs:618-626`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L618-L626)

**Bị bắn khi đang Băng.** `Living.TakeDamage` chỉ trừ máu khi `!IsFrost`. Người bị Băng mất **0 HP**, rồi cuối hàm dừng Băng, Ẩn thân và Chống đào hố. [D `Living.cs:2124`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L2124). Hồi máu cũng làm tan Băng. Theo đó, Băng của DDTank là lớp khiên một lần: bắn vào người bị Băng chỉ phá băng mà không mất máu.

**So với Skyline:**

| Điểm | DDTank41 | Skyline |
| --- | --- | --- |
| Ai bị Băng | Mọi người trong vùng nổ, kể cả người bắn | Chỉ đối thủ |
| Trúng đạn khi đang Băng | 0 HP, tan băng | Đủ sát thương, tan băng (GM-5) |
| Delay lượt bị bỏ | `+gốc` | `max(delay + gốc, delay đối thủ)` |
| Băng chồng Băng | Đặt lại 2 lượt | `FREEZE_IMMUNE_TURNS = 0`, cũng đặt lại |

Nhờ luật `max(...)`, Skyline luôn cho đối thủ chen đúng một lượt giữa hai lần bị bỏ. DDTank không có khóa này: người bắn Nhanh cao có thể chen nhiều lượt hơn. Nếu đổi sang luật 0 HP của DDTank thì Băng thành món phòng thủ cho đối thủ, nên cân lại giá 150.

## 5. Trần sát thương

**DDTank41 không có trần sát thương mỗi lượt** và cũng không có trần hệ số. Các giới hạn có trong mã:

- Mỗi lớp giáp giảm tối đa 95%: `0,95 × v / (k + v)`. [D `SimpleBomb.MakeDamage` :478](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L478)
- Trong bán kính, sát thương nhân `1 − d / R / 4`, mép còn 75%. Ngoài bán kính bằng 0. [:509](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L509)
- Tự trúng và trúng đồng đội tối đa còn 1 HP. [D `Player.TakeDamage` :2733](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2733)
- Chí mạng cộng `(0,5 + May × 0,00015) × sát thương`. Tỉ lệ `May × 45 / (800 + May) ≥ Random.Next(100)`, nên May 0 vẫn có 1%. [D `Living.MakeCriticalDamage` :722](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L722)
- Hệ số tổng là `CurrentDamagePlus × CurrentShootMinus`, không có trần.

**gunny-online có trần theo lượt** ([G `CombatBalance.limitTurnDamage` :23](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/CombatBalance.java#L23), gọi ở [`Battle.java:415`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L415)):

- Mỗi mục tiêu có bộ đếm `pvpTurnDamage`, xóa về 0 khi đổi lượt.
- Mỗi vụ nổ chỉ được trừ tối đa `maxHp × 80% − đã nhận trong lượt`. Mức 80% là `equalTurnCapPct`, chỉnh được từ 50 đến 100 ([G `BalanceSettings.java:4`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/BalanceSettings.java#L4)).
- Chỉ áp khi hai bên **tương đương**: chênh cấp ≤ 5, Công bên bắn ≤ 125% bên nhận, HP tối đa bên bắn ≤ 125% bên nhận. Bên mạnh hơn hẳn vẫn hạ được bằng một lượt.
- Không áp cho đồng đội, phó bản, hoặc khi tắt chỉ số.
- Mục đích ghi trong mã: người đầy máu luôn có cơ hội đáp trả.

**Skyline** không có trần, như DDTank41. Trần hệ số ×2,5 (`DAMAGE_MULT_CAP`) đã bỏ ngày 2026-12-16 vì Pow nhân làm nó nuốt mất chí mạng ([GM-9.2](../plan/sd-12-gunny-mechanics.md#gm-9--chí-mạng-theo-may-mắn-kiểu-gunny)). Ở 1.000 HP, đòn +2, +50% và Nộ trúng thẳng cả ba viên chưa tới mức hạ ngay. Khi chỉ số thật và cấp đẩy sát thương lên, nên cân nhắc trần kiểu gunny-online: dễ thêm trong `_apply_blast`, chỉ cần bộ đếm theo ghế và xóa ở `_pass_turn`.

## 5b. Chí mạng (chỉ tham khảo, không áp dụng)

Người dùng chốt ngày 2026-12-14: phần chí mạng ở đây và công thức trong [luật máu, thể lực](../rules/health-and-skills.md) chỉ để tham khảo. Không đổi mã hay luật theo mục này. Hành vi đang chạy là mã trong `match_rules.gd`.

| | DDTank41 | gunny-online | Skyline (mã hiện tại) |
| --- | --- | --- | --- |
| Tỉ lệ | `May × 45 / (800 + May) ≥ Random.Next(100)`, May 0 vẫn có 1% | `min(May, 1500) / 10000`, tối đa 15% | `0,08 + 0,22 × May / (May + max(Công, 100))` (`crit_chance`) |
| Sát thương thêm | `+(0,5 + May × 0,00015) × sát thương`, trừ % giảm chí mạng của mục tiêu | ×1,5 | `×(1,5 + 0,3 × May / (800 + May))` (`crit_multiplier`) |
| Rút ngẫu nhiên | `Random` dùng chung của trận | Hàm băm theo lượt, viên, tọa độ và gió, tái lập được | Luồng riêng theo seed (`CRIT_SEED_SALT`) |
| Mã | [D `Living.MakeCriticalDamage` :722](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L722) | [G `CombatBalance.java:3-18`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/CombatBalance.java#L3-L18) | [`match_rules.gd:446`](../../battle/match_rules.gd#L446) |

Ví dụ phòng Công bằng (May 100, Công 100): DDTank khoảng 6%, gunny-online 1%, Skyline 19%.

## 6. Góc bắn trên dốc (gunny-online)

Skyline đặt dáng và hộp trúng đạn theo mặt dốc, nhưng góc bắn vẫn đo theo phương ngang của sân. gunny-online cộng góc dốc vào góc bắn.

**Đo dốc** ([G `Battle.refreshAim` :214](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L214)):

1. Chỉ đo khi chân đang chạm đất: một trong hai điểm `(x ± 2, y + 1)` là đất đặc.
2. Lấy mặt đất ở `x − 6` và `x + 6`, tìm từ `y − 18` xuống.
3. Bỏ qua nếu một bên lệch quá 20 px so với chân, coi đó là mép bệ hoặc tầng khác, không phải dốc.
4. `rise = left − right`. Dò góc 0–65° để `rise` khớp `12 × tan(góc)` nhất. Kết quả mang dấu theo hướng dốc.
5. Đo lại mỗi lần đi, chỉnh góc, tích lực và bắn.

**Dùng dốc** ([G `Battle.java:202`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L202)):

- Người chơi chỉnh **góc cục bộ** `u.angle`, kẹp trong giới hạn vũ khí: `weaponMinAngle` / `weaponMaxAngle`, ví dụ 20–65° mặc định, 10–90° cho vũ khí 3. [G `Battle.java:17-18`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/backend/src/Battle.java#L17-L18)
- **Góc thật** là `aimAngle = clamp(góc cục bộ) + slope × face`. Đứng trên dốc lên phía trước thì góc thật cao hơn, đứng trên dốc xuống thì thấp hơn.
- Bay dùng góc cục bộ 0–90° rồi cũng cộng dốc.
- HUD: kim mặt số và nhãn "Góc" cạnh nhân vật hiện **góc thật**. Số giữa mặt số hiện **góc cục bộ** (`PhoneCanvas.java:2849, 3962, 3964`). Thân nhân vật được xoay theo dốc (`slopeBody`).

**Áp vào Skyline.** `ground_contact(index)` đã có transform của mặt đỡ. Có thể lấy góc dốc từ đó, cộng vào `_volley_angle` trong `_launch_velocity`, và giữ `min_angle`/`max_angle` cho góc cục bộ. Cần chốt trước:

- Mặt số HUD hiện góc nào.
- `find_aim_solution` và bản đồ nhỏ có tính dốc không.
- Đứng ở mép hố thì dốc bằng 0 như gunny-online (bỏ qua chênh > 20 px) hay theo luật mép hiện tại.

Sân Cầu Vồng là nơi dễ thấy khác biệt nhất.

## 7. Đạo cụ trận DDTank41: cách triển khai

### Luồng dùng đạo cụ

1. Client gửi lệnh 32 (`bag`, `place`, `templateId`). [D `Cmd/PropUseCommand.cs`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/PropUseCommand.cs)
   - `bag = 1` (thanh chiến đấu, có sẵn) chỉ nhận 10001–10008.
   - `bag = 2` (túi mang vào trận) nhận 10001–10022.
   - Bị Phong ấn (`GetSealState`) thì từ chối mọi món.
2. `CheckCanUseItem` kiểm giới hạn tổ hợp (mục 3). `CanUseItem` kiểm phần còn lại ([D `Player.cs:537`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L537)):
   - Đủ thể lực (`Property4`) và đang trong lượt.
   - Khi đạn đặc biệt đang nạp (Băng, Bay, hồi máu, POW…), chỉ còn dùng được 10009, 10010, 10011, 10012, 10018, 10021. [:116](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L116)
3. `UseItem` trừ thể lực `Property4`, cộng Delay `Property5`, rồi gọi `SpellMgr.ExecuteSpell` theo `Property1`. Nếu `Property6 = 1` thì kết thúc lượt ngay. [:2784](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2784)
4. Người đã chết (bóng ma) dùng được đạo cụ cho đồng đội đang lượt, trả bằng điểm tinh thần `Property7` thay thể lực. Delay cộng cho đồng đội.

### Ý nghĩa các cột `Property`

| Cột | Ý nghĩa |
| --- | --- |
| `Property1` | Loại phép (`eSpellType`): 1 hồi máu, 2 Băng, 3 Ẩn thân, 5 Bay, 7 Đổi gió, 8 Xuyên giáp, 9 Chống đào hố, 10 Hạt nhân, 11 Kích nộ, 12 Dẫn đường, 13 tăng sát thương, 14 thêm lượt bắn, 15 thêm viên |
| `Property2` | Giá trị chính (số lượt, %, Nộ) hoặc cờ "cả nhóm" |
| `Property3` | Giá trị phụ (HP hồi, số lượt hiệu lực) |
| `Property4` | Thể lực |
| `Property5` | Delay |
| `Property6` | 1 thì kết thúc lượt sau khi dùng |
| `Property7` | Điểm tinh thần khi bóng ma dùng hộ |

### Từng món

Nguồn hiệu ứng: [D `Spells/`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Spells).

| ID | Món | Thể lực / Delay | Cách hoạt động | Skyline |
| --- | --- | --- | --- | --- |
| 10001 | +2 | 110 / 600 | `ShootCount += 2`, `ShootMinus × 0,6` (mục 3) | Có, 1 lần |
| 10002 | +1 | 110 / 500 | `ShootCount += 1`, `ShootMinus × 0,9` | Có, 1 lần |
| 10003 | x3 | 110 / 600 | `BallCount = 3`, `DamagePlus × 0,5` | Có |
| 10004–10008 | +50/40/30/20/10% | 85/400, 80/340, 70/200, 55/150, 50/70 | `AddWoudSpell`: `DamagePlus += P2/100` | Có (+20% giá 60) |
| 10019 | +5% | 20 / 10 | Như trên | Chưa |
| 10015 | Băng | 150 / 700 | `SetBall(1)` (mục 4) | Có |
| 10016 | Chuyển đến (Bay mua) | 150 / 200 | `CarrySpell`: `SetBall(3)`. Khi nổ, nếu `y > 10` và đã bay > 0,04 s thì người bắn tới điểm nổ, lùi 5 px theo hướng ngược vận tốc nếu điểm nổ nằm trong đất ([D `SimpleBomb.cs:166`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L166)) | Có |
| 10025 | Bay nội tại | 150 / 200 | Hồi 2 lượt (`m_flyCoolDown = 2` lúc vào trận, trừ 1 mỗi đầu lượt). Lệnh 40 `UseFlySkill` chỉ kiểm `CanFly` rồi `SetBall(3)`, không trừ thể lực, không cộng Delay và không kiểm hồi chiêu: hồi chiêu do client giữ ([D `Player.cs:2758`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2758)) | Có, 150 thể lực |
| 10022 | Nguyên tử | 110 / 700 | `ABombSpell`: `SetBall(4)`, bán kính 120 (đạn thường 60) và rung màn hình | Hạt nhân ×1,75, giá 150 |
| 10020 | Xuyên giáp ("Áo giáp") | 90 / 500 | `BreachDefenceSpell`: `IgnoreArmor = true` cho lượt này, `MakeDamage` đặt Hộ giáp = Thủ = 0. Khi đó `DR1 = 0,95 × (−3 × cấp) / (500 − 3 × cấp)` thành số âm, nên có thể cộng thêm sát thương (lỗi) | Chỉ có qua Pow Sấm Sét |
| 10021 | Miễn kháng (Chống đào hố) | 50 / 550 | `NoHoleEffect(1)`: khi một vụ nổ có người mang hiệu ứng này trong vùng, cả vụ nổ không đào hố ([D `SimpleBomb.cs:98`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L98)). Hết sau 1 lượt hoặc khi nhận sát thương. Dùng được cả khi đang nạp đạn đặc biệt | Chưa có, chưa có trong tài liệu |
| 10013 | Đổi gió | 50 / 200 | `VaneSpell`: `wind = −wind`, gửi ngay cho client | GM-8b |
| 10018 | Kích nộ | 120 / 450 | `AttackUpSpell`: `AddDander(100)` trên thang 200 = +50% thanh | GM-8d (+50 trên thang 100) |
| 10012 | Hồi máu | 150 / 600 | `AddLifeSpell` chế độ 0: `AddBlood(500)` (+ buff bang hội). Hồi máu làm tan Băng | Chưa |
| 10009 | Hồi máu nhóm | 170 / 800 | Chế độ 1: +300 HP mọi đồng đội còn sống | Để chế độ đội |
| 10023 | Bánh trung thu | 10 / 10 | +200 HP cả nhóm (đồ sự kiện) | – |
| 10010 | Ẩn thân | 50 / 200 | `HideEffect(3)` bật cờ `IsHide`, trừ ở mỗi đầu lượt của người dùng, hết khi bộ đếm về 0 hoặc khi nhận sát thương. Máy chủ chỉ gửi cờ trong gói trạng thái; client đối thủ tự ẩn nhân vật. Máy chủ vẫn tính va chạm như thường | Chưa |
| 10011 | Ẩn nhóm | 150 / 400 | `HideEffect(2)` cho cả nhóm | Để chế độ đội |
| 10017 | Dẫn đường | 120 / 500 | `ShootStraightSpell`: `ControlBall = true`, `ShootMinus × 0,5`. Khi đạn đang rơi (`vy > 0`) và có đối thủ trong 150 px, đạn bỏ trọng lực, gió, lực cản và lao thẳng với tốc 1.000 | Chưa |
| 10024 | POW | 0 / 600 | Nạp đạn đặc biệt của vũ khí khi Nộ đầy 200 (lệnh 15) | Nộ (Q) |
| 10026–10028 | Thiên sứ | 0 / 1000 | Mô tả: hồi 3.000 HP, +1.000 Hộ giáp, +1.000 sát thương. Không có hàm xử lý trong `Spells/` | – |

### Điểm triển khai đáng học

- **Một bảng dữ liệu, một hàm theo loại.** Mỗi món là một dòng template (`Property1..7`), còn `SpellMgr` chọn hàm theo `Property1`. Các mức tăng sát thương chung một hàm, chỉ khác số. Skyline đang dùng `enum Item` cộng các mảng `ITEM_COSTS`, `DAMAGE_BONUS`, `AMMO_ITEMS`. Khi thêm đạo cụ hỗ trợ (GM-8c), nên gom thành một bảng mô tả gồm loại, giá, Delay, giá trị và số lượt.
- **Trạng thái theo lượt nằm trên người chơi.** Các trường `CurrentDamagePlus`, `CurrentShootMinus`, `IgnoreArmor`, `ControlBall`, `NoHoleTurn` xóa ở `PrepareNewTurn`. Hiệu ứng nhiều lượt (Băng, Ẩn thân, Chống đào hố) là đối tượng `Effect` tự trừ bộ đếm ở `BeginSelfTurn`, và mọi sát thương nhận vào dừng cả ba ([D `Living.cs:2184`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L2184)).
- **Đạn đặc biệt chặn đạo cụ tấn công** qua danh sách `AllowedItems`. Skyline đang làm cùng ý bằng luật "món đạn không đi cùng +1, +2, x3".
- **Không hoàn.** Bấm là trừ thể lực, cộng Delay và áp hiệu ứng ngay. Skyline làm theo từ 2026-12-15: dùng là chốt, không hoàn ([SD-07](../plan/sd-07-item-use-immediate.md)). Khi lên mạng, mỗi lần dùng là một lệnh riêng như lệnh 32.
- **Lỗi nên tránh:**
  - Xuyên giáp đặt giáp về 0 làm hạng trừ theo cấp thành số âm.
  - Máy chủ tin tọa độ, lực và góc client gửi (`CheckShootPoint` luôn trả `true`).
  - Hiệu ứng Ẩn thân gỡ handler bằng `+=` khi dừng.

## 8. Sát thương theo mép vùng nổ

| | DDTank41 | Skyline |
| --- | --- | --- |
| Hệ số | `1 − d / R / 4` trong bán kính, 0 ngoài bán kính. [D `SimpleBomb.cs:509`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L509) | Từ SD-09 (2026-12-16) như DDTank: `1 − 0,25 × d / R`, 0 ngoài bán kính. Trước đó `max(0, 1 − d / R)`. [`_body_falloff`](../../battle/match_rules.gd) |
| Bán kính R | Theo đạn (`Radii` trong `BallList.xml`): 306 đạn dùng 55, 117 đạn dùng 65, vài đạn 45–120 | 1,1 × nửa hố của vụ nổ (18,7–51,7 px), Hạt nhân 99. Trước SD-09: 82 cho mọi vũ khí, Hạt nhân 143,5 |
| Đo d tới đâu | `Living.Distance` lấy mẫu mỗi 10 px trên viền `m_demageRect`, nhưng `Player` không gọi `SetRelateDemagemRect` (chỉ NPC và boss gọi), nên khung là (0, 0, 0, 0) và d là khoảng cách tới **điểm đứng** của người chơi. [D `Living.Distance` :921](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L921) · [D `SetRelateDemagemRect` :1712](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L1712) | Từ SD-09: tới **trục thân** (chân lên đầu), xoay theo dốc. Trước đó: khung thân 28×42 |
| Nổ trong thân | d là khoảng cách tới điểm đứng, nên trúng đầu còn khoảng 88% | Trúng hộp 28×42 tính đủ 100% |
| Ở mép | 75%, ra ngoài là mất hẳn | Từ SD-09 như DDTank. Trước đó 0%, giảm đều |
| Chọn mục tiêu | `BoundDistance < R` ([D `Map.FindHitByHitPiont` :480](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maps/Map.cs#L480)) | Ai có hệ số > 0 |

Hệ số theo khoảng cách, mỗi bên lấy R thường gặp:

| d (px) | 0 | 20 | 41 | 55 | 82 |
| --- | --- | --- | --- | --- | --- |
| DDTank (R 55) | 93–100% | 91% | 81% | 75%, rồi 0 | 0 |
| Skyline trước SD-09 (R 82) | 100% | 76% | 50% | 33% | 0 |

DDTank có vùng nổ hẹp nhưng gần như đủ sát thương, nên điều quan trọng là có trúng hay không. Skyline có vùng nổ rộng hơn và thưởng nhiều cho phát rơi sát người. Nếu thử mép 75% (đề xuất 2 ở mục 11), nên giảm R cùng lúc. Giữ R 82 mà mép còn 75% thì sát thương trung bình tăng mạnh.

**Hố so với vùng sát thương (SD-09, 2026-12-16).** Mặt nạ hố DDTank41 (`Fighting.Service/bin/Debug/net48/bomb/<mã đạn>.bomb`, đọc bằng `Tile(string, bool)`) của bóng 18–31 đào nửa rộng 0,75–1,0 × `Radii` của chính bóng đó, nên vùng sát thương gần bằng miệng hố. Skyline trước SD-09 có vùng sát thương 95 px tính từ chân với mọi vũ khí, gấp 2,0× (Lựu Đạn) đến 5,6× (Pháo) nửa hố, và người chơi thấy trúng xa hố. Người dùng chọn theo DDTank: bán kính sát thương bằng 1,1 × nửa hố, đo tới trục thân, mép 75%. [Luật hiện hành](../rules/health-and-skills.md#vùng-sát-thương-sd-09)

## 9. Vũ khí và đạo cụ chuẩn để test cơ chế

Chọn theo số nhánh luật mỗi món chạy qua trong [`match_rules.gd`](../../battle/match_rules.gd), số chỗ có test và mức hoàn thiện hình, tại `dev` `382399f`.

**Vũ khí chuẩn: Sấm Sét (`lightning`).**

- Là vũ khí duy nhất có `pierce` > 0 (0,65).
- Pow ba tia có `pow_shot_scale` riêng (0,4).
- Có giới hạn góc riêng 20–65°.
- Có hình đạn, đuôi sét, chớp nòng và hiệu ứng va chạm riêng.
- Đã kiểm với +1, +2, ×3 và bảy bộ đồ.
- Là vũ khí P2 mặc định, có mặt trong 5 tệp test.

Các trường Sấm Sét không có, test bằng món khác:

| Trường | Món dùng thay |
| --- | --- |
| `crater_depth` (hố hình thang) | Lu Gạch |
| `pow_crater` (Nộ đổi cỡ hố) | Lựu Đạn (1,2), Búa Minotaur (0,8) |
| Pow ba tia không có `pow_shot_scale` (dùng mặc định 0,52) | Không món nào; test dùng bản sao Giỏ Đồ đã bỏ trường |
| `crit`, `attack_multiplier` | Không món nào khai trong catalog; giá trị lấy từ chỉ số nhân vật, dùng món nào cũng được |

**Đạo cụ chuẩn theo nhóm.**

| Nhóm | Món chuẩn | Lý do |
| --- | --- | --- |
| Đạn gây hiệu ứng | Băng | Có lượt dùng, bỏ lượt, miễn Băng, tan Băng kể cả khi mất 0 HP, sự kiện `freeze` và `thaw` ở cảnh trận và HUD |
| Đạn di chuyển | Bay | Nhiều chỗ test nhất (92), góc 0–90°, hồi sau 2 lượt |
| Thêm phát | +2 | Chạy đủ nhánh loạt: 3 viên cách 1 giây, chỉnh góc từng viên (GM-14), hệ số 0,6. +1 là trường hợp đơn giản hơn |
| Tỏa tia | ×3 | Món duy nhất có bù vận tốc ±17% cho ba tia rơi chụm |
| Tăng sát thương | +50% | Năm món dùng chung một hàm. +50% có hệ số lớn nhất. Không còn trần hệ số |
| Vùng nổ lớn | Hạt nhân | Món duy nhất đổi bán kính (×1,75) và đào sàn chính |

Bộ test chuẩn: Sấm Sét, Băng, +2 và +50%. Thêm Lu Gạch để test hố, Bay để test di chuyển.

## 10. Sấm Sét: DDTank41 so với Skyline

### Sấm Sét trong DDTank41

- Template `7106`, loại 7 (vũ khí). Bản VIP `7009` và WOW `7018` dùng cùng đạn. Chỉ số: Công 18, Thủ 24, Nhanh 16, May 150, cần cấp 5. [D `TemplateAlllist.xml:1430`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Backup/XMLReader/XMLImport/TemplateAlllist.xml#L1430)
- `Property7 = 200` là sát thương gốc, đọc ở [`GamePlayer.GetBaseAttack` :2458](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Server/GamePlayer.cs#L2458). Lựu Đạn và Lu cũng 200, Pháo 205, Phi tiêu 190.
- Bộ đạn trong [`bombconfig.xml:100`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Backup/XMLReader/XMLImport/bombconfig.xml#L100): đạn thường `141`, đạn ×3 `1411`, đạn tăng sát thương `1412`, Pow `151`.

| Đạn | Power | Radii | Số viên | Hình bay / nổ / hố | Âm thanh bắn / nổ | Rung |
| --- | --- | --- | --- | --- | --- | --- |
| [141 thường](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Backup/XMLReader/XMLImport/BallList.xml#L92) | 1 | 55 | 1 | 6 / 141 / 141 | 035 / 091 | Có |
| [1411, 1412](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Backup/XMLReader/XMLImport/BallList.xml#L301) | 1 | 55 | 1 | 214, 215 / 141 / 141 | 035 / 091 | Có |
| [151 Pow](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/GameAdmin/Backup/XMLReader/XMLImport/BallList.xml#L96) | 0,6 | 65 | 3 | 16 / 151 / 151 | 081 / 092 | Có |

Cách chạy:

- Đạn 1411 và 1412 chỉ thay hình bay. Máy chủ đổi sang hai đạn này khi bắn một viên, không phải Pow, kèm đạo cụ `20002` hoặc `20008`. [D `Player.cs:2428`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2428)
- Pow (lệnh 15): cần Nộ ≥ 200, nạp đạn 151, số viên = `Amount` 3, Nộ về 0, `ShootMinus ×= Power` (0,6), tắt dẫn đường, thêm 2 giây chờ cho hoạt cảnh. [D `Player.UseSpecialSkill` :2851](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2851), [`Cmd/StuntCommand.cs:13`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/StuntCommand.cs#L13)
- Ba viên lệch như ×3 (mục 3): viên 1 lực ×0,9 góc −5°, viên 2 lực ×1,1 góc +5°.
- Trúng đủ ba viên được 1,8 lần một phát thường. **Không có xuyên giáp.**
- Mỗi lần bắn xong +20 Nộ.
- Hố theo hình riêng (`Crater="141"`, `"151"`), không phải hình tròn.
- `Shake="true"`: client rung màn khi nổ, máy chủ không đọc trường này.

### So với Skyline

| Mục | DDTank41 | Skyline | Nhận xét |
| --- | --- | --- | --- |
| Sát thương gốc | 200, ngang Lựu Đạn | 220, ngang Lựu Đạn | Cùng nhóm |
| Pow mỗi viên | 0,6 | 0,40 × 1,49 ≈ 0,596 | Khớp |
| Pow trúng đủ | 1,8 | 1,79 | Khớp |
| Ba viên lệch | Lực ×0,9 và ×1,1, góc ±5° | Góc ±6°, bù vận tốc để rơi chụm | Skyline dễ trúng đủ hơn |
| Bán kính Pow | 65, lớn hơn đạn thường (55) 18% | 82, bằng đạn thường | Thiếu |
| Xuyên giáp | Không | Bỏ qua 65% phần giáp khi bật Nộ | Thiết kế riêng của Skyline |
| Hố | Hình riêng, Pow có hình khác | Tròn 24 px, Pow cùng cỡ | Thiếu nét riêng |
| Rung màn khi nổ | Mọi phát | Chỉ Hạt nhân | Thiếu |
| Âm thanh | Riêng cho bắn thường và Pow | Cả dự án chưa có âm thanh | Việc chung |
| Đạn ×3, +1, +2 | Hình bay riêng | Dùng đạn thường | Chỉ là hình |
| Góc | Không giới hạn riêng | 20–65° | Thiết kế riêng |

### Việc cần làm để Sấm Sét đủ cơ chế

Đây là đề xuất, chưa chốt. Chọn mục nào thì ghi vào [SD-11](../plan/sd-11-equipment.md) hoặc [SD-12](../plan/sd-12-gunny-mechanics.md) rồi mới sửa luật.

**Luật trận**

1. Chốt có giữ xuyên giáp 0,65 không. Đây là nét riêng duy nhất của Sấm Sét, cũng là món duy nhất test được nhánh `pierce`.
2. Thêm trường `pow_radius` (ví dụ ×1,18 như 55 → 65) để Pow nổ rộng hơn. Cần thêm trường vào catalog, hàm `_apply_blast` và test.
3. Chọn hố riêng: giữ tròn, hoặc dùng `crater_depth` như Lu Gạch, hoặc tăng cỡ hố khi Pow bằng `pow_crater`.

**Trình diễn (không đổi luật)**

4. Rung màn nhẹ khi đạn Sấm Sét nổ, mạnh hơn khi Pow. Có thể dùng lại rung của Hạt nhân trong [`arena.gd`](../../battle/arena.gd) với biên độ nhỏ hơn.
5. Âm thanh bắn, nổ và Pow, khi dự án làm phần âm thanh.

### Cần vẽ thêm

Mọi hình mới đều qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

| Hình | Hiện có | Cần thêm |
| --- | --- | --- |
| Súng khi bật Pow | Không có. Lu Gạch, Búa Minotaur, Boomerang đã có dạng Pow (`held_pow`, `pow_morph`) | Dạng súng Pow, hoặc hiệu ứng tụ điện trên nòng |
| Đầu đạn Pow | Phóng to đạn thường 1,4 lần, đuôi dày hơn | Đầu đạn Pow riêng, như DDTank đổi hình bay 6 → 16 |
| Nổ Pow | Vòng điện và tia vẽ bằng code, chung với phát thường | Hình nổ Pow lớn hơn, khớp `pow_radius` nếu làm mục 2 |
| Vết cháy sém | Storyboard Pow có vết sẫm, nhưng trong trận chưa vẽ | Vết sẫm quanh hố, nếu chọn làm mục 3 |
| Đạn ×3, +1, +2 | Dùng đạn thường | Không cần, DDTank chỉ đổi hình bay |

Icon (`art/equipment/arsenal/icons/lightning.png`), hình đạn (`shots/lightning.png`), đuôi sét giật và chớp nòng đã có.

## 11. Việc đề xuất theo thứ tự

1. ~~Chốt có giữ tự trúng tối đa còn 1 HP như DDTank không.~~ Đã chốt 2026-12-15: giữ như DDTank41, cả hai về 0 thì người bắn thắng ([luật](../rules/match-flow.md#rơi-sau-vụ-nổ-sd-09)).
2. Thử sát thương mép nổ 75% (`1 − d / R / 4`) so với tuyến tính về 0, cân lại R cùng lúc (mục 8).
3. Thử bảng Delay riêng từng món (mục 2) và bỏ lượt +100.
4. Chốt luật Băng: ai bị Băng, và bắn vào người bị Băng thì mất bao nhiêu.
5. Thêm Chống đào hố, Hồi máu, Xuyên giáp vào ứng viên GM-8c.
6. Thử góc cộng dốc trên Cầu Vồng (mục 6).
7. Cân nhắc trần 80% HP mỗi lượt khi chỉ số thật làm sát thương tăng.
8. SD-06: xử lý rớt mạng và treo máy (gunny-online giao bot đánh thay và hỏi đối thủ), giới hạn số lần hết giờ liên tiếp, và để máy chủ mô phỏng phát bắn (D8).
9. Sấm Sét: chốt xuyên giáp, bán kính Pow và hố riêng (mục 10), rồi vẽ dạng Pow, đầu đạn và nổ Pow.

## 12. Đường bay, va chạm và bò (DDTank41)

Tra ngày 2026-12-15 theo [phản hồi chơi thử 2026-12-14](../STATUS.md#phản-hồi-chơi-thử-2026-12-14). Đối chiếu với `battle/match_rules.gd` trên nhánh `fix/phan-hoi-choi-thu-20261214` (`a27be20`). [Đ] là đọc trực tiếp trong mã, [S] là suy ra.

### Đường bay

Máy chủ tính trước toàn bộ đường bay trong một lần gọi, rồi gửi cho client danh sách hành động có mốc thời gian. Client tính lại quỹ đạo chỉ để vẽ và không xét va chạm. [Vòng bay `SimpleBomb.StartMoving`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L550-L596) · [client `SimpleBomb.as`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/SimpleBomb.as#L190-L230)

- **Bước tính.** Mỗi bước 0,04 s (25 bước/giây). Mỗi trục dùng Euler: `a = (f − arf·v) / m`, `v += a·dt`, `x += v·dt` [Đ]. [`EulerVector.ComputeOneEulerStep`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maths/EulerVector.cs#L31-L36)
- **Lực.** Theo [`BombObject.UpdateAGW`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/BombObject.cs#L165-L173):
  - Trục x: `f = gió bản đồ × Wind của đạn`.
  - Trục y: `f = trọng lực bản đồ × Weight × Mass`.
  - Lực cản: `arf = lực cản bản đồ × DragIndex`.

  Các hệ số của đạn lấy từ bảng `Ball`, hệ số bản đồ lấy từ `MapInfo` [Đ].
- **Vận tốc đầu.** Bằng `lực × cos/sin góc`. Khi bắn ba viên, hai viên phụ lệch ±5° và nhân lực ×0,9 và ×1,1 [Đ]. [`Living.ShootImp`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L1784-L1802)

### Va chạm trong một bước

[`BombObject.MoveTo`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/BombObject.cs#L93-L144) chia đoạn đi trong một bước thành các điểm cách nhau 3 px theo trục dài hơn. Đạn là hình vuông 6×6. Ở mỗi điểm, mã xét theo thứ tự [Đ]:

1. **Vật thể** ([`Map.FindPhysicalObjects`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maps/Map.cs#L336-L357)): người chơi là hình chữ nhật 30×30 (`-15,-20`), NPC lấy kích thước từ dữ liệu, hộp quà 30×30.
2. **Địa hình:** kiểm bốn góc của hình đạn trên lớp đất phá được và lớp không phá được.
3. **Ra ngoài sân** ([`Map.IsOutMap`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maps/Map.cs#L280-L287)): khi `x < 0`, `x > rộng` hoặc `y > cao`. Bay vượt mép trên vẫn tính là trong sân.

Mã gán điểm cuối của bước mà không kiểm lại, nên có thể lọt va chạm khoảng 2 px [S].

### Khi chạm

| Chạm | DDTank41 | Skyline hiện tại |
| --- | --- | --- |
| Người chơi, NPC | Nổ ngay tại điểm chạm, rồi tính vùng nổ như khi chạm đất ([`Living.CollidedByObject`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L812-L818)). Không có đạn nào bay xuyên người | Nổ tại điểm vào hitbox 28×42, hitbox xoay theo dốc |
| Hộp quà, bóng | Không nổ: chủ đạn nhặt món, đạn bay tiếp | Bóng thưởng SD-07 nhặt theo luật riêng |
| Địa hình | Nổ, khoét hố theo mặt nạ `bomb/<id>.bomb`. Chỉ lớp đất bị khoét, đạn đặc biệt không khoét hố | Nổ, khoét hố hình thang (GM-16) |
| Ra ngoài sân | Đạn biến mất: không nổ, không khoét hố, không gây sát thương ([`FlyoutMap`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L432-L436)) | Giống DDTank: bỏ viên đạn, không nổ |

**Sát thương vùng nổ** ([`SimpleBomb.MakeDamage`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L478-L548)):

- Chỉ tính mục tiêu đứng trong bán kính nổ. Khoảng cách đo tới cạnh thân mục tiêu.
- Sát thương nhân `1 − d / R / 4`, nên ở mép bán kính vẫn còn 75%. Xem thêm [mục 8](#8-sát-thương-theo-mép-vùng-nổ).
- `IsFriendly` luôn sai với người chơi, nên tự trúng và bắn trúng đồng đội đều mất máu [S].

**Loại đạn có nhánh riêng** ([`BallMgr`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/BallMgr.cs#L45-L72)):

- Băng: đóng băng, không gây sát thương.
- Hồi máu: hồi máu thay vì trừ.
- Bay: dịch chuyển chủ đạn, xem mục dưới.

### Đạo cụ Bay (đạn số 3)

- **Cách bật.** Đạo cụ 10016 hoặc kỹ năng gán đạn số 3 cho phát bắn. [`PropUseCommand`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/PropUseCommand.cs#L125-L130) · [`CarrySpell`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Spells/NormalSpell/CarrySpell.cs#L9-L19)
- **Khi đạn nổ** ([nhánh `BombType.FLY`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L166-L182)), chỉ dịch chuyển nếu `y > 10` và đạn đã bay quá một bước [Đ]:
  - Điểm nổ nằm trong đất thì lùi 5 px ngược hướng bay, chỉ lùi một lần và không kiểm lại.
  - Sau đó đặt người chơi vào điểm đó rồi cho rơi nếu dưới chân trống.
  - Không khoét hố, không gây sát thương.
- **Chạm đối thủ.** Người chơi đáp đè lên chỗ đối thủ đứng [S].
- **Ra ngoài sân.** Đứng yên chỗ cũ [Đ].
- **Đáp mà dưới không có đất.** Rơi chết ([`LivingFallingAction`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Actions/LivingFallingAction.cs#L45-L52)) [Đ].

**So với Skyline.** Dịch chuyển (`_teleport_to`) dò lùi từng bước tìm chỗ có mặt đỡ và không lẫn vào địa hình. Nếu không tìm được chỗ thì đứng yên. Cách này chặt hơn DDTank và tránh được lỗi kẹt trong đất. Từ phản hồi chơi thử 2026-12-14, Skyline cũng cho đáp đè lên đối thủ như DDTank.

### Bò

DDTank41 cho bò xuyên qua người chơi và NPC. Bước bò chỉ xét địa hình, mép sân và độ dốc tối đa:

- Client: [`GameLiving.canMoveDirection`, `getNextWalkPoint`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLiving.as#L1091-L1108).
- Máy chủ nhận tọa độ client gửi lên: [`MoveStartCommand`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/MoveStartCommand.cs#L12-L36).

Skyline đã theo cách này từ `a27be20`.

### Điểm đáng cân nhắc

1. **Hitbox người chơi.** DDTank dùng 30×30, Skyline dùng 28×42. Khác biệt này ảnh hưởng tỉ lệ trúng khi đạn bay sát đầu. Nên chốt cùng việc rà hitbox khi bò qua lỗ hổng (SD-09).
2. **Dịch chuyển đè lên đối thủ.** Đã chốt cho đè như DDTank (2026-12-15).
3. **Đạn có kích thước 6×6.** Skyline coi đạn là một điểm, nên hụt khi sượt mép. Thêm bề rộng đạn sẽ làm trúng dễ hơn một chút. Chỉ đổi nếu chơi thử thấy trúng quá khó.
