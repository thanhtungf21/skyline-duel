# Góc, lực và va chạm

- Pháo, Lựu Đạn và Sấm Sét có [giới hạn góc riêng](../plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận) trong cả hai chế độ. Góc ngắm là góc súng so với thân, giới hạn của vũ khí áp lên góc này. Hướng được khóa khi nhả bắn và giữ qua cả loạt. [Độ dốc](#độ-dốc-và-góc-bắn)
- Giao diện hiển thị lực 0–100%. Lực tích theo bước 1% (SD-12 GM-17), nên `p` luôn là số nguyên phần trăm. Luật nhận lực chuẩn hóa `p` từ 0 đến 1 và quy đổi thành `round(2000 × p)`. Hai thành phần vận tốc đầu theo góc ngắm được cắt phần lẻ về 0. Đạn xuất phát từ đầu nòng, tính từ vị trí chân của nhân vật. [Điểm phóng](#điểm-phóng) · [Bảng lực và khoảng cách](#lực-và-khoảng-cách)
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

Tầm đo từ đầu nòng, và bệ có thể khác cao độ. Trên Đền Đỉnh Gió, cầm Sấm Sét, 45° ở 48% và 65° ở 58% trúng thẳng đối thủ khi gió lặng. [Kiểm thử](../../tests/match_rules_items.gd)

## Độ dốc và góc bắn

Như DDTank41 (`LocalPlayer.calcBombAngle`, `GameInSocketOut.sendGameCMDShoot`, repo `7fcb552`), góc bắn là góc súng cộng độ nghiêng thân rồi cắt phần lẻ của góc thế giới (SD-12 GM-17). `MatchRules.shot_angle(ghế, góc súng, hướng)` trả góc nâng so với phương ngang theo hướng nhìn:

- Hướng phải: `−int(nghiêng − góc súng)`.
- Hướng trái: `int(nghiêng + góc súng − 180) + 180`.

`nghiêng` là góc độ của `ground_contact(ghế)`, Y hướng xuống, dương khi mặt đất đi xuống về bên phải. Đứng hướng lên dốc thì góc bắn dốc hơn góc súng, hướng xuống dốc thì thấp hơn. Trên sân phẳng góc bắn bằng góc súng. Ba tia, loạt +1/+2, giải ngắm admin và đường bắn thử đều đọc góc bắn này. Hàm cắt phần lẻ làm hướng phải làm tròn xuống, hướng trái làm tròn lên khi nghiêng có phần lẻ, giống gói tin `int` của DDTank41. [Kiểm thử](../../tests/match_rules_items.gd)

## Điểm phóng

Hai cách đặt điểm phóng theo cấu hình vũ khí:

- **Có `launch_point`** — Lấy mốc cục bộ quay phải của dáng cầm. Với vũ khí ném, thân có dáng quỳ dùng mốc riêng của thân. Cả vũ khí ném lẫn súng cầm tay cộng **2,0 đơn vị vào Y** khi tạo loadout để bù `GROUND_SINK`. Ví dụ Lu Gạch của Phi công nhận (15,0; −22,25), Nhẫn Giả Gió nhận (21,4; −6,6). Mốc cục bộ phải nằm **ngoài `HITBOX`** của người ném (nửa rộng 14): luật không miễn trừ người ném, đạn sinh trong hitbox sẽ trúng chính họ ngay bước đầu. Test `_check_launch_clears_own_hitbox` chặn việc này.
- **Không có `launch_point`** — Dùng `MatchRules.MUZZLE_OFFSET` (31; −17), lật X khi quay trái.
- **Đạn Bay** — Máy bay giấy luôn rời tay ném, dù đang cầm vũ khí gì, như DDTank41 ném đạn 3 bằng động tác ném (SD-11). Loadout ghi `throw_launch_point` theo thân, gồm mốc thả tay của thân quỳ hoặc (21,4; −8,6) cho thân khác, cộng 2,0 vào Y. Phát đang bay đọc loại đạn của loạt (`_volley_ammo`), không đọc ô đạn hiện tại.

Với mốc tường minh, `MatchRules.muzzle_at` lật X theo hướng mặt, xoay vectơ theo **góc** của `ground_contact(index)` rồi cộng vị trí chân theo luật. Góc ngắm và hướng bay vẫn tính theo phương ngang sân. Luật chỉ đọc số đã có trong loadout. Vạch rải, đường bắn thử và phát đạn đầu dùng cùng điểm phóng. Loạt +1/+2 đọc góc ngắm ở từng phát. [Kiểm thử mốc trên dốc](../../tests/match_rules_items.gd)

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
- Gió và chênh cao vẫn tách ba viên vì thời gian bay khác nhau. Cổng giữa Đền Đỉnh Gió vẫn chặn viên thấp khi bắn góc thấp (20° ở 40% chạm mái cổng).

[Ảnh luật đồng bộ ở mọi góc](../../screenshots/sd-08/dong-bo-3-tia/00-tong-hop.png) · [Ảnh bản bù từ 45°](../../screenshots/sd-08/dan-3-tia/0-tong-hop.png) · [Kiểm thử](../../tests/match_rules_items.gd)
