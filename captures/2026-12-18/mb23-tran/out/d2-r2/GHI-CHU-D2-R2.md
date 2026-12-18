# SD-11 · MB-23 · D2 vòng 2 · Dáng niệm lực quỳ

Bản trình duyệt cỡ 0,72, H = 33 đơn vị trận, trên `sd-11/mb23-dummy`. Q10 dùng Sấm Sét làm chuẩn quỳ bắn, dùng Lu Gạch làm chuẩn quỳ ném cho cả Pháo và Boomerang. Q9(a) xoay cả thân theo đường tì.

| Tờ duyệt | Tệp |
| --- | --- |
| Năm dáng, khung nhả và biến thể thấp | [960 × 540](nam-dang-960.png) · [640 × 360](nam-dang-640.png) |
| Vũ khí tại tay dummy, rig chồng 50%, nắm phóng 4× | [Vũ khí](vu-khi.png) |
| Quỳ trên dốc Đền Đỉnh Gió | [Dốc](doc.png) |
| Vùng tóc cần rút trên PNG 4× | [Giới hạn tóc](dau-gioi-han-toc.png) |
| Dữ liệu và ảnh gốc | [Skeleton](skeleton-tran-v2.json) · [Số đo](godot/so-do-chup.json) · [Ảnh Godot](godot/) · [Script dựng tờ](dung-to.py) |

## 1. Độ dài đốt và neo đầu

| Đốt | Dài theo H | Đơn vị trận | Nguồn |
| --- | ---: | ---: | --- |
| `ban_chan` | 0,2592 | 8,554 | xuong_nv0d × 0.72 |
| `ban_tay` | 0,2400 | 7,920 | T3r |
| `bap_tay` | 0,1900 | 6,270 | T3r |
| `cang_chan` | 0,2232 | 7,366 | xuong_nv0d × 0.72 |
| `cang_tay` | 0,2100 | 6,930 | T3r |
| `co` | 0,0720 | 2,376 | xuong_nv0d × 0.72 |
| `dui` | 0,2808 | 9,266 | xuong_nv0d × 0.72 |
| `than` | 0,5040 | 16,632 | xuong_nv0d × 0.72 |
| `vai` | 0,0700 | 2,310 | T3r |
Góc theo độ từ +x, dương theo chiều kim đồng hồ. FK dựng từ hông, dời xuống đường tì bằng đáy thấp nhất của gối, cẳng chân hoặc giày, lật x khi quay trái rồi áp `ground_contact`. Neo cổ C0a, độ dày, nắm và kích thước giày lấy từ D1/T3r. Chỉ node đầu dùng lọc linear có mipmap.

| Đầu | Neo C0a | Neo PNG 4× | Tỉ lệ vẽ |
| --- | --- | --- | ---: |
| Nam | 596,00 / 684,00 | 69,94 / 130,69 | 0,25 |
| Nữ | 619,00 / 687,00 | 75,09 / 129,89 | 0,25 |
## 2. Góc và biến thể thấp

