# Nhân vật và bản đồ

- [Rig chibi](../../equipment/avatar_rig.gd) ghép thân, đầu và các lớp trang bị từ danh mục, mỗi món có thể tách lớp trước/sau bằng đa giác trên atlas. Sảnh, phòng, màn Trang bị và arena dùng cùng rig có trạng thái, cùng bộ hoạt ảnh đứng, bắn, trúng đòn, đạo cụ, Bay, gục và thắng. Dùng mốc chân để đặt nhân vật trên mặt sân, lật theo hướng nhìn và xoay vũ khí quanh đầu nòng theo góc ngắm. [Xếp lớp và hoạt ảnh](avatar-layering-and-animation.md#9-đã-triển-khai) · [Trang bị local](../plan/sd-11-equipment-preparation.md#bản-local)
- Dùng vị trí chân và nòng từ luật trận để khớp hình với điểm phát đạn. So các tư thế ngắm thấp, cao, giật khi bắn và hết HP. Đọc thêm [mô phỏng đạn và va chạm](../rules/ballistics.md) khi thay vùng va chạm.
- Sân mái nhà dùng các lớp trời, thành phố và mặt mái. Giữ vật cản nổi trên nền, dùng cùng vị trí sân khi vẽ, tính va chạm và hiển thị bản đồ nhỏ.
- Học từ các game tham chiếu ở mức cơ chế và khả năng đọc thông tin. Dùng nhân vật, bố cục và tài nguyên riêng của Skyline Duel. Khi thêm tài nguyên từ bên ngoài, ghi nguồn và điều kiện sử dụng cùng thay đổi.

## Bến Mây

Bến Mây là sân thử 1v1 thứ hai. Hai người đứng ở x=172 và x=788, cùng độ cao. Hai bệ cao 48 đơn vị tính từ sàn dưới. Tháp chắn rộng 104 đơn vị ở giữa sân, cao hơn mặt bệ 96 đơn vị. Hai vị trí có khoảng cách và góc vượt tháp như nhau. Gió và thứ tự lượt vẫn ảnh hưởng đến trận.

- **Cách chơi** — Bắn thấp có thể chạm mặt bên tháp. Bắn vòng qua tháp vẫn phải canh lực vì đối thủ đứng trên bệ. Đạn thiếu lực có thể chạm bục hàng hoặc sàn thấp. Hai bục hàng đối xứng rộng 72, mặt ở y=390. Viền hổ phách đánh dấu các mặt địa hình có va chạm. Toàn bộ địa hình Bến Mây cố định trong bản thử này. [Tham chiếu Fans Hawaii](references.md#sd-04--hud-chiến-đấu-và-bến-mây)
- **Mốc tham khảo** — Mô phỏng Godot ở gió 0 cho thấy 20° / 75% trúng tháp, còn 45° / 70% trúng trực tiếp từ cả hai phía và gây 220 HP sát thương (thang 1000 HP từ SD-07). Ở 45°, giảm về khoảng 65% khi gió mạnh xuôi hướng bắn. Smoke test kiểm tra cả gió ngược ở mức mạnh nhất.
- **Cần quan sát khi chơi thử** — Người mới có nhận ra đạn chạm tháp hay rơi thiếu lực từ quỹ đạo và điểm nổ không. Ghi số lượt để có phát trúng đầu tiên ở mỗi phía và lưu góc, lực, gió nếu một bên liên tục bắn hụt.
- **Nguồn dữ liệu** — [Hình học bản đồ](../../battle/duel_map.gd) cấp các hình chữ nhật cho luật va chạm và bản đồ nhỏ. [Lớp vẽ Bến Mây](../../battle/skyport_art.gd) dùng đúng biên hình học đó cho bệ, sàn và tháp. [Ảnh trận](../../screenshots/ben-may.png)

## Đoàn Tàu Mây và Đền Đỉnh Gió (SD-09)

Hai sân vẽ tay đầu tiên, chọn được cùng ba sân cũ (giữ Bến Mây). Ảnh đất PNG là nguồn duy nhất cho hình và va chạm:
pixel alpha > 100 là đất, [`tools/alpha_to_terrain.py`](../../tools/alpha_to_terrain.py) đổi thành cột `Rect2` 4 px
trong `art/maps/<id>/terrain.json` (`fore` khoét được, `dead` bất hoại). Hai sân không có sàn đáy chung: mất mặt đỡ là
rơi khỏi sân và thua.

- **Đoàn Tàu Mây** (`SKYTRAIN`) — năm toa trên mây, nóc y 610, khe 20–24 px. Toa giữa hai tầng là chỗ cao duy nhất,
  hai đầu là dốc leo được. Khoét mép ván chìa ra trên khe làm đối thủ rơi. Cuộn trời / cảnh xa / mây gần 0,06 / 0,20 / 1,15.
- **Đền Đỉnh Gió** (`WIND_TEMPLE`) — hai đỉnh đối xứng y 470, bậc thang xuống cầu 32 px, cổng giữa chặn đi bộ có ý.
  Một hố r28 không thủng cầu, hai hố chồng thì thủng. Chân núi bất hoại. Cuộn 0,10 / 0,30 / 1,12.
- **Cân bằng** — gió 0, góc 45°: cả hai phía trúng ở lực 48%.
- **Nguồn dữ liệu** — [`duel_map.gd`](../../battle/duel_map.gd) nạp `terrain.json`, `Maps.indestructible` cấp hình
  bất hoại cho `MatchRules._cut_platform`. [`image_map_art.gd`](../../battle/image_map_art.gd) vẽ các lớp, khoét ảnh đất
  theo `craters` đúng hình hố của luật (lệch ≤ 1 cột 4 px), viền hố theo chất liệu và xoá mép mềm lơ lửng.
  Thiết kế, cổng duyệt và số đo: [skill thiết kế map](../skills/skyline-map-design/SKILL.md).

