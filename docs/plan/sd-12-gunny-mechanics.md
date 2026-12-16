# SD-12 — Chuyển cơ chế trận theo Gunny

**Trạng thái** — Lập ngày 2026-12-03. Người dùng đã duyệt mọi đề xuất cùng ngày, xem [Đã chốt](#đã-chốt). GM-8a, GM-1, GM-2, GM-3, GM-4, GM-5, GM-7, GM-9 và GM-10 đã xong (luật, HUD, kiểm thử). GM-11 (sân rộng, camera, lực, bản đồ nhỏ) đã làm. GM-6 chuyển sang SD-13. GM-14 (chỉnh góc giữa các viên +1/+2) đã làm 2026-12-08. GM-8b (Đổi gió), GM-8c (khung túi 3 ô) và GM-8d (Kích nộ) xong 2026-12-16. Khi một task đã chốt và triển khai, ghi luật vào [luật hiện hành](../rules/README.md) rồi đánh dấu xong ở đây.

**Mục tiêu.** Đưa tám cơ chế về gần Gunny: thứ tự lượt, chi phí đạo cụ, tăng sát thương, cách tích Nộ, Băng, HP, di chuyển và danh mục đạo cụ. Lớp luật vẫn chạy được offline và trên máy chủ, như [ranh giới kỹ thuật](../rules/architecture.md) yêu cầu.

**Ngoài phạm vi lúc này.** Tên chín vũ khí và bảng số WOW đang lấy nguyên từ Gunny ([SD-11](sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow)). Người dùng quyết định giữ nguyên trong lúc làm SD-12, rồi đổi tên và chỉnh số sau khi SD-12 xong.

## Đã chốt

Người dùng đồng ý toàn bộ ngày 2026-12-03. Thứ tự: GM-8a (tra cứu) song song GM-1 → GM-2 + GM-3 → GM-4 → GM-5 → GM-7 → GM-6 → GM-8b–d.

| Mã | Quyết định |
| --- | --- |
| GM-1.1 | `w = 6`. Sát thương trúng thẳng trên 1.000 Delay (100 Nhanh): thường 146, +1 183, +1 × x3 210. Đạo cụ vẫn có lời nhưng không áp đảo. Tiêu 110 thể lực cho đối thủ khoảng 44% lượt nhiều hơn trong dài hạn. |
| GM-1.2 | Tính `Công / 10` vào Delay mỗi phát. |
| GM-1.3 | Bỏ lượt chủ động làm trong GM-1, cộng 20 Nộ (G5). |
| GM-2.1 | Ngân sách `240 + floor(Nhanh / 30)` áp ngay. |
| GM-2.2 | Giữ x3 hệ số 0,4 khi đi cùng +1 làm dự phòng sau chơi thử. |
| GM-3.1 | Đạo cụ % dùng được cùng Nộ. Cộng Pow vào cùng hệ số: `1 + Σ% + (Pow − 1)`. |
| GM-3.2 | Giữ Khiên trong SD-12. |
| GM-3.3 | Phím chốt khi chạy `ui-flow`. |
| GM-4.1 | Giữ 4 HP ra 1 Nộ. Với +10 mỗi phát, Pow đầu tiên sau khoảng 3,5 vòng. |
| GM-4.2 | Kích nộ thuộc GM-8. |
| GM-5.1 | Không có miễn Băng, kể cả khi mang nhiều ô Băng (chốt lại ở GM-8c 2026-12-16, như DDTank41). Băng chồng Băng đặt lại 2 lượt. |
| GM-5.2 | Vụ nổ làm tròn về 0 HP vẫn phá băng. Người dùng xác nhận lại ngày 2026-12-03: trúng vùng nổ của đạn sát thương là tan, không cần mất HP thật. Thay Q3 và G4 (vỡ khi mất HP). |
| GM-5.3 | "2 lượt" đếm lượt của người bị băng, không đếm lượt của người bắn. Nguồn Gunny không nói đếm lượt của ai. Xác nhận ngày 2026-12-03. |
| GM-6 | Thủ ra HP theo `Thủ / 10`. HP theo cấp và dòng HP trên nón, áo để sau. |
| GM-7 | 1 thể lực mỗi đơn vị đi. Thể lực đi không cộng Delay ở bản đầu. |
| GM-8 | Giới hạn Băng, Bay theo kết quả GM-8a. Đạo cụ hỗ trợ cấp miễn phí trong bản local. |

## Nguồn và độ tin cậy

Số liệu Gunny lấy từ các bản đối chiếu đã có: [báo cáo 1v1](../design/gameplay-review-1v1.md#nguồn) (ký hiệu [S1]–[S20]), [tham chiếu đạo cụ SD-07](sd-07-items.md#tham-chiếu) và [nghiên cứu chỉ số SD-10](sd-10-stats.md#tham-khảo-nghiên-cứu-gunny-và-ddtank). **CXM** nghĩa là chưa xác minh được hoặc các nguồn mâu thuẫn. Phần lớn chi phí thể lực và công thức Delay chỉ có ở diễn đàn hoặc mã máy chủ giả lập DDTank. Vì vậy mọi số trong trang này là **mốc thử**. Cấu trúc cơ chế thì theo Gunny.

## Quyết định đã duyệt sẽ bị thay

| Mã cũ | Đang chốt | SD-12 đề xuất |
| --- | --- | --- |
| [G2, G3](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt) | Delay `110 + 0,5 × thể lực`, không tính Nhanh hay Công | GM-1: Delay gốc theo Nhanh, cộng thêm phần theo Công và thể lực đã tiêu |
| Code hiện tại | Lượt nối theo chênh Nhanh, ngưỡng 12 (`TEMPO_THRESHOLD`) | GM-1 thay hoàn toàn |
| [SD-07 giá món](../rules/health-and-skills.md#đạo-cụ) | +1 70, +2 130, x3 120 | GM-2: +1, +2, x3 cùng giá 110 |
| Kỹ năng Tăng sát thương | ×1,3, giá 100 | GM-3: món +30% (giá 70) và +50% (giá 85), cộng dồn được |
| [G5](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt) | +5 Nộ mỗi phát (chưa làm) | GM-4: +10 Nộ mỗi phát, +20 khi bỏ lượt |
| [G4](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt), Q3 | Băng vỡ khi mất HP thật, có miễn Băng | GM-5: vỡ khi bị trúng, cân nhắc bỏ miễn Băng |
| [Q1](sd-07-items.md#đã-chốt) | HP cố định 1000 | GM-6: HP theo nhân vật, riêng phòng Công bằng giữ 1000 |
| [Luật di chuyển](../rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định) | 180 đơn vị quãng đường riêng | GM-7: đi tốn thể lực chung |
| [Q4](sd-07-items.md#đã-chốt) | Băng, Bay mỗi trận 1 lần, chỉ có 5 món | GM-8: đạo cụ chiến đấu và đạo cụ hỗ trợ theo Gunny |

## Thứ tự làm

Giá đạo cụ chỉ có ý nghĩa khi thể lực đã tiêu đổi thành Delay. Vì vậy làm GM-1 trước.

```
GM-1 Delay ──┬─> GM-2 Giá đạo cụ ──> GM-3 Tăng sát thương ──> GM-8 Danh mục đạo cụ
             ├─> GM-4 Nộ (cần lệnh bỏ lượt)
             ├─> GM-5 Băng
             └─> GM-7 Di chuyển tốn thể lực (dùng SD-09 cho leo dốc, rơi vực)
GM-6 HP độc lập, nên làm trước khi cân bằng lại GM-2/GM-3
```

Sau mỗi task: chạy `match_rules_items.gd` và `ui_smoke.gd`, cập nhật luật hiện hành. Riêng task có đổi HUD thì gọi skill `ui-flow` và render 960×540 cùng 640×360.

---

## GM-1 · Thứ tự lượt theo Delay (thay SD-08 G2/G3)

**Đã xong 2026-12-03.** Luật ở [trạng thái trận](../rules/match-flow.md). `match_rules.gd` có `delay`, `turn_delay()`, `pending_delay()`, `forecast()`, `pass_turn()`. HUD có dải Tiếp và nút Bỏ lượt (phím P), theo phương án A của `ui-flow`. `match_rules_items.gd` và `ui_smoke.gd` (`--fixed-fps 60`) đạt.

**Hiện tại.** Người mở trận theo Nhanh, bằng nhau thì bốc thăm (G22). Các lượt sau xen kẽ. Bên có Nhanh cao tích `min(4, floor(Nhanh/60))` điểm mỗi lượt, đủ 12 điểm thì được thêm một lượt (`_next_turn`, `match_rules.gd`). Ví dụ Phi Tiêu (275 Nhanh) gặp Pháo (44 Nhanh) được thêm lượt sau mỗi 3 lượt của mình, tức khoảng 25%. Thể lực đã tiêu không ảnh hưởng tới thứ tự lượt.

**Gunny.** Nhanh cao thì đi trước. Sau đó lượt thuộc về người có Delay tích lũy thấp hơn, nên một bên có thể đi hai lượt liền ([S2], [S6]). Mỗi phát cộng Delay theo Nhanh, theo Công và theo thể lực đã tiêu. Mã giả lập ghi phần Delay gốc là `1600 − 1200 × Nhanh / (Nhanh + 1200)` và phần theo Công là `Công / 10` (CXM, [S4], [S7]). Phím P bỏ lượt và cộng 20 Nộ.

**Đề xuất.**

```
delay[người_bắn] += gốc(Nhanh) + Công / 10 + w × thể_lực_đã_tiêu
gốc(Nhanh) = 1600 − 1200 × Nhanh / (Nhanh + 1200)
```

- Lượt kế thuộc người có Delay thấp hơn. Hòa thì người vừa đi nhường lượt (giữ luật hòa của SD-08). Trừ Delay thấp nhất khỏi cả hai để số không lớn dần.
- Hết giờ hoặc bỏ lượt chủ động: cộng `gốc(Nhanh)` cùng phần thể lực của kỹ năng đã bật, đạo cụ thì được hoàn.
- Băng bỏ lượt dùng `max(delay + gốc(Nhanh), delay_đối_thủ)`, giữ ý G4 để đối thủ luôn có một lượt ngắm giữa hai lần bị bỏ.
- Bỏ `_tempo` và `TEMPO_THRESHOLD`. Người mở trận giữ theo G22.

**Mô phỏng nhanh** (script trong phiên, cả hai cùng 100 Nhanh, P1 dùng đồ trong phát đầu rồi hai bên bắn thường):

| Nhanh | 0 | 44 | 100 | 198 | 275 | 429 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `gốc(Nhanh)` | 1600 | 1558 | 1508 | 1430 | 1376 | 1284 |

| `w` | Sát thương/1.000 Delay: thường · +1 · +1 × x3 | Đối thủ thêm lượt dài hạn khi tiêu 110 / 240 |
| --- | --- | --- |
| 4 | 146 · 203 · 249 | +29% / +64% |
| **6** | 146 · 183 · 210 | +44% / +95% |
| 8 | 146 · 166 · 182 | +58% / +127% |
| 11 | 146 · 146 · 151 | đạo cụ hết lợi |

| `w` | Đối thủ đi liền sau phát 110 thể lực | Sau phát 220 thể lực |
| --- | ---: | ---: |
| 1–6 | 2 | 2 |
| 8 | 2 | 3 |
| ≥ 13,7 | 3 | ≥ 3 |

Khi chênh Nhanh lớn (44 so với 275, hoặc 33 so với 429), sau 30 lượt bên nhanh được 16 lượt, bên chậm 14, tức hơn khoảng 7%. Mức này nhẹ hơn nhiều so với lượt nối hiện tại.

**Câu hỏi cần chốt.**

1. Hệ số `w` cho thể lực. **Đã chốt w = 6** (GM-1.1). Bản đầu đề xuất 4, nhưng đo theo sát thương trên Delay thì 4 làm đạo cụ quá lợi.
2. Có tính phần `Công / 10` không? Phần này chỉ thay đổi 2–3% với chỉ số hiện có. Đề xuất có, để giữ đánh đổi giữa dồn công và đi chậm như Gunny.
3. Có thêm phím bỏ lượt chủ động (P, +20 Nộ) trong GM-1 không? Đề xuất làm cùng GM-4.

**Tác động.** `match_rules.gd` (`_next_turn`, `_pass_turn`, trạng thái `delay[2]`), sự kiện `turn_order`, HUD dự báo hai lượt kế (SD-08 đã mô tả), cấu trúc trạng thái SD-05 bước 6, `match-flow.md`.

**Nghiệm thu.**
- Cùng seed và cùng chuỗi lệnh thì cùng thứ tự lượt.
- Từ Delay ngang nhau, phát thường cho đối thủ 1 lượt, còn phát 110 thể lực cho đối thủ đúng số lượt theo `w` đã chốt.
- Hết giờ, bỏ lượt và Băng bỏ lượt cộng Delay đúng công thức.
- HUD báo đúng người đi tiếp và thay đổi khi chọn hoặc bỏ đạo cụ.
- Kiểm thử cũ về lượt nối được thay bằng ca kiểm thử Delay.

---

## GM-2 · Chi phí đạo cụ theo Gunny (thay giá SD-07)

**Đã xong 2026-12-03.** `ITEM_COSTS` +1/+2/x3 = 110. `stamina_cap()` cho ngân sách `240 + floor(Nhanh / 30)` theo ghế, HUD hiện thể lực trên ngân sách riêng. Delay tính thể lực đã tiêu theo ngân sách đó.

**Hiện tại.** +1 giá 70, +2 giá 130, x3 giá 120, ngân sách 240. Không có Delay nên giá chỉ giới hạn tổ hợp trong một lượt. +2 cùng x3 tốn 250, không dùng được.

**Gunny.** +1, +2, x3 cùng 110 ([S4], [S6], CXM). Hệ số mỗi viên: +1 là 2 × 0,9, +2 là 3 × 0,6, x3 là 3 tia × 0,5 ([S12], chính thức). Gunny Mobi cho dùng x3 cùng +2, ra 9 viên × 0,3 ([S14]). Thể lực là `240 + floor(Nhanh / 30)` ([S3]).

**Đề xuất.**
- Đặt `ITEM_COSTS = [110, 110, 110, 150, 150]`.
- Ngân sách thể lực theo GM-1: `240 + floor(Nhanh / 30)`. Ống gió 100 Nhanh được 243. Phi Tiêu 275 Nhanh được 249.
- x3 cùng +1 hoặc +2 đều tốn 220, nên dùng được trong mọi bộ chỉ số. Tối đa trúng thẳng: +1 × x3 là 6 viên × 99 = 594, +2 × x3 là 9 viên × 66 = 594.
- Giữ ma trận kết hợp hiện tại: +1 và +2 loại trừ nhau, Băng và Bay thay loại đạn.

| Tổ hợp | Thể lực | Tối đa trúng thẳng | Trước SD-12 |
| --- | ---: | ---: | --- |
| +1 | 110 | 396 | 70 |
| +2 | 110 | 396 | 130 |
| x3 | 110 | 330 | 120 |
| +1 × x3 | 220 | 594 | 190 |
| +2 × x3 | 220 | 594 | 250, chưa dùng được |

**Rủi ro.** +1 và +2 cùng giá, cùng tổng sát thương. Trên địa hình cố định, +1 trội vì ít phụ thuộc trúng liên tục ([review P1](../design/gameplay-review-1v1.md)). Khi SD-09 phá được địa hình, +2 khoét được nhiều hố hơn. Nếu không có SD-09, cần đo xem có ai chọn +2 không.

**Câu hỏi cần chốt.**
1. Đổi ngân sách thành `240 + Nhanh/30` ngay trong GM-2 hay đợi GM-1? Đề xuất làm ngay vì luật mới không phụ thuộc Delay.
2. Có giữ phương án dự phòng "x3 hệ số 0,4 khi đi cùng +1" của SD-08 không? Đề xuất giữ làm phương án dự phòng sau chơi thử.

**Nghiệm thu.** Giá mới đúng trong luật, HUD và phòng tập. +2 × x3 dùng được với 240 thể lực. `match_rules_items.gd` cập nhật ca ngân sách. Bảng sát thương tối đa trong [SD-07](sd-07-items.md#luật) được ghi lại.

---

## GM-3 · Tăng sát thương thành đạo cụ % (thay kỹ năng Tăng sát thương)

**Đã xong 2026-12-03.** `Item.DAMAGE_30` (70) và `Item.DAMAGE_50` (85), `damage_multiplier() = 1 + Σ% + (Pow − 1)`. **Đổi 2026-12-16:** thành `(1 + Σ%) × Pow` như DDTank41 (`StuntCommand`, `AddWoudSpell`); thứ tự bấm x3 và % không ảnh hưởng, xem [luật](../rules/health-and-skills.md#đạo-cụ). Bỏ `Skill.BOOST`, chỉ còn Khiên. Công tắc đạo cụ của phòng không khóa hai món % vì chúng thay kỹ năng cũ. HUD theo phương án A đã duyệt qua ảnh preview: hàng kỹ năng `+30% · 70`, `+50% · 85`, `Khiên · 85`, `Nộ`, phím 1 và 8. Dòng phản hồi ghi hệ số tổng. Phòng tập chỉ hiện +30% ở chỗ nút Tăng cũ.

**Hiện tại.** Kỹ năng phím 1, giá 100, nhân ×1,3. Loại trừ với Nộ và với đạn Băng, Bay.

**Gunny.** Đạo cụ phần trăm: +30% giá 70, +50% giá 85. Dùng nhiều món thì **cộng hệ số trước khi nhân** ([S4], [S19], CXM). Gunny có thể còn các mức khác. Cần đọc lại trang đạo cụ VNG ([S12]) trước khi chốt danh mục.

**Đề xuất.**
- Bỏ `Skill.BOOST`. Thêm `Item.DMG_30` (giá 70) và `Item.DMG_50` (giá 85). Dùng cả hai thì hệ số là `1 + 0,3 + 0,5 = 1,8`, tốn 155.
- Hệ số áp cho mọi viên của loạt, giống Tăng sát thương cũ.
- Khiên không có trong Gunny. Người dùng chưa đưa Khiên vào phạm vi, nên giữ nguyên ở phím 2 và ghi vào câu hỏi.

| Tổ hợp ví dụ | Thể lực | Tối đa trúng thẳng |
| --- | ---: | ---: |
| +50% | 85 | 330 |
| +30% + +50% | 155 | 396 |
| +1 + +50% | 195 | 594 |
| +1 × x3 + +30% | 290 | vượt ngân sách |

**Câu hỏi cần chốt.**
1. Đạo cụ % có dùng cùng Nộ không? Gunny chưa rõ (CXM). Đề xuất **cho dùng**, cộng vào cùng hệ số: `1 + %đạo_cụ`, rồi nhân Pow.
2. Giữ Khiên, bỏ Khiên hay chuyển Khiên thành đạo cụ? Đề xuất giữ trong lúc làm SD-12, rồi quyết sau khi chơi thử.
3. Phím: đề xuất +30% là 1, +50% là 8, hoặc gộp vào hàng đạo cụ 3–9. Cần chạy `ui-flow` trước khi chọn bố cục.

**Nghiệm thu.** Hai món % cộng hệ số đúng, hoàn thể lực khi bỏ chọn. Ma trận kết hợp ghi trong luật. HUD hiện hệ số tổng. Smoke test bấm được cả hai món.

---

## GM-4 · Cách tích Nộ theo Gunny (thay G5)

**Đã xong 2026-12-03.** `SHOT_RAGE = 10` cộng khi nhả (sau khi tiêu Nộ đã bật), bỏ lượt +20 từ GM-1, hết giờ và mất lượt vì Băng +0, phòng tập không có Nộ. Nộ và x3 loại trừ theo cả hai thứ tự. `match_rules_items.gd` đo: trượt liên tục đầy ở phát thứ 10 của mình, đổi phát trúng thẳng đầy trong 2 phát. HUD chỉ đổi chữ hướng dẫn và tooltip nút Nộ. [Luật hiện hành](../rules/health-and-skills.md#nộ)

**Hiện tại.** Chỉ cộng khi mất HP do đối thủ: 4 HP ra 1 điểm, tối đa 100. Khoảng 2 phát trúng thẳng là đầy. Không có Nộ khi bắn hay khi bỏ lượt.

**Gunny.** Cộng Nộ khi bị trúng, +10 mỗi phát bắn, +20 khi bỏ lượt bằng phím P ([S4], DDTank PC). Đạo cụ Kích nộ cộng 50% Nộ. Pow theo từng vũ khí và tiêu hết thanh. Tỷ lệ Nộ theo sát thương nhận chưa có nguồn.

**Đề xuất.**
- Mỗi lần nhả hợp lệ cộng **+10** cho người bắn, kể cả khi trượt. Phát có bật Nộ thì tiêu hết thanh trước rồi mới cộng 10.
- Bỏ lượt chủ động cộng **+20**. Hết giờ và bị Băng bỏ lượt không được cộng.
- Nộ do bị trúng: **giữ 4 HP ra 1 điểm** (GM-4.1). Giả định mỗi vòng nhận trung bình khoảng 75 HP, người chơi tích khoảng 19 + 10 = 29 Nộ mỗi vòng, nên có Pow sau khoảng 3,5 vòng. Tỷ lệ 8 HP cần khoảng 5 vòng, chậm hơn bản hiện tại.
- Giữ loại trừ Nộ với x3 (Gunny: 3 tia vô hiệu khi dùng cùng Tất Sát).

**Câu hỏi cần chốt.**
1. Tỷ lệ HP ra Nộ: giữ 4, đổi 8, hay đo bằng mô phỏng số vòng tới Pow? Đề xuất mô phỏng với mục tiêu Pow sau 3–4 vòng.
2. ~~Kích nộ làm đạo cụ hỗ trợ trong GM-8 hay ngay tại GM-4?~~ Đã làm trong GM-8d (2026-12-16).

**Nghiệm thu.** Bắn trượt +10, bỏ lượt +20, hết giờ +0. Bị trúng cộng theo tỷ lệ đã chốt, trần 100. Kiểm thử đếm số vòng tới khi đầy Nộ ở cả ca trúng và trượt.

---

## GM-5 · Băng theo Gunny (thay Q3/G4 phần phá băng)

**Đã xong 2026-12-03.** Thân trong vùng nổ của đạn sát thương (`_falloff > 0`) là tan băng, kể cả 0 HP sau làm tròn hoặc sau Khiên. Bỏ miễn Băng (`FREEZE_IMMUNE_TURNS = 0`) vì Băng còn 1 lần mỗi trận. GM-8c (2026-12-16) giữ 0 cả khi mang nhiều ô Băng, như DDTank41. Lượt bị bỏ vẫn chặn cả đi lẫn bắn và cộng Delay theo GM-1. Chỉ lượt của người bị băng mới trừ Băng (GM-5.3). HUD không đổi. [Luật hiện hành](../rules/health-and-skills.md#đạo-cụ)

**Hiện tại.** Bỏ 2 lượt. Chỉ vỡ khi mất ít nhất 1 HP sau làm tròn. Sau khi tan được miễn Băng 2 lượt. Mỗi trận dùng 1 lần, giá 150.

**Gunny.** "Không thể tấn công và di chuyển trong 2 lượt. Nếu mục tiêu bị bắn trúng, hiệu quả của đạn băng sẽ bị mất" ([S12], [S14], chính thức). Không có nguồn về miễn Băng. Tương tác với Khiên chưa rõ.

**Đề xuất.**
- Vỡ khi **bị trúng**: thân nằm trong vùng nổ của đạn có sát thương (`_falloff > 0`), kể cả khi làm tròn về 0 HP. Tự bắn trúng mình cũng tính, vì Gunny nói "bị bắn trúng".
- Bỏ miễn Băng, hoặc chỉ miễn đúng 1 lượt ngắm kế tiếp. Có Delay theo GM-1 rồi thì không thể khóa đối thủ liên tục, vì Băng giá 150 cộng nhiều Delay.
- Delay của lượt bị bỏ theo GM-1.

**Rủi ro trong 1v1** ([review P4](../design/gameplay-review-1v1.md)). Băng trúng rồi đối thủ chỉ cần bắn trúng là phá băng, nên người bắn mất lợi thế. Với Delay, người dùng Băng tự trả bằng thêm lượt cho đối thủ. Phải đo xem Băng còn đáng giá không.

**Câu hỏi cần chốt.**
1. Bỏ hẳn miễn Băng hay giữ 1 lượt? Đề xuất giữ 1 lượt cho tới khi có Delay.
2. Vụ nổ gây 0 HP do làm tròn có phá băng không? Đề xuất **có**, theo đúng nghĩa "bị trúng".

**Nghiệm thu.** Bị trúng thì tan dù mất 0 HP. Lượt bị bỏ chặn cả đi lẫn bắn. Miễn Băng đúng số lượt đã chốt. Ca Băng + Khiên trong SD-08 được kiểm lại.

---

## GM-6 · HP theo nhân vật (thay Q1 cho chế độ Chỉ số thật)

**Chuyển sang SD-13 (2026-12-03).** Người dùng muốn HP theo cấp nhân vật tới cấp 50, kèm kinh nghiệm. Phân tích, bảng HP đề xuất và câu hỏi nằm ở [SD-13](sd-13-level-and-hp.md). `floor(Thủ / 10)` và phòng Công bằng 1.000 HP giữ như dưới đây.

**Hiện tại.** `MAX_HP = 1000` cho cả hai ghế. Phòng thủ chỉ giảm sát thương nhận.

**Gunny.** HP gốc theo cấp, cộng HP từ trang bị và từ Phòng thủ, mỗi 7 hoặc 10 Phòng thủ ra 1 HP ([S4], [S7], CXM). Thang HP hàng nghìn (Tu luyện cấp 55 cộng 1095 máu). Chưa có số HP điển hình trong 1v1.

**Đề xuất.**
- `max_hp[2]` theo ghế: `1000 + floor(Thủ / 10) + HP_trang_bị`. Phòng **Công bằng** (F3) luôn 1000 cho cả hai.
- HUD hiện số tuyệt đối và %. Giới hạn 30 lượt so phần trăm HP như SD-08 đã ghi.
- Nộ do bị trúng tính theo HP thực mất, không theo phần trăm.
- Lựu Đạn (275 Thủ) được thêm 27 HP, còn ở +12 (429 Thủ) được thêm 42 HP. Phòng thủ vừa giảm sát thương vừa cộng HP. Mức cộng nhỏ nên chấp nhận được.

**Câu hỏi cần chốt.**
1. Hệ số Thủ ra HP: 1/10 hay 1/7? Đề xuất 1/10 để HP ít phình.
2. Có thêm HP theo cấp nhân vật không? Hiện chưa có cấp nhân vật. Đề xuất để sau khi có tiến trình SD-11.
3. Nón và áo có thêm dòng HP không? Đề xuất để sau khi chốt cân bằng vũ khí.

**Nghiệm thu.** Hai ghế có HP khác nhau trong Chỉ số thật, cùng 1000 trong Công bằng. HUD, kết quả hết lượt và phòng tập đọc `max_hp`. Kiểm thử số phát hạ gục vẫn trong khoảng 4–6 (G12).

---

## GM-7 · Di chuyển tốn thể lực

**Đã xong 2026-12-03.** Bỏ quãng 180 riêng. `MOVE_STAMINA_PER_UNIT = 1`, thể lực đi tách khỏi Delay qua `item_spent()`. Chưa leo dốc, chưa rơi vực (chờ SD-09). HUD theo phương án A kèm báo khi mất món (duyệt qua `ui-flow`): khung đi ghi "Đi còn N", dòng phản hồi báo "Hết thể lực cho …", tooltip ô mờ ghi thiếu bao nhiêu thể lực. [Luật hiện hành](../rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định)

**Hiện tại.** 180 đơn vị quãng đường riêng mỗi lượt, 60 đơn vị/giây, không tốn thể lực. Không leo lên mặt cao hơn, không rơi khỏi sân.

**Gunny.** Đi bộ trừ thanh thể lực, nên đi xa thì còn ít thể lực cho đạo cụ. Nhân vật leo được dốc nhỏ và có thể rơi xuống hố hoặc khỏi bản đồ. Đi bộ có cộng Delay không thì các nguồn mâu thuẫn ([S2], [S5]).

**Đề xuất.**
- Bỏ `movement_left` riêng. Mỗi đơn vị đi trừ `m` thể lực từ cùng ngân sách. Đề xuất **m = 1**: không dùng đồ thì đi được 240 đơn vị (nhiều hơn 180 hiện tại). Mua +1 (110) thì còn 130 đơn vị.
- Phần thể lực dùng để đi **không** cộng Delay ở bản đầu. Chỉ đạo cụ và kỹ năng cộng Delay, giống G3. Thử thêm phương án có cộng Delay sau.
- Chọn đạo cụ sau khi đã đi: chỉ chọn được khi còn đủ thể lực. Bỏ chọn đạo cụ thì hoàn thể lực, nhưng quãng đã đi không hoàn.
- Leo dốc tối đa 6 px và rơi vực theo [SD-09](sd-08-gunny-core-systems.md#5-sd-09--địa-hình-bị-phá). Trước khi có SD-09, giữ cách chặn vách hiện tại.

**Câu hỏi cần chốt.**
1. Hệ số `m`: 1 hay 1,5 (160 đơn vị khi không dùng đồ)? Đề xuất 1 rồi đo.
2. Thể lực dùng để đi có cộng Delay không? Đề xuất không, ở bản đầu.

**Nghiệm thu.** Đi trừ thể lực đúng hệ số, hết thể lực thì dừng. HUD thể lực giảm khi đi và báo đạo cụ nào không còn đủ thể lực. Phòng tập vẫn khóa đi.

---

## GM-8 · Danh mục đạo cụ theo Gunny

**Hiện tại.** Năm món: +1, +2, x3, Băng, Bay. Băng và Bay mỗi trận 1 lần. Chưa có đạo cụ hỗ trợ.

**Gunny.** Có hai loại đạo cụ ([SD-07 tham chiếu](sd-07-items.md#tham-chiếu)). Đạo cụ chiến đấu luôn có trên thanh và trả bằng thể lực. Đạo cụ hỗ trợ chọn trước trận, tối đa 2–3 món, dùng xong là mất. Các món đã gặp trong nguồn: Đổi gió (50 thể lực, [S12]), Kích nộ (+50% Nộ), các món % sát thương (GM-3). Danh sách đầy đủ cần đọc lại trang đạo cụ VNG và Mobi ([S12], [S14]).

**Kết quả GM-8a (2026-12-03).** Nguồn: **[O1]** [Gunny PC · Giới thiệu đạo cụ](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/dao-cu-99.html) và **[O2]** [Gunny Mobi · Đạo cụ](https://gunnymobi.vn/bai-viet/huong-dan/dao-cu.html) (VNG, chính thức). **[B]** [Baidu Baike DDTank](https://baike.baidu.com/en/item/DDtank/3467170) (DDTank gốc, cộng đồng). Số thể lực của món chiến đấu chỉ có ở [B].

| Món | Loại | Thể lực | Hiệu ứng | Nguồn |
| --- | --- | ---: | --- | --- |
| +1 | Chiến đấu | 110 | Thêm 1 phát, −10% sát thương | O1, B |
| +2 | Chiến đấu | 110 | Thêm 2 phát, −40%. Mobi cho dùng cùng 3 tia và +50% | O1, O2, B |
| 3 tia | Chiến đấu | 110 | −50% mỗi tia. Vô hiệu khi dùng cùng Tất sát | O1, B |
| +10/20/30/40/50% | Chiến đấu | 50/55/70/80/85 | Tăng sát thương. Không nguồn nào nói về cộng dồn | O1, B |
| Hồi máu | Hỗ trợ | 150 | +500 HP | O1, O2 |
| Ẩn thân | Hỗ trợ | 50 | Ẩn 3 lượt | O1, O2 |
| Đổi gió | Hỗ trợ | 50 | **Đảo** hướng và sức gió, không lấy gió mới | O1, B |
| Đạn băng | Hỗ trợ | 150 | Không bắn, không đi 2 lượt. Bị trúng thì tan | O1, O2, B |
| Chuyển đến (Bay) | Hỗ trợ | 150 | Tới điểm rơi, không bị giới hạn góc | O1, O2, B |
| Dẫn đường | Hỗ trợ | 120 | Đạn tự tìm địch, −50% sát thương | O1, O2 |
| Kích nộ | Hỗ trợ | 120 | +50 Nộ trên thanh 100 | O1, O2, B |

Hồi máu nhóm và Ẩn nhóm chỉ dùng trong đánh đội. Đạo cụ hỗ trợ phải mua trước trận và mất khi dùng: PC mang tối đa 3 món, Mobi 2 món và có thể nhặt thêm từ rương trong trận. Nộ: mỗi phát +10, bỏ lượt +20, bị trúng cũng tăng nhưng không rõ bao nhiêu [B]. Bản tổng hợp cộng đồng năm 2014 ghi giới hạn số lần và hồi chiêu khác (CXM), không dùng.

**Hệ quả cho các task.**
- GM-2 và GM-4 khớp nguồn: +1, +2, 3 tia đều 110. Nộ +10 mỗi phát và +20 khi bỏ lượt.
- GM-3: Gunny có năm mức %. Bản đầu dùng +30% (70) và +50% (85) như đã chốt. Việc cộng dồn vẫn CXM nên giữ quyết định GM-3.1.
- GM-5: Băng và Bay bị giới hạn theo số món mang vào trận, không dùng được mỗi lượt. GM-8c cho mang nhiều ô Băng nhưng vẫn không có miễn Băng, như DDTank41 (chốt 2026-12-16).
- GM-8b: Đổi gió **đảo dấu** gió hiện tại (`wind = −wind`) và tốn 50 thể lực. Phòng tập vẫn giữ nút lấy gió mới riêng.
- GM-8c: khung hỗ trợ cho mang tối đa **3 món** (theo PC). Ứng viên cho 1v1: Băng, Bay, Đổi gió, Kích nộ, Hồi máu, Dẫn đường, Ẩn thân. Ẩn thân cần thêm luật hiển thị.

**Đề xuất chia nhỏ.**

| Bước | Nội dung | Phụ thuộc |
| --- | --- | --- |
| GM-8a | **Xong** — bảng phía trên. | Không |
| GM-8b | **Xong 2026-12-16.** Thêm **Đổi gió** (50 thể lực): đảo dấu gió hiện tại ngay trong pha ngắm. Món ô túi mua ở Phòng (50 vàng) như Băng, Bay, Hạt nhân, dùng icon `art/items/illustrated/wind.png` đã duyệt. Theo DDTank41 `7fcb552` `Game.Logic/Spells/NormalSpell/VaneSpell.cs` (`game.UpdateWind(0f - game.Wind)`). `MatchRules.Item.WIND`, `_flip_wind()` đảo cả `_wind_target`, không rút số ngẫu nhiên; mỗi lượt 1 lần (`wind_flipped`); chặn khi lặng gió (`Block.CALM`); không xung đột với món nào. Test `_check_wind_flip`. | GM-2 |
| GM-8c | **Xong 2026-12-16.** Khung đạo cụ hỗ trợ là **túi 3 ô** ở Phòng chờ (SD-11, SD-15, SD-02 4.3): mỗi ghế chọn tối đa 3 ô Băng, Bay, Hạt nhân hoặc Đổi gió, được trùng, 50 vàng mỗi ô trừ ví P1 khi vào trận. Túi khóa khi vào trận; HUD tách ba ô túi cạnh thanh máu khỏi cột đạo cụ chiến đấu. Mỗi ô dùng một lần, trừ ngay lúc bấm (SD-07 dùng là chốt); thiếu thể lực, sai pha, hết ô thì từ chối mà không mất ô hay thể lực; chơi lại, thoát, đầu hàng không hoàn và không cấp lại. Bay mua là ô riêng, tách Bay nội tại. Không có miễn Băng khi mang nhiều Băng (GM-5.1, như DDTank41). Test `room_bag`, `room_purchases`, `room_wallet`, `hud_item_bag` (thêm chơi lại), `match_rules_items` (`_check_bag_rejects`). Hồi máu, Dẫn đường, Ẩn thân là task riêng (SD-07 D3, D5). | GM-2, kho đồ SD-11 |
| GM-8d | **Xong 2026-12-16.** Thêm **Kích nộ** (120 thể lực): +50 Nộ ngay, tối đa 100. Ô túi mua ở Phòng (50 vàng), icon `art/items/illustrated/rage.png` đã có từ `79a3c2e`. Theo DDTank41 `7fcb552` `Game.Logic/Spells/FightingSpell/AttackUpSpell.cs` (`player.AddDander(item.Property2)`), mẫu 10018 `Property2=100` trên thanh 200 (`TurnedLiving.SetDander` trần 200), `Property4=120` thể lực. `MatchRules.Item.RAGE_UP`, `RAGE_UP_POINTS = 50`, `_boost_rage()` phát sự kiện `rage_boost`; chặn khi đầy (`Block.FULL`); không giới hạn số lần mỗi lượt ngoài thể lực và số ô; không xung đột với món nào, dùng sau khi bật Nộ thì nạp lại thanh. Delay theo thể lực đã tiêu như mọi món (DDTank41 cộng `Property5=450`). Test `_check_rage_up`, ảnh `tools/captures/sd12_kich_no.gd`. | GM-4, GM-8c |

**Câu hỏi cần chốt.**
1. ~~Băng và Bay là đạo cụ chiến đấu hay giới hạn số lần?~~ Đã chốt: Băng là ô túi mua; Bay có bản nội tại hồi 2 lượt và ô túi mua riêng (GM-8c, GM-15).
2. ~~Kích nộ: cộng thẳng 50 Nộ hay nhân 1,5?~~ Đã chốt: cộng thẳng 50 trên thanh 100 như DDTank41 (GM-8d).
3. ~~Lấy từ kho hay cấp miễn phí?~~ Đã chốt: mua bằng vàng ở Phòng chờ, 50 vàng mỗi ô (giá thử), chưa nối kho online (GM-8c).

**Nghiệm thu.** Bảng GM-8a có nguồn cho từng món. Đổi gió đổi gió ngay và vẫn giữ tính tái hiện theo seed. Màn chọn đạo cụ hỗ trợ không vượt giới hạn. HUD tách hai nhóm đạo cụ.

---

## GM-9 · Chí mạng theo May mắn kiểu Gunny

**Đã xong 2026-12-03.** Thay hệ số ×1,4 cố định bằng hệ số theo May mắn, giữ cách rút ngẫu nhiên thuần của Gunny. Thay phần "Cách rút" (PRD) và "Trần hệ số ×2,0" của [Lớp 1 SD-11](sd-11-equipment.md#lớp-1-bạo-kích-theo-may-mắn).

**Trước GM-9 (đã thay).** Tỷ lệ `0,75 × May / (800 + May)`, nhân ×1,4, một luồng RNG riêng với gió. Sự kiện `blast` có một cờ `critical` cho cả vụ nổ. Phòng tập vẫn rút chí mạng.

**Gunny (mã máy chủ DDTank 4.1, [C12](sd-11-equipment.md#tham-khảo-gunny-ddtank-và-các-game-khác)).** `SimpleBomb.MakeCriticalDamage` rút `Random.Next(100)` cho từng mục tiêu ở từng viên, tỷ lệ `45 × May / (800 + May)` cộng tỷ lệ của pet. Phần chí mạng cộng thêm vào sát thương đã qua Công, Hộ giáp, Thủ và hệ số đạo cụ, rồi gửi tổng cùng cờ chí mạng cho client. Không có trần May mắn, không chặn chuỗi.

**Đã chốt.**

| Mã | Quyết định |
| --- | --- |
| GM-9.1 | Rút **ngẫu nhiên thuần** như Gunny, mỗi viên trúng đối thủ rút một lần. Không dùng PRD. |
| GM-9.2 | **Sửa 2026-12-16: bỏ trần.** Tích `damage_multiplier × hệ số chí mạng` không bị kẹp, như DDTank41 `7fcb552` `Game.Logic/Living.cs` `MakeDamage` (nhân thẳng `CurrentDamagePlus × CurrentShootMinus`, không trần) và `MakeCriticalDamage`. Lý do: từ khi Pow nhân với `1 + Σ%` (GM-3), +30%, +50% và Pow 1,5 đã ra 2,7, nên trần ×2,5 cũ nuốt hết chí mạng và một phần món %. Đòn đầy (+30%, +50%, Pow 1,5, chí mạng 1,53) trúng thẳng 220 → khoảng 909 HP thay vì 550. Cân bằng sau chơi thử bằng sát thương gốc hoặc HP, không dùng trần. Trước đó trần ×2,5 (thay ×2,0 của SD-11). |
| GM-9.3 | Bên bị trúng nhận Nộ theo **toàn bộ** HP mất, gồm cả phần chí mạng (SD-11). Gunny chỉ tính phần thường. |
| GM-9.4 | **Sửa 2026-12-04 (mô hình tỉ lệ có sàn).** Tỷ lệ `0,08 + 0,22 × May / (May + max(Công, 100))`: mọi vũ khí chí mạng ít nhất 8%, May mắn tính so với Công của chính người bắn đẩy dần lên tối đa 30%. Công cao cần May cao hơn cho cùng tỷ lệ, Công dưới 100 tính là 100. Hệ số `1,5 + 0,3 × May / (800 + May)`. **Không còn trần May mắn 800**, cả hai đường cong tự bão hòa (tỷ lệ dưới 30%, hệ số dưới ×1,8). Chín vũ khí chuẩn nằm trong 10,4%–24,1% (Pháo thấp nhất, Sấm Sét cao nhất). Gunny 4.1 chỉ dùng May: `45 × May / (800 + May)`; đây là lệch có chủ ý, xem [điểm lệch còn lại](../design/gunny-reference-sources.md#lệch-số-liệu-còn-lại-so-với-ddtank-41). Bản đầu GM-9 dùng `0,75 × May / (800 + May)` với May cắt ở 800. |
| GM-9.5 | Người dùng chốt cùng ngày: giữ may mắn là một yếu tố của mọi trận. **Tự trúng, phòng tập và phòng Công bằng đều có thể chí mạng.** Tự trúng dùng May mắn và Công của người bắn. Cấu hình ghế không có `crit` (phòng Công bằng, cấu hình trống) dùng May và Công chuẩn `FAIR_LUCK = FAIR_ATTACK = 100`: 19%, ×1,53. Băng không gây sát thương nên không chí mạng. Thay mục "Phòng tập không bạo kích" và "Công bằng: không bao giờ bạo kích" của Lớp 1 SD-11. |

**Triển khai.**
- `Economy.weapon_combat()` ghi `luck`, `crit` (theo May và Công) và `crit_mult`, không cắt May mắn.
- `MatchRules._apply_blast()` rút cho mỗi viên làm mất HP, kể cả tự trúng và phòng tập (GM-9.5). Nhân hệ số sau Tăng sát thương và Pow, trước Khiên, không có trần (GM-9.2).
- Sự kiện `blast` mang `crit` theo ghế (`[bool, bool]`) thay cho `critical`.
- Phòng Công bằng: cấu hình không có `crit` được gán May mắn và Công chuẩn `FAIR_LUCK`, `FAIR_ATTACK` khi tạo trận.

**Nghiệm thu.**
- Cùng seed và chuỗi lệnh cho cùng các viên chí mạng. Bật hay tắt chí mạng không đổi chuỗi gió và ghế mở trận.
- May mắn 400 trúng thẳng mục tiêu không Thủ: 220 × 1,60 = 352 HP. Có thêm +30% và Pow 1,64 thì tích 3,41 vượt mức trần cũ ×2,5 và vẫn tính đủ.
- May mắn trên 800 cho đúng tỷ lệ và hệ số của 800.
- Tự trúng (theo May mắn người bắn) và phòng tập có thể chí mạng. Cấu hình không có `crit` dùng `FAIR_LUCK`. Băng và ghế có tỷ lệ 0 không chí mạng.
- Khiên giảm cả phần chí mạng. Nộ của bên bị trúng tính theo HP thực mất.

---

## GM-10 · Số sát thương bay và hiệu ứng chí mạng

**Đã xong 2026-12-03** qua `ui-flow`. Làm sau GM-9 vì HUD đọc cờ `crit` theo ghế. Số vẽ trong `battle/arena.gd` (`damage_popups`): thường 0,9 giây bay lên 34 px, chí mạng 1,15 giây phóng từ 0,5 lên 1,25 rồi về 1,0 trong 0,24 giây. Số cùng ghế xếp chồng theo chiều cao (22 px thường, 48 px chí mạng) và lệch ±24 px. Bật Giảm chuyển động thì chỉ mờ dần.

**Hiện tại.** Chỉ dòng phản hồi ghi "P2 mất N HP" và nối "Chí mạng". Vụ nổ cùng một màu cho mọi viên.

**Gunny (client `ShootPercentView.as`).** Trúng thường hiện số bitmap trên đầu, lệch ngẫu nhiên, cỡ 0,8–1,2, bay lên rồi mờ. Chí mạng hiện số đỏ trên nền đỏ, phóng to tại chỗ rồi mờ. Hồi máu hiện số xanh. Số là tổng phần thường và phần chí mạng.

**Đã chốt.**

| Mã | Quyết định |
| --- | --- |
| GM-10.1 | Tách số theo từng viên như Gunny, lệch nhẹ để ba tia không đè nhau. Dòng phản hồi vẫn ghi tổng cả loạt. |
| GM-10.2 | Trúng thường: số sáng có viền tối, bay lên rồi mờ. Chí mạng: số đỏ tươi to hơn, viền đậm, đặt trên khung nổ hình sao vàng như khung nền `redNumberBackgoundAsset` của Gunny, phóng to tại chỗ. **Không có chữ "BẠO KÍCH"** (người dùng chốt khi review 2026-12-03). Hình khung nổ phân biệt chí mạng nên không chỉ dựa vào màu. Tự trúng dùng màu riêng. |
| GM-10.3 | Dòng phản hồi ghi "Bạo kích" khi loạt có viên chí mạng. |

**Nghiệm thu.** Số hiện đúng ghế và đúng HP mất của từng viên, không tràn khỏi khung ở 960×540 và 640×360. Ba tia cùng chí mạng vẫn đọc được. `ui_smoke.gd --fixed-fps 60` đạt. Render hai kích thước đã xem.

**Review ảnh ngày 2026-12-03** ([ảnh](../../screenshots/sd-12/chi-mang-so-bay/), chụp từ phát bắn thật). Trúng thường, chí mạng và tự trúng chí mạng đạt. Ba lỗi dưới đây đã sửa cùng ngày sau khi người dùng duyệt, có kiểm thử trong `ui_smoke.gd` và ảnh chụp lại:

| # | Lỗi | Ảnh | Đề xuất |
| --- | --- | --- | --- |
| R1 · đã sửa | Ba tia rơi lệch nhau khoảng 0,15 giây. Số thứ ba trùng đúng chỗ số thứ hai, vì xếp chồng chỉ đếm số còn dưới 0,3 giây tuổi. Nghiệm thu "ba tia cùng chí mạng vẫn đọc được" chưa đạt. | `04-ba-tia-chi-mang-*` | Đếm mọi số còn hiện của cùng ghế khi xếp chồng, hoặc gộp các viên của cùng loạt vào một số tổng như Gunny hiện tổng mỗi lần trúng. Thêm test sinh số lệch thời gian. **Đã làm:** xếp chồng trên mọi số còn hiện của cùng ghế. |
| R2 · đã sửa | Phòng tập: thẻ thông tin "Bia" thuộc lớp HUD nằm đè lên số bay và nhãn "BẠO KÍCH" trên đầu bia. | `06-phong-tap-chi-mang-*` | Đặt số của bia sang trái thẻ, khoảng `thẻ.x − 48`, cao ngang thẻ. **Đã làm:** `thẻ.x − 62`, giữa chiều cao thẻ. |
| R3 · đã sửa | Phòng tập: dòng phản hồi "Phát trước: 45° · 70% · Bia mất 358 HP · Bạo kích" quá 230 px nên bị cắt còn "Bia mất 358 H…". | `06-phong-tap-chi-mang-*` | Phòng tập ghi gọn "Bia mất 358 HP · Bạo kích" khi có chí mạng, góc và lực đã có ở bóng đường bay. Hoặc thêm tooltip ghi đủ. **Đã làm cả hai:** phòng tập ghi gọn khi chí mạng, dòng phản hồi có tooltip ghi đủ khi bị cắt. |

---

## GM-11 · Sân rộng, camera, lực tuyến tính và bản đồ nhỏ 10 ô

**Đã làm 2026-12-03** qua `ui-flow`. Người dùng chọn phương án A (mở rộng sân, giữ cỡ nhân vật), đổi công thức lực và chia bản đồ nhỏ 10 ô. Camera tự động kèm kéo trên bản đồ nhỏ. Bản đồ nhỏ 144 × 81. Luật hiện hành ở [góc, lực và va chạm](../rules/ballistics.md#lực-và-khoảng-cách).

**Đối chiếu Gunny 4.1** (DDTank41 tại `7fcb552`):

| Mốc | Gunny 4.1 | Skyline trước GM-11 | Skyline sau GM-11 |
| --- | --- | --- | --- |
| Sân · khung nhìn | 1021 Cầu Vồng nhỏ 1500 × 825 · 1000 × 600, camera cuộn (`LoadMapsItems.xml`) | 960 × 540 · thấy cả sân | 1440 × 810 · 960 × 540, camera cuộn |
| Hộp người chơi | 30 × 30, `Player.cs` `m_rect = Rectangle(-15, -20, 30, 30)` | 28 × 42, rộng 2,9% sân | 28 × 42, rộng 1,9% sân |
| Vận tốc đầu | `force = vị trí thanh / 498 × 2000` (`EnergyView.as`), dùng thẳng làm vận tốc trong `Living.ShootImp` | `170 + 590 × p` | `1140 × p` |
| Mô phỏng | Euler `dt = 0,04`. Với sân 1021 và đạn 6, g = 700, cản −0,2·v, gia tốc riêng do gió `24 × gió`. Gió PvP thay đổi theo nấc 0,1 về phía mốc có thể vượt qua. [Mã và số đo](../design/gunny-reference-sources.md#góc-thấp-và-góc-cao-ở-gần-và-xa) | `dt = 1/60`, g 560, không cản, gió 7 mức × 15 | Giữ như cũ |
| Bản đồ nhỏ | Cao 96, rộng tối đa 240, khung màn hình kéo được chia 10 ô (`SmallMapView.as`, `DragScreen`) | 128 × 48, vạch 21 px, không có khung | 144 × 81, khung màn hình, vạch 1/10 màn |

**Đã chốt.**

| Mã | Quyết định |
| --- | --- |
| GM-11.1 | Sân và mọi hình học nhân 1,5 (`Maps.ART_SCALE`). Nhân vật, hộp trúng, điểm nòng, bán kính nổ 82 và bước leo 6 px giữ nguyên. Lớp vẽ sân vẽ phần trang trí trong tọa độ cũ dưới phép nhân 1,5. |
| GM-11.2 | `v0 = MAX_SPEED × p`, `MAX_SPEED = 1140`, g 560, không thêm lực cản. 65° ở 90% đi hết sân phẳng. |
| GM-11.3 | Camera dịch chính node trận thay vì dùng `Camera2D`, để không kéo theo canvas khác (như sảnh phía sau một trận thử). HUD nằm trên `CanvasLayer` nên đứng yên. Camera tự động: ngắm thì đưa người đang đi vào khung, đạn bay thì bám viên giữa, nổ xong dừng 0,6 giây. Bấm hoặc kéo bản đồ nhỏ hoặc phím V để xem chỗ khác lúc ngắm. Giảm chuyển động thì camera nhảy thẳng. |
| GM-11.4 | Bản đồ nhỏ tỉ lệ 1/10, 144 × 81, vạch 96 đơn vị tính từ mép trái khung. Cột đạo cụ dời xuống 14 px. |

**Nghiệm thu.**
- Lực 0% không bắn ra vận tốc. Gấp đôi lực thì tầm phẳng gấp bốn. 65° ở 90% đi hết 1.440 đơn vị (`match_rules_items.gd`, `_check_power_formula`). Số này theo thang GM-11 (`1140 × lực`); từ GM-13 lực là `2000 × p` và 65° vượt 1.440 từ khoảng 55%.
- Mọi kiểm thử luật và smoke UI đạt với các phát mẫu đo lại trên sân mới.
- Lúc ngắm, người đang đi luôn nằm trong khung. Lúc bay, đạn nằm trong khung. Sau khi nổ, camera chuyển sang người đi tiếp. HUD đứng yên khi camera cuộn.
- Bản đồ nhỏ hiện khung màn hình đúng vị trí camera và 10 ô trong khung. Bấm hoặc kéo trên bản đồ nhỏ, hoặc bấm V, thì camera tới đúng chỗ. Tích lực thì camera về người đang đi.
- Render 960 × 540 và 640 × 360 trên Cầu Vồng, Bến Mây và Mái nhà đã xem.

**Còn mở.** Chưa chơi thử để cân lại gió (nhận định "gấp đôi" lúc viết là trước GM-12 và GM-13; độ lệch gió nay theo hệ số 24 và lực cản 0,2 của Gunny 4.1, cần đo lại), bán kính nổ 82 so với 55–65 của Gunny (con số này chưa kiểm lại với mã nguồn), và nền Bến Mây đang phóng to từ ảnh 960 × 540. Smoke test đã bấm trên bản đồ nhỏ và bấm V, nhưng chưa thử kéo liên tục bằng chuột.

---

## Mở rộng gameplay sau SD-12

Đào hố và xử thua khi rơi, đạo cụ hỗ trợ ngoài GM-8b–d (Hồi máu, Dẫn đường, Ẩn thân), rương trong trận, vũ khí phụ và pet thuộc [kế hoạch mở rộng sau mốc 1v1](sd-12-post-duel-expansion.md). Chưa triển khai các hạng mục mở rộng.

Các hướng dưới đây mới là ghi chú, chưa thành task. Mỗi hướng cần ít nhất GM-1 và GM-2 làm trước.

- **Vũ khí khác nhau về Delay:** vũ khí nặng cộng thêm Delay cố định, đổi lại sát thương hoặc hố nổ lớn hơn.
- **Đạo cụ theo bản đồ:** sân nhiều vật chắn thì Bay và hố nổ có giá trị cao hơn. Đo tần suất chọn món theo từng sân.
- **Chế độ 2v2:** Băng "trúng là vỡ" hợp với đánh đội hơn ([review P4](../design/gameplay-review-1v1.md)). Khi có 2v2 thì thử lại luật Băng nguyên bản.
- **Pow theo vũ khí:** sau khi GM-4 làm Nộ dày hơn, cân lại hệ số Pow của chín món.

## GM-12 · Lực gió theo Gunny 4.1

Tiêu chí nghiệm thu: chuỗi gió 1v1 có bước tối đa 1,0 theo nấc 0,1, tái hiện theo seed và bám mốc nội bộ như DDTank41. Trận có ghế cấp 1–9 lặng gió. HUD đọc đúng gió lẻ và giữ mốc của cùng ghế. Áp hệ số gió 24 và lực cản 0,2 của mẫu Gunny 4.1 lên phần vận tốc sinh bởi gió. Bảng lực khi gió lặng của GM-11 được giữ để người chơi tiếp tục dùng các mốc ngắm đã học. Phòng tập giữ gió qua các phát và có thể lấy mẫu mới để luyện. [Nguồn và số đo trước khi triển khai](../design/gunny-reference-sources.md#góc-thấp-và-góc-cao-ở-gần-và-xa)

Đã tích hợp và kiểm thử trên Godot 4.7.2. Đã xem gió lẻ và **Hiệp trước** trong bản render 960×540 và 640×360 ở Cầu Vồng và Bến Mây. [Luật hiện hành](../rules/ballistics.md)

## GM-13 · Quỹ đạo và thang lực viên thường

Tiêu chí nghiệm thu: với mẫu sân 1021 và đạn 6 của DDTank41, lực 0–100% quy đổi thành 0–2000, thành phần vận tốc đầu cắt về số nguyên, mô phỏng Euler 0,04 giây với trọng lực 700 và lực cản 0,2 trên cả hai trục. Các ca góc thấp, trung và cao, gió lặng, thuận và ngược phải khớp khoảng bay ngang cao độ nòng trong 1 px khi bỏ va chạm. Kiểm thử lại phát trúng, phát chắn ở Bến Mây, phòng tập, Bay, Băng và loạt nhiều viên. Giữ nhịp điều khiển 60 Hz, bố cục sân và quy tắc phóng ba tia của Skyline.

Đã tích hợp. Sáu ca 25°, 45°, 65° và 75° với gió từ −3,2 đến +1,0 đạt sai số dưới 1 px ở cả hai hướng. Phát 45°/50% đi 1087,86 đơn vị khi lặng gió và 1125,16 khi gió thuận +1. Bến Mây trúng thẳng từ hai ghế ở 45°/45% khi lặng gió. Kiểm thử luật và UI smoke đạt. Đã xem render đạn bay và điểm nổ. [Luật và bảng lực](../rules/ballistics.md#lực-và-khoảng-cách) · [Gunny · Phóng đạn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Living.cs#L1761-L1805) · [Gunny · Bước Euler](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Maths/EulerVector.cs#L31-L36)

## GM-14 · Chỉnh góc giữa các viên của +1 và +2

**Đã làm 2026-12-08.** Người dùng chốt GM-14.1 = A, GM-14.2 và GM-14.3 theo đề xuất cùng ngày. HUD chọn phương án A của `ui-flow` (tối thiểu): ↑/↓ và mặt số góc chạy khi còn viên chờ, dòng phản hồi ghi `Viên 2/3 · ↑/↓ chỉnh góc · 55°`. Arena bỏ khoảng dừng 0,2 giây giữa các viên và tách vệt đạn theo từng viên. Luật: `ROUND_INTERVAL_STEPS`, `aim_next_round()` trong `battle/match_rules.gd`. Kiểm thử `_check_round_aim` trong `match_rules_items.gd` và `ui_smoke.gd` đạt. Đã xem render 960×540 và 640×360 (`tools/captures/sd12_gm14_round_aim.gd`). [Luật hiện hành](../rules/health-and-skills.md#đạo-cụ)

**Hiện tại.** `MatchRules.fire()` lưu một góc và một lực vào `_volley_angle` và `_volley_power`. `_launch_round()` phóng mọi viên của +1/+2 bằng đúng hai giá trị đó, và pha `FLIGHT` từ chối mọi lệnh. Ví dụ +2 ở góc 30, lực 50: cả ba viên đều ra 30/50.

**Gunny 4.1** (DDTank41 tại `7fcb552`, mới đọc mã, chưa chạy client hay server):

| Bước | Hành vi | Nguồn |
| --- | --- | --- |
| Nhả lực | Client lưu `force` một lần, gửi viên 1 ngay và bật `_shootTimer` | [`GameLocalPlayer.__sendShoot`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLocalPlayer.as#L371-L391) |
| Mỗi viên | Mỗi nhịp gọi lại `calcBombAngle()` để **đọc góc nòng hiện tại**. Lực vẫn là `force` đã lưu. Mỗi viên là một gói bắn riêng | [`GameLocalPlayer.__shootTimer`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLocalPlayer.as#L393-L404) |
| Nhịp | 1.000 ms kể từ lần gửi trước, không chờ viên trước nổ, nên các viên có thể bay cùng lúc | [`Player.SHOOT_TIMER`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/model/Player.as#L52) |
| Phím góc | W/S/↑/↓ không bị khóa khi đang bắn, chỉ bị khóa khi có `isLockAngle`. Mỗi lần nhấn đổi 1°, giữ phím thì lặp mỗi 100 ms | [`ArrowView.__enterFrame`, `__inputKeyDown`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/arrow/ArrowView.as#L374-L435) |
| Hướng | `_isShooting` chặn quay trái/phải | [`GameLocalPlayer.__turnLeft`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLocalPlayer.as#L200-L227) |
| Server | Đọc `force` và `angle` từ từng gói, không so với viên trước. `m_shootCount--`, về 0 mới kết thúc lượt | [`FireCommand`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Cmd/FireCommand.cs#L19-L79) · [`Player.Shoot`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2414-L2492) |

Như vậy trong Gunny, **lực và hướng bị khóa, còn góc thì từng viên đọc lại**. Vì nhịp là 1 giây và đạn thường bay lâu hơn, người chơi thường chỉnh viên 2 trước khi thấy viên 1 rơi. Đây là chỉnh "mù" theo cảm giác, không phải sửa theo kết quả.

**Đề xuất.**

- Khóa lực, hướng, gió của loạt, loại đạn, hệ số sát thương và thể lực đã tiêu từ lúc nhả, như hiện tại.
- Mở góc cho các viên còn chờ: lớp luật nhận lệnh đặt góc viên kế (tên tạm `aim_next_round(angle)`) chỉ khi pha là `FLIGHT`, `rounds_left > 0` và lệnh từ người bắn của loạt. Kẹp trong `min_angle()..max_angle()` của vũ khí. Mỗi viên đọc góc hiện tại lúc rời nòng.
- x3 đi kèm +1/+2: mỗi lượt tỏa ba tia quanh góc của lượt đó, vẫn ±6° và bù vận tốc như [đạn ba tia](../rules/ballistics.md#đạn-ba-tia).
- Pow ba tia không có +1/+2, Băng, Bay và Hạt nhân không đi cùng +1/+2, nên không bị ảnh hưởng.
- Sự kiện `launch` ghi thêm góc thật của lượt, để phát lại và đồng bộ mạng sau này dùng lại được.
- Không chỉnh góc thì mọi viên dùng góc lúc nhả. Vì GM-14.1 = A cho viên sau rời nòng sau đúng 1 giây thay vì chờ viên trước nổ, điểm nổ có thể khác bản trước GM-14 khi viên trước còn bay hoặc vừa khoét hố trên đường bay.

**Câu hỏi cần chốt.**

| Mã | Câu hỏi | Đề xuất |
| --- | --- | --- |
| GM-14.1 | Nhịp giữa các viên: **(A)** theo Gunny, viên kế rời nòng 1,0 giây sau lần phóng trước, không chờ nổ và cho phép nhiều viên bay cùng lúc; hay **(B)** giữ luật Skyline, viên kế rời nòng khi viên trước đã giải xong, thêm một khoảng chỉnh ngắn sau vụ nổ? | **Đã chốt A (2026-12-08).** Khớp Gunny và giữ +2 ở mức "chỉnh mù". B cho người chơi thấy viên 1 rơi rồi mới sửa, nên viên 1 thành viên dò và +2 mạnh hơn rõ. A đổi luật [bắn nhiều viên](../rules/health-and-skills.md#đạo-cụ): Delay, Nộ và việc hủy viên còn lại khi có người về 0 HP phải kiểm lại khi nhiều viên cùng bay. |
| GM-14.2 | Có giới hạn số độ chỉnh mỗi viên không? | **Đã chốt: không.** Gunny chỉ giới hạn bằng tốc độ xoay 1° mỗi 100 ms trong khoảng 1 giây, tức khoảng 10°. Nếu chọn B thì cần trần riêng. |
| GM-14.3 | Hệ số sát thương mỗi viên (+1 90%, +2 60%) có đổi không? | **Đã chốt: giữ.** Khớp `CurrentShootMinus` của 4.1 ([`AddAttackSpell`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Spells/FightingSpell/AddAttackSpell.cs#L15-L23)). Xem lại sau chơi thử nếu +2 quá mạnh. |

**Tiêu chí nghiệm thu.**

1. **Lớp luật.** Lệnh đặt góc viên kế chỉ được nhận khi pha là `FLIGHT`, còn viên chờ và đúng người bắn. Lệnh bị từ chối trong pha ngắm, sau viên cuối, khi trận đã kết thúc và với loạt chỉ một viên. Góc được kẹp theo vũ khí.
2. **Khóa phần còn lại.** Lực, hướng, gió, loại đạn, hệ số sát thương, Nộ đã tiêu và Delay của loạt không đổi khi chỉnh góc. Trong lúc chờ viên kế, không đi, quay người, tích lực, chọn đạo cụ hay bỏ lượt được.
3. **Kiểm thử `match_rules_items.gd`.**
   - +2 ở lực 50% với góc 30°, 32° và 34°: vận tốc đầu ba viên bằng `_launch_velocity(30/32/34, launch_speed(0,5))`, sự kiện `launch` ghi đúng ba góc.
   - +1 kèm x3, chỉnh 40° → 45°: lượt hai tỏa ở 39°, 45° và 51°.
   - Không chỉnh: mọi sự kiện `launch` của loạt ghi cùng góc lúc nhả.
   - Viên 1 hạ đối thủ về 0 HP: các viên còn lại bị hủy, lệnh chỉnh sau đó bị từ chối.
   - Góc vượt giới hạn vũ khí (Pháo, Lựu Đạn, Sấm Sét) bị kẹp.
   - Nhịp GM-14.1 (A): viên kế rời nòng đúng 1,0 giây sau lần phóng trước dù viên trước còn bay. Nhiều viên bay cùng lúc vẫn tính nổ, Nộ và Delay đúng, loạt chỉ kết thúc khi mọi viên đã giải xong.
4. **Điều khiển và HUD** (chạy `ui-flow`). Phím góc của người bắn có tác dụng khi còn viên chờ. Mặt số góc và nòng súng cập nhật ngay. HUD báo đang chỉnh viên thứ mấy và còn bao nhiêu viên. Ngoài lúc đó, phím góc trong `FLIGHT` không có tác dụng như hiện tại. `ui_smoke.gd` bấm chỉnh góc giữa loạt +2 và kiểm góc của viên 2. Đã xem render 960×540 và 640×360.
5. **Tài liệu.** Cập nhật dòng +1, +2 và mục "Bắn nhiều viên" trong [luật đạo cụ](../rules/health-and-skills.md#đạo-cụ), [điều khiển](../rules/README.md) nếu có phím mới, và thêm dòng nguồn trong [tra cứu Gunny](../design/gunny-reference-sources.md#ddtank-41-cho-skyline-duel).

## Thanh điều khiển và dải buff

HUD dưới có mặt số góc và Bay, thước lực, HP, Thể lực và Nộ. Cột đạo cụ chiến đấu nằm dưới minimap. Dải buff phản ánh lựa chọn của người đang tới lượt trong lúc ngắm và khi đạn bay. Ba ô mua kèm là túi GM-8c chọn ở Phòng chờ. [Bố cục đã tích hợp và ảnh kiểm](../design/gunny-hud-toolbar-analysis.md#sd-12--hud-bo-cong-đã-tích-hợp)

## Dữ liệu cần đo khi chơi thử

- Số lượt đối thủ đi liền theo từng tổ hợp, và tỷ lệ phát dùng đồ so với phát thường (GM-1, GM-2).
- Tần suất chọn +1 so với +2, và tỷ lệ chọn các món % (GM-2, GM-3).
- Số vòng tới lần Pow đầu tiên và số lần bỏ lượt chủ động (GM-4).
- Tỷ lệ Băng trúng, số lượt trước khi bị phá băng (GM-5).
- Quãng đi trung bình mỗi lượt và lượng thể lực còn lại khi bắn (GM-7).
- Thời lượng trận, tỷ lệ thắng của người mở trận theo sân và ghế.

## GM-15 · Bay nội tại có hồi chiêu

**Đã xong 2026-12-10.** Gunny 4.1 coi Bay là kỹ năng riêng của mọi người chơi, không phải đạo cụ: `Player.UseFlySkill` (`Game.Logic/Phy/Object/Player.cs`), hồi `FLY_CD = 2` lượt (`SqlDataProvider/Data/EquipType.cs`), cần 150 thể lực (`FLY_ENERGY`), và bị khóa cùng lượt với +1, +2, ba tia (`PropUseCommand.cs`). Nguồn: DDTank41 `7fcb552`. Skyline trước đó tắt Bay nội tại ở phòng 1v1 có đạo cụ mua, nên người không mua thì không có Bay. Luật "Bay mua kèm bỏ chờ nhưng đặt lại hồi chiêu" là thiết kế riêng của Skyline, không có ở 4.1.

| Mã | Quyết định (người dùng chốt 2026-12-10) |
| --- | --- |
| GM-15.1 | Mọi ghế có Bay nội tại miễn phí, dùng được ngay lượt đầu (khác 4.1 khởi đầu CD 2). |
| GM-15.2 | Dùng xong chờ 2 lượt trận (cùng bộ đếm `turn`, đúng với 1v1). |
| GM-15.3 | Bay mua kèm bỏ qua thời gian chờ. Bản nội tại sẵn sàng thì dùng bản nội tại, giữ ô mua. Còn chờ thì tiêu một ô mua. Cả hai đặt lại hồi chiêu nội tại về 2 lượt. |
| GM-15.4 | Vẫn 150 thể lực, vẫn loại trừ +1, +2, x3, Nộ. Phòng tập không có Bay. |
| GM-15.5 | ~~Bay đổi chỗ thành công thì lượt chỉ đổi sau khi đáp xong và hoạt ảnh kết thúc (1,18 giây).~~ **Thay 2026-12-16 (phản hồi chơi thử 2026-12-15, người dùng chọn):** như DDTank41 `7fcb552`, máy bay chạm là người bắn đứng ngay ở chỗ mới (`Game.Logic/Phy/Object/SimpleBomb.cs` `BombImp` nhánh `BombType.FLY` → `ActionType.TRANSLATE`; client `Source Flash/src/game/objects/BombAction.as` gọi `Living.transmit`, chỉ đặt lại `pos`) và lượt đổi như mọi phát bắn (`Living.cs` `ShootImp` chờ `LastLifeTimeShoot` chung, không có thời gian riêng cho Bay). Vệt sáng 0,3 giây ở chỗ cũ và chỗ mới, không giữ lượt. Bỏ `settle_hold`, `finish_settle()`, `hold_turn_for_teleport`. Đo trên Đền Gió, 60°, lực 55%, gió 0 (`tools/captures/sd07_toc_do_bay.gd`): điều khiển ghế sau sẵn lúc 5,23 giây → 4,05 giây, phát thường 4,00 giây. |

**Nghiệm thu.** `tests/match_rules_items.gd` → `_check_purchased_teleport`: có Bay ở lượt đầu khi không mua gì; sau khi bắn không dùng lại ngay; ô mua chỉ bị trừ khi còn chờ; bắn bằng ô mua vẫn đặt lại hồi chiêu. Luật: [Bay nội tại và Bay mua kèm](../rules/health-and-skills.md#đạo-cụ). Ảnh HUD chụp qua màn hình ảo bằng `tools/captures/sd02_hud_bag_slots.gd` (Bay nội tại đang hồi cạnh Bay mua). Từ SD-02 4.3 (2026-12-15), Bay mua là ô túi riêng nên ô F chỉ đếm bản nội tại, không còn cộng ô mua.

## GM-16 · Hố nông theo mặt nạ DDTank41

**Chốt 2026-12-14, đã làm: commit `bd6f20f` (nhánh `sd-11/sam-set-v2`), merge vào `dev`.** Hố tròn trước đây sâu bằng bán kính (nửa hình tròn). Mặt nạ hố của DDTank41 (`Fighting.Service/bin/Debug/net48/bomb/<mã đạn>.bomb`, đọc bằng `Tile(string, bool)`, khoét bằng `Map.Dig` trong `SimpleBomb.BombImp`, repo DDTank41 `7fcb552`) đều là bầu dục dẹt: Sấm Sét 141 rộng 103 × cao 85 (0,83), Pow 151 rộng 92 × cao 68 (0,74), Hạt nhân rộng 245 × cao 195 (0,80). Người dùng duyệt bản nháp hố nông 0,8 so với nhân vật ngày 2026-12-14.

| Mã | Quyết định |
| --- | --- |
| GM-16.1 | Mọi hố tròn thành nửa hình bầu dục: rộng giữ `2 × crater`, độ sâu bằng `crater × CRATER_DEPTH_RATIO` (0,8). Áp cho mọi vũ khí, đạo cụ tỏa, Pow và Hạt nhân. |
| GM-16.2 | Hố hình thang của Lu Gạch (`crater_depth`) không đổi. |
| GM-16.3 | `craters` vẫn ghi `Vector4(x, y, bán kính, độ sâu)`. Độ sâu 0 nghĩa là hố bầu dục theo tỉ lệ chung, nên các lớp hình đọc cùng hằng số `MatchRules.CRATER_DEPTH_RATIO`. |
| GM-16.4 | Trúng người vẫn nổ tại điểm chạm thân như DDTank41 (`Living.CollidedByObject` gọi `Bomb()`). Không đổi bán kính hố, nên trúng ngực hoặc đầu (điểm nổ cao hơn chân từ 0,8 × bán kính) không đào xuống đất. |

**Nghiệm thu.** `tests/match_rules_items.gd`: hố Sấm Sét trên sàn Bến Mây rộng 48 px và sâu 19 px (không còn 24), nhân vật đứng giữa hố hạ xuống khoảng 19 px; hố Lu Gạch vẫn sâu 24 px. Ba lớp hình khớp mặt cắt: `skyport_art.gd` (vẽ từ cột va chạm), `image_map_art.gd` (khoét ảnh đất) và `rainbow.gdshader`. Ảnh chụp nháp: `captures/2026-12-14/sam-set-pow-b/ho-nong-08/so-sanh-ho-nong-08.png`. Luật: [kiến trúc luật, Hình học](../rules/architecture.md).

## GM-17 · Góc, lực và thước lực theo DDTank41

**Chốt 2026-12-15, đã làm: commit `945cccb`, merge vào `dev` ở `b4ba839`; sửa góc trên dốc ở `43db66b`.** Người dùng duyệt bốn cơ chế và hướng hình A (sát DDTank41). Có thể đổi sang tông Sảnh sau. Nguồn: DDTank41 `7fcb552`, `Source Flash/src/game/view/EnergyView.as`, `game/view/arrow/ArrowView.as`, `game/model/LocalPlayer.as` (`calcBombAngle`), `ddt/manager/GameInSocketOut.as` (`sendGameCMDShoot`), `room/model/WeaponInfo.as`, asset `game.swf` và bố cục `FlashSV1/ui/vietnam/xml/game.xml`.

| Mã | Quyết định |
| --- | --- |
| GM-17.1 | Lực tăng hoặc giảm đúng 1% mỗi 0,04 giây (`SHOOT_FORCE_STEP` 20/2000 mỗi khung, giả định client Flash 25 khung/giây như bước bay 0,04 giây). Đầy sau 4,0 giây, dội ngược, về 0% thì mất lượt. Lực bắn luôn là số nguyên %, tốc độ đầu `20 × %`. |
| GM-17.2 | Đổi góc: bấm đổi 1° ngay; giữ 0,1 giây (`ANGLE_NEXTCHANGE_TIME`) rồi mỗi 0,04 giây thêm 1° (25°/giây). Thay nhịp 0,23/0,115 giây của phản hồi chơi thử 2026-12-14. |
| GM-17.3 | Phím: W/S chỉnh góc như ↑/↓, A/D đi như ←/→ (Ctrl+D vẫn là công cụ admin). Đổi gió ở phòng tập chuyển sang G. Chỉ Space tích lực; bấm hoặc kéo trên thước chỉ dời mốc, chuột phải xóa mốc. Giữ Space lúc đang đi thì chờ dừng đi mới tích (`!isMoving`). |
| GM-17.4 | Góc ngắm là góc súng so với thân. Góc bắn = góc súng ∓ độ nghiêng thân (`ground_contact`), rồi cắt phần lẻ góc thế giới về 0 như `int` của gói tin. Hướng phải: `−int(nghiêng − góc)`; hướng trái: `int(nghiêng + góc − 180) + 180`. Giới hạn góc của vũ khí áp lên góc súng. Mặt số HUD và nhãn vòng ngắm trên sân hiện góc bắn (góc súng cộng độ nghiêng thân, cùng số `shot_angle`), như DDTank41 `ArrowView.__weapAngle`/`__changeAngle` hiện `gunAngle − playerAngle × direction`; số đổi theo từng bước khi bò trên dốc. Cung giới hạn và kim trên đồng hồ dock xoay theo thân như `arrowSub.rotation = playerAngle`; kéo kim chọn góc bắn rồi trừ độ nghiêng ra góc súng. Sửa 2026-12-16 theo phản hồi chơi thử 2026-12-15 (trước đó mặt số hiện góc súng, lệch hướng bay đúng bằng độ nghiêng). |
| GM-17.5 | Thước lực hướng A: khung tối viền bạc, chữ "Lực" lớn bên trái, số 0–100 mỗi 10 phía trên rãnh (cỡ 18 để đạt 10 px ở 640×360), dải đang tích vàng sang cam, phát trước là lớp đỏ trong suốt phủ lên trên cả lượt, vạch treo từ mép trên mỗi 1% và dài hơn mỗi 10%, mốc là tam giác đỏ kèm kim mảnh. Bỏ chip %, nét đứt, tam giác rỗng và lời nhắc trong rãnh. |

**Nghiệm thu.**
- `tests/match_rules_items.gd` → `_check_slope_shot_angle`: trên dốc cầu vồng, 45° bắn ra góc đã cộng độ nghiêng và cắt nguyên; vận tốc đầu theo góc đó; sân phẳng giữ nguyên góc.
- `tests/ui_smoke.gd` → `_check_ddtank_controls`: đầy 4,0 giây, lực luôn nguyên %, 50 khung được 20%; giữ chuột trên thước không tích, không bắn; W đổi 1° ngay, giữ 0,5 giây được 10–14°; S hạ 1°; D đi; giữ Space khi đi thì chờ. Nhịp giữ ↑/↓ 25 khung được 7–9°.
- `tests/hud_ruler_readout.gd` → `_check_slope_readout`: trên hai bậc thang Đền, hai hướng, trong và sau khi bò, mặt số hiện đúng góc bắn; kéo kim trên thang chọn góc bắn. Ảnh `tools/captures/sd12_goc_doc.gd`.
- `tests/hud_ruler_readout.gd`, `tests/hud_readable_sizes.gd`: bấm cả hàng số lẫn rãnh đều đặt mốc, chuột phải xóa, mốc giữ qua lượt; số trên thước đạt 10 px ở 640×360.
- Ảnh nháp `tools/captures/gm17_thanh_luc.gd` (thay `sd02_hud_goc_luc.gd`) ở 960×540 và 640×360: trống, phát trước và mốc, tích dưới và qua phát trước, đầy, đứng bậc thang Đền Đỉnh Gió.

**Còn mở.** Tốc độ khung của client Flash chưa đọc được từ mã nguồn; 4,0 giây và 25°/giây là giả định. Bậc thang Đền Đỉnh Gió cho thân nghiêng tới 34°, nên đứng trên thang góc 52° bắn ra 87°: cần chơi thử xem có giữ nguyên như DDTank41 hay giới hạn độ nghiêng.

## GM-18 · Thanh máu theo đội

**Làm 2026-12-16 trên nhánh `sd-12/thanh-mau-doi`, merge vào `dev`.** Người dùng chọn tô màu theo đội tuyệt đối như DDTank41 và không ẩn thanh máu của chính mình. Nguồn: DDTank41 `7fcb552`, `Source Flash/src/game/objects/GameLiving.as` (`_HPStrip.setFrame(this.info.team)`, tên `_nickName.setFrame(this.info.team)`). Client chỉ so `selfGamePlayer.team` cho tàng hình và kỹ năng pet, không cho màu thanh máu. `GameLocalPlayer.as` ẩn thanh trên đầu của chính mình; Skyline giữ lại vì hai người chơi chung một màn hình.

| Mã | Quyết định |
| --- | --- |
| GM-18.1 | `MatchRules.teams` giữ đội của từng ghế: 0 Đội Xanh, 1 Đội Cam. Lấy từ khóa `team` trong cấu hình ghế, thiếu thì bằng số ghế. Sát thương chưa đọc đội: trận 1v1 luôn có hai ghế ở hai đội. |
| GM-18.2 | Khiêu chiến truyền đội theo ghế ngồi trong phòng (`Room.team_of`) qua `Arena.fighter_teams`. Trận đơn và Phòng tập giữ P1 Đội Xanh, P2 Đội Cam. |
| GM-18.3 | Màu đội trong trận là `DuelUI.TEAMS` (sáng hơn chip phòng `RoomKit.TEAMS` để thanh 4 px đọc được trên nền tối). Thanh máu và huy hiệu "P1/P2" trên đầu nhân vật, thanh máu ở cụm ghế trên cùng, thẻ phòng tập và nhãn ghế lấy màu đội. Nhân vật, khiên, nét ngắm và thanh máu dock của người tới lượt giữ nguyên. |
| GM-18.4 | 1v1 không đổi hình: màu đội trùng màu ghế cũ. Khi mở 2v2, hai đồng đội cùng màu thanh. |

**Kiểm thử.** `tests/hud_seats_hp.gd` → `_check_teams`: đội mặc định, cấu hình ghế đổi đội, thanh máu cụm ghế, thẻ phòng tập và nhãn ghế đổi theo. `match_rules_items`, `ui_smoke` đạt. Chưa chụp render vì 1v1 trùng màu cũ.

### Luật sát thương 2v2

**Người dùng chốt 2026-12-16, chưa làm vì 2v2 đang đóng băng.** Đồng đội nhận sát thương và hiệu ứng như chính người bắn. Nguồn: DDTank41 `7fcb552`, `Game.Logic/Phy/Object/Player.cs` `TakeDamage` (dòng 2735): `if ((source == this || source.Team == base.Team) && damageAmount + criticalAmount >= m_blood) { damageAmount = m_blood - 1; criticalAmount = 0; }`. Rơi khỏi sân không đi qua `TakeDamage` nên vẫn chết.

| Mã | Quyết định |
| --- | --- |
| GM-18.5 | Nổ của mình trúng đồng đội vẫn trừ máu đủ (đạo cụ %, Pow, chí mạng, Khiên như thường) nhưng **không giết được**: còn tối thiểu 1 HP, như tự trúng hiện nay. Khi bị kẹp về 1 HP thì không tính và không hiện Bạo kích, như DDTank41 đặt `criticalAmount = 0`. Áp cả cho tự trúng. |
| GM-18.6 | **Rơi khỏi sân vẫn chết**, kể cả khi hố do chính mình hay đồng đội đục (`_settle`, G14). |
| GM-18.7 | Hiệu ứng giống lên bản thân: Băng của mình không đóng băng đồng đội. Nổ có sát thương chạm thân đồng đội đang bị Băng vẫn làm tan băng, như mọi thân (GM-5.2). |
| GM-18.8 | Đồng đội mất máu vì mình không nhận Nộ, như tự trúng hiện nay (DDTank41 `AddDander` có cộng; giữ lệch này cho nhất quán với tự trúng). Sát thương lên đồng đội, kể cả rơi, không cộng vào `damage_dealt` của người bắn. |

**Khi triển khai.** Thay điều kiện `index == _volley_shooter` trong `_apply_blast` bằng `teams[index] == teams[_volley_shooter]`. Bỏ các chỗ viết cứng `1 - active` (mục tiêu Băng, Nộ, sát thương tính cho người bắn) khi `MatchRules` nhận hơn hai ghế. Cần thêm luật lượt theo đội và điều kiện thắng khi cả đội về 0 HP.

**Còn mở.** Nếu sau này có máy xem riêng (SD-06), cân nhắc ẩn thanh trên đầu của chính mình như DDTank41.
