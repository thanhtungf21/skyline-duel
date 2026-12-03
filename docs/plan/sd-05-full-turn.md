# SD-05 — Lượt và trận hoàn chỉnh

Mục tiêu là một trận local đủ luật để đưa lên mạng với cấu trúc trạng thái đã kiểm chứng. [Luật trận](../../battle/match_rules.gd) có di chuyển trên các vật cản `Rect2` cố định. Còn đồng hồ lượt và điều kiện kết thúc khi cả hai liên tục bắn trượt.

## Đợt địa hình cố định

- Hai sân lấy mặt đứng, vật chắn, va chạm đạn và minimap từ cùng dữ liệu bản đồ. Phát nổ giữ nguyên hình học, chơi lại đưa cả hai về điểm xuất phát.
- Trong 1v1, người đang lượt có thể đi trái/phải trong ngân sách của lượt. Chặn ở vách, đối thủ và mép sân, hạ xuống mặt đỡ khi rời bệ. Vị trí mới cập nhật nòng, vùng trúng đạn và minimap.
- Xác minh bằng kiểm thử hai hướng, xuống bục/sàn, hết quãng đường, đổi lượt, chơi lại, chặn thao tác khi đạn đang bay, và render 960×540 / 640×360. Phòng tập giữ vị trí cố định để so sánh phát bắn.

## Tư thế nhìn ngang, bò và nằm bắn

