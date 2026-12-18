# SD-11 · MB-23 · C0a vòng 2 · Cổng A1

**Chờ duyệt.** Căn cứ [bản rà vòng 1](../c0a/RA-CONG-A1.md) và [brief vòng 2](../../BRIEF-C0A-R2.md). Mẫu đối chiếu là NV0e V3 và thân NV0d. Ảnh vòng 1 được giữ để so trực tiếp.

## Tờ trình

| Tờ | Nội dung |
| --- | --- |
| [Ngang nam](ngang-nam.png) · [Ngang nữ](ngang-nu.png) | Hai dáng đứng nhìn phải, nữ có váy xếp ly mới. |
| [Đầu nam](dau-ngang-nam.png) · [Đầu nữ](dau-ngang-nu.png) | Có tóc, trọc và chớp mắt trên cùng khung. |
| [Chồng đầu nam](chong-toc-troc-nam.png) · [Chồng đầu nữ](chong-toc-troc-nu.png) | Trọc phủ 50% trên đầu có tóc để rà mặt, mắt, tai và đường cằm. |
| [Váy trước–sau](vay-truoc-sau.png) | Cùng vùng thân, phóng 2× bằng nearest. |
| [Đối chiếu](doi-chieu.png) | Nền sáng đặc, cột số riêng. Vai, thắt lưng và gối được ghi là mốc dựng. |
| [Thu nhỏ](thu-nho.png) | H = 33 và 22 px, ở 1× và phóng nearest 4× cạnh crop Model B từ Tàu Mây. |

[Chỉ dẫn dựng](PROMPTS.md) và [script Pillow](dung-to.py). Thư mục [nguồn](nguon/) chứa sáu đầu đã căn và mặt nạ kiểm. Chạy `python3 captures/2026-12-18/mb23-tran/out/c0a-r2/dung-to.py` từ gốc repo để dựng lại.

## So pixel với vòng 1

| Phép kiểm | Nam | Nữ |
| --- | ---: | ---: |
| Đầu trọc, pixel RGBA khác ngoài mặt nạ tóc | 0 | 0 |
| Đầu trọc, pixel có alpha lớn hơn đầu có tóc | 0 | 0 |
| Alpha đầu chớp khác đầu có tóc | 0 | 0 |
| Đỉnh sọ trọc, hàng hữu hình đầu tiên | 200 | 200 |
| Cằm trọc, hàng hữu hình cuối cùng | 702 | 701 |
| Đầu mở mắt có tóc và đầu chớp so với vòng 1 | 0 px | 0 px |
| Toàn thân có tóc khác ngoài vùng váy và chỗ che tay xa | 0 px | 0 px |

- Mặt nạ tóc được dựng theo mép da của đầu có tóc. Vùng da lộ giữ nguyên cả các vệt bóng sát chân mái, nên vẫn thấy vệt nhẹ ở trán và thái dương khi soi ảnh trọc ở cỡ lớn. Đếm sai khác trên cả bốn kênh RGBA.
- Váy thay 43.154 px trong vùng vải và phần che mẩu tay xa. Tay gần khác 0 px. Ở vùng từng lộ mẩu tay xa (x745–766, y1068–1114) còn 0 pixel da theo ngưỡng màu dùng khi rà. Gấu trước và sau nối thành một đường, quần trong thấp hơn giữa gấu vài pixel.
- Đầu nam và nữ đều bo tròn về sau tai. Giữ bản tóc ngang, mũi và nét chớp của vòng 1. Ở H = 22 còn đọc được khối váy và hướng nhìn; chi tiết từng nếp cần xem ở tờ phóng.

## Mốc dọc

Tọa độ y trên canvas 1200 × 1800. Mốc mày và tròng trên tờ đối chiếu dùng mốc căn vòng 1; đầu có tóc và vùng mặt đã duyệt của thân nữ giữ nguyên. Đỉnh sọ trọc, hàng cằm và hàng đế đọc tại alpha ≥ 128. Đế V3 theo mốc quy chuẩn y1560; hàng cuối trên PNG V3 là y1559.

| Mốc | Nam V3 → C0a vòng 2 | Δy | Nữ V3 → C0a vòng 2 | Δy |
| --- | ---: | ---: | ---: | ---: |
| Đỉnh sọ | 200 → 200 | 0 | 200 → 200 | 0 |
| Mép trên mày | 471,5 → 472 | +0,5 | 449 → 449 | 0 |
| Tâm tròng | 552,5 → 553 | +0,5 | 548,75 → 549 | +0,25 |
| Cằm | 702 → 702 | 0 | 701 → 701 | 0 |
| Vai · mốc dựng | 810 → 810 | — | 806 → 806 | — |
| Thắt lưng · mốc dựng | 1020 → 1020 | — | 1021 → 1021 | — |
| Gối · mốc dựng | 1286 → 1286 | — | 1294 → 1294 | — |
| Đế | 1560 → 1560 | 0 | 1560 → 1560 | 0 |

| Tỉ lệ | Nam | Nữ |
| --- | ---: | ---: |
| H sọ–cằm | 502 px | 501 px |
| Cằm–đế | 858 px / 1,709H | 859 px / 1,715H |
| Chiều cao vùng lòng trắng liên thông | 120 px / 0,239H | 116 px / 0,232H |

## Màu và nét

Đo trung vị ô 13 × 13 px từ V3 sang bản ngang. Mẫu váy ở x700, y1089 trên mảng trung sắc. Trung sắc sọ trọc lấy đúng mẫu da V3 trước khi tô sáng và bóng.

| Mảng | Nam V3 → ngang | ΔE76 | Nữ V3 → ngang | ΔE76 |
| --- | --- | ---: | --- | ---: |
| Da mặt | `#F9BEA2 → #F8BDA1` | 0,36 | `#F8BEA2 → #F8BEA2` | 0,00 |
| Tóc | `#A75B45 → #A75B44` | 0,57 | `#B2634B → #B2634A` | 0,56 |
| Áo | `#FEF0D5 → #FDF0D5` | 0,38 | `#FEF0D5 → #FEF0D5` | 0,00 |
| Quần hoặc váy | `#245B63 → #245A63` | 0,83 | `#287679 → #277578` | 0,39 |

Trung vị đo bằng `python3 tools/measure_line_width.py <png>`, theo pixel nguồn. Đếm gần đen trên pixel alpha ≥ 128 với `max(R,G,B) ≤ 25`.

| Ảnh | Viền ngoài nam / nữ | Nét trong nam / nữ | Gần đen nam / nữ |
| --- | --- | --- | --- |
| Toàn thân, viền đầu / thân / chân | 10 / 8 / 8 · 9 / 7 / 7 | 7 / 7 | 0,997% / 1,379% |
| Đầu có tóc | 10 / 9 | 7 / 7 | 0,345% / 0,385% |
| Đầu trọc | 9 / 8 | 5 / 7 | 0,328% / 0,485% |
| Đầu chớp | 10 / 9 | 7 / 7 | 0,104% / 0,088% |
| Tờ đầu | — | — | 0,057% / 0,062% |

Tờ đối chiếu gần đen 0,412%, tờ thu nhỏ 0,040%. Các tỉ lệ của tờ trình tính trên cả nền đặc, còn các tỉ lệ hình nguồn tính trên nhân vật.

Cần một quyết định duyệt A1 cho bộ sửa. Bàn giao dừng ở đây, C0b và bản nháp Godot thuộc đợt sau.
