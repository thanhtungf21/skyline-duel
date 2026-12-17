# SD-11 · MB-22 · NV0e vòng 2 theo SK1

Bộ chính diện avatar nam và nữ dùng canvas RGBA **1200 × 1800**, gốc trên trái, ghép 1:1. Nguồn thân là NV0d. Khung đầu, ổ đặt Áo và thứ tự lớp theo A1.1. [Brief vòng 2](../../NV0e-V2-BRIEF.md) · [Chốt SK1](../sk1/PHAN-TICH.md) · [Thao tác](PROMPTS.md)

| Tờ duyệt | Nam | Nữ |
| --- | --- | --- |
| NV0d, bản ghép vòng 2 và bản ẩn Tóc | [So ghép nam](so-ghep-nam.png) | [So ghép nữ](so-ghep-nu.png) |
| Đầu trọc và thân trên ô cờ, phóng 2× | [Nam không tóc](troc-khong-toc-nam.png) | [Nữ không tóc](troc-khong-toc-nu.png) |
| Bản ghép RGBA 1:1 | [Nam](ghep-lai-nam.png) | [Nữ](ghep-lai-nu.png) |
| Bảy màu mắt | [Nam](thu-mau-mat-nam.png) | [Nữ](thu-mau-mat-nu.png) |
| Tờ kiểm tra độc lập | [Nam](ra-doc-lap/so-ghep-nam.png) | [Nữ](ra-doc-lap/so-ghep-nu.png) |
| Tóc trước và sau tô màu phân biệt | [Nam](ra-doc-lap/troc-va-tach-toc-nam.png) | [Nữ](ra-doc-lap/troc-va-tach-toc-nu.png) |

## Sọ và phần khuất dưới tóc

Bề ngang sọ đo trên hàng có alpha ≥128, tính đỉnh đến y500 để loại tai.

| Sọ | y260 | y300 | y350 | Rộng nhất |
| --- | ---: | ---: | ---: | --- |
| Nam | 300 px | 363 px | 404 px | 416 px, bắt đầu tại y385 |
| Nữ | 300 px | 363 px | 404 px | 416 px, bắt đầu tại y389 |
| Theo brief | ≥275 px | ≥340 px | ≥385 px | 405–430 px trong y380–450 |

Vẽ lại vòm và thái dương, nối lại tai và da quanh quai hàm, dùng phần gốc ở đáy cằm và cổ. Bù một đoạn tóc trước ở đỉnh cho cả hai giới. Mọi pixel sọ alpha ≥128 trong dải y198–275 được tóc trước che. Tóc nam vẫn lên tới y189 ở ngưỡng này. Tóc sau giữ phần gáy và sau vai.

Áo nữ lấy cung vai và bo tay trái làm chuẩn cho bên phải. Vá tiếp viền cánh tay ở những đoạn tóc dài từng che và giữ biên riêng của sườn áo. Huy hiệu, nếp áo trung tâm, váy và giày dùng lớp NV0d. Áo nam dùng lớp thân vòng 1.

## Neo đầu chính diện

Trái/phải theo phía người xem. Tâm tròng đo theo hộp alpha ≥128. Sọ, đường cằm và ổ cổ dùng các mốc A1.1. Nét mày, má và miệng lấy từ lớp vòng 1 nên giữ vị trí của chúng.

| Neo | Nam | Nữ |
| --- | --- | --- |
| Sọ / cằm / ổ Áo | (600, 200) / (600, 702) / (600, 751) | (600, 200) / (600, 701) / (600, 751) |
| Chân tóc giữa trán | (600, 509), lọn đến y527 | (600, 484) |
| Tâm tròng trái / phải | (532, 554) / (669, 554,5) | (528,5; 550) / (672; 549,5) |
| Cầu kính | (600,5; 554,25) | (600,25; 549,75) |
| Sống mũi, neo đề xuất | (600, 579) | (600, 578) |
| Giữa nét cười | (600, 634) | (600, 635) |
| Đỉnh tai, ước trên cung mới | Khoảng y529 hai bên | Khoảng y543 hai bên |
| Dái tai, ước trên cung mới | Khoảng y635 | Khoảng y635 |
| Mép trên mày trái / phải | ≈(535, 472) / (688, 474) | (517, 449) / (682, 449) |

Cung tai được vá lại nên cần đo tọa độ ngang mới ở tờ ẩn Tóc sau duyệt. Mũi vẫn là neo đề xuất trên mặt phẳng da. Dùng đế y1560 ở cả hai giới.

## Tròng và số liệu bản ghép

Mức xám đo ở alpha ≥128. Màu nhân được khớp với vùng tròng thấy rõ của NV0d, bỏ vùng đốm phản quang. Điểm sáng là lớp trắng riêng. Lõi đồng tử có mức xám ≤31. Tờ màu thêm ô lam `#2F6FD6`.

| Tròng | Trung vị | P90 | Sáng nhất | Màu nhân mặc định |
| --- | ---: | ---: | ---: | --- |
| Nam | 177 | 248 | 250 | Hổ phách `#DB8B1B` |
| Nữ | 174 | 235 | 250 | Mòng két `#07968A` |

Ghép lại từ các PNG đã lưu. Để đo RGB, đặt hai ảnh lên nền trắng và lấy độ chênh lớn nhất trong ba kênh. Hộp bao theo thứ tự (trái, trên, phải, dưới), cạnh phải và dưới không tính. Script rà vòng 1 cũng đã chạy lại lên bộ mới. Script đó đo bằng độ sáng nên cho số khác.

| Giới | RGB ≥10 và hộp bao | RGB ≥40 và hộp bao |
| --- | --- | --- |
| Nam | 19.882 · (398, 198, 798, 753) | 8.084 · (398, 209, 797, 752) |
| Nữ | 28.755 · (392, 202, 810, 1031) | 10.797 · (393, 205, 809, 1027) |

Vùng khác nhìn thấy chủ yếu ở tóc bù sát đỉnh, tai, viền mặt, tròng và bo tay áo nữ. Kiểm đường bao alpha ≥128 theo lân cận vuông ±2 px, hai chiều, còn 255 pixel ngoài dung sai ở phần đầu nam, 644 ở phần đầu nữ và 148 quanh mép tay áo/cánh tay nữ (y934–988). Sau vùng vá, đường bao thân khớp trong dung sai. Số >2 px được trình ở cổng A để người dùng quyết định cùng bản ghép.

Thứ tự đã kiểm: tóc sau → Áo → đầu/cổ → miệng/má → lòng trắng/mi → tròng đã nhuộm → đốm sáng → mày → tóc trước. Vị trí dành cho Cánh, Nón, trang trí Mặt và Kính theo SK1.

**Chờ duyệt cổng A.** Sau khi duyệt bộ này, đo lại neo đầu A1.1, cập nhật JSON SK1 rồi sang NV1. Cổng B là bản nháp ingame trong `captures/` và cần duyệt riêng trước khi tích hợp.