| Dáng | Thân | Cổ | Đầu | Tay gần | Tay xa | Chân gần | Chân xa |
| --- | ---: | ---: | ---: | --- | --- | --- | --- |
| `nam_cho` | -6 | -40 | 0 | 60 / -80 / -70 | 66 / -75 / -70 | 133 / 230 / 150 | 135 / 180 / 160 |
| `bo_a` | -8 | -45 | 0 | 35 / 15 / 10 | 100 / 10 / 0 | 100 / 185 / 160 | 150 / 200 / 150 |
| `bo_b` | -8 | -45 | 0 | 100 / 10 / 0 | 35 / 15 / 10 | 150 / 200 / 150 | 100 / 185 / 160 |
| `quy_ban` | -75 | -90 | 0 | 42,86 / -48,43 / -5,71 | 40,88 / -50,41 / -7,69 | 13 / 90 / 0 | 90 / 205 / 180 |
| `quy_nem` | -82 | -90 | 0 | -97,88 / 168,88 / -147,53 | 37 / -18 / -8 | 13 / 90 / 0 | 90 / 205 / 180 |
| `quy_nha` | -82 | -90 | 0 | -43,44 / 71,97 / 90 | 37 / -18 / -8 | 13 / 90 / 0 | 90 / 205 / 180 |
| `quy_ban_thap` | -75 | -90 | 0 | 42,86 / -48,43 / -5,71 | 40,88 / -50,41 / -7,69 | -27 / 85 / 0 | 18 / 209 / 180 |
| `quy_nem_thap` | -75 | -90 | 0 | -97,88 / 168,88 / -147,53 | 37 / -18 / -8 | -27 / 85 / 0 | 18 / 209 / 180 |
| `quy_nha_thap` | -75 | -90 | 0 | -116,40 / 7,92 / 80 | 37 / -18 / -8 | -27 / 85 / 0 | 18 / 209 / 180 |
Ba dáng chờ/bò giữ góc vòng 1. Dáng bắn thay dáng nằm cầm của Sấm Sét. Dáng ném thay các dáng ngắm rời của Lu Gạch, Pháo và Boomerang. Hai chân đổi bố cục thành gối xa tì, chân gần chống. Tay gần quỳ ném đưa cao ra sau, tay xa vươn trước để giữ thăng bằng. Khung nhả dùng đúng thân và chân quỳ ném, giải IK tay gần theo nắm đầu khung nhả MB-21, giới hạn 0,40 H. Biến thể thấp gập chân để hạ hông và gập thân trong phạm vi 15° tính từ phương đứng.

| Dáng vòng 2 | Dáng/khung vòng 1 | Các góc đổi từ vòng 1 |
| --- | --- | --- |
| `quy_ban` | nam_cam/Sấm Sét | `than` -6 → -75 · `co` -45 → -90 · `dau` -4 → 0 · `tay_g` 21,80 / 165,74 / 102,50 → 42,86 / -48,43 / -5,71 · `tay_x` 100 / -25 / -10 → 40,88 / -50,41 / -7,69 · `chan_g` 130 / 180 / 160 → 13 / 90 / 0 · `chan_x` 132 / 182 / 160 → 90 / 205 / 180 |
| `quy_nem` | quy/Lu Gạch | `than` -78 → -82 · `tay_g` 113,30 / 22,01 / 64,73 → -97,88 / 168,88 / -147,53 · `tay_x` 75 / 30 / 30 → 37 / -18 / -8 · `chan_g` 90 / 180 / 180 → 13 / 90 / 0 · `chan_x` 94 / 180 / 180 → 90 / 205 / 180 |
| `quy_nha` | quy/release | `than` -88 → -82 · `tay_g` 102,43 / -16,41 / 38,17 → -43,44 / 71,97 / 90 · `tay_x` 75 / 30 / 30 → 37 / -18 / -8 · `chan_g` 90 / 180 / 180 → 13 / 90 / 0 · `chan_x` 94 / 180 / 180 → 90 / 205 / 180 |
## 3. Nắm, nòng, tâm vật và khung nhả

Mỗi hàng dùng `Catalog.starter(seat)` và thay vũ khí. Các cặp tọa độ dummy tính từ chân luật, đã qua hướng và `ground_contact`. `Nắm Δ` là khoảng cách đến nắm khung ngắm hiện hành; số này dùng để đặt lại nắm ở D3. `Art Δ` của Sấm Sét đo từ `flash_point` đã đặt lại theo grip, góc và tỉ lệ texture. Với món ném, `Art Δ` đo từ tâm khung texture cầm đến điểm phóng khi đang gồng. Khung nhả gửi đạn đi.

| Vũ khí | Khung rig khi ngắm | Nắm hiện hành x / y | Dáng dummy |
| --- | --- | --- | --- |
| Sấm Sét | `ban_ngam` | 15,03 / -5,09 | `quy_ban` |
| Lu Gạch | `nem_ngam_nua` | 15,00 / -10,20 | `quy_nem` |
| Pháo | `nem_ngam_nua` | 15,00 / -10,20 | `quy_nem` |
| Boomerang | `nem_ngam_nua` | 15,00 / -10,20 | `quy_nem` |
Các cột nhả lần lượt ghi độ lệch nắm dummy đến nắm rig và đến `HandLayer.throw_release()`. Ngưỡng nắm khung nhả là 0,50 đơn vị. Các cột thấp dùng cùng phép đo với hông thấp.

