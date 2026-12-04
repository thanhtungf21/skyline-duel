# SD-08 đến SD-10 — Thiết kế gameplay 1v1 đã duyệt

**Trạng thái** — Đã duyệt thiết kế ngày 2026-12-02. Các thông số dưới đây là mốc triển khai và chơi thử. Hành vi của bản đang chạy ghi ở [luật hiện hành](../rules/README.md). Xem [cấu hình demo và dữ liệu triển khai](sd-05-demo-data.md) để đưa thiết kế vào Godot.

## Trải nghiệm trận

Người chơi đọc gió và thế sân, cân nhắc tiêu thể lực để tăng sức bắn, phòng thủ hoặc đổi vị trí, rồi giữ–thả để bắn. Tiêu nhiều thể lực có thể nhường thêm lượt cho đối thủ. Vật chắn có thể bị đào, nên chọn loại đạn còn phụ thuộc vị trí đứng và đường đạn của các viên sau. Bản demo dùng chung một cấu hình chuẩn cho cả hai người. [Cấu hình demo](sd-05-demo-data.md#bản-demo-mặc-định)

## 3. Thứ tự triển khai

**Phương án A.** Làm Delay (SD-08) song song đồng hồ, giới hạn lượt và bỏ trận (SD-05 bước 2–3) → thử và làm địa hình bị phá (SD-09) → thêm khung chỉ số và bộ mẫu (SD-10) → định giá lại đạo cụ (SD-07) và nghiệm thu chơi thử 2 → chốt trạng thái (SD-05 bước 6) → PvP bằng mã phòng (SD-06). Nền địa hình cố định hiện tại dùng làm đối chứng. [Kế hoạch đưa vào game](sd-05-demo-data.md#trình-tự-đưa-vào-game)

## 4. SD-08 — Delay và thứ tự lượt

### Phân lượt

- Lượt 1 chọn người có Nhanh nhẹn cao hơn. Bằng nhau thì bốc thăm theo seed trận, mỗi ghế có cơ hội ngang nhau. Đi trước là lợi thế khai cuộc và loạt lượt 1 áp công thức sát thương bình thường (G22). Cả hai bắt đầu với Delay `0`. Lượt sau thuộc người có Delay thấp hơn. Nếu hòa, người vừa được chọn nhường lượt, kể cả khi lượt đó bị Băng bỏ.
- Khi loạt giải quyết xong và trận còn tiếp diễn, cộng `110 + roundi(0,5 × thể_lực_thực_tiêu)` một lần cho người nhả bắn. Dùng chi phí còn hiệu lực lúc nhả. Đạo cụ đã bỏ chọn được hoàn chi phí. Quãng đường, thời gian ngắm, Tấn công và Nhanh nhẹn chưa cộng hoặc trừ Delay sau lượt. Có thể trừ Delay thấp nhất khỏi cả hai giá trị trước khi lưu trạng thái.
- Mỗi lần chọn người đều chiếm một số lượt và lấy gió mới, kể cả lượt bị Băng bỏ hoặc cùng người được chọn liên tiếp. Mẫu mới có thể trùng mức cũ. Gió giữ nguyên từ lúc ngắm đến khi loạt kết thúc. Khi thật sự vào pha ngắm, hồi đầy thể lực theo bộ chỉ số, cấp lại 180 đơn vị đi, tắt Khiên của chính người đó và giảm bộ đếm miễn Băng nếu có.
- Một lần nhả tạo một loạt. +1/+2 thêm 1/2 đợt liên tiếp với cùng góc, lực, gió. x3 tạo ba viên mỗi đợt ở `−6°, 0°, +6°`. Hai viên bên được bù vận tốc tối đa ±17% để rơi cùng điểm với viên giữa, nên ba viên chụm từ khoảng 20° đến 70° và tách dần ngoài khoảng đó. [Quỹ đạo ba tia](../rules/ballistics.md#đạn-ba-tia) Đợi hết các viên của đợt trước rồi mới phóng đợt tiếp theo. Khoảng nghỉ trình diễn không đổi thứ tự mô phỏng.

| Phát bắn từ Delay ngang nhau | Thể lực | Delay cộng | Lượt đối thủ đi liền nếu chỉ bắn thường |
| --- | ---: | ---: | ---: |
| Thường | 0 | 110 | 1 |
| +1 | 70 | 145 | 2 |
| +2 | 130 | 175 | 2 |
| +1 × x3 | 190 | 205 | 2 |
| +2 + Tăng sát thương | 230 | 225 | 3 |

Hệ số `0,5` là mốc chơi thử. Từ cùng thế xuất phát, hệ số `1` cho đối thủ 3 lượt sau +1 × x3 và 4 lượt sau +2 + Tăng sát thương. Thứ tự thực tế còn phụ thuộc Delay đang có và lựa chọn của đối thủ.

### Đồng hồ và kết quả

- **20 giây ngắm** bắt đầu khi người chơi vào `AIM`. Hướng dẫn vẫn để đồng hồ chạy. Căn cứ thời điểm luật nhận lệnh nhả. Nhả trước hạn thì giải hết loạt, đúng hạn hoặc muộn thì hết giờ. `FLIGHT` và lượt Băng bỏ không chạy đồng hồ.
- Bỏ lượt chủ động hoặc hết giờ cộng `110 + roundi(0,5 × chi_phí_kỹ_năng_đã_bật)`. Hủy và hoàn thể lực đạo cụ chưa nhả, giữ Nộ chưa dùng và Khiên đã bật, xóa Tăng sát thương. Chỉ bỏ lượt chủ động nhận 20 Nộ. Hết giờ và bị Băng bỏ không thưởng Nộ.
- **Tối đa 30 lượt** kể cả lượt bị bỏ. Lượt 30 giải xong hoặc bị bỏ rồi mới so phần HP còn lại. So `hp_a × max_hp_b` với `hp_b × max_hp_a` để giữ kết quả chính xác, kể cả khi HUD làm tròn %. Bằng nhau thì hòa. Ưu tiên kết quả KO hoặc rơi đã chốt trong lượt đó.
- Đầu hàng xử thua ngay khi còn trong trận, hủy loạt đang bay nếu có. PvP thử 30 giây nối lại tính từ khi mất kết nối, đồng hồ vẫn chạy. Máy chủ xử theo thứ tự sự kiện đã xác nhận và chỉ công bố một kết quả. Chơi lại tạo một trận mới sau màn kết quả.

### Băng, Khiên và phản hồi lượt

Băng trúng đặt bộ đếm 2. Mỗi khi chọn người đang bị Băng, giảm một, bỏ lượt và đặt Delay của người đó thành `max(delay_hiện_tại + 110, delay_đối_thủ)`. Luật hòa nhường lượt ngay cho đối thủ nếu hai bên bằng nhau. Nếu bộ đếm về 0 thì tan băng. Khi mất HP thật do đạn, mục tiêu vỡ băng ngay và lấy lượt sau theo Delay. Một vụ nổ làm tròn về 0 HP giữ nguyên Băng. Giữ miễn Băng bằng 2 lúc tan, giảm ở mỗi lần mục tiêu thật sự vào `AIM`.

Với Băng + Khiên từ Delay ngang nhau, người bắn có Delay 228. Nếu chỉ cộng 110 cho mỗi lượt Băng bỏ, đối thủ có thể bỏ hai lần rồi ngắm ngay tại 220. Công thức trên bảo đảm đối thủ của người bị Băng nhận được một pha ngắm giữa các lần bỏ. Khiên của mục tiêu giữ qua lượt bị bỏ và vẫn giảm sát thương viên phá băng. Khi chủ Khiên được ngắm, Khiên tắt ngay, kể cả ở lượt liên tiếp của chính họ.

| Từ Delay ngang nhau, P1 bắn trước | Diễn biến |
| --- | --- |
| Băng trượt | L1 tiêu lần Băng. P2 được ngắm ở L2. |
| Băng trúng rồi đạn thường trượt | L2 P2 bỏ → L3 P1 trượt → L4 P2 bỏ và tan → L5 P1 ngắm/bắn thường → L6 P2 ngắm. |
| Băng trúng rồi đạn thường phá băng | L2 P2 bỏ → L3 P1 gây mất HP và phá băng → L4 P2 ngắm. Trúng thẳng 220 HP hoặc 110 nếu P2 đang có Khiên. |

HUD hiển thị đồng hồ 20 giây, số lượt trên 30, người hiện tại và người dự kiến đi tiếp. Hiện tối đa hai lượt dự báo thêm theo giả định hai bên bắn thường. Báo Delay tăng/giảm khi chọn hoặc bỏ đồ. Phân biệt hết giờ, Băng trượt, miễn Băng, bỏ lượt, tan băng và nguyên nhân kết thúc trận.

## 5. SD-09 — Địa hình bị phá

**T2 rồi T1.** Dùng hình học hiện tại trừ hố tròn làm nguyên mẫu hẹp trên Bến Mây. Bản đích dùng mặt nạ ô `2 × 2`, cùng hình học cho đạn, chỗ đứng, Bay, render và minimap. Tâm và bán kính hố quy về lưới theo cùng quy tắc trước khi cập nhật mặt nạ hoặc ghi sự kiện.

- Vũ khí chuẩn có bán kính hố **34** và bán kính sát thương **82**, hai thông số riêng theo vũ khí. Đạn thường khoét tại điểm va chạm. Băng và Bay giữ nguyên địa hình. Vật chắn chặn đường bay, vùng nổ tính theo khoảng cách đến hitbox kể cả qua vật chắn.
- Mỗi vụ nổ là một đơn vị phân xử. Chốt HP của cả hai tại vị trí va chạm → khoét hố → xác định mặt đứng mới hoặc rơi vực của cả hai → kiểm tra kết quả → xử viên tiếp. Nếu hai tia cùng bước, dùng thứ tự tia ổn định theo lúc phóng. Viên sau dò trên hình học đã cập nhật.
- Bến Mây thử sàn phá xuyên. Sân khác có thể khai báo lớp đáy bất hoại. Rơi xuống mặt hợp lệ không mất HP, rơi khỏi đáy đưa HP về 0. Nếu một vụ nổ khiến cả hai về 0 qua sát thương hoặc rơi thì hòa. Chuyển động rơi trên màn hình trình diễn kết quả mà luật đã phân xử.
- Bậc leo thử tối đa **6 px**. Bay dùng chỗ đáp hợp lệ và tìm lùi về phía người bắn theo cùng hình học. Đặt lại bia trả sân Phòng tập về dữ liệu gốc. Bản đồ hiển thị hố và dùng chung các thay đổi với minimap.

## 6. SD-10 — Chỉ số nhân vật

Bản đầu dùng **Tấn công, Phòng thủ, Nhanh nhẹn và HP tối đa**. Sát thương nền của vũ khí chuẩn là **220**. Tấn công nhân `1 + ATK/1000`, Phòng thủ của đối thủ nhân `1.000/(1.000 + DEF)`. HP là trường độc lập. Nhanh nhẹn mở trận và đặt thể lực `240 + floor(AGI/30)`. May mắn, Hộ giáp riêng, chí mạng, trang bị và nâng cấp để sau. [Chi tiết SD-10 và G17–G22](sd-10-stats.md)

Phòng bằng mã dùng **F3**, mặc định **Công bằng** và áp bộ Cân bằng cho cả hai. Chế độ **Chỉ số thật** trong demo lấy từ danh mục bộ mẫu, được công khai trước khi bắt đầu. Chỉ số trận khóa lúc tạo trận. Xếp hạng theo lực chiến đánh giá sau khi có dữ liệu. Mục tiêu 4–6 phát thường trúng thẳng để hạ với các cấu hình thử tương đương. Đo số lượt thực tế của trận có đạo cụ riêng.

## Đề xuất của review, xem lại theo định hướng mới

| Thay đổi | Thiết kế đã duyệt |
| --- | --- |
| Nộ và x3 | Loại trừ nhau theo cả hai thứ tự chọn. Khi nhả hợp lệ, tiêu Nộ đã bật rồi cộng lại 5 Nộ, kể cả trượt. Nộ nhận từ sát thương giữ quy tắc theo HP thực mất của từng viên. |
| +2, Tăng sát thương và giá món | Giữ +2 ở `3 × 0,6` và giữ giá SD-07 trong lượt thử đầu. Định giá lại sau khi có Delay và địa hình bị phá. |
| +1 × x3 | Giữ 594 HP tối đa trong đối chứng. Nếu tổ hợp áp đảo hoặc thường kết thúc trận trước lần đáp trả, thử hệ số x3 là `0,4` riêng khi đi cùng +1, tương ứng 474 HP khi sáu viên cùng trúng. |
| Phá Băng | Vỡ khi mất HP thật. Dùng Delay để bảo đảm mỗi lần bỏ lượt nhường một pha ngắm. Băng/Bay đều tiêu lần khi nhả, kể cả trượt, và không gây HP hay Nộ qua sát thương. |
| Tự trúng | Giữ hệ số gốc của người bắn và Khiên. Sát thương tự gây dừng ở 1 HP, rơi khỏi đáy vẫn đưa HP về 0. |
| Lợi thế đi trước | Chấp nhận lợi thế của người mở trận theo Nhanh nhẹn hoặc bốc thăm khi bằng nhau. Hai người bắt đầu cùng Delay 0 và loạt đầu dùng sát thương bình thường. Đo tỷ lệ thắng của người mở trận theo sân và ghế. [G22](sd-10-stats.md#6-câu-hỏi-bổ-sung) |

## Bảng xác nhận chốt

| Mã | Quyết định cho bản thử |
| --- | --- |
| G1 | A. Lõi local SD-08–10 và cân bằng SD-07 trước khi khóa trạng thái SD-05 và làm SD-06. |
| G2 | D1. Delay cơ bản 110, hệ số 0,5, khởi tạo 0/0. |
| G3 | Delay từ chi phí thể lực và mức cơ bản. Hoãn khoản theo đi, ngắm hoặc Tấn công. |
| G4 | Băng hai lần được chọn, vỡ khi mất HP. Khi bỏ, dùng `max(delay + 110, delay_đối_thủ)`. Phần phá băng đã bị thay bởi [SD-12 GM-5](sd-12-gunny-mechanics.md#gm-5--băng-theo-gunny-thay-q3g4-phần-phá-băng): trúng vùng nổ là vỡ kể cả 0 HP. Delay bỏ lượt dùng gốc theo Nhanh (GM-1). |
| G5 | +5 Nộ mỗi lần nhả, +20 khi bỏ chủ động, loại trừ Nộ và x3. |
| G6 | T2 nguyên mẫu Bến Mây, T1 mặt nạ lưới làm bản đích. |
| G7 | Bến Mây thử phá xuyên sàn, sân có thể khai báo đáy bất hoại. Rơi khỏi đáy thua. |
| G8 | Tách bán kính hố và vùng sát thương theo vũ khí. Mốc 34/82. |
| G9 | Khung chỉ số và ba bộ mẫu. |
| G10 | Chí mạng đã làm ở [SD-12 GM-9](sd-12-gunny-mechanics.md#gm-9--chí-mạng-theo-may-mắn-kiểu-gunny). Xuyên Phòng thủ vẫn hoãn. |
| G11 | F3, mặc định Công bằng. |
| G12 | 4–6 phát thường trúng thẳng trong ca đối chứng. |
| G13 | 20 giây, tối đa 30 lượt, so % HP. |
| G14 | Sàn 1 HP khi tự gây sát thương, rơi vực vẫn tính thua. |
| G15 | +2 giữ hệ số 0,6 mỗi viên. |
| G16 | Giữ giá để lấy đối chứng rồi định giá lại sau SD-08/09. |
| G21 | Hằng số theo mô phỏng. Bản thử giữ ATK `/1000` và DEF `1000/(1000 + DEF)`. [Chi tiết](sd-10-stats.md#6-câu-hỏi-bổ-sung) |
| G22 | Bằng Nhanh nhẹn thì bốc thăm theo seed. Người được chọn hưởng lợi thế đi trước và giữ đủ sát thương của loạt đầu. [Chi tiết](sd-10-stats.md#6-câu-hỏi-bổ-sung) |

Nguồn đối chiếu Gunny và DDTank giữ tại [báo cáo 1v1](../design/gameplay-review-1v1.md#nguồn). Các con số trong kế hoạch là luật và tham số thử của Skyline Duel.
