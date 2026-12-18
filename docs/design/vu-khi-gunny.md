# Vũ khí Gunny: thông số, hình đạn và gợi ý mở rộng

Trang này so sánh 19 vũ khí trong Gunny Java (gunny-online-main) với dữ liệu DDTank 4.1. Mỗi vũ khí có ba nhóm thông tin: chỉ số trang bị, thông số đạn và cách đạn đổi hình khi Bpow. Cuối trang có phần đối chiếu với 9 vũ khí hiện có của Skyline Duel và gợi ý thêm vũ khí hoặc làm lại vũ khí cũ. Đây là căn cứ khi chọn và thiết kế vũ khí mới. Các quyết định số liệu đã chốt nằm ở [kế hoạch SD-11](../plan/sd-11-equipment.md).

## Nguồn

| Nguồn | Commit | Dùng cho |
|---|---|---|
| [gunny-online-main](https://github.com/khang001108/gunny-online-main/tree/65a65c7c599a550249f15be5bfb136cac5163145) | `65a65c7` | Ảnh: `client/assets2/weapon-combat-<id>.dat` (định dạng GWC1), `weapon<id>.png`, `carry/bullet/trail<id>.png` (10–19), `minotaure-launch.dat`. Luật: `backend/src/Battle.java`, `CombatBalance.java`, `BalanceSettings.java`, `WeaponCatalog.java`. Ghép mã đạn: `client/tools/weapon_combat_assets.py` (`PAIRS`, `IMPACT_PAIRS`) |
| [DDTank41](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924) | `7fcb552` | `Tank.Request/BallList.xml` (thông số đạn), `bombconfig.xml` (TemplateID → mã đạn), `TemplateAlllist.xml` (tên, bốn chỉ số, Property). Ba XML nén zlib |
| DDTank41, mã nguồn | `7fcb552` | Nghĩa của Property: `Source Flash/src/ddt/view/tips/GoodTip.as:572` (P5–P6 là góc), `Game.Logic/Living.cs` `getHertAddition` (P7 là sát thương gốc, cường hóa ×1,1 mỗi cấp), `Game.Logic/Phy/Object/Player.cs:2493` (P8 là Delay sau mỗi phát) |

Không repo nào có ảnh SWF gốc (`image/bomb/bullet/`, `image/bomb/blastout/`, `image/arm/`). Tác giả gunny-online dựng atlas từ thư mục `D:/gunny/Resource` trên máy riêng. Muốn lấy ảnh gốc thì mở `Resource.rar` của bộ Gunny 3.8, xem [cách tra nguồn](gunny-reference-sources.md#nên-tra-nguồn-nào).

## Ảnh tham khảo

Ảnh xuất từ gunny-online-main là tài nguyên của Gunny/DDTank, và repo này chưa có giấy phép. Vì vậy ảnh chỉ lưu ở `captures/gunny-vu-khi-tham-khao/` trên máy làm việc, không commit, không đưa vào `art/`. Chỉ dùng ảnh để tham khảo hình khối, nhịp chuyển động và ý tưởng. Tài sản của Skyline phải vẽ mới và qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

Thư mục gồm:
- `tong-quan.png`: bảng 19 vũ khí, mỗi vũ khí một hàng.
- Mỗi vũ khí một thư mục `NN-<tên>/`:
  - `dan.png`: đạn thường và Bpow, 16 hướng.
  - `vet-bay.png`: vệt bay, 3 mức mờ.
  - `cam-tay.png`: ảnh cầm tay.
  - `no.png`: 25 tick nổ.
  - 4 ảnh GIF và `atlas-goc.png`.
- Ảnh riêng của Minotaure là 12 frame chém lúc ra đòn Bpow.
- `thong-so.csv` chứa toàn bộ bảng ở trang này.
- `cong-cu/` có script dựng lại toàn bộ thư mục trong khoảng 40 giây, kèm `BallList.xml`, `bombconfig.xml`, `TemplateAlllist.xml` đã giải zlib.

Nếu mất thư mục, dựng lại theo định dạng bên dưới.

### Định dạng gói ảnh GWC1

Định dạng này được đọc ở `WeaponCombatArt.readPack` và ghi ở `pack()` trong `weapon_combat_assets.py`. Cấu trúc gói:

1. Mở đầu: 4 byte `GWC1`, rồi 1 byte cho số phần, luôn là 8.
2. Tám bảng frame. Mỗi bảng có `u16` số frame, theo sau là các chỉ số vùng ảnh kiểu `u16`. Tám bảng theo thứ tự: đạn thường, đạn Bpow, vệt thường, vệt Bpow, cầm thường, cầm Bpow, nổ thường, nổ Bpow.
3. Bảng vùng ảnh: `u16` số vùng, rồi mỗi vùng 6 giá trị `i16`.
   - `x, y, w, h`: vị trí và kích thước vùng, tính bằng pixel logic.
   - `dx, dy`: vị trí góc trên trái so với tâm frame.
4. Phần còn lại là ảnh PNG atlas. Ảnh trong `assets1` dùng tỉ lệ 1, ảnh trong `assets2` dùng tỉ lệ 2 so với tọa độ logic.

Các frame giống hệt nhau dùng chung một vùng ảnh.

Số frame thường gặp:
- Đạn: 16 hướng.
- Vệt bay: 3 mức mờ × 16 hướng.
- Nổ: 25 tick.
- Cầm tay: 4 frame cho vũ khí ném, 100 frame cho vũ khí bắn.

Các ngoại lệ:
- Đạn Bpow của Tủ thuốc có 80 frame (5 pha).
- Đạn của Sấm sét có 80 frame.
- Đạn của Ná Thần có 64 frame.
- Đạn Bpow của Minotaure có 48 frame (3 frame lửa).
- Ảnh cầm tay của Thương Cổ có 128 frame.

## Bảng 1 · Chỉ số trang bị DDTank 4.1

Lấy bậc gần với Skyline nhất: bậc WOW cho 0–9, 13, 14 (catalog Skyline đang dùng đúng các bộ số này), bản thường hoặc SUPER cho vũ khí còn lại. Cột +10, +12, +15 tính theo `getHertAddition`: `round(P7 × 1,1^cấp − P7) + P7`.

| ID | Vũ khí | Template | Tên DDTank | Pic | Công | Thủ | Nhanh | May | Góc (P5–P6) | ST gốc (P7) | Delay (P8) | +10 | +12 | +15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | Lựu đạn | 7016 | WOW-Lựu đạn | Sbomb | 44 | 275 | 33 | 66 | 55–70 | 220 | 2 | 571 | 690 | 919 |
| 1 | Pháo | 7015 | WOW-Pháo | Sbombpack | 275 | 66 | 44 | 33 | 20–50 | 225 | 1 | 584 | 706 | 940 |
| 2 | Tủ thuốc | 7021 | Wow Tủ thuốc | SOPSbox | 143 | 33 | 198 | 44 | 15–60 | 220 | 3 | 571 | 690 | 919 |
| 3 | Lu gạch | 7019 | Wow Lu gạch | Sbrick | 198 | 143 | 33 | 44 | 20–65 | 220 | 1 | 571 | 690 | 919 |
| 4 | Tủ lạnh (TV) | 7023 | Wow TV, tủ lạnh | Stelevision | 104 | 105 | 104 | 105 | 50–70 | 220 | 5 | 571 | 690 | 919 |
| 5 | Phi tiêu | 7017 | WOW-Phi tiêu | Sdart | 66 | 33 | 275 | 44 | 15–50 | 220 | 3 | 571 | 690 | 919 |
| 7 | Giỏ đồ | 7020 | Wow GIỎ ĐỒ | Sfruit | 44 | 33 | 143 | 198 | 20–65 | 220 | 4 | 571 | 690 | 919 |
| 8 | VIP Thương Cổ | 70361 | Thương cổ | pike2 | 174 | 174 | 174 | 30 | 15–65 | 230 | 5 | 597 | 722 | 961 |
| 9 | Sấm sét | 7018 | WOW-Sấm sét | Selectricbar | 33 | 44 | 66 | 275 | 25–60 | 220 | 4 | 571 | 690 | 919 |
| 10 | Búa phá đá | 7001 | Búa phá đá | axe | 16 | 100 | 10 | 24 | 25–60 | 175 | 5 | 454 | 549 | 731 |
| 11 | Tên nỏ | 7002 | Tên nỏ | bow | 100 | 24 | 16 | 10 | 35–65 | 175 | 1 | 454 | 549 | 731 |
| 12 | AK-48 | 7003 | AK-48 | gun | 100 | 48 | 18 | 15 | 35–60 | 185 | 1 | 480 | 581 | 773 |
| 13 | Túi vũ khí | 7022 | Wow Túi vũ khí | Sclosestool | 44 | 198 | 33 | 143 | 20–65 | 220 | 2 | 571 | 690 | 919 |
| 14 | Túc cầu | 7039 | WOW-Túc cầu | SFootball | 198 | 143 | 33 | 44 | 20–65 | 220 | 5 | 571 | 690 | 919 |
| 15 | Boomerang | 7035 | Boomerang | boomerang | 145 | 25 | 145 | 145 | 15–65 | 230 | 5 | 597 | 722 | 961 |
| 16 | Kiếm Thánh | 7031 | SUPER-Kiếm Thánh | keris | 145 | 25 | 145 | 145 | 15–65 | 242 | 5 | 628 | 759 | 1011 |
| 17 | Bazooka | 7032 | SUPER-Bazooka | bazooka | 145 | 145 | 145 | 25 | 15–65 | 242 | 5 | 628 | 759 | 1011 |
| 18 | Ná Thần | 7040 | WOW-Ná Thần | Sslingshot | 198 | 33 | 44 | 143 | 45–70 | 220 | 5 | 571 | 690 | 919 |
| 19 | Búa Minotaure | 7037 | Búa Minotaure | ghostaxe | 25 | 145 | 145 | 145 | 15–65 | 230 | 5 | 597 | 722 | 961 |

Các bậc khác cùng loại trong `TemplateAlllist.xml`:

| Loại | Thường | VIP | WOW | SUPER / LEGEND |
|---|---|---|---|---|
| Thương Cổ | 7036 `pike` 145/145/145/25, P7 230 | — | — | 7026 SUPER `pike` P7 242; 70361 / 70261 `pike2` 174/174/174/30, P7 230 / 242 |
| Boomerang | 7035, P7 230 | — | — | 7024 SUPER, P7 242 |
| Búa Minotaure | 7037, P7 230 | — | — | 7027 SUPER, P7 242 |
| Ná Thần | — | — | 7040 198/33/44/143, góc 45–70 | 7041 SUPER 145/145/25/145, 7051 LEGEND 155/155/25/155 P7 247 |
| Kiếm Thánh | — | — | — | 7031 SUPER; 7057 "Kiếm bá tước" 175/35/155/155, P7 247 |
| Bazooka | — | — | — | 7032 SUPER; 7056 "Chân-Pháo nghịch thiên" (cùng số) |
| Pháo | 7103 150/36/24/18 | 7006 250/60/40/30 | 7015 | 7117 Super 303/73/48/36, P7 250 |

## Bảng 2 · Thông số đạn trong BallList.xml (DDTank41)

Mỗi ô ghi "thường / Bpow". Mã đạn theo `PAIRS` của gunny-online, đã khớp `bombconfig.xml`.

| ID | Vũ khí | Đạn thường/Bpow | Nổ thường/Bpow | Power | Radii | Amount (số viên) | SpinV | FlyingPartical | Âm bắn-nổ |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Lựu đạn | 101/111 | 101/111 | 1/1.3 | 55/65 | 1/1 | 90/0 | 1/2 | 023-087 / 069-088 |
| 1 | Pháo | 161/171 | 161/171 | 1/0.6 | 55/45 | 1/3 | 0/0 | 7/8 | 025-087 / 083-088 |
| 2 | Tủ thuốc | 341/351 | 341/351 | 1/1.5 | 55/65 | 1/1 | 0/0 | 34/204 | 111-103 / 112-104 |
| 3 | Lu gạch | 381/391 | 381/391 | 1/1.5 | 55/65 | 1/1 | 90/0 | 27/26 | 116-107 / 113-105 |
| 4 | Tủ lạnh (TV) | 321/331 | 321/331 | 1/1.5 | 55/65 | 1/1 | 0/0 | 28/29 | 110-100 / 109-099 |
| 5 | Phi tiêu | 121/131 | 121/131 | 1/1.5 | 55/65 | 1/1 | 180/180 | 3/4 | 029-089 / 079-090 |
| 7 | Giỏ đồ | 401/411 | 401/411 | 1/0.5 | 55/65 | 1/3 | 90/90 | 33/32 | 114-102 / 114-101 |
| 8 | VIP Thương Cổ | 482/492 | 481/491 | 1/1.5 | 55/55 | 1/1 | 0/0 | 40/81 | 115-106 / 113-105 |
| 9 | Sấm sét | 141/151 | 141/151 | 1/0.6 | 55/65 | 1/3 | 0/0 | 6/16 | 035-091 / 081-092 |
| 10 | Búa phá đá | 20/21 | 20/20 | 1/1.5 | 55/65 | 1/1 | 0/0 | 9/12 | 033-095 / 075-095 |
| 11 | Tên nỏ | 18/19 | 18/18 | 1/1.5 | 50/59 | 1/1 | 0/0 | 14/15 | 021-094 / 073-094 |
| 12 | AK-48 | 22/23 | 22/23 | 1/1.5 | 55/65 | 1/1 | 0/0 | 17/18 | 031-087 / 071-088 |
| 13 | Túi vũ khí | 361/371 | 361/371 | 1/0.5 | 55/65 | 1/3 | 0/0 | 31/30 | 115-106 / 108-098 |
| 14 | Túc cầu | 261/271 | 261/271 | 1/1.5 | 55/65 | 1/1 | 0/0 | 278/284 | 116-107 / 113-105 |
| 15 | Boomerang | 461/471 | 461/471 | 1/1.5 | 55/65 | 1/1 | 60/90 | 38/79 | 029-089 / 079-090 |
| 16 | Kiếm Thánh | 221/231 | 221/231 | 1/1.5 | 55/65 | 1/1 | 0/0 | 261/267 | 111-103 / 112-104 |
| 17 | Bazooka | 241/251 | 241/251 | 1/1.3 | 55/65 | 1/1 | 0/0 | 252/255 | 023-087 / 069-088 |
| 18 | Ná Thần | 281/291 | 282/291 | 1/1.5 | 55/65 | 1/1 | 0/0 | 294/294 | 021-166 / 073-166 |
| 19 | Búa Minotaure | 661/671 | 661/671 | 1/1.6 | 55/45 | 1/1 | 60/0 | 86/90 | 116-107 / 123-122 |

Mọi đạn có `Wind` 240, `Weight` 70, `Mass` 10, `DragIndex` 1, `IsSpin` false, `ActionType` 0. Không có trường nào mô tả đường bay đặc biệt (quay về, xuyên, nảy).

Mã máy chủ DDTank41 cũng không có đường bay riêng cho Boomerang, Thương Cổ hay Minotaure. Đã kiểm tra ở `7fcb552`:
- `Game.Logic/BallMgr.cs` `GetBallType` chỉ tách các đạn đặc biệt: băng (1, 56, 99), bay (3), hồi máu (5, 59, 64, 97, 98, 120, 10009), World Cup (110, 117), bắt côn trùng (128, 129). Mọi mã khác, gồm 461/471, 481/491/492, 661/671, đều là `BombType.Normal`.
- Đạn thường bay theo cùng một mô hình vật lý: `BombObject` tính từng bước Euler từ khối lượng, lực cản và gió.
- Không có tệp `.cs` nào nhắc tới mã đạn, mã mẫu (7024, 7035) hay chữ "boomerang".

Vì vậy, ba vũ khí này trong DDTank chỉ khác nhau ở hình, số liệu `BallList` và chỉ số trang bị.

## Bảng 3 · Luật trong gunny-online-main

Đây là bản làm lại cho điện thoại Java, không phải luật gốc. Nguồn: `Battle.java` (`baseDamage`, `baseRadius`, `weaponMinAngle/MaxAngle`, `gravity`, `windStep`, `isThrown`, `directionalProjectile`, `projectileSpinStep`), `CombatBalance.projectileDamage` (Bpow ×1,7, ba tia ×0,6), `BalanceSettings.weaponAttack` (cường hóa: `ST × (cấp+1) / 2`).

| ID | Vũ khí | Nhận | Kiểu | Góc | ST gốc | ST Bpow (×1,7) | Bán kính | BK Bpow | Trọng lực | Gió | Hình đạn thường | Hình đạn Bpow | +10 | +12 | +15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | Lựu đạn | Shop (mặc định) | bắn | 20–65 | 290 | 493 | 15 | 20 | 11 | gió/7 | xoay /2 tick | hướng bay | 1595 | 1885 | 2320 |
| 1 | Pháo | Shop 650 | ném | 15–60 | 390 | 663 | 10 | 20 | 11 | gió/9 | xoay /10 tick | xoay /10 tick | 2145 | 2535 | 3120 |
| 2 | Tủ thuốc | Shop 950 | ném | 20–75 | 300 | 510 | 10 | 20 | 10 | gió/5 | hướng bay | hướng bay | 1650 | 1950 | 2400 |
| 3 | Lu gạch | Shop 450 | ném | 10–90 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /2 tick | xoay /10 tick | 1815 | 2145 | 2640 |
| 4 | Tủ lạnh (TV) | Shop 550 | ném | 15–70 | 370 | 629 | 17 | 22 | 14 | gió/11 | xoay /2 tick | xoay /10 tick | 2035 | 2405 | 2960 |
| 5 | Phi tiêu | Shop 800 | ném | 0–90 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /2 tick | xoay /2 tick | 1815 | 2145 | 2640 |
| 7 | Giỏ đồ | Shop 700 | ném | 10–80 | 315 | 535 | 14 | 20 | 12 | gió/8 | xoay /10 tick | xoay /10 tick | 1732 | 2047 | 2520 |
| 8 | VIP Thương Cổ | Nhiệm vụ Tà Thần Siêu khó | ném | 20–90 | 410 | 697 | 12 | 20 | 11 | gió/7 | hướng bay | xoay /10 tick | 2255 | 2665 | 3280 |
| 9 | Sấm sét | Shop 1200 | bắn | 15–90 | 330 | 561 | 12 | 20 | 11 | gió/7 | hướng bay | hướng bay | 1815 | 2145 | 2640 |
| 10 | Búa phá đá | Shop 180 | ném | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /2 tick | xoay /2 tick | 1815 | 2145 | 2640 |
| 11 | Tên nỏ | Shop 220 | bắn | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | hướng bay | hướng bay | 1815 | 2145 | 2640 |
| 12 | AK-48 | Shop 300 | bắn | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | hướng bay | hướng bay | 1815 | 2145 | 2640 |
| 13 | Túi vũ khí | Shop 250 | ném | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /10 tick | xoay /10 tick | 1815 | 2145 | 2640 |
| 14 | Túc cầu | Shop 280 | ném | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /10 tick | xoay /10 tick | 1815 | 2145 | 2640 |
| 15 | Boomerang | TT: Vua bắn ngược ×50 | ném | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /10 tick | xoay /10 tick | 1815 | 2145 | 2640 |
| 16 | Kiếm Thánh | TT: Kỹ thuật siêu phàm ×30 | ném | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | hướng bay | hướng bay | 1815 | 2145 | 2640 |
| 17 | Bazooka | TT: BPOW thành công ×100 | bắn | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | hướng bay | hướng bay | 1815 | 2145 | 2640 |
| 18 | Ná Thần | TT: Tự tay hạ 100 địch | ném | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /2 tick | xoay /2 tick | 1815 | 2145 | 2640 |
| 19 | Búa Minotaure | TT: Hạt nhân thần chưởng ×20 | ném | 20–65 | 330 | 561 | 12 | 20 | 11 | gió/7 | xoay /2 tick | hướng bay | 1815 | 2145 | 2640 |

ID 6 (Cung) bị loại khỏi `WeaponCatalog.valid`. "TT" là thành tựu ở `docs/WEAPON-ACHIEVEMENTS-HF53.md`. "Vua bắn ngược" là danh hiệu trong trận của riêng gunny-online, không liên quan đường bay boomerang. Theo `CombatTracker.java:79`, danh hiệu được trao khi đạn được phóng ngược chiều nhân vật đang quay mặt (góc qua đỉnh đầu) và trúng kẻ địch đứng sau lưng. Mở Boomerang cần đạt danh hiệu này 50 lần, với bất kỳ vũ khí nào. Vũ khí 10–19 dùng chung giá trị mặc định của `Battle.java`: khác nhau chỉ ở ảnh, mã đạn và cách vẽ. gunny-online không có cơ chế riêng nào cho Boomerang, Thương Cổ hay Minotaure, trừ hiệu ứng chém lúc ra đòn Bpow của Minotaure (chỉ là hình).

Cường hóa: gunny-online tăng tuyến tính (+15 = 8 lần +1), DDTank tăng mũ 1,1 (+15 ≈ 4,2 lần gốc). Skyline đã chọn công thức DDTank ở [kế hoạch SD-11](../plan/sd-11-equipment.md).

## Phân tích hình: biến đổi thường → Bpow

Ảnh đối chiếu: `tong-quan.png`, `NN-<tên>/dan.png` và `no.png` trong thư mục ảnh tham khảo.

| ID | Vũ khí | Đạn thường | Đạn Bpow | Nổ thường → Bpow | Kiểu biến đổi |
|---|---|---|---|---|---|
| 0 | Lựu đạn | Lựu đạn tròn đen, ngòi lửa | Bom dài có đuôi, đầu đỏ, bay theo hướng | Nổ lửa cam → nổ to, vòng sáng trắng | Đổi vật, nặng hơn |
| 1 | Pháo | Pháo nổ vàng | Pháo thăng thiên, lửa đuôi | Nổ lửa → nổ lửa nhỏ hơn (3 viên) | Cùng vật, chia ba |
| 2 | Tủ thuốc | Dao mổ | Kéo phẫu thuật, 80 frame = 5 pha × 16 hướng: kéo xoay mở rồi phóng thành vệt sáng xanh | Chớp tím nhỏ → vệt sáng chéo | Đổi dụng cụ cùng chủ đề |
| 3 | Lu gạch | Viên gạch đỏ | Thùng quà gói nơ | Bụi tối → bụi tối lớn | Đổi vật bất ngờ |
| 4 | Tủ lạnh | Tivi đỏ | Tủ lạnh xanh | Tia điện xanh → điện vàng xanh | Cùng chủ đề, vật to hơn |
| 5 | Phi tiêu | Một phi tiêu bạc | Ba phi tiêu vàng ghép | Nổ hồng → nổ lửa | Nhân bản trong một viên |
| 7 | Giỏ đồ | Cà chua | Bắp cải/sầu riêng xanh | Mảnh vụn cam → mảnh vụn vàng | Đổi trái, 3 viên |
| 8 | Thương Cổ | Giáo xanh lá, mũi cánh cam (32 hướng khi cầm) | Tượng đá xám có bốn cánh vàng, xoay | Nổ xanh lá có đầu thú vàng mờ → mặt trời vàng chói, giữa là mặt tượng | Vũ khí → linh vật bộ lạc |
| 9 | Sấm sét | Tia điện trắng | Tia điện hồng tím | Cầu điện xanh → điện tím | Đổi màu, 3 tia |
| 10 | Búa phá đá | Búa gỗ | Búa sắt lớn | Vòng bụi đen (chung cả hai) | Đổi chất liệu |
| 11 | Tên nỏ | Mũi tên lửa vàng | Mũi tên băng xanh | Tia sáng trắng (chung) | Đổi nguyên tố |
| 12 | AK-48 | Đạn có vệt gió | Đạn trắng vệt dài hơn | Khói → khói lửa | Tăng cấp hiệu ứng |
| 13 | Túi vũ khí | Cái bô thông | Đầu gấu vàng | Bụi nâu → bụi vàng | Đổi vật bất ngờ, 3 viên |
| 14 | Túc cầu | Quả bóng | Khung thành bay | Vòng sáng tròn → lưới | Vật → bối cảnh của vật |
| 15 | Boomerang | Boomerang cam có quầng | Sao vàng sáu cánh, tâm trái tim hồng | Pháo hoa hồng → pháo hoa hồng to | Một cánh → nhiều cánh hợp thể |
| 16 | Kiếm Thánh | Kiếm bạc bay ngang | Kiếm lửa đỏ | Xoáy tím → xoáy vàng tối | Thêm nguyên tố lửa |
| 17 | Bazooka | Đạn lửa vàng | Tên lửa có đuôi lửa | Nổ lửa → mảnh vụn sáng | Tăng cấp |
| 18 | Ná Thần | Gà vàng lộn vòng (64 frame = 4 pha × 16 hướng) | Gà vàng bọc lửa và lông bay (64 frame) | Khói có gà → khói có gà, đỏ hơn | Cùng nhân vật, to hơn |
| 19 | Búa Minotaure | Rìu xám xoay | Cầu lửa hồng 3 frame, bay theo hướng | Nổ xanh vàng có đầu quỷ → nổ hồng đỏ lớn | Vũ khí → năng lượng + chém tím lúc ra đòn |

Ba quy luật lặp lại:

1. **Bpow đổi vật, không chỉ phóng to.** 14 trên 19 vũ khí đổi hình đạn hẳn khi Bpow. Người chơi nhận ra Bpow từ hình bóng đạn trước khi thấy số.
2. **Nổ Bpow sáng và ấm hơn.** Nổ thường thiên khói, bụi, màu lạnh. Nổ Bpow có lõi trắng hoặc vàng chói ở tick 2–6 rồi tan thành hạt. Thương Cổ là ví dụ rõ nhất: nổ thường là đầu thú mờ trong khói xanh, nổ Bpow là mặt trời vàng có mặt tượng.
3. **Ba vũ khí "thần thoại" dùng linh vật.** Thương Cổ (tượng cánh, mặt thú), Minotaure (đầu quỷ), Boomerang (sao trái tim). Cả ba đều không bán, nhận qua thành tựu hoặc nhiệm vụ khó.

## Phân tích chỉ số

- **Mẫu phân bổ bốn chỉ số.** WOW dùng 275/66/44/33 (một chỉ số chính), 198/143/44/33 (hai chỉ số chính) và 104/105/104/105 (cân bằng). SUPER dùng 145/145/145/25: ba chỉ số đều, một chỉ số bị bỏ. Thương Cổ `pike2` là SUPER × 1,2 (174/174/174/30). Boomerang bỏ Thủ, Thương Cổ bỏ May, Minotaure bỏ Công, Bazooka bỏ May.
- **Sát thương gốc theo bậc.** Thường 175–185, WOW 220–225, vũ khí đặc biệt 230, SUPER 242, LEGEND 247, Super 250. Chênh lệch nhỏ. Sức mạnh chủ yếu đến từ chỉ số và cường hóa.
- **Delay là cái giá.** Pháo, Lu gạch, Tên nỏ, AK có Delay 1. TV, Túc cầu và mọi vũ khí đặc biệt có Delay 5. Vũ khí đặc biệt đổi chỉ số cao lấy lượt chậm hơn.
- **Hai kiểu Bpow.**
  - Ba viên chia sức (`Amount` 3, `Power` 0,5–0,6): Pháo, Giỏ đồ, Sấm sét, Túi vũ khí.
  - Một viên mạnh (`Power` 1,3–1,6): mọi vũ khí còn lại.
  - Minotaure Bpow mạnh nhất (1,6) nhưng bán kính nhỏ nhất (45), tức là một đòn tập trung. Thương Cổ Bpow giữ bán kính 55 như thường.
- **Góc.** Thương Cổ, Lu gạch, Phi tiêu, Sấm sét mở tới 90° trong gunny-online. Ở DDTank, Thương Cổ chỉ 15–65, giống các vũ khí đặc biệt khác. Lựu đạn (55–70), TV (50–70), Ná Thần WOW (45–70) là nhóm góc cao hẹp.

## So với Skyline Duel hiện tại

[`equipment/catalog.json`](../../equipment/catalog.json) có 9 vũ khí trận: Lu Gạch, Lựu Đạn, Pháo, Phi Tiêu, Tủ Thuốc, Túi Vũ Khí, Sấm Sét, Tivi Tủ Lạnh, Giỏ Đồ.
- Bốn chỉ số lấy đúng bậc WOW. Sát thương 220/225 khớp P7.
- Pow 3 tia có ở Pháo, Sấm Sét, Giỏ Đồ.
- **Lệch:** Túi Vũ Khí của Skyline Pow một viên, còn DDTank `371` có `Amount` 3.
- Góc Skyline đã chỉnh riêng (ví dụ Lựu Đạn 45–78, TV 50–76), không theo P5–P6.

Các vũ khí Gunny chưa có trong Skyline: Thương Cổ, Kiếm Thánh, Bazooka, Ná Thần, Túc cầu, Búa phá đá, Tên nỏ, AK-48.

## Gợi ý mở rộng và rework

Đây là gợi ý để bàn, chưa phải quyết định. Mọi số đều cần chạy thử trong [`battle/match_rules.gd`](../../battle/match_rules.gd).

1. **Bậc "đặc biệt" theo mẫu SUPER.** Ba chỉ số 145, một chỉ số 25, sát thương 230, Delay cao nhất. Nhận qua thành tựu hoặc nhiệm vụ, không bán, đúng như Gunny. Cách này giữ cân bằng với 9 vũ khí WOW hiện có mà vẫn có món để săn.
2. **Mỗi vũ khí đặc biệt cần một cơ chế riêng.** Dữ liệu gốc gần như không phân biệt chúng. Skyline có thể tự đặt:
   - **Thương Cổ: xuyên.** Giáo bay theo hướng (đúng hình 16/32 hướng), Pow dùng `pierce` như Sấm Sét để xuyên giáp. Góc tới 90° như gunny-online để có đòn cắm thẳng xuống. Pow đổi thành tượng cánh xoay, nổ mặt trời có mặt tượng.
   - **Boomerang: không quay về (chốt 2026-12-10).** Cả DDTank lẫn gunny-online đều không có đường bay quay về, và người dùng không muốn thêm. Boomerang bay cầu vồng như vật ném khác. Nét riêng nằm ở đạn xoay, Pow "một cánh → nhiều cánh hợp thể" (hình của Skyline, không chép sao tim của Gunny), pháo hoa lễ hội và hố Pow rộng hơn hố thường (`471`: Radii 65 so với 55). Brief concept: `captures/2026-12-10/vu-khi-boomerang/BRIEF.md` (không commit).
   - **Búa Minotaure: đòn tập trung.** Bán kính nhỏ, sát thương cao (như `671`: Power 1,6, Radii 45), không khoét hố lớn. Có chém tím lúc ra đòn (12 frame trong ảnh tham khảo) làm tín hiệu Pow.
3. **Bpow đổi hình bóng.** Theo quy luật ở trên, mỗi vũ khí mới nên có đạn Pow khác hẳn đạn thường, nổ Pow có lõi sáng ở tick 2–6. Ảnh tham khảo cho nhịp 25 tick để tham khảo thời lượng.
4. **Sửa lệch Túi Vũ Khí** (Pow 1 viên trong Skyline, 3 viên trong Gunny) nếu muốn bám gốc. Đây là quyết định luật trận, cần hỏi trước.
5. **Mỗi vũ khí đặc biệt một chủ đề linh vật:** bộ lạc (Thương Cổ), quỷ ngưu (Minotaure), lễ hội (Boomerang, trái tim, pháo hoa hồng). Chủ đề dẫn hướng màu cho cả đạn, nổ và hình cầm tay.

Bước tiếp theo nếu làm: chọn vũ khí, ghi tiêu chí nghiệm thu vào kế hoạch, rồi viết brief concept theo [quy trình yêu cầu trang bị](../workflow/asset-requests.md). Concept phải vẽ mới, chỉ lấy ảnh tham khảo làm đối chiếu.

## Rà Pháo, Lựu Đạn, Sấm Sét theo dữ liệu Gunny (2026-12-10)

Ba món demo, đối chiếu với các bảng trên. Mã đọc ở `battle/match_rules.gd`, `equipment/battle_weapon_art.gd`, `battle/arena.gd` và `equipment/catalog.json` trên nhánh `sd-11/tho-va-trung-don`. Đây là danh sách vấn đề để bàn, chưa sửa gì.

### Số liệu Pow

Sát thương Pow lên một mục tiêu khi mọi viên trúng, chưa tính giáp và chí mạng:

| Vũ khí | Skyline | Bội số | DDTank (`BallList`) | gunny-online |
|---|---|---|---|---|
| Lựu Đạn | 220 × 1,24 = 273 | ×1,24 | ×1,3 | ×1,7 |
| Pháo | 3 × 225 × 0,52 × 1,5 = 527 | ×2,34 | 3 × 0,6 = ×1,8 | 3 × 0,6 × 1,7 = ×3,06 |
| Sấm Sét | 3 × 220 × 0,52 × 1,49 = 511 | ×2,32, thêm xuyên 65% giáp | ×1,8 | ×3,06 |

1. **Pow ba viên mạnh gần gấp đôi Lựu Đạn.** Ở DDTank, Pow ba viên mạnh hơn Pow một viên khoảng 1,4 lần (1,8 so với 1,3). Ở Skyline, con số này là 1,9 lần. Thêm hai điều làm khoảng cách rộng hơn:
   - **Ba viên hội tụ.** `spread_speed_scales` chỉnh tốc độ hai viên bên để cả ba rơi gần điểm giữa (giới hạn 17% tốc độ). DDTank để ba viên tỏa ra, nên chỉ trúng đủ khi bắn gần.
   - **Mỗi viên tung chí mạng riêng.** Sấm Sét có May 275, khả năng chí mạng mỗi viên khoảng 24% (Lựu Đạn khoảng 17%, Pháo khoảng 10%). Pow Sấm Sét có ba lần tung và xuyên 65% giáp. Lựu Đạn có Thủ 275 (giáp khoảng 22%), nên chính là món bị xuyên nhiều nhất.

   Ước tính Pow trúng đủ lên người cầm Lựu Đạn, có tính giáp và chí mạng trung bình: Sấm Sét khoảng 540, Pháo khoảng 430, Lựu Đạn khoảng 230. Lựu Đạn đổi lại được hố to và Thủ cao, nhưng Pow của nó gần như không đáng dùng.
   Hướng sửa (cần chọn):
   - Giảm hệ số mỗi viên từ 0,52 xuống 0,4 cho Pháo và Sấm Sét (ra ×1,8 như DDTank).
   - Hoặc bỏ hội tụ khi Pow để ba viên tỏa như x3.
   - Hoặc tăng Pow Lựu Đạn lên ×1,5 kèm hố Pow rộng hơn (DDTank `111` Radii 65 so với 55).
2. **Trường `pow` mang hai nghĩa.** Với món một viên, `pow` là bội số cả phát. Với món ba viên, `pow` nhân thêm vào mỗi viên, còn hệ số 0,52 nằm cứng trong `_launch_round` (`0.52 if three_way`). Đọc catalog thấy "Pháo ×1,5" mà thật ra là ×2,34. Nên tách thành `pow` (bội số) và `pow_shot_scale` (hệ số mỗi viên) trong `combat`, hoặc ghi tổng bội số vào mô tả món.
3. **Pow không đổi hố của món một viên.** `crater` chỉ giảm ×0,7 khi Pow ba viên. Lựu Đạn Pow (ngư lôi) khoét hố bằng bom thường. DDTank tăng Radii khi Bpow ở mọi món một viên.
4. **Góc.** Lựu Đạn 45–78° (DDTank 55–70°), Pháo 20–65° (DDTank 20–50°, gunny-online 15–60°), Sấm Sét 20–65° (DDTank 25–60°, gunny-online 15–90°). Pháo thiên góc thấp trong Gunny, ở Skyline mất đặc trưng này vì trùng góc với Sấm Sét.
5. **Delay theo vũ khí chưa có.** DDTank có P8 riêng: Pháo 1, Lựu Đạn 2, Sấm Sét 4. Skyline tính delay từ Nhanh và Công/10, nên Pháo (Công 275) lại chậm hơn Sấm Sét (Công 33), ngược với gốc. Muốn bám gốc thì thêm `delay` vào `combat` và cộng trong `turn_delay`.

### Hình và cách vẽ

6. **Pow Pháo và Sấm Sét chỉ phóng to.** `beam_shot` dùng cùng texture, nhân 1,4 và thêm quầng. Quy luật 1 (Bpow đổi hình bóng) mới có ở Lựu Đạn (bom → ngư lôi). Gunny đổi Pháo nổ thành pháo thăng thiên, đổi tia trắng thành tia hồng tím.
7. **Ba viên Pow vẽ chồng thành một.** `beam_shot` không dùng `lane` hay `flight.scale`, và ba viên hội tụ, nên trên sân trông như một viên. Kế hoạch SD-11 đã ghi "độ chồng của bó tia" là việc còn mở. Giỏ Đồ đã có cách tách bằng màu theo `lane`.
8. **Nổ Pow thiếu lõi sáng.** `pow_impact` của Pháo là vòng cam kèm tia, của Sấm Sét là vòng kèm hồ quang. Cả hai không có lõi trắng-vàng ở đầu (quy luật 2). Lõi chỉ đến từ nổ thường (`progress < 0.36`). Ngư lôi Lựu Đạn thì có lõi.
9. **Màu Pháo lệch sprite.** Sprite Pháo đỏ (ống pháo hoa, chốt 2026-12-04), đạn đỏ-cam, nhưng `ITEMS.cannon.color` vẫn là xanh `#75d6f6`. Mảnh văng ở `impact` lấy màu này, nên Pháo nổ ra chấm xanh.
10. **Sấm Sét dùng hai bảng màu.** Đạn và đuôi xanh lơ (`SHOT_ART.lightning.trail` `#59e9ff`). Chớp nòng, nhánh đuôi, nổ và Pow dùng vàng (`ELECTRIC` `#ffd326`). Hào quang Nộ HK-2 lại là trắng viền xanh. Cần chọn một màu cho đạn thường và một màu khác hẳn cho Pow.
11. **Hình tia khác hình người dùng đã chốt.** Người dùng đã chốt hình tia ở HK-3 (kế hoạch SD-11): một dải, không nhánh, nhọn hai đầu, giữ hình suốt đời tia. `lightning_tail` vẫn có nhánh và đổi hình 12 lần/giây. `_arc` có nhánh (`fork`). HK-3 ghi rõ người dùng sẽ dùng hình này để rework Sấm Sét.
12. **Vẽ đạn rải ở ba nơi.**
    - Pháo và Sấm Sét: texture `SHOT_ART` cùng `beam_shot`.
    - Lựu Đạn: `bomb` và `torpedo` vẽ bằng mã.
    - Nổ Pow Lựu Đạn: `_draw_torpedo_blast` nằm trong `arena.gd`, còn nổ Pow hai món kia nằm trong `WeaponArt`.

    `arena.gd` cũng rẽ nhánh cứng theo tên (`blast.id in ["cannon", "lightning"]`, `id == "grenade"`). Nhánh `"cannon"` và `"lightning"` trong `WeaponArt.projectile` không còn ai gọi: `battle_avatar.gd` chỉ gọi với kiểu `kit`/`quiver`. Nên gom về một bảng trong `WeaponArt`, mỗi món khai báo đạn thường, đạn Pow, vệt, nổ và nổ Pow. Khi đó món mới như Boomerang chỉ cần thêm dữ liệu, không thêm nhánh.
13. **Ngư lôi không có vòng +ST.** `bomb` có vòng vàng khi có đạo cụ sát thương, `torpedo` thì không.

**Đã làm 2026-12-10:** mục 1 theo cách A + C (mỗi viên 0,40 qua trường `pow_shot_scale`, Pow Lựu Đạn ×1,5) và mục 2 (trường dữ liệu, tooltip ghi tổng). Chi tiết ở [kế hoạch SD-11](../plan/sd-11-equipment.md). Mục 3 làm cùng ngày: trường `pow_crater` trong `combat` nhân hố khi Pow một viên, Lựu Đạn đặt 1,2 (hố 47 thành 56). Món chưa đặt giữ hố thường. Pow ba viên và đạo cụ tỏa vẫn ×0,7. Cùng ngày làm thêm mục 9 (`ITEMS.cannon.color` thành đỏ cam `#f0603c`) và mục 12: arena chỉ gọi `WeaponArt.shot`, `trail_point`, `blast`; nổ Lựu Đạn chuyển vào `WeaponArt` (`bomb_blast`, `torpedo_blast`), bỏ nhánh Pháo và Sấm Sét không dùng trong `projectile`. Ảnh chụp trước và sau khớp từng pixel ở phần đạn và nổ. Vệt Sấm Sét vẫn gom đường bay trong arena (`_draw_lightning_tails`) vì cần lịch sử vệt.

Thứ tự gợi ý: 1–3 (cân bằng, cần quyết định của người dùng và cập nhật `tests/match_rules_items.gd`). Tiếp theo là 9 và 12 (sửa nhanh, không đổi hình đã duyệt). 6–8, 10, 11 là đổi hình, cần đi qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

## Tư thế cầm và che mặt (người dùng chốt 2026-12-11)

- **Che mặt không sao, miễn tư thế cầm hợp lý.** Dáng cầm cố định của vũ khí (súng, vật ném) được phép chồng vùng đầu. Tư thế hợp lý nghĩa là: tay đúng chiều dài ma-nơ-canh P2, nắm ngang ngực hoặc dưới cằm, vật nằm ở chỗ người thật sẽ ôm hoặc cầm, không treo lơ lửng, không vặn tay. Không được che hai nắm tay hay điểm nhả.
- **Số đo vẫn ghi** (px chồng vùng đầu ở 960, 640, ×4) để theo dõi, nhưng không còn là điều kiện duyệt. Tiêu chí 0 px của MB-18 chỉ còn là tham khảo.
- **Áp dụng cho:** Lu Gạch (bao Pow đầy gạch ôm ngực, che 19 px² ở dáng A, không cần hạ 4 px), Búa Minotaur, và mọi vật ném lớn sau này (Tivi Tủ Lạnh, Giỏ Đồ, Túi Vũ Khí).
- Mẫu quy trình: [mẫu vũ khí A1](../skills/skyline-equipment-art/prompts/weapon.md#a1--chọn-dáng). Bản ghi quyết định ở [MB-18](../plan/sd-11-model-b-migration.md).

## Dáng niệm lực: chuẩn Sấm Sét và Lu Gạch (người dùng chốt 2026-12-18)

Khi niệm lực (ngắm và giữ lực), **mọi vũ khí đều quỳ**. Kiểu cầm theo `hold.hand.action` trong [`equipment/catalog.json`](../../equipment/catalog.json), mỗi kiểu có một món chuẩn:

| `action` | Kiểu | Món chuẩn | Dáng khi niệm lực |
| --- | --- | --- | --- |
| `shot` | Ngắm bắn | **Sấm Sét** (`weapon_lightning`) | Quỳ. Hai tay cầm vũ khí ở phía trước như cầm súng, nòng theo góc bắn |
| `throw` | Ném | **Lu Gạch** (`weapon_brick`) | Quỳ. Tay ném giơ ra sau như đang gồng lực, vật ném ở sau hoặc trên đầu. Lúc nhả theo mốc nhả MB-21 |

- **Vật ném được che mặt** (chốt 2026-12-18): khi gồng lực, vật ném (gạch, Boomerang, Pháo…) giơ lên che mắt hoặc mặt là đúng thiết kế. Không dời nắm ném để lộ mặt. Tay ném vẫn phải nhìn thấy được.
- **Pháo là món ném** (`throw`), dùng dáng Lu Gạch. Không lấy Pháo làm chuẩn ngắm bắn. Boomerang cũng là món ném.
- Thiết kế hoặc duyệt dáng cầm của món mới thì đối chiếu với món chuẩn cùng `action`. Brief và prompt vũ khí ghi tên món chuẩn.
- Phạm vi: nhân vật trận chibi v2 ([MB-23](../plan/sd-11-mb23-nhan-vat-tran.md#5-quyết-định), Q10), từ D2. Rig Model B hiện hành chưa theo chuẩn này: món ném chỉ quỳ ở thân `HandLayer.can_kneel()` (Nhẫn Giả Gió không quỳ), còn món bắn dùng khung `ban_ngam` dáng nằm.
- Chuẩn này thay phần dáng cầm của quyết định 2026-12-04 "Pháo làm mẫu bắn có độ giật" ([ba vũ khí demo](../plan/sd-11-equipment.md#ba-vũ-khí-chính-của-demo)). Ngoại hình và Pow của Pháo giữ nguyên.

## Hố hình thang của Lu Gạch (người dùng chốt 2026-12-11)

Hố của Lu Gạch **không tròn** mà là hình thang nông, giống vết gạch nện: **miệng 56 px, đáy 42 px (75% miệng), sâu 24 px**, hai thành xiên, miệng nằm cao hơn điểm nổ một phần ba độ sâu. `combat.crater` = 28 (nửa miệng), `combat.crater_depth` = 24. Diện tích khoảng 1.180 px², nhỏ hơn hố tròn bán kính 32 cũ (3.217 px²); bán kính sát thương 82 px giữ nguyên. Pow một viên giữ hố thường (`pow_crater` mặc định 1); Pow ba viên và vật phẩm tỏa nhân 0,7 cho cả miệng và độ sâu. Ảnh Gunny không có hình hố nào để đối chiếu (`ball.xml` ID 3 ghi `Crater=""`), nên hình thang là thiết kế của Skyline. Mã: `MatchRules._cut_platform`, `rainbow.gdshader`; kiểm bằng `_test_trapezoid_crater` trong `tests/match_rules_items.gd`.

## Nhịp bắn và ném: Sấm sét, Lu gạch (tra 2026-12-11)

Tra để chọn nhịp ra đòn cho Skyline. **Đã chốt N1 (2026-12-11):** lấy đà trong lúc tích lực, đạn ra ngay khi thả; làm trong MB-19 (`equipment/hand_layer.gd`). Sấm sét đại diện nhóm bắn, Lu gạch đại diện nhóm ném. Cả hai bản Gunny chỉ cho vũ khí hiện trên tay **sau khi bấm bắn**. Lúc ngắm và tích lực, nhân vật vẫn ở dáng thường.

### Gunny 4.1 (DDTank41 `7fcb552`)

- **Bắn hay ném theo đạn**, không theo vũ khí: trường `ActionType` trong `BallList.xml`. Lu gạch 381 và 391 có `ActionType="0"` (ném). Sấm sét 141 và 151 có `ActionType="1"` (bắn).
- **Dãy khung thân**, 25 khung/giây, số là chỉ số khung trong tờ hình của nhân vật:

  | Pha | Bắn | Ném |
  | --- | --- | --- |
  | Chuẩn bị | `SHOWGUN` 19, 20, 21, 21, 21 | `SHOWTHROWS` 28, 29, 30, 30, 30 |
  | Ra đòn | `SHOT` 22, 23, 26, 27 | `THROWS` 31, 32, 33, 34, 35 |
  | Thu | `HIDEGUN` 27 | `HIDETHROWS` 35 |

- **Trình tự sau khi máy chủ báo bắn.** `__shoot` xếp liền `PrepareShootAction` rồi `ShootBombAction`.
  1. Thân chạy dãy chuẩn bị. Clip `shootMovie<mã đạn>` nhảy tới nhãn `start`.
  2. Thân chạy dãy ra đòn. Clip nhảy tới `shot`.
  3. Đạn sinh khi dãy ra đòn chạy hết (`executeImp`), cùng lúc phát âm bắn. Tính từ lúc bấm, bắn mất 9 khung (360 ms), ném mất 10 khung (400 ms).
  4. Chờ `shootInterval` 24 khung (khoảng 1 s; bắn nhiều phát thì giảm còn 12, 9, 5), rồi chạy dãy thu. Clip về `end`.
- **Hình vũ khí** có hai phần. Lớp `arm` (`_recordStyle[6]`) vẽ cùng chỉ số khung với thân. Clip `shootMovie<mã đạn>` thêm hiệu ứng. Repo không có SWF của lớp và clip này, nên chưa đếm được khung clip.

[Dãy khung](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L49-L65) · [Chuẩn bị](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/PrepareShootAction.as#L71-L91) · [Ra đòn và thu](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/actions/ShootBombAction.as#L49-L116) · [Nhận lệnh bắn](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GamePlayer.as#L653-L667) · [`SHOOT_INTERVAL`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/model/Player.as#L50)

### gunny-online-main (`65a65c7`)

- **Bắn hay ném theo vũ khí**: `Battle.isThrown`. Lu gạch (id 3) là ném, Sấm sét (id 9) là bắn. Một tick dài 33 ms (`BattlePlaybackPacer.NORMAL_MS`).
- **Hình cầm tay** (`StudioWeaponPose.frame`): súng có 4 pha × 25 góc = 100 hình. 25 góc là 13 mức góc dương (bước 7,5°) và 12 mức góc âm. Vật ném chỉ có 4 hình, là chính viên đạn ở 4 góc xoay. Sấm sét có thêm lớp tay phủ ở cả 4 pha (`ARM`).
- **Sấm sét.** Bấm bắn là đạn ra ở tick sau, Pow ra cả 3 tia một lúc. Sau đó giữ dáng bắn 8 tick (khoảng 270 ms) qua khung thân 10→15 (pha 0, 0, 1, 1, 2, 2, 2, 3), rồi về dáng đứng. **Súng không giật thật**: ở cùng góc, 4 pha dùng chung một hình súng (`MUZZLE` cũng không đổi), điểm cầm cố định (−2, −7). Khác biệt chỉ là tay và thân lệch khoảng 1 px giữa các khung, cộng chấm chớp nòng xanh `#8ceaff` trong 3 tick đầu (`attackTicks ≥ 6`). Lớp `studio-arm` vẽ lại tay đè lên báng súng.
- **Lu gạch.** Lấy đà 6 tick (`THROW_WINDUP`, 200 ms) theo pha 0, 0, 1, 1, 2, 2, rồi ném. Sau đó thân giữ khung 21 (pha 3) trong 8 tick, vật trên tay ẩn vì viên gạch đã bay. **Phần xoay** gồm 4 hình viên gạch ở 4 góc khác nhau. Điểm cầm đi theo `THROW_HAND_X/Y`: (−10, −7) thấp sau lưng, rồi (−5, −9) giơ dọc ngang mặt, rồi (−1, −8) đưa ra trước. Một ô 4×4 của thân vẽ đè lên chỗ cầm (`restoreHandClip`). Chú thích trong mã ghi dãy này lấy từ khung 32→35 của bản PC.

[`unitAnimation`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/PhoneCanvas.java#L2943-L2956) · [`fire` và `emit`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/Battle.java#L278) · [`StudioWeaponPose`](https://github.com/khang001108/gunny-online-main/blob/65a65c7c599a550249f15be5bfb136cac5163145/client/src/StudioWeaponPose.java)

### So với Skyline và gợi ý

Skyline rút vũ khí trong lúc tích lực (0,18–0,23 s, hằng `MOTION` trong `equipment/battle_avatar.gd`). Đạn ra ngay khi thả (`MatchRules.fire` gọi `_launch_round`), sau đó giữ 0,09–0,13 s rồi thu.

| | Gunny 4.1 | gunny-online | Skyline hiện tại |
| --- | --- | --- | --- |
| Từ lúc bấm tới lúc đạn ra | bắn 360 ms, ném 400 ms | bắn 33 ms, ném 200 ms | 0 ms |
| Thời gian còn hiện vũ khí sau khi đạn ra | khoảng 1 s | 270 ms | 0,27–0,38 s |
| Hình cần vẽ | 14 khung thân cho mỗi áo, cộng clip vũ khí | 4 pha cho mỗi vũ khí, súng thêm 25 góc | không cần thêm: rig dựng động tác |
| Đổi luật trận | có (trễ đạn) | có với ném (trễ 200 ms) | không |

- **Dễ làm nhất: theo gunny-online, chỉ lấy phần hình.** Bắn giữ nguyên đạn ra ngay, thêm chớp nòng 3 tick và giữ dáng bắn khoảng 270 ms (gunny-online gần như không có giật). Với ném, dùng 4 góc xoay của vật trên tay, ẩn vật lúc thả và giữ tay ở tư thế cuối thêm 270 ms. Chỉ sửa `battle_avatar.gd`, không đụng `match_rules.gd`.
- **Cơ chế tốt nhất cho Skyline: giữ đạn ra ngay khi thả.** Pha lấy đà và chuẩn bị nằm trong lúc tích lực, như bản hiện tại. Cả hai bản Gunny đều làm đạn ra trễ sau khi bấm. Trễ 200–400 ms làm cú thả lực có cảm giác chậm. Muốn có trễ thì phải đổi luật trận và mạng.
- **Gunny 4.1 khó làm nhất.** Mỗi áo cần thêm 14 khung thân, và lượt đứng chờ 1 s sau mỗi phát làm trận chậm. Chỉ nên mượn thứ tự chuẩn bị, ra đòn, thu.

GIF so nhịp lưu ở `captures/2026-12-11/gunny-ban-nem/`, không commit vì có ảnh Gunny: `sam-set-thuc.gif`, `sam-set-cham.gif`, `lu-gach-thuc.gif`, `lu-gach-cham.gif`. Mỗi GIF có hình cầm tay gunny-online theo từng tick ở góc 45°, viên đạn bay ra và ba thanh thời gian. Thanh Gunny 4.1 chỉ có nhịp, không có hình, vì repo thiếu tờ hình thân. Bản `cham` chạy chậm 4 lần. Thêm `sam-set-nhan-vat-*.gif`, `lu-gach-nhan-vat-*.gif` và `*-khung.png` ghép đủ thân (`bot-look-0`), vật cầm, lớp tay và chớp nòng theo đúng thứ tự vẽ của `PhoneCanvas`.

## Chưa làm

- Chưa có ảnh SWF gốc độ phân giải cao, chỉ có atlas đã thu nhỏ cho điện thoại E72.
- Ảnh cầm tay của nhóm ném (4 frame) là chính viên đạn xoay, không phải tư thế nhân vật.