| Vũ khí | Sân | Ghế/hướng | Nắm từ chân x / y | Nắm Δ | Art Δ | Nhả nắm / điểm | Nắm thấp từ chân x / y | Nắm thấp Δ | Art thấp Δ | Nhả thấp nắm / điểm |
| --- | --- | --- | --- | ---: | ---: | --- | --- | ---: | ---: | --- |
| Sấm Sét | Đền Đỉnh Gió | P1 phải | 33,29 / -12,90 | 26,20 | 27,12 | — | 29,39 / -7,93 | 20,01 | 20,83 | — |
| Sấm Sét | Đền Đỉnh Gió | P2 trái | -19,67 / -28,87 | 26,20 | 25,47 | — | -19,67 / -22,55 | 20,01 | 19,24 | — |
| Sấm Sét | Đền Đỉnh Gió | P1 trái | 2,32 / -37,16 | 26,20 | 27,49 | — | -1,58 / -32,18 | 20,01 | 21,30 | — |
| Sấm Sét | Đền Đỉnh Gió | P2 phải | 19,67 / -28,87 | 26,20 | 25,47 | — | 19,67 / -22,55 | 20,01 | 19,24 | — |
| Sấm Sét | Tàu Mây | P1 phải | 19,67 / -28,87 | 26,20 | 25,47 | — | 19,67 / -22,55 | 20,01 | 19,24 | — |
| Sấm Sét | Tàu Mây | P2 trái | -19,67 / -28,87 | 26,20 | 25,47 | — | -19,67 / -22,55 | 20,01 | 19,24 | — |
| Sấm Sét | Tàu Mây | P1 trái | -19,67 / -28,87 | 26,20 | 25,47 | — | -19,67 / -22,55 | 20,01 | 19,24 | — |
| Sấm Sét | Tàu Mây | P2 phải | 19,67 / -28,87 | 26,20 | 25,47 | — | 19,67 / -22,55 | 20,01 | 19,24 | — |
| Lu Gạch | Đền Đỉnh Gió | P1 phải | 16,69 / -33,99 | 34,48 | 27,48 | 0,00 / 3,71 | 13,90 / -27,28 | 27,94 | 22,48 | 0,00 / 3,71 |
| Lu Gạch | Đền Đỉnh Gió | P2 trái | 6,40 / -35,24 | 34,48 | 25,31 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 20,52 | 0,00 / 3,71 |
| Lu Gạch | Đền Đỉnh Gió | P1 trái | 26,77 / -26,10 | 34,48 | 25,18 | 0,00 / 3,71 | 20,93 / -21,78 | 27,94 | 19,87 | 0,00 / 3,71 |
| Lu Gạch | Đền Đỉnh Gió | P2 phải | -6,40 / -35,24 | 34,48 | 25,31 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 20,52 | 0,00 / 3,71 |
| Lu Gạch | Tàu Mây | P1 phải | -6,40 / -35,24 | 34,48 | 25,31 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 20,52 | 0,00 / 3,71 |
| Lu Gạch | Tàu Mây | P2 trái | 6,40 / -35,24 | 34,48 | 25,31 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 20,52 | 0,00 / 3,71 |
| Lu Gạch | Tàu Mây | P1 trái | 6,40 / -35,24 | 34,48 | 25,31 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 20,52 | 0,00 / 3,71 |
| Lu Gạch | Tàu Mây | P2 phải | -6,40 / -35,24 | 34,48 | 25,31 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 20,52 | 0,00 / 3,71 |
| Pháo | Đền Đỉnh Gió | P1 phải | 16,69 / -33,99 | 34,48 | 27,17 | 0,00 / 3,71 | 13,90 / -27,28 | 27,94 | 21,26 | 0,00 / 3,71 |
| Pháo | Đền Đỉnh Gió | P2 trái | 6,40 / -35,24 | 34,48 | 24,89 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 19,09 | 0,00 / 3,71 |
| Pháo | Đền Đỉnh Gió | P1 trái | 26,77 / -26,10 | 34,48 | 25,19 | 0,00 / 3,71 | 20,93 / -21,78 | 27,94 | 18,96 | 0,00 / 3,71 |
| Pháo | Đền Đỉnh Gió | P2 phải | -6,40 / -35,24 | 34,48 | 24,89 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 19,09 | 0,00 / 3,71 |
| Pháo | Tàu Mây | P1 phải | -6,40 / -35,24 | 34,48 | 24,89 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 19,09 | 0,00 / 3,71 |
| Pháo | Tàu Mây | P2 trái | 6,40 / -35,24 | 34,48 | 24,89 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 19,09 | 0,00 / 3,71 |
| Pháo | Tàu Mây | P1 trái | 6,40 / -35,24 | 34,48 | 24,89 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 19,09 | 0,00 / 3,71 |
| Pháo | Tàu Mây | P2 phải | -6,40 / -35,24 | 34,48 | 24,89 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 19,09 | 0,00 / 3,71 |
| Boomerang | Đền Đỉnh Gió | P1 phải | 16,69 / -33,99 | 34,48 | 18,22 | 0,00 / 3,71 | 13,90 / -27,28 | 27,94 | 12,62 | 0,00 / 3,71 |
| Boomerang | Đền Đỉnh Gió | P2 trái | 6,40 / -35,24 | 34,48 | 15,95 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 10,60 | 0,00 / 3,71 |
| Boomerang | Đền Đỉnh Gió | P1 trái | 26,77 / -26,10 | 34,48 | 16,26 | 0,00 / 3,71 | 20,93 / -21,78 | 27,94 | 10,13 | 0,00 / 3,71 |
| Boomerang | Đền Đỉnh Gió | P2 phải | -6,40 / -35,24 | 34,48 | 15,95 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 10,60 | 0,00 / 3,71 |
| Boomerang | Tàu Mây | P1 phải | -6,40 / -35,24 | 34,48 | 15,95 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 10,60 | 0,00 / 3,71 |
| Boomerang | Tàu Mây | P2 trái | 6,40 / -35,24 | 34,48 | 15,95 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 10,60 | 0,00 / 3,71 |
| Boomerang | Tàu Mây | P1 trái | 6,40 / -35,24 | 34,48 | 15,95 | 0,00 / 3,71 | 4,46 / -28,24 | 27,94 | 10,60 | 0,00 / 3,71 |
| Boomerang | Tàu Mây | P2 phải | -6,40 / -35,24 | 34,48 | 15,95 | 0,00 / 3,71 | -4,46 / -28,24 | 27,94 | 10,60 | 0,00 / 3,71 |
Trong tờ vũ khí, nắm của cả ba món ném nằm cao và sau vai. Với góc và grip catalog, hình Pháo và Boomerang Pow còn lấn vào vùng mặt ở một số ô. Đây là phần cần rà khi duyệt dáng và thứ tự lớp vẽ.

