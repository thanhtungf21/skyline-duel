# MB-19 v2 · Bàn giao nháp ingame

Phi công thân 0, đầu B nam và tóc mặc định. Pháo dùng nhịp ném, Sấm Sét dùng nhịp bắn. Hai chế độ dùng cùng hình vũ khí cầm. Pow Pháo có quầng nắm ở hai khung lấy đà và ba viên tách nhau sau điểm nhả. Pow Sấm Sét có ba tia trắng-xanh ở mỗi khung chớp nòng.

[Kiểm cổng A](../a/KIEM-A.md) · [Tờ ghép](../a/01-ghep.png) · [Nhịp Pháo](../a/02-nhip-phao.gif) · [Nhịp Sấm Sét](../a/03-nhip-sam-set.gif)

## Mốc và lớp

Ngày 2026-12-11, theo yêu cầu người dùng, đầu nòng Pháo và Sấm Sét khi cầm được nâng 30°. Bản trước được lưu ở `../truoc-nang-30/`. Chụp lại cho kết quả 0 lỗi ở cả ba nhóm đo.

| Mục | Giá trị trong lưới 960, tính từ chân, quay phải |
| --- | --- |
| Pháo · mốc ném chung | **(21,4; −8,6)**, theo `hand.json`. Sinh đạn tại đây ở khung `nem_nha`, đồng thời ẩn Pháo khỏi tay. |
| Sấm Sét · `launch_point` ở `ban_giat` | **(29,0102; −16,7902)** tại mép trong suốt ngay trước vành nòng. Vành nòng, nơi vẽ chớp, ở khoảng **(27,9136; −16,2357)**. Tính từ nắm (13,05; −5,20), `grip` ảnh (111,65; 86,8), góc cố định −26,82° (nâng 30° từ +3,18°, 2026-12-11) và pixel mép nòng (319,5; 51). Chừa khoảng 1,23 đơn vị dọc trục giữa vành và điểm phóng để điểm phóng ở ngoài viền lọc alpha tại cả hai cỡ. |
| Sấm Sét · giật và trả | Từ (15,03; −5,09) đến (13,05; −5,20), dài 1,983 đơn vị ≈ 0,06 H. `ban_giu` trả một nửa về (14,04; −5,15). |
| Pháo · góc lấy đà | Xoay ngược 32° và 55° so với góc cầm −17° (nâng 30° từ 13°, 2026-12-11). Đầu nằm trên tay và Pháo theo thứ tự lớp, nên che một phần vũ khí khi lên sát má. |
| Canvas tay | 740×500, chân (174; 457), 21,7421 px mỗi đơn vị trận. |
| Thân | Tờ `body_hold.png`, gốc `HOLD_ORIGIN` (137; 177), đã tách tay có sẵn và nối mảng vải ở vai. |

`than-tay.json` lưu hình chữ nhật đặt sprite, vai, khuỷu, nắm, điểm phóng, bảng màu và dải khung. Godot tô ba sắc vải từ chỉ số xám và mặt nạ vải. Thứ tự vẽ là tay xa → thân → vũ khí → tay gần → mép nắm → đầu.

## Thời lượng

| Dải | Khung theo thứ tự | Thời lượng từng khung |
| --- | --- | --- |
| Bắn · rút | `chong_cam → ban_rut → ban_ngam` | chống cằm khi nghỉ, 90 ms, 90 ms rồi giữ khi ngắm |
| Bắn · giật và giữ | `ban_giat → ban_giu` | 45 ms giật, gồm hai chớp 22,5 ms. Giữ 45 ms rồi giữ tới khi đạn bay xong |
| Bắn · thu | `ban_giu → ban_rut → chong_cam` | bắt đầu ở tư thế đang giữ, 90 ms, 90 ms |
| Ném · rút | `chong_cam → nem_rut → nem_ngam` | chống cằm khi nghỉ, 115 ms, 115 ms rồi giữ khi ngắm |
| Ném · lấy đà và nhả | `nem_lay_da_1 → nem_lay_da_2 → nem_nha → nem_theo_da` | 25 ms, 25 ms, 80 ms gồm hai vệt 40 ms, theo đà giữ tới khi đạn bay xong |
| Ném · thu | `nem_theo_da → nem_rut → chong_cam` | bắt đầu ở tư thế đang giữ, 125 ms, 125 ms |

GIF minh họa làm tròn theo bước 10 ms của định dạng. Kịch bản chụp và JSON giữ thời lượng trong bảng.

## Lệnh chạy cho Claude

Chạy từ gốc repo. Tờ và mặt nạ ra thư mục `v2/b/godot/`, số đo ra ba CSV trong `v2/b/`.

```sh
mb19="$PWD/captures/2026-12-11/mb19-tay-de/v2/b"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb19_tay_de.gd "$mb19" &&
python3 "$mb19/do-ingame.py" --out "$mb19"
```

- Xem tờ `ngam-*` 960×540 và 640×360, hai hướng, tại 15°/45°/78°. Thân và vũ khí giữ dáng, kim đổi góc và cách nhân vật.
- Soi `cho-cam-x4-*` để duyệt mép nắm ôm chuôi, vai nối vào thân và phần tay xa lộ dưới nắm gần.
- Xem `nhip-*` ở cả Thường và Pow. Kiểm tra Pháo đi cùng nắm khi lấy đà, rời tay lúc nhả và trở lại lưng khi thu. Kiểm tra chớp Sấm Sét nằm ở vành nòng khi giật.
- Xem `bay-*` với dấu điểm phóng và 20 bước theo mô phỏng trận, gió 0. Lực là 59% ở 15° và 26% ở 45°/78° để đường bay minh họa đủ 20 bước trên tờ.
- `do-ingame.py` kiểm 24 ca ngắm, 24 đường bay và ba tư thế đo theo H. Tiền kiểm hình học và đường bay bằng Pillow đã đạt. Số đo từ render Godot chờ lượt chụp của Claude.

Chờ người dùng duyệt
