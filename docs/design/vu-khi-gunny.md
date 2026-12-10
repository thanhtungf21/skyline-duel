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

Các vũ khí Gunny chưa có trong Skyline: Thương Cổ, Boomerang, Búa Minotaure, Kiếm Thánh, Bazooka, Ná Thần, Túc cầu, Búa phá đá, Tên nỏ, AK-48.

## Gợi ý mở rộng và rework

Đây là gợi ý để bàn, chưa phải quyết định. Mọi số đều cần chạy thử trong [`battle/match_rules.gd`](../../battle/match_rules.gd).

1. **Bậc "đặc biệt" theo mẫu SUPER.** Ba chỉ số 145, một chỉ số 25, sát thương 230, Delay cao nhất. Nhận qua thành tựu hoặc nhiệm vụ, không bán, đúng như Gunny. Cách này giữ cân bằng với 9 vũ khí WOW hiện có mà vẫn có món để săn.
2. **Mỗi vũ khí đặc biệt cần một cơ chế riêng.** Dữ liệu gốc gần như không phân biệt chúng. Skyline có thể tự đặt:
   - **Thương Cổ: xuyên.** Giáo bay theo hướng (đúng hình 16/32 hướng), Pow dùng `pierce` như Sấm Sét để xuyên giáp. Góc tới 90° như gunny-online để có đòn cắm thẳng xuống. Pow đổi thành tượng cánh xoay, nổ mặt trời có mặt tượng.
   - **Boomerang: quỹ đạo quay về.** Cả DDTank lẫn gunny-online đều không có cơ chế này, Skyline phải tự thiết kế. Sau đỉnh cầu vồng, đạn quay đầu về phía người ném (thêm một đoạn ngang ngược chiều), trúng được mục tiêu ở hai lượt đi và về, mỗi lần ăn một phần sát thương. Pow là sao sáu cánh: nổ hai lần hoặc tách thành nhiều cánh khi quay về. Cơ chế mới, cần mô phỏng trong `match_rules.gd` và bài test riêng.
   - **Búa Minotaure: đòn tập trung.** Bán kính nhỏ, sát thương cao (như `671`: Power 1,6, Radii 45), không khoét hố lớn. Có chém tím lúc ra đòn (12 frame trong ảnh tham khảo) làm tín hiệu Pow.
3. **Bpow đổi hình bóng.** Theo quy luật ở trên, mỗi vũ khí mới nên có đạn Pow khác hẳn đạn thường, nổ Pow có lõi sáng ở tick 2–6. Ảnh tham khảo cho nhịp 25 tick để tham khảo thời lượng.
4. **Sửa lệch Túi Vũ Khí** (Pow 1 viên trong Skyline, 3 viên trong Gunny) nếu muốn bám gốc. Đây là quyết định luật trận, cần hỏi trước.
5. **Mỗi vũ khí đặc biệt một chủ đề linh vật:** bộ lạc (Thương Cổ), quỷ ngưu (Minotaure), lễ hội (Boomerang, trái tim, pháo hoa hồng). Chủ đề dẫn hướng màu cho cả đạn, nổ và hình cầm tay.

Bước tiếp theo nếu làm: chọn vũ khí, ghi tiêu chí nghiệm thu vào kế hoạch, rồi viết brief concept theo [quy trình yêu cầu trang bị](../workflow/asset-requests.md). Concept phải vẽ mới, chỉ lấy ảnh tham khảo làm đối chiếu.

## Chưa làm

- Chưa có ảnh SWF gốc độ phân giải cao, chỉ có atlas đã thu nhỏ cho điện thoại E72.
- Ảnh cầm tay của nhóm ném (4 frame) là chính viên đạn xoay, không phải tư thế nhân vật.