Bản chạy đã thử chuỗi bò và chuyển vũ khí. Hình ảnh chưa đạt ở đầu, đổi chân và vị trí đeo. Dựng và nghiệm thu một Phi công ở dáng chờ và hai nhịp bò theo [khung mẫu tối thiểu](../design/avatar-layering-and-animation.md#16-khung-mẫu-tối-thiểu-cho-trang-phục-trong-trận) trước khi mở rộng. Các mốc thời lượng và mô tả bản thử bên dưới là tài liệu tham chiếu của đợt đầu.

Tham chiếu thao tác Gunny PC và Mobi. Trái/phải di chuyển và đổi hướng, lên/xuống chỉnh góc, giữ rồi thả nút bắn để phóng đạn. Dáng quỳ thấp, bò áp sát mặt sàn và ống gió dắt lưng là thiết kế của Skyline Duel. [Gunny PC](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html) · [Gunny Mobi](https://gunnymobi.vn/bai-viet/huong-dan/thao-tac-dieu-khien.html)

| Thao tác | Phản hồi trong trận |
| --- | --- |
| Chờ lượt hoặc chỉnh góc | Nhân vật nhìn ngang ở dáng thấp, hai tay rảnh. Ống gió bám neo sau lưng và đường ngắm theo hướng đang nhìn. |
| Giữ trái/phải | Phát vòng bò với hai nhịp tay/chân. Hướng đổi theo lệnh di chuyển hợp lệ và giữ lại khi nhả. Vũ khí đi cùng lưng khi đổi hướng. |
| Giữ để bắn | Khóa hướng và dừng bò. Tay rút ống gió trong khoảng 150 ms rồi vào dáng nằm kê khuỷu. Bắt đầu tích lực ngay khi giữ nút. |
| Nhả để bắn | Phát đạn đi từ nòng theo hướng đang khóa. Giữ góc đó trong loạt +1/+2, rồi giật một nhịp theo mỗi sự kiện phóng. Hạ tay và cất vũ khí khi hết động tác. |
| Hủy tích lực | Trở lại dáng chờ, cất vũ khí và xóa lực đang giữ. |

- Khi triển khai, lưu hướng riêng cho mỗi ghế trong `MatchRules` và khóa hướng vào dữ liệu loạt bắn ngay khi nhả. Khởi tạo P1 nhìn phải, P2 nhìn trái và lưu hướng qua các lượt. Dùng cùng hướng và điểm nòng cho đường ngắm, sprite vũ khí và mô phỏng. UI và rig đọc trạng thái, lớp luật chạy độc lập.
- Bản thử dùng khung ngang 16:9 trên Bến Mây và một bộ Phi công để duyệt tư thế, với nòng thấp hơn hiện tại. Bốn sprite thử được dựng bằng ImageGen từ mẫu Phi công nam đã duyệt, gồm quỳ chờ, hai nhịp bò và nằm kê khuỷu. Atlas dùng nền trong suốt, mặt quay phải, phần ống gió được vẽ riêng trong Godot. Đo lại điểm cầm ở góc thấp/cao, nét đọc khi hai người áp sát và tương quan giữa hình với vùng trúng đạn trước khi chốt luật. Sau khi duyệt, tích hợp theo ô trang phục để giữ mặt, tay áo và vũ khí đã chọn trong cả hai hướng.
- Nghiệm thu bằng kiểm thử giữ/nhả trái và phải, quay đầu sát mép sân, hết ngân sách, đổi lượt, hủy lực, bắn đảo hướng và bắn loạt. Kiểm tra tốc độ ngang và điểm phóng cùng dấu với đường ngắm, rồi xem 960×540 và 640×360. [Thiết kế trang bị](sd-11-equipment.md#nhân-vật-ghép-lớp)

Đã triển khai local. Bộ Phi công nam dùng bốn sprite đã duyệt. Các bộ khác giữ từng lớp trang phục bằng rig gập thân và vươn tay. Hướng lưu cho từng ghế, cùng điểm nòng và góc với lớp luật. Vùng trúng đạn hiện vẫn giữ kích thước cũ để làm mốc cân bằng. Xem [chín vũ khí và cách đeo](sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận).

## Luật đã duyệt cho demo

- **Địa hình** — Sân cố định làm đối chứng. SD-09 thử khoét trên Bến Mây, rồi đưa mặt nạ vào trước khi khóa trạng thái SD-06.
- **Vòng đời một lượt** — Có 20 giây trong pha ngắm. Nhả trước hạn thì giải hết loạt. Hết giờ, bỏ chủ động và bị Băng bỏ đều kết thúc lượt theo luật Delay.
- **Kết thúc** — Tối đa 30 số lượt, so % HP nếu chưa có KO hoặc rơi. Đầu hàng hoặc mất kết nối có lý do kết quả riêng. [Luật gameplay đã duyệt](sd-08-gunny-core-systems.md) · [Cấu hình và dữ liệu demo](sd-05-demo-data.md)

## Triển khai

1. **Xong** — Địa hình cố định và di chuyển giới hạn bằng quãng đường riêng. [Luật di chuyển](../rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định)
2. Thêm đồng hồ vào luật trận. Hết giờ ngắm thì mất lượt. Lớp luật nhận thời gian qua tham số để chạy được trên máy chủ.
3. Đã có giới hạn 30 lượt, so tỷ lệ HP, hiển thị số lượt và lý do, cùng đầu hàng trong menu hướng dẫn. Bằng tỷ lệ thì hòa kể cả khi đã gây sát thương. Về phòng hoặc chơi lại giữa trận tính P1 đầu hàng; P1 đầu hàng không có thưởng. Đã xem render qua màn hình ảo và sửa dải Tiếp ở giới hạn lượt.
4. Kiểm tra trọn trận local với SD-08. Nghiệm thu mốc chơi thử 2 sau SD-09, SD-10 và cân lại SD-07.
5. SD-09 thử khoét Bến Mây, dùng hình học chung cho va chạm, chỗ đứng, Bay và minimap. Kiểm tra mất chỗ đứng, rơi khỏi sân và đặt lại sân.
6. Cố định **cấu hình trận, trạng thái và sự kiện** cho [SD-06](sd-06-room-pvp.md), gồm phiên bản luật/sân, chỉ số, Delay, hạn lượt, HP, địa hình, đạn đang bay, hiệu ứng và lý do kết quả. [Mô hình dữ liệu](sd-05-demo-data.md#mô-hình-dữ-liệu)

## SD-05 · Dải Tiếp ở giới hạn lượt

**Đã sửa 2026-12-04 · Sẵn sàng commit:** `forecast()` dừng ở giới hạn lượt, kể cả lượt Băng; HUD ẩn ô dư và ẩn cả dải nếu không còn lượt ngắm. Kiểm thử luật, UI smoke và `git diff --check` đạt; đã chụp qua Xvfb ba kích thước và xem lượt 29 ở 1600×900, lượt 30 ở 640×360. Ảnh kiểm tạm ở `captures/2026-12-04/sd05-forecast/` (không commit). Chưa chơi thử web và cảm ứng thực tế; không coi đây là nghiệm thu phát hành.

**Hiện tượng:** Render lượt 30 vẫn hiện hai ghế trong dải Tiếp, dù lượt đó giải xong thì trận kết thúc. Ảnh kiểm tạm: `captures/2026-12-04/sd05-render/03-luot-30-1600.png` (không commit). `MatchRules.forecast()` hiện dự báo theo Delay mà chưa giới hạn số lượt còn lại; HUD đọc kết quả tại `_refresh_forecast()`.

**Hướng xử lý:** Giới hạn dự báo trong lớp luật theo số lượt còn lại, tính cả lượt bị Băng bỏ. Không dự báo pha ngắm sau lượt 30; HUD ẩn dải khi không còn ghế dự báo, và xử lý an toàn khi chỉ còn một ghế. Giữ thứ tự Delay và cách tính thắng/hòa hiện hành.

**Nghiệm thu:**

- Lượt 28 chỉ dự báo tối đa hai lượt còn lại; lượt 29 tối đa một lượt; lượt 30 không hiện ghế tiếp theo. Lượt bị Băng bỏ vẫn chiếm số lượt, kể cả khi rơi vào lượt 30.
- Các trường hợp Delay bằng nhau, đi liên tiếp và chọn/bỏ đạo cụ vẫn dự báo đúng trong giới hạn; kết thúc trận và phòng tập không hiện dải dự báo.
- `tests/match_rules_items.gd` và `tests/ui_smoke.gd --fixed-fps 60` đạt. Chụp lại HUD lượt 29 và 30 qua màn hình ảo ở 1600×900, 960×540 và 640×360; kiểm chữ, khoảng trống và dải Tiếp.

## Kiểm thử

- Ca cố định seed cho hết giờ ngắm, đạn còn bay khi hết giờ, cả hai cùng về 0 HP, chạm giới hạn lượt và bỏ trận.
- Nếu thử phá địa hình, kiểm tra hố tạo đúng chỗ, nhân vật mất chỗ đứng, một hoặc cả hai cùng rơi khỏi sân, và phát sau va chạm đúng với địa hình đã bị khoét.
- Chạy smoke test và chơi lại luồng sảnh → trận → kết quả → chơi lại.
- Tổ chức [mốc chơi thử 2](README.md#mốc-chơi-thử): hai người tự chơi hết trận trên cùng máy.
