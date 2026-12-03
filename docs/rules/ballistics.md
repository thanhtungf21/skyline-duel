# Góc, lực và va chạm

- Ống gió dùng góc 15–80°. Chín vũ khí cơ bản có [giới hạn góc riêng](../plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận). Góc tính từ phương ngang theo hướng nhân vật nhìn. Hướng được khóa khi nhả bắn và giữ qua cả loạt.
- Giao diện hiển thị lực 0–100%. Luật nhận lực chuẩn hóa `p` từ 0 đến 1. Vận tốc đầu là `v0 = 1.140 × p` đơn vị/giây, tính từ 0, không có sàn. Đạn xuất phát từ điểm nòng dựa trên vị trí chân của nhân vật. [Bảng lực và khoảng cách](#lực-và-khoảng-cách)
- Sân rộng 1.440 × 810, gấp 1,5 lần khung nhìn 960 × 540, như sân Gunny rộng hơn màn hình. Nhân vật và hộp trúng 28 × 42 giữ nguyên cỡ. Camera cuộn theo lượt và theo đạn. [Camera và bản đồ nhỏ](#camera-và-bản-đồ-nhỏ)
- Bước mô phỏng cố định 1/60 giây. Trục Y tăng theo chiều xuống với gia tốc 560 đơn vị/giây². Theo GM-12, gió 1v1 dùng nấc 0,1 và dịch từng bước tối đa 1,0 về mốc theo seed. Gió riêng theo X cập nhật theo `a_gió = 24 × gió − 0,2 × v_gió`, trong đó `v_gió` là phần vận tốc ngang đã tích lũy do gió kể từ khi viên đó rời nòng.
- Mũi tên gió chỉ hướng gia tốc trên sân. Độ lớn nằm trong thân mũi tên, riêng gió lặng hiện `0`. Trong 1v1, dòng **Hiệp trước** hiện hướng và mức gió ở lượt ngắm trước của cùng người chơi. Lượt bị Băng bỏ qua không ghi mốc gió mới.
- Mỗi bước xét đoạn từ vị trí cũ đến vị trí mới để lấy va chạm đầu tiên với địa hình hoặc vùng va chạm hiện tại của hai người chơi. [Dữ liệu bản đồ](../../battle/duel_map.gd) cấp tọa độ xuất phát và các hình chữ nhật chung cho va chạm đạn, di chuyển và minimap. Vũ khí có bán kính hố có thể khoét vật chắn và bệ. Mặt sàn chính vẫn chịu lực. Địa hình còn lại cập nhật va chạm, mặt đứng và minimap. Đạn ra ngoài theo phương ngang hoặc qua đáy màn chơi sẽ kết thúc phát bắn.
- Bán kính nổ là 82 đơn vị. Sát thương giảm tuyến tính về 0 theo khoảng cách đến điểm gần nhất trên vùng va chạm. Sát thương gốc là 220 ở +0, riêng Pháo là 225. Sát thương vũ khí nhân `1,10^cấp cường hóa` và làm tròn gần nhất khi tạo trận. Công nhân sát thương lên đối thủ với `1 + Công / 1.000`. Thủ giảm sát thương theo hệ số `1.000 / (1.000 + Thủ)` trước xuyên, chí mạng và Khiên. Hệ số đạo cụ, Pow và chí mạng nhân chung, tối đa ×2,5, rồi mới tới Khiên. Vụ nổ có thể gây sát thương cho cả hai bên. [Bốn thuộc tính vũ khí](../plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow)

## Lực và khoảng cách

Trên mặt phẳng, không gió, cùng độ cao xuất phát và chạm, tầm bay là:

```
tầm = (1.140 × p)² × sin 2θ / 560
```

Gấp đôi lực thì tầm gấp bốn. Góc 65° ở 90% lực đi hết bề rộng sân. Một ô trên bản đồ nhỏ là 96 đơn vị, bằng 1/10 bề rộng màn hình. Cả sân rộng 15 ô.

| Lực | 30° | 45° | 65° | 75° |
| ---: | ---: | ---: | ---: | ---: |
| 30% | 181 · 1,9 ô | 209 · 2,2 ô | 160 · 1,7 ô | 104 · 1,1 ô |
| 40% | 322 · 3,3 ô | 371 · 3,9 ô | 284 · 3,0 ô | 186 · 1,9 ô |
| 50% | 502 · 5,2 ô | 580 · 6,0 ô | 444 · 4,6 ô | 290 · 3,0 ô |
| 60% | 724 · 7,5 ô | 835 · 8,7 ô | 640 · 6,7 ô | 418 · 4,4 ô |
| 70% | 985 · 10,3 ô | 1.137 · 11,8 ô | 871 · 9,1 ô | 569 · 5,9 ô |
| 80% | 1.286 · 13,4 ô | 1.485 · 15,5 ô | 1.138 · 11,9 ô | 743 · 7,7 ô |
| 90% | 1.628 · 17,0 ô | 1.880 · 19,6 ô | 1.440 · 15,0 ô | 940 · 9,8 ô |

Điểm nòng cao hơn chân 17 đơn vị và bệ cao thấp khác nhau, nên số đo trong trận lệch vài phần trăm so với bảng. Ví dụ trên Bến Mây, 45° ở 62% và 65° ở 71% trúng thẳng đối thủ khi lặng gió. [Kiểm thử](../../tests/match_rules_items.gd)

**So với Gunny 4.1.** Gunny gửi `force = vị trí thanh / 498 × 2.000` làm vận tốc đầu. Với mẫu sân 1021 và đạn 6, trọng lực là 700 đơn vị/giây² và lực cản tác động lên toàn bộ vận tốc theo cả hai trục. Skyline dùng hệ số gió của mẫu này và áp lực cản lên phần vận tốc sinh bởi gió để giữ bảng lực lúc gió lặng của GM-11. [So sánh chi tiết](../plan/sd-12-gunny-mechanics.md#gm-12--lực-gió-theo-gunny-41)

## Camera và bản đồ nhỏ

- Lúc ngắm, camera đưa người đang đi vào khung và nhìn trước 150 đơn vị theo hướng mặt. Lúc đạn bay, camera bám viên giữa và nhìn trước 0,22 giây đường bay. Sau khi đạn nổ, camera dừng 0,6 giây rồi chuyển sang người đi tiếp. Khi bật giảm chuyển động, camera nhảy thẳng tới chỗ mới.
- Lúc ngắm, người chơi bấm hoặc kéo trên bản đồ nhỏ để xem chỗ khác, hoặc bấm V để xem đối thủ rồi quay về. Camera về lại người đang đi khi bắt đầu tích lực, bỏ lượt hoặc hết giờ.
- Bản đồ nhỏ vẽ cả sân ở tỉ lệ 1/10 (144 × 81 px). Khung sáng là phần camera đang thấy. Các vạch cách nhau 1/10 bề rộng màn hình (96 đơn vị, 9,6 px) và tính từ mép trái khung, nên khoảng cách đọc giống nhau ở trong và ngoài khung.

[Camera](../../battle/arena.gd) · [Bản đồ nhỏ](../../ui/match_hud.gd)

## Đạn ba tia

x3 và Pow ba tia (Sấm Sét, Giỏ Đồ khi bật Nộ) phóng ba viên ở `góc − 6°`, `góc`, `góc + 6°`. Mỗi viên bay như một đạn vật lý riêng. Viên giữa là gốc.

- Mỗi viên bên đổi vận tốc theo `√(sin 2θ / sin 2(θ ± 6°))` để có cùng tầm bay với viên giữa trên sàn phẳng khi không gió.
- Mỗi viên bên chỉ được lệch tối đa ±17% so với vận tốc viên giữa. Khi một viên cần lệch hơn mức này, cả hai viên bên cùng chỉ nhận một phần phần bù theo cùng tỉ lệ, nên ba viên chỉ chụm một phần.
- Nhu cầu bù đối xứng quanh 45°: góc 25° cần bằng góc 65°, góc 20° cần bằng góc 70°. Vì vậy ba viên chụm đủ từ khoảng 20° đến 70°. Ở góc thấp, các đường bay gần ngang hội về một điểm. Ở 63–68°, ba đường parabol rơi về một điểm.
- Ngoài khoảng đó, ba viên tách dần. Viên −6° rơi xa, viên +6° rơi gần. Độ xòe tăng theo `v²`, nên lực thấp vẫn gần nhau. Với vận tốc tối đa cũ 760, ở 75° lực 100% độ xòe khoảng 130 đơn vị và ở 80° khoảng 290 đơn vị. Vận tốc tối đa 1.140 hiện tại cho độ xòe gấp khoảng 2,25 lần ở cùng phần trăm lực.
- Gió và chênh độ cao vẫn tách ba viên vì thời gian bay khác nhau. Ở Bến Mây trước SD-12 GM-11, 65° gió −45 cho ba viên xòe khoảng 75 và tổng sát thương còn khoảng 80%. Tháp ở Bến Mây vẫn chặn viên thấp khi bắn góc thấp.
- Trên sân 1.440, viên giữa ở 79° trở lên rơi ngắn trước đối thủ ở Bến Mây khi lực tối đa (hai vị trí xuất phát cách nhau 924 đơn vị). Tầm bắn góc cao là quyết định riêng.

[Ảnh luật đồng bộ ở mọi góc](../../screenshots/sd-08/dong-bo-3-tia/00-tong-hop.png) · [Ảnh bản bù từ 45°](../../screenshots/sd-08/dan-3-tia/0-tong-hop.png) · [Kiểm thử](../../tests/match_rules_items.gd)
