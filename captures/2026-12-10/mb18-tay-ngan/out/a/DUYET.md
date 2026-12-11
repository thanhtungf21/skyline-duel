# MB-18 · Cổng A · Concept tay ngắn

**Chờ người dùng duyệt.** Cả ba phương án hiện chưa đạt tiêu chí vũ khí chồng vùng đầu **0 px ở mọi ô**. Khuyến nghị **T1 về tỉ lệ tay** cho vòng chỉnh cổng A. T1 vẫn rút vai → tâm nắm 5,65 px so với dáng ngắm hiện tại, ít chồng vùng đầu nhất trong cả ba phương án và làm điểm phóng dời ít nhất. T2 cân đối hơn về độ ngắn và cỡ nắm. T3 gần tỉ lệ DDTank nhất, nhưng đưa vũ khí vào vùng đầu nhiều nhất.

## Tờ concept

| Tờ | Nội dung |
| --- | --- |
| [So sánh bốn dáng](01-ba-ti-le.png) | Tay hiện tại, T1, T2, T3 trên cùng ma-nơ-canh `body_hold` với thước H |
| Góc ngắm [T1](02-goc-ngam-t1.png) · [T2](02-goc-ngam-t2.png) · [T3](02-goc-ngam-t3.png) | Pháo, Lựu Đạn, Phi Tiêu, Boomerang B Thường và B Pow v1 ở 0°, 45°, 78°, cả hai hướng. Đỏ là vai, vàng là khuỷu, lam là nắm tay, vòng lục là đầu nòng hoặc điểm phóng cố định |
| [Dáng nằm](03-dang-nam.png) | Hai tay duỗi trên khung hiện tại so với hai nắm tay T1 thu về dưới cằm |
| [Chính diện Phi công](04-chinh-dien.png) | Đánh dấu vai và nắm trên `body_front` hiện tại để ước lượng tỉ lệ |
| Cỡ trận [960 × 540](05-co-tran-960.png) · [640 × 360](05-co-tran-640.png) · [Chi tiết ×3](05-co-tran-chi-tiet-x3.png) | Tay hiện tại và T1 trên cùng mặt sàn Bến Mây, với Pháo ở 45° và B Pow v1 ở 78°. Cắt ô ×3 trực tiếp từ khung dựng 2880 × 1620 |
| [Điểm phóng](DIEM-PHONG.md) · [Số pixel chồng](chong-vung-dau.csv) | 24 dòng cũ/mới của tám vũ khí cầm tay ở 15°, 45°, 78° và số pixel giao của năm vũ khí từ 0° đến 90° mỗi 1°, cả hai hướng |

## Số đo trên ma-nơ-canh

H = 33 px từ đỉnh sọ tới cằm ở cỡ 960 × 540. T1–T3 giữ đúng tầm vai → tâm nắm theo brief, dùng khuỷu gập khoảng 15° và giữ nguyên bề ngang hai mảnh tay áo. Phần cổ tay → tâm nắm khoảng 2,4 px (0,073 H) ở cả ba dáng. Nắm tay được phóng riêng từ phần găng của mảnh cẳng tay.

| Dáng | Bắp tay | Cẳng tay | Đường kính nắm | Vai → tâm nắm / `HOLD_REACH` | `HOLD_ARM_DEGREES` tại 0° → 90° | Độ dời nòng tại 15° / 45° / 78° |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Hiện tại | 9,27 px (0,28 H) | 11,98 px (0,36 H, đến tâm nắm) | ≈ 6 px | 20,50 px (0,62 H), tay duỗi 21,25 px ≈ 0,65 H | 14,00° → 8,00° | — |
| **T1** | 6,60 px (0,20 H) | 5,94 px (0,18 H) | 7,26 px (0,22 H) | 14,85 px (0,45 H) | −2,12° → −4,64° | 7,36 / 7,14 / 6,91 px |
| T2 | 5,94 px (0,18 H) | 4,95 px (0,15 H) | 7,92 px (0,24 H) | 13,20 px (0,40 H) | −2,39° → −5,22° | 8,60 / 8,44 / 8,28 px |
| T3 | 5,28 px (0,16 H) | 3,96 px (0,12 H) | 8,25 px (0,25 H) | 11,55 px (0,35 H) | −2,73° → −5,96° | 9,95 / 9,85 / 9,74 px |

Giữ vai luật ở `(3,5; −5,75)`. Góc tay âm hạ nắm từ y = −5,20 xuống −4,55 px khi tăng góc ngắm, dưới mép cằm khoảng y = −10,03 px. Tâm nắm nằm trên chuôi của Pháo và Lựu Đạn. Phi Tiêu minh họa lúc giữ viên tiêu trước khi ném. Vòng lục ghi điểm phóng cố định `(31; −17)` theo hướng phải, không trùng tâm nắm. Chuyển động vung tay chưa mô phỏng ở tờ tĩnh này. Boomerang dùng đúng hai ảnh nguồn A1, cỡ 0,74 H và 0,79 H, lần lượt ghim tại 43% và 50% bề ngang ảnh. Tờ ngắm xoay Boomerang quanh chỗ ghim theo góc kiểm. Điểm phóng Boomerang còn chờ chốt.