Khung nhả `nem_nha_nhom` đạt 48/48 ca, tính cả biến thể thấp. Lệch lớn nhất là 0,00 đơn vị. Art khi nhả trình hình tại thời điểm vật vừa rời tay.

### Nắm đề xuất và đầu nòng Sấm Sét

`near_fist` dùng hệ đầu vào của khung tay, x phải, y xuống, trước khi renderer áp độ lún 2,0. Nắm mới là dữ liệu hình ảnh. Cả hai khung ngắm ném dùng cùng một nắm đề xuất theo Q10.

| Khung | Nắm đề xuất x / y | Nắm biến thể thấp x / y |
| --- | --- | --- |
| `ban_ngam` | 19,67 / -30,87 | 19,67 / -24,55 |
| `nem_ngam` | -6,40 / -37,24 | -4,46 / -30,24 |
| `nem_ngam_nua` | -6,40 / -37,24 | -4,46 / -30,24 |
Quỳ bắn thử thân nghiêng 0–15° và nắm phía trước vai, trong tầm đốt tay. Nòng lệch 25,47–27,49 đơn vị, 0/8 ca trong ngưỡng 2,00.
Quỳ bắn thấp thử thân nghiêng 0–15° và nắm phía trước vai, trong tầm đốt tay. Nòng lệch 19,24–21,30 đơn vị, 0/8 ca trong ngưỡng 2,00.
## 4. Kiểm luật và dữ liệu cầm

