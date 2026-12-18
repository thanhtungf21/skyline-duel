# SD-11 · MB-23 · D2 · Skeleton trận v2

Bản nháp 0,72 để duyệt trên nhánh `sd-11/mb23-dummy`. H = 33 đơn vị trận. Neo đầu C0a lấy từ D1. D3 chờ quyết định ở mục 8.

| Tờ duyệt | Tệp |
| --- | --- |
| Sáu dáng, Tàu Mây và Đền Đỉnh Gió hai hướng | [960 × 540](sau-dang-960.png) · [640 × 360](sau-dang-640.png) |
| Vũ khí, ảnh chồng và nắm phóng lớn 4× | [Vũ khí](vu-khi.png) |
| Đền Đỉnh Gió, thử cách dựng thân trên dốc | [Dốc A/B](doc.png) |
| Vùng tóc cần rút trên PNG 4× | [Tóc D4](dau-gioi-han-toc.png) |
| Dữ liệu và ảnh gốc | [Skeleton v2](skeleton-tran-v2.json) · [Số đo](godot/so-do-chup.json) · [Ảnh Godot](godot/) · [Dựng tờ](dung-to.py) |

## 1. Độ dài đốt ở cỡ 0,72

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

Gốc dựng là hông. Các góc đo từ +x, quay theo chiều kim đồng hồ. Đặt đáy thấp nhất của gối, cẳng chân và giày lên đường tì, lật x khi quay trái, rồi áp `ground_contact`. Bề dày, nắm, giày giữ kích thước T3r. Cổ là `goc_co`. Đầu dùng lọc linear với mipmap trên node đầu, nền dùng thiết lập Arena.

| Đầu | Neo C0a gốc | Neo PNG 4× | Tỉ lệ vẽ |
| --- | --- | --- | --- |
| Nam | [596.0, 684.0] | 69,94 / 130,69 | 0,25 |
| Nữ | [619.0, 687.0] | 75,09 / 129,89 | 0,25 |

## 2. Góc sáu dáng

| Dáng | Thân | Cổ | Đầu | Tay gần | Tay xa | Chân gần | Chân xa |
| --- | ---: | ---: | ---: | --- | --- | --- | --- |
| `nam_cho` | -6 | -40 | 0 | 60 / -80 / -70 | 66 / -75 / -70 | 133 / 230 / 150 | 135 / 180 / 160 |
| `bo_a` | -8 | -45 | 0 | 35 / 15 / 10 | 100 / 10 / 0 | 100 / 185 / 160 | 150 / 200 / 150 |
| `bo_b` | -8 | -45 | 0 | 100 / 10 / 0 | 35 / 15 / 10 | 150 / 200 / 150 | 100 / 185 / 160 |
| `nam_cam` | -6 | -45 | -4 | 4,61 / 170,3 / 109,18 | 100 / -25 / -10 | 130 / 180 / 160 | 132 / 182 / 160 |
| `nua` | -40 | -75 | 0 | 135,66 / 44,36 / 87,08 | 70 / 20 / 20 | 130 / 180 / 180 | 136 / 182 / 180 |
| `quy` | -78 | -90 | 0 | 113,3 / 22,01 / 64,73 | 75 / 30 / 30 | 90 / 180 / 180 | 94 / 180 / 180 |

