# SD-07 — Đạo cụ trận

> **Trạng thái: đã chốt 2026-12-02, đã triển khai giai đoạn 1–5 trên nhánh `sd-07/dao-cu-tran`.** Luật đang chạy ghi ở [máu, thể lực, kỹ năng và đạo cụ](../rules/health-and-skills.md). Còn giai đoạn 6 (chơi thử, cân bằng) và các ca liên quan đồng hồ của SD-05.

Mục tiêu: thêm các lựa chọn chiến thuật trong lượt theo cấu trúc đạo cụ của game pháo kích, gồm bắn thêm phát (**+1**, **+2**), đạn tỏa (**x3**), **Băng**, **Bay**, và nối với thanh **Nộ** đã có. Lớp luật vẫn tất định, độc lập giao diện, để máy chủ SD-06 tái hiện đúng.

> **Đã làm 2026-12-15 (chưa commit):** bỏ hoàn tác, dùng đạo cụ và Pow là chốt ngay, khóa món chồng chéo theo DDTank41. [Kế hoạch và quyết định](sd-07-item-use-immediate.md)

Phần luật đang chạy hoàn tất giai đoạn 1–5. Phần điều chỉnh dưới đây làm cùng [SD-05](sd-05-full-turn.md) và [SD-08](sd-08-gunny-core-systems.md), lấy dữ liệu địa hình SD-09 trước khi định giá lại và khóa dữ liệu ở SD-05 bước 6.

## Cập nhật đã duyệt cho bản demo

