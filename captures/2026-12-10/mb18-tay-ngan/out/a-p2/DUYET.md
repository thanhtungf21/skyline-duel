# MB-18 · P2 · Cổng A

**Chờ người dùng duyệt.**

Khuyến nghị **Pháo 0°, Lựu Đạn, Sấm Sét và Ống gió Mây 15°**. Dùng hai khung thân cầm có tay vẽ liền trên mỗi áo, một cho súng và một cho vật ném. Hiện **cung chia độ có kim** cạnh nhân vật, dùng đồng hồ góc ở đáy để chỉnh. Cả tám dáng chính đề xuất đạt 0 px ở hai hướng và hai lưới.

## Tờ concept và số đo

| Tờ | Nội dung |
| --- | --- |
| [Súng T1](01-sung-t1.png) | Pháo, Lựu Đạn, Sấm Sét, Ống gió Mây ở 0°/15°/25°, quay phải và trái |
| [Vật ném T1](02-vat-nem-t1.png) | Phi Tiêu, Lu Gạch, Boomerang Thường và Pow v1, quay phải và trái |
| [Tám món còn lại](03-mon-con-lai.png) | Bốn biến thể ống gió, Tủ Thuốc, Túi Vũ Khí, Tivi Tủ Lạnh, Giỏ Đồ |
| [Tay ghép và tay liền](04-tay-lien-va-tay-ghep.png) | Phi công cầm Pháo và Phi Tiêu, kèm tờ thân [súng](than-cam-sung-x4.png) và [ném](than-cam-nem-x4.png) |
| [Dáng nằm](05-dang-nam.png) · [Chính diện](06-chinh-dien.png) | T1 chống cằm và số đo nắm tay Phi công ở mặt trước |
| [Cỡ trận 960×540](07-co-tran-960.png) · [640×360](07-co-tran-640.png) · [Chi tiết ×3](07-co-tran-chi-tiet-x3.png) | Pháo, Lựu Đạn, Phi Tiêu, Boomerang ở góc ngắm 45°, có tay cũ đặt cạnh. Chi tiết cắt từ [bản dựng 2880×1620](07-nguon-2880.png) |
| [Điểm phóng 14 món](DIEM-PHONG-P2.md) · [Đếm vùng đầu](chong-vung-dau.csv) | Chỗ cầm, điểm phóng, độ dời ở 15°/45°/78° và 48 dòng đo alpha |
| [Thước cạnh nhân vật](HUD-THUOC-NGAM.md) | Ba phương án ở hai cỡ, ba góc, hai hướng và hai trạng thái lượt, kèm sáu mục phân tích HUD |

Dựng bằng Pillow từ sprite Skyline và nguồn Boomerang A1, dùng lại rig T1 và mặt nạ MB-17 của vòng trước. Tay hiện tại trên tờ cỡ trận là bản ghép theo hình và tọa độ MB-13. Boomerang dùng tay dài mẫu vì món này chưa có trong game. Đã thử chụp nguồn so sánh hiện tại bằng Godot, nhưng Xvfb không mở được socket trong môi trường này. Tờ cỡ trận dùng bản ghép Pillow.

## Tỉ lệ T1 và vùng đầu

| Mốc | Theo H | Px ở 960×540 |
| --- | ---: | ---: |
| H từ đỉnh sọ tới cằm | 1 H | 33,00 |
| Vai → tâm nắm | 0,45 H | 14,85 |
| Bắp tay | 0,20 H | 6,60 |
| Cẳng tay đến cổ tay | 0,18 H | 5,94 |
| Đường kính nắm | 0,22 H | 7,26 |

Vai gần (3,5; −5,75) từ chân. Tâm nắm súng (18,32; −4,90), tâm nắm vật ném (18,16; −8,10). Dáng ném co cẳng tay về phía ngực bằng góc khớp và đưa tâm nắm cao hơn 3,20 px, vẫn dùng tầm với T1.

