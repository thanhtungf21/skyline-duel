# MB-18 · P2 · Cổng B vòng 2

**Chờ người dùng duyệt.** Phạm vi gồm Pháo, Lựu Đạn và Sấm Sét trên Phi công, Nhẫn Giả Gió và ma-nơ-canh. Sáu khung thân cầm, lớp vũ khí đeo lưng và phép đo nháp đã dựng. Claude phụ trách chụp và đo Godot.

## Điểm phóng

Tọa độ tính từ chân khi quay phải ở lưới 960×540, Y dương hướng xuống. Khi quay trái, lật dấu X. Mỗi điểm được dời về mép ngoài theo trục X của sprite ở góc cầm cố định.

| Món | Góc cầm | Vòng 1 (X, Y) | Vòng 2 (X, Y) | Dịch dọc trục nòng |
| --- | ---: | ---: | ---: | ---: |
| Pháo | 9° | (40,133; −9,995) | (42,158; −10,316) | 2,05 px |
| Lựu Đạn | 15° | (37,068; −13,330) | (41,222; −14,443) | 4,30 px |
| Sấm Sét | 15° | (33,437; −11,448) | (35,659; −12,043) | 2,30 px |

Ca 15° dùng lực 59% để đủ 20 bước trước khi chạm sàn. Ca 45° và 78° giữ lực 26%; tất cả dùng gió 0. Kịch bản gọi hàm bước bay của trận. Mỗi dòng đo Godot ghi riêng sai khác giữa dấu phóng và dấu mép nòng, khoảng từ điểm phóng đến pixel alpha đầu tiên khi dò ngược dọc trục nòng, số pixel alpha vũ khí đường bay cắt và số bước chạm sàn. Khoảng hở dò trên raster thay đổi theo cỡ ảnh và hướng lật.

## Kết quả Pillow

- **54 ca alpha** ở 640, 960 và ×4, ba món, ba thân, hai hướng. 0 px giao vùng đầu khi cầm. Lòng tay giao vũ khí 14–18 px ở 640, 30–40 px ở 960 và 487–646 px ở ×4. Vũ khí đeo lưng có alpha lộ ra ngoài thân và giao 0 px với vùng đầu thiết kế và từng nắm tay. [CSV alpha](chong-alpha-nhap.csv)
- **72 ca đường bay** ở 640, 960, ×4 và ×12, hai hướng và ba góc. 0 px vũ khí bị đường bay cắt sau điểm phóng, 0 bước chạm sàn trong 20 bước. Khoảng tới pixel alpha dọc trục nòng ở hai cỡ chơi nằm trong 0,125–1,188 px render. [CSV đường bay](tia-ra-nong-nhap.csv)
- Khung súng nối tay áo vào vai và giữ cẳng tay gần ngang. Khung ném hạ khuỷu rồi gập cẳng tay lên phía ngực. Tâm nắm và lớp ngón giữ tọa độ vòng 1. `HOLD_ORIGIN` là (137; 177). Tâm lòng tay đo lại từ alpha là (18,396; −4,852) cho súng và (18,189; −8,187) cho ném. Mặt nạ lòng tay đã chuyển độ xám sang kênh alpha để Godot chỉ đo pixel bàn tay. [Tờ thân](doi-chieu-tay.png) · [Số đo và mốc cắt](than-cam.json)
- Lớp đeo lưng giữ neo, góc, kích cỡ và hướng lật của game. Bản nháp cắt phần khuất sau vùng đầu, tính thêm viền tóc Nhẫn Giả Gió theo ảnh vòng 1. Godot sẽ kiểm cả vùng đầu thiết kế lẫn alpha đầu/tóc thực vẽ, và kiểm riêng hai nắm tay.

## Lệnh bàn giao cho Claude

Chạy từ thư mục gốc Skyline Duel. Nếu đã cài Xvfb hệ thống, có thể bỏ dòng `export SKYLINE_XVFB`.

```sh
mb18_b2="$PWD/captures/2026-12-10/mb18-tay-ngan/out/b2"
export SKYLINE_XVFB="$HOME/.local/opt/xvfb"
python3 "$mb18_b2/dung-nhap.py" &&
CAPTURE_TIMEOUT=900 tools/capture-script.sh res://tools/captures/sd11_mb18_p2_ingame.gd "$mb18_b2" &&
python3 "$mb18_b2/do-ingame.py"
```

