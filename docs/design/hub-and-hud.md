# Sảnh và HUD

- Sảnh 1v1 cục bộ hiển thị hai thẻ bản đồ có ảnh xem trước và tô viền vàng cho sân đang chọn. Khung bên phải cho biết vật cản và gợi ý ngắm. Nút Vào trận mở sân đang chọn. Bến Mây được chọn mặc định khi mở sảnh. Cảnh sảnh bắt đầu ở [`ui/hub.tscn`](../../ui/hub.tscn).
- HUD hiện đặt lượt, gió, máu, thể lực và bản đồ nhỏ ở trên. Góc, lực, nút bắn và kỹ năng nằm sát cạnh dưới. Chừa vùng giữa cho quỹ đạo đạn và điểm nổ.
- Dùng màu nhận diện đi kèm nhãn P1/P2. Dùng cả mũi tên và số để đọc gió. Giữ chữ số góc/lực dễ thấy trong lúc thao tác và dùng trạng thái vô hiệu khi lệnh không hợp lệ.
- Kiểm tra phím, chuột và luồng chạm tương ứng. Khi bàn giao thay đổi thao tác cảm ứng, ghi rõ thiết bị thật đã thử hay còn chờ.

## Minh họa sảnh

Tham khảo cách Gunny Mobi dùng một cảnh minh họa làm trang chính và đặt lối vào khu thi đấu trên cảnh. Bố cục thẻ chọn sân và minh họa cảng nổi được thiết kế cho Skyline Duel. [Hướng dẫn giao diện Gunny Mobi](https://gunnymobi.vn/bai-viet/huong-dan/giao-dien-tro-choi.html) · [Ảnh sảnh trong Godot](../../screenshots/hub-ben-may.png)

Ảnh [Bến Mây](../../art/skyport.webp) được tạo bằng ImageGen tích hợp, thu nhỏ còn 1440×810 và nén WebP cho game. Cùng tranh nền được dùng trong trận với lớp phủ giảm độ tương phản phía sau quỹ đạo.

> Use case: illustration-story. Asset type: full-bleed 16:9 landscape background illustration for a cheerful original 2D artillery game lobby, Skyline Duel. An original skyport built above a sea of clouds, airy art-deco hangars with teal roofs and brass fittings clustered at the lower edges, sculpted turquoise copper, tiny wind pennants, an orange airship in the upper right, distant floating rooftops, sunlit cream cloudbanks and cerulean sky. Strong atmospheric layering and clean cartoon silhouettes. Hand-painted polished storybook game illustration, solid color masses, creamy highlights, blue shadows, playful. Leave upper center and center-left comparatively calm with softly shaded sky for the real UI; put most architectural detail and a larger skyport tower on the right, a rooftop lookout filling lower left. Edge-to-edge scene. No lettering, no logos, no interface, no frames, no existing game assets, no characters.