Đếm giao giữa lớp vũ khí sau biến đổi và vùng đầu MB-17, trước khi ghép tay hay đầu che lên. Mọi pixel alpha > 0 đều được đếm. Lưới ×4 dựng riêng ở độ phân giải gấp bốn theo mỗi trục. Vùng đầu và vũ khí cùng lật, nên kết quả hai hướng đối xứng. Mỗi ô dưới ghi **số px ở 960 / số px trên lưới ×4**.

| Vũ khí | 0° | 15° | 25° | Dáng đề xuất |
| --- | ---: | ---: | ---: | --- |
| Pháo | **0 / 0** | 6 / 67 | 11 / 158 | 0°. Nắm hông sau ống pháo |
| Lựu Đạn | 0 / 0 | **0 / 0** | 0 / 2 | 15°. Ở 0° đáy vũ khí xuống sàn 1,75 px |
| Sấm Sét | 3 / 21 | **0 / 0** | 0 / 3 | 15°. Vẫn cầm ở phần báng |
| Ống gió Mây | 0 / 0 | **0 / 0** | 7 / 99 | 15°. Ở 0° đáy ảnh xuống sàn 1 px |
| Phi Tiêu | **0 / 0** | — | — | Viên tiêu nằm ngang, giữ đoạn đuôi |
| Lu Gạch | **0 / 0** | — | — | Giữ viên gạch trước ngực |
| Boomerang Thường | — | — | — | **0 / 0** ở 80°, nắm đầu cánh trên trái của ảnh nguồn |
| Boomerang Pow v1 | — | — | — | **0 / 0** ở −27°, nắm đầu cánh dưới trái của ảnh nguồn |

Với chỗ cầm đã thử, 15° của Pháo và 0° của Sấm Sét còn chồng vùng đầu; chọn góc riêng. Dời chỗ cầm Pháo, Lựu Đạn và các ống gió ra phần sau thân súng. Cần duyệt cách đỡ thân súng trước khi vẽ lại tiếp xúc ngón và tay áo. Bốn biến thể ống gió còn lại đạt 0 / 0 tại các góc trong bảng điểm phóng.

Boomerang Thường giữ chiều lớn nhất 0,74 H. Pow v1 thử ở **0,632 H (20,86 px)**, nhỏ hơn 20% so với 0,79 H của tờ T1 trước. Khi thử cỡ 0,79 H, các cách cầm đầu cánh đã rà còn giao vùng đầu hoặc xuống sàn. Đây là thay đổi kích cỡ ảnh cầm cần người dùng duyệt. Tỉ lệ tay T1, cách cầm đầu cánh và ngưỡng 0 px theo brief.

Tivi thử xách quai, nghiêng 80°, đạt 0 / 0 ở hai hướng. Tư thế thử còn lại giữ thân máy thẳng giao vùng đầu. Góc 80° cần xem riêng vì đổi cách đọc màn hình trong trận. Điểm phóng đề xuất giữ mốc cũ, do đó B cần kiểm hiệu ứng nối từ màn hình tới mốc.

## Tay ghép, tay liền và dáng nằm