[Script chụp dùng trong lệnh](../../../../../tools/captures/sd11_mb18_p2_ingame.gd) · [Bản sao](sd11_mb18_p2_ingame.gd) · [Script đo](do-ingame.py)

| Đầu ra Godot | Nội dung |
| --- | --- |
| `godot/cam-*.png`, `godot/tay-*-x3.png` | Tờ cầm 960/640, 15°/45°/78°, hai hướng. Phi công và Nhẫn Giả Gió có cột hiện tại cạnh P2. Ma-nơ-canh có các cột P2. Ô ×3 đọc vai, khuỷu, cổ tay và ngón cầm. |
| `godot/nam-*.png` | Hai cỡ, ba thân, hai hướng, ba món đeo lưng. Hai bộ có cột hiện tại cạnh P2. |
| `godot/nong-*.png` | Tờ cho từng góc và hướng ở hai cỡ, mỗi tờ có 20 bước bay. Ô ×3 phóng to miệng nòng và đoạn đầu đường bay. |
| `godot/hud-*.png` | 22 ca giữ từ vòng 1. Lượt mình, đối thủ, hai mép, gần HP, tích lực, nghỉ +1/+2, đạn bay, hết trận và ra khỏi khung. |
| `godot/masks/`, `godot/manifest.json` | Lớp Godot tách riêng. Các lần đo 15°/45°/78° dùng cùng tọa độ raster. Thước có lượt render riêng. |
| `chong-vung-dau-godot.csv`, `dang-co-dinh-godot.csv` | 162 ca mỗi bảng ở 960, 640 và ×4, gồm vùng đầu, sai khác theo góc và giao lòng tay. |
| `thuoc-chong-silhouette-godot.csv`, `thuoc-trang-thai-godot.csv` | 108 ca giao thước với nhân vật và 22 ca trạng thái HUD. |
| `mieng-nong-godot.csv`, `vu-khi-lung-godot.csv` | 36 ca đường bay và 36 ca kiểm lưng, đầu và từng nắm tay. |

## Điểm cần xem khi duyệt

- So cột hiện tại với P2 và mở ô ×3 để xem nét nối vai, nếp khuỷu, cổ tay và độ khác giữa hai dáng.
- Xem dấu phóng nằm sát mép ngoài miệng nòng, đường bay sạch ở ba góc và thước hiện đúng theo từng ca HUD.
- Xem rõ cả hai nắm tay ở 640. Rà vị trí đeo và mép khuất sau tóc Nhẫn Giả Gió ở cả hai hướng.
- Đối chiếu kết quả Godot với các tiêu chí trong [brief B2](../../BRIEF-B2.md) trước khi trình duyệt.

## Kết quả chụp Godot (Claude chạy 2026-12-10)

Đã chạy đủ ba lệnh bàn giao. Godot thoát mã 0, `do-ingame.py` thoát mã 0.

| Bảng | Số ca | Cần xem |
| --- | ---: | ---: |
| Vùng đầu (960, 640, ×4) | 162 | 0 |
| Dáng cố định theo góc + lòng tay chạm vũ khí | 162 | 0 |
| Thước chồng silhouette | 108 | 0 |
| Trạng thái HUD | 22 | 0 |
| Miệng nòng và đường bay | 36 | 0 |
| Vũ khí lưng (dáng nằm) | 36 | 0 |

- Lỗi đo giả "dáng đổi theo góc" của vòng 1 đã hết khi tách lớp thước.
- Đường bay không cắt pixel vũ khí ở 15°, 45° và 78°. Khoảng hở tới mép nòng tối đa 1,19 px render.
- Tay liền mạch hơn vòng 1: hết đường nối ở vai, ống tay áo Nhẫn Giả Gió chạy liền. Nếp khuỷu nhỏ, ở cỡ chơi tay đọc như một ống thẳng.
- Cả ba món trong phạm vi dùng khung súng. Khung ném chỉ có trên tờ thân và chưa xuất hiện trong game cho tới khi mở lại món ném.
- Dáng nằm P2 có vũ khí đeo lưng, khớp cột hiện tại ở cả hai hướng.

Ghi chú chạy: `../b2-run.log`.
