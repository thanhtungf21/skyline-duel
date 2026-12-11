# MB-19 · Bàn giao bản nháp Godot

**Chờ người dùng duyệt.** Cổng A đã tự kiểm trên Pillow. Bản nháp đã có sprite, dữ liệu và kịch bản. Claude chạy chụp Godot, đo và trình bản cuối.

[Brief](../../BRIEF.md) · [Tự kiểm cổng A](../a/KIEM-A.md) · [Dữ liệu thân, tay, vũ khí](than-tay.json) · [Kịch bản Godot](sd11_mb19_tay_de.gd) · [Script đo](do-ingame.py)

## Điểm phóng

Đơn vị trận tại 960×540, gốc ở chân, Y hướng xuống. Lật X theo hướng nhân vật. Hai súng đo đầu nòng ở khung giật đầu tiên. Đầu nòng Lựu Đạn đặt sát ngoài viền alpha của mép vát, cách mốc đo B2 thêm 1,25 px theo trục nòng.

| Cơ chế | Tâm nắm khi ngắm | Mốc phóng |
| --- | --- | --- |
| Sấm Sét | (15,00; −5,10) | (30,43; −11,73), đầu nòng khi giật |
| Lựu Đạn | (15,00; −5,10) | (37,20; −14,45), đầu nòng khi giật |
| Pháo, Lu Gạch, Boomerang, Búa Minotaur | (14,90; −7,60) | (16,45; −8,30), tâm nắm gần ở nhịp nhả |

Kịch bản dùng mốc ném chung tại tâm nắm nhả theo kế hoạch được brief dẫn. Tài liệu hợp đồng fit mới ghi mốc (21,4; −8,6), đặt tay xa dưới thân và có bảng khung riêng. Bản này áp dụng thứ tự lớp và dải khung trong kế hoạch MB-19. Khi lấy đà, tay cầm và vật ném đi qua trước má để động tác đọc rõ. [Kế hoạch MB-19](../../../../../docs/plan/sd-11-model-b-migration.md#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn) · [Hợp đồng fit](../../../../../docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19)

## Thời lượng

| Cơ chế | Rút 1 / 2 / 3 | Ngắm | Lấy đà 1 / 2 | Bắn hoặc nhả 1 / 2 | Theo dõi đạn | Thu |
| --- | --- | --- | --- | --- | --- | --- |
| Bắn | 60 / 60 / 60 ms | Khi tích lực | — | 45 / 45 ms, giật 0,06 H và hai khung chớp nòng | Giữ nửa độ giật đến hết đường bay | 180 ms |
| Ném | 75 / 75 / 80 ms | Khi tích lực | 25 / 25 ms | 40 / 40 ms, hai khung vệt vung | Giữ tay theo đà đến hết đường bay | 250 ms |

Tờ thân cầm giữ `HOLD_ORIGIN = (137, 177)`. Bốn bộ đổi màu vải và nắm ngay trong Godot từ ảnh xám. Phi công nữ dùng thân MB-6 chung với Phi công, đầu F2 và tóc T1. Pha nắm cố định chỉ thay kim cung theo góc. Boomerang Pow v1 mở từ ảnh khép sang ảnh đã duyệt lúc lấy đà. Búa Minotaur dựng theo nắm và dùng lại vệt chém tím lúc nhả. Lu Gạch dùng lu đeo, viên gạch và lu Pow từ bộ sprite đã duyệt. Các tờ đạn, nổ và hố lưu ở bộ ảnh duyệt gốc.

## Chạy chụp và đo

Từ gốc repo trên máy Claude:

```sh
mb19="$PWD/captures/2026-12-11/mb19-tay-de/out/b"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb19_tay_de.gd "$mb19" &&
python3 "$mb19/do-ingame.py" --out "$mb19"
```

Để xuất lại sprite, chạy `python3 "$(dirname "$mb19")/dung-mb19.py" b` trước. Script dựng dùng các PNG nguồn từ MB-18 B2, Boomerang B2 và sprite duyệt Lu Gạch, Minotaur đang có trong `captures/`. `than-tay.json` ghi các đường dẫn nguồn.

- `godot/ngam-*.png` là ma trận **4 bộ × 2 hướng × 3 góc** trên mỗi tờ và mỗi cỡ. `godot/cho-cam-x4-*.png` phóng chỗ cầm ×4 ở hai cỡ.
- `godot/nhip-*.png` chứa dải khung Thường và Pow của sáu món theo bộ, cỡ và hướng. `godot/bay-*.png` dùng hàm bước bay của luật trận, với gió 0 và lực 59% / 26% / 26% ở 15° / 45° / 78°.
- `dang-ngam.csv` có 432 ca. Cần 0 px khác biệt dáng giữa ba góc, lòng tay chạm chuôi, nắm rộng ít nhất 6 px ở 640 và 0 px chồng thước. Vùng đầu ghi ở `head_weapon_px_reference`.
- `duong-bay.csv` có 108 ca. Cần 0 pixel vũ khí sau mốc phóng, 0 bước chạm sàn và đủ 20 bước trong tờ. Lớp vũ khí ở khung nhả đồ ném trống vì tay đã buông vật.
- `ti-le-tay.csv` đo vai, nắm và mặt cắt cẳng tay từ lượt vẽ ×12. Độ dày đọc tại x = 9 px trên hai dáng ngắm.

## Điểm trình người dùng

- So vai và nắm ở bốn thân tại 640×360. Kiểm cách cầm viên gạch nhỏ, hai tay ôm lu Pow và dáng ngắm ở hai hướng.
- Xem Pháo lấy đà và vệt vung, Sấm Sét giật và chớp điện. So nhịp Thường với Pow.
- Xem cánh Boomerang lúc mở, vị trí búa khi giơ cạnh má và vệt chém tím lúc nhả. Kiểm cả hai hướng và xem mốc vàng ở tờ đường bay.

**Kiểm trước bàn giao.** Tự kiểm A và 108 đường bay kiểm alpha bằng Pillow đã đạt. Còn chờ Claude chụp và đo trên Godot. Kiểm thử bản tích hợp thuộc đợt sau cổng B.

