# Máu, thể lực, kỹ năng và đạo cụ

Thang số tham chiếu cấu trúc của Gunny: máu tính bằng hàng nghìn, thể lực là ngân sách mỗi lượt và đạo cụ tốn thể lực. Nguồn và cách diễn giải ở [kế hoạch SD-07](../plan/sd-07-items.md#tham-chiếu).

Mỗi bên bắt đầu đầy HP tối đa của ghế mình ([SD-13](../plan/sd-13-level-and-hp.md)): `HP gốc theo cấp + floor(Thủ / 10) + HP từ trang bị`. HP gốc chép bảng DDTank, 500 ở cấp 1 đến 5.650 ở cấp 50. Trận 1v1 local lấy cấp của hồ sơ cho P1, P2 dùng cùng cấp với P1. Cấu hình ghế không có `max_hp` (phòng Công bằng, bia phòng tập) dùng **1000 HP**. HUD, thanh máu và ngưỡng máu thấp (25%) đọc HP tối đa theo ghế. Ống gió có sát thương gốc **220**. Sát thương trúng thẳng còn phụ thuộc Công của người bắn và Thủ của mục tiêu. Chí mạng ([SD-12 GM-9](../plan/sd-12-gunny-mechanics.md#gm-9--chí-mạng-theo-may-mắn-kiểu-gunny)) rút ngẫu nhiên thuần như Gunny, mỗi viên gây sát thương lên đối thủ rút một lần, bằng luồng ngẫu nhiên tách khỏi gió. Tỷ lệ `0,75 × May / (800 + May)`, hệ số `1,5 + 0,3 × May / (800 + May)` (May mắn 400 cho 25% và ×1,60). May mắn trên 800 tính như 800. Hệ số đạo cụ, Pow và chí mạng nhân với nhau, **không có trần**, như DDTank41 (bỏ trần ×2,5 ngày 2026-12-16). Tự trúng (theo May mắn người bắn), phòng tập và phòng Công bằng đều có thể chí mạng. Ghế không khai báo chỉ số chí mạng, như phòng Công bằng, dùng May mắn chuẩn 100 (8,3%, ×1,53). Băng không gây sát thương nên không chí mạng. Bên bị trúng nhận Nộ theo toàn bộ HP mất. Mỗi viên mất HP hiện số bay trên đầu nhân vật: trúng thường bay lên rồi mờ, chí mạng là số đỏ to trên khung nổ vàng, phóng lên tại chỗ, tự trúng là số tím nhỏ hơn. Dòng phản hồi ghi tổng và "Bạo kích". HP thấp nhất là 0.

Thanh máu và nhãn P1/P2 dưới chân nhân vật (từ 2026-12-18, như DDTank41 `GameLiving.as`) và thanh máu ở cụm ghế HUD tô theo **đội** của ghế, như DDTank41 ([GM-18](../plan/sd-12-gunny-mechanics.md#gm-18--thanh-máu-theo-đội)): Đội Xanh màu ngọc, Đội Cam màu cam. Khiêu chiến lấy đội theo ghế ngồi trong phòng; Trận đơn và Phòng tập cho P1 Đội Xanh, P2 Đội Cam. Thanh dưới chân luôn hiện cho cả hai bên.

## Vùng sát thương (SD-09)

Vùng sát thương đi theo hố của chính vụ nổ, như DDTank41 (phản hồi chơi thử 2026-12-15, người dùng chọn hướng A ngày 2026-12-16). Bán kính sát thương bằng `DAMAGE_REACH_RATIO` 1,1 × nửa rộng hố (hố tròn) hoặc nửa miệng hố (Lu Gạch). Hố Pow, Pow ba tia và x3 (×0,70) kéo bán kính theo; khi Nộ, `combat.pow_radius` nhân thêm (Sấm Sét 1,18). Hạt nhân khoét 90 px nên với tới 99 px. Vũ khí không khai báo hố dùng 55 px (`UNDUG_RADIUS`, `Radii` đạn thường DDTank).

Khoảng cách đo từ điểm nổ tới trục thân (đoạn từ chân lên đầu, nghiêng theo dốc), nên nổ trên mặt đất với tới đúng bán kính tính từ chân. Điểm nổ nằm trong hộp trúng 28 × 42 tính trúng thẳng, đủ 100%. Ngoài thân, hệ số là `1 − 0,25 × d / R` (còn 75% ở mép, `EDGE_DAMAGE_SHARE`), ra ngoài bán kính là 0, như `SimpleBomb.MakeDamage` ([`SimpleBomb.cs:509`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/SimpleBomb.cs#L509)). Băng không khoét hố nên giữ vùng cũ: 82 px tính từ mép hộp trúng (`FREEZE_RADIUS`). Vòng nổ vẽ trên sân loang tới bán kính sát thương của sự kiện `blast`.

| Vũ khí | Nửa hố (px) | Bán kính sát thương (px) |
| --- | --- | --- |
| Pháo | 17 | 18,7 |
| Phi Tiêu | 18 | 19,8 |
| Búa Minotaur | 20 | 22 |
| Tủ Thuốc | 22 | 24,2 |
| Sấm Sét, Boomerang | 24 | 26,4 |
| Giỏ Đồ | 25 | 27,5 |
| Túi Vũ Khí | 27 | 29,7 |
| Lu Gạch | 28 (nửa miệng) | 30,8 |
| Tivi Tủ Lạnh | 39 | 42,9 |
| Lựu Đạn | 47 | 51,7 |
| Hạt nhân | 90 | 99 |

## Thể lực

Người nhận lượt có đầy **`240 + floor(Nhanh / 30)` thể lực**: 240 là mức gốc của nhân vật Gunny, cộng 1 cho mỗi 30 Nhanh ([SD-12 GM-2](../plan/sd-12-gunny-mechanics.md#gm-2--chi-phí-đạo-cụ-theo-gunny-thay-giá-sd-07)). Ví dụ Phi Tiêu 275 Nhanh có 249. Thể lực không cộng dồn qua lượt. Đi bộ, kỹ năng và đạo cụ trừ vào cùng ngân sách ([GM-7](../plan/sd-12-gunny-mechanics.md#gm-7--di-chuyển-tốn-thể-lực)). Mỗi điểm đã tiêu cho kỹ năng và đạo cụ cộng 6 [Delay](match-flow.md), còn thể lực dùng để đi không cộng Delay. Xem [luật di chuyển](match-flow.md#di-chuyển-trên-địa-hình-cố-định). Phòng tập hồi đầy sau mỗi phát.

## Giảm sát thương: Hộ giáp và Phòng thủ

Mỗi viên trúng nhân sát thương với `1 − giảm`. Hai lớp độc lập, gộp như xác suất:

```
g     = 0,95 × Hộ giáp / (500 + Hộ giáp)
d     = 0,95 × Thủ / (600 + Thủ)
giảm  = g + d − g × d
```

- Hộ giáp lấy từ mũ và áo (gốc 60 mỗi món, tăng ×1,1 mỗi cấp cường hóa). Thủ lấy từ mọi trang bị, cường hóa và Quản trị.
- Công thức theo DDTank 4.1 `Living.MakeDamage`, bỏ hai điểm: cấp người bắn **không** trừ Hộ giáp, May mắn người bắn **không** trừ Thủ. Hai bên tính bằng chỉ số thật ([SD-10](../plan/sd-10-stats.md#công-thức-sát-thương-cxm)).
- Xuyên giáp (`pierce`, chỉ khi Nộ đầy) bỏ phần đó của tổng `giảm`: `sát thương × (1 − giảm × (1 − pierce))`. `pierce` 1,0 bỏ hết giáp.
- Tự trúng đạn của mình cũng bị giảm như thường. Khiên nhân thêm 0,5 sau bước này. Ngoài phòng tập, tự trúng không hạ HP xuống dưới 1, như DDTank41 ([rơi sau vụ nổ](match-flow.md#rơi-sau-vụ-nổ-sd-09)).
- Ví dụ: Hộ giáp 120 và Thủ 100 cho `g` 18,4%, `d` 13,6%, giảm tổng 29,5%.
- Mã: `MatchRules.damage_reduction`, `_apply_blast` ở [match_rules.gd](../../battle/match_rules.gd). `Economy.weapon_combat` đưa `guard` và `defence` vào ghế; `combat.armor` chỉ để hiển thị.

## Kỹ năng

| Kỹ năng | Phím | Thể lực | Hiệu lực |
| --- | --- | --- | --- |
| Khiên | Bấm ô Khiên | 85 | Nhân sát thương nhận với 0,5. Hết khi người bật khiên thật sự nhận lượt tiếp theo, kể cả khi lượt bị bỏ vì đóng băng. |

Khiên kích hoạt một lần trong một lượt và không hoàn lại. Năm đạo cụ tăng sát thương dùng quy tắc [GM-3](../plan/sd-12-gunny-mechanics.md#gm-3--tăng-sát-thương-thành-đạo-cụ--thay-kỹ-năng-tăng-sát-thương). Khi cùng áp dụng, nhân hệ số của viên với `(1 + Σ% đạo cụ) × Pow` (Pow chỉ khi bật Nộ, **nhân** chứ không cộng, như DDTank41 `StuntCommand`: `CurrentShootMinus *= Ball.Power`; đổi 2026-12-16), rồi Khiên, sau đó làm tròn sát thương của từng vụ nổ.

## Đạo cụ

Trong phòng 1v1, mỗi ghế chọn tối đa ba ô Băng, Bay, Hạt nhân, Đổi gió hoặc Kích nộ; có thể chọn trùng. Giá thử 50 vàng mỗi ô, trừ ví P1 cho cả hai ghế khi bắt đầu trận. Không đủ vàng thì trận không bắt đầu. Mỗi ô dùng một lần, trừ ngay lúc bấm dùng. Món không dùng hết không hoàn vàng khi thoát, đầu hàng hay chơi lại; chơi lại không cấp lại món đã mua. +1, +2, x3 và các mức tăng sát thương có sẵn trong trận, cùng Khiên và Nộ. Trong Phòng tập, bật Kỹ năng để dùng các ô 1–8.

| Đạo cụ | Phím | Thể lực | Hiệu lực |
| --- | --- | --- | --- |
| +2 | 1 | 110 | Thêm 2 lượt bắn cách nhau 1 giây, cùng lực và hướng. Góc từng viên chỉnh được (GM-14). Hệ số mỗi viên × 0,6. |
| x3 | 2 | 110 | Mỗi lượt bắn tỏa 3 tia ở −6°, 0°, +6°. Mỗi tia bên lệch tối đa ±17% vận tốc để rơi cùng chỗ với tia giữa, nên ba tia chụm từ khoảng 20° đến 70° và tách dần ngoài khoảng đó. Mỗi tia 50% sát thương. [Quỹ đạo ba tia](ballistics.md#đạn-ba-tia) |
| +1 | 3 | 110 | Thêm 1 lượt bắn cách nhau 1 giây, cùng lực, hướng và gió. Góc viên sau chỉnh được (GM-14). Hệ số mỗi viên × 0,9. |
| +50% | 4 | 85 | Cộng 0,5 vào hệ số sát thương lên đối thủ cho mọi viên của loạt này. |
| +40% | 5 | 80 | Cộng 0,4 vào hệ số. |
| +30% | 6 | 70 | Cộng 0,3 vào hệ số. |
| +20% | 7 | 60 | Cộng 0,2 vào hệ số. |
| +10% | 8 | 50 | Cộng 0,1 vào hệ số. |
| Băng | Ô mua kèm | 150 | Đạn không gây sát thương. Đối thủ trong vùng nổ bỏ 2 lượt. |
| Bay | F, ô Bay hoặc ô mua kèm | 150 | Đạn máy bay giấy không gây sát thương. Người bắn tới chỗ đạn đáp. Góc mở rộng 0–90°. |
| Hạt nhân | Ô mua kèm | 150 | Vùng sát thương 99 px (1,1 × hố 90 px, [SD-09](#vùng-sát-thương-sd-09)), còn 75% ở mép như viên thường, trúng thẳng đủ sát thương vũ khí. Khoét hố 90 px, trên sân ảnh khoét thủng sàn mỏng và làm [rơi khỏi sân](match-flow.md#rơi-sau-vụ-nổ-sd-09). Người bắn đứng gần cũng trúng. |
| Đổi gió | Ô mua kèm | 50 | Đảo hướng gió ngay trong pha ngắm, giữ nguyên sức gió, như DDTank41 `VaneSpell` ([GM-8b](../plan/sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny)). Đích trôi gió đảo theo nên các lượt sau trôi tiếp từ gió đã đảo; không rút số ngẫu nhiên. Mỗi lượt đổi 1 lần; dùng kèm mọi món và Nộ; bị chặn khi lặng gió (gió 0, kể cả khóa gió cấp 1–9). |
| Kích nộ | Ô mua kèm | 120 | +50 Nộ ngay, tối đa 100, như DDTank41 `AttackUpSpell` (mẫu 10018 cộng 100 trên thanh 200) ([GM-8d](../plan/sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny)). Dùng kèm mọi món và Nộ; dùng sau khi bật Nộ thì nạp lại thanh vừa tiêu. Nhiều ô Kích nộ dùng được trong cùng lượt nếu đủ thể lực, nên đầy thanh là bật Nộ ngay lượt đó. Bị chặn khi Nộ đã đầy. Không rút số ngẫu nhiên. |

- **Dùng là chốt** ([SD-07, 2026-12-15](../plan/sd-07-item-use-immediate.md)): bấm ô hoặc phím trong pha ngắm là dùng ngay, trừ thể lực, lần mua, hồi Bay và món thưởng từ bóng ngay lúc đó. Không bỏ chọn, không đổi món, không hoàn. Bấm lại ô đã dùng không có tác dụng, trừ +1 và +2 được dùng lần hai. Bỏ lượt hoặc hết giờ cũng không hoàn, Delay tính cả thể lực đã dùng. Ô mua kèm không được cấp lại khi chơi lại.
- **Kết hợp** (giống DDTank41): nhóm +1, +2, x3 dùng tối đa hai lần mỗi lượt, +1 hoặc +2 được dùng hai lần, x3 một lần. +1 với +2 bắn 4 lượt, hệ số mỗi viên 0,9 × 0,6 = 0,54. +1 hai lần bắn 3 lượt, mỗi viên 0,81. Mỗi mức tăng sát thương dùng một lần, các mức cộng dồn với nhau, với nhóm +1/+2/x3 và với Nộ trong ngân sách thể lực. Băng và Bay thay phát bắn nên đi một mình, khóa và bị khóa bởi mọi món khác trừ Khiên. Hạt nhân đi kèm được +1, +2, x3 và tăng sát thương theo thứ tự bất kỳ, mọi viên của loạt là đạn hạt nhân. Hạt nhân không đi cùng Băng, Bay hay Nộ. Khiên dùng được với mọi đạo cụ.
- **Thứ tự bấm x3 và tăng sát thương không đổi kết quả (chốt 2026-12-16).** Skyline tách hai thứ: x3 và +1/+2 là hệ số riêng của từng viên (`_volley_scale`: x3 0,5, +1 0,9, +2 0,6, nhân nhau), còn các mức % cộng vào nhau thành `1 + Σ%` cho cả loạt. Ví dụ x3 + 50% cho mỗi tia `0,5 × 1,5 = 0,75`, bấm trước hay sau đều vậy. DDTank41 thì khác: x3 nhân `CurrentDamagePlus` với 0,5 còn mỗi mức % **cộng** thẳng vào nó (`AddWoudSpell`), nên +50% rồi x3 ra 0,75 mỗi tia, x3 rồi +50% ra 1,0 mỗi tia. Skyline giữ 0,75 là lệch có chủ ý, vì kết quả không được phụ thuộc thứ tự bấm. Ca kiểm `tests/match_rules_items.gd` (x3 và +50% hai thứ tự cùng sát thương).
- **Ô bị khóa:** ô bị món đã dùng khóa hiện đen trắng có ổ khóa ở góc phải trên, tooltip ghi món gây khóa. Ô thiếu thể lực, hết lần hoặc đang hồi chỉ mờ đi; Bay sẵn có đang hồi ghi số lượt còn chờ trên ô. Ô đã dùng giữ viền chọn. Bấm phím hoặc chuột vào ô không dùng được thì dòng phản hồi ghi lý do, dạng "+2 · Thiếu 18 thể lực (còn 92, cần 110)." (SD-02 4.3).
- **Ô túi:** ba ô cạnh thanh máu là đúng ba ô túi chọn ở Phòng chờ, cùng thứ tự. Món trùng là các ô riêng, mỗi ô dùng một lần; ô đã dùng ở lượt trước mờ và ghi 0. Ô trống ghi "Trống". Khiên là kỹ năng sẵn có, nằm cạnh Bay (F) ở đầu dock. Luật giữ túi ở `MatchRules.bags`, `bag_spent`, `use_bag()`, `bag_block()`.
- **Bắn nhiều viên ([SD-12 GM-14](../plan/sd-12-gunny-mechanics.md#gm-14--chỉnh-góc-giữa-các-viên-của-1-và-2)):** lượt bắn kế tiếp của +1/+2 rời nòng đúng 1,0 giây (25 bước bay) sau lần phóng trước, kể cả khi viên trước còn bay, như bộ đếm 1.000 ms của Gunny 4.1. Lực, hướng, gió, loại đạn, hệ số sát thương và thể lực đã tiêu khóa từ lúc nhả. Trong lúc còn viên chờ, người bắn chỉnh góc viên kế bằng ↑/↓ hoặc mặt số góc, không giới hạn số độ, kẹp trong giới hạn của vũ khí. x3 tỏa ba tia quanh góc của từng lượt. Mỗi vụ nổ tính sát thương và Nộ riêng. Có người về 0 HP thì hủy các viên còn lại và phân xử ngay. Lượt chỉ đổi khi mọi viên của loạt đã giải xong.
- **Bay:** dùng Bay sẵn có bằng F (ô cạnh mặt số góc), hoặc Bay mua bằng ô túi chứa nó, rồi giữ–thả để bắn. Luật thử chỗ đáp từ điểm rơi, lùi dần về phía người bắn mỗi 2 đơn vị, tối đa 120. Chỗ đáp phải có mặt đỡ và thân nhân vật không chồng địa hình. Được đáp đè lên đối thủ như DDTank41 (phản hồi chơi thử 2026-12-14). Đạn trúng đỉnh vật cản thì có thể đứng trên đỉnh. Không có chỗ hợp lệ hoặc đạn ra khỏi sân thì đứng nguyên. Nếu đáp đúng điểm xuất phát, HUD báo đáp tại chỗ.
- **Bay nội tại và Bay mua kèm:** mọi ghế có sẵn Bay miễn phí, dùng được ngay từ lượt đầu. Sau khi dùng Bay (kể cả bắn trượt hay bỏ lượt) phải đợi 2 lượt trận mới dùng lại bản nội tại, theo [Gunny 4.1](../design/gunny-reference-sources.md) (`FLY_CD = 2`, `Player.UseFlySkill`). **Bay mua là một ô túi riêng, tách khỏi Bay nội tại (chốt 2026-12-15, SD-02 4.3):** F luôn dùng bản nội tại và không bao giờ tiêu ô mua; ô Bay mua dùng được cả khi bản nội tại đang chờ, và không đặt lại hồi chiêu nội tại. Mỗi ô mua dùng một lần, mua hai Bay là hai ô. Một lượt chỉ dùng một Bay. Bay mua vẫn tốn 150 thể lực. Dùng Bay là đặt lại hồi chiêu (bản nội tại) hoặc tiêu ô (bản mua) ngay, kể cả khi sau đó bỏ lượt. Phòng tập vẫn không có Bay. **Đổi lượt:** như DDTank41, máy bay chạm là người bắn đứng ngay ở chỗ mới và lượt đổi như sau mọi phát bắn; vệt sáng 0,3 giây ở chỗ cũ và chỗ mới không giữ lượt ([GM-15.5](../plan/sd-12-gunny-mechanics.md#gm-15--bay-nội-tại-có-hồi-chiêu), thay 2026-12-16).
- **Băng:** Băng chỉ làm đối thủ mất lượt, không gây sát thương ([GM-5](../plan/sd-12-gunny-mechanics.md#gm-5--băng-theo-gunny-thay-q3g4-phần-phá-băng)). Đối thủ có thân trong vùng nổ bị khóa 2 lượt: không đi, không bắn, không dùng đạo cụ. Băng không tác động lên người bắn.
  - **Đếm lượt:** chỉ lượt của người bị băng mới trừ Băng. Lượt của người bắn không trừ. Mỗi lượt bị bỏ vẫn tăng số lượt, đổi gió và cộng Delay `max(delay + gốc(Nhanh), delay_đối_thủ)`, nên người bắn chỉ chen được một lượt giữa hai lần đối thủ bị bỏ.
  - **Phá băng:** người bị băng có thân trong vùng nổ của đạn sát thương thì chịu đủ sát thương rồi tan ngay, kể cả khi sát thương làm tròn hoặc Khiên đưa về 0 HP. Vụ nổ ngoài bán kính không làm tan. Người bắn càng có nhiều lượt chen giữa thì càng nhiều cơ hội bắn trúng, và băng càng dễ tan sớm.
  - **Diễn biến 1v1:** P1 bắn Băng trúng P2 → P2 mất lượt 1 → P1 bắn. Nếu phát này trúng P2 thì P2 tan và được chơi ngay. Nếu không trúng, P2 mất lượt 2, tan băng, rồi P1 bắn tiếp.
  - **Miễn Băng:** không có miễn nhiễm (`FREEZE_IMMUNE_TURNS` bằng 0), kể cả khi mua nhiều ô Băng, như DDTank41 (chốt 2026-12-16, [GM-8c](../plan/sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny)). Băng trúng người đang bị băng đặt lại 2 lượt. Đạn sát thương trúng là tan, nên giữ khóa bằng Băng liên tiếp thì người bắn không gây được sát thương. Cần đánh giá cân bằng khi chơi thử.
- Phòng tập chỉ có +30%, +1, +2, x3, dùng được khi công tắc kỹ năng bật. Một loạt nhiều viên tính là một phát và tối đa một lần trúng.

### Bóng thưởng (SD-07 Q7)

Luật nằm trong `battle/match_rules.gd` (`_spawn_balloon`, `_try_pick_balloon`, `item_cost`). Hình và lý do ở [bóng bay thưởng](../design/bong-bay-thuong-dao-cu.md).

- **Sinh:** khi đổi lượt, nếu loạt vừa bắn làm mất HP của bất kỳ ai, có 35% thả một bóng. Bỏ lượt, hết giờ, Phòng tập và phòng tắt đạo cụ không sinh. Sân có tối đa 1 bóng.
- **Chỗ:** một điểm ngẫu nhiên trên đường bay của loạt đó (mỗi bước bay 1/25 s). Khung 30×30 nằm trọn trong sân, tâm cách tâm mỗi nhân vật ≥ 120 px, cách mặt đất bên dưới ≥ 60 px, không chạm khối địa hình. Không có điểm hợp lệ thì không sinh.
- **Tồn tại:** đứng yên, không trôi theo gió, không hết hạn. Hố mới không làm bóng rơi.
- **Nhặt:** đạn bay xuyên khung 30×30 trước khi chạm đất hay người thì nhặt, kể cả viên +1/+2, tia bên của x3, Pow và Hạt nhân. Đạn bay tiếp, không đổi đường. Băng và Bay không nhặt. Nổ gần không tính.
- **Thưởng:** người bắn nhận 1 lượt dùng **miễn thể lực** của một món ngẫu nhiên đều nhau trong +1, +2, x3, +20%, +30%. Mỗi ghế giữ tối đa 1; nhặt món mới thì thay món cũ. Món miễn phí giữ qua các lượt, qua bỏ lượt và hết giờ, đến khi bắn một loạt có chọn món đó. Chọn món miễn phí không tốn thể lực và không cộng Delay. Đổi +2 miễn phí sang +1 thì trả đủ giá +1.
- **Ngẫu nhiên:** bóng dùng bộ sinh số riêng theo hạt giống trận (`BALLOON_SEED_SALT`), nên gió và chí mạng không đổi khi thêm bóng.
- **Sự kiện:** `balloon_spawn` (`point`), `balloon_pickup` (`player`, `item`, `point`), `free_item_used` (`player`, `item`).

## Nộ

Trong 1v1, mỗi người bắt đầu với 0 Nộ, tối đa 100 ([GM-4](../plan/sd-12-gunny-mechanics.md#gm-4--cách-tích-nộ-theo-gunny-thay-g5)). Mỗi lần nhả hợp lệ cộng 10 Nộ cho người bắn, kể cả khi trượt. Một loạt +1, +2 hay x3 tính là một lần nhả. Cứ 4 HP thực mất do đạn của đối thủ cộng 1 điểm Nộ, tính theo từng vụ nổ. [Bỏ lượt](match-flow.md#bỏ-lượt-và-hết-giờ) chủ động cộng 20 Nộ. Hết giờ và bị Băng mất lượt không cộng. Hai bên đổi phát trúng thẳng thì đầy thanh trong khoảng 2 phát của mình. Bắn trượt liên tục thì đầy ở phát thứ 10. Khiên làm giảm cả sát thương nhận và Nộ thu được. Tự bắn trúng mình không sinh Nộ.

Ô túi Kích nộ cộng thẳng 50 Nộ (xem [Đạo cụ](#đạo-cụ)). Khi đầy thanh, dùng nút **Nộ** hoặc phím **Q** trong lúc ngắm để bật Nộ. Bật là tiêu hết thanh ngay, không hủy được, kể cả khi sau đó bỏ lượt (SD-07 D1, như DDTank41 `UseSpecialSkill`). Phát bắn vẫn cộng 10 Nộ của lần nhả. Ống gió nhân sát thương lên đối thủ với 1,2. Pow **nhân** với tổng `1 + Σ%` của đạo cụ tăng sát thương, ví dụ +50% với Pow 1,2 ra 1,8, không phải 1,7. Chí mạng nhân tiếp lên tích này, không có trần. Chín mẫu cơ bản dùng [hệ số Pow riêng](../plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận). Sấm Sét và Giỏ Đồ có Pow ba tia. Sấm Sét xuyên một phần giáp khi bật Pow. Nộ dùng được cùng Khiên, +1, +2 và các mức tăng sát thương, dùng trước hay sau khi bật đều được (SD-07 D2). Nộ và x3 loại trừ nhau theo cả hai thứ tự (G5). Nộ cũng loại trừ Băng, Bay và Hạt nhân. Pow ba tia của Sấm Sét và Giỏ Đồ vẫn giữ. Chơi lại đặt cả hai thanh về 0. Phòng tập không có Nộ.

Các số trên là thông số thử. Đo thời lượng trận và tần suất dùng từng món ở mốc chơi thử 2, với một ván bật và một ván tắt đạo cụ.
