# SD-09 · Đoàn Tàu Mây · Cổng A lần 3

**Chờ duyệt tranh lần 3 · Hướng B, Toa hai tầng.** Tranh toàn sân 1440 × 810 có hai nhân vật từ rig trận thật, ghép bằng Godot trên màn hình ảo. [Tranh toàn sân](00-concept.png) · [Brief](../../../../BRIEF-CODEX-TAU.md) · [Góp ý lần 2](GOP-Y-2.md)

| Tờ | Nội dung |
| --- | --- |
| [01 · So bản phác](01-so-phac.png) | Viền phác chồng lên tranh mới ở 1:1 và bảng sai số. [Ba lần cạnh nhau, 1440 × 810 mỗi bản](01-lan-1-va-lan-2.png) · [Kính và mép mây phóng 3×](01-chi-tiet-3x.png) · [Ảnh gốc lần 1](lan-1/00-concept.png) · [Ảnh gốc lần 2](lan-2/00-concept.png). |
| [02 · Lớp và hố](02-lop.png) | Sáu lớp, ba hố tròn r28 và một hố thang Lu Gạch, với hai mẫu viền |
| [02 · Va chạm](02-va-cham.png) · [03 · Kiểm lỗi](03-loi.png) | Cột 4 px sinh từ hai PNG, khe, vật chắn và điểm đứng |
| [04 · Cỡ chơi](04-co-choi.png) | Camera trái, giữa, phải ở 960 × 540 và 640 × 360, có minimap 144 × 81 |
| [05 · Lượt bắn và đi bộ](05-luot-ban.png) | Quỹ đạo hai phía, điểm dừng, thể lực, ba ca rơi trên sàn nối |
| [06 · Thẻ chọn sân](06-the-sanh.png) | Hai cách bố trí trong khung 296 × 150. [Bản nâng hình tàu, cỡ thật](06-the-sanh-296.png) |

## Hình học và lối chơi

Ngưỡng alpha > 100 vẫn cho đúng mặt nạ va chạm của lần 2. Mép mềm rộng tối đa 2 px, lấy màu từ pixel đất kề bên và có alpha trong khoảng 1–100. Có **7.939 pixel** mép mềm trên `lop/dat.png` và **4.373 pixel** trên `lop/nen-cung.png`.

`alpha_to_terrain.py` sinh 344 `Rect2` khoét được và 239 bất hoại, báo 0 bậc lỗi, 0 khe hẹp, 0 đảo trôi và 0 vùng cần vá. Cả `terrain.json` lẫn báo cáo MatchRules `do-luot.json` trùng từng byte với bản lưu lần 2. [Báo cáo alpha](lop/bao-cao.json) · [Terrain](lop/terrain.json) · [Bản terrain lần 2](lan-2/terrain.json)

| Mục | Kết quả đo | Độ lệch và giới hạn |
| --- | --- | --- |
| Khung sân | 1440 × 810 | 0 px |
| Năm khối toa (x) | 20–290 · 314–560 · 584–856 · 880–1126 · 1150–1420 | Tối đa 0 px (±4) |
| Nóc toa thường | y 610–610 | Tối đa 0 px (±2) |
| Nóc toa giữa | y 520 · x 674–766 trước và sau vòm | Mép trái/phải lệch 0/0 px (±4) |
| Hai dốc 45° | 4–4 px / cột 4 px | Đỉnh bậc 4 px (≤ 7) |
| Khe thông suốt | 20 / 24 / 24 / 20 px va chạm · 23/23/23/23 px ảnh | 0 px lệch so với khe của bản B |
| Sàn nối | Dày 17–17 px · nhô 36–37 px | Dày lệch ≤ 1 px · nhô lệch ≤ 1 px |
| Ống khói / chòi / vòm | 85–117 tại y 548 / 1325–1355 tại y 548 / 695–744 tại y 482 | Tối đa 4 px ở biên (±4) |
| Điểm đứng P1 / P2 | (200; 610) / (1240; 610) | 0 px |
| Lực trúng hai phía | Lệch 1 điểm % · gió 0 và ±4 | Giới hạn 2 điểm % |
| Đệm mây | Mép lệch thân ≤ 2 px · mây gần che ≤ 1.0% | Giới hạn 8 px mỗi bên · che dưới 50% |

