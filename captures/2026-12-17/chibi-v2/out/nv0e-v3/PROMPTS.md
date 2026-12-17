# SD-11 · MB-22 · Thao tác vá NV0e V3

Nguồn từng lớp là [NV0e V2 cân tay](../nv0e-v2-can-tay/GHI-CHU-CONG-A.md). Dùng ảnh NV0d để lấy màu gốc của tròng, đối chiếu nét và so ảnh ghép. Giữ thứ tự ghép và khung RGBA 1200 × 1800. Tất cả thao tác dưới đây chạy bằng [script dựng V3](dung-nv0e-v3.py).

| Tệp | Thao tác |
| --- | --- |
| `mat-trong-{nam,nu}.png` | Bám mép trong nét tròng NV0d bằng đường cong, lấy mẫu khử răng cưa dưới pixel. Chia từng kênh RGB của NV0d cho màu nhân mặc định, lấy trung bình có trọng số theo bình phương hệ số màu, rồi đưa qua đường cong tông liên tục và nén nhẹ các vùng sáng nhất. Lấy các điểm lân cận ước lượng xám dưới đốm sáng. Nén lõi đồng tử tối đa 39. Trong đường bao, dùng alpha để khi nhân màu và ghép lên nền tối của lớp mắt trắng, độ sáng theo sát NV0d. |
| `mat-trang-nam.png` | Nối và làm liền nét tối ôm tròng, dọn mi lạc phía sống mũi mắt trái, dọn vụn sáng ở mép khuôn cũ. |
| `mat-trang-nu.png` | Nối nét ôm tròng, dọn các đoạn nét mi thừa chạy về phía tai ở cả hai bên. |
| `than-NV0d-nu.png` | Làm trơn đường bao từ hàng lân cận. Căn mẫu màu viền theo khoảng cách tới đường bao, lấy trung vị rồi chuyển mềm vào da. Phản chiếu vùng vá qua trục x600. |
| `toc-sau-nu.png` | Lấy màu từ lọn tóc ngay trên mép cắt, nối mép cong ở điểm chạm cẳng tay và dọn các hạt sáng giữa lọn tóc và tay. |
| `long-may-nam.png` | Vẽ lại dáng hai mày theo NV0d bằng đường Bézier, bo hai đầu, giữ màu nâu ấm. Dọn phần nét cũ còn dính ở lớp mắt trắng. |
| `dau-tron-nam.png` | Lọc đường bao quai hàm trái và lấy lại mẫu RGBA theo cung trơn, giữ chuyển tiếp có sẵn vào cằm và cổ. |
| `dau-tron-nu.png` | Dọn các hạt alpha nhỏ rời quanh mép tai, giữ nét tai và phần da bên trong. |
| `mieng-ma-nu.png` | Phản chiếu phần ngoài của má trái, chuyển mềm qua má phải để làm liền vệt cắt ở chỗ nối tai. |
| Các lớp còn lại | Chép nguyên tệp từ V2 cân tay. |
| `thu-mau-mat-{nam,nu}.png` | Ghép lại đủ bảy ô, đưa màu mặc định V3 vào ô Hổ phách của nam và ô Mòng két của nữ. |
| `ghep-lai-{nam,nu}.png`, `troc-khong-toc-{nam,nu}.png`, `so-tay-truoc-sau-nu.png` | Ghép lại từ các lớp đã xuất. Tờ trọc và tờ so tay dùng nền ô cờ và phóng 2× theo pixel. |

`nguon-can-tay.png`, `so-tay-truoc-sau-nam.png` và script cân tay được giữ cùng bộ để đối chiếu nguồn. Script cân tay bản sao có chặn chạy để bảo vệ tệp V3. Chạy [script rà của vòng 2 đã đổi đường dẫn](ra-doc-lap/ra-nv0e-v3.py) từ thư mục `chibi-v2`. Lần đầu giữ cách tự ước lượng màu của Claude. Lần hai chạy với `--mau-mac-dinh` để xuất các tờ rà theo đúng màu V3 và kiểm việc ghép độc lập từng pixel.
