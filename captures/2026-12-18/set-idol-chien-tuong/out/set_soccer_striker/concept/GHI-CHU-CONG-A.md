# SD-11 · Set Cầu Thủ · Cổng A

`set_soccer_striker` · Avatar nam vẽ riêng theo dáng sút · **Đã duyệt Cổng A 2026-12-18: dáng 1 · Chạm bóng.**

## Tờ duyệt

| Tờ | Nội dung |
| --- | --- |
| [Hai dáng](dang.png) | **1 · Chạm bóng.** Chân trụ khuỵu, chân sút duỗi chéo sang phải và chạm bóng. **2 · Lấy đà.** Thân chúi về phía bóng, chân sút gập cao ra sau. |
| [Lớp trọn](set.png) | Phương án 1. Một PNG RGBA 1200 × 1800 chứa toàn bộ nhân vật và bóng. |
| [So cùng tỉ lệ](so-voi-bo-mac-dinh.png) | Cầu Thủ, NV0e V3 nam và Idol cầm micro trên cùng đường đế y1560. |
| [Biên và cỡ đầu](bien.png) | Mặt nạ alpha ≥128 của Cầu Thủ và bộ nam chuẩn, hộp sọ tới cằm, giới hạn x20–1180, y20–1580 và đường đế y1560. |
| [Thu nhỏ](thu-nho.png) | Hai dáng, bộ nam và Idol lấy mẫu nearest ở 1/12 và 1/18 tương ứng 960 × 540 và 640 × 360. |
| [Phác 1](phac-imagegen.png) · [Phác 2](phac-imagegen-lay-da.png) | Ảnh ImageGen nền xanh trước khi tách nền, căn canvas. |
| [Prompt](../../PROMPTS.md) · [Dựng tờ](dung-to.py) | Prompt ImageGen tích hợp và script PIL để xuất lại các tờ. |

## Kiểm trước khi trình

| Mẫu | Sọ rộng × sọ tới cằm | Biên hình ở alpha ≥128 | Đế |
| --- | ---: | --- | ---: |
| Nam mặc định | 416 × 500 px | — | y1560 trên tờ so |
| 1 · Chạm bóng | 424 × 498 px | x26–1172, y199–1560 | y1560 |
| 2 · Lấy đà | 435 × 498 px | x89–1110, y224–1560 | y1560 |

Hộp sọ của Cầu Thủ ước lượng theo đỉnh dưới tóc và cằm, bỏ phần tóc dựng, tai và đuôi băng đô. Cả hai chiều nằm trong dung sai ±10%. Hai dáng dùng cùng hệ số phóng ảnh và cùng đường đế. Các pixel khử răng cưa thấp nhất ở y1562. Không phát hiện pixel lem xanh trên lớp RGBA.

Đo bằng `python3 tools/measure_line_width.py`. Mỗi ô ghi trung vị và khoảng tứ phân vị, đơn vị px. Nhóm viền dùng dải y của script, nên ở dáng động có thể chứa một phần tay hoặc đạo cụ.

| Dáng | Viền y < 720 | Viền 720 ≤ y < 1140 | Viền y ≥ 1140 | Nét trong |
| --- | ---: | ---: | ---: | ---: |
| 1 · Chạm bóng | 9 (8–12,5) | 10 (8–14) | 9 (8–12) | 6 (5–8) |
| 2 · Lấy đà | 10 (8–14) | 10 (8–16) | 9 (8–11) | 7 (4–8) |

Ở 640 còn đọc được hai sọc trên nền áo lam, mảng giày cam, bóng và hướng chân sút. Dây giày, nếp vải nhỏ và đường ốp ống đồng trở thành chi tiết phụ. Bản phác đã được nới khoảng lam giữa hai sọc để chúng tách rõ. Áo, giày và bóng không có chữ, số hoặc logo.

## Duyệt

- Chọn **1 · Chạm bóng** hoặc **2 · Lấy đà**. Dáng 1 đọc rõ cú sút nhờ điểm chạm giữa mũi giày và bóng. Dáng 2 làm rõ động tác lấy đà nhờ khoảng tách giữa bóng, chân trụ và chân sút.
- Chốt áo lam sọc trắng, giày cam đậm và băng đội trưởng vàng. Chốt độ lớn của bóng, đuôi băng đô và mảng ốp ống đồng.
- Nhận diện dự kiến khi tới đợt hình trận gồm áo lam sọc trắng, quần trắng và giày cam. Bóng thuộc avatar. Dừng ở Cổng A để duyệt dáng, màu và chi tiết.

## Kết quả duyệt (2026-12-18)

- Chọn **1 · Chạm bóng**. `set.png` hiện tại là lớp trọn của dáng này. Bỏ dáng 2.
- Giữ màu và chi tiết như concept, kể cả dải lam tươi giữa hai sọc trắng (người dùng chọn không sửa).
- Bước tiếp: Cổng B, bản nháp ingame trong `captures/` (Phòng, Túi, icon 192 × 192), chờ duyệt rồi mới tích hợp.