| Dáng hoặc biến thể | Góc đổi | T3r | D2 | Lý do |
| --- | --- | --- | --- | --- |
| `nam_cam/weapon_cannon` | `tay_g` | 95 / -20 / -10 | 4,61 / 170,3 / 109,18 | Căn nắm khung ngắm bằng IK hai đốt. |
| `nam_cam/weapon_lightning` | `tay_g` | 95 / -20 / -10 | 21,8 / 165,74 / 102,5 | Căn nắm khung ngắm bằng IK hai đốt. |
| `nua/weapon_boomerang` | `than` | -50 | -40 | Căn nắm khung ngắm bằng IK hai đốt. |
| `nua/weapon_boomerang` | `tay_g` | -150 / -110 / -90 | 135,66 / 44,36 / 87,08 | Căn nắm khung ngắm bằng IK hai đốt. |
| `nua/weapon_brick_option` | `tay_g` | -150 / -110 / -90 | 127,51 / 36,16 / 78,9 | Thử dáng nửa để ngắm Lu Gạch theo rig Phi công. |
| `quy/release` | `tay_g` | -160 / -120 / -100 | 102,43 / -16,41 / 38,17 | Căn nắm khung nhả MB-21. |
| `quy/weapon_brick` | `than` | -88 | -78 | Căn nắm khung ngắm bằng IK hai đốt. |
| `quy/weapon_brick` | `tay_g` | -160 / -120 / -100 | 113,3 / 22,01 / 64,73 | Căn nắm khung ngắm bằng IK hai đốt. |

Giữ đốt tay 0,19 H và 0,21 H, giới hạn vai–nắm 0,40 H. IK chọn khuỷu phía dưới đường vươn. Khi cần, thử đổi góc thân trong phạm vi ±10°. Tệp lưu góc riêng của Sấm Sét vì `nam_cam` dùng chung hình thân với Pháo và hai mốc nắm cách nhau 2,49 đơn vị.

## 3. Nắm, vai và điểm nhả

| Vũ khí | Dáng | Khung rig | Bộ đối chứng |
| --- | --- | --- | --- |
| Pháo | `nam_cam` | `nem_ngam` | Nhẫn Giả Gió |
| Sấm Sét | `nam_cam`, góc tay riêng | `ban_ngam` | Phi công |
| Boomerang | `nua` | `nem_ngam` | Nhẫn Giả Gió |
| Lu Gạch | `quy` | `nem_ngam_nua` | Phi công |

Catalog hiện hành khai báo Pháo và Boomerang là `throw`. Nhẫn Giả Gió cho phép dùng khung ném không quỳ ở cả hai ghế. Sấm Sét dùng `shot` và giữ dáng nằm cầm. Lu Gạch dùng đường `kneeling_throw()` của Phi công. Ở lớp ảnh chồng, Model B lấy khung ngắm thật tại cuối khoảng hiển thị của khung đó. Dấu vàng là nắm `fixed_pose()`, dấu lam là nắm FK của dummy.

Mỗi ô ghi độ lệch nắm / vai theo đơn vị trận. Ngưỡng nắm là 0,50. Mốc vai lấy từ SK1 và đi qua transform vẽ hiện hành. Vai được đo để tham khảo.

| Vũ khí | Sân | P1 phải | P1 trái | P2 phải | P2 trái | Kết quả nắm |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| Pháo | Tàu Mây | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | Đạt |
| Pháo | Đền Đỉnh Gió | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | Đạt |
| Sấm Sét | Tàu Mây | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | Đạt |
| Sấm Sét | Đền Đỉnh Gió | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | 0,00 / 15,14 | Đạt |
| Boomerang | Tàu Mây | 0,05 / 18,50 | 0,05 / 18,50 | 0,05 / 18,50 | 0,05 / 18,50 | Đạt |
| Boomerang | Đền Đỉnh Gió | 0,05 / 18,50 | 0,05 / 18,50 | 0,05 / 18,50 | 0,05 / 18,50 | Đạt |
| Lu Gạch | Tàu Mây | 8,54 / 24,21 | 8,54 / 24,21 | 8,54 / 24,21 | 8,54 / 24,21 | **Chưa đạt** |
| Lu Gạch | Đền Đỉnh Gió | 8,54 / 24,21 | 8,54 / 24,21 | 8,54 / 24,21 | 8,54 / 24,21 | **Chưa đạt** |

Lu Gạch ở `nem_nha_nhom` khớp nắm vẽ của tay rig trong 8 ca, lệch lớn nhất 0,00. Điểm nhả `throw_release()` ở (15,00 / -24,25) cách nắm dummy 3,71 đơn vị. Nắm khung nhả rig ở (11,30 / -24,00). Đây là hai mốc riêng của MB-21.

