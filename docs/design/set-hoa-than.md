# Set hóa thân: ngoại hình không theo khung người

SD-11 · Concept ngày 2026-12-09, chờ chọn hướng.

Ba Set hiện có chỉ là bộ quần áo khác trên cùng một chibi. Mục tiêu của hạng mục: thêm loại Set đổi hẳn dáng nhân vật, nhìn từ xa trong trận là nhận ra.

## DDTank 4.1 làm thế nào

Nguồn: `pnkl1999/DDTank41` · `7fcb552`, và sprite trong `khang001108/gunny-online-main` · `65a65c7`.

| Quan sát | Căn cứ |
| --- | --- |
| Set (loại 13) là một hình hoàn chỉnh, thay toàn bộ lớp người. Chỉ vũ khí và cánh vẽ thêm | `BaseCharacterLoader.drawCharacter`, `GameCharacterLoader` |
| `Tank.Request/TemplateAlllist.xml` có 625 mục Set, 619 hình khác nhau | Đếm `CategoryID="13"`, trường `Pic` |
| 23 hình mang `Property1 = 1`, là các Set quá khổ: Người máy khổng lồ, Golden Robot, Người khổng lồ xanh, Cơ giáp, Baymax | Cùng tệp |
| Set quá khổ được client xử lý riêng: đặt thân lệch 13 px, dời cánh, đổi khung ảnh đại diện, khung gợi ý và màn tải trận | `ShowCharacter`, `RoomCharacter`, `HeadFigure`, `MessageTipManager`, `RoomLoadingItem` |
| Sáu Set mẫu của gunny-online đều là một ảnh liền cho mỗi tư thế: người máy cầm pháo, siêu nhân đầu trứng, cậu bé kèm chó | `client/assets2/stand0_0_10` đến `15` |

Theo tên trong danh mục, các Set không giữ dáng người thường rơi vào bốn nhóm:

| Nhóm | Ví dụ |
| --- | --- |
| Cơ giáp, khổng lồ | Người máy khổng lồ, Golden Robot, Lực sĩ 8 múi |
| Linh vật, thú | Gà Béo, Gấu trắng, Cánh Cụt, Voi bay, Rồng Gunny |
| Sinh vật phép, nguyên tố | Thần Lửa, Thần Sấm, Phượng Hoàng Niết Bàn |
| Vật sống, trò đùa | Bánh sinh nhật, Nấm Buồn Hiu |

Phần lớn hình của DDTank lấy từ nhân vật có bản quyền. Chỉ học cách chia nhóm và độ khác biệt bóng dáng. Không chép tên, hình hay màu đặc trưng.

## Concept cho Skyline Duel

Cùng bối cảnh đảo nổi, mây và khí cầu. Mỗi concept khác nhau ở bóng dáng và cách di chuyển.

| Mã | Thêm hóa thân như một thân mới cạnh model B (thân, tay, điểm gắn), chọn theo `outfit`. `battle/match_rules.gd` không đổi |
| --- | --- | --- | --- | --- | --- | --- |
| H2 | **Nồi Hơi** | Người máy đồng thân nồi, tay to, chân ngắn, quá khổ | Xả khói theo nhịp | Dậm từng bước, rung | Hạ trọng tâm, nảy mạnh | Bung nắp, khói đen |
| H3 | **Đá Đảo** | Người đá đội một mảng cỏ và cây nhỏ, quá khổ | Lá lay, đá vụn rơi | Lăn thành tảng rồi đứng dậy | Cắm hai tay xuống đất | Nứt, rơi mảnh |
| H5 | **Đèn Trời** | Tinh linh đèn lồng giấy có mặt, không chân | Ánh nến thở | Trôi nghiêng theo hướng đi | Lửa bùng, bay lên một nhịp | Giấy móp, nến chập chờn |
| H6 | **Giáp Sao Băng** | Chibi mặc giáp bay màu trắng ngà và xanh mòng két, mũ kín có kính ngang, hai ống phản lực sau lưng | Ống phản lực phụt nhịp nhỏ | Lướt sát đất bằng phản lực | Ống sau lưng phụt mạnh, giật lùi | Giáp tóe lửa, kính chớp |
| H7 | **Nhẫn Giả Gió** | Chibi nhẫn giả áo chàm, tóc đen buộc cao, mặt nạ che miệng, khăn dài cuộn gió | Khăn bay theo gió | Bò nhanh, khăn kéo vệt | Khăn bung, lá xoáy quanh | Khăn rũ, khói tan |

