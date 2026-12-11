# SD-11 · Ba vũ khí — bản thiết kế để rà

**Cập nhật:** Người dùng không chấp nhận Lựu Đạn hình hoa. Concept thay thế [Lựu Đạn v2](luu-dan-v2.png) đã được duyệt; các mô tả hạt, lá, hoa và bảng hiệu ứng Lựu Đạn bên dưới đã lỗi thời, chưa dùng để triển khai.

Concept Pháo ống, Lựu Đạn và Sấm Sét súng điện đã được duyệt ngày 04-12-2026. Tài liệu này đề xuất, chưa đổi luật hoặc tài nguyên game. Còn cần Claude rà, duyệt bản dựng trong game trước tích hợp. Tham chiếu: [Pháo](phao-ong-phao-hoa.png), [Lựu Đạn](luu-dan-concept-nhap.png), [Sấm Sét](sam-set-sung-dien.png). Hình hiệu ứng là concept, chưa phải ảnh đo kích cỡ hay Godot.

## Đối chiếu nguồn

DDTank41 commit `7fcb55290e4c7aabd6887d3c1ccd2621b5080924`, `GameAdmin/Backup/XMLReader/XMLImport/bombconfig.xml`, các trường `Common`, `CommonAddWound`, `CommonMultiBall`, `Special`, `SpecialII`: mẫu 7006/7015 là 161/1612/1611/171/911; 7007 là 101/1012/1011/111/111; 7009 là 141/1412/1411/151/151. `Tank.Request/BallList.xml` nén zlib: các trường `Power`, `Radii`, `Crater`, `Amount`, `ActionType`: 161 là 1/55/161/1/0; 171 là 0,6/45/171/3/0; 101 là 1/55/101/1/1; 111 là 1,3/65/111/1/1; 141 là 1/55/141/1/1; 151 là 0,6/65/151/3/1. 101 có `IsSpin=false` dù `SpinV=90`; chưa thể khẳng định nó xoay nếu chưa kiểm luồng client. Đây là tham khảo tổ chức, không sao hình hay âm thanh.

## Bảng trước và đề xuất

Bán kính là px sân 1440×810. Giữ góc, ST gốc, gió, lực, đạo cụ và luật rơi; số chưa được duyệt. Bán kính sát thương hiện chung 82 (`BLAST_RADIUS`).

| Món | Góc | ST | Hố thường trước → đề xuất | Pow hiện → đề xuất | Hố Pow đề xuất mỗi viên | Bán kính ST |
|---|---|---:|---:|---|---:|---:|
| Pháo | 20–65° | 225 | 17 → 24 | 1 × 1,64 → 3 × 0,546 | 16,8 | 82 |
| Lựu Đạn | 45–78° | 220 | 47 → 30 | 1 × 1,24 → giữ | 42 | 82 |
| Sấm Sét | 20–65° | 220 | 24 → 24 | 3 × (1,49 × 0,52) → giữ | 16,8 | 82 |

Các số hố Pow là đề xuất, không thể đặt riêng bằng dữ liệu hiện tại: `match_rules.gd` lấy `crater × 0,70` khi tỏa, Lựu Đạn một viên dùng cùng hố thường. Cần thay biểu diễn khi triển khai; không đổi ở đây. Hố đạo cụ nhiều viên loại x3 dùng 0,70 hố thường; +1/+2 không tự thu nhỏ. +ST dùng hố thường. Băng và Bay giữ hiệu ứng và luật riêng; Hạt nhân giữ hố 90 và bán kính 143,5.

Với Pháo 3 viên có thể dùng `pow=1,05` và hệ số hiện có `0,52` = 0,546 mỗi viên; 3 viên cùng trúng trực tiếp, trước cộng Công/Thủ, chí mạng, làm tròn và đạo cụ: 225 × 1,638 = 368,55 so với 225 × 1,64 = 369. Chỉ là trần danh nghĩa, không phải kỳ vọng trận: góc, lực, địa hình và gió làm từng viên trượt hoặc giảm ST. Sấm Sét danh nghĩa 3 × 0,52 × 1,49 = 2,3244 lần ST gốc khi đủ 3 viên trúng; `pierce=0,65` chỉ tác động phần `armor` hiện có trong Pow, không khẳng định xuyên DEF, là luật Skyline. Đạo cụ x3 kết hợp Pow có nhánh hệ số khác, không cộng tùy tiện. `tools/sim_stats_balance.py` không mô phỏng quỹ đạo hay số viên Pow trúng; cần kịch bản mô phỏng riêng và chơi thử trước cân bằng.

## Ngoại hình và động tác

