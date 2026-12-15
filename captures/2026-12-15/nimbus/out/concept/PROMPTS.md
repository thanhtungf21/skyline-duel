# SD-11 · Nimbus v4 · Cổng A

**2026-12-15 · Chờ duyệt cổng A.** Tiêu chí nghiệm thu của đợt này gồm ba mốc đọc được ở D 60 px và trên nền sáng, nằm sau avatar, có chuyển động và số đo khung ở kích thước thật. Mốc lam còn lệch độ dày so với cap1. Khung Phòng chờ hiện tại cắt vòng. Hai điểm này cần chốt trước cổng B.

| Tờ | Nội dung duyệt |
| --- | --- |
| [Lớp xoay](lop-xoay.png) · [Lớp PNG](lop/) | Bốn lớp xoay, mỗi lớp có master 2048 RGBA màu và RGB cộng sáng, cùng cặp LOD 256 px. |
| [Bậc nét](bac-net.png) · [Kiểm LOD](kiem-lod.png) | D 60, 96, 140, 256 px với màu và xám. Tờ LOD đối chiếu master/LOD riêng ở D60. |
| [Màn hiện hành](tren-man-that.png) · [Màn lưu theo brief](tren-man-luu.png) · [Nguyên màn](man-that/) | Túi, Nhân vật, Cửa hàng, ghế Trận đơn, ghế Khiêu chiến và ghế Khiêu chiến 640×360. Cạnh vùng 1:1 là cùng vùng phóng 2× trong tờ màn hiện hành. |
| [Nền sáng và tối](nen-sang-toi.png) | Giấy, bạc hà, trời Bến Mây, nền tối ghép từ lớp mây Đền. Mỗi nền có ba cách trộn. |
| [Chuyển động](chuyen-dong.png) · [Lam](chuyen-dong/moc-1.gif) · [Lá](chuyen-dong/moc-2.gif) · [Đỏ](chuyen-dong/moc-3.gif) | Sáu thời điểm trong ¼ vòng từng mốc. Mỗi GIF có 75 khung khác nhau, 2,50 giây, D 256, trung bình 30 fps. |
| [Phối sét](phoi-hop-set.png) · [Viền ô Túi](vien-o-tui.png) | Cùng nét sét từ mã hiện tại. Viền dùng ô Vũ khí đang đeo 52×52 px. |
| [Đối chiếu mẫu](so-sanh-voi-goc.png) · [Số đo](so-do-kiem.json) | Bảng tự chấm và dữ liệu từng màn. |

## Cách dựng và nguồn

Dùng Cairo vẽ đường tròn, sao đều lõm, lục giác và rune từ các đoạn gấp. Mỗi rune lặp qua phép quay. Mốc lá dùng sao tám đầu cách đều, đầu chạm vòng trong. Mốc đỏ dùng vành 12 nếp, sao sáu đầu và lục giác đồng tâm quay riêng. Đường kính tới đỉnh sao đỏ là 73,4% D, khoảng 77,5% D tính cả dải nét. Lòng vòng lam để trống. Ma-nơ-canh [body_front.png](../../../../../art/equipment/body/chuan/body_front.png) dùng để đối chiếu tỉ lệ. Bản ghép dùng rig hiện hành, cùng bộ đồ trên các màn tại thời điểm chụp.

Lớp RGBA normal giữ vai màu đậm trên nền sáng, cộng quầng hẹp quanh nét. Lớp RGB additive có lõi gần trắng, vùng trống đen 0,0,0. Xếp normal với alpha 0,99 rồi additive với cường độ 0,77, sau đó vẽ rig. Alpha normal dao động ±0,01. Lần chỉnh thứ hai hạ cường độ cộng sáng của cấu trúc lá từ 0,55 xuống 0,39 cho vai xanh lá rõ trên giấy. Bản ghép cộng kênh RGB trên PNG. Độ sáng còn phụ thuộc thiết lập màu của Godot ở cổng B.

