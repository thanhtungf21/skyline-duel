# Review gameplay 1v1: vòng lượt, sát thương và đạo cụ

> **Cập nhật 2026-12-02:** người dùng định hướng làm chỉ số, Nhanh nhẹn, Delay và địa hình bị phá như Gunny. Đề xuất P1 (+2 × 0,7) và P6 (bốc thăm, bù Nộ) bị bỏ, P4 và P5 hoãn tới sau Delay, P2, P3 và P7 giữ. Phân tích và bảng chốt ở [đề xuất SD-08 đến SD-10](../plan/sd-08-gunny-core-systems.md#đề-xuất-của-review-xem-lại-theo-định-hướng-mới).

Rà soát ngày 2026-12-02 trên `main` ở commit `1a021a2` (`1a021a284a87fde824065ede6986ed98b75394bc`). Tài liệu này chỉ ghi nhận và đề xuất. Mã, luật và thông số cân bằng chưa đổi.

**Kiểm thử đã chạy** trên Godot 4.7.2 (`/tmp/skyline-godot`):

- `tests/match_rules_items.gd` → `PASS: item budget, combinations, +1/+2/x3 volleys, early finish, teleport, freeze, practice items`
- `tests/ui_smoke.gd` → `PASS: lobby, room tabs, both maps, fixed terrain movement, angle controls, keyboard and pointer fire, skills, damage, HUD, restart, practice range, return paths`

**Mô phỏng thêm** bằng một script headless chỉ gọi lớp luật (`fire`, `advance_shot`, `_apply_blast`) trên Bến Mây (`SKYPORT`) và Mái nhà (`ROOFTOP`), gió 0, seed 1. Cách tái hiện từng số ghi ở [phụ lục](#phụ-lục-tái-hiện). Phát chuẩn là **45° / 70%** từ P1, cũng là hằng `HIT` trong `tests/match_rules_items.gd`. Phát trượt chuẩn là **20° / 75%**, chạm tháp.

Ký hiệu trạng thái: **Đang chạy** là hành vi trong mã. **Kế hoạch** là việc đã ghi trong `docs/plan`. **Đề xuất** là kiến nghị mới của tài liệu này.

## 1. Năm phát hiện chính

1. **+2 thua hẳn +1.** Các lượt bắn trong một loạt dùng lại cùng góc, lực, gió, vị trí nòng, trên địa hình không đổi ([match_rules.gd:298-312](../../battle/match_rules.gd#L298-L312), [:345-348](../../battle/match_rules.gd#L345-L348)). Vì vậy mọi lượt bắn đi đúng một quỹ đạo. Tổng hệ số +1 là 2 × 0,9 = 1,8, của +2 là 3 × 0,6 = 1,8. Hai món gây cùng sát thương ở mọi điểm rơi, nhưng +2 tốn 130 thể lực so với 70 của +1. Mô phỏng: +1 gây 396, +2 gây 396. Ở 45°/72%, +1 kèm x3 và "+2 kèm x3" (vượt ngân sách) cũng cùng tổng. Trong 1v1, không có lý do chọn +2.
2. **+1 kèm x3 hạ đối thủ trong 2 loạt, và mức "lý thuyết" này đạt được trên sân.** Ở Bến Mây, 45° với lực 68–71% đưa cả ba tia x3 trúng thẳng. +1 kèm x3 (190 thể lực, 79% ngân sách) gây 6 × 99 = **594 (59% HP)**. Bật thêm Nộ thì 6 × 119 = **714 (71%)**. Hai loạt +1 kèm x3 trúng đủ là thắng. Vùng để cả ba tia cùng trúng thẳng hẹp, chỉ bằng khoảng 1/6 vùng trúng thẳng của phát thường. Nhưng x3 nới rộng vùng gây sát thương lớn: ở 72%, phát thường còn 80, +1 kèm x3 vẫn gây 468. Tính trung bình trên mọi góc và lực, +1 kèm x3 gây 2,7 lần phát thường.
3. **Người đi trước luôn thắng khi hai bên chính xác và cùng chiến thuật.** P1 luôn đi trước ([match_rules.gd:66](../../battle/match_rules.gd#L66)) và không có bù trừ. Khi hai bên trúng thẳng mọi phát với cùng chiến thuật, P1 thắng ở cả 6 cặp đã thử, kể cả khi trận dài 11 lượt. P2 chỉ thắng khi dùng tổ hợp mạnh hơn hẳn (xem [mục 4.6](#46-trận-chính-xác-tuyệt-đối)). Gunny dùng Nhanh nhẹn và Delay để xếp lượt. Theo diễn đàn Gunny PC, người đi sau được bù khoảng 275–280 điểm delay.
4. **Băng thưởng cho việc bắn trượt sau khi đóng băng.** Phát Băng thay cho phát bắn của lượt đó. Nếu P1 bắn trúng ngay lượt kế, băng vỡ và P2 chơi lại ngay. Kết quả: P1 mất 1 phát, P2 mất 1 phát, tức hòa về số phát. Nếu P1 trượt, P2 bỏ thêm lượt nữa, P1 lời ròng 1 phát. Chỉ cần mất 1 HP là băng vỡ. Khiên của P2 còn giữ suốt các lượt bị bỏ, nên một lần bật Khiên che được tới 3 phát của P1.
5. **Trận chưa có điểm kết thúc ngoài 0 HP.** Chưa có đồng hồ, giới hạn lượt hay xử thua khi bỏ trận (SD-05 bước 2–3). Đạn của chính mình có thể giết người bắn. Nếu cả hai cùng về 0 HP trong một vụ nổ thì hòa ([match_rules.gd:463-467](../../battle/match_rules.gd#L463-L467)). Theo một nguồn DDTank năm 2009, DDTank không cho tự sát: đạn của mình chỉ đưa người bắn xuống tối thiểu 1 HP. Nguồn này chưa đối chiếu được với ghi chú chính thức.

## 2. Bảng đối chiếu theo cơ chế

Nguồn tham chiếu:

- **[G-PC]** Gunny PC của VNG, bản bản địa hóa DDTank của 7Road.
- **[G-Mobi]** Gunny Mobi của VNG.
- **[DDT-PC]** DDTank web/PC của 7Road, theo Baidu Baike và các trang hướng dẫn Trung Quốc 2009–2011.
- **[DDT-BR]** DDTank Brasil, 2013–2014.
- **[DDT-M]** 弹弹堂手游 của Tencent (DDTank Mobile Trung Quốc), ghi chú cập nhật 2016–2020.

Danh sách liên kết ở [nguồn](#nguồn). **CXM** nghĩa là chưa xác minh được hoặc các nguồn mâu thuẫn.

% ngân sách tính trên 240 thể lực mỗi lượt. Gunny PC cũng dùng 240, cộng 1 điểm cho mỗi 30 Nhanh nhẹn ([S3], [S4]).

| Cơ chế | Skyline Duel (đang chạy) | Gunny PC / DDTank | Bằng chứng | Đề xuất |
| --- | --- | --- | --- | --- |
| Người đi trước | Luôn là P1 | Nhanh nhẹn cao đi trước. Sau đó xếp theo Delay tích lũy từ thể lực đã tiêu và chỉ số Tấn công | [G-PC] [S1] (gợi ý), [S2] (diễn đàn 2013). [DDT-PC] [S4], [S6] | Bốc thăm người đi trước. Thử bù cho người đi sau (mục 5, P2) |
| Thứ tự lượt sau đó | Xen kẽ cố định | Lượt kế thuộc về người tích ít Delay hơn. Có thể được 2 lượt liền | [S2], [S6]. Đi bộ có tính Delay không thì CXM ([S2] và [S5] mâu thuẫn) | Giữ xen kẽ cho 1v1 vì dễ đọc. Chỉ cân nhắc Delay nếu dữ liệu cho thấy đạo cụ đắt không có giá |
| Đồng hồ lượt | Chưa có (Kế hoạch SD-05 bước 2) | 10 giây ở trận thường của Gunny PC. Giải đấu 5–7 giây. DDTank 5/7/10 hoặc 5/10/15 giây | [S8] chính thức. [S4], [S5] | 20 giây cho bản thử, đo rồi rút dần (mục 5, P3) |
| Hết giờ khi đang ngắm hoặc giữ lực | Chưa có | CXM | — | Mất lượt, không bắn. Thể lực đã chọn được hoàn lại |
| Bỏ lượt chủ động | Không có | Phím P ("Tích nộ"): bỏ lượt, cộng 20 Nộ | [DDT-PC] [S4], [S5] | Chưa cần. Có thể thêm sau như một lựa chọn chiến thuật |
| Gió | 7 mức từ −3 đến +3, mỗi mức 15 đv/s². Lấy mới mỗi lần chuyển lượt, kể cả lượt bị bỏ vì Băng. Mọi viên trong loạt dùng chung gió | Đổi ngẫu nhiên mỗi lượt. Có món Đổi gió (50 thể lực) | [DDT-M] [S10], [S11] chính thức. [G-PC] [S12]. Chung gió cho cả loạt: CXM | Giữ nguyên |
| Thể lực | 240, hồi đầy mỗi lượt, không cộng dồn | 240 + Nhanh nhẹn/30, hồi về mức gốc mỗi lượt (DDTank PC). DDT-M hồi một lượng cố định | [S3], [S4]. [S9] | Giữ nguyên |
| +1 | 70 (29%) · 2 viên × 0,9 | 110 (46%) · 2 × 0,9 | Hệ số: [S12] chính thức. Chi phí: [S4], [S6] | Giữ |
| +2 | 130 (54%) · 3 viên × 0,6 | 110 (46%) · 3 × 0,6 | Như trên | **Sửa** vì bị +1 áp đảo (mục 5, P1) |
| x3 | 120 (50%) · 3 tia × 0,5, lệch ±6° | 110 (46%) · 3 × 0,5. Gunny Mobi cho dùng kèm +2 (9 viên × 0,3) | [S12], [S14], [S18] | Giữ hệ số. Chặn Nộ đi cùng x3 (mục 5, P2) |
| Tăng sát thương | 100 (42%) · ×1,3 | Món % sát thương: +30% giá 70 (29%), +50% giá 85 (35%). Nhiều món cộng hệ số trước khi nhân | [S4]. Cộng dồn: [S19] | Hạ giá xuống 70–80 hoặc tăng lên ×1,4 (mục 5, P5) |
| Khiên | 85 (35%) · ×0,5 sát thương nhận. Hết khi người bật thật sự nhận lượt kế | Các danh sách đạo cụ chính thức đã đọc không có Khiên | CXM | Không kéo dài qua lượt bị Băng bỏ (mục 5, P4) |
| Băng | 150 (62,5%), 1 lần/trận. Bỏ 2 lượt. Vỡ khi mất ≥ 1 HP. Bỏ qua Khiên | 150. "Không thể tấn công và di chuyển trong 2 lượt. Nếu mục tiêu bị bắn trúng, hiệu quả của đạn băng sẽ bị mất" | [S12], [S14] chính thức. Tương tác với Khiên: CXM | Đổi cho 1v1 (mục 5, P4) |
| Bay | 150, 1 lần/trận. Thay phát bắn. Góc 0–90°. Đạn ra ngoài sân thì đứng nguyên và vẫn mất lượt dùng | 150. Bỏ qua giới hạn góc của vũ khí. Là phát bắn của lượt | [S12], [S14] | Giữ |
| Nộ | Chỉ tăng khi mất HP vì đối thủ (4 HP = 1 điểm). Bật ×1,2, dùng được với +1, +2, x3 | Tăng khi bị trúng, +10 mỗi phát bắn, +20 khi bỏ lượt. Pow theo vũ khí. 3 tia "vô hiệu khi dùng với Tất Sát" | [S4]. [S12] chính thức | Chặn Nộ + x3. Cân nhắc +5 Nộ mỗi phát bắn (mục 5, P2) |
| Tự gây sát thương | Có. Không nhân Tăng sát thương hay Nộ, có áp Khiên của chính mình. Có thể tự hạ mình | Mất HP nhưng thấp nhất còn 1 HP | [DDT-PC] [S20] (2009, CXM với bản hiện hành) | Giữ sàn 1 HP cho tự sát thương (mục 5, P3) |
| Cùng về 0 HP | Hòa | CXM. DDT-M vào "đấu sinh tử" nếu sau 3 hiệp chưa phân thắng bại | [S9] | Giữ hòa khi cả hai cùng về 0 trong một vụ nổ. Giới hạn lượt dùng tiêu chí phụ |
| Bỏ trận / mất kết nối | Chưa có | Cả đội rời trận thì thua. Đối thủ rời thì thắng nhưng không có điểm | [S4] | Xử thua ngay khi bỏ. Mất kết nối thì giữ lượt theo đồng hồ (SD-06) |
| Sát thương theo khoảng cách | Tuyến tính 220 → 0 trong 82 đv, đo tới điểm gần nhất của hộp nhân vật. Không xét vật cản | Mỗi vũ khí có tầm nổ riêng. Công thức suy giảm: CXM | [S4] | Giữ. Ghi rõ vùng rò qua địa hình (mục 4.4) |

**Chưa tìm được nguồn:** HP điển hình trong 1v1 của Gunny, số lượt để hạ đối thủ, hành vi khi hết giờ lúc đạn đang bay. Không so được theo số tuyệt đối. Bảng chỉ so cấu trúc và tỷ lệ ngân sách.

## 3. Vòng lượt (đang chạy)

### 3.1 Đơn vị thời gian

| Đơn vị | Trong mã | Bộ đếm thay đổi |
| --- | --- | --- |
| **Lượt** (`turn`) | Từ khi một người nhận pha `AIM` tới khi loạt của họ kết thúc và `_next_turn()` chạy ([:509-532](../../battle/match_rules.gd#L509-L532)) | `turn += 1` và lấy gió mới ở mỗi `_pass_turn()`, kể cả lượt bị bỏ vì Băng |
| **Nhả bắn** (`fire`) | Một lần mỗi lượt ([:276-295](../../battle/match_rules.gd#L276-L295)) | Trừ lượt dùng Băng/Bay, tiêu Nộ, đặt `rounds_left = extra_shots` |
| **Lượt bắn trong loạt** (round) | +1 có 2 lượt bắn, +2 có 3 ([:345-348](../../battle/match_rules.gd#L345-L348)). Lượt kế rời nòng khi mọi tia đã nổ hoặc ra khỏi sân. Giao diện chèn 0,2 giây nghỉ | `rounds_left -= 1`, phát sự kiện `launch`. Không đổi `turn` hay gió |
| **Viên đạn** (flight) | x3 tạo 3 viên mỗi lượt bắn ([:301-309](../../battle/match_rules.gd#L301-L309)) | Mỗi viên nổ gọi `_apply_blast` một lần |

+1, +2 và x3 chỉ đổi số lượt bắn và số viên. Không món nào tăng `turn`.

### 3.2 Hồi phục và xóa trạng thái

| Trạng thái | Khi nào cấp lại hoặc xóa | Dòng |
| --- | --- | --- |
| Thể lực | Đầy 240 khi một người thật sự nhận lượt. Lượt bị bỏ không hồi | [:521](../../battle/match_rules.gd#L521) |
| Quãng đường đi | 180 ở mỗi `_pass_turn`, kể cả lượt bị bỏ | [:527](../../battle/match_rules.gd#L527) |
| Tăng sát thương, Nộ đã bật, đạo cụ đang chọn | Xóa ở `_end_volley` và `_pass_turn` | [:452-454](../../battle/match_rules.gd#L452-L454), [:528-530](../../battle/match_rules.gd#L528-L530) |
| Thanh Nộ | Về 0 ngay khi nhả bắn có Nộ, kể cả nếu trượt | [:292-293](../../battle/match_rules.gd#L292-L293) |
| Khiên | Xóa khi chủ Khiên thật sự nhận lượt, sau vòng bỏ lượt. Lượt bị bỏ không xóa | [:520](../../battle/match_rules.gd#L520) |
| Miễn nhiễm Băng | Giảm 1 khi chủ thể thật sự nhận lượt | [:518-519](../../battle/match_rules.gd#L518-L519) |

Khiên bật trong lượt của mình cũng giảm sát thương tự gây trong loạt đó. Mô phỏng: một vụ nổ cách P1 6 đv, P1 có Khiên và Tăng sát thương. P1 tự mất 102, P2 mất 265.

### 3.3 Lợi thế đi trước

Khi hai người bắn chính xác như nhau và mỗi phát cần cùng số lần trúng, P1 hạ P2 ở lượt lẻ, trước khi P2 kịp bắn phát quyết định. Đánh bằng phát thường cần 5 phát trúng. P1 xong ở lượt 9, P2 mới bắn tới lượt 8. Nộ có làm hẹp khoảng cách HP còn lại nhưng không đổi người thắng (mục 4.6).

### 3.4 Dòng thời gian Băng

Kịch bản trên Bến Mây, gió 0. P1 dùng Băng bằng phát chuẩn ở lượt 1. Phát "trượt" là 20°/75%. Kết quả lấy từ mô phỏng `freeze_timelines` và trùng với `_check_freeze` trong `tests/match_rules_items.gd`.

**A. P1 dùng Băng, rồi bắn trượt**

| Lượt | Người | Sự kiện | `frozen` P2 | `freeze_immune` P2 |
| --- | --- | --- | --- | --- |
| 1 | P1 | Băng trúng: `frozen[P2] = 2` | 2 | 0 |
| 2 | P2 | Bị bỏ (`skip_turn`). Gió mới, `turn = 2` | 1 | 0 |
| 3 | P1 | Bắn trượt | 1 | 0 |
| 4 | P2 | Bị bỏ, tan băng (`thaw`). `freeze_immune = 2` | 0 | 2 |
| 5 | P1 | Bắn tiếp. P2 miễn nhiễm | 0 | 2 |
| 6 | P2 | **Được chơi lại.** Miễn nhiễm giảm còn 1 | 0 | 1 |
| 7 | P1 | P2 vẫn miễn nhiễm | 0 | 1 |

P1 có các lượt 1 (Băng), 3 và 5. P2 chơi lại ở lượt 6.

**B. P1 dùng Băng, rồi bắn trúng làm vỡ băng**

| Lượt | Người | Sự kiện | `frozen` P2 | `freeze_immune` P2 |
| --- | --- | --- | --- | --- |
| 1 | P1 | Băng trúng | 2 | 0 |
| 2 | P2 | Bị bỏ | 1 | 0 |
| 3 | P1 | Trúng thẳng, P2 mất 220. `_apply_blast` thấy `lost_hp > 0` nên tan băng ngay trong loạt | 0 | 2 |
| 4 | P2 | **Được chơi lại.** Miễn nhiễm giảm còn 1 | 0 | 1 |

**C. P2 đã bật Khiên ở lượt trước**

Giả sử P2 bật Khiên ở lượt 0 (ví dụ lượt 2 trong trận thật), rồi P1 dùng Băng.

- **Trượt (A):** Khiên giữ qua các lượt 2 và 4 bị bỏ. Phát của P1 ở lượt 3 và 5 đều bị giảm một nửa. Khiên chỉ hết khi P2 nhận lượt 6.
- **Trúng (B):** Phát lượt 3 gây 110 thay vì 220. Băng vẫn vỡ vì `lost_hp = 110 > 0`. Khiên hết ở lượt 4.
- Băng bỏ qua Khiên: Khiên không cản việc đóng băng ([:386-392](../../battle/match_rules.gd#L386-L392)).

**Vì sao kết quả ngược trực giác:** bắn trúng lại làm P1 có ít phát hơn. Đếm theo 4 lượt đầu: không dùng Băng, mỗi bên được 2 phát. Dùng Băng rồi trúng ở lượt 3, mỗi bên còn 1 phát vì P1 đã đổi phát lượt 1 lấy hiệu ứng Băng. Chỉ khi P1 trượt ở lượt 3, P2 mới mất thêm lượt 4, và P1 lời ròng 1 phát. Thứ tự xử lý là: vụ nổ có sát thương xóa `frozen` ngay trong `_apply_blast`, rồi `_next_turn` thấy `frozen = 0` nên trao lượt cho P2.

Miễn nhiễm hiện không có tác dụng trong 1v1, vì mỗi người chỉ có 1 lần Băng mỗi trận và không ai bị đóng băng hai lần.

## 4. Sát thương lên nhân vật (đang chạy)

### 4.1 Công thức theo thứ tự xử lý

Theo `advance_shot` → `_apply_blast` ([:315-349](../../battle/match_rules.gd#L315-L349), [:374-416](../../battle/match_rules.gd#L374-L416)):

1. **Va chạm.** Mỗi bước 1/60 giây xét đoạn bay với mọi hình chữ nhật địa hình và hai hộp nhân vật 28×42. Lấy điểm vào sớm nhất. Hộp của người bắn cũng tính.
2. **Khoảng cách.** `d` = khoảng cách từ điểm nổ tới điểm gần nhất trên hộp nhân vật. Không xét vật cản giữa hai điểm.
3. **Suy giảm.** `f = max(0, 1 − d / 82)`.
4. **Hệ số viên.** `s` = 1 (thường), 0,9 (+1), 0,6 (+2), nhân thêm 0,5 nếu có x3.
5. **Tăng sát thương hoặc Nộ.** Chỉ áp lên đối thủ: ×1,3 hoặc ×1,2. Hai thứ loại trừ nhau.
6. **Khiên** của người nhận: ×0,5. Áp cả cho người bắn tự trúng.
7. **Làm tròn** từng vụ nổ, từng người, bằng `roundi` (nửa làm tròn xa 0).
8. **HP thực mất** = `min(HP còn, sát thương đã làm tròn)`.
9. **Nộ nhận** (chỉ người không đang lượt) = `floor(HP thực mất / 4)`, tối đa 100.
10. **Tan băng** nếu HP thực mất > 0 và người đó đang bị băng.
11. **Kiểm tra kết thúc** sau mỗi vụ nổ. Có người về 0 thì hủy mọi viên và lượt bắn còn lại. `_end_volley` phân xử: một bên còn HP thì thắng, cả hai 0 thì hòa.

`sát thương = roundi(220 × s × f × [1,3 | 1,2] × [0,5])`

### 4.2 Một viên đạn thường

| Trường hợp | `f` | HP mất | Nộ bên nhận | Mô phỏng |
| --- | --- | --- | --- | --- |
| Trúng thẳng (`d = 0`) | 1 | 220 (22%) | 55 | 220 / 55 |
| `d = 20,5` | 0,75 | 165 | 41 | 165 / 41 |
| Nửa bán kính, `d = 41` | 0,5 | 110 | 27 | 110 / 27 |
| `d = 61,5` | 0,25 | 55 | 13 | 55 / 13 |
| `d = 81` | 0,012 | 3 | 0 | 3 / 0 |
| Rìa, `d = 82` | 0 | 0 | 0 | 0 |
| Ngoài bán kính, `d = 100` | 0 | 0 | 0 | 0 |
| Trúng thẳng + Tăng sát thương | 1 | 286 | 71 | 286 / 71 |
| Trúng thẳng + Nộ | 1 | 264 | 66 | 264 / 66 |
| Trúng thẳng, mục tiêu có Khiên | 1 | 110 | 27 | 110 / 27 |
| Tăng sát thương, mục tiêu có Khiên | 1 | 143 | 35 | 143 / 35 |
| Nộ, mục tiêu có Khiên | 1 | 132 | 33 | 132 / 33 |

`d = 81` cho 3 HP. Chỉ cần sượt rìa vùng nổ cũng đủ phá Băng.

**Vụ nổ chạm cả hai người:** P2 đứng cách P1 40 đv, mỗi bên còn 100 HP, nổ giữa hai người. Cả hai mất 100, trận hòa (`phase = FINISHED`, `winner = −1`).

### 4.3 Đạo cụ nhiều viên

Mọi số dưới đây là trúng thẳng từ phát chuẩn 45°/70% ở Bến Mây. Số mô phỏng khớp với số tính tay.

| Tổ hợp | Thể lực (% ngân sách) | Viên | Mỗi viên | Tổng (% HP) | Nộ đối thủ nhận |
| --- | --- | --- | --- | --- | --- |
| Thường | 0 | 1 | 220 | 220 (22%) | 55 |
| +1 | 70 (29%) | 2 | 198 | 396 (40%) | 98 |
| +2 | 130 (54%) | 3 | 132 | 396 (40%) | 99 |
| x3 | 120 (50%) | 3 | 110 | 330 (33%) | 81 |
| +1 + x3 | 190 (79%) | 6 | 99 | 594 (59%) | 100 |
| +2 + x3 (vượt ngân sách) | 250 | 9 | 66 | 594 (59%) | 100 |
| Tăng sát thương | 100 (42%) | 1 | 286 | 286 (29%) | 71 |
| +1 + Tăng sát thương | 170 (71%) | 2 | 257 | 514 (51%) | 100 |
| +2 + Tăng sát thương | 230 (96%) | 3 | 172 | 516 (52%) | 100 |
| x3 + Tăng sát thương | 220 (92%) | 3 | 143 | 429 (43%) | 100 |
| Nộ | 0 | 1 | 264 | 264 (26%) | 66 |
| +1 + Nộ | 70 | 2 | 238 | 476 (48%) | 100 |
| +2 + Nộ | 130 | 3 | 158 | 474 (47%) | 100 |
| x3 + Nộ | 120 | 3 | 132 | 396 (40%) | 99 |
| **+1 + x3 + Nộ** | 190 | 6 | 119 | **714 (71%)** | 100 |
| +1 + x3, mục tiêu có Khiên | 190 | 6 | 50 | 300 (30%) | 72 |
| +1 + x3 + Nộ, mục tiêu có Khiên | 190 | 6 | 59 | 354 (35%) | 84 |

**Trúng một phần (mô phỏng, 45°, đổi lực):**

| Lực | Thường | x3 | +1 + x3 |
| --- | --- | --- | --- |
| 66% | 220 | 110 + 110 + 96 = 316 | 568 |
| 68–71% | 220 | 330 | 594 |
| 72% | 80 | 110 + 40 + 110 = 260 | 468 |
| 74% | 12 | 16 + 6 + 33 = 55 | 100 |

Lượt bắn thứ hai của +1 lặp lại đúng điểm nổ của lượt đầu: ở 72% là `[99, 36, 99, 99, 36, 99]`.

**Ghi chú làm tròn.** Hệ số hiện tại cho số chẵn ở trúng thẳng (198, 132, 110, 99, 66), nên làm tròn từng viên không lệch tổng. Khiên làm 99 × 0,5 = 49,5 thành 50, nên +1 + x3 vào Khiên mất 300 thay vì 297. Nộ tính sàn theo từng viên: 6 viên × 99 HP cho 6 × 24 = 144 Nộ thay vì 148, chạm trần 100 nên không đổi kết quả.

### 4.4 Sát thương xuyên địa hình

Vụ nổ không xét đường thẳng tới nhân vật. Sát thương rò qua địa hình khi bức chắn mỏng hơn bán kính nổ (82 đv):

| Tình huống (mô phỏng) | HP mất |
| --- | --- |
| P2 đứng trên bệ phải Bến Mây, đạn chạm mặt trước bệ (718, 390) | 57 |
| Đạn chạm góc dưới bệ (718, 414) | 22 |
| P2 đứng trên đỉnh tháp (Bay lên), đạn chạm mặt trái tháp (428, 290) | 55 |
| Mái nhà: P2 nấp phải vật chắn, đạn chạm góc trên-phải vật chắn (524, 330) | 70 |
| P2 nấp sát chân tháp bên phải, đạn chạm mặt trái tháp | 0 (tháp dày 104 > 82) |
| Mái nhà: P2 nấp phải vật chắn, đạn chạm mặt trái vật chắn | 0 (dày 88 > 82) |

Tháp và vật chắn đủ dày để che hoàn toàn. Bệ dày 48 và mép vật chắn thì rò. Đó là quy tắc dễ hiểu nếu được ghi ra, nhưng hiện chưa có trong tài liệu.

### 4.5 Băng, Bay và tương tác

- **Băng** không gây sát thương, không cho Nộ, bỏ qua Khiên. Băng không đi cùng +1, +2, x3, Tăng sát thương hay Nộ, nhưng đi được cùng Khiên (tổng 235). Băng trượt vẫn mất lượt dùng và mất lượt bắn.
- **Bay** không gây sát thương. Đạn ra khỏi sân thì đứng nguyên, vẫn mất lượt dùng và lượt bắn. Bay đi cùng Khiên được (235). Bay có thể đáp sát đối thủ. Khi đó phát kế tiếp của chính người bay dễ tự trúng mình: hai hộp sát nhau cùng nằm trong vùng 82 đv.
- **Tan băng** chỉ cần 1 HP thực mất. Khiên giảm sát thương nhưng không ngăn tan băng.

### 4.6 Trận chính xác tuyệt đối

Hai bên lần lượt bắn phát chuẩn đối xứng (P2 bắn gương từ phía phải), gió 0, ai đầy Nộ thì bật Nộ ngay. Mô phỏng `duels`:

| P1 | P2 | Thắng | Kết thúc ở lượt | HP còn (P1 / P2) |
| --- | --- | --- | --- | --- |
| Thường | Thường | P1 | 9 | 32 / 0 |
| +1 | +1 | P1 | 5 | 128 / 0 |
| +1 + Tăng sát thương | +1 + Tăng sát thương | P1 | 3 | 486 / 0 |
| +1 + x3 | +1 + x3 | P1 | 3 | 286 / 0 |
| +1 + Khiên | +1 + Khiên | P1 | 7 | 366 / 0 |
| Tăng sát thương + Khiên | Tăng sát thương + Khiên | P1 | 11 | 285 / 0 |
| Thường | +1 + x3 | **P2** | 4 | 0 / 516 |
| +1 | +1 + x3 | **P2** | 4 | 0 / 128 |
| +1 + Tăng sát thương | +1 + x3 | P1 | 3 | 286 / 0 |
| +1 + x3 | +1 + Khiên | P1 | 5 | 128 / 0 |
| +1 + x3 | Tăng sát thương + Khiên | P1 | 5 | 428 / 0 |
| +1 + Khiên | +1 + x3 | P1 | 5 | 346 / 0 |
| Tăng sát thương + Khiên | +1 + x3 | P1 | 7 | 46 / 0 |

- Cùng chiến thuật thì P1 luôn thắng.
- P2 chỉ thắng khi dùng chiến thuật mạnh hơn hẳn (+1 + x3 so với phát thường hoặc +1).
- Không chiến thuật nào đã thử giúp P2 thắng P1 dùng +1 + x3.
- Trận đối xứng bằng phát thường kéo dài 9 lượt (P1 bắn 5 phát). Trận +1 + x3 đối xứng kết thúc ở lượt 3 (P1 bắn 2 loạt).

Đây là cận trên về độ chính xác. Trận thật có gió đổi mỗi lượt và người chơi trượt nhiều hơn. Nhưng kết luận về thứ tự không đổi: khi số phát cần để hạ nhau bằng nhau, người đi trước thắng.

### 4.7 Vùng trúng theo lực và góc

Quét mọi góc 15–80° (bước 0,5°) và lực 0–100% (bước 0,25%), tổng 52 531 cặp mỗi sân. P1 bắn, gió 0. "Trúng đủ" nghĩa là mọi viên trúng thẳng: 220 với phát thường, 330 với x3, 594 với +1 + x3.

| Sân | Tổ hợp | Cặp gây sát thương | Cặp gây ≥ 100 | Cặp trúng đủ | Sát thương trung bình mỗi cặp |
| --- | --- | --- | --- | --- | --- |
| Bến Mây | Thường | 6 674 (12,7%) | 4 199 (8,0%) | 2 330 (4,4%) | 17,6 |
| Bến Mây | x3 | 11 740 (22,3%) | 6 926 (13,2%) | 383 (0,7%) | 26,4 |
| Bến Mây | +1 + x3 | 11 738 (22,3%) | 9 091 (17,3%) | 383 (0,7%) | 47,6 |
| Mái nhà | Thường | 6 107 (11,6%) | 4 073 (7,8%) | 2 306 (4,4%) | 16,7 |
| Mái nhà | x3 | 10 849 (20,7%) | 6 784 (12,9%) | 334 (0,6%) | 25,1 |
| Mái nhà | +1 + x3 | 10 846 (20,6%) | 8 609 (16,4%) | 334 (0,6%) | 45,1 |

- Vùng để cả ba tia x3 cùng trúng thẳng chỉ bằng khoảng 1/6 vùng trúng thẳng của phát thường. 594 là mức đạt được nhưng khó, nên gọi là **cận trên khả thi**.
- x3 gần như gấp đôi vùng gây sát thương. Sát thương trung bình trên toàn vùng của x3 bằng 1,5 lần phát thường (giá 120). Của +1 + x3 bằng 2,7 lần, so với 1,8 lần của +1 hay +2.
- Với người chơi chưa chính xác, x3 là món "bảo hiểm" mạnh, và +1 + x3 là lựa chọn kỳ vọng tốt nhất trong ngân sách.

### 4.8 Tổ hợp có nguy cơ áp đảo

| Tổ hợp | Vì sao | Mức độ (tính từ mã) | Cần chơi thử để biết |
| --- | --- | --- | --- |
| +1 + x3 mỗi lượt | 59% HP, nới vùng lực, 50 thể lực dư không mua được gì khác | Hạ đối thủ trong 2 loạt | Tỷ lệ trúng đủ 3 tia khi có gió |
| +1 + x3 + Nộ | 71% HP. Nộ được nạp đầy chính bởi loạt +1 + x3 của đối thủ (100 Nộ sau 1 loạt) | Đòn đáp trả gần như hạ gục | Có tạo ra trận "ai bắn trước 2 loạt thì thắng" không |
| Băng rồi cố tình bắn hụt | Lời ròng 1 phát | +1 phát cho người bắn | Người chơi có phát hiện và lạm dụng không |
| Khiên trước khi bị Băng | Che 3 phát của đối thủ với giá 85 | Giảm 50% cho tới 3 loạt | Tần suất |
| +2 | Luôn kém +1 | Không bao giờ nên chọn | — |
| Tăng sát thương đơn lẻ | +66 sát thương cho 100 thể lực. +1 cho +176 với 70 | Hầu như luôn kém +1 | Tần suất dùng |

## 5. Đề xuất theo thứ tự ưu tiên

Mỗi đề xuất là **Đề xuất**, chưa triển khai. Tiêu chí nghiệm thu viết dưới dạng ca kiểm thử luật cố định seed.

### P1. Cho +2 vai trò riêng · SD-07

- **Luật đề xuất:** chọn một trong hai.
  - **(a) Đổi hệ số:** +2 thành 3 viên × 0,7 (2,1×), giữ giá 130.
  - **(b) Đổi giá:** +2 cùng giá với +1 như DDTank (110 cho cả hai món), và chỉ khác nhau khi có địa hình bị phá hoặc gió đổi giữa các lượt bắn. Hiện chưa có hai thứ này.

  Khuyến nghị (a), vì địa hình cố định đã được chốt cho SD-05.
- **Trước/sau:** trúng thẳng: +1 396 / +2 396 → +1 396 / +2 462. +2 + Tăng sát thương: 516 → 600 (230 thể lực).
- **Đánh đổi:** +2 + Tăng sát thương thành đòn mạnh nhất không cần Nộ (60%). Cần giữ +2 + x3 vượt ngân sách.
- **Nghiệm thu:** ca `+2 deals more total damage than +1 on a direct hit`. Ca `+2 with x3 exceeds the budget` vẫn đạt. Bảng sát thương tối đa trong [SD-07](../plan/sd-07-items.md#luật) cập nhật.
- **Dữ liệu cần:** tần suất chọn +1 và +2 trong mốc chơi thử 2.

### P2. Giới hạn đòn bùng nổ +1 + x3 + Nộ · SD-07

- **Luật đề xuất:**
  - Nộ không đi cùng x3, theo quy tắc "3 tia vô hiệu khi dùng với Tất Sát" của Gunny PC ([S12]).
  - Thử hạ x3 xuống 3 × 0,45 nếu dữ liệu cho thấy +1 + x3 chiếm hơn một nửa số lượt có đạo cụ.
- **Trước/sau:** +1 + x3 + Nộ: 714 → không chọn được. Nộ mạnh nhất còn lại là +1 + Nộ, 476. +1 + x3 ở hệ số 0,45: 594 → 534 (6 × 89).
- **Đánh đổi:** Nộ mất tổ hợp đẹp nhất. Bù lại có thể nâng Nộ lên ×1,3 cho phát đơn.
- **Nghiệm thu:** `can_toggle_rage()` trả `false` khi `spread == true`. `can_toggle_item(TRIPLE)` trả `false` khi `rage_armed`. HUD khóa ô kèm lý do.
- **Dữ liệu cần:** số lượt để kết thúc trận, tỷ lệ +1 + x3 trong các lượt có dùng đạo cụ, % HP trung bình mỗi loạt.

### P3. Đồng hồ, hết giờ, giới hạn lượt, bỏ trận, tự sát · SD-05 (bước 2–3), SD-06

| Quy tắc | Sự kiện quyết định | HUD báo gì |
| --- | --- | --- |
| Đồng hồ 20 giây mỗi lượt cho bản thử. Đo, rồi rút về 15 hoặc 10 giây như Gunny | Thời gian lớp luật nhận qua tham số `tick(delta)`. Hết giờ chỉ xét trong `AIM` | Vòng đếm cạnh nhãn lượt, đổi màu ở 5 giây cuối |
| Hết giờ khi đang ngắm hoặc đang giữ lực: mất lượt, không bắn, hoàn thể lực đạo cụ đã chọn | `time_left ≤ 0` trước khi nhận lệnh `fire`. Lệnh `fire` đến sau thì bị từ chối | "P1 hết giờ, mất lượt" |
| Nhả bắn đúng lúc hết giờ: bắn hợp lệ nếu `fire` đến trước tick làm `time_left ≤ 0` | Thứ tự lệnh trong cùng một bước: lệnh người chơi xử lý trước tick đồng hồ | Không cần báo riêng |
| Đạn còn bay khi hết giờ: không cắt. Đồng hồ dừng ở `FLIGHT` | Đồng hồ chỉ chạy trong `AIM` | Ẩn hoặc đóng băng vòng đếm |
| Lượt bị bỏ vì Băng không chạy đồng hồ, nhưng tính vào giới hạn lượt | `skip_turn` | "P2 bỏ lượt vì đóng băng" (đã có) |
| Giới hạn 30 lượt (15 mỗi người). Hết lượt thì bên còn nhiều % HP hơn thắng. Bằng nhau thì hòa | Sau `_end_volley` của lượt cuối | Nhãn "Lượt 27/30" từ lượt 25. Màn kết quả ghi "Hết lượt · P1 còn 46%" |
| Bỏ trận (về sảnh hoặc mất kết nối quá thời gian chờ ở SD-06): thua ngay | Lệnh `forfeit(player)` | Màn kết quả "P2 bỏ trận" |
| Tự gây sát thương không hạ người bắn dưới 1 HP | Bước 8 trong [mục 4.1](#41-công-thức-theo-thứ-tự-xử-lý): `lost = min(HP − 1, …)` cho `index == active` | "P1 tự trúng, mất X HP" |
| Cả hai về 0 trong một vụ nổ: hòa. Có sàn 1 HP cho tự sát thương thì tình huống này chỉ còn khi một bên bị đối thủ hạ, nên hòa gần như biến mất | `_end_volley` | "Hòa trận" (đã có) |

- **Trước/sau:** trận hiện có thể kéo dài vô hạn khi cả hai cùng trượt → tối đa 30 lượt. Hiện tự bắn sát mặt có thể tự thua → còn 1 HP.
- **Đánh đổi:** sàn 1 HP bỏ đi rủi ro khi bắn sát mặt sau Bay. Có thể giữ rủi ro bằng cách để người bắn vẫn mất HP thật, chỉ không chết.
- **Nghiệm thu:** các ca SD-05 đã ghi (hết giờ khi ngắm, đạn còn bay lúc hết giờ, cùng về 0 HP, chạm giới hạn lượt, bỏ trận). Thêm hai ca: `fire` cùng bước với hết giờ, và tự trúng còn 1 HP.
- **Dữ liệu cần:** phân bố số lượt kết thúc trận, tỷ lệ trận chạm giới hạn, thời gian ngắm trung bình mỗi lượt.

### P4. Băng cho 1v1 · SD-07 (giai đoạn 4), SD-05

- **Luật đề xuất:**
  - Băng bỏ 2 lượt của đối thủ và **không vỡ khi trúng**.
  - Mục tiêu đang bị băng nhận ×0,7 sát thương ("áo băng") để hạn chế lăn cầu tuyết.
  - Khiên của mục tiêu hết ở lượt bị bỏ đầu tiên.
  - Bỏ `freeze_immune` vì không có tác dụng với 1 lần/trận.
- **Trước/sau, theo dòng thời gian ở mục 3.4:**

  | | Hiện tại, P1 trúng ở lượt 3 | Hiện tại, P1 trượt ở lượt 3 | Đề xuất |
  | --- | --- | --- | --- |
  | P2 chơi lại ở lượt | 4 | 6 | 6 |
  | Phát của P1 trong khoảng đó | 1 | 2 | 2, mỗi phát trúng thẳng 154 |

- **Đánh đổi:** bỏ quy tắc "trúng làm vỡ băng" của Gunny ([S12]). Quy tắc đó hợp với trận đội: đồng đội của người bị băng vẫn chơi và đối thủ có lý do né bắn mục tiêu bị băng. Trong 1v1, nó biến Băng thành món thưởng việc bắn trượt.
- **Phương án giữ gần Gunny:** giữ vỡ khi trúng, nhưng chỉ khi sát thương ≥ 50 HP. Phương án này không sửa được việc trúng làm mất lợi thế.
- **Nghiệm thu:**
  - Theo kịch bản B, P2 chơi lại ở lượt 6, không phải 4.
  - Phát trúng thẳng vào mục tiêu đang băng gây 154. Nếu mục tiêu có Khiên thì Khiên đã hết.
  - `guarding[P2] == false` sau lượt bị bỏ đầu tiên.
- **Dữ liệu cần:** tỷ lệ thắng của người dùng Băng, chênh HP trước và sau 2 lượt bị bỏ, lượt dùng Băng trong trận.

### P5. Cân lại Tăng sát thương · SD-07

- **Luật đề xuất:** giá 100 → 75 (31%), giữ ×1,3. Tham chiếu DDTank: +30% giá 70, +50% giá 85 ([S4]).
- **Trước/sau:** +1 + Tăng sát thương + Khiên: 255 (không mua được) → 230. Tăng sát thương + x3: 220 → 195, còn 45.
- **Đánh đổi:** mở thêm tổ hợp công thủ. Theo dõi +1 + Tăng sát thương + Khiên.
- **Nghiệm thu:** `can_use_skill(BOOST)` sau +1 và Khiên. Bảng ngân sách trong luật cập nhật.
- **Dữ liệu cần:** tần suất dùng Tăng sát thương so với +1.

### P6. Bù cho người đi sau · SD-05, SD-06

- **Luật đề xuất:**
  - Bốc thăm người đi trước theo seed trận. HUD báo trước lượt 1.
  - Thử một trong hai cách bù: người đi sau bắt đầu với **25 Nộ**, hoặc lượt đầu của người đi sau có **+60 thể lực** (300). Trong Gunny, bù trừ đến từ Delay.
- **Trước/sau:** trận cùng chiến thuật: P1 thắng 6/6 cặp → cần đo lại sau bù.
- **Đánh đổi:** thêm một trường trạng thái (`first_player`) và một dòng HUD.
- **Nghiệm thu:** với seed cố định, `first_player` tất định. Tỷ lệ đi trước gần 50% trên 1000 seed. Lượng bù áp đúng một lần.
- **Dữ liệu cần:** tỷ lệ thắng của người đi trước, tách theo bật/tắt đạo cụ. Mục tiêu 50 ± 5%.

### P7. Ghi rõ luật vùng nổ · luật, không đổi mã

- **Luật đề xuất:** giữ suy giảm tuyến tính tới hộp nhân vật và không xét vật cản. Ghi vào [góc, lực và va chạm](../rules/ballistics.md) rằng vật chắn dày dưới 82 đv để lọt sát thương.
- **Nghiệm thu:** thêm ca `blast leaks through a 48-unit deck but not through the 104-unit tower`.

## 6. Điểm lệch tài liệu và câu hỏi cần quyết định

### Lệch giữa tài liệu và mã

1. [health-and-skills.md](../rules/health-and-skills.md#kỹ-năng), Khiên: câu "Hết khi người bật khiên thật sự nhận lượt tiếp theo, kể cả khi lượt bị bỏ vì đóng băng" đọc được theo hai nghĩa. Mã giữ Khiên qua lượt bị bỏ ([:520](../../battle/match_rules.gd#L520)). Ca `A frozen player's shield lasts until they really play` xác nhận cách hiểu này.
2. [health-and-skills.md](../rules/health-and-skills.md#đạo-cụ), Băng: "miễn nhiễm Băng đến hết lượt kế tiếp của đối thủ". Mã đếm theo lượt thật của người bị băng. Tan do bị trúng: miễn nhiễm tới hết lượt 5 của đối thủ. Tan tự nhiên: miễn nhiễm qua cả lượt 5 và 7. Không ảnh hưởng 1v1 hiện tại.
3. [sd-07-items.md](../plan/sd-07-items.md#cấu-trúc-trạng-thái-thêm-vào): danh sách `events` ghi `volley_end`. Mã phát `launch` và không có `volley_end`. Cấu trúc trạng thái cũng thiếu `_volley_round`, `_volley_hit` và `movement_left`.
4. [health-and-skills.md](../rules/health-and-skills.md) ghi sát thương "giảm dần theo khoảng cách tới mép vùng nổ". [ballistics.md](../rules/ballistics.md) và mã đo tới điểm gần nhất trên hộp nhân vật.
5. Chưa tài liệu nào ghi: Băng bỏ qua Khiên; Khiên của người bắn giảm sát thương tự gây; lượt bắn sau của +1/+2 lặp đúng quỹ đạo; vùng nổ xuyên địa hình mỏng.
6. [sd-07-items.md](../plan/sd-07-items.md#luật) bảng tối đa gọi +1 + x3 = 594 là "tối đa lý thuyết". Mô phỏng cho thấy mức này đạt được ở 45° với lực 68–71% trên Bến Mây.

### Câu hỏi cần quyết định trước khi triển khai

1. +2: đổi hệ số (P1a) hay giữ như Gunny và chờ địa hình phá được (P1b)?
2. Nộ có được đi cùng x3 không (P2)?
3. Băng trong 1v1: giữ "trúng là vỡ" theo Gunny hay đổi sang "không vỡ, áo băng ×0,7" (P4)?
4. Thời lượng đồng hồ cho mốc chơi thử 2: 20 giây hay 15 giây? Giới hạn 30 lượt có hợp không?
5. Tự gây sát thương: giữ chết được hay đặt sàn 1 HP như DDTank?
6. Người đi trước: bốc thăm, hay xếp theo luật khác (người thua trận trước đi trước khi chơi lại)? Bù bằng Nộ hay thể lực?
7. Phân xử khi hết lượt: theo % HP còn, hay vào hiệp sinh tử như DDT-M ([S9])?

### Dữ liệu cần thu ở mốc chơi thử 2

Ghi vào log mỗi trận: người đi trước, người thắng, số lượt kết thúc, lý do kết thúc (0 HP, hết lượt, bỏ trận, hòa), sát thương mỗi loạt kèm tổ hợp đạo cụ, thời gian ngắm, số lần dùng từng món, Băng trúng hay trượt và số phát lời ròng. Chạy một ván bật và một ván tắt đạo cụ như [Q6](../plan/sd-07-items.md#đã-chốt).

## Phụ lục: tái hiện

Mọi số trong mục 4 lấy bằng lớp luật, không cần giao diện:

```gdscript
const Maps = preload("res://battle/duel_map.gd")
const Rules = preload("res://battle/match_rules.gd")
var s := Rules.new(1, Maps.Id.SKYPORT)
s.wind = 0.0
# Sát thương theo khoảng cách: nổ trực tiếp cạnh hộp P2.
var r := s.fighter(1)
s._apply_blast(Vector2(r.position.x - 41.0, r.get_center().y), 1.0, Rules.Ammo.NORMAL)  # P2 mất 110
# Tổ hợp: chọn đạo cụ rồi bắn phát chuẩn và bước tới khi hết FLIGHT.
s = Rules.new(1, Maps.Id.SKYPORT)
s.toggle_item(Rules.Item.PLUS_ONE); s.toggle_item(Rules.Item.TRIPLE)
s.wind = 0.0
s.fire(45.0, 0.70)
while s.phase == Rules.Phase.FLIGHT:
	s.advance_shot()  # P2 mất 594
```

Đặt `s.boosted`, `s.rage_armed` (kèm `s.rage[0] = 100`) hoặc `s.guarding[1]` trước khi bắn để lấy các dòng còn lại. Đặt `s.stamina[0] = 999` để thử +2 + x3. Dòng thời gian Băng dùng cùng cách bắn như `_check_freeze` trong `tests/match_rules_items.gd`. Chạy headless:

```sh
godot --headless --path . --script <đường-dẫn-script>.gd
```

## Nguồn

Đọc ngày 2026-12-02. Trang Baidu và fandom DDTank chặn truy cập tự động, nên nội dung lấy qua bản trích và trang tiếng Anh của Baidu. Chưa tìm được video có mốc thời gian để xác minh tương tác.

- [S1] Gunny PC, hướng dẫn vũ khí (VNG, chính thức): https://gunnypc.vnggames.com/huong-dan/tieu-hoc/vu-khi.html
- [S2] Diễn đàn Gunny PC, thứ tự lượt và thể lực (2013-04-22): https://clubmosgame.forumvi.com/t55-topic
- [S3] Diễn đàn Gunny PC, công thức thể lực (2013-08-26): https://tllt.forumvi.com/t2262-topic
- [S4] Baidu Baike, DDTank (bản tiếng Anh): https://baike.baidu.com/en/item/DDtank/3467170
- [S5] 4399, hướng dẫn tân thủ DDTank (2011-11): http://web.4399.com/ddt/youxigonglue/201111/19-87327.html
- [S6] doyo, Delay và chi phí đạo cụ DDTank (2011-09-13): https://www.doyo.cn/article/11674
- [S7] DDTank Brasil, thuộc tính (fullonline): https://www.fullonline.org/ddtank/att1.html
- [S8] Gunny PC, luyện tập tâm lý, 10 giây mỗi lượt (VNG, chính thức): https://gunnypc.vnggames.com/huong-dan/dai-hoc/luyen-tap-tam-ly.html
- [S9] Gamersky, đánh giá 弹弹堂手游 (2017-07-17): https://wap.gamersky.com/news/Content-930070.html
- [S10] Tencent, ghi chú cập nhật DDTank Mobile, gió ngẫu nhiên mỗi lượt (2020-09-22): http://ddt.qq.com/webplat/info/news_version3/24905/24906/24907/24909/m15585/202009/870804.shtml
- [S11] Tencent, hướng dẫn luyện tập (2016-08): http://ddt.qq.com/shequ/pweb/detail/7783/201608/10/detail_154493.shtml
- [S12] Gunny PC, giới thiệu đạo cụ (VNG, chính thức): https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/dao-cu-99.html
- [S14] Gunny Mobi, đạo cụ (VNG, chính thức): https://gunnymobi.vn/bai-viet/huong-dan/dao-cu.html
- [S18] DDTank Brasil, +2 với 3 tia (2014-06): https://www.fullonline.org/ddtank/jun2014.html
- [S19] Crônicas de um Jogador, cộng dồn sát thương DDTank BR (2013): http://cronicasdeumjogador.blogspot.com/2013/
- [S20] 17173, DDTank giới hạn tự sát thương còn 1 HP (2009-11-23): https://web.17173.com/content/2009-11-23/20091123143630555.shtml