## Tiêu chí 0 px

Đếm giao của vùng đầu `fit/zones/body_hold-đầu.png` với các pixel alpha > 0 trên lớp vũ khí đã xoay và đặt vào vị trí cầm. Tính cả viền khử răng cưa và phần vũ khí có thể bị đầu hay tay che khi ghép. Mỗi ô ghi số nguyên ở lưới 960 × 540 quy ước và số riêng ở lưới ×4 để thấy các giao dưới một pixel. Hai hướng lật cả lớp vũ khí lẫn vùng đầu, nên số đo đối xứng.

| Dáng | 0 px ở cả hai lưới | Chồng nhiều nhất trong 30 ô ở lưới 960 | B Pow v1 tại 0° / 45° / 78° ở lưới 960 |
| --- | ---: | ---: | ---: |
| **T1** | 8/30 | 103 px (Lựu Đạn 78°) | 68 / 58 / 73 px |
| T2 | 8/30 | 117 px (Lựu Đạn 78°) | 74 / 70 / 75 px |
| T3 | 4/30 | 136 px (Lựu Đạn 78°) | 82 / 87 / 77 px |

Với T1, Phi Tiêu ở cả ba góc và B Thường ở 45° đạt 0 px ở cả hai hướng và hai lưới. Pháo, Lựu Đạn và B Pow v1 còn chồng vùng đầu. Ở 78°, T3 có 0 px cho Phi Tiêu ở lưới 960 nhưng còn 1 pixel ở lưới ×4. Đuôi Pháo và cánh Pow cũng có thể xuống dưới đường đế trong concept.

Để kiểm tra khả năng sửa chỉ bằng góc tay, script thử thêm 101 cao độ tâm nắm cho từng tầm với, từ mép dưới vùng đầu đến lúc nắm tay tròn chạm sàn. Giữ nguyên cỡ, điểm ghim và góc xoay của B Pow v1. Mức thấp nhất tìm được ở lưới 960 tại 0° / 45° / 78° là **53 / 49 / 60 px** cho T1, 60 / 61 / 66 px cho T2 và 66 / 74 / 72 px cho T3. Với cách ghim đã thử, đổi cao độ nắm chưa xử lý được B Pow v1. Khuyến nghị vòng chỉnh concept giữ tỉ lệ T1 và rà lại vị trí cầm của các vũ khí còn chồng theo cùng ngưỡng 0 px.

## Dáng nằm và chính diện

- **Dáng nằm.** Khung hiện tại đặt hai bàn tay trên đất trước ngực. Bản ghép T1 cuộn hai cẳng tay về dưới cằm để đọc thành hai nắm tay chống. Phần nếp áo và mép cổ tay là chỗ ghép nháp cần vẽ lại nếu chốt dáng.
- **Chính diện Phi công.** Tay vẽ liền trên `body_front` trông đã gọn khi thả xuống. Từ vai tới tâm nắm đo theo hình chiếu khoảng 0,30 H. Chênh rõ nhất nằm ở nắm tay, rộng khoảng 0,14–0,15 H so với 0,22–0,25 H trên ba phương án góc ngang. Nên đối chiếu lại bề ngang nắm khi chốt tỉ lệ chung. Ảnh dùng nguyên thân hiện tại.

## Các tệp dự kiến cần vẽ lại sau khi chốt thiết kế

- `art/equipment/body/chuan/body_hold.png` và `art/equipment/body/chuan/body_ninja_hold.png`. Vẽ lại bắp tay, cẳng tay và nắm của Phi công và Nhẫn Giả Gió, căn lại vai, khuỷu, cổ tay và điểm ghim.
- `art/equipment/body/chuan/fit/body_hold.png`. Cập nhật mảnh tay ma-nơ-canh và tái xuất `body_hold-guide.png` cùng bố cục tương ứng trong `fit.json`.
- Phần tay áo cầm vũ khí trong brief MB-5 `captures/2026-12-10/mb5-bo-nam/` và MB-7 `captures/2026-12-10/mb7-bo-nu/`.
- Nếu chọn dáng chống cằm, vẽ lại phần tay liền trong khung nằm của `body_ground.png`, `body_ninja_ground.png` và cập nhật ma-nơ-canh `fit/body_ground_0.png` tương ứng. Phần chính diện đang ở mức nhận xét.

Tái dựng bằng `python3 captures/2026-12-10/mb18-tay-ngan/out/a/dung-concept.py`. Pillow ghép sprite gốc Skyline và vẽ nhãn, thước, dấu khớp. Các ảnh nam và nữ DDTank 4.1 trong `tham-chieu/sd-11/04-…` và `05-…` chỉ làm chuẩn quan sát tỉ lệ và dáng chống cằm. Toàn bộ khung là bản ghép concept tĩnh. Bước A dùng Pillow, không có prompt ImageGen mới.

**Chờ người dùng duyệt.**
