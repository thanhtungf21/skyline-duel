# SD-11 · MB-22 · NV0e — Thao tác tách lớp

Tách và vẽ bù bằng mặt nạ Bézier, phép ghép alpha và thư viện Pillow. Nguồn hình duy nhất là [NV0d nam áo phông](../nv0d/chinh-dien-nam-ao-phong.png) và [NV0d nữ](../nv0d/chinh-dien-nu.png). [Nam áo ba lỗ](../nv0d/chinh-dien-nam-ba-lo.png) dùng để kiểm tra pixel đầu. Đọc mốc sọ y200, mắt y550 và cằm y700 từ [A1](../../nv0c/khung/so-do-A1.json).

Các thao tác dùng tọa độ ảnh nguồn, canvas RGBA 1200 × 1800. Nội suy mặt nạ ở 4 mẫu mỗi chiều để giữ mép mảnh. Lớp có thể đặt tại `(0, 0)` với tỉ lệ `(1, 1)` khi ghép. Chỉ thu ảnh ở bước dàn tờ thử.

| Tệp, áp dụng cho cả hai hậu tố | Thao tác |
| --- | --- |
| `dau-tron` | Vẽ vòm bằng đường cong đi qua (600, 200), nở rộng ở thái dương rồi gặp má và cằm NV0d. Dùng nét nâu da và chuyển sắc đào nhẹ lấy từ bảng màu NV0d. Dùng vùng da sạch của má, cằm, cổ và phần tai thấy được. Vẽ bù đỉnh tai bên dưới tóc mai. Lấp vùng mặt bị mắt, mày, miệng và má hồng che bằng cùng sắc da. |
| `mat-trang` | Khoanh lòng trắng và viền mi. Dùng độ sáng, màu và biên nguồn để tách nét mi trên, nét mắt dưới (có mi ở nữ) và lòng trắng. Bù vùng dưới tròng bằng lòng trắng, giữ viền ở biên mắt. |
| `mat-trong` | Tách vùng sắc tố và đồng tử sát đường mi. Chiếu RGB lên hướng màu của tròng NV0d để lấy một giá trị xám, rồi gán cùng giá trị cho R, G, B. Nội suy độ sáng từ các pixel tròng kề vùng điểm sáng để lấp phần bị phản quang che. |
| `mat-sang` | Bắt vùng phản quang theo các đốm sáng thật trong NV0d. Đưa RGB về trắng và dùng độ phủ alpha để giữ mép mềm. Nam hai đốm, nữ bốn đốm. |
| `long-may` | Giữ nét mày nâu theo pixel NV0d. Bù mày trái ảnh nữ dưới mái bằng hình mày phải phản chiếu qua x600. |
| `mieng-ma` | Tách nét cười và sắc hồng hai bên má bằng ngưỡng độ sáng và màu trong từng vùng. Dùng alpha để chuyển mềm về nền da. |
| `toc-sau` | Tách mảng gáy nam và mảng tóc sau tai, sau vai nữ. Bù chân tóc và phần nối bị đầu, vai hoặc tóc trước che bằng tông nâu trong NV0d. Cho các lớp chồng nhau sát đường cắt để chúng che kín đường nối ở trạng thái mặc định. |
| `toc-truoc` | Lấy pixel từ chỏm, mái, tóc mai và lọn ngoài hai vai nữ. Rẽ lớp tại chân tai và theo đường lọn tiếp giáp vai. Giữ nguyên đường bao chỏm bồng nam. |
| `than-NV0d` | Tệp phụ cho bước ghép. Lấy thân và Áo từ NV0d, lần theo viền cổ và đường áo, tay cạnh tóc nữ để tạo một lớp thân đặt dưới đầu. |
| `ghep-lai` | Ghép tóc sau → thân và Áo → đầu trọc → miệng má → lòng trắng và mi → tròng màu → điểm sáng → mày → tóc trước. Dùng màu tròng mặc định đăng ký theo pixel NV0d, tách phần phản quang bằng alpha ngược trước khi đặt `mat-sang` trở lại. Dùng alpha nguồn NV0d cho bản đối chiếu để giữ độ phủ dưới pixel của ảnh duyệt. |
| `thu-mau-mat` | Ghép lại cùng các lớp sáu lần. Nhân mức xám với từng kênh màu, giữ alpha và đặt điểm sáng trắng lên trên. Cắt cùng khung mặt của mỗi lần ghép, thu đều cho tờ thử và xếp sáu ô theo hàng ngang. |

Xử lý ảnh nguồn NV0d có alpha dao động trong mảng đặc. Chuẩn hóa phần lõi liền mảng ở alpha từ 248 lên 255 khi tách để alpha không tích lũy qua các lớp. Bản ghép đối chiếu dùng lại độ phủ gốc của NV0d.

Dừng tại cổng A để duyệt ảnh và mốc đầu.
