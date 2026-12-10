# SD-10 — Chỉ số nhân vật

**Trạng thái** — Đã duyệt phạm vi và công thức cho bản thử ngày 2026-12-02. Xem [luật gameplay đã duyệt](sd-08-gunny-core-systems.md#6-sd-10--chỉ-số-nhân-vật) và [cấu hình demo](sd-05-demo-data.md#bản-demo-mặc-định).

## Chỉ số và công thức triển khai

| Trường | Kiểu | Tác dụng |
| --- | --- | --- |
| `attack` | Số nguyên không âm | Nhân sát thương lên đối thủ với `1 + attack / 1000`. |
| `defence` | Số nguyên không âm | Sát thương nhận từ đối thủ nhân `1000 / (1000 + defence)`. |
| `agility` | Số nguyên không âm | Chọn người mở trận. Ngân sách mỗi lượt là `240 + floor(agility / 30)`. |
| `max_hp` | Số nguyên dương | Đặt độc lập. Khởi tạo HP đầy và dùng làm mẫu số khi phân xử theo % HP. |

Vũ khí cung cấp riêng `base_damage`, `blast_radius` và `crater_radius`. Bản chuẩn dùng **220 / 82 / 34**. Quy tắc trúng đối thủ cho từng viên là `roundi(base_damage × hệ_số_viên × suy_giảm × hệ_số_Tấn_công × hệ_số_Tăng_sát_thương_hoặc_Nộ × hệ_số_Phòng_thủ × hệ_số_Khiên)`. Công thức áp dụng từ lượt 1 (G22). Trừ tối đa HP còn lại. Nộ nhận tính theo HP thực mất. Tự trúng dùng sát thương nền, hệ số viên, suy giảm và Khiên của mình, rồi áp sàn 1 HP. Rơi vực vẫn chốt HP bằng 0 theo SD-09.

## Bộ mẫu dùng trong demo

| ID | Tên | ATK | DEF | AGI | HP | Thể lực |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `balanced` | Cân bằng | 0 | 0 | 0 | 1000 | 240 |
| `attack` | Công | 150 | 0 | 0 | 870 | 240 |
| `agile` | Nhanh | 0 | 0 | 180 | 950 | 246 |

Công và Nhanh đổi HP tối đa lấy chỉ số để ba bộ ngang sức (cân lại 2026-12-02 theo [mô phỏng](#mô-phỏng-cân-bằng)). Phòng **Công bằng** áp dụng `balanced` cho hai người. Chế độ **Chỉ số thật** dùng lựa chọn từ danh mục trên và hiển thị bộ chỉ số đối thủ trước lúc sẵn sàng. Bản demo giữ ba bộ mẫu cùng vũ khí chuẩn. Máy chủ sau này nhận ID bộ mẫu, tra cấu hình và khóa chỉ số khi tạo trận. Trang bị, nâng cấp và cộng chỉ số từ tài khoản thuộc giai đoạn sau.

## Áp dụng trong Godot

1. Nhận cấu hình hai đấu thủ đã được kiểm tra khi tạo `MatchRules`. Tạo HP và thể lực từ cấu hình từng người. Giữ một đường khởi tạo cho trận local và máy chủ.
2. Trong `_next_turn()`, hồi ngân sách của người vào pha ngắm. Dùng Nhanh nhẹn khi xác định người đi trước ở đầu trận. Delay cơ bản vẫn giống nhau.
3. Trong `_apply_blast()`, lấy sát thương nền từ vũ khí, áp công thức cho từng người ở vị trí va chạm. Tính trọn cả vụ nổ trước khi xử kết quả.
4. HUD đọc `max_hp` và ngân sách của từng người từ trạng thái luật. Phòng lấy tên hiển thị từ danh mục nhưng khóa cấu hình trận bằng ID và giá trị đã tra. [Dữ liệu và hợp đồng trận](sd-05-demo-data.md#mô-hình-dữ-liệu)

## Tiêu chí nghiệm thu

- Ca đối chứng bắn thường trúng thẳng, tắt Nộ, Khiên và đạo cụ. Bộ chuẩn gây **220 HP**, bộ Công gây **253 HP** lên mục tiêu chuẩn và mục tiêu có DEF 150 nhận **191 HP** từ bộ chuẩn. Tương ứng 5, 4 và 6 phát để hạ từ 1.000 HP. Bộ chuẩn hạ bộ Công (870 HP) trong 4 phát kể cả khi bộ chuẩn mở trận. Bộ chuẩn hạ bộ Nhanh (950 HP) trong 5 phát.
- Với hai bộ cùng AGI, cùng seed phải chọn cùng ghế mở trận. Có fixture cho mỗi ghế mở trận. Hai bộ Cân bằng bắn thường trúng thẳng ở lượt 1 gây **220 HP** ở cả hai fixture, giống các lượt sau. Bộ Nhanh mở trận trước bộ Cân bằng với mọi seed, có 246 thể lực và hồi đúng ngân sách ở pha ngắm sau.
- HP tối đa đọc từ cấu hình và được dùng cả trên HUD lẫn khi xét tỷ lệ HP còn lại. Tự trúng kiểm tra Khiên và sàn 1 HP.
- Cấu hình Công bằng cho hai người cùng số, kể cả khi họ đã chọn bộ mẫu khác trước khi chuyển chế độ. Bộ Nhanh vẫn không đủ ngân sách cho +2 × x3 (250).
- Kiểm thử riêng công thức và nguồn cấu hình. Giữ số sát thương gốc của các ca dùng bộ chuẩn, cập nhật kỳ vọng về thứ tự lượt, Nộ, tự trúng và địa hình ở các ca mà luật đã đổi.

## Lực chiến

Chốt 2026-12-08: Lực chiến chỉ để khoe, không tham gia luật trận và chưa dùng để ghép trận. Công thức chép từ DDTank41 `7fcb552`, `Game.Server/GamePlayer.cs`, hàm `UpdateFightPower()`. `SátThươngVK` là sát thương vũ khí sau cường hóa (`GetBaseAttack`), `HộGiáp` là giáp mũ và áo (`GetBaseDefence`). Từ [SD-16](sd-16-shop.md), `HộGiáp` là tổng Hộ giáp của mũ và áo đang mặc, mỗi món 60. Trận vẫn chưa giảm sát thương theo Hộ giáp (G17 hoãn). Không có vũ khí phụ.

```text
Lực chiến = floor((Công + Thủ + Nhanh + May + 1000) × (SátThươngVK³ + 3,5 × HộGiáp³) / 10⁸ + HP × 0,95)
```

Code ở `Economy.fight_power` và `Economy.combat_power`, `profile_summary` trả thêm `power`. Ví dụ: Ống gió +0 ở cấp 1 được 633, Ống gió +12 được 5.824, Pháo +12 khoảng 6.281. Vì sát thương bị lập phương, cấp cường hóa vũ khí chi phối con số. Kiểm thử: `godot --headless --path . --script res://tests/combat_power.gd`.

## 6. Câu hỏi bổ sung

| Mã | Áp dụng cho bản thử | Việc nghiên cứu sau |
| --- | --- | --- |
| G17 | **Đã làm 2026-12-10**: Hộ giáp là lớp riêng, gộp với Phòng thủ theo công thức CXM ở trên. [Luật](../rules/health-and-skills.md#giảm-sát-thương-hộ-giáp-và-phòng-thủ) | Đo cân bằng: hai món mũ và áo 60 Hộ giáp, cường hóa +12 làm Hộ giáp gấp khoảng 3,1 lần. |
| G18 | Chí mạng đã làm ở [SD-12 GM-9](sd-12-gunny-mechanics.md#gm-9--chí-mạng-theo-may-mắn-kiểu-gunny). Xuyên Phòng thủ vẫn hoãn. | Chọn trước vai trò của May mắn. Nếu sau này có chí mạng, dùng RNG riêng để không đổi chuỗi gió. Đề xuất xuyên giáp trước, bạo kích sau ở [SD-11](sd-11-equipment.md#chỉ-số-nâng-cao-xuyên-giáp-và-bạo-kích). |
| G19 | Tự trúng áp Khiên và sàn 1 HP. | Đánh giá việc áp Phòng thủ/Hộ giáp với tự sát thương sau khi có dữ liệu chơi sát mặt. |
| G20 | Tấn công không cộng Delay. Nhanh nhẹn không giảm Delay mỗi phát. | Đánh giá sau khi đo nhịp lượt và lợi thế bộ Nhanh. |
| G21 | Hằng số theo mô phỏng (chốt 2026-12-02). Trong phạm vi bản thử giữ `1 + attack / 1000` và `1000 / (1000 + defence)`: mô phỏng với bộ tổng điểm bằng nhau cho Công, Thủ, Cân bằng thắng nhau 49–51%. | Khi mở Hộ giáp, May mắn hoặc HP theo Phòng thủ, dùng bộ chỉnh `ARMOR_K 800`, `DEFENCE_K 900`, ATK `0,0012`, `CRIT_K 400`, chí mạng cộng `0,7`. Với hằng số DDTank gốc, Phòng thủ áp đảo. Bạo kích theo đề xuất riêng của [SD-11](sd-11-equipment.md#lớp-1-bạo-kích-theo-may-mắn). |
| G22 | Khi Nhanh nhẹn bằng nhau, bốc thăm người mở trận theo seed với cơ hội ngang nhau. Kết quả bốc thăm là lợi thế khai cuộc. Loạt đầu giữ sát thương theo công thức bình thường. Hai bên bắt đầu với 0 Nộ. | Đo tỷ lệ thắng của người mở trận theo sân, ghế và cấu hình đạo cụ ở chơi thử 2. |

## Mô phỏng cân bằng

Chạy `python3 -I tools/sim_stats_balance.py --matches 10000`, mục 8–9 của bản in. Mô hình trừu tượng: mỗi loạt trúng với xác suất cố định, hệ số khoảng cách 0,6–1, không quỹ đạo, gió hay địa hình. Delay `110 + 0,5 × thể lực`, có Nộ, tối đa 30 lượt rồi so % HP. Số dùng để so phương án, không thay cho chơi thử.

Hai bộ HP trong bảng chạy cùng luật G22. Khi bằng AGI, seed chọn người mở trận và cả hai gây sát thương theo công thức bình thường từ lượt 1.

| Bộ demo, tỷ lệ thắng của bộ bên trái | Trúng 0,4 | Trúng 0,6 | Trúng 0,8 | Cả hai dùng +2, trúng 0,6 |
| --- | --- | --- | --- | --- |
| Bộ cũ (HP 1000): Công – Cân bằng | 61,1% | 64,5% | 68,4% | 59,2% |
| Bộ cũ: Nhanh – Cân bằng | 51,8% | 54,6% | 59,0% | 56,9% |
| Bộ cũ: Công – Nhanh | 59,2% | 58,7% | 59,6% | 51,7% |
| **Bộ cân lại:** Công (HP 870) – Cân bằng | 50,4% | 49,4% | 48,3% | 50,0% |
| **Bộ cân lại:** Nhanh (HP 950) – Cân bằng | 47,9% | 49,7% | 51,3% | 52,4% |
| **Bộ cân lại:** Công – Nhanh | 51,0% | 48,4% | 42,9% | 42,4% |

| Đấu gương Cân bằng, bắn thường (G22) | Trúng 0,4 | Trúng 0,6 | Trúng 0,8 |
| --- | --- | --- | --- |
| Tỷ lệ thắng của người mở trận | 52,0% | 55,4% | 59,9% |

- Ở bộ cũ, Công thắng Cân bằng 59–68% tùy cách bắn. Bộ cân lại đưa Công và Nhanh về khoảng 48–52% khi đấu Cân bằng.
- Công thắng Nhanh 42,9% khi hai bên bắn thường với xác suất trúng 0,8 và 42,4% khi cùng dùng +2 ở xác suất trúng 0,6. Trong đối chứng bắn thường trúng thẳng, cả hai cùng cần 4 phát để hạ nhau và Nhanh luôn mở trận. Theo dõi cặp này ở chơi thử 2.
- 6 thể lực thêm của Nhanh không mua thêm được món nào ở giá hiện tại.
- Trong đấu gương Cân bằng với xác suất trúng 0,6 và `k = 0,5`, dùng +1 mỗi lượt thắng người chỉ bắn thường 77,4%, +2 thắng 65,0%. Định giá lại đạo cụ theo G16 sau chơi thử.


## Tham khảo nghiên cứu Gunny và DDTank

Ghi chú dưới đây giữ lại các hướng nghiên cứu của bản phân tích trước. Công thức được ghi lại theo mô tả cộng đồng và mã máy chủ giả lập, chưa đối chiếu được bản gốc (**CXM**). Các ký hiệu [S2]–[S7] tra tại [danh sách nguồn](../design/gameplay-review-1v1.md#nguồn).

### Sáu chỉ số chia hai nhóm

| Nhóm | Chỉ số | Nguồn chính | Vai trò |
| --- | --- | --- | --- |
| Chỉ số nền của trang bị | **Sát thương** | Vũ khí | Sát thương gốc của một phát trúng thẳng |
| | **Hộ giáp** | Mũ, áo | Giảm sát thương nhận theo tỷ lệ |
| Thuộc tính nhân vật | **Tấn công** | Châu báu, thời trang, thú cưng, cường hóa | Nhân sát thương theo phần trăm |
| | **Phòng thủ** | như trên | Giảm sát thương nhận, cộng HP |
| | **Nhanh nhẹn** | như trên | Thể lực mỗi lượt, đi trước, Delay thấp hơn |
| | **May mắn** | như trên | Chí mạng, xuyên Phòng thủ của đối thủ |

Hộ giáp và Phòng thủ đều giảm sát thương nhưng là **hai lớp riêng**, nhân nối tiếp nhau. Chốt 2026-12-10: trong trận, chỉ số của hai bên là chỉ số thật; cấp và May mắn của người bắn **không** trừ vào Hộ giáp hay Phòng thủ (khác DDTank 4.1, theo [SD-11 E5](sd-11-equipment.md)). Xuyên giáp là `pierce` riêng, bỏ một phần của tổng giảm.

### Công thức sát thương (CXM)

```
sát_thương = Sát_thương_vũ_khí
           × (1 + Tấn_công × 0,001)
           × (1 − giảm)
           × hệ_số_trong_trận        # đạo cụ +%, Tất Sát, hệ số viên đạn, khoảng cách

giảm_HG = 0,95 × HG / (500 + HG)          # HG = Hộ giáp mục tiêu (DDTank còn trừ 3 × cấp, Skyline bỏ)
giảm_PT = 0,95 × PT / (600 + PT)          # PT = Phòng thủ mục tiêu (DDTank còn trừ May mắn người bắn, Skyline bỏ)
giảm    = giảm_HG + giảm_PT − giảm_HG × giảm_PT   # gộp kiểu xác suất, không cộng thẳng
```

Đặc điểm:

- **Tấn công tuyến tính**: mỗi 100 điểm thêm 10% sát thương, không giảm dần.
- **Hộ giáp và Phòng thủ giảm dần**: dạng `x / (K + x)`, trần 95% mỗi lớp. Điểm đầu giá trị nhất. Hộ giáp 500 hay Phòng thủ 600 mới giảm 47,5%.
- **Gộp hai lớp** bằng `1 − (1 − a)(1 − b)` nên tổng không bao giờ vượt 1.
- **Không có khắc chế bằng May mắn**: Skyline không cho May mắn trừ Phòng thủ. Đội hình dồn Phòng thủ chỉ bị xuyên giáp (`pierce`) khắc.

### May mắn và chí mạng (CXM)

> **Mô hình tham khảo, không phải luật đang chạy.** Luật hiện hành ở [GM-9](sd-12-gunny-mechanics.md#gm-9--chí-mạng-theo-may-mắn-kiểu-gunny): tỷ lệ `8 + 22 × L / (L + max(Công, 100))` % (sàn 8%, May so với Công của người bắn, không còn trần May 800, tỷ lệ luôn dưới 30%). Hệ số là `1,5 + 0,3 × L / (800 + L)` (May 600 cho ×1,63, bảng bên dưới ghi +68%). Hệ số nhân chung với đạo cụ và Pow, trần ×2,5. DDTank 4.1 chỉ dùng May với tỷ lệ `45 × L / (800 + L)`; xem [điểm lệch còn lại](../design/gunny-reference-sources.md#lệch-số-liệu-còn-lại-so-với-ddtank-41).

```
tỷ_lệ_chí_mạng (%) = 75 × May_mắn / (800 + May_mắn)        # trần 75%
cộng_thêm          = (0,5 + May_mắn × 0,0003) × sát_thương  # cộng sau khi đã giảm
```

| May mắn | Tỷ lệ chí mạng | Chí mạng cộng thêm |
| --- | --- | --- |
| 0 | 0% | — |
| 100 | 8,3% | +53% |
| 300 | 20,5% | +59% |
| 600 | 32,1% | +68% |

Trong mô hình tham khảo ở trên, bước chí mạng dùng số ngẫu nhiên.

### Nhanh nhẹn

| Tác dụng | Công thức | Nguồn |
| --- | --- | --- |
| Thể lực mỗi lượt | `240 + floor(Nhanh_nhẹn / 30)` | [S3], [S4], [S6] |
| Người đi trước | Nhanh nhẹn cao hơn đi trước | [S2] |
| Delay mỗi phát | `1600 − 1200 × NN / (NN + 1200)` (đơn vị Delay của DDTank), Tấn công cộng thêm `Tấn_công / 10` | Mã giả lập, CXM. [S4], [S7] ghi Tấn công tăng Delay |

Delay mỗi phát đi từ 1600 (Nhanh nhẹn 0) xuống tiệm cận 400. Tấn công tăng Delay là cái giá của việc dồn công: đánh đau hơn nhưng đi chậm hơn.

### HP

HP gốc theo cấp, cộng từ trang bị và Phòng thủ. Hai nguồn cho 1 HP mỗi 7 hoặc mỗi 10 Phòng thủ [S4], [S7] (CXM).
