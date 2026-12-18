# SD-11 · MB-23 · Tờ trình D2 vòng 3

Bản nháp skeleton trận 0,72 trên nhánh `sd-11/mb23-dummy`. Tờ trình dừng tại D2 để duyệt.

[960×540](nam-dang-960.png) · [640×360](nam-dang-640.png) · [Vũ khí](vu-khi.png) · [Tay 3×](tay-zoom.png) · [Dốc](doc.png) · [Giới hạn tóc](dau-gioi-han-toc.png) · [Skeleton](skeleton-tran-v2.json) · [Số đo Godot](godot/so-do-chup.json)

## 1. Góc và thay đổi từ vòng 2

Góc tuyệt đối tính từ +x, theo chiều kim đồng hồ ở hướng phải. Góc tay lần lượt là bắp, cẳng, nắm. Góc chân lần lượt là đùi, cẳng, bàn chân.

### Góc vòng 3

| Dáng | Thân | Cổ | Đầu | Tay gần | Tay xa | Chân gần | Chân xa |
| --- | --- | --- | --- | --- | --- | --- | --- |
| nam_cho | -6.0 | -40.0 | 0.0 | 60.00 / -80.00 / -70.00 | 66.00 / -75.00 / -70.00 | 133.00 / 230.00 / 150.00 | 135.00 / 180.00 / 160.00 |
| bo_a | -8.0 | -45.0 | 0.0 | 35.00 / 15.00 / 10.00 | 100.00 / 10.00 / 0.00 | 100.00 / 185.00 / 160.00 | 150.00 / 200.00 / 150.00 |
| bo_b | -8.0 | -45.0 | 0.0 | 100.00 / 10.00 / 0.00 | 35.00 / 15.00 / 10.00 | 150.00 / 200.00 / 150.00 | 100.00 / 185.00 / 160.00 |
| quy_ban | -75.0 | -90.0 | 0.0 | 30.12 / 58.85 / -51.00 | -0.35 / 4.66 / -15.00 | 13.00 / 90.00 / 0.00 | 90.00 / 205.00 / 180.00 |
| quy_nem | -82.0 | -90.0 | 0.0 | -97.88 / 168.88 / -147.53 | 37.00 / -18.00 / -8.00 | 13.00 / 90.00 / 0.00 | 90.00 / 205.00 / 180.00 |
| quy_nha | -82.0 | -90.0 | 0.0 | -19.40 / 53.50 / 136.00 | 37.00 / -18.00 / -8.00 | 13.00 / 90.00 / 0.00 | 90.00 / 205.00 / 180.00 |
| quy_ban_thap | -75.0 | -90.0 | 0.0 | 30.12 / 58.85 / -51.00 | -0.35 / 4.66 / -15.00 | -27.00 / 85.00 / 0.00 | 18.00 / 209.00 / 180.00 |
| quy_nem_thap | -84.0 | -90.0 | 0.0 | -97.88 / 168.88 / -147.53 | 37.00 / -18.00 / -8.00 | -27.00 / 85.00 / 0.00 | 18.00 / 209.00 / 180.00 |
| quy_nha_thap | -84.0 | -90.0 | 0.0 | -72.77 / 18.15 / 100.00 | 37.00 / -18.00 / -8.00 | -27.00 / 85.00 / 0.00 | 18.00 / 209.00 / 180.00 |

### Góc đã sửa

| Dáng | Khớp | Vòng 2 | Vòng 3 |
| --- | --- | --- | --- |
| quy_ban | tay_g | 42.86 / -48.43 / -5.71 | 30.12 / 58.85 / -51.00 |
| quy_ban | tay_x | 40.88 / -50.41 / -7.69 | -0.35 / 4.66 / -15.00 |
| quy_nha | tay_g | -43.44 / 71.97 / 90.00 | -19.40 / 53.50 / 136.00 |
| quy_ban_thap | tay_g | 42.86 / -48.43 / -5.71 | 30.12 / 58.85 / -51.00 |
| quy_ban_thap | tay_x | 40.88 / -50.41 / -7.69 | -0.35 / 4.66 / -15.00 |
| quy_nem_thap | than | -75.00 | -84.00 |
| quy_nha_thap | tay_g | -116.40 / 7.92 / 80.00 | -72.77 / 18.15 / 100.00 |
| quy_nha_thap | than | -75.00 | -84.00 |

Tay gần vẽ trên đầu riêng ở dáng gồng ném theo `layers_back_to_front.pose_overrides.quy_nem`, áp dụng cho cả hai mức hông. Vật ném có thể che mặt theo Q10. Khớp cổ, đầu C0a và các độ dài lấy từ D2 vòng 2.

