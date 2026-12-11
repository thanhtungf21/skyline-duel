# Đền Đỉnh Gió · bố cục phác khối đề xuất (cổng A bước 1)

Một hướng đề xuất (không làm ba hướng như tàu), đối xứng gương từng pixel. Người dùng có thể đổi số
trước khi Codex vẽ. Ảnh tổng quan: `huong-a/tong-quan.png`.

## Bố cục

| Phần | Số đo |
| --- | --- |
| Mỏm núi trái, phải | mặt phẳng x 20–300 và 1140–1420, y 470; sườn ngoài vát xuống y 700 |
| Bậc thang | 22 bậc, mỗi bậc rộng 8 cao 7, x 300–476 và 964–1140 |
| Cầu đá, sàn đền | x 476–964, mặt y 624, dày 32, dưới là hư không |
| Cổng vòm giữa | chân cột x 650–682 và 758–790 (y 484–624); xà x 636–804, y 448–484; mái nhọn tới y 412, mép mái x 628–812 |
| Cột đá sau lưng | x 84–118 và 1322–1356, đỉnh y 410 |
| Chân núi bất hoại | khối treo đáy nhọn dưới mỗi mỏm, y 696–796 |
| Điểm đứng | P1 (200; 470), P2 (1240; 470) |
| Chặn có ý (`chan.json`) | x 80–122, 1318–1360, 624–816 |

## Số đo (MatchRules thật, `do-luot.gd`)

- Va chạm sinh từ ảnh: 378 Rect2 khoét được + 186 bất hoại, công cụ báo 0 lỗi.
- Góc trúng: 15–80° ở gió 0 và gió xuôi 4; 15–70° ở gió ngược 4. Hai phía cùng bộ góc.
- Lực trúng 45°: 48% gió 0, 44% gió xuôi 4, 52% gió ngược 4. Lệch lực hai phía tối đa 1%.
- Quỹ đạo mẫu 45°: 26% chạm cổng vòm, 12% thiếu lực chạm bậc thang phía mình.
- Đi bộ: từ điểm đứng xuống bậc tới chân cổng x 634 (P2: 806), 434 px ≈ 1,8 lượt thể lực 240. Cổng
  chặn đi bộ có ý; hai hố r28 ở chân cột phải mở lối vào lòng cổng (P2 đi được tới x 762).
- Khoét: một hố r28 dưới chân trên cầu chưa thủng (còn 4 px); hai hố chồng thì rơi khỏi sân; hố r28
  trên mỏm núi không rơi.

## Điểm người dùng cần chọn

1. Cổng vòm chặn đi bộ hai nửa sân cho tới khi bị khoét. Giữ, hay hạ chân cột để đi qua được?
2. Cầu dày 32 (hai hố mới thủng). Giữ, hay 24 (một hố là thủng) như sàn nối tàu?

## Dựng lại

```
python3 dung-bo-cuc.py
cd huong-a && python3 ../../../cong-cu/alpha_to_terrain.py dat.png --hard nen-cung.png --block chan.json --spawn 200,1240 --out terrain.json --preview kiem.png && cd ..
godot --headless --path . --script res://captures/2026-12-11/sd-09-map-goc/out/wind-temple/a/do-luot.gd -- res://captures/2026-12-11/sd-09-map-goc/out/wind-temple/a/huong-a   # chạy từ gốc repo
python3 dung-to.py
```
