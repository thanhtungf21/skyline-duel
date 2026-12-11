# Đoàn Tàu Mây · cổng A · hướng B (toa hai tầng)

**Chờ người dùng duyệt cổng A.** Người dùng chọn hướng B, giữ sàn nối 16 px và điểm đứng
(2026-12-11). Chưa sửa `art/`, `battle/`, `ui/`, `tests/`. [Brief](../../../BRIEF.md) ·
[Ba hướng](GHI-CHU.md)

## Tờ trình (`b/`)

| Tờ | Nội dung |
| --- | --- |
| [01-anh-dat.png](b/01-anh-dat.png) | Ảnh đất màu ghép đủ lớp, hai nhân vật trận thật (Phi công B, Đưa thư) ở hai điểm đứng, cỡ 1:1 |
| [02-va-cham.png](b/02-va-cham.png) | Va chạm sinh từ alpha của ảnh màu: 331 `Rect2` khoét được, 228 bất hoại, khe, độ cao, điểm đứng |
| [03-loi.png](b/03-loi.png) | Báo lỗi công cụ: 0 bậc > 7 px, 0 khe hẹp, 0 đảo trôi; `terrain.json` giống hệt khối đã duyệt |
| [04-co-choi.png](b/04-co-choi.png) | Khung camera 960 × 540 ở P1, giữa, P2; cùng khung ở 640 × 360; minimap 1/10 |
| [05-luot-ban.png](b/05-luot-ban.png) | Quỹ đạo trúng, chạm dốc toa giữa, thiếu lực rơi khe; đường đi bộ; kết quả khoét |
| [06-the-sanh.png](b/06-the-sanh.png) | Ảnh xem trước 296 × 150 cho sảnh chọn sân |
| [07-so-1026.png](07-so-1026.png) | Mặt nạ cạnh map DDTank41 1026, chỉ để kiểm khác bố cục |

## Lớp ảnh (`mau-b/`)

| Tệp | Va chạm | Nội dung |
| --- | --- | --- |
| `dat.png` | khoét được | Năm toa: đầu máy đỏ (ống khói, đèn pha), toa khách xanh, toa hai tầng vàng (dốc 45° hai đầu, vòm kính), toa khách xanh lá, toa cuối tím (chòi canh, đèn đuôi). Sàn nối ván gỗ, bánh, gầm. |
| `nen-cung.png` | bất hoại | Đệm mây dưới từng toa, có ray mảnh |
| `troi.png` | không | Trời chuyển xanh → tím nhạt, mây xa, vệt gió ngang |
| `trang-tri.png` | không | Khói ống khói |
| `may-gan.png` | không | Dải mây trôi sát đáy, vẽ trước nhân vật |

Mọi hình vẽ bằng code ([ve-mau-b.py](ve-mau-b.py)), không dùng ảnh ngoài. Script giữ alpha của
`dat.png`, `nen-cung.png` trùng từng pixel với khối B đã duyệt, rồi chạy lại công cụ và so
`terrain.json`: giống hệt.

## Số đo (MatchRules thật, sân 1440 × 810)

- Lực trúng 45°: 48% gió 0, 44% gió xuôi 4, 52% gió ngược 4. Góc có cặp lực trúng thẳng ở gió 0:
  25–80°. Lệch lực hai phía tối đa 1% ở mọi góc, gió 0 và ±4 (nghiệm thu ≤ 2%).
- Chạm dốc toa giữa ở 45° với 28% lực. Thiếu lực 10% ở 45° rơi khe ngay trước mặt.
- Đi bộ P1 → nóc toa giữa (678; 520): 478 px ≈ 2 lượt thể lực 240, dừng ở vòm kính (chặn có ý).
  P2 đối xứng.
- Khoét r28 ở sàn nối: tâm trên mép khe thì giữ (còn 1 cột đỡ); ngay dưới chân thì rơi khỏi sân;
  hai hố liền nhau thì rơi.
- Ở 640 × 360 vẫn đọc được khe, sàn nối, dốc và vòm kính; nhân vật nhỏ nhưng rõ trên nóc toa.

## Lệnh dựng lại

```bash
cd captures/2026-12-11/sd-09-map-goc/out/skytrain/a
python3 ve-mau-b.py
python3 ../../cong-cu/alpha_to_terrain.py mau-b/dat.png --hard mau-b/nen-cung.png --block huong-b/chan.json \
  --spawn 200,1240 --out mau-b/terrain.json --preview mau-b/kiem.png > mau-b/bao-cao.json
cd - && tools/capture-script.sh res://captures/2026-12-11/sd-09-map-goc/out/skytrain/a/chup-nhan-vat.gd
cd captures/2026-12-11/sd-09-map-goc/out/skytrain/a && python3 dung-to-b.py
```

Số đo lấy từ `huong-b/do-luot.json` (cùng `terrain.json`); chạy lại `do-luot.gd` theo [GHI-CHU.md](GHI-CHU.md).

## Điểm cần người dùng chọn

1. **Nét vẽ.** Ảnh vẽ bằng code: khối phẳng, viền mực, pastel. Giữ làm bản game, hay sau duyệt bố
   cục sẽ vẽ tay hoặc dùng ảnh AI chi tiết hơn? Ảnh mới chỉ cần giữ alpha (công cụ kiểm lại).
2. **Đầu máy** đang đọc như toa hộp vì giữ nguyên khối B. Thêm mũi gạt và vòm hơi trên nóc thì dễ
   nhận ra hơn, đổi va chạm ở mép trái sân và cạnh ống khói (đối xứng thì thêm tương ứng ở toa cuối).
3. **Thẻ sảnh**: thanh tên che phần thân toa, giống các sân hiện có (mặt sân cũng nằm dưới thanh tên).
   Giữ, hay đẩy ảnh sân lên riêng cho sân này?
4. **Mây gần** che đáy đệm mây. Giữ để gợi tàu bay giữa mây, hay hạ thấp thêm?

Duyệt xong cổng A thì làm cổng B: cảnh preview Godot nạp lớp ảnh, khoét hố trên ảnh, chụp 960 × 540
và 640 × 360, GIF một lượt bắn mỗi phía, bench.