So `MatchRules.muzzle_at()` trước và sau khi thay rig chụp, trong cùng trạng thái trận và hướng. So cả dictionary của `fixed_pose()` với rig gốc. Đây là phép kiểm hồi quy luật và dữ liệu cầm. Lệch hình học nằm ở mục 3.

| Vũ khí | `muzzle_at` bằng tuyệt đối | `fixed_pose` bằng tuyệt đối |
| --- | ---: | ---: |
| Sấm Sét | 8/8 | 8/8 |
| Lu Gạch | 8/8 | 8/8 |
| Pháo | 8/8 | 8/8 |
| Boomerang | 8/8 | 8/8 |
## 5. Hình bao và giới hạn tóc D4

Chiều cao lấy theo hợp hình bao thân và biên alpha đầu từ 32/255. Trần hitbox ở 42 đơn vị trên đường tì. Diện tích giao là cẳng tay và nắm trên hình thân, tính riêng tay gần và xa, theo phép chiếu 2D. Tóc đo phần alpha vượt đường tì cộng mức lún 2,0, theo trục y của PNG 4×.

| Dáng | Cao nam / nữ | Vượt trần nam / nữ | Cẳng tay và nắm đè thân gần / xa (đv²) | Tóc nữ dưới đường tì (đv) | Rút tóc nam / nữ (px 4×) | Alpha nữ cần rút (px) |
| --- | --- | --- | --- | ---: | --- | ---: |
| `nam_cho` | 47,29 / 53,25 | 4,94 / 4,74 | 46,98 / 47,66 | 6,51 | 0,00 / 17,53 | 549 |
| `bo_a` | 49,95 / 53,25 | 7,60 / 7,40 | 0,47 / 0,08 | 3,85 | 0,00 / 6,89 | 130 |
| `bo_b` | 49,95 / 53,25 | 7,60 / 7,40 | 0,08 / 0,47 | 3,85 | 0,00 / 6,89 | 130 |
| `quy_ban` | 63,55 / 63,35 | 21,20 / 21,00 | 0,94 / 0,68 | 0,00 | 0,00 / 0,00 | 0 |
| `quy_nem` | 63,96 / 63,76 | 21,61 / 21,41 | 19,48 / 1,08 | 0,00 | 0,00 / 0,00 | 0 |
| `quy_nha` | 63,96 / 63,76 | 21,61 / 21,41 | 6,82 / 1,08 | 0,00 | 0,00 / 0,00 | 0 |
| `quy_ban_thap` | 57,40 / 57,20 | 14,88 / 14,69 | 0,94 / 0,68 | 0,00 | 0,00 / 0,00 | 0 |
| `quy_nem_thap` | 57,40 / 57,20 | 14,88 / 14,69 | 22,03 / 0,31 | 0,00 | 0,00 / 0,00 | 0 |
| `quy_nha_thap` | 57,40 / 57,20 | 14,88 / 14,69 | 46,97 / 0,31 | 0,00 | 0,00 / 0,00 | 0 |
## 6. Dốc Đền Đỉnh Gió, phương án (a)

P1 thử sườn dốc 38,07°, P2 đối chứng sàn phẳng. Đo điểm sâu nhất trên đường bao của từng giày và cẳng chân gồm gối theo nền va chạm lấy mẫu. Dương là lún, âm là hở theo trục y thế giới. Điểm tì dự kiến là giày gần và gối/cẳng xa. Giày xa đi theo chân gập.

