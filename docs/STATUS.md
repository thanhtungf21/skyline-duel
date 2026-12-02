# Tiến độ Skyline Duel

Cập nhật 2026-12-02. Sảnh và HUD dành cho bản đấu 1v1 cục bộ.

| Mã | Hạng mục | Trạng thái | Tiêu chí nghiệm thu |
| --- | --- | --- | --- |
| SD-01 | Đấu tọa độ cục bộ | Hoàn thành | Hai người đổi lượt sau khi đạn rơi hoặc ra ngoài sân. Góc, lực, gió và sát thương ảnh hưởng đến kết quả. Có thể thắng, hòa và chơi lại. |
| SD-02 | Sảnh, HUD và nhân vật chibi | Hoàn thành | Vào trận, chỉnh góc và giữ–thả để bắn bằng phím hoặc nút trên màn hình. HUD đồng bộ lượt, hướng gió, bản đồ nhỏ, góc, lực, máu, thể lực và kết quả. Kỹ năng trừ thể lực và tác động đúng đến trận. Chibi có màu riêng, quay mặt vào sân và xoay thiết bị theo góc ngắm. Chơi lại và về sảnh được trong trận. |
| SD-02 | Sảnh chọn sân và bản đồ Bến Mây | Hoàn thành | Sảnh cho phép xem trước và chọn hai sân bằng chuột hoặc bàn phím. Bến Mây chơi được từ sảnh, có bệ đối xứng và vật cản khớp với va chạm lẫn bản đồ nhỏ. Chơi lại đúng sân đã chọn và trở về được sảnh. |
| SD-03 | Tài liệu và đồng bộ giữa thiết bị | Đã có remote, chờ máy thứ hai | Thiết kế, luật, kế hoạch và quy trình có thư mục với mục lục, tài liệu theo chủ đề và quy ước mở rộng. `MEMORY.md` ghi điểm tiếp tục và tối đa 5 mục gần đây. Chụp ảnh Godot qua màn hình ảo mà không lấy focus desktop. Thiết bị thứ hai clone đúng nhánh và tiếp tục được từ điểm bàn giao. |
| SD-04 | Phòng tập bắn | Kế tiếp | Vào phòng tập từ sảnh, bắn liên tiếp vào mục tiêu và đặt lại bia mà không phải đổi lượt. Trọn quỹ đạo phát trước hiện dạng bóng mờ đến phát kế tiếp. Có công tắc tắt kỹ năng cho buổi chơi thử. Bản web chạy được trên trình duyệt máy tính và điện thoại. Hoàn thành mốc chơi thử 1 qua link bản web và ghi kết quả. |
| SD-05 | Lượt và trận hoàn chỉnh | Dự kiến | Trận local có đồng hồ lượt, di chuyển giới hạn, giới hạn số lượt và xử thua khi bỏ trận. Địa hình phá hủy và rơi khỏi sân theo quyết định đã chốt. Có ca kiểm thử cho hết giờ, đạn còn bay khi hết giờ, cùng về 0 HP và rơi khỏi sân. Cấu trúc trạng thái trận được ghi trong luật. |
| SD-06 | PvP bằng mã phòng | Dự kiến | Hai thiết bị vào cùng một phòng. Máy chủ kiểm tra lệnh, giữ trạng thái trận và công bố kết quả. Hai máy hoàn thành nhiều trận liên tiếp và thấy cùng lượt, máu, vị trí, địa hình và kết quả, kể cả sau khi một người kết nối lại. |

## Bàn giao