**Đề xuất làm trước: H2 Nồi Hơi.** Nó có sẵn hai tay khớp tròn nên cầm được mọi vũ khí như chibi. H1 Cá Voi Mây và H4 Gà Bão đã bỏ theo yêu cầu người dùng ngày 2026-12-09; H6 và H7 thay vào, là thiết kế gốc, không dựa hình nhân vật có bản quyền.

## Cầm và bắn vũ khí

Hóa thân phải chạy được đủ động tác vũ khí hiện có. Trong trận nhân vật nằm sát đất, đeo vũ khí sau lưng, rút ra rồi giữ bằng hai tay (`equipment/battle_avatar.gd`). Có bốn kiểu: nòng dài (Pháo, Sấm Sét), ném tay, ống tiêu và đặt hộp xuống đất. Súng cầm tay xoay quanh nắm tay, nên đầu nòng đi theo góc ngắm. Món ném giữ điểm phóng cố định ([điểm phóng](../rules/ballistics.md#điểm-phóng)).

Mỗi hóa thân vì vậy cần đúng các phần mà model B đang có:

| Phần | Yêu cầu |
| --- | --- |
| Thân | Nhìn ngang quay phải, dáng thấp sát đất: chờ, bò A, bò B, và một khung ngắm bắn **không vẽ tay** |
| Tay | Cánh tay trên và cẳng tay kèm bàn tay, vẽ rời để mã xoay theo cò súng |
| Điểm gắn | Vai (gốc tay) và lưng (chỗ đeo vũ khí) |
| Khoảng trống | Đầu và thân không che vùng đầu nòng, kể cả khi ngắm cao |

| Mã | Thêm hóa thân như một thân mới cạnh model B (thân, tay, điểm gắn), chọn theo `outfit`. `battle/match_rules.gd` không đổi |
| --- | --- | --- |
| H2 Nồi Hơi | Tay máy hai khúc có sẵn | Thấp |
| H3 Đá Đảo | Tay đá hai khúc có sẵn | Thấp |
| H5 Đèn Trời | Hai bàn tay lửa rời, không cần cánh tay | Thấp: chỉ hai hình bàn tay, cần nhánh vẽ tay riêng |
| H6 Giáp Sao Băng | Tay giáp hai khúc | Thấp: gần model B |
| H7 Nhẫn Giả Gió | Tay áo quấn băng hai khúc | Thấp: gần model B |

## Cách đưa vào game

Hóa thân dùng chung ô Set. Luật mặc giữ như Set hiện tại: đồ bên dưới vẫn lưu và vẫn tính chỉ số.

| Phần | Đề xuất |
| --- | --- |
| Hình | Chính diện cho Túi và Sảnh, cộng các phần ở bảng trên. Nhìn trái lật ảnh |
| Chuyển động | Mã làm phần nhấp nhô, nén giãn, giật lùi, nghiêng và rung. Không vẽ chuỗi khung dài |
| Vũ khí | Dùng nguyên động tác đeo, rút, ngắm, bắn hiện tại. Mỗi hóa thân chỉ khai báo vai và điểm đeo lưng |
| Công bằng | Vùng trúng, điểm đặt chân và điểm đạn rời nòng giữ nguyên. Dáng trong trận không cao quá 1,25 lần chibi nằm |
| Mã | Thêm hóa thân như một thân mới cạnh model B (thân, tay, điểm gắn), chọn theo `outfit`. `battle/match_rules.gd` không đổi |
| Chỗ phải kiểm | Túi, Cửa hàng, Sảnh, phòng, trận, ảnh đại diện trên HUD, màn kết quả, thumbnail |

Rủi ro: hình quá khổ mà vùng trúng giữ nguyên thì đạn sượt qua rìa hình không gây sát thương. Cần xem lại ở cổng B.

## Tiêu chí nghiệm thu cho hóa thân đầu tiên

1. Qua đủ [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).
2. Mặc vào thì không còn thấy phần nào của chibi, trừ khi concept có người cưỡi. Tháo ra thấy lại đồ cũ.
3. Chờ, đi, bắn và trúng phân biệt được ở 960×540 và 640×360, cả hai hướng.
   Chín vũ khí đeo, rút và bắn được, tay chạm đúng chỗ cầm, đầu nòng không bị thân che.
4. Vùng trúng và điểm phóng đạn trùng với khi không mặc.
5. `avatar_layers` và `ui_smoke` đạt.

## Tờ so sánh đầu tiên

Tư thế đứng chờ của H1 đến H5, lưu ở `captures/2026-12-09/set-hoa-than/nam-hoa-than.png`.

## Tờ so sánh thứ hai: dáng cầm súng

Bản chờ duyệt nằm ở `captures/2026-12-09/set-hoa-than/dang-cam-sung.png`. Tờ này dùng để chọn hướng ở cổng A, đối chiếu dáng thấp với Phi công, khoảng trống trước đầu nòng và phần tay rời. Tham chiếu gồm `captures/2026-12-09/set-hoa-than/nam-hoa-than.png`, `art/equipment/outfit_male_pilot_battle.png` và `art/equipment/arsenal/cannon.png`.

```text
Một tờ concept dáng chiến đấu cho game bắn tọa độ 2D trên đảo nổi. Đầu hàng là phi công nằm
sấp như ảnh tham chiếu để so cỡ. Sau đó năm hóa thân, mỗi con cùng nhìn ngang quay phải, nằm
hoặc phủ phục sát đất, hai tay giữ khẩu pháo trong ảnh đính kèm chĩa chếch lên khoảng 30 độ.
Không con nào cao quá 1,25 lần phi công nằm, đầu nòng nằm trước mặt, không bị đầu hay thân che.
1. Người máy nồi hơi bằng đồng, giữ đúng thiết kế trong ảnh so sánh; hai tay máy khớp tròn.
2. Người đá đội cỏ và cây nhỏ, giữ đúng thiết kế trong ảnh so sánh; hai tay đá.
3. Tinh linh đèn lồng giấy, giữ đúng thiết kế trong ảnh so sánh; hai bàn tay lửa nhỏ lơ lửng,
   không có cánh tay.
4. Giáp Sao Băng: chibi mặc giáp bay bo tròn màu trắng ngà phối xanh mòng két, viền đồng thau,
   mũ kín có một dải kính ngang màu hổ phách, huy hiệu hình sao băng trên vai, hai ống phản
   lực sau lưng.
5. Nhẫn Giả Gió: chibi nhẫn giả áo chàm xanh đậm viền bạc, tóc đen buộc cao, mặt nạ vải che
   miệng, khăn dài màu xanh ngọc cuộn như luồng gió, cổ tay và ống chân quấn băng.
Bỏ cá voi và gà trong ảnh so sánh. Cả năm là thiết kế gốc, không giống nhân vật có sẵn của
phim, truyện hay game nào.
Cạnh mỗi con vẽ tách riêng phần tay của nó, không dính thân. Cùng nét viền và bảng màu với ảnh
tham chiếu. Không chữ, không logo. Nền xanh trời nhạt đơn sắc.
Lưu ảnh thành captures/2026-12-09/set-hoa-than/dang-cam-sung.png. Chỉ vẽ concept, không sửa
art/, catalog hay mã, rồi dừng chờ duyệt.
```

Chọn được concept thì cổng A đầy đủ vẽ thêm khung chính diện, chờ, bò A, bò B, ngắm bắn không tay, trúng đòn và hai khúc tay trên nền tách được.

## Cần chốt

1. Concept làm trước: H2 hay concept khác, chọn sau tờ so sánh thứ hai.
2. Cỡ hình: cho cao tối đa 1,25 lần chibi, hay giữ bằng chibi.
3. Cách bán: Cửa hàng bằng Xu khóa, hay chỉ rơi từ Rương Thần Tài.
