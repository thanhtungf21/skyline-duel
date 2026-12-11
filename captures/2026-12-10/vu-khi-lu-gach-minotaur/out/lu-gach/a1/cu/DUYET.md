# SD-11 · Lu Gạch · A1 Chọn dáng

**Chờ người dùng chọn A, B hoặc C.** Khuyến nghị **A · Lu tròn**. Bụng tròn, dây xanh lam và viên gạch nhô khỏi miệng giữ nhận diện Lu Gạch hiện tại. Khi lên Pow, nhân vật cầm một khối gạch dạng nêm, thấp và rộng, có lõi vàng nứt chữ Y. Cặp hình bóng phân biệt được ở 20 px.

[Tờ duyệt](brick-dang.png) · [A ở 640×360](brick-640-a.png) · [B ở 640×360](brick-640-b.png) · [C ở 640×360](brick-640-c.png) · [Sáu prompt](../../../PROMPTS.md)

| Mẫu | Thường | Pow | Che vùng đầu ở 640×360 khi thử nắm |
| --- | --- | --- | ---: |
| **A · Lu tròn** | Lu cam bụng tròn, cổ thấp và dây thừng xanh lam. **0,72 H** | Khối nêm vỡ, vết nứt vàng chữ Y. **0,77 H** | 26 / 19 px |
| **B · Lu cao có quai** | Thân thon, hai quai gốm, dây xanh quấn eo. **0,76 H** | Lõi lò vỡ hình thoi, chóp khuyết và mấu gạch nổi. **0,78 H** | 27 / 38 px |
| **C · Giỏ gạch quai xách** | Thành lùn, quai xanh vòng cung có lỗ trống. **0,73 H** | Khối ngang ba chấu, lõi vàng ở giữa. **0,78 H** | 26 / 3 px |

- **Cỡ và hướng.** Dùng H = 33 px ở khung 960×540 theo P2. Sáu mẫu có cạnh dài nhất từ 0,72 đến 0,78 H. Hàng so dùng cùng thước với Lu Gạch hiện tại 19 px, Phi Tiêu 25 px và Lựu Đạn 28 px theo `carry_size`. Ô lớn và ô 48 px giữ hướng gốc. Mẫu 20 px có cả bản màu và mặt nạ hình bóng.
- **Tư thế.** Dùng nguyên `than-cam-nem-x4.png` của Phi công P2. Bắp tay 0,20 H, cẳng tay 0,18 H, tâm nắm (18,16; −8,10) từ chân ở hệ 960×540. Vũ khí giữ góc 0° khi ngắm. Cung cạnh nhân vật minh họa góc ngắm.
- **Điểm nắm và nhả.** Vòng lam là tâm nắm. Vòng lục là điểm nhả P2 (31; −17) từ chân ở hệ 960×540, đổi dấu X khi quay trái. Vùng tô hồng và số đo tính giao của alpha vật cầm với mặt nạ vùng đầu MB-17. B Pow che nhiều nhất ở cách nắm đang trình, tập trung gần miệng và phần dưới mắt.
- **Đeo và cầm trong trận.** Hình 640×360 có lu đeo lưng dưới và viên gạch trong tay theo P2, kế bên là trạng thái cầm vật Pow. Hai ô “Thử nắm” cho xem vùng che khi đưa cả món tới vị trí nắm. Viên gạch thường trong khung vẫn là hình minh họa P2. Tờ đạn sprite thuộc A2.
- **Nguồn.** Sáu ảnh ImageGen ở `nguon/`. `python3 dung-to.py` ghép concept, nền Bến Mây, mốc và nhãn bằng Pillow. Các khung 640×360 là ảnh ghép tĩnh. Bản render Godot thuộc cổng B.

Dừng ở **A1 Lu Gạch**. Bước tiếp theo sau khi chọn dáng là **A2 Lu Gạch**.