Mẫu thay thế giữ **dáng nửa khi ngắm, quỳ khi nhả** cho Lu Gạch. Số đo FK ở sàn phẳng cho dáng nửa là 0,00 đơn vị lệch nắm. Ở dáng quỳ khi ngắm, vai đến đích dài 21,74 đơn vị dù đã đổi thân 10°, vượt tầm 13,20 đơn vị. Dữ liệu `half_pose_option` là đề xuất D2, tách khỏi bốn cặp chụp chính.

## 4. Kiểm luật và dữ liệu cầm

Lưu `MatchRules.muzzle_at()` và `fixed_pose()` trước khi thay rig. Sau khi thay rig chụp, so lại từng ghế và hướng trên hai sân. Đây là phép kiểm luật và dữ liệu cầm. Phép đo hình học của dummy nằm ở mục 3.

| Vũ khí | Mốc `muzzle_offset()` phẳng | Ca `muzzle_at` bằng tuyệt đối | Ca `fixed_pose` bằng tuyệt đối |
| --- | --- | ---: | ---: |
| Pháo | (21,40, -6,60) | 8/8 | 8/8 |
| Sấm Sét | (29,01, -14,79) | 8/8 | 8/8 |
| Boomerang | (21,40, -6,60) | 8/8 | 8/8 |
| Lu Gạch | (15,00, -22,25) | 8/8 | 8/8 |

`Economy.weapon_config()` cộng 2,0 vào tọa độ y của mốc phóng khi lập cấu hình trận. `muzzle_at()` áp tiếp hướng và góc dốc. Phép so này đạt 32/32 ca điểm phóng và 32/32 ca dữ liệu cầm.

## 5. Hình bao và nền

Chiều cao lấy đỉnh–đáy của hợp hình bao thân và đầu. Vượt trần lấy phần đầu cao hơn y = −42 theo hệ đường tì. Các số sau đo trên sàn phẳng. Hình bao đầu dùng biên alpha D1 từ 32/255.

| Dáng | Cao nam | Vượt trần nam | Cao nữ | Vượt trần nữ | Tóc nữ dưới đường tì | Đáy gối/cẳng chân | Cẳng tay/nắm gần đè hình thân |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `nam_cho` | 47,29 | 4,94 | 53,25 | 4,74 | 6,51 | -1,42 | 46,98 |
| `bo_a` | 49,95 | 7,60 | 53,25 | 7,40 | 3,85 | -1,02 | 0,47 |
| `bo_b` | 49,95 | 7,60 | 53,25 | 7,40 | 3,85 | -1,02 | 0,08 |
| `nam_cam` | 48,17 | 5,82 | 53,94 | 5,52 | 6,42 | -1,66 | 52,55 |
| `nua` | 55,90 | 13,55 | 55,70 | 13,35 | 0,00 | 0,00 | 21,39 |
| `quy` | 63,74 | 21,39 | 63,54 | 21,19 | 0,00 | 0,00 | 30,06 |

Đầu nam và vùng mặt nữ ở trên đường tì. Đuôi tóc nữ đi xuống sàn ở bốn dáng thấp. Đáy gối/cẳng chân bằng 0 khi chạm đường tì. Cột cuối là diện tích đè trong phép chiếu 2D, tính bằng đơn vị trận vuông. Dáng nằm chờ thu tay trước ngực. Khi cầm, các hình khối cẳng tay/nắm vẫn chồng vào ngực ở một số góc và lớp MB-19 che một phần đường biên này. Cần duyệt giao nhau của tay và thân khi lên art. Ở biến thể Sấm Sét, đáy khối nắm qua đường tì 1,69 đơn vị, trong khoảng lún 2,0 của rig. Độ dời hông vẫn theo gối, cẳng chân và giày.

## 6. Giới hạn tóc cho D4

