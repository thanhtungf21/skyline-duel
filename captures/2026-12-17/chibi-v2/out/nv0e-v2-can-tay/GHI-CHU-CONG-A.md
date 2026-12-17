# SD-11 · MB-22 · NV0e vòng 2 sau khi cân tay

Hai tay dùng dáng bên trái ảnh làm mẫu, phản chiếu qua trục x600 của SK1. Cân từ đường vai và bo tay áo xuống khuỷu, cổ tay, ngón cái và đầu ngón. Tách phần tay khỏi ngực áo ở đường sườn. Phần nữ vá lại đoạn viền cẳng tay còn răng cưa bằng mảng vẽ bù, rồi lấy chính đoạn đã vá cho cả hai bên. Nền là [bản NV0e vòng 2](../nv0e-v2/GHI-CHU-CONG-A.md).

| Tờ duyệt | Nam | Nữ |
| --- | --- | --- |
| So tay trước và sau sửa | [Nam](so-tay-truoc-sau-nam.png) | [Nữ](so-tay-truoc-sau-nu.png) |
| Bản ghép đủ lớp | [Nam](ghep-lai-nam.png) | [Nữ](ghep-lai-nu.png) |
| Ảnh toàn thân ẩn Tóc | [Nam](troc-khong-toc-nam.png) | [Nữ](troc-khong-toc-nu.png) |
| Tờ màu mắt | [Nam](thu-mau-mat-nam.png) | [Nữ](thu-mau-mat-nu.png) |

Đã so mặt nạ alpha ≥128 theo trục x600 ở tám lát cắt, có vai, bo tay áo, khuỷu, cổ tay và bàn tay. Đường bao ngoài bên trái và phải trùng tại cả tám hàng của mỗi giới. So riêng các vùng mép ngoài vai, cẳng tay, cổ tay và bàn tay cũng cho cùng mặt nạ với phía đối diện. Các lớp đầu lấy từ bộ vòng 2, gồm cả tâm tròng SK1. Vùng tay áo sát ngực và chỗ bàn tay nữ tì vào váy có đường chuyển vào các nếp vải gốc.

[Script](dung-can-tay.py) căn bản sửa vào bộ PNG 1200 × 1800. [Mảng vẽ bù](nguon-can-tay.png) dùng ImageGen tích hợp với hai tờ so ghép NV0e làm nguồn. Mô tả yêu cầu là hai cặp tay chibi chính diện, bo xanh cho nam và bo hồng cho nữ, hai bên phản chiếu, ngang vai, khuỷu, cổ tay và đầu ngón, giữ nét ấm của mẫu. Sprite cuối lấy hình và chi tiết vai, bo tay, bàn tay từ các lớp dự án. Vùng giữa cẳng tay nữ lấy mảng vá rồi căn lại vào đường bao đã làm trơn.

**Đã chốt cổng A.** Đây là bộ NV0e dùng tiếp cho SK1 và NV1. Nam và nữ chung mốc đế y1560 trên canvas 1200 × 1800. Bước tiếp là đo lại neo đầu A1.1 trước NV1.
