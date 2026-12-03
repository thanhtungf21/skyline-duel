# SD-13 — Cấp, kinh nghiệm và HP nhân vật

**Trạng thái** — Phân tích ngày 2026-12-03, chưa đổi mã. Người dùng đã chốt L1–L7 cùng ngày, xem [Đã chốt](#đã-chốt). LV-1 đến LV-4 xong cùng ngày. L8 chờ số liệu LV-5. Task này thay phần "HP theo cấp để sau" của [SD-12 GM-6](sd-12-gunny-mechanics.md#gm-6--hp-theo-nhân-vật-thay-q1-cho-chế-độ-chỉ-số-thật) và nối với tiến trình cường hóa của [SD-11](sd-11-equipment.md#công-thức-sát-thương-cường-hóa-theo-gunny-pc).

**Mục tiêu.** Nhân vật có cấp 1 đến 50, nhận kinh nghiệm sau mỗi trận và tăng HP theo cấp như Gunny. Số phát hạ gục theo cấp được đo và ghi lại, so với mốc 4–6 phát của [G12](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt). Lớp luật trận chỉ nhận `max_hp` đã tính sẵn, không đọc hồ sơ ([ranh giới kỹ thuật](../rules/architecture.md)).

## Đã chốt

| Mã | Quyết định (2026-12-03) |
| --- | --- |
| L1 | **Chép nguyên bảng HP gốc Gunny**: 500 ở cấp 1 đến 5.650 ở cấp 50, cộng `floor(Thủ / 10)`. Không dùng đường nén 0,4 đã đề xuất. Phòng Công bằng vẫn 1.000 HP cho cả hai (GM-6). |
| L2 | Bảng lên cấp tự đặt: `làm_tròn(3,6 × L + 0,72 × L²)`, khoảng 590 trận tới cấp 50. Giữ công thức nhận kinh nghiệm theo cấp đối thủ của Gunny. |
| L3 | Trận local: hồ sơ là P1, chỉ P1 nhận kinh nghiệm, P2 dùng cùng cấp với P1 cho tới SD-06. |
| L4 | Mọi trận 1v1 đánh tới kết quả đều cho kinh nghiệm. Phòng tập không cho. |
| L5 | Bỏ trận giữa chừng (về phòng, chơi lại, thoát game) không nhận kinh nghiệm. Chưa trừ kinh nghiệm như Gunny ở bản local. |
| L6 | Bản local chưa khóa tính năng theo cấp. Danh sách mở khóa của Gunny giữ làm tham khảo cho bản online. |
| L7 | Đối thủ cao hơn từ 5 cấp thì cộng thêm `20 × chênh_cấp` kinh nghiệm. Xét lại khi có ghép trận. |

## Hiện trạng

- `MatchRules.MAX_HP = 1000` cho cả hai ghế. HUD, thanh máu trong trận và phòng tập đọc thẳng hằng này.
- Hồ sơ local (`equipment/profile.gd`, phiên bản 2) có ví, kho đồ, cấp cường hóa và sổ cái. **Chưa có cấp nhân vật hay kinh nghiệm.**
- Thưởng sau 1v1 (`Economy.reward_duel`) cộng Vàng, mảnh kính và đá cho một hồ sơ, không phân biệt ghế thắng hay thua. Trận local là hai người chung một máy.
- Sát thương vũ khí tăng 10% lũy tiến theo cấp cường hóa: 220 ở +0, 354 ở +5, 690 ở +12.

## Nguồn và độ tin cậy

Không tìm được bảng cấp, kinh nghiệm hay HP chính thức của VNG. Mọi số dưới đây lấy từ **mã giả lập máy chủ DDTank** trên GitHub, dịch ngược từ bản 7Road, nên có thể khác Gunny hiện hành. Vì vậy chỉ dùng làm **mốc tham khảo về hình dạng đường cong**, không chép nguyên số.

- **[E1]** [SkelletonX/DDTank4.1](https://github.com/SkelletonX/DDTank4.1): `Request/levellist.xml`, `GamePlayer.cs` (HP), `PVPGame.cs` (kinh nghiệm), `ProxyRoomMgr.cs` (ghép trận), `HallStateView.as` (mở khóa theo cấp), `SimpleBomb.cs` (sát thương).
- **[E2]** [tohru48/DDT-6600](https://github.com/tohru48/DDT-6600): `levellist.xml` đến cấp 70, cấp 1–50 trùng E1. `Experience.as` xác nhận kinh nghiệm là số cộng dồn.

## Cơ chế Gunny (DDTank)

### Cấp và HP gốc

Trần cấp 50 ở bản 4.1, 70 ở bản 6.6. Kinh nghiệm (GP) là tổng cộng dồn. Mỗi cấp có một mức HP gốc ("Blood") [E1].

| Cấp | GP cộng dồn | GP lên cấp kế | HP gốc |
| ---: | ---: | ---: | ---: |
| 1 | 0 | 37 | 500 |
| 5 | 1.283 | 1.518 | 900 |
| 10 | 25.899 | 13.392 | 1.450 |
| 15 | 152.630 | 49.842 | 1.850 |
| 20 | 538.554 | 128.688 | 2.450 |
| 25 | 1.437.053 | 316.050 | 3.300 |
| 30 | 3.490.849 | 654.336 | 3.700 |
| 35 | 7.579.710 | 1.101.464 | 4.550 |
| 40 | 14.324.419 | 1.939.316 | 5.150 |
| 45 | 28.756.036 | 4.825.640 | 5.400 |
| 50 | 63.832.646 | — | 5.650 |

HP gốc tăng 50–170 mỗi cấp, chậm lại từ cấp 41. GP lên cấp tăng 1,2–1,7 lần mỗi cấp.

### Công thức HP

```
HP = (cộng_phẳng + HP_gốc(cấp) + Phòng_thủ / 10) × (1 + %HP_trang_bị)
```

`cộng_phẳng` gồm vật tổ, đá quý, thẻ bài, tu luyện và thú cưng. **1 HP mỗi 10 Phòng thủ** khớp đề xuất GM-6. Không thấy nguồn cho tỷ lệ 1/7. Nón và áo cho Hộ giáp, không cho HP [E1].

### Kinh nghiệm sau trận PvP

```
GP = ceil(((thắng ? 2 : 0) + min(sát_thương, 300 × cấp_TB_đối_thủ) × 0,001 + hạ_gục × 0,5 + (trúng_hết ? 2 : 0))
          × cấp_TB_đối_thủ × (0,9 + (số_đối_thủ − 1) × 0,3))
```

- Chỉ phòng xếp hạng có kinh nghiệm PvP [E1].
- Đối thủ cao hơn từ 5 cấp: +200 GP. Không gây sát thương: 1 GP. Bỏ trận giữa chừng: trừ `cấp × 12` GP.
- Kết quả nhân thêm hệ số máy chủ, thẻ nhân đôi kinh nghiệm và hệ số chống nghiện.
- Kinh nghiệm **tỷ lệ với cấp đối thủ**, nên người cấp cao nhận nhiều hơn mỗi trận. Điều này bù phần nào cho bảng GP tăng nhanh.

Ví dụ thắng 1v1 trước đối thủ cấp 20, gây 1.000 sát thương và hạ gục: `(2 + 1 + 0,5) × 20 × 0,9 = 63 GP`. Lên cấp 21 cần 128.688 GP, tức khoảng 2.000 trận thắng như vậy. Gunny bù bằng nhiệm vụ, phó bản và sự kiện. Nguồn không ghi trần kinh nghiệm mỗi ngày.

### Mở khóa theo cấp và ghép trận

- Mở khóa trong E1: phòng đấu cấp 2, cửa hàng cấp 3, bang hội cấp 7, phó bản cấp 8, bảng xếp hạng cấp 12, đấu giá cấp 30.
- Ghép trận theo cấp trung bình gần nhất, cửa sổ nới dần theo thời gian chờ. Tách cứng hai nhóm: từ 40 trở xuống và trên 40.

## Phân tích cho Skyline Duel

### 1. Bảng HP Gunny với vũ khí của dự án

Với vũ khí 220 tăng 10% mỗi cấp cường hóa, bảng HP Gunny cho số phát trúng thẳng để hạ gục như sau (bỏ qua chỉ số):

| Cấp | HP Gunny | +0 | +5 | +12 |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 500 | 2,3 | 1,4 | 0,7 |
| 10 | 1.450 | 6,6 | 4,1 | 2,1 |
| 20 | 2.450 | 11,1 | 6,9 | 3,5 |
| 30 | 3.700 | 16,8 | 10,4 | 5,4 |
| 50 | 5.650 | 25,7 | 15,9 | 8,2 |

Cấp 1 chết sau 2–3 phát, cấp 50 cần 8 phát kể cả khi đã +12, dễ chạm trần 30 lượt ([G13](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt)). Đề xuất ban đầu là nén đường này về 1.000–3.060 HP. Người dùng chọn chép nguyên (L1), hệ quả ở mục 2.

### 2. Hệ quả của bảng HP Gunny (L1)

```
HP_tối_đa(cấp) = Blood_Gunny(cấp) + floor(Thủ / 10)
```

Lưu đủ 50 cấp thành dữ liệu theo bảng E1. Nếu đồ đi đúng tầm cấp (khoảng +1 mỗi 4 cấp), số phát trúng thẳng để hạ gục khi chưa tính chỉ số là:

| Cấp | HP | Tầm đồ | Sát thương | Phát hạ gục |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 500 | +0 | 220 | 2,3 |
| 10 | 1.450 | +2 | 266 | 5,5 |
| 20 | 2.450 | +5 | 354 | 6,9 |
| 30 | 3.700 | +7 | 429 | 8,6 |
| 40 | 5.150 | +10 | 571 | 9,0 |
| 50 | 5.650 | +12 | 690 | 8,2 |

- **Cấp thấp:** trận rất ngắn. Cấp 1 chết sau 3 phát, một tổ hợp +1 kèm +50% có thể hạ gần hết máu trong một lượt.
- **Cấp cao:** từ cấp 20 trở lên vượt mốc 4–6 phát. Với tỷ lệ trúng thực tế, trận cấp 30–50 dễ chạm trần 30 lượt và phân xử bằng % HP.
- Gunny bù phần này bằng Tấn công từ châu báu, thẻ, thú cưng và tu luyện. Dự án chưa có các nguồn đó, nên LV-5 phải đo trước khi chơi thử. Các đòn bẩy nếu cần: Tấn công theo cấp, nâng trần lượt theo cấp, hoặc tăng hệ số cường hóa (xem L8).
- Phòng Công bằng giữ 1.000 HP. Kiểm thử luật hiện có chạy ở chế độ này nên không đổi số.

### 3. Kèo lệch cấp

Khi cùng mức đồ, HP lệch làm kèo lệch rõ:

| Kèo | Đồ | Cấp thấp cần | Cấp cao cần |
| --- | ---: | ---: | ---: |
| Cấp 20 – cấp 25 | +5 | 9,3 phát | 6,9 phát |
| Cấp 10 – cấp 30 | +5 | 10,4 phát | 4,1 phát |
| Cấp 1 – cấp 50 | +12 | 8,2 phát | 0,7 phát |

Lệch 5 cấp đã chênh khoảng 2,4 phát, lệch 20 cấp thì gần như thua chắc. Cần đủ ba lớp bảo vệ:

- **Phòng Công bằng** khóa cả hai ở 1.000 HP (GM-6 đã chốt).
- **Ghép trận theo dải cấp** khi có SD-06, ví dụ dải ±5 nới dần như Gunny.
- **Thưởng kèo khó:** đối thủ cao hơn từ 5 cấp thì thêm kinh nghiệm.

### 4. Không chép nguyên đường kinh nghiệm

Bảng Gunny cần khoảng 64 triệu GP để lên cấp 50, sống nhờ nhiều nguồn ngoài PvP. Dự án hiện chỉ có trận 1v1. Đề xuất **giữ công thức nhận kinh nghiệm theo cấp đối thủ của Gunny** nhưng **tự đặt bảng lên cấp** theo số trận mục tiêu.

**Kinh nghiệm mỗi trận (1v1):**

```
KN = ceil(((thắng ? 2 : 0) + min(sát_thương, 300 × cấp_đối_thủ) × 0,001 + hạ_gục × 0,5) × cấp_đối_thủ × 0,9)
     + (cấp_đối_thủ ≥ cấp + 5 ? thưởng_kèo_khó : 0)
KN tối thiểu 1 nếu không gây sát thương. Bỏ trận: không nhận kinh nghiệm.
```

Ví dụ: cấp 10 thắng, gây 1.000 sát thương và hạ gục: 32 KN, thua với 600 sát thương: 6 KN. Ở cấp 30 là 95 và 17 KN.

**Bảng lên cấp:** `KN_lên_cấp_kế(L) = làm_tròn(3,6 × L + 0,72 × L²)`. Công thức này đặt số trận mỗi cấp tăng dần từ khoảng 2 trận ở cấp 1 lên 22 trận ở cấp 49, với giả định thắng thua 50/50 và trung bình `1,8 × cấp` KN mỗi trận.

| Cấp | KN lên cấp kế | KN cộng dồn | Số trận tích lũy |
| ---: | ---: | ---: | ---: |
| 1 | 4 | 0 | 0 |
| 5 | 36 | 57 | 12 |
| 10 | 108 | 367 | 36 |
| 20 | 360 | 2.462 | 114 |
| 30 | 756 | 7.725 | 232 |
| 40 | 1.296 | 17.597 | 390 |
| 50 | — | 33.516 | 588 |

Khoảng 590 trận để lên cấp 50, tức vài tháng nếu chơi đều mỗi ngày. Số này là mốc thử, cần mô phỏng và chơi thử để chỉnh hệ số.

### 5. Trận local hai người chung máy

Hồ sơ local chỉ có một nhân vật, trong khi hai ghế cùng chơi trên một máy. Cần chốt kinh nghiệm cộng cho ai và HP của ghế còn lại lấy từ đâu. Đề xuất: hồ sơ là **P1**, chỉ P1 nhận kinh nghiệm, P2 dùng cùng cấp với P1 cho tới khi có SD-06. Khi lên máy chủ, mỗi tài khoản nhận kinh nghiệm riêng và máy chủ tính `max_hp`.

## Câu hỏi cần chốt

| Mã | Câu hỏi | Đề xuất |
| --- | --- | --- |
| L1–L7 | Đã chốt, xem [Đã chốt](#đã-chốt). | — |
| L8 | Nếu LV-5 cho thấy trận cấp cao thường chạm trần 30 lượt: thêm Tấn công theo cấp, nâng trần lượt, hay tăng hệ số cường hóa? | Chốt sau khi có số liệu LV-5. |

## Chia task khi triển khai

| Bước | Nội dung | Phụ thuộc |
| --- | --- | --- |
| LV-1 | **Xong.** `equipment/character_level.gd` giữ bảng HP gốc 50 cấp, KN lên cấp, `max_hp(cấp, Thủ)` và `duel_xp`. Hồ sơ v3 chỉ lưu `xp` cộng dồn, cấp suy ra bằng `Profile.character_level()` để hai trường không lệch nhau. Hồ sơ v1, v2 lên v3 với 0 KN. Kiểm thử: `godot --headless --path . --script res://tests/character_level.gd`. | L1, L2 đã chốt |
| LV-2 | **Xong.** `MatchRules.max_hp` theo ghế, đọc từ `max_hp` trong cấu hình ghế, thiếu thì 1.000. `Economy.weapon_combat(hồ_sơ, đồ, cấp)` tính `HP gốc + Thủ/10 + max_hp của trang bị` (catalog có sẵn vài món +18 đến +50 HP). Arena truyền cấp hồ sơ cho cả hai ghế, phòng tập truyền cấp 0 nên bia giữ 1.000. HUD, thanh máu, ngưỡng máu thấp đọc theo ghế. Chưa có luật hết 30 lượt trong mã nên chưa có chỗ so % HP. Chưa có công tắc phòng Công bằng trong sảnh. | LV-1 |
| LV-3 | **Xong.** Lớp luật đếm `damage_dealt` theo ghế. Khi trận kết thúc, Arena tính `duel_xp` cho P1 (hạ gục khi thắng bằng KO, đối thủ cùng cấp) và `Economy.grant_duel_xp` ghi sổ cái `duel_xp` một lần theo mã trận, không chờ lật thẻ. Bỏ trận không tới bước này nên không có KN. Màn thưởng có dải kinh nghiệm theo [phương án A](../design/hub-and-hud.md). Ván chơi lại dùng HP của cấp mới. | LV-1 |
| LV-4 | **Xong** (đủ 4 chỗ, chọn qua `ui-flow`). Sảnh ghi "Khách P1 · Cấp N" kèm thanh KN mỏng. Trang Nhân vật ghi "Cấp N · KN x / y" và HP tối đa. Phòng 1v1 ghi "LvN · HP" ở hàng tên mỗi ghế, cập nhật khi đổi vũ khí. Trong trận, huy hiệu trên đầu ghi "LvN" cạnh P1/P2. Phòng 1v1 cũng đã sửa giá đạo cụ cũ (+1/+2/x3 về 110). | LV-3 |
| LV-5 | Mô phỏng kèo cùng cấp và lệch cấp bằng `tools/sim_stats_balance.py`: số phát hạ gục và tỷ lệ chạm trần 30 lượt. Kết quả dùng để chốt L8. | LV-2 |

## Nghiệm thu

- Cấp 1 có 500 HP, cấp 50 có 5.650 HP, mọi cấp đúng bảng E1. Thủ cộng `floor(Thủ / 10)`. Phòng Công bằng luôn 1.000 cho cả hai.
- HUD, thanh máu, phòng tập và so % HP khi hết 30 lượt đều đọc `max_hp` theo ghế.
- Sau một trận 1v1 hoàn thành, hồ sơ nhận đúng kinh nghiệm theo công thức, chỉ một lần mỗi trận, lên cấp khi đủ và giữ phần dư.
- Hồ sơ v2 cũ mở được, nhận cấp 1 và 0 KN.
- LV-5 ghi số phát hạ gục và tỷ lệ chạm trần 30 lượt ở các cấp 1, 20 và 50, cùng cấp và lệch 5 cấp.