Cắt vùng alpha sâu hơn đường tì cộng 2,0 đơn vị. Đa giác trong `hair_floor_limit` là nửa mặt phẳng đã cắt theo biên PNG 4×. Tờ tô đỏ chỉ những pixel có alpha nằm bên dưới. Giá trị rút là độ sâu đo dọc trục y của PNG.

| Dáng | Nam, px | Nữ, px | Pixel alpha nữ cần rút |
| --- | ---: | ---: | ---: |
| `nam_cho` | 0,00 | 17,53 | 549 |
| `bo_a` | 0,00 | 6,89 | 130 |
| `bo_b` | 0,00 | 6,89 | 130 |
| `nam_cam` | 0,00 | 17,48 | 556 |
| `nua` | 0,00 | 0,00 | 0 |
| `quy` | 0,00 | 0,00 | 0 |

## 7. Dốc Đền Đỉnh Gió

Giữ ghế D1. P1 ở dốc 38,07°, P2 là đối chứng phẳng. A xoay cả thân theo dốc. B giữ nguyên hông và chân, bù độ dốc ở thân, cổ và đầu để giữ góc của dáng phẳng, rồi giải IK nắm gần theo mốc rig đang xoay. Gối và giày trùng giữa A và B vì dùng cùng hông và hình học chân. B giữ nghiêng thân vốn có của dáng nửa và đưa dáng quỳ về gần thẳng đứng.

| Dáng | Ghế/hướng | Dốc | Nắm A | Nắm B | B ≤ 0,50 |
| --- | --- | ---: | ---: | ---: | --- |
| Nửa | P1 phải | 38,07° | 0,05 | 8,91 | Chưa đạt |
| Nửa | P1 trái | 38,07° | 0,05 | 1,49 | Chưa đạt |
| Nửa | P2 phải | 0,00° | 0,05 | 0,05 | Đạt |
| Nửa | P2 trái | 0,00° | 0,05 | 0,05 | Đạt |
| Quỳ | P1 phải | 38,07° | 8,54 | 15,13 | Chưa đạt |
| Quỳ | P1 trái | 38,07° | 8,54 | 0,00 | Đạt |
| Quỳ | P2 phải | 0,00° | 8,54 | 8,54 | Chưa đạt |
| Quỳ | P2 trái | 0,00° | 8,54 | 8,54 | Chưa đạt |

Đề xuất giữ A cho D3. B chỉ đổi cách đặt thân khi vẽ, vẫn đọc mốc luật và mốc rig hiện hành. Ca B vượt ngưỡng cần thay cách đặt vai/thân hoặc chọn lại tư thế và đo tiếp. Điểm phóng vẫn theo luật hiện hành ở cả hai bản.

## 8. Duyệt trước D3

- Duyệt sáu dáng và giới hạn tóc để dùng làm dữ liệu D3/D4. D4 giữ neo đầu và xử lý vùng tóc đỏ.
- Chọn Lu Gạch dùng dáng nửa khi ngắm rồi quỳ khi nhả, hoặc làm lại hình học dáng quỳ khi ngắm. Dáng quỳ được yêu cầu để đối chiếu hiện vượt ngưỡng.
- Chọn Q9. Đề xuất A để giữ điều kiện khớp nắm dễ đạt hơn với các dáng đã căn.

## 9. Tệp và kiểm tra

- `tools/captures/sd11_mb23_dummy.gd` cập nhật kịch bản chụp D1 thành D2.
- `out/d2/` gồm skeleton, bốn loại tờ duyệt, ảnh gốc, số đo, script dựng tờ và ghi chú này.
- Các dòng D2 trong `docs/plan/sd-11-mb23-nhan-vat-tran.md` và `docs/STATUS.md` ghi kết quả và điểm duyệt.
- Xvfb lưu 152 PNG từ viewport Godot ở hai độ phân giải. Kiểm mắt trên ảnh sạch, ảnh chồng, ảnh dốc và tờ tóc. `ui_smoke_battle` đạt.