### Độ dài các đốt

| Đốt | H | Nguồn |
| --- | --- | --- |
| ban_chan | 0.2592 | xuong_nv0d × 0.72 |
| ban_tay | 0.2400 | T3r |
| bap_tay | 0.1900 | T3r |
| cang_chan | 0.2232 | xuong_nv0d × 0.72 |
| cang_tay | 0.2100 | T3r |
| co | 0.0720 | xuong_nv0d × 0.72 |
| dui | 0.2808 | xuong_nv0d × 0.72 |
| than | 0.5040 | xuong_nv0d × 0.72 |
| vai | 0.0700 | T3r |

## 2. Nghiệm thu

| Mục | Kết quả |
| --- | --- |
| 2.1 · Tay ném lộ ≥ 50% | Đạt |
| 2.2 · Tay đỡ nòng, tay cò và vùng miệng | Đạt |
| 2.3 · Tay nhả giao thân ≤ 10 đv² và nắm lệch ≤ 0,5 | Đạt |
| 2.4 · Giày gần và gối xa trên dốc P1 | Đạt |
| 2.5 · Tờ dốc dùng cùng số đo với bảng | Đạt |
| 2.6 · Nắm ném sau và trên vai, khuỷu trên vai | Đạt |

### Tay ném

Tỉ lệ lộ đo trên hợp cẳng tay và nắm, trừ phần alpha bị đầu che trên lưới 8 mẫu/đơn vị. Cách A nâng khuỷu và vẽ đầu trên tay. Cách B vẽ tay gần trên đầu. Ảnh sạch `*-thu-a-sach-960.png` trong `godot/` là đối chứng A. Các Δ tính trong hệ quay phải. Khi quay trái Δx màn hình đảo dấu. Δy âm là cao hơn vai.

| Dáng | Ghế | Hướng | A lộ | B lộ | Δx nắm–vai | Δy nắm–vai | Δy khuỷu–vai | 2.6 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| quy_nem | P1 | Phải | 20.81% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |
| quy_nem | P1 | Trái | 20.81% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |
| quy_nem | P2 | Phải | 18.93% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |
| quy_nem | P2 | Trái | 18.93% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |
| quy_nem_thap | P1 | Phải | 19.74% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |
| quy_nem_thap | P1 | Trái | 19.74% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |
| quy_nem_thap | P2 | Phải | 18.06% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |
| quy_nem_thap | P2 | Trái | 18.06% | 100.00% | -11.00 | -7.00 | -6.21 | Đạt |

### Tay giữ Sấm Sét

Độ dài held là chiều rộng ảnh đã nhân tỉ lệ. Trục đi từ nắm cò tới flash đầu nòng. Diện tích giao tính trên texel alpha phần dưới đường mũi của đầu C0a (nam từ y = 114, nữ từ y = 112 trên PNG 4×) khi alpha súng cùng vị trí cũng khác 0. Vị trí nắm cò nằm giữa ngang ngực (trung điểm cổ thân–hông) và neo dưới cằm. Số dương ở cột khuỷu cho biết khuỷu thấp hơn đường vai–nắm. Các phép đo giữ độ lớn khi lật hoặc xoay cả dáng. Giao ở mép khuỷu dưới 0,01 đv² tính là tiếp xúc mép.

| Dáng | Ghế | Held | Dọc trục | Lệch trục | Tay xa trên alpha | Miệng đv² | Y tay cò (cằm → ngực) | Khuỷu dưới đường gần / xa | Cẳng tay giao thân gần / xa đv² |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| quy_ban | P1 | 28.00 | 8.41 | 1.32 | Đạt | 0.00 | -21.56 (-30.53 → -20.12) | 0.28 / 0.15 | 0.0028 / 0.0000 |
| quy_ban | P2 | 28.00 | 8.41 | 1.32 | Đạt | 0.00 | -21.56 (-30.53 → -20.12) | 0.28 / 0.15 | 0.0028 / 0.0000 |
| quy_ban_thap | P1 | 28.00 | 8.41 | 1.32 | Đạt | 0.00 | -15.24 (-24.21 → -13.80) | 0.28 / 0.15 | 0.0028 / 0.0000 |
| quy_ban_thap | P2 | 28.00 | 8.41 | 1.32 | Đạt | 0.00 | -15.24 (-24.21 → -13.80) | 0.28 / 0.15 | 0.0028 / 0.0000 |

### Điểm tì trên dốc