- **SD-02 · Sảnh và Bến Mây** — Nhánh `sd-02/sanh-ben-may` bổ sung hai thẻ bản đồ có ảnh xem trước. Bến Mây mở mặc định, có hai bệ đối xứng và tháp chắn giữa sân. Có thể chọn lại Mái nhà hoàng hôn. [Thiết kế và kết quả mô phỏng](design/characters-and-arena.md#bến-mây) · [Sảnh](../screenshots/hub-ben-may.png) · [Trận ở Bến Mây](../screenshots/ben-may.png)
- **Kiểm thử Bến Mây** — Smoke test đạt trên Godot 4.7.2, gồm chọn sân bằng chuột và bàn phím, chơi lại đúng sân, đạn chạm tháp, bắn qua tháp từ hai phía ở gió 0 và hai mức biên, và kết thúc trận bằng phát trúng. Đã kiểm tra render sảnh 960×540 và 640×360, sân Bến Mây 960×540 qua Xvfb. Còn chờ chơi thử bằng cảm ứng trên thiết bị thật.
- **Lộ trình** — Đã đối chiếu với lộ trình tham chiếu cho game pháo kích theo lượt. Thêm SD-05 Lượt và trận hoàn chỉnh trước PvP, đổi PvP thành SD-06, thêm mốc chơi thử, quyết định cần chốt và [lộ trình tới phát hành](plan/README.md#lộ-trình-tới-phát-hành). Đã chốt [nền tảng chính là web](plan/README.md#đã-chốt), SD-06 dùng WebSocket. Còn cần chốt địa hình phá hủy trước SD-05.
- **Việc kế tiếp** — Dùng Bến Mây để thử các góc, lực và điểm rơi. Khi đưa sảnh mới vào nhánh nền, gắn lối vào phòng tập SD-04 cạnh luồng 1v1 hiện tại. Xem [điểm tiếp tục](../MEMORY.md#tiếp-tục-từ-đây) và [kế hoạch phòng tập](plan/sd-04-practice.md).
- **SD-03** — Đã chia tài liệu thành các thư mục theo chủ đề và kiểm tra liên kết từ [mục lục](README.md) cùng [bộ nhớ phiên](../MEMORY.md). Phiên trước đã xác minh push, clone và smoke test với remote Git tạm cục bộ. Đã gộp SD-02 và SD-03 vào `main`, đẩy lên remote GitHub, đối chiếu bằng `git ls-remote` và xóa hai nhánh đã gộp. Còn chờ máy thứ hai clone để nghiệm thu đồng bộ.
- **SD-02 đợt đầu** — Sảnh xem trước sân mái nhà. HUD có thanh kéo góc, vạch lực phát trước, gió, bản đồ nhỏ và hai kỹ năng dùng thể lực. Luật kỹ năng ở `battle/match_rules.gd`. Mô hình chibi 2D vẽ theo lớp từ điểm chạm chân và xoay thiết bị theo góc ngắm trong `battle/chibi_art.gd`.
- **Chụp ảnh nền** — Đã xuất PNG 960×540 của sảnh và trận đấu qua Xvfb trên Godot 4.7.2. Mặc định dùng [quy trình chụp nền](workflow/screen-capture.md) để tránh làm gián đoạn công việc trên desktop.
- **Ảnh đợt đầu** — [Sảnh](../screenshots/hud/01-sanh.png) · [Tích lực](../screenshots/hud/02-tich-luc.png) · [Đạn bay](../screenshots/hud/03-dan-bay.png) · [Chuyển lượt](../screenshots/hud/04-doi-luot.png) · [Kết quả](../screenshots/hud/05-ket-qua.png).
- **Kiểm thử** — `tests/ui_smoke.gd` đạt trên Godot 4.7.2 với phím, chuột, thanh góc, giữ–thả, tiêu và hồi thể lực, hiệu ứng sát thương, đổi lượt, chơi lại và về sảnh. Đã xem bản render ở 960×540 và màn kết quả ở 640×360.
- **Cần xác nhận trên thiết bị** — Thao tác giữ và thả bằng cảm ứng cần được thử trên điện thoại hoặc máy tính bảng.
- **Đồng bộ** — Nhánh Bến Mây đã commit cục bộ. Bộ duyệt tự động chặn push. GitHub trả về quyền hiển thị công khai cho `origin`. Remote là `https://github.com/thanhtungf21/skyline-duel.git`. `main` đã gộp SD-02 và SD-03 và là nhánh nền cho SD-04. [Quy trình đồng bộ](workflow/git-sync.md)
