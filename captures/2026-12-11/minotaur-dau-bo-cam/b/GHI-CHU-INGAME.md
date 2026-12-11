# Cổng B · Đầu bò Pow cầm tay P1 (chờ duyệt)

Người dùng duyệt cổng A: **P1 · Đuốc, một khung tĩnh** (2026-12-11). Bản nháp này chưa sửa `art/` hay `catalog.json`. Script nạp ảnh lúc chạy, dưới đường dẫn `art/` dự kiến.

## Sprite

- `dau_bo_cam.png`: thu từ `a/p1.png` về 172×215 px, cùng mật độ với ảnh bay `dau_bo.png` (0,1116 đơn vị trận/px). Cạnh dài 24 đơn vị trận. Dựng lại bằng `python3 -I xuat-sprite.py`.
- `moc.json`: `grip` (84,4; 193,0) ở tâm lõi hồng, `scale` 0,11163.
- Viền (`tools/measure_outline.py`) trung vị 7 px, trong khoảng 6–8 px. Ảnh bay đo được 4 px, `bua.png` 5 px. Không cần làm đậm.

## Ảnh Godot

Chụp bằng `chup-b.gd` trên nhánh `sd-11/minotaur-nem`.

- `nhip-minotaur-thuong.png`, `nhip-minotaur-pow.png`: chín khung, gồm Phi công nam, Phi công nữ và Nhẫn Giả Gió, phóng ×2.
- `co-that-960.png`, `co-that-640.png`: cỡ chơi thật. Hàng trên là Thường, hàng dưới là Pow.
- `nem-minotaur-pow.gif` (tốc độ thật) và `nem-minotaur-pow-cham4.gif` (chậm 4 lần): hàng trên là Thường, hàng dưới là Pow.

## Đối chiếu với concept

- Góc xoay giữ như hiện tại (đề xuất ở cổng A): đầu bò xoay theo tay. Khung Lấy đà 2 nghiêng khoảng −85°, nên đầu bò nằm ngang sau gáy, lửa chỉ ra sau, gần giống vệt vung.
- Che da mặt khoảng 50/2 px ở Lấy đà 1/2 với Phi công 960 (số đo cổng A, cùng cỡ 24 đơn vị). Ít hơn ảnh bay dùng trước đây (77/61).
- Đầu bò hiện từ khi búa tới tay (khoảng 0,23 s). Khung Ngắm vẫn là búa. Thả thì đạn bay vẫn là `dau_bo.png`, không đổi.
- Chữ tiêu đề ở tờ 640 bị tràn mép phải. Lỗi trình bày, không ảnh hưởng hình.

## Tích hợp sau khi duyệt

1. Chép `dau_bo_cam.png` vào `art/equipment/arsenal/minotaur/`, bật mipmap trong tệp `.import`.
2. Đặt `held_pow` của `weapon_minotaur`: `{"texture":"res://art/equipment/arsenal/minotaur/dau_bo_cam.png","grip":[84.4,193.0],"scale":0.11163}`.
3. Chạy test `art_import`, `avatar_layers`, `ui_smoke`, rồi commit cùng dải ném Minotaur.
