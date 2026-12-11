# Góc, lực và va chạm

- Pháo, Lựu Đạn và Sấm Sét có [giới hạn góc riêng](../plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận) trong cả hai chế độ. Góc tính từ phương ngang theo hướng nhân vật nhìn. Hướng được khóa khi nhả bắn và giữ qua cả loạt.
- Giao diện hiển thị lực 0–100%. Luật nhận lực chuẩn hóa `p` từ 0 đến 1 và quy đổi thành `round(2000 × p)`. Hai thành phần vận tốc đầu theo góc ngắm được cắt phần lẻ về 0. Đạn xuất phát từ đầu nòng, tính từ vị trí chân của nhân vật. [Điểm phóng](#điểm-phóng) · [Bảng lực và khoảng cách](#lực-và-khoảng-cách)
- Sân rộng 1.440 × 810, gấp 1,5 lần khung nhìn 960 × 540, như sân Gunny rộng hơn màn hình. Nhân vật và hộp trúng 28 × 42 giữ nguyên cỡ. Camera cuộn theo lượt và theo đạn. [Camera và bản đồ nhỏ](#camera-và-bản-đồ-nhỏ)
- Điều khiển và đồng hồ chạy ở 60 Hz, đạn tích phân Euler ở 25 Hz (bước 0,04 giây). Gia tốc là `a_x = 24 × gió − 0,2 × v_x` và `a_y = 700 − 0,2 × v_y`, với Y tăng xuống dưới. Mỗi bước cập nhật vận tốc rồi dùng vận tốc mới để cập nhật vị trí. Gió 1v1 dùng nấc 0,1 và dịch từng bước tối đa 1,0 về mốc theo seed.
- Mũi tên gió chỉ hướng gia tốc trên sân. Độ lớn nằm trong thân mũi tên, riêng gió lặng hiện `0`. Trong 1v1, dòng **Hiệp trước** hiện hướng và mức gió ở lượt ngắm trước của cùng người chơi. Lượt bị Băng bỏ qua không ghi mốc gió mới.
- Đạn giữ vị trí dưới pixel để tích phân. Mỗi bước lấy hai đầu đoạn ở tọa độ nguyên để xét va chạm đầu tiên với địa hình hoặc vùng va chạm của hai người chơi. [Dữ liệu bản đồ](../../battle/duel_map.gd) cấp tọa độ xuất phát và các hình chữ nhật chung cho va chạm đạn, di chuyển và minimap. Vũ khí có bán kính hố có thể khoét vật chắn và bệ. Sàn chính của Bến Mây khoét được trong trận 1v1 (SD-09). Sàn của Mái nhà, Cầu Vồng và sàn của mọi sân trong phòng tập không phá được (`Maps.floor_breakable`). Địa hình còn lại cập nhật va chạm, mặt đứng và minimap. Đạn ra ngoài theo phương ngang hoặc qua đáy màn chơi sẽ kết thúc phát bắn.
- Bán kính nổ là 82 đơn vị. Sát thương giảm tuyến tính về 0 theo khoảng cách đến điểm gần nhất trên vùng va chạm. Sát thương gốc là 220 ở +0, riêng Pháo là 225. Sát thương vũ khí nhân `1,10^cấp cường hóa` và làm tròn gần nhất khi tạo trận. Công nhân sát thương lên đối thủ với `1 + Công / 1.000`. Thủ giảm sát thương theo hệ số `1.000 / (1.000 + Thủ)` trước xuyên, chí mạng và Khiên. Hệ số đạo cụ, Pow và chí mạng nhân chung, tối đa ×2,5, rồi mới tới Khiên. Vụ nổ có thể gây sát thương cho cả hai bên. [Bốn thuộc tính vũ khí](../plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow)

## Lực và khoảng cách

Tầm dưới đây nội suy tại cao độ nòng khi gió lặng. Một ô trên bản đồ nhỏ là 96 đơn vị, cả sân rộng 15 ô. Các giá trị lớn hơn 1440 thể hiện tầm trên mặt phẳng giả định, trong trận đạn sẽ rời sân.

| Lực | 30° | 45° | 65° | 75° |
| ---: | ---: | ---: | ---: | ---: |
| 30% | 376 · 3,9 ô | 424 · 4,4 ô | 313 · 3,3 ô | 203 · 2,1 ô |
| 40% | 654 · 6,8 ô | 724 · 7,5 ô | 531 · 5,5 ô | 341 · 3,6 ô |
| 50% | 998 · 10,4 ô | 1.088 · 11,3 ô | 786 · 8,2 ô | 503 · 5,2 ô |
| 60% | 1.397 · 14,6 ô | 1.503 · 15,7 ô | 1.077 · 11,2 ô | 688 · 7,2 ô |
| 70% | 1.848 · 19,3 ô | 1.964 · 20,5 ô | 1.393 · 14,5 ô | 890 · 9,3 ô |
| 80% | 2.346 · 24,4 ô | 2.469 · 25,7 ô | 1.736 · 18,1 ô | 1.105 · 11,5 ô |
| 90% | 2.885 · 30,1 ô | 3.004 · 31,3 ô | 2.095 · 21,8 ô | 1.330 · 13,9 ô |

Tầm đo từ đầu nòng, và bệ có thể khác cao độ. Trên Bến Mây, cầm Pháo, 45° ở 44% và 65° ở 54% trúng thẳng đối thủ khi gió lặng. [Kiểm thử](../../tests/match_rules_items.gd)

## Điểm phóng

Có ba cách, chọn theo dữ liệu `hold` của vũ khí trong catalog (`MatchRules.muzzle_offset`):

- **Dáng cầm cố định** ([SD-11 MB-18 P2](../plan/sd-11-model-b-migration.md#mb-18--tay-ngắn-theo-tỉ-lệ-ddtank-41), duyệt 2026-12-10): vũ khí có `hold.launch_point` giữ một điểm phóng cố định ở miệng nòng của dáng cầm, mọi góc ngắm. Hình vũ khí không xoay theo góc; góc chỉ đổi hướng bay. Hiện có Pháo `(42,158; −10,316)` (nghiêng 9°), Lựu Đạn `(41,222; −14,443)` và Sấm Sét `(35,659; −12,043)` (cùng nghiêng 15°), tính từ chân ở lưới 960×540. Dữ liệu `hold.pose` (`frame`, `tilt`, `fist`, `grip`, `bounds`) mô tả dáng để vẽ; không còn `muzzle_from_grip`. Test `avatar_layers` chặn khi nắm tay của dáng lệch tay vẽ hoặc luật không phóng từ `launch_point`.
- **Súng cầm tay chưa có dáng cố định** (năm ống gió cơ bản) vẫn xoay quanh nắm tay ([SD-11 MB-13](../plan/sd-11-model-b-migration.md), R1 ngày 2026-12-10): nắm tay cách vai `(3,5; −5,75)` một khoảng 20,5 đơn vị, tay nâng 14° khi ngắm 0° và hạ tuyến tính còn 8° ở 90° (`MatchRules.hold_fist`). Điểm phóng là nắm tay cộng vectơ nắm tay → đầu nòng xoay theo góc (`MatchRules.hold_muzzle`), lấy từ `hold.muzzle_from_grip`. Nhánh này bỏ khi năm ống gió theo dáng cố định.
- **Món ném, ống tiêu và màn hình** (`hold.launch = "fixed"`) giữ điểm phóng `(31, −17)` (`MatchRules.MUZZLE_OFFSET`).

Vì hình vũ khí đứng yên, góc ngắm hiện bằng **thước ngắm** vẽ cạnh người đang ngắm (`Arena._draw_aim_gauge`, xem [HUD](../design/hub-and-hud.md#thước-ngắm-cạnh-nhân-vật-mb-18)); nét đứt từ nòng cũ đã bỏ. Vạch Rải của +1/+2 và đạn tỏa vẫn vẽ từ điểm phóng.

Tọa độ tính khi nhìn sang phải, gốc ở chân, Y tăng xuống dưới. Khi nhìn sang trái, trục X lật. Loạt +1/+2 phóng từ góc của từng lượt.

## Camera và bản đồ nhỏ

- Lúc ngắm, camera đưa người đang đi vào khung và nhìn trước 150 đơn vị theo hướng mặt. Lúc đạn bay, camera bám viên giữa và nhìn trước 0,22 giây đường bay. Sau khi đạn nổ, camera dừng 0,6 giây rồi chuyển sang người đi tiếp. Khi bật giảm chuyển động, camera nhảy thẳng tới chỗ mới.
- Lúc ngắm, người chơi bấm hoặc kéo trên bản đồ nhỏ để xem chỗ khác, hoặc bấm V để xem đối thủ rồi quay về. Camera về lại người đang đi khi bắt đầu tích lực, bỏ lượt hoặc hết giờ.
- Bản đồ nhỏ vẽ cả sân ở tỉ lệ 1/10 (144 × 81 px). Khung sáng là phần camera đang thấy. Các vạch cách nhau 1/10 bề rộng màn hình (96 đơn vị, 9,6 px) và tính từ mép trái khung, nên khoảng cách đọc giống nhau ở trong và ngoài khung.

[Camera](../../battle/arena.gd) · [Bản đồ nhỏ](../../ui/match_hud.gd)

## Đạn ba tia

x3 và Pow ba tia (Pháo, Sấm Sét, Giỏ Đồ khi bật Nộ) phóng ba viên ở `góc − 6°`, `góc`, `góc + 6°`. Mỗi viên bay như một đạn vật lý riêng. Viên giữa là gốc.

- Mỗi viên bên dò tầm theo cùng mô hình lực cản để chụm với viên giữa trên mặt phẳng ngang nòng khi không gió.
- Mỗi viên bên chỉ được lệch tối đa ±17% so với vận tốc viên giữa. Khi một viên cần lệch hơn mức này, cả hai viên bên cùng chỉ nhận một phần phần bù theo cùng tỉ lệ, nên ba viên chỉ chụm một phần.
- Góc gần giới hạn cần bù nhiều hơn và ba viên có thể tách khi chạm trần ±17%. Lực cản làm độ bù phụ thuộc cả góc lẫn lực.
- Gió và chênh cao vẫn tách ba viên vì thời gian bay khác nhau. Tháp ở Bến Mây vẫn chặn viên thấp khi bắn góc thấp.

[Ảnh luật đồng bộ ở mọi góc](../../screenshots/sd-08/dong-bo-3-tia/00-tong-hop.png) · [Ảnh bản bù từ 45°](../../screenshots/sd-08/dan-3-tia/0-tong-hop.png) · [Kiểm thử](../../tests/match_rules_items.gd)
