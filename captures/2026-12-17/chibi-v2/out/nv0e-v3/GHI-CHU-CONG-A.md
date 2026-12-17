# SD-11 · MB-22 · NV0e V3 · Cổng A

Bản vá trên [V2 cân tay đã chốt](../nv0e-v2-can-tay/GHI-CHU-CONG-A.md), theo [brief V3](../../NV0e-V3-BRIEF.md).

| Tờ duyệt | Nam | Nữ |
| --- | --- | --- |
| Ghép đủ lớp | [PNG](ghep-lai-nam.png) | [PNG](ghep-lai-nu.png) |
| Ẩn hai lớp tóc, nền ô cờ, 2× | [PNG](troc-khong-toc-nam.png) | [PNG](troc-khong-toc-nu.png) |
| Thử bảy màu mắt | [PNG](thu-mau-mat-nam.png) | [PNG](thu-mau-mat-nu.png) |
| So NV0d · ghép lại · sai biệt | [PNG](ra-doc-lap/so-ghep-nam.png) | [PNG](ra-doc-lap/so-ghep-nu.png) |
| Từng lớp vùng đầu | [PNG](ra-doc-lap/tung-lop-nam.png) | [PNG](ra-doc-lap/tung-lop-nu.png) |

[So tay nữ trước và sau, 2×](so-tay-truoc-sau-nu.png) · [Thao tác từng tệp](PROMPTS.md) · [Số đo từ script](ra-doc-lap/so-do.txt)

## Tròng

| Giới | Màu nhân V2 → V3 | Xám trung vị / p90 / cao nhất | Dưới trừ trên, mắt trái / phải ảnh | RGB ghép so NV0d, trung bình / p90 |
| --- | --- | ---: | ---: | ---: |
| Nam | `#DB8B1B` → `#FF9F0F` | 180,5 / 247 / 250 | 105,1 / 96,8 | 10,66 / 21,33 |
| Nữ | `#07968A` → `#06F5E0` | 171 / 249 / 250 | 62,0 / 69,9 | 4,39 / 11,33 |

Đo xám trong mặt nạ hình học tính tới mép trong của nét, trước khi alpha điều tiết độ sáng. Nếu lấy mọi pixel alpha > 0 trực tiếp trong PNG, trung vị là 179 ở nam và 170 ở nữ. Đo chênh sáng theo hai phần ba ngoài cùng theo trục y của mỗi mắt, lấy pixel có mặt nạ hình học kín. Lõi đồng tử tối đa 39, có vòng chuyển quanh lõi. Mực cố định ôm tròng nằm trên lớp mắt trắng. Alpha lớp nhuộm nằm trong đường bao đã vạch, kể cả phía sống mũi của mắt phải nam.

Sai biệt RGB là trung bình ba kênh tuyệt đối tại mỗi pixel, lấy 5.727 mẫu nam và 6.062 mẫu nữ trong mặt nạ, loại đốm phản quang. Nếu gộp các kênh thành mẫu riêng, p90 là 26 ở nam và 11 ở nữ. Ghép độc lập theo màu mặc định trùng từng byte với `ghep-lai`. Phép tự ước lượng cũ chỉ đọc pixel alpha 255 nên cho màu khác với V3 có alpha điều tiết. [Lần tự ước lượng](ra-doc-lap/ket-qua-tu-uoc-luong.txt) · [Lần chạy đúng màu mặc định](ra-doc-lap/ket-qua-mau-mac-dinh.txt)

## Vùng vá mép tay và mặt

Hộp ghi theo `(x0, y0, x1, y1)` trên canvas gốc, cận phải và cận dưới nằm ngoài hộp.

| Chỗ vá | Hộp bao | Kết quả trên tờ 2× |
| --- | --- | --- |
| Nữ · tóc chạm tay và mép lọn sát thân | `(389, 918, 426, 1000)`, `(773, 918, 815, 974)`, `(473, 918, 506, 995)`, `(692, 918, 730, 1001)` | Nối phần tóc bị khe cắt. Dọn nền sáng lọt ở chỗ tóc tì tay và vệt sáng sát thân. |
| Nữ · viền ngoài cẳng tay | `(389, 880, 438, 1051)`, `(762, 880, 811, 1051)` | Nét liền qua khuỷu, mượt chuyển vào viền bắp tay. |
| Nữ · viền trong cẳng tay | `(431, 880, 504, 1051)`, `(696, 880, 769, 1051)` | Gọn phần chuyển giữa viền tối và da. Đo mép ngoài và trong ở cả 171 hàng y880–1050 cho sai lệch trái/phải 0 px sau phản chiếu. Mỗi mép dịch nhiều nhất 1 px so với V2. |
| Nam · vẽ trọn hai đầu mày và bỏ nét thừa | `(466, 470, 569, 504)`, `(639, 468, 736, 505)` | Hai mày liền, đầu bo. |
| Nam · nét mi lạc ở cạnh mắt trái ảnh | `(548, 511, 586, 543)` | Dọn nét ngang và vụn gần sống mũi, nối lại đầu mi vào viền tròng. |
| Nam · bậc ở quai hàm trái ảnh | `(475, 648, 528, 685)` | Cung hàm qua vùng bậc cũ đã được vuốt liền. |
| Nữ · vụn sát hai tai | `(395, 497, 473, 640)`, `(728, 505, 792, 644)` | Dọn hạt rời trên lớp đầu và phần nét thừa trên lớp mắt trắng; giữ cung tai. |
| Nữ · vệt hồng ở má nối tai phải ảnh | `(707, 593, 732, 625)` | Mép má liền và dừng trước viền mặt. Vệt nằm trên `mieng-ma-nu.png` nên vá tại lớp má. |

## Sai biệt ảnh ghép so với NV0d

Đặt cả hai ảnh trên nền trắng. Sai biệt một pixel là giá trị lớn nhất trong ba độ lệch tuyệt đối R, G, B. Tờ rà độc lập dùng độ sáng xám của sai biệt để hiển thị bản đồ.

| Giới | Pixel ≥10 và hộp bao | Pixel ≥40 và hộp bao |
| --- | --- | --- |
| Nam | 33.099 · `(398,198,850,1225)` | 17.126 · `(398,209,849,1225)` |
| Nữ | 31.184 · `(389,202,841,1231)` | 12.606 · `(389,205,840,1230)` |

Đo sọ ở alpha ≥128. Phần sọ y≤500 trùng V2 cân tay theo từng pixel mặt nạ. Nam và nữ cùng rộng 300 px ở y260, 363 px ở y300 và 404 px ở y350. Ngang tối đa là 416 px ở y385 (nam) và y389 (nữ), bằng V2. Các lớp tóc trước và tóc sau nam trùng tệp nguồn. Tóc sau nữ chỉ khác ở các điểm vá mép tay kể trên. Cả hai bộ giữ canvas 1200 × 1800, trục x600, cổ và đế y1560. Neo SK1 giữ nguyên; việc gọt mép tròng có làm thay đổi hộp bao alpha của lớp tròng.

**Đã duyệt tạm thời cổng A.** Đã [đo lại neo đầu SK1](../sk1/NEO-DAU-NV0E-V3.md) và trình [concept NV1](../nv1/GHI-CHU-CONG-A.md).