Nguồn đối chiếu gồm [ba vòng DDTank](../../ref-ddtank-circles.png), [bitmap SWF](../../swf/_sheet.png) và [dải VIP](../../ref-vip-ring.png). Các số đo lấy bitmap cap1–3 trong gói bg-circle của trang quản trị DDTank41, commit 7fcb552. Quan hệ với mã hiệu Nimbus trong client là suy luận từ cấu trúc. Ảnh gốc chỉ xuất hiện trong ô đối chiếu. [Nguồn và đường dẫn repo](../../../../../docs/design/gunny-reference-sources.md#hào-quang-nimbus-theo-cấp-cường-hóa)

| Mẫu | Bitmap | Bậc nét đọc được trên mẫu | Dải sáng chính | Quầng hướng ra ngoài | Lõi gốc / v4 |
| --- | --- | --- | ---: | ---: | ---: |
| cap1 | 122×122 | 3, băng sáng liên tục, hoa văn trong băng, nét nhỏ | 23 px · 18,85% D | <1 px, dưới bước đo | 255,0 / 242,2 |
| cap2 | 134×137 | 3, vành ngoài, vòng trong và sao, vạch nhỏ | 2 px · 1,48% D | 4 px · 2,95% D | 231,4 / 250,4 |
| cap3 | 136×136 và 101×100 | 3, vành sáng, dải chữ và sao, nét lõi | 3 px · 2,21% D | 2 px · 1,47% D | 242,4 / 243,3 |

Trộn alpha bitmap gốc trên đen, lấy trung vị max RGB trên 240 hướng mỗi bước bán kính 1 px. Dải chính là đoạn liên tục quanh đỉnh ngoài cùng còn từ 50% đỉnh đó. Quầng là khoảng ngoài dải tới mẫu cuối có max RGB trung vị ≥5/255. Lõi lấy phân vị 90 luma Rec.709 tại đỉnh, bản v4 đo trên đen ở D 256. D lấy trung bình hai cạnh bitmap khi ảnh hơi chữ nhật. Với cap1 phép đo bao cả băng họa tiết. Độ dày 18,85% D vượt trần 7% D của brief, nên v4 ưu tiên dải 6,7% D. Luma lõi chênh lần lượt −5,0%, +8,2%, +0,4%.

## Màu và chuyển động

| Mốc | Lõi | Quầng | Màu normal | Vai đậm | Bậc A master |
| --- | --- | --- | --- | --- | --- |
| Lam +4…+7 | #EEFCFF | #23ACFF | #087BDC | #123EAB | 6,7% D |
| Lá +8…+11 | #F8FFE8 | #90E926 | #449A0C | #245C0B | 6,4% D |
| Đỏ +12 | #FFF1F4 | #FF5565 | #DF303B | #951630 | Vành 6,7% D, sao 4,1% D tương đương 5,6% đường kính sao |

Bậc B rộng 1,0–1,5% D ở master. Chấm tâm mốc lá có đường kính 5,8% D. Bậc C dùng nét 0,24–0,46% D. LOD 256 dùng từ D ≤88 px. Vành A tăng 0,7 điểm phần trăm, sao và vòng trong mốc lá tăng 0,4 điểm, rune giữ một cụm giữa mỗi nếp và lược vạch nhỏ. Chênh RGB tuyệt đối trung bình master/LOD ở D60 là 2,04 / 3,48 / 2,35 trên 255 trên cả ô, tập trung ở nét phụ và vai dải. Màn thật trong lượt này có D 95,8–179,2 px nên dùng bản thường. Có thể bỏ LOD nếu chỉ dùng các khung đã đo.

| Mốc | Tốc độ trên mặt màn | Thở scale, sáng và chu kỳ | Kỹ xảo |
| --- | --- | --- | --- |
| Lam | +16,36°/s, 22 s/vòng | ±1,0%, ±10%, 3,0 s | Quầng thở sine, 0 hạt. |
| Lá | +25,71°/s, 14 s/vòng | ±1,2%, ±12%, 2,7 s | Tia +107,7°/s trên dải ngoài, dài khoảng 42°, sáng dồn đầu cung. 0 hạt rời. |
| Đỏ | Vành −40°/s, sao +40°/s, 9 s/vòng | ±1,2%, ±13%, 2,2 s | 8 hạt hai bên, sống 1,5 s, màu #FFF1F4, bay lên 0,71 D. Flare #FFF1F4 sống 0,19–0,26 s, khoảng 2 lần/s, góc ngẫu nhiên có seed và bám theo vành. |

GIF phát một đoạn 2,50 giây rồi về khung đầu. Thời lượng 30/40/30 ms theo nhóm ba do giới hạn GIF. Cổng B có thể dùng chung đồng hồ cho transform quay, alpha và scale theo sine, dùng mask góc trong shader additive cho mốc lá và gộp hạt/flare mốc đỏ trong một lượt. Khi bật giảm chuyển động, có thể giữ góc mặc định và tắt hạt, flare, tia chạy.

- Mốc lam 2 lượt vẽ. Mốc lá 2 lượt khi tia và lớp sáng dùng cùng shader. Mốc đỏ 4 lượt kết cấu và 1 lượt hạt/flare, hoặc 6 lượt nếu tách hạt và flare. Tám avatar cùng mốc đỏ cần khoảng 40–48 lượt VFX, chưa tính UI và rig.
- Giữ 2048 làm master. Tám texture master ở RGBA8 không nén cần 128 MiB cấp gốc, khoảng 170,7 MiB có mipmap. Runtime 512 + LOD 256 tính bảo thủ ở RGBA8 là 10 MiB cấp gốc hoặc 13,3 MiB có mipmap cho cả bộ. Bỏ LOD còn khoảng 10,7 MiB có mipmap. Tám avatar dùng chung texture. Đây là dự toán cổng A.

## Khung hiện tại

Tâm cao 24 rig unit từ chân. Dải chính D = 58,5 rig unit, bằng 1,17× LIGHT_UNIT hoặc 1,21× chiều cao gốc 48,29 rig unit đến đỉnh sọ. Mũ dùng khoảng chừa HEAD_TOP = 64. Tất cả ca hiện hành lấy P1 mặc Phi công. Chiều cao pixel đo hộp alpha tại 80/255, gồm mũ và bóng chân nếu màn vẽ bóng. Với sân tròn, đường kính đĩa bằng 2 × 18,2 × scale. Túi hiện dùng tờ giấy. Ghế Khiêu chiến là ghế thấp hơn trong Phòng chờ ngày 2026-12-15.

| Màn | Cao avatar · D | Bề rộng × cao khung | Đường kính đĩa | Nền sau vòng | Hở ngang mỗi bên, dải A / quầng dự trù |
| --- | ---: | ---: | ---: | --- | ---: |
| Túi 960 | 125 · 133,6 px | 218×174 | — | #F6EEDB | +42,2 / +35,1 px |
| Nhân vật 960 | 130 · 144,8 px | 159×185 | 90,1 px | #F3E2BD | +7,1 / −0,6 px |
| Cửa hàng 960 | 86 · 95,8 px | 158×162 | 59,6 px | #EEF4E9 | +31,1 / +26,0 px |
| Trận đơn 960 | 168 · 179,2 px | 158×248 | — | #FBF3E0 | −10,6 / −20,1 px |
| Khiêu chiến 960 | 148 · 157,7 px | 158×222 | — | #FBF3E0 | +0,2 / −8,2 px |
| Khiêu chiến 640 | 99 · 105,1 px | 105,3×148 | — | #FBF3E0 | +0,1 / −5,5 px |

Dấu âm là vượt mép. Quầng dự trù tới bán kính 0,553 D. Master tĩnh còn thấy tới 0,525 D ở ngưỡng 8/255. Với thở cực đại, bán kính an toàn khoảng 32,75 rig unit. Dải A ghế Khiêu chiến chạm mép ở đỉnh nhịp thở. Nếu duyệt đủ quầng và chừa 4 px, đề xuất REACH 30 → 33 và POOL_DEPTH 6,5 → 9 cho vùng dưới chân. Do Phòng chờ truyền hộp rộng hơn thẻ 80 px vào Stage.layout, cần chặn thêm scale theo bề rộng thẻ thật, khoảng 2,27 với thẻ ghế 158 px. Thẻ Nhân vật 159 px tương ứng khoảng 2,29. Nếu giữ scale avatar hiện tại, bề rộng cần khoảng 211 px ghế Trận đơn, 186 px ghế Khiêu chiến, 172 px Thẻ Nhân vật. Bản ghép giữ nguyên cỡ nhân vật và cho thấy phần vòng bị cắt ở mép ghế.

## Tự chấm

| Lượt | Kết quả và chỉnh sửa |
| --- | --- |
| 1 | Đã tách được ba dạng xám và thấy ghế Trận đơn cắt dải A. Sao lá nhạt trên giấy. Crop trời vướng HUD, nền Đền còn sáng. |
| 2 | Hạ additive của cấu trúc lá. Dùng phông gốc Bến Mây và lớp mây Đền ghép tối, lấy màu bạc hà từ đĩa thật. |
| 3 | Giữ lớp che của nhãn ghế và ô huy hiệu Vũ khí trên ảnh ghép. Rà lại màn hiện hành và màn lưu. |

| Tiêu chí v4 | Kết quả |
| --- | --- |
| 1 · D60 | **Đạt.** Vành trống, hai vành + sao tám, vành + sao sáu tách được trong ảnh xám. Mặt nạ ngưỡng luma ≥94/255 trên đen có sai khác trên diện tích hợp từng cặp 48,4%, 39,9%, 54,5%. |
| 2 · Nền sáng | **Đạt.** Bão hòa trung vị HSV của vai A ở r≈0,479D, theo thứ tự lam/lá/đỏ, lần lượt 87/84/71% trên giấy và bạc hà, 87/85/72% trên trời Bến Mây. Cộng sáng riêng bạc rõ trên giấy và bạc hà. |
| 3 · Che người | **Đạt trên 18 ảnh ghép hiện hành.** 0 pixel tại vùng avatar alpha 255 đổi màu. Vòng đi dưới mặt, tay và áo. Rig đứng đang cất vũ khí. Ô Vũ khí Túi nằm dưới vùng vòng, huy hiệu Phòng chờ giữ lớp phía trên vòng theo cấu trúc thẻ. |
| 4 · Đối xứng | **Đạt trên master tĩnh.** Sai khác chuẩn hóa lớn nhất 1,94%. Trộn lớp riêng trên đen, thu xuống 1024 px, xoay 360°/n rồi chia tổng sai khác tuyệt đối RGB cho tổng RGB gốc. Tia chạy, flare và hạt chuyển động trên lớp riêng. |
| 5 · Mẫu gốc | **Chưa đạt trọn.** Dải A mốc 2–3 dày hơn sống sáng ngoài cùng của cap2/cap3. Lõi cả ba trong ±10% luma tham chiếu. Băng cap1 rộng 18,85% D, dải A lam rộng 6,7% D. |

## Các điểm cần duyệt

- Chốt màu và cách trộn normal 0,99 + additive 0,77.
- Chọn giữ LOD 256 cho D ≤88 px.
- Chọn giảm scale theo bề rộng thẻ để giữ tỷ lệ D/H hay tăng bề rộng các thẻ thiếu chỗ.
- Sét mũ/áo đợt sau đề xuất bạc tím nhạt, vai #343962, lõi #E9EDFF. Tờ kiểm còn có trắng băng, vai #346478, lõi #EFFFFF. Hình lấy trực tiếp từ GearRank._strike tại t=1,48 s.
- Viền ô Túi dùng màu normal, độ dày 1 / 2 / 2 px. Mốc +12 có đường trong #EF7D83 và nền ửng mờ.
- Chốt ngân sách 13,3 MiB với mipmap và 40–48 lượt vẽ VFX trong ca tám mốc đỏ. Đo hiệu năng thật ở cổng B.

Cổng A kết thúc tại đây. Cổng B chỉ mở khi có duyệt. Bàn giao và tiêu chí của lượt này nằm trong out/concept theo phạm vi brief.

## Dựng lại

Chạy dung-to.py bằng Python 3 với Pillow, Pycairo và font Carlito. Thư mục anh-nen chứa ảnh Godot, alpha rig và tọa độ dùng để ghép. [Script chụp](chup-nen.gd) chạy trên Xvfb trong bản sao đã import của project. Truyền đường dẫn tuyệt đối của anh-nen sau dấu --. Script chụp nền hiện hành và khung sét để ghép concept ngoại tuyến.
