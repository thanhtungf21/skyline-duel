# MB-6 · Tóc mặc định nữ B · Cổng A

| Mẫu | Kiểu tóc | Khi đội mũ |
| --- | --- | --- |
| **T0** | Bob nâu, mái lệch và đuôi cúp ôm gáy | Phần tóc phía sau tai còn thấy dưới vành. |
| **T1** | Bob vàng mật ong chạm vai, hai lọn xoắn cuộn thấp sau tai | Vành che đỉnh và mái trên. Hai lọn vàng lộ dưới vành khi nhìn chính diện. Góc ngang chỉ lộ lọn gần. |
| **T2** | Đuôi ngựa nâu buộc cao sau sọ bằng dây xanh dầu | Mũ che dây buộc. Phần đuôi vòng ra sau, thấp hơn bản tháo mũ. |

T1 tham khảo cách hai lọn xoắn thấp tạo dáng dễ đọc trong mẫu Tóc xoắn búp bê màu đỏ. Màu vàng mật ong, mái lệch và hình lọn của T1 được dựng riêng cho Skyline Duel. [Ảnh cửa hàng Gunny](https://img.zing.vn/gn/images/data/baiviet/24-03-2011/toc.jpg)

## Độ khớp và vùng cắt hiện hành

Đo biên phần tóc ở alpha ≥ 128 trên khung gốc, khi tháo mũ. Gốc vùng cắt ngang (217, 242) với 1138 × 1068 px. Gốc chính diện (395, 301) với 924 × 930 px. Các tờ concept vẽ cả phần vượt ranh và đánh dấu ranh nét đứt.

| Mẫu | Nhìn ngang | Chính diện |
| --- | --- | --- |
| T0 | Trong vùng cắt | Trong vùng cắt |
| T1 | Trong vùng cắt | Vượt trái 56 px và phải 52 px ở hai lọn |
| T2 | Đuôi vượt trái 133 px | Đuôi vượt trái 140 px, phần buộc cao vượt đỉnh 120 px |

Các số trên tính theo pixel của ma-nơ-canh trước khi thu một nửa. Đầu F2 giữ nguyên pixel ở lớp mặt. T1 và T2 được ghép thành phần tóc trước và phần rơi sau đầu trên khung 1479 × 1464 và 1705 × 1625. Tờ phối đối chiếu Mũ Phi công, Mũ NY và Kính Tròn ở cả hai góc.

Ảnh thử ImageGen được đặt bằng các mốc phần mặt còn lộ. Kiểm tự động trên vùng mặt cho sai số trung bình 4,30 và 4,54 ở chính diện. Ở góc ngang, nét mặt do ImageGen làm lại khiến sai số vượt ngưỡng (10,83 và 10,37), nên bản concept dùng mốc mắt, tai và miệng để đặt riêng lớp tóc trên F2 gốc. Đây là vị trí đề xuất để duyệt hình.

Tờ thu nhỏ ghép bằng Pillow từ tài sản hiện hành của thân Phi công B và phép đặt của rig. Hai ảnh con giữ đúng kích thước 960 × 540 và 640 × 360. Các cặp Bò và Trúng đòn minh họa dao động của lọn hoặc đuôi quanh điểm buộc. T0 là tóc thả, chuyển cùng đầu.

## Sửa theo góp ý Cổng A

Người dùng duyệt dáng T2 và hai góc chính diện T0, T1. Lượt này vẽ lại hai góc ngang trên F2.

- **T0** ôm gáy bằng một đường cúp tròn, thu gọn mái và bỏ lọn vắt sang phía trước mặt.
- **T1** chỉ thấy một lọn vàng cuộn thấp sau tai gần. Lọn phía xa khuất sau đầu. Cùng quy tắc che khi tháo mũ, đội mũ hoặc đeo kính.
- Đo lại ở alpha ≥ 128, vùng tóc T0 nằm trong hộp (297, 304) → (1077, 1073), T1 trong hộp (264, 296) → (1083, 1145). Cả hai nằm trong vùng cắt ngang hiện hành.

[Prompt đã dùng](../../PROMPTS.md). Chờ duyệt lại hai góc ngang và chọn kiểu mặc định.

## Kết quả cổng A (2026-12-10)

Người dùng duyệt hai góc ngang và chọn **T1** làm tóc mặc định nữ. Vùng cắt chính diện của T1 nới riêng trong mục `layers.json` của T1 khi tích hợp (MB-15 cho mỗi kiểu `origin`, `size` riêng). Tóc lắc chưa làm ở bản đầu.

## Kết quả cổng A (2026-12-10)

Người dùng duyệt hai góc ngang và chọn **T1** làm tóc mặc định nữ. Vùng cắt chính diện của T1 nới riêng trong mục `layers.json` của T1 khi tích hợp (MB-15 cho mỗi kiểu `origin`, `size` riêng). Tóc lắc chưa làm ở bản đầu.
