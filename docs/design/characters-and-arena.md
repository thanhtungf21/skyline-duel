# Nhân vật và bản đồ

- [Rig chibi](../../equipment/avatar_rig.gd) ghép thân, đầu và các lớp trang bị từ danh mục, mỗi món có thể tách lớp trước/sau bằng đa giác trên atlas. Sảnh, phòng, màn Trang bị và arena dùng cùng rig có trạng thái, cùng bộ hoạt ảnh đứng, bắn, trúng đòn, đạo cụ, Bay, gục và thắng. Dùng mốc chân để đặt nhân vật trên mặt sân, lật theo hướng nhìn và xoay vũ khí quanh đầu nòng theo góc ngắm. [Xếp lớp và hoạt ảnh](avatar-layering-and-animation.md#9-đã-triển-khai) · [Trang bị local](../plan/sd-11-equipment-preparation.md#bản-local)
- Dùng vị trí chân và nòng từ luật trận để khớp hình với điểm phát đạn. So các tư thế ngắm thấp, cao, giật khi bắn và hết HP. Đọc thêm [mô phỏng đạn và va chạm](../rules/ballistics.md) khi thay vùng va chạm.
- Sân ảnh vẽ các lớp trời, cảnh xa, đất, trang trí và mây gần từ PNG; va chạm và bản đồ nhỏ đọc cùng `terrain.json`.
- Học từ các game tham chiếu ở mức cơ chế và khả năng đọc thông tin. Dùng nhân vật, bố cục và tài nguyên riêng của Skyline Duel. Khi thêm tài nguyên từ bên ngoài, ghi nguồn và điều kiện sử dụng cùng thay đổi.

## Sân đã lưu trữ (2026-12-14)

Mái nhà hoàng hôn, Bến Mây và Cầu Vồng (ba sân dựng bằng code) đã bỏ khỏi game và chuyển vào [`art/archive/map-cu/`](../../art/archive/map-cu/README.md). Lý do và số đo: [Đánh giá map](map-danh-gia-2026-12-14.md). Mô tả cũ của Bến Mây, tháp chắn và bục hàng tra ở lịch sử Git trước nhánh `chore/map-archive`.

## Đoàn Tàu Mây và Đền Đỉnh Gió (SD-09)

Hai sân vẽ tay, là hai sân duy nhất của game (Đền Đỉnh Gió mặc định). Ảnh đất PNG là nguồn duy nhất cho hình và va chạm:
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

