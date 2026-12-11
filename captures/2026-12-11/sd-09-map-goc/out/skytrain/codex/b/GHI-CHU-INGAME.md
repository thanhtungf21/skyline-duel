# SD-09 · Đoàn Tàu Mây · Cổng B

**Bản nháp Godot để duyệt ngày 2026-12-11.** P1 rơi khỏi sân ở phát 6. P2 thắng theo luật trận. Godot kết xuất PNG và GIF trên Xvfb.

| Tờ | Bản xem |
| --- | --- |
| Đầu trận, camera P1 và P2 | [960 × 540 mỗi ô](01-dau-tran-960.png) · [640 × 360 mỗi ô](01-dau-tran-640.png) |
| Sau sáu phát, toàn sân và minimap | [960 × 540](02-giua-tran-960.png) · [640 × 360](02-giua-tran-640.png) |
| P1 vừa mất mặt đỡ và sau khi rơi | [Ảnh rơi](03-roi.png) |
| So ảnh đất với va chạm | [Ảnh chồng mép](04-khop-luat.png) |
| Quay ở cỡ 640 × 360 | [P1 bắn](05-ban-p1.gif) · [P2 bắn](05-ban-p2.gif) · [Lia camera](06-parallax.gif) |

## So với cổng A

Dùng lại bộ ảnh và va chạm đã duyệt, điểm đứng (200; 610) và (1240; 610). Sân 1440 × 810. Camera 960 × 540 bám ghế và dẫn theo đạn như trận, thu xuống 640 × 360 khi chụp cỡ nhỏ. Tờ sau sáu phát cho thấy toàn sân. Tỉ lệ cuộn trời, cảnh xa và mây gần lần lượt là 0,06 / 0,20 / 1,15.

Viền hố dùng cặp mẫu tròn và thang của cùng chất liệu toa. Dải mềm phía trong mép hố rộng tối đa 1,6 px, alpha ≤ 100. Bản nháp giữ một ảnh đất RGBA trong RAM. Với GL Compatibility, mỗi lần thay đổi chỉ gửi một texture của vùng chữ nhật bẩn rồi chia các vùng vẽ cũ ở ranh giới của nó. Minimap tính lại các ô 10 × 10 px chạm vùng bẩn từ alpha của cả hai lớp.

## Sáu phát qua luật trận

Phòng Công bằng, seed 1, gió 0, góc và lực cố định. P1/P2 luân phiên theo kết quả đổi lượt của luật. Nhân vật mặc trang phục cổng A và dùng vũ khí ghi trong bảng. Kịch bản đặt nhân vật lên mặt đỡ thật trước khi ngắm ở các ca kiểm cục bộ (phát 6). [Vị trí và thiết lập từng phát](lượt-bắn.json)

| Phát | Góc | Lực | Gió | Vũ khí | Điểm nổ (x; y) | Kết quả |
| --- | ---: | ---: | ---: | --- | --- | --- |
| 1 · P1 | 61° | 54.25% | 0 | Pháo | (1226.00; 582.08) | P2 mất 225 HP, đạn chạm người ngoài tầm khoét đất. |
| 2 · P2 | 51° | 36.25% | 0 | Giỏ Đồ | (719.00; 482.00) | Khoét đỉnh vòm kính. |
| 3 · P1 | 32° | 32.5% | 0 | Pháo | (624.00; 570.00) | Khoét mặt dốc bên trái. |
| 4 · P2 | 75° | 48.25% | 0 | Lu Gạch | (761.00; 520.00) | Hố thang trên nóc toa, miệng 56 px, sâu 24 px. |
| 5 · P1 | 44° | 43.5% | 0 | Giỏ Đồ | (1091.00; 610.00) | Khoét sàn toa bạc hà gần khe. |
| 6 · P2 | 48° | 7.5% | 0 | Giỏ Đồ | (1122.00; 610.00) | Hai hố liền làm mất mặt đỡ. P1 (1108; 610) → (1108; 930), P2 thắng. |

## Ảnh và va chạm

Lấy hợp alpha của đất và nền bất hoại ở từng pixel. Một hàng trong cột 4 px có đất nếu ít nhất hai pixel có alpha > 100. So với hợp các `Rect2` tại tâm hàng. Đếm cả số cột có ô lệch ở bất kỳ hàng nào lẫn chiều rộng dải lệch liền lớn nhất tại một hàng. Tờ kiểm vẽ đỏ các ô lệch.

| Sau phát | Cột có ô lệch | Dải lệch liền lớn nhất | Ô lệch mới so với đầu trận |
| --- | ---: | ---: | ---: |
| 0 | 4 | 1 | 0 |
| 1 | 4 | 1 | 0 |
| 2 | 4 | 1 | 0 |
| 3 | 7 | 1 | 4 |
| 4 | 9 | 1 | 7 |
| 5 | 11 | 1 | 9 |
| 6 | 10 | 1 | 8 |