- Góc 45° trúng ở 48% lực khi gió 0, 44% khi gió xuôi 4, 52% khi gió ngược 4. Ở gió 0, lực 28% chạm dốc giữa và 10% rơi qua khe.
- P1 đi tới (682; 520), P2 tới (758; 520). Mỗi bên đi 482 px, tốn 482 thể lực, tương đương khoảng hai lượt 240. Điểm dừng giữ đúng lần 2.
- Ba phép thử luật ở sàn nối với hố r28 lần lượt cho kết quả đứng lại khi tâm ở mép khe, rơi khỏi sân khi tâm ngay dưới chân, rơi khỏi sân với hai hố liền. [Số liệu MatchRules](lop/do-luot.json)
- Tờ lớp thử xóa alpha trên ảnh đất ở cỡ thật rồi dán viền khói than và lớp gỗ cháy vào phần còn lại. Hố thang dùng miệng 56, đáy 42, sâu 24 px theo hình luật. Ca đối chiếu ảnh sau sáu hố với `Rect2` thuộc cổng B.

## Chất liệu và lựa chọn duyệt

- Cửa sổ cả năm toa dùng kính xanh phản sáng chéo và rèm kem buộc hai bên, lấy từ tranh lần 1. Chỉ thay màu trong lòng khung kính. Toa giữ vân gỗ, đinh tán và bánh nan. Ánh nắng bám gờ nóc, hai bên toa vàng có nhịp bậc ván và tay vịn đồng nạp ở lớp trang trí. Viền hố tròn và hố thang giữ bảng màu cháy lần 1.
- Trời giữ từ lần 1. Biển mây và đảo xa đậm hơn ở nửa dưới. Khói nối từ miệng ống tới sau toa 2 rồi loãng qua toa giữa. Vệt gió mảnh đi cùng chiều khói, mây gần nằm sát đáy. Đề xuất tỉ lệ cuộn ngang 0,06 cho trời, 0,20 cho cảnh xa, 1,15 cho mây gần. [Prompt và cách sửa từng lần](../PROMPTS.md)
- Các điểm cần duyệt lần 3 là kính cửa và độ mịn đường viền. Tờ phóng 3× đặt cạnh ảnh lần 2 để đối chiếu.
- Thẻ nâng tàu 36 px giúp thấy thân và đệm mây phía trên thanh tên. Tờ 06 cũng có cách đặt hiện tại để duyệt vị trí.

## Dựng lại từ gốc repo

```bash
map=captures/2026-12-11/sd-09-map-goc/out
gate="$map/skytrain/codex/a"
export PYTHONDONTWRITEBYTECODE=1
python3 "$gate/sua_lan_3.py"
python3 "$map/cong-cu/alpha_to_terrain.py" "$gate/lop/dat.png" \
  --hard "$gate/lop/nen-cung.png" --block "$gate/lop/chan.json" --spawn 200,1240 \
  --out "$gate/lop/terrain.json" --preview "$gate/lop/kiem.png" > "$gate/lop/bao-cao.json"
godot --headless --path . --script "res://$gate/do-luot.gd" -- "$(pwd)/$gate/lop"
env -u WAYLAND_DISPLAY SKYLINE_XVFB="$HOME/.local/opt/xvfb" \
  tools/capture-script.sh "res://$gate/chup-nhan-vat.gd" "$gate"
python3 "$gate/do_hinh.py"
python3 "$gate/dung_to_b.py"
python3 "$gate/dung-to-lop.py"
```

## Việc cổng B sau khi duyệt

Khi xóa pixel đất theo hình hố, thêm cùng dải khử răng cưa 1–2 px vào phía trống của mép cắt. Dải có alpha tối đa 100 và lấy màu từ viền đất cháy kề bên. Giữ phép đối chiếu mặt nạ alpha > 100 với va chạm sau chuỗi hố.

**Điểm dừng cổng A.** Chờ duyệt kính và đường viền lần 3.