- **Tay ghép** giữ hai mảnh vai và cẳng tay. Có thể đổi góc khớp nhanh; mép khuỷu, cổ tay và thứ tự tay/vũ khí dễ lệch khi thay áo hoặc lật hướng.
- **Tay liền** gộp bắp tay, cẳng tay và nắm vào thân cầm. Nháp đã ghép từ tờ Phi công. Chỗ cần vẽ lại gồm viền vai, nếp khuỷu, cổ tay và ngón ôm báng. Tách vũ khí thành lớp riêng. Có thể dùng mặt nạ lòng bàn tay hoặc lớp ngón che từ chính khung nếu cần giao sâu với chuôi. Khuyến nghị hai khung để cố định kiểm tiếp xúc trên từng áo. Kiểm lại chuyển tiếp rút, bắn và vung tay ở B.
- **MB-17, MB-5 và MB-7.** Chuẩn bị hai canvas fit chung cổ, vai, đế, mỗi khung có tâm nắm và vùng lòng bàn tay. Đổi kiểm hộp mảnh tay thành kiểm biên, vai, nắm, vùng tay và vùng đầu. Cập nhật tách/ghép atlas và fit_check để kiểm riêng dáng súng và ném. Brief MB-5/MB-7 cần yêu cầu hai thân cầm liền tay trên cùng ma-nơ-canh, cùng mốc cổ/đế và có bản ghép đầu. Dáng nằm và bò dùng bộ khung riêng.
- **Nằm chống cằm.** Hai nắm T1 thu về dưới cằm. Cần vẽ lại mép găng, nếp tay áo và đường giao ở cổ tay xa để hai tay đọc rõ ở cỡ trận.
- **Chính diện.** Giữ nắm rộng 0,14–0,15 H ở tư thế thả. Hình chiếu chính diện khác cách nhìn nắm tay cầm; tăng lên 0,22 H sẽ thêm khoảng 2,3–2,6 px theo H=33. Dùng 0,22 H cho tờ cầm, kiểm lại Phi công và một bộ có găng lớn ở B.

## Điểm phóng và kiểm khi tích hợp

Khuyến nghị **điểm riêng theo đầu nòng cho tám súng** và **giữ (31; −17) cho sáu món hiện dùng mốc chung**. Hướng vận tốc theo góc ngắm. Nòng nằm thấp hơn ở các góc cao của MB-13 nên cần đo lại lực trúng và va chạm gần mép địa hình. [Tọa độ, công thức và độ dời](DIEM-PHONG-P2.md)

| Phần | Tệp và ca kiểm dự kiến sau duyệt |
| --- | --- |
| Luật và dữ liệu | battle/match_rules.gd, equipment/catalog.json, docs/rules/ballistics.md. tests/match_rules_items.gd kiểm mốc từng món cố định theo góc, lật X theo hướng, vận tốc theo góc/lực, +1/+2, Pow, lực trúng và phát ở mép địa hình |
| Avatar | equipment/style_b_art.gd, equipment/battle_avatar.gd, equipment/battle_weapon_art.gd, equipment/weapon_fit.json và các tờ thân. tests/avatar_layers.gd kiểm cầm khớp bàn tay, vùng đầu 0 px, cả hai hướng và nòng khớp điểm phóng |
| Canvas chuẩn | art/equipment/body/chuan/fit/, tools/body_fit_layout.gd, tools/pack_body_sheet.py, tools/fit_check.py, docs/design/body-size-chuan.md. tests/body_fit.gd kiểm hai khung, vai và tâm nắm. Chạy self-test các công cụ và đối chiếu tách/ghép tờ Phi công |
| HUD | battle/arena.gd, ui/match_hud.gd và phần vẽ ui/match_dock_art.gd. tests/ui_smoke.gd kiểm thước và dial cùng góc/hướng ở hai cỡ, trạng thái lượt, giữ–thả và chỉnh giữa +1/+2. Chụp Godot trên Xvfb. [Đặc tả HUD](HUD-THUOC-NGAM.md) |
| Tài liệu | Bổ sung brief MB-5/MB-7, kế hoạch MB-18 và cập nhật tiến độ/bộ nhớ sau khi phương án được duyệt |

Tham chiếu từ clone pnkl1999/DDTank41 ở commit 7fcb552. GameLocalPlayer gắn _takeAim theo trạng thái lượt và __gunangleChanged cập nhật rotation của kim. GameCharacter dùng dải khung riêng cho SHOWGUN/SHOT và SHOWTHROWS/THROWS. Tỉ lệ và dáng chống cằm đối chiếu ảnh 04–05 trong tham-chieu/sd-11. Hình, thước và nền trong hồ sơ dựng riêng từ Skyline. [GameLocalPlayer.as](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/objects/GameLocalPlayer.as#L449-L452) · [GameCharacter.as](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/ddt/view/character/GameCharacter.as#L51-L65)

Tái dựng bằng **python3 dung-p2.py** trong thư mục này với Pillow. Kết quả đo nằm trong hai tệp CSV.
