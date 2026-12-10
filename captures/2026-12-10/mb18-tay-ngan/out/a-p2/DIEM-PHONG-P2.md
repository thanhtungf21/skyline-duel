# MB-18 P2 · Chỗ cầm và điểm phóng

Đo ở hệ trận 960 × 540, gốc ở chân, X dương sang phải và Y dương xuống. Khi quay trái, đổi dấu X. Δ là khoảng cách Euclid từ điểm hiện tại đến điểm P2. Các góc đối chiếu 15°, 45°, 78° dùng chung để đo hàm điểm phóng, kể cả khi một góc nằm ngoài giới hạn của món.

Chỗ cầm là tọa độ từ góc trên trái sprite đã cắt. Với atlas ống gió, cộng thêm tọa độ region để ra pixel trên art/equipment/weapon.png. Với viên ném dựng từ vector Skyline, tọa độ nằm trên lưới ảnh Pillow. Túi hoặc ống chứa vẫn theo vai trò hiện tại của món.

| Vũ khí | Sprite (rộng × cao) | Chỗ cầm (u; v) | Dáng | Phóng P2 (x; y) | 15° hiện tại / Δ | 45° hiện tại / Δ | 78° hiện tại / Δ |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Ống gió Mây | 329 × 228 | (25,00; 145,00) | 15° | (38,12; −13,11) | (36,03; −16,83) / 4,27 | (31,26; −21,54) / 10,87 | (23,69; −23,01) / 17,50 |
| Ống gió Đồng | 343 × 235 | (15,00; 135,00) | 25° | (38,32; −16,31) | (36,61; −16,99) / 1,84 | (31,68; −21,97) / 8,72 | (23,82; −23,60) / 16,23 |
| Ống gió Đất nung | 365 × 226 | (30,00; 145,00) | 15° | (40,61; −13,90) | (37,77; −17,30) / 4,43 | (32,53; −22,81) / 12,03 | (24,07; −24,77) / 19,80 |
| Ống gió Bạc | 337 × 233 | (40,00; 160,00) | 0° | (37,71; −8,35) | (35,45; −16,68) / 8,63 | (30,84; −21,12) / 14,50 | (23,57; −22,42) / 19,95 |
| Ống gió Cuộn | 350 × 234 | (20,00; 145,00) | 15° | (39,51; −13,23) | (36,61; −16,99) / 4,75 | (31,68; −21,97) / 11,73 | (23,82; −23,60) / 18,81 |
| Lu Gạch | 120 × 70 | (24,00; 45,00) | 0° | (31,00; −17,00) | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 |
| Lựu Đạn | 330 × 201 | (43,00; 123,00) | 15° | (37,07; −13,33) | (34,71; −17,12) / 4,46 | (29,97; −21,13) / 10,54 | (22,84; −21,96) / 16,64 |
| Pháo | 318 × 163 | (42,00; 108,00) | 0° | (40,66; −7,52) | (38,34; −17,62) / 10,36 | (32,87; −23,38) / 17,67 | (24,04; −25,43) / 24,43 |
| Phi Tiêu | 160 × 80 | (34,00; 45,00) | 0° | (31,00; −17,00) | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 |
| Tủ Thuốc | 145 × 80 | (40,00; 42,00) | 0° | (31,00; −17,00) | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 |
| Túi Vũ Khí | 84 × 84 | (35,00; 43,00) | 0° | (31,00; −17,00) | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 |
| Sấm Sét | 319 × 124 | (111,00; 87,00) | 15° | (33,44; −11,45) | (38,54; −16,87) / 7,45 | (33,42; −22,83) / 11,39 | (24,80; −25,27) / 16,30 |
| Tivi Tủ Lạnh | 154 × 196 | (60,00; 8,00) | 80° | (31,00; −17,00) | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 |
| Giỏ Đồ | 84 × 84 | (35,00; 43,00) | 0° | (31,00; −17,00) | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 | (31,00; −17,00) / 0,00 |

## Cách đặt điểm

- **Tám súng.** Điểm P2 bằng nắm T1 cộng vectơ từ chỗ cầm đến nòng, nhân tỷ lệ sprite rồi xoay theo độ nghiêng đã chọn. Dùng mốc đăng ký nòng của BattleWeaponArt và catalog. Cột hiện tại tính trực tiếp từ hold.muzzle_from_grip. Với ống gió, mốc nòng có thể nằm trên mép phải vùng cắt.
- **Sáu món launch: fixed.** Giữ (31; −17) để đường đạn giữ mốc cũ. Khi ném cần một nhịp đưa viên qua mốc phóng. Với Tivi cần nối hiệu ứng từ màn hình đến mốc, kiểm lại khi có tư thế cuối.
- **Boomerang.** Ngoài 14 dòng vì chưa thuộc catalog. Tạm đặt mốc thả chung (31; −17) và đánh dấu trên tờ dáng. Giá trị này đang ở mức concept.
- **Nếu dùng (31; −17) cho cả tám súng**, điểm sinh đạn có thể lùi sâu vào thân súng hoặc lệch khỏi miệng nòng. Khuyến nghị điểm riêng theo nòng với súng và mốc thả chung cho vật ném. Tại cổng B cần kiểm lúc đạn rời nòng, đặc biệt ở góc thấp và mép địa hình.

## Gốc ảnh và lưới

- Pháo, Lựu Đạn, Sấm Sét và Tivi dùng PNG riêng trong art/equipment/arsenal/. Năm ống gió dùng đúng ô atlas của catalog.
- Cầm viên tiêu 160 × 80, viên gạch 120 × 70, viên thuốc 145 × 80, viên của Túi Vũ Khí và Giỏ Đồ 84 × 84. Đây là hình raster Pillow phỏng theo hình đạn trong BattleWeaponArt.projectile và _draw_orb.
- Boomerang lấy b-thuong.png và b-pow.png từ A1. Tọa độ từ ảnh đã tách nền và cắt sát hình theo cùng hàm với bản T1 trước.
  - Boomerang Thường · 978 × 938 · nắm (98,00; 80,00) · chiều lớn nhất 24,42 px · xoay 80°.
  - Boomerang Pow v1 · 839 × 886 · nắm (75,00; 825,00) · chiều lớn nhất 20,86 px · xoay -27°.
