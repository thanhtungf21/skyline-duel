# SD-11 · MB-23 · C0a · Cổng A1

**Chờ duyệt bản ngang chuẩn.** Hai nhân vật quay phải, đứng ở tỷ lệ avatar của NV0d. Tất cả sáu tờ có canvas RGBA 1200 × 1800.

## Tờ trình

| Tờ | Nội dung |
| --- | --- |
| [ngang-nam.png](ngang-nam.png) | Nam, áo kem viền xanh mòng két, short và thắt lưng nâu khóa vàng. |
| [ngang-nu.png](ngang-nu.png) | Nữ, áo kem viền san hô theo NV0d, váy xếp ly xanh mòng két. |
| [dau-ngang-nam.png](dau-ngang-nam.png) | Có tóc, trọc, chớp mắt. |
| [dau-ngang-nu.png](dau-ngang-nu.png) | Có tóc, trọc, chớp mắt. |
| [doi-chieu.png](doi-chieu.png) | Chính diện NV0e V3 và C0a, tám đường mốc và độ lệch. |
| [thu-nho.png](thu-nho.png) | H = 33 và 22 px, 1× và crop nearest phóng 4×. Đặt cạnh crop Model B trên Tàu Mây. |

Bốn ảnh ImageGen thô và sáu biến thể đầu đã căn nằm trong `nguon/`. Ba trạng thái đầu mỗi giới dùng chung gốc tọa độ. Bản mở mắt và bản chớp dùng cùng hình bao alpha. Bản trọc dùng sọ vẽ riêng, căn theo mốc mặt. Xem [prompt](PROMPTS.md) và [script dựng tờ](dung-to.py).

## Mốc dọc

Mốc tính bằng px canvas. Mày và tròng tính theo mắt gần. Mốc sọ dưới tóc, tâm vai và tâm gối là mốc dựng. Δy dương nghĩa là thấp hơn V3.

| Mốc | Nam V3 → C0a | Δy | Nữ V3 → C0a | Δy |
| --- | ---: | ---: | ---: | ---: |
| Đỉnh sọ | 200 → 200 | 0 | 200 → 200 | 0 |
| Mép trên mày | 471,5 → 472 | +0,5 | 449 → 449 | 0 |
| Tâm tròng | 552,5 → 553 | +0,5 | 548,75 → 549 | +0,25 |
| Cằm | 702 → 702 | 0 | 701 → 701 | 0 |
| Vai | 810 → 810 | 0 | 806 → 806 | 0 |
| Thắt lưng | 1020 → 1020 | 0 | 1021 → 1021 | 0 |
| Gối | 1286 → 1286 | 0 | 1294 → 1294 | 0 |
| Đế | 1560 → 1560 | 0 | 1560 → 1560 | 0 |

Mốc của V3 lấy từ quy chuẩn. Hàng cuối có alpha ≥ 128 trên hai PNG V3 ở checkout chính nằm ở y1559. Hai PNG C0a có hàng cuối ở y1560 theo brief. Tóc nữ C0a kết thúc y1002, so với y1001 là hàng cuối của lớp tóc sau V3.

## Kiểm trước khi trình

| Số đo | Nam | Nữ |
| --- | ---: | ---: |
| H sọ–cằm | 502 px | 501 px |
| Cằm–đế | 858 px / 1,709H | 859 px / 1,715H |
| Lòng trắng, cửa sổ sáng liên thông | 120 px / 0,239H | 116 px / 0,232H |
| Trung vị viền ngoài đầu / thân / chân | 10 / 8 / 8 px | 9 / 7 / 7 px |
| Trung vị nét trong | 7 px | 7 px |
| Trung vị viền đầu có tóc / trọc / chớp | 10 / 8 / 10 px | 9 / 9 / 9 px |
| Trung vị nét trong đầu có tóc / trọc / chớp | 7 / 6 / 7 px | 7 / 6 / 7 px |

