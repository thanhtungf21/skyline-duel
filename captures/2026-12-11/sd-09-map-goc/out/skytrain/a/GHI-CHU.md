# Đoàn Tàu Mây · cổng A bước 1 · ba hướng bố cục

**Chờ người dùng chọn hướng.** Đây là bước phác khối mà brief yêu cầu trước khi vẽ ảnh đất hoàn
chỉnh ([brief](../../../BRIEF.md) mục 4). Chưa có tranh màu; chưa sửa `art/`, `battle/`, `ui/`, `tests/`.

Tờ trình: [01-ba-huong.png](01-ba-huong.png) (ba hướng ở 50%), ảnh 1440 × 810 từng hướng
[A](huong-a/tong-quan.png) · [B](huong-b/tong-quan.png) · [C](huong-c/tong-quan.png),
[07-so-1026.png](07-so-1026.png) (mặt nạ mới cạnh mặt nạ DDTank41 1026, chỉ để kiểm khác bố cục).

## Cách dựng

| Bước | Tệp | Việc |
| --- | --- | --- |
| Khối | [dung-bo-cuc.py](dung-bo-cuc.py) | Vẽ `dat.png` (khoét được) và `nen-cung.png` (đệm mây bất hoại) mỗi hướng, kèm `chan.json` (vật chắn có ý) và `bo-cuc.json`. |
| Va chạm | [alpha_to_terrain.py](../../cong-cu/alpha_to_terrain.py) | Alpha > 100 → cột `Rect2` 4 px, làm sạch mép lem, báo bậc > 7 px, khe < 20 px, đảo trôi. Cùng ảnh cho cùng `terrain.json`. |
| Đo | [do-luot.gd](do-luot.gd) | `MatchRules` thật, sân 1440 × 810: mọi góc 15–80° bước 5, lực 0–100%, gió 0 và ±4 cho hai phía; đi bộ tới giữa sân; ba ca khoét r28 ở sàn nối. |
| Tờ | [dung-to.py](dung-to.py) | Vẽ khối, viền va chạm, khe, điểm đứng, quỹ đạo mẫu, đường đi bộ và số đo. |

Lệnh dựng lại (từ gốc repo):

```bash
cd captures/2026-12-11/sd-09-map-goc/out/skytrain/a
python3 dung-bo-cuc.py
for h in a b c; do python3 ../../cong-cu/alpha_to_terrain.py huong-$h/dat.png --hard huong-$h/nen-cung.png \
  --block huong-$h/chan.json --spawn 200,1240 --out huong-$h/terrain.json --preview huong-$h/kiem.png; done
cd -; for h in a b c; do godot --headless --path . --script \
  res://captures/2026-12-11/sd-09-map-goc/out/skytrain/a/do-luot.gd -- \
  res://captures/2026-12-11/sd-09-map-goc/out/skytrain/a/huong-$h; done
cd captures/2026-12-11/sd-09-map-goc/out/skytrain/a && python3 dung-to.py
```

## Chung cho ba hướng

- P1 x = 200, P2 x = 1240, cùng độ cao. Khe nối toa 20–24 px thông xuống hư không. Mặt nóc liền
  qua khe (lệch ≤ 7 px) nên đi bộ qua khe được (thân rộng 28 px).
- Mỗi đầu toa là **sàn nối** dày 16 px nhô 36 px trên hư không. Thân toa dày 90 px nên hố r28 trên
  thân chỉ để lại hố; hố khoét vào sàn nối thì người đứng đó rơi khỏi sân (D3).
- Đệm mây dưới bánh là phần bất hoại, không vươn qua khe.
- Công cụ báo **0 lỗi** cho cả ba hướng.

## Số đo

| | A · Toa hàng giữa | B · Toa hai tầng | C · Thung lũng toa |
| --- | --- | --- | --- |
| Khối | 4 | 5 | 5 |
| `Rect2` (khoét được + bất hoại) | 334 + 250 | 331 + 228 | 361 + 226 |
| Lực trúng 45°, gió 0 / xuôi 4 / ngược 4 | 48 / 44 / 52% | 48 / 44 / 52% | 48 / 44 / 52% |
| Lệch lực hai phía, mọi góc, mọi gió | ≤ 1% | ≤ 1% | ≤ 1% |
| Góc có cặp lực trúng thẳng ở gió 0 | 20–80° | 25–80° | 15–80° |
| Chạm giữa sân ở 45° | 29% (toa giữa) | 28% (dốc toa giữa) | 30% (chân cổng) |
| Đạn thiếu lực rơi khe ở 45° | không có | 10% (khe ngay trước mặt) | không có |
| Đi bộ P1 → giữa | dừng x = 618 ở chồng thùng, 418 px ≈ 1,7 lượt thể lực | lên tới nóc toa giữa x = 678 (y = 520), 478 px ≈ 2,0 lượt | dừng x = 638 ở chân cổng, 438 px ≈ 1,8 lượt |
| Hố r28 tâm trên mép khe | giữ (còn 1 cột đỡ) | giữ | giữ |
| Hố r28 ngay dưới chân trên sàn nối | **rơi** | **rơi** | **rơi** |
| Hai hố liền nhau ở mép khe | **rơi** | **rơi** | **rơi** |

Lực trúng giống nhau ở ba hướng vì hai điểm đứng cách nhau như nhau (1040 px) và gần cùng độ cao;
bố cục đổi phần **đường bay bị chặn** và **đường đi bộ**, không đổi tầm.

## Khác map 1026

Tờ 7: map 1026 là một cầu cạn liền dài với đầu máy ở trái và bốn toa hàng gù. Ba hướng ở đây có
khe nối thông hư không, đệm mây tách theo từng toa, hai đầu đối xứng về chức năng và vật chắn giữa
sân. Cỡ sân và tỉ lệ khác (1440 × 810 so với 2430 × 1134).

## Đề xuất

**Hướng B · Toa hai tầng.** A gần với Bến Mây (tháp giữa), C gần với Cầu Vồng (vòm giữa). B thêm
một lối chơi mới: chỗ cao giữa sân leo được trong khoảng hai lượt, và khoét dốc thì mất đường lên. B
cũng là hướng duy nhất có đạn thiếu lực rơi khe ngay trước mặt, đúng ý "khe là chỗ hiểm".

## Điểm cần người dùng chọn

1. Chọn hướng A, B hay C (hoặc ghép, ví dụ tầng giữa của B với khung cổng của C).
2. Sàn nối 16 px làm hố dưới chân là rơi ngay. Giữ độ hiểm này, hay dày lên 24 px để hố r28 tâm
   trên mặt sàn không xuyên hết?
3. Đi từ điểm đứng tới giữa sân mất khoảng hai lượt thể lực. Giữ, hay dời điểm đứng vào trong?

Sau khi chọn: vẽ ảnh đất màu cho hướng đã chọn (`dat.png`, `nen-cung.png`, nền trời), rồi các tờ
02–06 của brief.
