# SD-11 · MB-23 · C0a vòng 2 · Chỉ dẫn dựng

Vòng này dùng Pillow với PNG gốc của Skyline Duel. Không có lần sinh ảnh mới hoặc prompt gửi ImageGen. Các chỉ dẫn dưới đây ghi phần vẽ mới được triển khai trong [dung-to.py](dung-to.py).

- **Sọ trọc nam và nữ.** Dựng vòng sọ tròn nhìn phải theo độ đầy của `dau-tron-*.png` V3. Đặt đỉnh hữu hình tại y200, bo gáy, nối đường viền với tai và trán bên dưới mái. Lấy màu trung sắc da V3, tô cel ba bậc với sáng trên trái, nét nâu 8 px. Tạo mặt nạ tóc theo mép da từ chính `dau-toc-*.png`, ghép sọ trong vùng tóc và giới hạn alpha theo ảnh gốc. Sao lại hai bản chớp từ vòng 1.
- **Váy nữ.** Giữ cạp ôm hông theo mốc y1021 và cao độ gấu vòng 1. Dựng gấu liền, xòe nhẹ trước và sau. Vẽ các nếp mở về gấu, xanh mòng két `#277578`, dùng các mảng xanh tối và sáng để diễn tả nếp. Giữ nguyên tay gần và phần cạp trước đã có, che mẩu tay xa bằng váy. Lấy `than-NV0d-nu.png` làm mẫu nếp và quần trong.
- **Tờ đối chiếu.** Dùng nền đặc sáng, vẽ nhãn và số bằng Pillow với cột riêng. Ghi rõ vai, thắt lưng và gối là mốc dựng. Dựng lại tờ thu nhỏ theo H = 33 và 22 px và tờ váy theo nearest 2×.