- **Đo nét.** Dùng `python3 tools/measure_line_width.py <png>` trên hai bản toàn thân và sáu ảnh đầu nguồn đã căn. Đo ở canvas 1× và chưa đặt nhãn. Băng y từ 720 trở xuống ở các tờ đầu nữ đi qua tóc dài. Số đo viền đầu có tóc và chớp tăng cục bộ ở chỗ lọn tóc chồng nhau.
- **Gần đen.** Đếm trên pixel alpha ≥ 128, ngưỡng HSV V < 0,10 tương đương `max(R,G,B) ≤ 25`. Xem kết quả theo từng tờ ở dưới.
- **Thu nhỏ.** Dùng 33/H và 22/H trước khi crop, tương đương khoảng 1/15 và 1/23. Ở cả hai cỡ còn đọc được hướng phải, mắt gần, khối tóc và áo kem. Ở 640, hình cánh của huy hiệu và đốm sáng mắt không đọc ổn định ở 1×. Crop rig giữ tư thế nằm chờ và hướng vốn có của ảnh sân, gồm nữ nhìn trái.
- **Màu.** Lấy trung vị RGB trên các ô 13 × 13 px tại mảng trung sắc của da, tóc, áo, quần hoặc váy. Đổi sRGB sang CIELAB D65 rồi tính ΔE76. Phép so màu áp cho các mảng được lấy mẫu, độ phân bố vùng sáng tối được rà bằng mắt trên tờ đối chiếu.

| Mảng | Nam V3 → ngang | ΔE76 | Nữ V3 → ngang | ΔE76 |
| --- | --- | ---: | --- | ---: |
| Da | `#F9BEA2 → #F8BDA1` | 0,36 | `#F8BEA2 → #F8BEA2` | 0,00 |
| Tóc | `#A75B45 → #A75B44` | 0,57 | `#B2634B → #B2634A` | 0,56 |
| Áo | `#FEF0D5 → #FDF0D5` | 0,38 | `#FEF0D5 → #FEF0D5` | 0,00 |
| Quần hoặc váy | `#245B63 → #245A63` | 0,83 | `#287679 → #277578` | 0,39 |

| Tờ | Pixel gần đen |
| --- | ---: |
| ngang-nam | 0,997% |
| ngang-nu | 2,133% |
| dau-ngang-nam | 0,28% |
| dau-ngang-nu | 0,298% |
| doi-chieu | 2,488% |
| thu-nho | 0,105% |

## Quyết định ở góc ngang và các điểm chờ duyệt

- **Gáy.** Nam có gáy bo và lọn ngắn ôm sau tai. Nữ để tai hiện dưới mái và dồn khối tóc sau vai gần. Hai sọ trọc dựng độ sâu từ hình chiếu ngang. Tai và đường hàm của bản trọc được vẽ lại nên hình dạng còn lệch nhẹ khi chồng với bản có tóc. Bản chớp giữ nguyên đường bao của bản có tóc.
- **Mặt sau tóc.** Nam chuyển các lọn vểnh sau gáy thành nhiều lớp ngắn. Nữ có các lọn sóng lớn gom về sau lưng, với đuôi ở ngay trên đường thắt lưng. Vị trí ánh đồng ở mặt sau được dựng theo nguồn sáng trên trái.
- **Độ nhô mũi.** Chọn mũi tròn, nhô khoảng 30 px canvas từ biên sống mũi tới đầu mũi, tương đương khoảng 1,3 px ở H = 22. Góc ngang hẹp cho thấy một mắt và một phần mặt trước áo.
- **Đồ nền.** Nữ giữ viền san hô và dây giày san hô theo NV0d. Huy hiệu cánh và khóa thắt lưng nam thu hẹp theo phối cảnh. Khớp vai, gối và độ sâu dưới vải được ước lượng từ hình chiếu đứng. Độ dài xương thật sẽ cần dữ liệu khớp để xác nhận.

1. Duyệt gáy bo và độ đầy của sọ trọc, hay muốn thu bớt phía sau tai?
2. Duyệt cụm lọn ngắn phía sau của nam và sóng dài gom sau vai của nữ, hay muốn chỉnh độ phồng hoặc cách lộ tóc trước vai?
3. Duyệt mũi hiện tại, hay muốn giảm độ nhô để mặt ngang trông mềm hơn?

Dừng ở cổng A1.
