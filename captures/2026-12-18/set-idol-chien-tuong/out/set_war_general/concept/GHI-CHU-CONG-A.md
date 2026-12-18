# SD-11 · Set Chiến Tướng · Cổng A

`set_war_general` · Avatar nam chính diện · Chờ duyệt dáng, bảng màu và chi tiết.

## Brief áp dụng

Dùng [brief chung](../../../BRIEF.md) và [dòng cơ chế Set](../../../../../../docs/skills/skyline-equipment-art/co-che-loai-mon.md). Chép nguyên dòng để đối chiếu phạm vi.

| Loại | Avatar vẽ gì | Theo khung mẫu V3? | Theo giới người chơi? | Trong trận | Cổng A riêng phải có | Không làm |
| --- | --- | --- | --- | --- | --- | --- |
| **Set** | **Một nhân vật trọn vẹn vẽ riêng**: đầu, mặt, mắt, tóc, trang phục, đạo cụ, dáng, tỉ lệ. Không tháo lẻ được | **Không.** Chỉ giữ canvas 1200 × 1800, đế y1560, chiều cao gần bộ mặc định | **Không.** Set nữ luôn hiện nữ, kể cả tài khoản nam | **Bộ sprite riêng thiết kế theo concept avatar**, vẫn theo rig, hitbox, điểm cầm, điểm phóng của skeleton trận | Chỉ một bản ghép đúng giới của Set, cạnh bộ mặc định cùng giới để so chiều cao, thu nhỏ | Không ghép lên đầu, mặt NV0e của người chơi. **Không trình bản ghép lên khung giới kia** |

Cổng A duyệt nhận diện avatar, dáng, màu và đạo cụ theo các tờ dưới đây. Cổng B có brief riêng sau duyệt. Hình trận là đợt riêng theo tiến độ MB-23. Giá và nguồn của Set còn mở.

## Tờ duyệt

| Tờ | Nội dung |
| --- | --- |
| [Ghép nam](ghep-nam.png) | Phương án 1, thương cán đỏ dựng cạnh người. Thứ tự ghép 1:1 là đầu sau → áo và đạo cụ → mặt riêng → đầu trước. |
| [Hai phương án](dao-cu.png) | 1. Cầm thương dựng, tay kia đặt bên hông. 2. Thả tay bên trái, đặt tay còn lại lên chuôi kiếm đeo hông. |
| [So chiều cao](so-voi-bo-mac-dinh.png) | Bộ nam mặc định, Chiến Tướng và Idol cầm micro, cùng tỷ lệ và đường đế. |
| [Thu nhỏ](thu-nho.png) | Hai phương án, bộ nam mặc định và Idol cầm micro. Lấy mẫu nearest ở 1/12 và 1/18. |
| [Hộp và neo](hop-va-neo.png) | Mặt nạ alpha ≥128 của các lớp, hộp Áo, vùng đầu, ổ cổ, đế và cửa sổ mắt nam. |
| [Đầu sau](dau-sau.png) · [Áo](ao.png) · [Mặt riêng](mat-rieng.png) · [Đầu trước](dau-truoc.png) · [Mặt nạ tóc](mat-na-toc.png) | Lớp vẽ và mặt nạ concept PNG 1200 × 1800. Áo chứa thương ở phương án 1. Mặt nạ mẫu cắt hết phần tóc nền NV0e nam. |
| [Bản phác](phac-imagegen.png) · [Prompt](../../PROMPTS.md#sd-11--set-chiến-tướng--cổng-a) · [Script](dung-concept.py) | ImageGen phác mũ, giáp và dáng cầm thương. Script dựng lại các mảng theo tọa độ nguồn V3 và đóng tờ duyệt. |

## Kiểm hình

- Hai phương án đặt đế tại **y1560** theo alpha ≥128. Tua cao đến y92, mũi thương đến y57. Từ đường đế đến tua cao hơn bộ nam mặc định khoảng 7%. Ngay cả ở bản 640 vẫn đọc được tua đỏ, mảng giáp đồng tròn giữa ngực và dáng thương dựng. Mắt thú trên giáp vai, đường khắc và chi tiết chuôi kiếm thu lại thành nét phụ.
- Hai cửa sổ mắt có **0 pixel alpha ở lớp đầu trước**. Vành mũ nằm trên mày. Hai giáp che tai và tóc mai đi ngoài cửa sổ mắt. Tóc buộc lộ ở mép phải sau mũ. Đầu và mặt thuộc riêng Set, dùng chung đường đế và mức chiều cao tham chiếu của NV0e nam.
- Cổ nối qua ổ (600, 751), khuất sau cằm **43 px** dọc x600. Lớp Áo ở phương án 1 có **7.418 px** alpha ≥128 trong vùng đầu, tập trung ở đoạn cổ. Mũ và tua nhô khỏi hộp đầu. Áo choàng kết thúc ở **y1018**, ngang đai lưng, và hai mép lộ sau vai. Các lớp hình có alpha và kiểm màu cạnh hình sạch lem xanh.
- Ba màu chính là đỏ thẫm, đồng và đen than. Vàng sáng dùng cho phản quang trên đồng. Giáp vai hình đầu thú và hộ tâm kính dùng mảng lớn, sáng từ trên trái.

| Đốt | Chuẩn nam (px) | Đo theo tâm khớp trên concept (px) |
| --- | ---: | --- |
| Vai → khuỷu | 170 | tay thương 169,7 · tay buông 170,2 · tay hông/kiếm 169,4 |
| Khuỷu → cổ tay | 139 | tay thương 139,0 · tay buông 139,3 · tay hông/kiếm 138,9 |
| Hông → gối | 196 | hai bên 195,7 |
| Gối → cổ chân | 156 | hai bên 155,6 |

## Đo nét

`python3 tools/measure_line_width.py`, bước quét 10 px. Số trong ngoặc là tứ phân vị, đơn vị px.

| PNG | Viền đầu, y < 720 | Viền thân, y < 1140 | Viền chân | Nét trong |
| --- | ---: | ---: | ---: | ---: |
| Ghép nam | 10 (9–15,5) | 10 (9–13) | 10 (9–15) | 7 (5–9) |
| Đầu sau | 10 (9–14) | — | — | 9 (5–9,25) |
| Đầu trước | 11 (10–13,75) | — | — | 8 (6–8) |
| Mặt riêng | 10 (9–12,25) | — | — | 7 (4–9,5) |
| Áo | 9 (8–10) | 10 (9–13) | 10 (9–15) | 6 (5–9) |

Viền chân của bản ghép dày hơn mép trên của dải chuẩn 1 px. Nét trong của lớp đầu trước dày hơn 1 px và lớp đầu sau dày hơn 2 px. Chúng nằm trong dung sai ±2 px. Phần đo ở y < 720 của lớp Áo gồm thương và cổ.

## Duyệt

Chọn **1 · Thương dựng** hoặc **2 · Tay đặt chuôi kiếm**. Phương án 1 dễ phân biệt ở cỡ nhỏ nhờ đường thương đứng tách khỏi thân. Phương án 2 có dáng gọn và đưa giáp vai, hộ tâm kính thành điểm nhìn chính. Duyệt cùng tua mũ đỏ, giáp đồng đầu thú và áo choàng ngắn.

Dừng ở cổng A. Thương và kiếm là đạo cụ avatar. Dấu nhận diện để giữ cho hình trận sau này là tua đỏ, giáp đồng và hai mép áo choàng đỏ.