Cả bảng và `doc.png` dùng độ sâu y lớn nhất trên đường bao khối đến đỉnh bậc va chạm cùng x. Cạnh đường bao được chia tại biên bậc. Âm là hở, dương là lún. Giày gần lấy `giay_g`, gối xa lấy đầu gối của khối đùi xa `goi_x`. Ngưỡng P1 là −1,00 tới +2,00.

| Dáng | Ghế | Hướng | Dốc ° | Dời pháp tuyến | Giày gần | Gối xa | Kiểm |
| --- | --- | --- | --- | --- | --- | --- | --- |
| quy_ban | P1 | Phải | 38.07 | +1.25 | -0.31 | -0.76 | Đạt |
| quy_ban | P2 | Trái | 0.00 | +0.00 | +0.00 | -0.02 | Đạt |
| quy_ban | P1 | Trái | 38.07 | +1.25 | +0.66 | -0.76 | Đạt |
| quy_ban | P2 | Phải | 0.00 | +0.00 | +0.00 | -0.02 | Đạt |
| quy_ban_thap | P1 | Phải | 38.07 | +1.50 | -0.02 | -0.70 | Đạt |
| quy_ban_thap | P2 | Trái | 0.00 | +0.00 | +0.00 | -0.11 | Đạt |
| quy_ban_thap | P1 | Trái | 38.07 | +0.00 | -0.32 | -0.34 | Đạt |
| quy_ban_thap | P2 | Phải | 0.00 | +0.00 | +0.00 | -0.11 | Đạt |
| quy_nem | P1 | Phải | 38.07 | +1.25 | -0.31 | -0.76 | Đạt |
| quy_nem | P2 | Trái | 0.00 | +0.00 | +0.00 | -0.02 | Đạt |
| quy_nem | P1 | Trái | 38.07 | +1.25 | +0.66 | -0.76 | Đạt |
| quy_nem | P2 | Phải | 0.00 | +0.00 | +0.00 | -0.02 | Đạt |
| quy_nem_thap | P1 | Phải | 38.07 | +1.50 | -0.02 | -0.70 | Đạt |
| quy_nem_thap | P2 | Trái | 0.00 | +0.00 | +0.00 | -0.11 | Đạt |
| quy_nem_thap | P1 | Trái | 38.07 | +0.00 | -0.32 | -0.34 | Đạt |
| quy_nem_thap | P2 | Phải | 0.00 | +0.00 | +0.00 | -0.11 | Đạt |

## 3. Quyết định chờ

### Điểm phóng Sấm Sét

Tọa độ theo `launch_point` của MatchRules. Gốc tại chân luật, x về trước, y xuống. Đề xuất lấy tâm hình bao các điểm flash quy về hệ này. Mỗi ca mô phỏng một phát thường 45°, lực 50%, gió 0, P1 x = 273 quay phải, P2 x = 420 trên Tàu Mây. Kịch bản tạo MatchRules mới và chạy `fire()` cùng `advance_shot()` tới va chạm hoặc hết lượt bay.

| Hông | Hiện hành | Đề xuất | Dịch x / y | Độ dịch | Lệch flash cũ tối đa | Lệch flash mới tối đa | Điểm rơi cũ → mới |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Chính | 29.01 / -14.79 | 30.92 / -32.98 | 1.91 / -18.19 | 18.29 | 18.77 | 1.45 | 1401.62 / 610.00 → 1416.96 / 610.00 |
| Thấp | 29.01 / -14.79 | 30.92 / -27.29 | 1.91 / -12.50 | 12.64 | 13.81 | 1.68 | 1401.62 / 610.00 → 1412.58 / 610.00 |

Ở dạng giá trị ghi trong catalog, hiện hành là 29.01 / -16.79. Đề xuất hông chính là 30.92 / -34.98 và hông thấp là 30.92 / -29.29. Economy cộng GROUND_SINK 2,00 vào trục y trước khi cấp điểm phóng cho MatchRules.

### Lệch flash sau khi dùng điểm đề xuất

| Sân | Ghế | Hướng | Hông chính / thấp |
| --- | --- | --- | --- |
| den | P1 | Phải | 1.45 / 1.54 |
| den | P2 | Trái | 0.28 / 0.91 |
| den | P1 | Trái | 1.45 / 1.68 |
| den | P2 | Phải | 0.28 / 0.91 |
| tau | P1 | Phải | 0.28 / 0.91 |
| tau | P2 | Trái | 0.28 / 0.91 |
| tau | P1 | Trái | 0.28 / 0.91 |
| tau | P2 | Phải | 0.28 / 0.91 |

