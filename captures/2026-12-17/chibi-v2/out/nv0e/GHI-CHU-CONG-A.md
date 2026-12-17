# SD-11 · MB-22 · NV0e — Duyệt cổng A

Hai bộ avatar chính diện đặt tại gốc `(0, 0)` trên canvas RGBA 1200 × 1800, tỉ lệ 1:1. Mốc dọc A1 dùng ở đầu. Thân và Áo lần theo ảnh NV0d đã duyệt. [Brief NV0e](../../NV0e-BRIEF.md) · [Thao tác tách lớp](PROMPTS.md)

| Tệp | Nam | Nữ |
| --- | --- | --- |
| Bản ghép | [ghep-lai-nam.png](ghep-lai-nam.png) | [ghep-lai-nu.png](ghep-lai-nu.png) |
| Tờ thử 6 màu mắt | [thu-mau-mat-nam.png](thu-mau-mat-nam.png) | [thu-mau-mat-nu.png](thu-mau-mat-nu.png) |
| Đầu trọc và cổ | [dau-tron-nam.png](dau-tron-nam.png) | [dau-tron-nu.png](dau-tron-nu.png) |
| Lòng trắng, viền mắt và mi | [mat-trang-nam.png](mat-trang-nam.png) | [mat-trang-nu.png](mat-trang-nu.png) |
| Tròng xám và đồng tử | [mat-trong-nam.png](mat-trong-nam.png) | [mat-trong-nu.png](mat-trong-nu.png) |
| Điểm sáng trắng | [mat-sang-nam.png](mat-sang-nam.png) | [mat-sang-nu.png](mat-sang-nu.png) |
| Lông mày | [long-may-nam.png](long-may-nam.png) | [long-may-nu.png](long-may-nu.png) |
| Miệng cười và má | [mieng-ma-nam.png](mieng-ma-nam.png) | [mieng-ma-nu.png](mieng-ma-nu.png) |
| Tóc sau | [toc-sau-nam.png](toc-sau-nam.png) | [toc-sau-nu.png](toc-sau-nu.png) |
| Tóc trước | [toc-truoc-nam.png](toc-truoc-nam.png) | [toc-truoc-nu.png](toc-truoc-nu.png) |
| Thân và Áo NV0d dùng để ghép | [than-NV0d-nam.png](than-NV0d-nam.png) | [than-NV0d-nu.png](than-NV0d-nu.png) |

## Đối chiếu với NV0d

So các mặt nạ đường bao trên toàn canvas ở ngưỡng alpha 1, 32 và 128 sau khi ghép các lớp. Đường bao ngoài của cả hai bộ lệch **0 px** ở cả ba ngưỡng. `ghep-lai` dùng lại alpha gốc để đối chiếu cả độ phủ dưới pixel. Vùng từ y756 trở xuống trùng RGBA với NV0d.

Còn sai khác RGB cục bộ trên đầu, nhất là bóng da sát mái, nét chỗ tiếp giáp tai và khóe mắt sau khi tách. Hình ghép đạt ngưỡng đường bao ngoài và bản RGB còn khác ảnh duyệt. Hai mép nối tóc không lộ nền ở bản ghép mặc định. Mái nam giữ y189 ở ngưỡng alpha 128, với pixel rìa mờ từ y188 như nguồn. Đầu hai bản nam NV0d trùng RGBA qua hết y714.

## Mốc đầu để đo A1.1

Tọa độ `(x, y)` theo ảnh, gốc trên trái, trái/phải theo phía người xem. Tâm tròng là tâm hộp bao vùng tròng nhìn thấy ở alpha ≥ 128. Mốc dưới mái dựng theo đường vẽ của lớp tách.

| Mốc | Nam | Nữ |
| --- | --- | --- |
| Đỉnh sọ | (600, 200) | (600, 200) |
| Biên mái tại trục giữa trán x600 | y509, đầu lọn thấp hơn đến y527 | y484 |
| Tâm tròng trái ảnh | (532, 554) | (528,5, 550) |
| Tâm tròng phải ảnh | (669, 554,5) | (672, 549,5) |
| Sống mũi, neo đề xuất trên mặt phẳng | (600, 579) | (600, 578) |
| Giữa nét cười tại x600 | (600, 634) | (600, 635) |
| Đỉnh tai trái ảnh, dựng bù dưới tóc | (436, 529) | (446, 543) |
| Đỉnh tai phải ảnh, dựng bù dưới tóc | (759, 528) | (758, 544) |
| Đầu trên của phần tai trái lộ ở NV0d | (426, 550) | (423, 573) |
| Đầu trên của phần tai phải lộ ở NV0d | (782, 551) | (779, 574) |
| Dái tai trái ảnh | ≈(458, 635) | ≈(461, 634) |
| Dái tai phải ảnh | ≈(745, 635) | ≈(738, 636) |
| Mép trên mày trái ảnh | ≈(535, 472) | (517, 449), dựng bù dưới mái |
| Mép trên mày phải ảnh | (688, 474) | (682, 449) |

Các tâm có số lẻ cách nhau nửa pixel. Sống mũi là vị trí đề xuất vì hai ảnh duyệt không có nét mũi riêng. Đỉnh tai khuất được dựng bù từ cung tai còn thấy, còn phần dái lấy theo NV0d. Các vị trí dựng bù là điểm để duyệt trước khi khóa neo.

## Phép nhuộm trên tờ thử

Với mức xám `g` trong khoảng 0–255 và màu mục tiêu `(r, gₘ, b)`, RGB mới là `round(g × (r, gₘ, b) / 255)` theo từng kênh. Alpha lấy từ `mat-trong`. Lòng trắng, mi và mày giữ màu của lớp tương ứng. `mat-sang` ghép sau tròng, RGB trắng ở mọi điểm có alpha. Cả sáu ô dùng cùng hình mặt.

| Ô | Màu nhân |
| --- | --- |
| Hổ phách | `#FFB836` |
| Mòng két | `#18DAC7` |
| Nâu | `#B6734A` |
| Xanh dương | `#4EA6FF` |
| Tím | `#BA71FF` |
| Xám | `#CCCCCC` |

## Thứ tự đặt lớp

Tóc sau → thân và Áo → đầu trọc → miệng má → lòng trắng và mi → tròng đã nhuộm → điểm sáng → lông mày → tóc trước. Cánh và lòng mũ ở sau tóc sau. Trang trí Mặt ở giữa đầu trọc với miệng má. Kính ở giữa mày với tóc trước. Vành mũ ở trên tóc trước.

Dừng ở cổng A, chờ duyệt bộ PNG và các mốc đầu.