- Bay: sau khi duyệt tư thế cầm và bản chạy, nhân vật dùng động tác ném máy bay giấy; đạn bay có vệt bong bóng, giảm chuyển động ẩn vệt. Tia dịch chuyển vẫn do kết quả luật quyết định.
- Giữ chi phí hiện hành làm đối chứng và giữ +2 ở 3 viên × 0,6. Thể lực thực tiêu cộng Delay. Bỏ chọn trước khi nhả hoàn chi phí.
- Khóa Nộ với x3 ở cả hai thứ tự chọn. Nộ cộng 5 sau lần nhả hợp lệ và 20 khi bỏ lượt chủ động. Lượt hết giờ hoặc bị Băng bỏ không thưởng Nộ.
- Băng vẫn vỡ khi HP thực mất lớn hơn 0. Lượt Băng bỏ dùng quy tắc nhường lượt của SD-08. Khiên giữ đến lần chủ nhân thật sự được ngắm. Băng và Bay tiêu lần kể cả trượt.
- Sàn 1 HP áp cho sát thương tự gây. Rơi vực vẫn có thể hạ người bắn. Địa hình cập nhật giữa các viên và đợt phóng. SD-09 kiểm tra cả hai người về 0 trong một vụ nổ qua sát thương hoặc rơi.
- Thêm các ca mới vào giai đoạn 6 sau khi nối luật. Bảng và quy trình phía dưới giữ mốc đã triển khai để đối chiếu. [Thiết kế đã duyệt](sd-08-gunny-core-systems.md#đề-xuất-của-review-xem-lại-theo-định-hướng-mới) · [Dữ liệu chơi thử](sd-05-demo-data.md#dữ-liệu-cần-thu-trong-mốc-chơi-thử-2)

## Tham chiếu

Đối chiếu trang đạo cụ Gunny PC và Gunny Mobi (đọc 2026-12-02). Chỉ lấy cấu trúc cơ chế; tên hiển thị, biểu tượng và số liệu là của Skyline Duel.

| Cơ chế | Nguồn ghi | Áp dụng ở đây |
| --- | --- | --- |
| +1 | "Thêm 1 lần tấn công, sát thương giảm 10%" | 2 lượt bắn, mỗi viên 90% |
| +2 | "Thêm 2 lần tấn công, sát thương giảm 40%" | 3 lượt bắn, mỗi viên 60% |
| x3 | "Phát ra 3 nhánh, sát thương giảm 50%". Bản Mobi: dùng kèm được Bắn 2 lần | 3 tia, mỗi tia 50%, kết hợp được với +1/+2 |
| Băng | "Không thể tấn công và di chuyển trong 2 lượt. Nếu mục tiêu bị bắn trúng, hiệu quả sẽ mất" | Giữ nguyên ý, thông số ở [Băng](#băng) |
| Bay | Máy bay giấy, tới điểm đáp, "không chịu giới hạn góc độ vũ khí" | Đạn không sát thương, góc 0–90° |
| Nộ | Pow theo vũ khí; đạo cụ Kích nộ +50% Nộ | Giữ Nộ ×1,2 hiện có; Kích nộ là món hỗ trợ tùy chọn |
| Phân loại | Đạo cụ chiến đấu luôn có; đạo cụ hỗ trợ chọn trước trận, tối đa 2–3 món, dùng xong mất | Như cột trái, xem [Đạo cụ hỗ trợ](#đạo-cụ-hỗ-trợ) |

Nguồn không nói rõ: "giảm X%" tính cho từng viên hay tổng (ở đây hiểu **từng viên**), thể lực tối đa mỗi lượt, góc tỏa x3, sát thương lên mục tiêu đang bị băng.

[Gunny PC · Hướng dẫn đạo cụ](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/dao-cu.html) · [Gunny PC · Giới thiệu đạo cụ](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/dao-cu-99.html) · [Gunny Mobi · Đạo cụ](https://gunnymobi.vn/bai-viet/huong-dan/dao-cu.html)

## Đã chốt

Người dùng đồng ý toàn bộ phương án đề xuất ngày 2026-12-02 và yêu cầu lấy mốc máu, thể lực theo Gunny. Thang số vì vậy đổi từ bản nháp (400 HP, 100 thể lực) sang thang dưới đây, giữ nguyên tỷ lệ đã duyệt.

| # | Quyết định | Đã chốt | Ghi chú |
| --- | --- | --- | --- |
| Q1 | Thang máu và sát thương | **1000 HP, trúng thẳng 220** (22% HP) | Nguồn chính thức không nêu máu gốc; Gunny dùng thang hàng nghìn (Tu luyện cấp 55 cộng 1095 máu). |
| Q2 | Thể lực | **Đầy 240 mỗi lượt** | 240 là thể lực gốc khi tạo nhân vật theo blog cộng đồng Gunny. Chi phí Băng, Bay 150 theo Gunny Mobi. Các món khác nhân tỷ lệ từ bản nháp. |
| Q3 | Băng trong 1v1 | **Bỏ 2 lượt, vỡ khi bị trúng sát thương** | Kèm miễn nhiễm sau khi tan. Đã bị thay bởi [SD-12 GM-5](sd-12-gunny-mechanics.md#gm-5--băng-theo-gunny-thay-q3g4-phần-phá-băng): trúng vùng nổ là vỡ kể cả 0 HP, bỏ miễn nhiễm. |
| Q4 | Đạo cụ hỗ trợ | **Mỗi người 1 Băng mỗi trận và tối đa 1 lần Bay sẵn dùng. Bay hồi sau 2 lượt trận.** | Màn chọn tối đa 2 món khi có món thứ 3. |
| Q5 | +2 với x3 | **Luật cho phép, ngân sách chưa đủ** (250 > 240) | |
| Q6 | Mốc chơi thử 2 | **Chơi cả hai chế độ** bật và tắt đạo cụ | |
| Q7 | Bóng bay thưởng đạo cụ (2026-12-14) | **Giọt tím đứng yên, không hết hạn như Gunny gốc; sinh 35% đầu lượt khi lượt trước có sát thương, tối đa 1; thưởng 1 lượt miễn thể lực của +1/+2/×3/+20%/+30%; bỏ bóng trang trí Cầu Vồng** | Cơ chế và hoạt ảnh ở [bóng bay thưởng](../design/bong-bay-thuong-dao-cu.md). Cổng B duyệt 2026-12-14, đã tích hợp luật, hình và HUD; chờ chơi thử tỉ lệ. [Luật](../rules/health-and-skills.md#bóng-thưởng-sd-07-q7) |

Nguồn thể lực và máu: [Kỹ năng tính turn theo thể lực](http://kynanggame.blogspot.com/2014/08/gunny-ky-nang-tinh-turn-theo-the-luc.html) · [Thuộc tính cơ bản Gunny PC](https://gamecuoi.com/pc-console/cach-toi-uu-thuoc-tinh-co-ban-de-the-hien-tinh-ca-nhan-trong-gunny-pc.html) · [Tu luyện, VNG](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/tu-luyen-dau-tu-hop-ly-ket-qua-vuot-troi.html). Thể lực 240 chỉ có ở nguồn cộng đồng; chi phí của +1, +2, x3 và tăng sát thương không có trong các nguồn đã đọc.

## Luật

Chi tiết đang chạy ở [máu, thể lực, kỹ năng và đạo cụ](../rules/health-and-skills.md#đạo-cụ). Tóm tắt chi phí trên ngân sách 240: Tăng sát thương 100, Khiên 85, +1 70, +2 130, x3 120, Băng 150, Bay 150.

Sát thương tối đa lý thuyết khi trúng thẳng (220 mỗi phát thường) để soát cân bằng:

| Tổ hợp | Thể lực | Viên | Mỗi viên | Tối đa | % của 1000 HP |
| --- | --- | --- | --- | --- | --- |
| Thường | 0 | 1 | 220 | 220 | 22% |
| +1 | 70 | 2 | 198 | 396 | 40% |
| +2 | 130 | 3 | 132 | 396 | 40% |
| x3 | 120 | 3 | 110 | 330 | 33% |
| +1 + x3 | 190 | 6 | 99 | 594 | 59% |
| +2 + Tăng sát thương | 230 | 3 | 172 | 516 | 52% |

Mô phỏng ở Bến Mây, gió 0, 45° / 70%: +1 và +2 đều gây 396, x3 gây 330 vì ba tia cùng chạm đầu nhân vật. Bay đáp sát cạnh đối thủ khi đạn trúng thẳng, hoặc trên đỉnh tháp nếu đạn rơi trúng đỉnh.

## Cấu trúc trạng thái thêm vào

Các trường sau vào cấu trúc trạng thái ở SD-05 bước 6:

| Trường | Kiểu | Ý nghĩa |
| --- | --- | --- |
| `extra_shots`, `spread`, `ammo` | int, bool, `Ammo` | Lựa chọn của phát đang ngắm; reset khi loạt kết thúc hoặc đổi lượt |
| `flights` | mảng `{position, velocity, scale, ammo}` | Các viên đang bay |
| `rounds_left` | int | Số lượt bắn còn chờ trong loạt |
| `_volley_angle`, `_volley_power`, `_volley_scale`, `_volley_ammo` | nội bộ | Thông số dùng lại cho lượt bắn kế; máy chủ SD-06 cần lưu cùng trạng thái nếu cho kết nối lại giữa loạt |
| `frozen` | `PackedInt32Array[2]` | Số lượt còn bị băng |
| `freeze_immune` | `PackedInt32Array[2]` | Miễn nhiễm băng |
| `item_charges` | `[Dictionary, Dictionary]` | Số lần còn lại theo món hỗ trợ, khóa là `Item` |
| `teleport_ready_turn` | `PackedInt32Array[2]` | Lượt trận mỗi ghế được dùng Bay lại. Cập nhật khi nhả phát Bay, kể cả trượt. |
| `events` | mảng | Hiện có `launch`, `blast`, `freeze`, `thaw`, `teleport`, `skip_turn`. Kết thúc loạt xác định qua pha. SD-06 dùng [mô hình sự kiện đã lên kế hoạch](sd-05-demo-data.md#mô-hình-dữ-liệu). |

`projectile`, `impact`, `has_impact` giữ làm thuộc tính đọc (viên đầu tiên, vụ nổ gần nhất) để code cũ và smoke test chạy qua giai đoạn chuyển đổi.

Lệnh mạng cho SD-06: `toggle_item(item)`, `use_skill(skill)`, `toggle_rage()`, `fire(angle, power)`. Máy chủ kiểm tra ngân sách, ma trận kết hợp và số lần còn lại.

## Triển khai

Nhánh `sd-07/dao-cu-tran` tách từ `sd-05/dia-hinh-co-dinh` ở `24c9152`, trước khi SD-05 làm đồng hồ và giới hạn lượt. Khi SD-05 thêm đồng hồ, gộp nhánh này và bổ sung các ca: lượt bị bỏ vì Băng không chạy đồng hồ, hết giờ không cắt loạt đang bay.

### Giai đoạn 1 — Cân lại thang máu và thể lực · Xong

- `battle/match_rules.gd`: tách hằng `BASE_DAMAGE`; áp Q1; đổi `RAGE_PER_HP_LOST` thành `RAGE_HP_PER_POINT`; áp Q2 (đặt `stamina[active] = MAX_STAMINA` ở `_next_turn`).
- `ui/match_hud.gd`: nhãn máu theo `MAX_HP`; chú thích thể lực "mỗi lượt".
- `tests/ui_smoke.gd`: thay các số cứng (`40`, `28`, …) bằng giá trị tính từ hằng.
- Ghi luật mới vào [máu, thể lực và kỹ năng](../rules/health-and-skills.md).

Nghiệm thu: smoke test đạt; một phát trúng thẳng ≈ 22% HP; thể lực đầy khi nhận lượt; render 960×540 và 640×360 đọc được thanh máu.

### Giai đoạn 2 — Lõi bắn nhiều viên, +1 / +2 / x3 · Xong

- `match_rules.gd`:
  - Thêm `enum Item`, `enum Ammo`, `toggle_item()`, `can_toggle_item()`, `item_selected()`, `charges_left()`. Chọn món trừ thể lực ngay, bỏ chọn hoàn lại. *Từ 2026-12-15 thay bằng `use_item()`/`can_use_item()`/`item_used()`, dùng là chốt, không hoàn ([kế hoạch](sd-07-item-use-immediate.md)).*
  - `fire()` trừ số lần dùng, tạo lượt bắn đầu qua `_launch_round()`.
  - `advance_shot()` bước mọi `flights`. Viên va chạm gọi `_apply_blast(point, scale, ammo)`; viên ra sân thì bỏ. Hết `flights` và còn `rounds_left` thì phóng lượt kế; hết cả hai thì `_end_volley()`.
  - `_end_volley()` reset Tăng sát thương, Nộ, lựa chọn đạo cụ, rồi phân xử hoặc `_next_turn()`.
  - Tách sát thương khỏi `_resolve_hit` sang `_apply_blast`; dừng loạt khi có người về 0 HP.
- `battle/arena.gd`: vẽ nhiều viên và đường bay, thêm khoảng nghỉ 0,2 giây giữa các lượt bắn (chỉ trình diễn), phản hồi va chạm cho từng vụ nổ, đọc `events`. Phím tắt tạm thời cho +1/+2/x3 để test trước khi có HUD.
- Bóng mờ đường bay phòng tập lưu đường của tia giữa ở lượt bắn đầu.

Nghiệm thu: các ca kiểm thử của giai đoạn đạt; một phát thường cho kết quả giống hệt trước refactor (cùng seed, cùng góc lực); phòng tập bật kỹ năng dùng được +1/x3.

### Giai đoạn 3 — Bay · Xong

- `match_rules.gd`: tách `_ground_below()`; `_teleport_to(point)` theo thuật toán ở [Bay](#bay); góc 0–90° khi `ammo == TELEPORT`.
- `arena.gd`: vẽ đạn máy bay giấy; hiệu ứng biến mất và xuất hiện; thanh góc HUD mở rộng khoảng.

Nghiệm thu: đáp trên bục, sát vách, gần đối thủ và ra ngoài sân đều đúng luật; nòng, vùng trúng và minimap theo vị trí mới.

### Giai đoạn 4 — Băng · Xong phần luật, chờ ca đồng hồ của SD-05

- `match_rules.gd`: `frozen`, `freeze_immune`; bỏ lượt trong `_next_turn()`; phá băng trong `_apply_blast()`; tương tác với đồng hồ và giới hạn lượt.
- `battle/arena.gd` vẽ lớp băng phủ nhân vật và hiển thị thông báo bỏ lượt.

Nghiệm thu: mục tiêu bỏ đúng 2 lượt; bị trúng thì mất máu rồi tan; miễn nhiễm chặn Băng liền kề; lượt bị bỏ đếm vào giới hạn lượt; hết giờ không cắt loạt đang bay.

### Giai đoạn 5 — HUD đạo cụ · Xong

Task giao diện: chạy skill `ui-flow` trước khi sửa.

- `ui/match_hud.gd`: hàng ô đạo cụ (+1, +2, x3, Băng, Bay) có số thể lực, số lần còn lại, trạng thái chọn, khóa, không đủ thể lực. Thanh thể lực hiển thị phần sẽ tiêu khi đang chọn. Phím tắt: 1 Tăng sát thương, 2 Khiên, 3 +1, 4 +2, 5 x3, 6 Băng, 7 Bay, Q Nộ.
- Tooltip theo ma trận kết hợp; ô bị loại trừ hiện rõ lý do.
- Phòng tập: ẩn Băng/Bay.

Nghiệm thu: smoke test bấm từng ô bằng chuột và phím; không chồng nút ở 960×540 và 640×360; render Xvfb đã xem.

### Giai đoạn 6 — Cân bằng và chơi thử

- Chạy chơi thử theo Q6 với nút **Đạo cụ trận** trước khi vào 1v1. Ghi thời lượng trận, tần suất từng món, tỷ lệ thắng người đi trước. [Luồng sảnh và trận](../design/gunny-ux-review.md)
- Chỉnh thông số trong bảng thể lực và hệ số, ghi kết quả vào [bàn giao](../STATUS.md#bàn-giao).

## Kiểm thử

Thêm `tests/match_rules_items.gd` chạy headless, cố định seed, chỉ dùng lớp luật:

```
godot --headless --path . --script res://tests/match_rules_items.gd
```

| Nhóm | Ca |
| --- | --- |
| Ngân sách | Chọn vượt 240 bị từ chối; hủy hoàn thể lực; tiêu khi bắn; thể lực đầy khi nhận lượt |
| Kết hợp | Từ chối +1 cùng +2, Băng cùng x3, Bay cùng Nộ, Tăng sát thương cùng Nộ; chấp nhận +1 cùng x3 |
| +1 / +2 | Số vụ nổ đúng, xảy ra tuần tự, mỗi viên đúng hệ số, cùng gió; lượt chỉ đổi khi loạt xong |
| x3 | Ba điểm nổ khác nhau ở gió 0; thứ tự xử lý cố định |
| Kết thúc | Đối thủ về 0 ở viên đầu thì hủy viên còn lại; tự trúng trong loạt làm cả hai về 0 thì hòa |
| Nộ / Tăng sát thương | Áp cho mọi viên; Nộ bên nhận tích theo từng vụ nổ |
| Bay | Đáp trên bục, sát vách, sát đối thủ và trên dốc Cầu Vồng ở cả hai hướng. Ra ngoài sân hoặc bị chặn thì đứng nguyên. Không gây sát thương. Góc 0° và 90° được chấp nhận. |
| Băng | Bỏ đúng 2 lượt; trúng sát thương thì tan; miễn nhiễm; không đóng băng người bắn; lượt bỏ đếm vào giới hạn lượt |
| Số lần | Băng và Hạt nhân có một lần mỗi trận. Bay khóa sau khi bắn ở lượt N, dùng lại từ N+2, kể cả khi có lượt bị bỏ hoặc một ghế đi liền. Hủy chọn giữ lần dùng, chơi lại cấp lại. |
| Phím tắt và buff | Cột 1–8 lần lượt là +2, ×3, +1, +50%, +40%, +30%, +20%, +10%; Băng chưa có nút. F chọn hoặc bỏ Bay, Hạt nhân và Khiên có nút ở thanh dưới. Cả năm mức tăng sát thương cộng dồn và hoàn phí theo GM-3. Kiểm vị trí buff và thao tác ở 960×540 và 640×360. |
| Hồi quy | Phát thường trước và sau refactor cho cùng điểm nổ và máu |

Smoke test giao diện: chọn ô, hủy ô, bắn loạt +1 tới khi đổi lượt, render nhiều viên, thông báo bỏ lượt, chơi lại reset mọi đạo cụ.

## Rủi ro

- **Lăn cầu tuyết**: Băng cho người bắn thêm lượt, cộng +1 / x3 có thể quyết định trận sớm. Giới hạn 1 lần/trận, miễn nhiễm và cơ chế vỡ băng là van an toàn; đo ở chơi thử.
- **Trận quá dài** khi tăng máu (Q1). Đo ở mốc chơi thử 2; hệ số sát thương là núm chỉnh chính.
- **HUD chật** ở 640×360 khi thêm 5 ô. Giải quyết trong Giai đoạn 5 qua `ui-flow`.
- **Mạng**: loạt nhiều viên kéo dài thời gian giải quyết lượt. SD-06 gửi kết quả chính thức theo `events`, máy khách chỉ trình diễn.

## Kế hoạch triển khai cơ chế và hoạt ảnh đạo cụ · SD-07 / GM-8

**Trạng thái: chuẩn bị, chưa duyệt thông số mới và chưa triển khai các món mới.** Danh mục, hình và nguồn tham khảo nằm ở [đạo cụ Gunny](../design/dao-cu-gunny.md); luật đang chạy lấy từ [máu và đạo cụ](../rules/health-and-skills.md#đạo-cụ), không lấy các đề xuất dưới đây làm luật. Hình đạo cụ có trong `art/items/`; việc có hình không chứng minh món đó đã chơi được. Băng và Bay có luật, hoạt ảnh cơ bản; cần kiểm tra lại chất lượng và tính khớp của hiệu ứng.

### Mục tiêu và ranh giới

Người chơi hiểu được khi nào có thể chọn món, điều gì xảy ra khi dùng hoặc bắn trượt và số lần còn lại. Một món chỉ được xem là hoàn thành khi **luật, thao tác, phản hồi HUD, hoạt ảnh/hiệu ứng và kiểm thử** cùng hoạt động. Đợt đầu là 1v1 local; chưa mở rộng đội, pet hay rương. Quyết định về giá mua, số ô, thông số và ma trận kết hợp vẫn để mở, không coi bản kế hoạch là phê duyệt.

| Bước | Phạm vi và phụ thuộc | Nghiệm thu |
| --- | --- | --- |
| **D0 · Rà Băng, Bay và bộ icon hiện có** | Trước khi đổi luật: kiểm tra `battle/match_rules.gd`, `battle/arena.gd`, rig và HUD so với luật; kiểm hình và hoạt ảnh hiện tại. | Băng trúng/trượt, đóng băng, mất lượt và vỡ băng được biểu diễn đúng sự kiện; Bay có đạn, di chuyển và đáp hoặc thất bại đúng vị trí. Xem bản render 960×540 và 640×360; ghi khoảng cách cần sửa. |
| **D1 · Khung hỗ trợ · GM-8c** · **Xong 2026-12-16**, xem [GM-8c](sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny) | Chốt số ô, cấp miễn phí local hay kho, Băng/Bay có chuyển vào ô hay không; chốt thời điểm giữ, tiêu và hoàn đồ khi hủy, trượt, bỏ trận, chơi lại. | Phòng cho chọn hợp lệ trong giới hạn đã chốt; cấu hình khóa khi vào trận, HUD hiện số còn lại; thiếu thể lực, hết món và sai pha bị từ chối mà không mất tài nguyên. Kiểm cả chơi lại và bỏ trận. |
| **D2 · Kích nộ · GM-8d** · **Xong 2026-12-16**, xem [GM-8d](sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny) | Sau D1 và GM-4. Chốt cộng thẳng bao nhiêu hay tăng tỉ lệ nhận Nộ, phí thể lực, Delay, số lần và lúc tiêu. | Nộ thay đổi theo luật đã duyệt, không vượt trần; dùng ở gần/đầy Nộ, sai pha, hết món đều đúng; biểu tượng, hiệu ứng kích hoạt và thanh Nộ khớp sự kiện. |
| **D3 · Hồi máu** | Sau D1; chốt lượng theo HP tối đa/cấp hoặc trị số cố định, thể lực, Delay, số lần, thời điểm dùng và điều kiện HP đầy. | Chỉ hồi người hợp lệ, không vượt HP tối đa; thử HP thấp, gần đầy, đầy, hết món và hủy; số hồi, thanh HP và hiệu ứng cùng phản ánh lượng hồi thực. Đo thời lượng trận theo cấp. |
| **D4 · Đổi gió · GM-8b** | Có thể thử luật độc lập sau GM-2, nối khung D1 trước khi phát hành. GM-8b đang đề xuất đảo dấu với 50 thể lực; còn phải chốt xử lý gió 0, số lần, hoàn tác và cách cấp món. | Gió, HUD và quỹ đạo phát kế khớp; kiểm gió âm, dương và 0, hủy nếu cho phép, đủ/thiếu thể lực; cùng seed và lệnh cho cùng kết quả. |
| **D5 · Ẩn thân và Dẫn đường** | Sau D1–D4 và chơi thử; chốt chính xác thông tin bị ẩn, phạm vi khóa mục tiêu, phản chế, tương tác địa hình và cách đếm lượt. | Kiểm nhìn của mỗi bên, minimap, đạn và kết thúc hiệu lực; dẫn đường có/không có mục tiêu, vật cản, ra ngoài sân và tái hiện tất định. Chỉ trình diễn thông tin mà luật cho phép. |
| **D6 · Xuyên giáp** | Sau khi chốt mô hình Thủ/Hộ giáp và [SD-11](sd-11-equipment.md); xác định nguồn nhận là đạo cụ hay hiệu ứng khác, không mặc định số của Gunny. | Đo sát thương trước/sau với nhiều mức phòng thủ, Khiên, chí mạng và tổ hợp đã cho phép; kiểm hiệu lực một viên hay cả loạt, số lần và hết hiệu lực. |
| **D7 · Hạt nhân** | Chỉ bắt đầu sau SD-09 hoàn thành phá nền chính, mặt đỡ và xử rơi; chốt phạm vi nổ, sát thương, kích thước hố, tự trúng, cách nhận và tổ hợp. | Kiểm trúng, trượt, tự trúng, khoét và thay mặt đỡ, một/hai người rơi hoặc về 0, thứ tự phân xử, cùng seed cho cùng kết quả; hiệu ứng khớp vụ nổ và hố thực tế. |
| **D8 · Mở rộng sau** | Hồi/ẩn nhóm đợi chế độ đội; hút máu, phong ấn, phỏng, xích, nhược hóa là ứng viên cần thiết kế riêng, chưa mặc định là vật phẩm mua. | Mỗi món được duyệt phạm vi, phản chế, thời hạn và có kiểm thử tương tác riêng trước khi thêm vào trận. |

### D7 · Hạt nhân: thông số và hiệu ứng đã chốt (2026-12-04)

**Đã làm 2026-12-04** sau SD-09 bản T2: luật trong `match_rules.gd` (`Item.NUCLEAR`, `Ammo.NUCLEAR`), nút phím 9 trong cột đạo cụ, hiệu ứng trong `arena.gd` và `_check_nuclear` trong `match_rules_items.gd`. Ảnh Xvfb 960×540/640×360 ở `captures/2026-12-04/sd07-hat-nhan/`, kịch bản `tools/captures/sd07_nuclear.gd`. Món chỉ có ở 1v1 (phòng tập không có, như Băng và Bay). Còn chơi thử và cân lại số. [Luật](../rules/health-and-skills.md#đạo-cụ)

Người dùng chọn **đợi SD-09** (phá nền chính, mặt đỡ, xử thua khi rơi) rồi mới làm, không làm bản tạm. Bộ thông số dùng làm điểm xuất phát, cân lại sau chơi thử:

| Mục | Giá trị |
| --- | --- |
| Loại | Đạn thay thế như Băng/Bay, 1 lần mỗi trận |
| Giá | 150 thể lực |
| Bán kính sát thương | ×1,75 `BLAST_RADIUS` (82 → 144 px), sát thương giảm dần ra mép như viên thường |
| Sát thương tâm | ×1,0 sát thương vũ khí |
| Hố | 90 px, khoét cả nền chính sau SD-09 |
| Kết hợp | Không dùng chung +1/+2/x3, +30%/+50%, Nộ, Băng, Bay (cùng quy tắc với các món thay đạn) |
| Tự trúng | Có, như vụ nổ thường |

Trình tự hiệu ứng: đạn phát sáng, nhấp nháy đỏ khi bay → khựng 0,08 s lúc chạm → chớp trắng 0,09 s → vòng sóng xung kích lan đúng bán kính sát thương → quả cầu lửa và mây nấm khoảng 1,2 s → rung camera 0,35 s giảm dần → hố và mặt đứng cập nhật → trình diễn rơi theo luật. Khi bật giảm chuyển động: không rung, không chớp gắt, hiện vòng bán kính tĩnh 0,6 s cùng hố. Thời lượng chớp và rung lấy theo kinh nghiệm game feel (chớp 50–100 ms, rung ngắn, giảm nhanh, có tùy chọn tắt).

### Đặc tả trình diễn cần làm cùng từng món

Các hiệu ứng dưới đây là **đề xuất để dựng và duyệt**, không khẳng định đã có:

| Món | Trình tự nhìn thấy và phản hồi |
| --- | --- |
| Băng | Chọn đạn → người bắn thực hiện động tác dùng/bắn → đạn và vệt băng bay → trúng hiện băng quanh mục tiêu và trạng thái còn lượt → vỡ/tan khi sự kiện luật xảy ra. Trượt hoặc ra sân không được hiện đóng băng. |
| Bay | Chọn Bay → động tác dùng/bắn và máy bay giấy bay → khi luật chấp nhận điểm đáp, nhân vật biến mất ở vị trí cũ rồi xuất hiện tại điểm mới; thất bại phải báo và giữ đúng vị trí. Không để ảnh dẫn người chơi tin đã dịch chuyển trước khi luật xác nhận. |
| Hồi máu | Nhân vật dùng vật phẩm → hiệu ứng hồi quanh đúng nhân vật → số HP thực hồi nổi lên và thanh HP đổi theo kết quả. HP đầy hoặc lệnh bị từ chối dùng phản hồi riêng theo quyết định chốt. |
| Kích nộ | Động tác dùng → hiệu ứng năng lượng quanh người dùng → thanh và số Nộ cập nhật đúng giá trị thực nhận, kể cả khi chạm trần. |
| Đổi gió | Kích hoạt → chỉ báo gió chuyển về giá trị mới; nếu có hiệu ứng, giữ hướng và trị số đọc được trong suốt thay đổi. |
| Ẩn thân | Kích hoạt → biểu diễn trạng thái ẩn khác nhau theo người xem; cần chốt trước khi vẽ silhouette, minimap hoặc vệt đạn để không lộ thông tin. |
| Dẫn đường | Đạn cho thấy trạng thái đang khóa hoặc chuyển hướng; không để đường vẽ khác quỹ đạo va chạm của lớp luật. |
| Xuyên giáp | Phát bắn và điểm trúng có dấu hiệu xuyên giáp dễ phân biệt; chỉ hiển thị khi hiệu ứng thực áp dụng, không dùng màu làm dấu hiệu duy nhất. |
| Hạt nhân | Phóng đạn → dấu hiệu trên đường bay → nổ lớn ở đúng điểm va chạm → hố/mặt đứng cập nhật → trình diễn rơi và kết quả sau khi luật phân xử. Chế độ giảm chuyển động vẫn đọc được phạm vi và kết quả. |

### Quyết định phải chốt trước khi bắt đầu từng bước

1. **Số ô và nguồn cấp:** GM-8 ghi cả 2 và 3 ô trong các đoạn khác nhau. Chốt một mức, cách tính món trùng, cấp local miễn phí hay lấy kho; không xem hướng dẫn Gunny PC là quyết định Skyline. Chốt giao dịch và hoàn trả nếu dùng kho.
2. **Băng/Bay:** có chiếm ô, cho mang nhiều hay giữ cấp sẵn; nếu nhiều Băng, chốt thời gian miễn Băng và thứ tự áp dụng. Giữ luật hiện tại cho đến khi thay và kiểm thử.
3. **Kích nộ và Hồi máu:** giá, lượng, giới hạn, điều kiện HP/Nộ đầy, có tiêu món khi không có tác dụng; lựa chọn tức thời hay tác động lên phát bắn kế tiếp.
4. **Kết hợp và hủy:** món tức thời/đạn thay thế/buff có thể dùng với +1/+2/x3, Nộ, Khiên và nhau thế nào; thời điểm trừ, hoàn thể lực và cộng Delay; trường hợp hết giờ và bỏ lượt.
5. **Đổi gió:** ưu tiên GM-8b đang đề xuất đảo dấu, không tự chọn cách quay ngẫu nhiên; chốt gió 0, hoàn tác và số lần. **Ẩn thân:** thông tin nào từng người được thấy; **Dẫn đường:** hình học, mục tiêu và giới hạn. **Xuyên giáp/Hạt nhân:** nguồn nhận và các công thức, phạm vi, tương tác với chỉ số và địa hình.
6. Mỗi mốc viết tiêu chí số cụ thể sau khi duyệt, rồi bổ sung luật hiện hành và cập nhật trạng thái khi có mã và bằng chứng.

### Kiểm thử và phân lớp

- `match_rules.gd` giữ xử lý lệnh, tài nguyên, mục tiêu, thời điểm áp dụng và kết quả tất định; không phụ thuộc animation, UI, âm thanh hoặc mạng. Sự kiện luật phải đủ thông tin về người dùng, mục tiêu, kết quả và giá trị thực để lớp `arena`/HUD dựng trình diễn; hiệu ứng không quyết định sát thương hay trạng thái.
- Mỗi món kiểm thử ca thành công, sai pha, thiếu thể lực, hết lượt dùng, hủy/trượt, tổ hợp, kết thúc trận và chơi lại; ca cạnh biên riêng như HP/Nộ chạm trần, Băng vỡ, Bay không có điểm đáp, rơi do hố. So cùng seed và chuỗi lệnh, kể cả khi tắt hiệu ứng.
- Lưu cấu hình khóa, số lần, trạng thái và thông tin cần phát lại trong mô hình SD-05; khi làm SD-06 xác minh khôi phục giữa trận và tránh tiêu tài nguyên hai lần. Chưa tuyên bố hỗ trợ mạng trước khi được kiểm thử.
- Khi thay HUD/điều khiển chạy `godot --headless --path . --script res://tests/ui_smoke.gd`, chạy kiểm thử luật liên quan; xem Godot ở 960×540 và 640×360 trên [màn hình ảo riêng](../workflow/screen-capture.md), kiểm số lần, trạng thái mờ, chữ, va chạm bố cục và giảm chuyển động. Ảnh tạm lưu `captures/` theo [quy trình](../workflow/screenshots.md).
