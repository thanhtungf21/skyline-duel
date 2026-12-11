# SD-11 · Sấm Sét · Đạn có sét giật bay sau · Cổng A

[Tờ concept](sam-set-dan-concept.png) · [Script dựng](dung-concept.py)

Phương án A: đuôi đạn là tia gãy khúc vẽ bằng code lúc chạy, thay cho đường thẳng mảnh hiện tại (`WeaponArt.beam_trail`).

| Mục | Đề xuất |
| --- | --- |
| Hình tia | Lõi trắng, thân xanh `#59e9ff`, viền xanh sẫm `#17284b`. Thu nhỏ dần về đuôi. Dài 46 đơn vị, Pow 62. |
| Giật | Dáng tia đổi 12 lần mỗi giây (nhịp `ELECTRIC_TICKS`). Đầu đạn đứng yên, độ lệch tăng dần từ đầu ra đuôi. |
| Nhánh | Thường 1 nhánh, Pow 2 nhánh dày hơn 20%. |
| Hạt | 2–3 đốm sáng rơi dọc đuôi. |
| Đầu đạn | Giữ `shots/lightning.png`, xoay theo hướng bay. |
| Pow | Ba tia, mỗi tia sét riêng. Pow dày hơn và nhiều nhánh hơn. |
| ×3, +ST | ×3 dùng sét thường cho từng viên. +ST giữ vòng vàng quanh đầu. |
| Giảm chuyển động | Giữ cơ chế hiện có: bỏ cả vệt, chỉ còn chấm tròn. |

Ghi chú khi dựng ingame: ở 640×360 sét xanh nhạt trên trời sáng còn yếu, nên tăng viền xanh sẫm. Sét ở đây chưa nối với sét vàng của nòng và chỗ nổ; nếu muốn cùng một bộ có thể đổi nhánh sang vàng.

Dừng ở cổng A, chờ duyệt.
