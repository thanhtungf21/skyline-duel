# Hướng dẫn thiết kế

Skyline Duel là game bắn tọa độ 2D theo lượt. Người chơi đọc sân và gió, chọn góc, lấy lực, quan sát điểm rơi rồi điều chỉnh ở lượt sau. Mỗi chỉ báo trên màn hình cần phục vụ một bước trong vòng chơi đó.

## Sảnh và HUD

- Sảnh ưu tiên lối vào chế độ chơi, xem trước sân và phím điều khiển chính. Cảnh sảnh bắt đầu ở [`ui/hub.tscn`](../ui/hub.tscn).
- HUD hiện đặt lượt, gió, máu, thể lực và bản đồ nhỏ ở trên. Góc, lực, nút bắn và kỹ năng nằm sát cạnh dưới. Chừa vùng giữa cho quỹ đạo đạn và điểm nổ.
- Dùng màu nhận diện đi kèm nhãn P1/P2. Dùng cả mũi tên và số để đọc gió. Giữ chữ số góc/lực dễ thấy trong lúc thao tác và dùng trạng thái vô hiệu khi lệnh không hợp lệ.
- Kiểm tra phím, chuột và luồng chạm tương ứng. Khi bàn giao thay đổi thao tác cảm ứng, ghi rõ thiết bị thật đã thử hay còn chờ.

## Nhân vật và bản đồ

- Nhân vật chibi vẽ theo lớp trong [`battle/chibi_art.gd`](../battle/chibi_art.gd), gồm chân và thân, đầu và kính, tay và thiết bị. Dùng mốc chân để đặt nhân vật trên mặt sân. Lật theo hướng nhìn và xoay thiết bị theo góc ngắm.
- Dùng vị trí chân và nòng từ luật trận để khớp hình với điểm phát đạn. So các tư thế ngắm thấp, cao, giật khi bắn và hết HP. Đọc thêm [luật trận](RULES.md) khi thay vùng va chạm.
- Nền sân hiện dùng lớp trời, thành phố và mặt mái. Giữ vật cản nổi trên nền, dùng cùng vị trí sân khi vẽ, tính va chạm và hiển thị bản đồ nhỏ.
- Học từ các game tham chiếu ở mức cơ chế và khả năng đọc thông tin. Dùng nhân vật, bố cục và tài nguyên riêng của Skyline Duel. Khi thêm tài nguyên từ bên ngoài, ghi nguồn và điều kiện sử dụng cùng thay đổi.

## Quy trình triển khai

1. Ghi mục tiêu người chơi và tiêu chí nghiệm thu theo mã task trong [tiến độ](STATUS.md). Xác định các trạng thái giao diện sẽ thay đổi.
2. Dựng trong scene đang dùng và nối điều khiển với luồng thật. Dùng lại thành phần chung trong [`ui/duel_ui.gd`](../ui/duel_ui.gd) khi phù hợp.
3. Chạy smoke test. Xem bản render 960×540 và một kích thước nhỏ hơn khi đổi bố cục. Kiểm tra chữ tiếng Việt, nút có thể thao tác và trạng thái ngắm, tích lực, đạn bay, đổi lượt, kết quả liên quan.
4. Cập nhật ảnh liên quan trong [bộ ảnh HUD](../screenshots/hud/) và ghi kết quả kiểm tra ở [bàn giao](STATUS.md#bàn-giao).

## Tham chiếu SD-02

- Dùng mũi tên chỉnh góc và giữ Space lấy lực theo hướng dẫn Gunny PC. Mốc đối chiếu là bản 4.0 Thú cưng đại chiến (2012). [Thông báo Gunny 4.0](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/tong-hop-cap-nhat-gunny-4-0-thu-cung-dai-chien.html) · [Cách bắn](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html)
- Dùng nút giữ–thả trên màn hình theo Gunny Mobi và chế độ tích lực của DDTank Mobile. Bản đồ thu nhỏ và vạch lực hỗ trợ người chơi tự căn góc và lực, theo vòng chơi cung đạn của DDTank Web và Origin. [Gunny Mobi](https://gunnymobi.vn/bai-viet/huong-dan/thao-tac-dieu-khien.html) · [DDTank Web và Mobile](https://www.ddtank.com/) · [DDTank Mobile](https://play.google.com/store/apps/details?id=com.wan.ddten) · [DDTank Origin](https://play.google.com/store/apps/details?id=com.road7.ddtankbr.gp)