### Hông chính và hông thấp

Chiều cao lấy hình bao thân và đầu. Phần vượt tính từ trần hitbox y = −42 tính từ đường tì. Diện tích đè là giao hình bao thân với hợp cẳng tay và nắm từng bên.

| Dáng | Mức hông | Cao nam / nữ | Vượt trần nam / nữ | Đè thân gần / xa đv² | Kiểm |
| --- | --- | --- | --- | --- | --- |
| nam_cho | Chung | 47.29 / 53.25 | 4.94 / 4.74 | 38.93 / 39.78 | Dáng dùng chung |
| bo_a | Chung | 49.95 / 53.25 | 7.60 / 7.40 | 0.47 / 0.08 | Dáng dùng chung |
| bo_b | Chung | 49.95 / 53.25 | 7.60 / 7.40 | 0.08 / 0.47 | Dáng dùng chung |
| quy_ban | Chính | 63.55 / 63.35 | 21.20 / 21.00 | 0.00 / 0.00 | 2.2 · Đạt |
| quy_nem | Chính | 63.96 / 63.76 | 21.61 / 21.41 | 19.45 / 1.08 | 2.1 · Đạt |
| quy_nha | Chính | 63.96 / 63.76 | 21.61 / 21.41 | 2.07 / 1.08 | 2.3 · Đạt · Nắm lệch 0.49 |
| quy_ban_thap | Thấp | 57.40 / 57.20 | 14.88 / 14.69 | 0.00 / 0.00 | 2.2 · Đạt |
| quy_nem_thap | Thấp | 57.85 / 57.65 | 15.36 / 15.16 | 18.75 / 1.39 | 2.1 · Đạt |
| quy_nha_thap | Thấp | 57.85 / 57.65 | 15.36 / 15.16 | 6.65 / 1.39 | 2.3 · Đạt · Nắm lệch 0.49 |

### Q9(a) trên dốc

P1 xoay cả thân theo dốc 38,07° trong [tờ dốc](doc.png). Dốc dùng độ dời pháp tuyến với bộ góc của dáng phẳng. Duyệt điểm phóng, mức hông và phương án xoay trên dốc trước D3.

## 4. Nắm khung và kiểm luật

`muzzle_at()` trước/sau **32/32**. `fixed_pose()` **32/32**. Hai phép kiểm lấy rig hiện hành làm mốc, theo từng sân, ghế, hướng và vũ khí. Nắm đề xuất lưu trong skeleton. Mỗi ô dùng đồ starter của ghế và thay vũ khí. Cột art đo flash với Sấm Sét và tâm vật cầm với món ném. Các cột nhả so với nắm rig `nem_nha_nhom` và với `HandLayer.throw_release()`.