Dải lệch ngang lớn nhất sau sáu phát rộng **1 cột 4 px**. Nếu đếm mọi cột có ít nhất một ô lệch, tổng là **10 cột**. Đối chiếu riêng lớp đất trong JSON thấy cả chỗ ảnh đất chồng nền cứng, do công cụ cổng A ưu tiên nền cứng khi sinh va chạm. Ảnh và các `Rect2` nền cứng giữ nguyên qua sáu phát và các mẫu đo cắt chạm nền cứng.

Ở góc 45° và gió 0, cả hai phía trúng tại lực 48%. Kiểm đi qua nhiều lượt thể lực với `MAX_CLIMB = 7` đến (682; 520) và (758; 520), lên được nóc toa giữa ở cả hai phía.

## Số đo

Đơn vị ms, mỗi ô là trung bình / lớn nhất. Headless dùng 24 mẫu cắt và 24 lượt bắn gồm bắn thường, ×3 và Hạt nhân. Nhịp đạn chỉ tính các bước mô phỏng 25 Hz thực sự chạy và gồm thời gian xử lý vụ nổ của luật.

| Phép đo | Đoàn Tàu Mây | Cầu Vồng |
| --- | ---: | ---: |
| Đi bộ mỗi px | 0.097 / 0.218 | 0.055 / 0.147 |
| Nhịp đạn | 0.145 / 1.651 | 0.081 / 0.428 |
| Khoét trong luật | 0.291 / 0.644 | 0.143 / 0.184 |
| Khoét ảnh headless | 2.116 / 3.822 | — |
| Tìm góc admin | 8.150 / 8.847 | 5.944 / 6.293 |
| Khoét ảnh và gửi vùng texture trong bản render¹ | 1.329 / 2.659 | — |
| Kết xuất 1440 × 810, bộ đếm CPU | 0.920 / 1.583 | 43.665 / 49.167 |
| Kết xuất 1440 × 810, bộ đếm GPU | 16.114 / 19.090 | 68.923 / 84.697 |

¹ Gồm xóa pixel, tô viền và gửi vùng ảnh vào RenderingServer. Thời gian này chưa gồm tính lại minimap và chờ kết xuất.

**Nhịp đạn dưới 2 ms. Kết xuất chưa đạt 4 ms trên máy đo.** Godot đo 72 khung ở 1440 × 810 trên Xvfb, camera đang dịch và địa hình đã khoét. Hai bộ đếm CPU/GPU là số đo riêng của viewport. Chỉ số GPU ở đây là thời gian kết xuất phần mềm llvmpipe. Cầu Vồng dùng cảnh sân hiện hành với shader của nó trong cùng viewport. [Số liệu đầy đủ](bench.json)

## Khi tích hợp

- `preview_rules.gd` kế thừa luật hiện hành. Điều kiện duy nhất thêm trong `_cut_platform` là `shape in indestructible or` ở đầu nhánh giữ `Rect2`. Khai báo lớp bất hoại trong `duel_map.gd` cùng `Id`, vị trí xuất phát và dữ liệu đáy. Giữ cách phân xử rơi của `_settle`. [Lớp luật nháp](../../../cong-b/preview_rules.gd)
- Với luật `Rect2` hiện tại, nạp `terrain.json` sinh sẵn từ hai PNG. Khi làm SD-09 T1, đọc mặt nạ trực tiếp từ alpha > 100 với nền cứng ưu tiên. Kiểm lại các mép chồng lớp, hình hố và bậc trước khi đổi nguồn va chạm.
- Khi chơi mạng, máy chủ dùng cùng phiên bản dữ liệu nền và gửi sự kiện hố có thứ tự, điểm nổ, bán kính và độ sâu. Client chạy lại các hố để cập nhật ảnh và minimap. Đồng bộ lại bằng chuỗi hố hoặc ảnh chụp trạng thái địa hình khi vào giữa trận hoặc khi số thứ tự và checksum mặt nạ lệch.
- `art/maps/skytrain/` nhận `troi.png`, `canh-xa.png`, `nen-cung.png`, `dat.png`, `trang-tri.png`, `may-gan.png`, `vien-ho.png`, `vien-ho-thang.png` và `terrain.json`. Chuyển công cụ alpha sang `tools/`. Nối lớp vẽ và camera ở `battle/arena.gd`, chọn sân ở `ui/hub.gd`, chạy `ui_smoke` và `match_rules_items` rồi cập nhật tài liệu sân. Quyết định sân nào thay Bến Mây vẫn chờ duyệt.

## Dựng lại từ gốc repo

```sh
bash captures/2026-12-11/sd-09-map-goc/out/cong-b/run.sh skytrain
```

Nếu dùng gói Xvfb giải nén như máy đo, đặt `SKYLINE_XVFB=/home/f1/.local/opt/xvfb` khi chạy. Truyền cả `skytrain wind-temple` để dựng hai sân.
