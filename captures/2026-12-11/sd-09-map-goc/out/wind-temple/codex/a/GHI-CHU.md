# SD-09 · Đền Đỉnh Gió · Cổng A lần 2

**Chờ duyệt cổng A lần 2.** Hai mỏm có vách sa thạch lởm chởm và chân đá xanh xám với mũi nhọn gãy tầng. Vách dùng vân đá, vết nứt và bóng khối. Hoa văn mây trên vách đã bỏ, hoa văn của cổng giữ lại. Cổng vẫn chặn đi bộ tới khi bị khoét và cầu vẫn dày 32 px theo góp ý. Hai nhân vật là rig trận trong Godot tại đúng điểm đứng.

## Tờ duyệt

| Tệp | Nội dung |
| --- | --- |
| [00-concept.png](00-concept.png) | Tranh 1440 × 810, đủ lớp và hai nhân vật thật |
| [01-so-phac.png](01-so-phac.png) | Viền bản phác chồng lên tranh và số lệch đo được từng vùng |
| [01-lan-1-va-lan-2.png](01-lan-1-va-lan-2.png) | Hai tranh 1440 × 810 cạnh nhau. [Ảnh lần 1 lưu riêng](lan-1/00-concept.png) |
| [01-mep-da-3x.png](01-mep-da-3x.png) | Sườn ngoài mỏm trái và chân núi hai lần, phóng 3× |
| [02-lop.png](02-lop.png) | Sáu lớp, atlas mép hố tách theo chất liệu và ba hố r28, một hố Lu Gạch |
| [02-va-cham.png](02-va-cham.png) · [03-loi.png](03-loi.png) | Cột va chạm sinh từ ảnh và báo lỗi công cụ |
| [04-co-choi.png](04-co-choi.png) | Ba vị trí camera, 960 × 540, 640 × 360 và minimap |
| [05-luot-ban.png](05-luot-ban.png) | Quỹ đạo trúng, chạm cổng, thiếu lực và lộ trình đi bộ |
| [06-the-sanh.png](06-the-sanh.png) · [bản 296 × 150](06-the-sanh-296.png) | Thẻ chọn sân, lấy phần dưới khung để thấy chân núi |

Vẽ lại bằng ImageGen tích hợp theo [prompt lần 2](../PROMPTS.md#lần-2--tách-đường-viền-từ-tranh). Đường viền sườn, đáy vách và chân núi lấy từ tranh tách nền xanh. Nửa trái quyết định hình khối đối xứng, nửa phải dùng vân và màu riêng. Giữ dải mặt đi, cầu, cổng và cột đá từ bản lần 1 để bảo toàn các mốc chơi. Sau khi khử màu xanh viền, dải mềm 1–2 px lấy RGB từ pixel đất liền kề, có alpha 26–96. Đếm được **9.218 pixel mép mềm** ở `dat.png` và **3.258 pixel** ở `nen-cung.png`. [Va chạm](lop/terrain.json) sinh từ hai PNG ở ngưỡng alpha > 100.

Giữ các lớp trời, cảnh xa, mây gần và trang trí. Tờ hố dùng atlas đá, gỗ và đá vỡ cho hố thang Lu Gạch. Tỉ lệ cuộn đề xuất cho cổng B là trời 0,10, cảnh xa 0,30, đất/chân cứng/trang trí 1,00 và mây gần 1,12.

## Kiểm hình học và luật trận

| Mục | Đo trên PNG lần 2 | Lệch so với phác |
| --- | --- | --- |
| Sân | 1440 × 810 | 0 |
| Mặt đỉnh | y470, phẳng x40–300 và 1140–1400 ngoài chỗ cột đá | 0 px |
| Hai dãy bậc | Bậc cao tối đa 7 px theo cột 4 px, nối mặt cầu y624 | Mặt bậc lệch 0 px |
| Cầu | Mặt y624, nhịp dày 32 px, vùng x480–960 trống dưới cầu | 0 px |
| Sườn ngoài | Mép đỉnh x20 và x1419 tính cả pixel cuối. Toàn bộ phần đặc nằm trong x20–1419 | Mép đỉnh lệch 0 px. Mép vách theo hàng y490–700 lệch tối đa 92 px |
| Mặt dưới mỏm và vách dưới bậc | Thu dần về chân núi. 0 pixel đặc bên dưới nhịp x480–960 | Mép trong theo hàng y657–700 lệch tối đa 86 px |
| Chân cứng | y688–797, tách hai khối và nằm ngoài nhịp cầu | Mép trên −8 px, đáy +1 px |
| Cổng và cột đá | Mái y412, xà bắt đầu y448. Cột đá cao tới y410, hai chân cổng giữ vị trí lần 1 | Alpha các phần này lệch 0 px so với phác |
| Điểm đứng | P1 (200, 470), P2 (1240, 470) | 0 px |
| Đối xứng | Hai mặt nạ đặc đối xứng gương. 16.134 pixel đất và 13.800 pixel chân cứng đổi so với bản phác | Lệch lực tối đa 1 điểm phần trăm |
| Va chạm | 416 Rect2 khoét được, 194 Rect2 bất hoại | 0 lỗi, 0 lỗ hoặc đảo nhỏ cần dọn |

- Quét góc 15°–80° mỗi 5°, lực 0–100% theo từng 1 điểm phần trăm, gió 0, xuôi 4 và ngược 4 ở cả hai phía. Hai phía có cùng tập góc trúng. Tại 45°, lực trúng tốt nhất lần lượt 48%, 44%, 52% ở cả hai phía.
- P1 đi xuống tới (634, 624), P2 tới (806, 624). Mỗi người đi 434 px, tốn 434 thể lực cộng dồn. Hai hố r28 ở chân cột phải mở đường cho P2 đi vào lòng cổng tới x762.
- Một hố r28 tại (880, 624) chưa thủng cầu. Hố thứ hai chồng xuống tại (880, 652) làm nhân vật rơi. Một hố r28 tại (1240, 470) làm nhân vật lún xuống mặt đỡ và vẫn ở trên mỏm. Các hố này nằm xa chân núi cứng. Chúng kiểm chứng hình học và kết quả rơi của bản phác.
- Đã xem các khung 640 × 360. Mỏm, bậc, cầu, cổng, cột và hai nhân vật đều có thể đối chiếu ở đúng cỡ chơi.

Duyệt lại đường viền mới, dải mép 3× và khả năng đọc địa hình ở 640 × 360. Dừng tại cổng A.

## Dựng lại từ ảnh nguồn

Từ gốc repo:

```sh
out=captures/2026-12-11/sd-09-map-goc/out
a=$out/wind-temple/codex/a
python3 -B "$a/ghep-lop.py"
python3 "$out/cong-cu/alpha_to_terrain.py" "$a/lop/dat.png" --hard "$a/lop/nen-cung.png" --block "$a/lop/chan.json" --spawn 200,1240 --out "$a/lop/terrain.json" --preview "$a/lop/kiem.png"
godot --headless --path . --script "res://$a/do-luot.gd" -- "res://$a/lop"
tools/capture-script.sh "res://$a/chup-nhan-vat.gd" "$a"
python3 -B "$a/dung_to_b.py"
python3 -B "$a/dung-to-lop.py"
python3 -B "$a/do_hinh.py"
```