- **Pháo:** ống pháo hoa đỏ–vàng, dây đeo chéo; tay ôm phần dưới ống, miệng mở là điểm phát, điểm treo tại khoen trên. Dự kiến dài 1,5H; minh họa chưa đo trên ma-nơ-canh. Nâng ống 0,18 s, giữ trong lúc tích lực, nhả ngay, giật 0,10 s, cất 0,20 s. Pow khác ngay khi nhả bằng ba sao xanh/vàng/hồng và tiếng chùm nổ ngắn.
- **Lựu Đạn:** hạt tròn xanh ngọc, cánh vàng, lá; tay nắm thân, điểm phát tại lòng bàn tay, dây móc ở hông. Dự kiến đường kính 0,7H. Rút 0,15 s, giữ theo thao tác, nhả ngay, theo đà 0,12 s, cất 0,18 s. Pow quả lớn 1 viên, màu vàng rõ ngay khi nhả, âm trầm ngắn.
- **Sấm Sét:** súng điện xanh than/xanh ngọc, biểu tượng sét vàng; tay nắm báng, điểm phát giữa miệng tròn, đeo chéo lưng. Dự kiến 1,4H. Rút 0,18 s, giữ theo thao tác, nhả ngay, giật 0,08 s, cất 0,20 s. Pow ba lõi điện có viền phân biệt và tiếng điện ba nhịp ngắn.

Các thời lượng là đích hình ảnh, không chặn xử lý hoặc kéo dài thời gian luật. Cần đo H, tọa độ nắm/phát/treo trên ảnh chuẩn và kiểm hai hướng trong Godot; concept không đủ chính xác để gán tọa độ atlas.

## Các biến thể đạn

Kích thước dưới là mục tiêu trên khung 640×360, có viền xanh than/tương phản; tương ứng 2,25 đơn vị sân/px nếu toàn sân thu vừa khung, nhưng camera thực tế phải đo riêng. Đạn bám đúng quỹ đạo luật, tia và vệt chỉ trang trí. Pow II chưa đề xuất vì chưa có luật riêng.

| Món | Thường | +ST | Nhiều viên +1/+2/x3 | Pow | Giảm chuyển động |
|---|---|---|---|---|---|
| Pháo | Sao vàng 9 px, đuôi đỏ ngắn, bám hướng | Sao trắng viền cam 11 px | Sao vàng 9 px, vệt ngắn; số/nhịp theo đạo cụ | 3 sao vàng/xanh/hồng 10 px, ba quỹ đạo độc lập | Sao tĩnh có viền, không vệt nhấp nháy |
| Lựu Đạn | Hạt ngọc 10 px, lá vàng, xoay chậm | Hạt 11 px, vòng vàng | Hạt 9 px, mỗi viên theo luật đạo cụ | 1 hạt vàng 12 px, một quỹ đạo | Hạt tĩnh, giữ vòng vàng nhận diện |
| Sấm Sét | Lõi trắng–lam 9 px, sét vàng bám và đuổi theo | Lõi 11 px, viền vàng dày | Lõi 9 px, các nhánh sét ngắn | 3 lõi 10 px, mỗi lõi có nhánh riêng | Lõi viền vàng tĩnh, ký hiệu sét cố định |

Hiệu ứng chạm dùng chớp 0,04 s, bụi và mảnh màu theo vật liệu sân 0,25 s; Pháo thêm sao cam, Lựu Đạn thêm cánh hoa vàng, Sấm Sét chớp điện lam. Rung nhẹ 0,08 s, Pow tối đa 0,12 s; giảm chuyển động bỏ rung và chớp, dùng vòng tĩnh. Giới hạn hiệu ứng vào sân, không phủ HUD. Mép cháy hoặc vết sẫm là trang trí, không tham gia va chạm.

## Hố và rơi

Bản hiện tại là hố tròn khoét cột rộng 4 px. Tại tâm chạm trên mặt phẳng, độ sâu tối đa xấp xỉ bán kính; sàn Bến Mây từ y=621 tới y=810 dày 189 px, nên một hố mặt phẳng r≤42 không xuyên toàn sàn nguyên vẹn. Bắn sát mép, chạm thành hố, nhiều hố chồng, hoặc bệ khác vẫn có thể xuyên; không bảo đảm an toàn rơi. Sau mỗi hố `_settle` tìm mặt đỡ dưới chân, không có thì rơi; không thêm ngoại lệ miễn rơi.

T1 tùy chọn: mặt nạ nguyên trên lưới 2×2, dùng tập ô tròn và cắt răng cưa cố định theo ô, tâm lượng tử và thứ tự duyệt hàng rồi cột công bố trước; mọi phép tính nguyên, cùng thứ tự vụ nổ, cùng seed và lệnh cho cùng kết quả. Trang trí mép không thuộc mặt nạ; chưa có số mask hay ảnh đã duyệt, giữ hố tròn trước.

## Còn mở

1. Claude rà mapping, tương tác x3/Pow, damage cap, hố nhiều viên và số đề xuất; số mới chưa được duyệt.
2. Làm đủ các tờ đạn ở đúng cỡ, storyboard riêng và điểm nắm/phát/đeo có tọa độ trên ma-nơ-canh; dựng preview Godot 960×540 và 640×360, đối chiếu hiện tại/đề xuất.
3. `tools/fit_check.py` và `fit.json` hiện không khai báo loại vũ khí; cần xác định bộ kiểm phù hợp trước khi kết luận fit. Không coi concept AI là ảnh Godot hay tỉ lệ thật.
4. Quyết có giữ xuyên giáp Pow Sấm Sét, các bán kính và nhịp hoạt ảnh sau chơi thử. Bản T1 và Pow II là hướng nghiên cứu, không tự triển khai.