| Món | Sân · Ghế · Hướng | Khung ngắm | Nắm gồng Δ chính / thấp | Art Δ chính / thấp | Nhả Δ nắm chính / thấp | Nhả Δ mốc chính / thấp |
| --- | --- | --- | --- | --- | --- | --- |
| Boomerang | den · P1 · Phải | nem_ngam_nua | 33.51 / 29.29 | 17.39 / 14.68 | 0.49 / 0.49 | 3.22 / 3.22 |
| Boomerang | den · P2 · Trái | nem_ngam_nua | 34.48 / 30.30 | 15.95 / 13.24 | 0.49 / 0.49 | 3.22 / 3.22 |
| Boomerang | den · P1 · Trái | nem_ngam_nua | 33.51 / 30.30 | 15.33 / 12.70 | 0.49 / 0.49 | 3.22 / 3.22 |
| Boomerang | den · P2 · Phải | nem_ngam_nua | 34.48 / 30.30 | 15.95 / 13.24 | 0.49 / 0.49 | 3.22 / 3.22 |
| Boomerang | tau · P1 · Phải | nem_ngam_nua | 34.48 / 30.30 | 15.95 / 13.24 | 0.49 / 0.49 | 3.22 / 3.22 |
| Boomerang | tau · P2 · Trái | nem_ngam_nua | 34.48 / 30.30 | 15.95 / 13.24 | 0.49 / 0.49 | 3.22 / 3.22 |
| Boomerang | tau · P1 · Trái | nem_ngam_nua | 34.48 / 30.30 | 15.95 / 13.24 | 0.49 / 0.49 | 3.22 / 3.22 |
| Boomerang | tau · P2 · Phải | nem_ngam_nua | 34.48 / 30.30 | 15.95 / 13.24 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | den · P1 · Phải | nem_ngam_nua | 33.51 / 29.29 | 26.81 / 24.60 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | den · P2 · Trái | nem_ngam_nua | 34.48 / 30.30 | 25.31 / 23.15 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | den · P1 · Trái | nem_ngam_nua | 33.51 / 30.30 | 24.44 / 22.49 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | den · P2 · Phải | nem_ngam_nua | 34.48 / 30.30 | 25.31 / 23.15 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | tau · P1 · Phải | nem_ngam_nua | 34.48 / 30.30 | 25.31 / 23.15 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | tau · P2 · Trái | nem_ngam_nua | 34.48 / 30.30 | 25.31 / 23.15 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | tau · P1 · Trái | nem_ngam_nua | 34.48 / 30.30 | 25.31 / 23.15 | 0.49 / 0.49 | 3.22 / 3.22 |
| Lu Gạch | tau · P2 · Phải | nem_ngam_nua | 34.48 / 30.30 | 25.31 / 23.15 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | den · P1 · Phải | nem_ngam_nua | 33.51 / 29.29 | 26.32 / 23.06 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | den · P2 · Trái | nem_ngam_nua | 34.48 / 30.30 | 24.89 / 21.67 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | den · P1 · Trái | nem_ngam_nua | 33.51 / 30.30 | 24.28 / 21.46 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | den · P2 · Phải | nem_ngam_nua | 34.48 / 30.30 | 24.89 / 21.67 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | tau · P1 · Phải | nem_ngam_nua | 34.48 / 30.30 | 24.89 / 21.67 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | tau · P2 · Trái | nem_ngam_nua | 34.48 / 30.30 | 24.89 / 21.67 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | tau · P1 · Trái | nem_ngam_nua | 34.48 / 30.30 | 24.89 / 21.67 | 0.49 / 0.49 | 3.22 / 3.22 |
| Pháo | tau · P2 · Phải | nem_ngam_nua | 34.48 / 30.30 | 24.89 / 21.67 | 0.49 / 0.49 | 3.22 / 3.22 |
| Sấm Sét | den · P1 · Phải | ban_ngam | 17.48 / 11.06 | 18.48 / 11.92 | — | — |
| Sấm Sét | den · P2 · Trái | ban_ngam | 18.71 / 12.51 | 18.01 / 11.75 | — | — |
| Sấm Sét | den · P1 · Trái | ban_ngam | 17.48 / 12.51 | 18.77 / 13.81 | — | — |
| Sấm Sét | den · P2 · Phải | ban_ngam | 18.71 / 12.51 | 18.01 / 11.75 | — | — |
| Sấm Sét | tau · P1 · Phải | ban_ngam | 18.71 / 12.51 | 18.01 / 11.75 | — | — |
| Sấm Sét | tau · P2 · Trái | ban_ngam | 18.71 / 12.51 | 18.01 / 11.75 | — | — |
| Sấm Sét | tau · P1 · Trái | ban_ngam | 18.71 / 12.51 | 18.01 / 11.75 | — | — |
| Sấm Sét | tau · P2 · Phải | ban_ngam | 18.71 / 12.51 | 18.01 / 11.75 | — | — |

## 5. Giới hạn tóc D4

| Dáng | Rút tối đa nam / nữ trên PNG 4× |
| --- | --- |
| nam_cho | 0.00 / 17.53 |
| bo_a | 0.00 / 6.89 |
| bo_b | 0.00 / 6.89 |
| quy_ban | 0.00 / 0.00 |
| quy_nem | 0.00 / 0.00 |
| quy_nha | 0.00 / 0.00 |
| quy_ban_thap | 0.00 / 0.00 |
| quy_nem_thap | 0.00 / 0.00 |
| quy_nha_thap | 0.00 / 0.00 |

Vùng đỏ gồm texel alpha nằm dưới đường tì cộng 2 đơn vị trên dáng phẳng.

## 6. Tệp bàn giao

- `tools/captures/sd11_mb23_dummy.gd` dựng, đo và chụp dummy.
- `out/d2-r3/` gồm sáu tờ ảnh, skeleton, script dựng tờ, tờ trình và ảnh Godot gốc.
- Dòng D2 trong `docs/plan/sd-11-mb23-nhan-vat-tran.md` và `docs/STATUS.md`.

`check_archive_refs.py` sạch. `ui_smoke_battle.gd` báo ba kiểm tra HUD đạo cụ ở dòng 139, 141 và 149. Cả ba cũng báo trên worktree đích trước khi áp vòng 3.
