# SD-06 — PvP bằng mã phòng

Phụ thuộc SD-05 bước 6 sau khi luật SD-08–SD-10 và SD-07 đã chơi thử local. Bản web dùng mặc định Công bằng. [Cấu hình demo và hợp đồng dữ liệu](sd-05-demo-data.md) · [Nền tảng đã chốt](README.md#đã-chốt)

1. Dùng WebSocket làm lớp truyền tải duy nhất, máy chủ Godot chạy headless. Bản export web không dùng được ENet/UDP. Bản PC sau này kết nối cùng máy chủ. Chuẩn bị tên miền, chứng chỉ TLS và nơi đặt máy chủ, vì trang chạy HTTPS chỉ kết nối được tới `wss://`. Khi tab chạy nền, trình duyệt làm chậm bộ đếm giờ, nên máy khách phải nhận lại trạng thái từ máy chủ khi tab hoạt động lại.
2. Chủ phòng chọn sân, đạo cụ và chế độ chỉ số trước trận. Máy chủ cấp ghế, tra bộ mẫu từ ID và khóa cấu hình khi bắt đầu. Khi mất kết nối, người chơi có 30 giây nối lại, đồng hồ trận tiếp tục chạy.
3. Đặt luật và trạng thái trận phía máy chủ. Lệnh từ máy khách phải gắn với người gửi và lượt, được kiểm tra pha, thời gian, góc/lực hợp lệ, giới hạn di chuyển và chi phí kỹ năng. Xử lý lệnh trùng hoặc đến muộn trước khi mô phỏng.
4. Máy chủ mô phỏng và gửi kết quả chính thức: điểm nổ, máu, hố nổ, vị trí và kết quả. Máy khách diễn hoạt đường bay rồi khớp theo kết quả đó, nên sai lệch số thực giữa các nền tảng không làm lệch trận.
5. Gửi ảnh chụp có số thứ tự sự kiện, phiên bản sân, hố, vị trí, HP, Delay và hạn ngắm khi kết nối lại. Nếu còn đạn bay, gửi thông số loạt và từng viên. Máy khách áp lại hố lên mặt nạ gốc, rồi nhận các sự kiện mới. [Trạng thái nối lại](sd-05-demo-data.md#trạng-thái-khi-kết-nối-lại)
6. Ghi sự kiện trận ở máy chủ: bắt đầu, kết thúc, người thắng, người đi trước, mất kết nối, bỏ trận. Dữ liệu này dùng cho các chỉ số trong [lộ trình tới phát hành](README.md#lộ-trình-tới-phát-hành).
7. Kiểm thử trên hai máy với kết nối bình thường, mất kết nối, kết nối lại giữa lượt và gửi lệnh trùng. Trận cục bộ tiếp tục dùng lớp luật chung.
8. Tổ chức [mốc chơi thử 3](README.md#mốc-chơi-thử). Dùng thời gian thực tế của SD-06 để dự báo lại các giai đoạn sau, vì đồng bộ địa hình và kết nối lại là hai phần dễ kéo dài.
