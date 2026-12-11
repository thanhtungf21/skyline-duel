# MB-19 · Tự kiểm cổng A

**Đạt cổng A trên bản ghép Pillow.** Bốn bộ phối lấy từ một bộ khung tay theo từng cơ chế. Phi công nữ dùng thân B chung của Phi công và đầu F2, tóc T1 theo MB-6.

| Hạng mục | Kết quả |
| --- | --- |
| Vai gần → tâm nắm | Bắn 11,52 px (0,349 H), ném 11,55 px (0,350 H). |
| Đường kính ngang của nắm gần | Thiết kế 9,65 px (0,292 H). Alpha ≥ 128 còn 6 px ở 640×360. |
| Mặt cắt cẳng tay khi ngắm | Đo tại x = 9 px từ chân trên alpha ≥ 128, lấy mẫu ×16. Bắn và ném đều 4,69 px (0,142 H). |
| Tầm duỗi khi nhả | 13,20 px (0,400 H). Nắm lấy đà thứ hai ở x = 0,2 px, lùi vai 3,30 px (0,100 H). |
| Lòng tay và chuôi | 54/54 ca ở 960, 640 và ×4, hai hướng, gồm 6 món và các biến thể có sprite Pow riêng. Giao nhau ít nhất 16 px ở một ca 640, ngưỡng alpha ≥ 128. Đã kiểm thêm hai khung lấy đà của Boomerang Pow và hai dạng Minotaur. |
| Màu và vai | Đối chiếu tờ ghép bốn bộ. Lấy ba màu vải từ đúng tờ thân và ba màu nắm từ đầu B, ma-nơ-canh dùng xám. Tô liền mép vai bằng phần chồng vải chuyển alpha phía trong áo, vuốt nhỏ cổ tay để khớp nét thân. |

- [Tỉ lệ](01-ti-le.png), [các lớp tay](02-khung-tay.png), [tờ ghép](03-ghep.png).
- [Pháo](04-nhip-phao.png) · [GIF](04-nhip-phao.gif).
- [Sấm Sét](05-nhip-sam-set.png) · [GIF](05-nhip-sam-set.gif).
- [Boomerang và Minotaur](06-boomerang-minotaur.png). Khi lấy đà, tay cầm đi qua trước vùng má để đọc được Boomerang bung cánh và búa giơ lên. Boomerang Thường đổi hướng cánh, Pow v1 đổi từ hình khép sang đúng sprite mở đã duyệt.
