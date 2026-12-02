# SD-08 đến SD-10: Delay, địa hình bị phá và chỉ số nhân vật

> **Trạng thái: đề xuất, chờ chốt.** Chưa có thay đổi mã. Người dùng định hướng ngày 2026-12-02 rằng chỉ số, Nhanh nhẹn, Delay và địa hình bị phá sẽ có tương tự Gunny. Trang này phân tích, đưa phương án và gom các câu hỏi vào [bảng xác nhận](#bảng-xác-nhận-chốt) để so sánh lại trước khi chốt. Mã task SD-08, SD-09, SD-10 là đề xuất.

Đầu vào: [review gameplay 1v1](../design/gameplay-review-1v1.md) trên commit `1a021a2`. Nguồn Gunny/DDTank ký hiệu [S1]–[S20] dùng chung danh sách [nguồn](../design/gameplay-review-1v1.md#nguồn) của trang đó. **CXM** nghĩa là chưa xác minh được.

## 1. Thông tin cập nhật

### Định hướng mới

| Hệ thống | Trước đây | Định hướng 2026-12-02 |
| --- | --- | --- |
| Thứ tự lượt | Xen kẽ cố định, P1 luôn đi trước | Nhanh nhẹn và Delay như Gunny |
| Địa hình | Cố định, các khối `Rect2` không đổi sau nổ | Bị phá như Gunny |
| Chỉ số nhân vật | Không có. Trang bị xếp sau PvP, ghép trận và xếp hạng | Có chỉ số như Gunny |

### Quyết định cũ bị ảnh hưởng

| Quyết định trong [lộ trình](README.md#đã-chốt) | Ảnh hưởng |
| --- | --- |
| Địa hình cố định cho trận local đầu tiên của SD-05 | Vẫn đúng cho phần đã làm. Trước khi chốt cấu trúc trạng thái, cần chọn giữa làm địa hình bị phá trước hay sau SD-06 ([G1](#bảng-xác-nhận-chốt)) |
| "Trang bị thay đổi chỉ số nên đến sau khi có dữ liệu cân bằng của trận cơ bản" | Khung chỉ số có thể vào sớm với giá trị mặc định. Trang bị và nâng cấp vẫn có thể để sau ([G9](#bảng-xác-nhận-chốt)) |
| Câu hỏi mở: "Cách giảm lợi thế người đi trước" | Delay và Nhanh nhẹn là lời giải chính. Bốc thăm chỉ dùng khi Nhanh nhẹn bằng nhau |

### Đề xuất của review, xem lại theo định hướng mới

| Đề xuất trong review | Đánh giá lại | Lý do |
| --- | --- | --- |
| P1. +2 thành 3 viên × 0,7 | **Bỏ**, giữ 0,6 như Gunny | Khi có hố nổ, lượt bắn sau rơi vào hố hoặc đào xuyên vật chắn, nên +1 và +2 tự khác nhau. Delay cũng làm chi phí thành cái giá về nhịp lượt |
| P2. Nộ không đi cùng x3 | **Giữ** | Gunny PC ghi 3 tia "vô hiệu khi dùng với Tất Sát" [S12]. Chặn đòn 714 |
| P3. Đồng hồ, giới hạn lượt, bỏ trận, sàn 1 HP khi tự gây sát thương | **Giữ** | Không phụ thuộc Delay hay địa hình. Hố nổ còn làm việc bắn sát mặt hay xảy ra hơn |
| P4. Băng không vỡ khi trúng, mục tiêu nhận ×0,7 | **Hoãn** | Delay đổi giá trị của Băng. Làm theo Gunny ("trúng là vỡ") trước, mô phỏng và chơi thử rồi mới quyết |
| P5. Hạ giá Tăng sát thương xuống 75 | **Hoãn** | Định giá lại toàn bộ đạo cụ sau khi có Delay |
| P6. Bốc thăm người đi trước, bù 25 Nộ | **Bỏ** | Nhanh nhẹn quyết định người đi trước, Delay tự bù |
| P7. Ghi rõ luật vùng nổ xuyên địa hình | **Giữ, viết lại** | Có hố nổ thì quy tắc đổi. Ghi lại khi chốt SD-09 |

## 2. Phân tích

### Vấn đề hiện tại và hệ thống Gunny tương ứng

| Vấn đề trong review | Hệ thống Gunny giải quyết | Còn thiếu thông tin |
| --- | --- | --- |
| P1 thắng mọi trận cùng chiến thuật | Nhanh nhẹn quyết định người đi trước. Người đi sau được bù khoảng 275–280 điểm Delay [S2] | Con số bù chỉ có ở diễn đàn (CXM) |
| +1 kèm x3 (190 thể lực) gần như miễn phí | Thể lực tiêu cộng vào Delay. Tổ hợp đắt có thể cho đối thủ 2 lượt liền [S2], [S6] | Hệ số quy đổi thể lực ra Delay (CXM) |
| +2 luôn kém +1 | Địa hình bị phá làm các lượt bắn sau khác lượt đầu | — |
| Tăng sát thương, Khiên khó định giá | Mọi món có giá chung là thể lực, tức Delay | Gunny không có Khiên trong các danh sách chính thức đã đọc |
| Không có chiều sâu tiến trình | Chỉ số Tấn công, Phòng thủ, Nhanh nhẹn, May mắn từ trang bị | Công thức Phòng thủ chính xác (CXM). Hai nguồn cho 1 HP mỗi 7 hoặc mỗi 10 Phòng thủ [S4], [S7] |

### Ảnh hưởng tới kiến trúc

| Lớp | Delay (SD-08) | Địa hình bị phá (SD-09) | Chỉ số (SD-10) |
| --- | --- | --- | --- |
| `battle/match_rules.gd` | Thay `_next_turn` xen kẽ bằng chọn theo Delay. Thêm `delay[2]` và hàm dự báo | Thay va chạm, `_ground_below`, di chuyển và Bay bằng truy vấn mặt nạ địa hình. Thêm hố nổ | Thêm `stats[2]` vào cấu hình trận. Đổi công thức sát thương, HP và thể lực |
| `battle/duel_map.gd` | — | Bản đồ thành ảnh mặt nạ hoặc khối có thể khoét | — |
| HUD | Dải thứ tự lượt, dự báo người đi tiếp, Delay cộng thêm khi chọn đạo cụ | Vẽ hố và cập nhật minimap | Hiển thị chỉ số trong phòng |
| Mạng (SD-06) | `delay` vào trạng thái. Máy chủ quyết định lượt | Đồng bộ danh sách hố, phát lại khi kết nối lại | Máy chủ giữ chỉ số, máy khách không gửi |
| Kiểm thử | Thứ tự lượt tất định theo seed | Hash mặt nạ giống nhau khi phát lại cùng chuỗi hố | Chỉ số mặc định cho đúng số hiện tại |

Cả ba hệ thống đều thêm trường vào cấu trúc trạng thái của SD-05 bước 6, nên quyết định trước SD-06 rẻ hơn nhiều so với sửa sau khi đã có hợp đồng mạng.

## 3. Thứ tự triển khai

| Phương án | Trình tự | Ưu | Nhược |
| --- | --- | --- | --- |
| **A** (khuyến nghị) | SD-08 Delay → SD-09 Địa hình → SD-10 khung chỉ số → định giá lại SD-07 → SD-05 bước 6 → SD-06 | Hợp đồng mạng chốt một lần. Chơi thử 2 đã có nhịp lượt thật | PvP đến muộn nhất. SD-09 là phần nặng nhất |
| B | SD-08 Delay → SD-05 bước 6 → SD-06 → SD-09 → SD-10 | PvP sớm hơn. Delay chỉ đụng lớp luật | Sau SD-06 phải sửa hợp đồng mạng để thêm hố và chỉ số, kèm kết nối lại |
| C | SD-05 bước 6 → SD-06 → SD-08 → SD-09 → SD-10 | PvP sớm nhất | Cân bằng và trạng thái đều phải làm lại. Dữ liệu chơi thử 3 không dùng được cho bản cuối |

SD-05 bước 2–3 (đồng hồ, giới hạn lượt, bỏ trận) làm song song được với SD-08, vì đồng hồ chỉ đo thời gian trong lượt.

## 4. SD-08 — Delay và thứ tự lượt

### Phương án

| | Mô tả | Ưu | Nhược |
| --- | --- | --- | --- |
| **D1** (khuyến nghị) | Delay đầy đủ: lượt kế thuộc về người có Delay thấp hơn | Giống Gunny. Tự định giá đạo cụ, tự bù người đi sau | Khó đọc nếu HUD không dự báo. Phải tinh chỉnh hệ số |
| D2 | Giữ xen kẽ, thêm bù cố định cho người đi sau | Đơn giản | Trái định hướng. Đạo cụ đắt vẫn không có giá về nhịp |

### Luật đề xuất cho D1

Các số là tham số thử, sẽ chỉnh bằng mô phỏng sau khi chốt cấu trúc.

1. Mỗi người có `delay` (số nguyên). Sau mỗi lượt, cộng cho người vừa đi: `SHOT_DELAY + k × thể_lực_đã_tiêu (+ các khoản tùy chọn)`. Đề xuất `SHOT_DELAY = 110` theo diễn đàn Gunny [S2] và `k = 1` [S6].
2. Lượt kế thuộc về người có `delay` thấp hơn. Nếu bằng nhau, người vừa đi phải nhường. Sau mỗi lượt, trừ cả hai đi giá trị nhỏ nhất để số luôn gọn.
3. **Đầu trận:** Nhanh nhẹn cao hơn đi trước. Bằng nhau thì bốc thăm theo seed trận. Người đi sau bắt đầu với Delay thấp hơn một khoản `SECOND_OFFSET` (diễn đàn Gunny cho khoảng 275 [S2], CXM). Phương án đơn giản: bằng 0 và để luật hòa xử lý.
4. **Khoản tùy chọn** ([G3](#bảng-xác-nhận-chốt)): quãng đường đi (nguồn mâu thuẫn [S2], [S5]); thời gian dùng trong lượt, vì diễn đàn [S3] cho rằng bắn chậm làm mất lượt; Tấn công làm tăng Delay [S4], [S7], nối với SD-10.
5. **Băng:** khi người bị băng tới lượt, họ bị bỏ, bớt 1 lượt băng và cộng `SKIP_DELAY` (đề xuất 110) để lượt chuyển sang đối thủ.
6. **Bỏ lượt chủ động** (tùy chọn, [G5](#bảng-xác-nhận-chốt)): không bắn, cộng `SKIP_DELAY` và nhận Nộ. DDTank cho +20 [S4].
7. **Nộ:** thêm Nộ cho mỗi phát bắn, DDTank cho +10 mỗi phát [S4]. Thang Nộ của Skyline là 100, nên đề xuất +5 mỗi lượt có bắn.
8. **Đếm lượt:** `turn` tăng ở mỗi lượt có người hành động hoặc bị bỏ, như hiện tại. Giới hạn lượt của SD-05 đếm theo `turn`.

### Ví dụ với tham số đề xuất

`SHOT_DELAY = 110`, `k = 1`, hai bên cùng Nhanh nhẹn, `SECOND_OFFSET = 0`. Bảng giữ số cộng dồn, chưa trừ giá trị nhỏ nhất, cho dễ theo dõi.

| Bước | P1 làm | Delay P1 / P2 | Người đi tiếp |
| --- | --- | --- | --- |
| Đầu trận | — | 0 / 0 | P1 (bốc thăm) |
| 1 | Phát thường | 110 / 0 | P2 |
| 2 | P2 phát thường | 110 / 110 → hòa, P2 vừa đi | P1 |
| 3 | +1 kèm x3 (190 thể lực) | 410 / 110 | P2 |
| 4 | P2 phát thường | 410 / 220 | P2 |
| 5 | P2 phát thường | 410 / 330 | P2 |
| 6 | P2 phát thường | 410 / 440 | P1 |

Một loạt +1 kèm x3 (594 nếu trúng đủ) đổi lấy 3 phát liền của đối thủ. Với `k = 0,5` thì đổi lấy 2 phát. Đây là núm chỉnh chính ([G2](#bảng-xác-nhận-chốt)), cần mô phỏng trước khi chốt.

### HUD

Bắt buộc có, làm qua skill `ui-flow`:

- Dải thứ tự 3–4 lượt tới.
- Khi chọn đạo cụ, hiện "+X Delay" và dự báo người đi tiếp.

Không có dự báo này thì người chơi không hiểu vì sao đối thủ được đi liền.

### Tiêu chí nghiệm thu

- Cùng seed và cùng chuỗi lệnh cho cùng thứ tự lượt.
- Hai bên chỉ bắn thường thì xen kẽ. Nhanh nhẹn cao hơn đi trước, bằng nhau thì theo seed.
- Tổ hợp đắt cho đối thủ đi liền đúng số lượt theo công thức.
- Băng bỏ đúng 2 lần được chọn và cộng `SKIP_DELAY`.
- Lượt bị bỏ và lượt bỏ chủ động đều tính vào giới hạn lượt.
- `delay` có trong cấu trúc trạng thái.
- HUD dự báo đúng người đi tiếp khi chọn và bỏ chọn đạo cụ. Smoke test và render 960×540 / 640×360 đạt.

## 5. SD-09 — Địa hình bị phá

### Cách biểu diễn

| | Mô tả | Ưu | Nhược |
| --- | --- | --- | --- |
| **T1** (khuyến nghị cho bản đích) | Mặt nạ lưới số nguyên, ví dụ ô 2×2 px (480×270 ô). Bản đồ vẽ bằng ảnh PNG mặt nạ | Giống Gunny. Bản đồ vẽ tự do. Toán số nguyên nên tất định. Hố tròn dễ khoét | Phải viết va chạm theo đoạn bay, tìm mặt đứng và leo dốc trên lưới. Cập nhật texture khi nổ |
| T2 | Khối `Rect2` hiện có trừ đi các hình tròn hố | Đổi ít mã nhất, làm nhanh trên hai sân hiện có | Bản đồ vẫn chỉ là hình chữ nhật. Chi phí tăng theo số hố. Số thực có nguy cơ lệch giữa các nền tảng |
| T3 | Đa giác, cắt bằng `Geometry2D.clip_polygons` | Biên mượt, dữ liệu gọn | Số thực khó tất định giữa máy chủ và web. Nhiều ca biên |

Khuyến nghị: dựng nguyên mẫu **T2** trên Bến Mây để thử cảm giác, rồi làm **T1** làm bản chính. Nếu muốn tiết kiệm, đi thẳng T1 ([G6](#bảng-xác-nhận-chốt)).

### Luật cần chốt

| Luật | Đề xuất | Ghi chú |
| --- | --- | --- |
| Bán kính hố | Tách khỏi bán kính sát thương. Ví dụ hố 34, sát thương 82. Mỗi vũ khí có bán kính riêng | Lộ trình đã có "một vũ khí khoét địa hình rộng" |
| Sàn có phá được không | Phá được, chừa lớp đáy không phá ở vài bản đồ | Hai sân hiện có sàn kín, nên thêm hố là đổi cách chơi |
| Rơi | Mất mặt đỡ thì rơi tới mặt kế bên dưới, không mất máu | — |
| Rơi khỏi đáy màn | Thua ngay (HP về 0) | Gunny có cơ chế rơi vực, chưa có nguồn chính thức (CXM) |
| Leo dốc | Đi được nếu bậc cao không quá 6 px mỗi bước | — |
| Bay | Tìm chỗ đáp theo mặt nạ, giữ thuật toán lùi về phía người bắn | — |
| Sát thương xuyên địa hình | Giữ không xét vật cản. Hố tự mở đường | Ghi vào luật thay cho P7 |
| Đồng bộ | Danh sách hố có thứ tự `(tâm, bán kính)`. Kết nối lại thì phát lại danh sách | Không gửi ảnh |
| Phòng tập | Nút đặt lại bia cũng đặt lại địa hình | — |

### Tiêu chí nghiệm thu

- Hố tạo đúng tâm và bán kính.
- Phát sau va chạm theo địa hình đã khoét.
- Nhân vật rơi khi mất chỗ đứng. Rơi khỏi đáy thì thua, kể cả khi cả hai cùng rơi trong một lượt (hòa).
- Phát lại cùng chuỗi hố cho cùng hash mặt nạ.
- Minimap và ảnh nền hiện hố.
- Trên bản web, một vụ nổ cập nhật trong một khung hình.
- Smoke test và render hai kích thước đạt.

## 6. SD-10 — Chỉ số nhân vật

Phân tích chi tiết cơ chế từng chỉ số, công thức và luồng xử lý: [SD-10 chỉ số nhân vật](sd-10-stats.md).

### Chỉ số và công thức

| Chỉ số | Tác dụng đề xuất | Tham chiếu |
| --- | --- | --- |
| Tấn công | `× (1 + Tấn công / 1000)` lên sát thương. Tùy chọn: tăng Delay | DDTank [S4] |
| Phòng thủ | Giảm sát thương nhận: `× K / (K + Phòng thủ)`. Có thể cộng HP | Công thức Gunny (CXM) |
| Nhanh nhẹn | `thể lực = 240 + floor(Nhanh nhẹn / 30)`. Quyết định người đi trước | [S3], [S4], [S6] |
| May mắn | Tỷ lệ chí mạng theo RNG có seed | Gunny có, công thức CXM. Đề xuất hoãn vì thêm độ ngẫu nhiên |
| HP | 1000 gốc, cộng từ trang bị hoặc Phòng thủ | [S4], [S7] mâu thuẫn |

Công thức đề xuất: `sát thương = roundi(220 × hệ_số_viên × suy_giảm × (1 + ATK/1000) × [Tăng sát thương | Nộ] × K/(K + DEF) × [Khiên])`

Với chỉ số mặc định (ATK = 0, DEF = 0, AGI = 0), mọi số trong review giữ nguyên.

### Công bằng trong PvP 1v1

| | Mô tả | Ưu | Nhược |
| --- | --- | --- | --- |
| F1 | Luôn dùng chỉ số thật, ghép trận theo lực chiến | Giống Gunny, có động lực nâng cấp | Cần đủ người online. Phòng bằng mã giữa hai người chênh đồ sẽ lệch |
| F2 | Luôn quy chỉ số về chuẩn | Thắng nhờ kỹ năng | Chỉ số mất ý nghĩa trong PvP |
| **F3** (khuyến nghị) | Phòng bằng mã có công tắc "Chỉ số thật / Công bằng", mặc định Công bằng. Xếp hạng sau này dùng F1 | Linh hoạt, dùng được ngay khi chưa có ghép trận | Hai chế độ phải cân bằng riêng |

### Mục tiêu cân bằng

- Hai người cùng lực chiến hạ nhau trong 4–6 phát trúng thẳng. Hiện là 5.
- Chênh lực chiến 20% thì người yếu vẫn thắng được nếu bắn chính xác hơn. Đo bằng mô phỏng và chơi thử.

### Phạm vi SD-10

- Khung chỉ số trong cấu hình trận.
- 3 bộ chỉ số mẫu để thử: cân bằng, công, nhanh.
- Hiển thị trong phòng.
- Không làm trang bị, cửa hàng hay nâng cấp. Phần đó thành task riêng sau SD-06 ([G9](#bảng-xác-nhận-chốt)).

### Tiêu chí nghiệm thu

- Chỉ số mặc định tái hiện đúng mọi số trong review. Hai bộ kiểm thử hiện có đạt không cần sửa số.
- Mỗi chỉ số có ca kiểm thử công thức riêng.
- Nhanh nhẹn đổi đúng ngân sách thể lực và người đi trước.
- Chỉ số nằm trong cấu hình trận và máy chủ quyết định.

## 7. Ảnh hưởng tới các hạng mục hiện có

| Hạng mục | Thay đổi |
| --- | --- |
| SD-05 | Bước 2–3 (đồng hồ, giới hạn lượt, bỏ trận) làm song song SD-08. Bước 5 (thử khoét địa hình) thay bằng SD-09. Bước 6 thêm `delay`, danh sách hố, `stats` |
| SD-07 | Định giá lại sau SD-08. Mốc tham chiếu DDTank: +1/+2/x3 cùng 110, Băng/Bay 150 [S4]. Thêm luật Nộ không đi cùng x3. Băng chờ [G4](#bảng-xác-nhận-chốt) |
| SD-06 | Trạng thái và lệnh thêm Delay, hố, chỉ số. Thêm lệnh bỏ lượt chủ động nếu chốt G5 |
| SD-04 | Phòng tập đặt lại địa hình cùng bia. Có thể chọn bộ chỉ số mẫu để thử |
| Mốc chơi thử 2 | Thêm log: Delay mỗi lượt, số lần được đi liền, Nhanh nhẹn của người đi trước, số hố và số lần rơi |

## 8. Bảng xác nhận chốt

Ghi lựa chọn vào cột **Chốt**. Câu nào cần thêm dữ liệu thì ghi "mô phỏng trước". Có thể chạy mô phỏng lớp luật cho G2 và G4 trước khi chốt.

| Mã | Câu hỏi | Phương án | Khuyến nghị | Chốt |
| --- | --- | --- | --- | --- |
| G1 | Thứ tự triển khai | A / B / C ([mục 3](#3-thứ-tự-triển-khai)) | A | |
| G2 | Công thức Delay | `SHOT_DELAY` (110?) và `k` (0,5 / 1) | 110 và chọn `k` bằng mô phỏng | |
| G3 | Khoản cộng Delay tùy chọn | Quãng đường đi / thời gian dùng / Tấn công / không có | Bắt đầu không có, thêm từng khoản khi có dữ liệu | |
| G4 | Băng | Như Gunny ("trúng là vỡ") / không vỡ, mục tiêu nhận ×0,7 | Như Gunny, đo lại sau SD-08 | |
| G5 | Nộ | +5 mỗi phát bắn / bỏ lượt chủ động +20 / Nộ không đi cùng x3 | Cả ba | |
| G6 | Biểu diễn địa hình | T1 / T2 trước rồi T1 / T3 | T2 làm nguyên mẫu rồi T1 | |
| G7 | Sàn và rơi khỏi đáy | Sàn phá được hay không / rơi khỏi đáy thua hay không | Phá được, có lớp đáy tùy bản đồ, rơi khỏi đáy thua | |
| G8 | Bán kính hố | Chung với bán kính sát thương / tách theo vũ khí | Tách theo vũ khí | |
| G9 | Phạm vi chỉ số trước SD-06 | Chỉ khung và bộ mẫu / kèm trang bị | Chỉ khung và bộ mẫu | |
| G10 | Danh sách chỉ số | Có May mắn (chí mạng) hay không | Hoãn May mắn | |
| G11 | Công bằng PvP | F1 / F2 / F3 | F3 | |
| G12 | Số phát để hạ nhau khi cùng lực chiến | 4–6 / khác | 4–6 | |
| G13 | Đồng hồ và giới hạn lượt | 20 giây rồi rút về 10–15 / 30 lượt rồi phân xử theo % HP hoặc hiệp sinh tử | 20 giây, 30 lượt, % HP | |
| G14 | Tự gây sát thương | Sàn 1 HP / chết được | Sàn 1 HP (DDTank [S20], CXM) | |
| G15 | Hệ số +2 | Giữ 0,6 / 0,7 | Giữ 0,6 | |
| G16 | Giá đạo cụ | Định giá lại sau SD-08 theo mốc DDTank / giữ giá hiện tại | Định giá lại | |

Sau khi chốt: chuyển các dòng đã chốt vào [lộ trình](README.md#đã-chốt), cập nhật [tiến độ](../STATUS.md) và tách SD-08, SD-09, SD-10 thành trang kế hoạch riêng nếu cần.

## 9. Rủi ro

- **SD-09 nặng nhất.** Va chạm theo lưới, leo dốc, rơi và tính tất định trên web. Nguyên mẫu T2 giúp kiểm tra cảm giác trước khi đầu tư T1.
- **Delay khó đọc.** HUD dự báo là điều kiện bắt buộc. Thiếu nó, chơi thử sẽ báo "đối thủ được đi liền vô lý".
- **Chỉ số làm lệch trận 1v1.** F3 mặc định Công bằng để giữ trải nghiệm kỹ năng khi chưa có ghép trận.
- **Số tham chiếu chưa chắc.** Phần lớn hệ số Gunny lấy từ diễn đàn. Mọi tham số ở đây cần mô phỏng và chơi thử, không coi là bản sao Gunny.