| Dáng | Ghế/hướng | Dốc | Giày gần | Gối/cẳng xa | Giày xa | Gối/cẳng gần |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| `quy_ban` | P1 phải | 38,07° | -3,73 | -1,75 | -6,66 | -3,85 |
| `quy_ban` | P2 trái | 0,00° | 0,00 | -0,02 | -3,30 | -0,66 |
| `quy_ban` | P1 trái | 38,07° | -0,52 | -1,75 | -7,78 | -1,12 |
| `quy_ban` | P2 phải | 0,00° | 0,00 | -0,02 | -3,30 | -0,66 |
| `quy_ban_thap` | P1 phải | 38,07° | -3,81 | -3,36 | -8,51 | -3,58 |
| `quy_ban_thap` | P2 trái | 0,00° | 0,00 | -0,11 | -3,84 | -0,67 |
| `quy_ban_thap` | P1 trái | 38,07° | -0,44 | -0,39 | -6,78 | -1,12 |
| `quy_ban_thap` | P2 phải | 0,00° | 0,00 | -0,11 | -3,84 | -0,67 |
| `quy_nem` | P1 phải | 38,07° | -3,73 | -1,75 | -6,66 | -3,85 |
| `quy_nem` | P2 trái | 0,00° | 0,00 | -0,02 | -3,30 | -0,66 |
| `quy_nem` | P1 trái | 38,07° | -0,52 | -1,75 | -7,78 | -1,12 |
| `quy_nem` | P2 phải | 0,00° | 0,00 | -0,02 | -3,30 | -0,66 |
| `quy_nem_thap` | P1 phải | 38,07° | -3,81 | -3,36 | -8,51 | -3,58 |
| `quy_nem_thap` | P2 trái | 0,00° | 0,00 | -0,11 | -3,84 | -0,67 |
| `quy_nem_thap` | P1 trái | 38,07° | -0,44 | -0,39 | -6,78 | -1,12 |
| `quy_nem_thap` | P2 phải | 0,00° | 0,00 | -0,11 | -3,84 | -0,67 |
Giày gần tiếp xúc nền phẳng. Trên sườn 38,07° vẫn có ca hở tới 3,81 đơn vị ở giày gần. Mức lún sâu nhất đo được là 0,00 đơn vị, trong giới hạn 2,0. Điểm tì trên nền dốc vẫn cần xử lý trước khi duyệt tích hợp.

## 7. Duyệt trước D3

- Chọn mức hông chính hay thấp. Bản thấp đưa đỉnh đầu xuống trong khoảng vượt trần 15 đơn vị. Khung nhả vẫn có vùng cẳng tay/nắm giao thân 6,82 đv² ở bản chính và 46,97 đv² ở bản thấp.
- Chốt nòng Sấm Sét. Nếu lấy nòng trong dáng đã duyệt làm chuẩn, D3 cần đổi `launch_point` để đạt ngưỡng 2,00. Đây là thay đổi luật cần người dùng quyết. Tọa độ nắm đề xuất chỉ đổi cách vẽ.
- Skeleton có đủ góc, FK, neo đầu và tọa độ nắm để D3 đọc. D2 chờ duyệt dáng, quyết định về điểm phóng và xử lý khe hở còn thấy trên dốc.
- Duyệt vùng rút tóc để D4 giữ neo đầu và sửa đuôi tóc. Sprite nguồn vẫn là đầu C0a đã duyệt.
- Phép kiểm hồi quy đạt 32/32 điểm phóng và 32/32 dữ liệu cầm. `ui_smoke_battle.gd` đạt. Có 284 ảnh Godot trên Xvfb.

Lệnh chụp ở gốc worktree là `tools/capture-script.sh res://tools/captures/sd11_mb23_dummy.gd captures/2026-12-18/mb23-tran/out/d2-r2/godot`. Lệnh dựng tờ là `python3 captures/2026-12-18/mb23-tran/out/d2-r2/dung-to.py`.

Tệp của lượt này gồm `tools/captures/sd11_mb23_dummy.gd`, `out/d2-r2/` và dòng D2 trong kế hoạch MB-23, tiến độ và bộ nhớ. Trình vòng 2 xong dừng ở cổng duyệt.
