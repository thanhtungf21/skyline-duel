# Brief Codex: cổng B · bản nháp ingame Đoàn Tàu Mây và Đền Đỉnh Gió (SD-09)

Ngày 2026-12-11, người dùng **duyệt cổng A cho cả hai sân**:
- Đoàn Tàu Mây: lần 3, tờ trong [`out/skytrain/codex/a/`](out/skytrain/codex/a/GHI-CHU.md).
- Đền Đỉnh Gió: lần 2, tờ trong [`out/wind-temple/codex/a/`](out/wind-temple/codex/a/GHI-CHU.md).

Việc của cổng B là đưa hai sân vào **một cảnh Godot nháp chạy luật trận thật**, khoét hố trên chính ảnh đất, chụp ở cỡ
chơi, quay GIF và đo tốc độ. Kết quả cho người dùng thấy sân trong trận trước khi Claude tích hợp vào game.

**Chưa tích hợp.** Không sửa `art/`, `battle/`, `ui/`, `tests/`, `equipment/`, `project.godot`. Mọi tệp ghi vào:
- `captures/2026-12-11/sd-09-map-goc/out/skytrain/codex/b/`
- `captures/2026-12-11/sd-09-map-goc/out/wind-temple/codex/b/`
- code dùng chung cho hai sân: `captures/2026-12-11/sd-09-map-goc/out/cong-b/`

Không commit. Không sửa ảnh đã duyệt trong `codex/a/lop/`; nếu phải sửa ảnh, dừng lại và báo.

**Dừng một lần** khi xong cả hai sân. Trình xong thì chờ duyệt. Tích hợp do Claude làm sau.

## 1. Đọc trước

- [Brief hai sân](BRIEF.md) mục 3 (D1–D4), mục 5 (cổng B), mục 6 (nghiệm thu), mục 7 (việc khi tích hợp)
- `BRIEF-CODEX-TAU.md` và `BRIEF-CODEX-DEN.md` mục 4 (bảng lớp) và mục 7
- `GHI-CHU.md` cổng A của mỗi sân: tỉ lệ cuộn đề xuất, viền hố, ghi chú mép mềm
- `battle/match_rules.gd`:
  - `_cut_platform` (hố tròn và hố thang, hằng `TRAPEZOID_FLOOR`, `TRAPEZOID_RISE`)
  - `craters` (Vector4 x, y, bán kính, độ sâu)
  - sự kiện `blast` và `terrain_changed`
  - `_settle` (rơi khỏi sân là thua)
- `battle/arena.gd`, `battle/rainbow_art.gd`, `battle/skyport_art.gd`: cách trận vẽ sân, camera và hố ở sân hiện có
- `docs/workflow/screen-capture.md`: chụp trên màn hình ảo bằng `tools/capture-script.sh`
- `tools/captures/sd09_ddtank_bench.gd` (bench), `tools/captures/sd11_luu_dan_gif.gd` và
  `captures/2026-12-11/vu-khi-phi-tieu-kunai/out/b/preview/gif.gd` (cách quay GIF)

## 2. Đầu vào đã duyệt

Mỗi sân, trong `codex/a/lop/`:

| Lớp | Tệp | Va chạm |
| --- | --- | --- |
| Trời | `troi.png` | không |
| Cảnh xa | `canh-xa.png` | không |
| Đất bất hoại | `nen-cung.png` | có, bất hoại |
| Đất khoét được | `dat.png` | có |
| Trang trí | `trang-tri.png` | không |
| Mây gần | `may-gan.png` | không, vẽ trước nhân vật |
| Viền hố | `vien-ho*.png` | không |

Va chạm là `lop/terrain.json` (khóa `fore` khoét được, `dead` bất hoại), sinh bởi `out/cong-cu/alpha_to_terrain.py`.
Điểm đứng: tàu (200; 610) và (1240; 610), đền (200; 470) và (1240; 470).

## 3. Luật trong cảnh nháp

`MatchRules` hiện chỉ giữ một `Rect2` đáy sân bất hoại (`Maps.floor_bounds`), chưa biết cả lớp `dead`. Không sửa
`battle/match_rules.gd`. Làm như sau:
- Viết lớp con trong `out/cong-b/` kế thừa `res://battle/match_rules.gd`. Lớp con giữ danh sách `Rect2` bất hoại và chép
  lại `_cut_platform` với **một thay đổi duy nhất**: `Rect2` thuộc lớp bất hoại luôn được giữ nguyên. Còn lại giữ đúng
  từng dòng của bản gốc.
- Ghi rõ trong `GHI-CHU-INGAME.md` dòng đã đổi. Đây là việc luật cần làm khi tích hợp.
- Dùng một `map_id` có sẵn chỉ để khởi tạo; gán `terrain` từ `terrain.json`. Đặt điểm đứng, hướng mặt như
  `out/wind-temple/a/do-luot.gd` hàm `_fresh`.
- Vũ khí, gió, thể lực, sát thương: giữ luật hiện hành (D4). Không thêm luật riêng cho sân.

## 4. Vẽ sân và khoét hố trên ảnh (D2)

Một cảnh nháp `out/cong-b/san_nhap.tscn` + script, nhận tham số là thư mục `lop/` của một sân.

**Vẽ lớp:**
- Thứ tự: trời, cảnh xa, đất bất hoại, đất khoét được, trang trí, nhân vật, đạn, mây gần.
- Parallax theo độ dịch camera, dùng tỉ lệ đề xuất trong `GHI-CHU.md` cổng A của từng sân.
  - Tàu: trời 0,06, cảnh xa 0,20, mây gần 1,15.
  - Đền: trời 0,10, cảnh xa 0,30, mây gần 1,12.
  - Đất, trang trí, nhân vật cuộn 1,00.
- Camera cuộn như trận: theo người đang bắn, theo đạn, khung 1440 × 810 thu vào cửa sổ.
- Nhân vật là rig trận thật (`equipment/battle_avatar.gd`), cùng bộ đồ như `chup-nhan-vat.gd`.

**Khoét hố:**
- Giữ `dat.png` dạng `Image` trong bộ nhớ, vẽ bằng một `ImageTexture`.
- Mỗi sự kiện `blast` có `crater > 0`:
  - xóa pixel trong đúng hình hố của luật: tròn bán kính `crater`, hoặc thang với `crater_depth` (miệng, đáy, độ nâng
    như `_cut_platform`);
  - dán viền hố đúng chất liệu: tàu dùng một viền; đền dùng `vien-ho-da.png` cho đá, `vien-ho-go.png` cho cột cổng;
  - giữ dải mép mềm alpha ≤ 100 quanh mép hố, như mép ảnh cổng A.
- Chỉ cập nhật vùng chữ nhật bị đổi, một lần mỗi vụ nổ. Không tải lại cả texture.
- `nen-cung.png` không bao giờ bị xóa pixel.
- Ảnh và luật phải khớp nhau. Sau mỗi vụ nổ, so alpha > 100 của ảnh còn lại với `Rect2` của luật theo cột 4 px. Lệch
  ≤ 1 cột 4 px ở mọi hố. Ghi số cột lệch lớn nhất.

**Minimap** 144 × 81 như HUD hiện tại: vẽ từ alpha ảnh đất và đất bất hoại, cập nhật hố sau mỗi vụ nổ.

## 5. Kịch bản kiểm, mỗi sân

Chạy bằng script, tất định (gió và lực đặt sẵn, không ngẫu nhiên). Mỗi sân một kịch bản sáu phát, hai phía luân phiên:

| Sân | Sáu phát cần có |
| --- | --- |
| Tàu | trúng đối thủ trực tiếp; chạm vòm kính và dốc toa giữa; hố ở sàn nối gần khe; một hố thang (Lu Gạch) trên nóc toa; hai hố liền ở sàn nối dưới chân một người để người đó **rơi khỏi sân** |
| Đền | trúng đối thủ trực tiếp; chạm mái và xà cổng; hai hố ở chân cột cổng phải; một hố thang trên bậc thang; hai hố chồng trên cầu dưới chân một người để người đó **rơi khỏi sân** |

Phát nào không đạt mục tiêu bằng một bộ góc và lực tìm được thì ghi rõ và dùng phát gần nhất, không sửa luật.

## 6. Trình (`codex/b/` mỗi sân)

Chụp trên màn hình ảo, không mở cửa sổ desktop.

| Tệp | Nội dung |
| --- | --- |
| `01-dau-tran-960.png`, `01-dau-tran-640.png` | Đầu trận, camera ở P1 và ở P2 (bốn ảnh, hoặc ghép hai ô một tờ) |
| `02-giua-tran-960.png`, `02-giua-tran-640.png` | Sau sáu phát: các hố có viền đúng chất liệu, minimap có hố |
| `03-roi.png` | Khung ngay trước và sau khi người rơi khỏi sân |
| `04-khop-luat.png` | Ảnh đất sau sáu phát, chồng mép trên các `Rect2` của luật; tô đỏ cột lệch |
| `05-ban-p1.gif`, `05-ban-p2.gif` | Một lượt bắn mỗi phía: ngắm, bay, nổ, khoét, cập nhật minimap. ≤ 4 MB mỗi GIF |
| `06-parallax.gif` | Camera lia từ P1 sang P2 để thấy ba tốc độ cuộn |
| `bench.json` | Số đo mục 7 |
| `GHI-CHU-INGAME.md` | Mục 8 |

Nhãn và số vẽ bằng script. Nén PNG bằng `tools/compress_images.py` trước khi trình. GIF giữ ≤ 4 MB bằng số khung và bảng màu.

## 7. Bench

Chạy headless như `sd09_ddtank_bench.gd`, mỗi sân, ghi trung bình và lớn nhất:
- ms mỗi px đi bộ (`move_active`);
- ms mỗi nhịp đạn nặng nhất;
- ms mỗi lần khoét: phần luật và phần ảnh (xóa pixel, dán viền, cập nhật texture) đo riêng;
- ms tìm góc admin, nếu bench có sẵn;
- ms một khung vẽ cả sân có parallax ở 1440 × 810, đo trên máy dev (không headless). Nếu không đo được trên màn hình
  ảo thì ghi rõ cách đã đo.

Ngưỡng: nhịp đạn nặng nhất < 2 ms, một khung vẽ < 4 ms. Ghi mốc so là Cầu Vồng chạy cùng bench.

## 8. `GHI-CHU-INGAME.md`

- Lệch so với cổng A, nếu có.
- Bảng số đo mục 4 (cột lệch) và mục 7.
- Danh sách phát trong kịch bản: góc, lực, gió, kết quả.
- Việc khi tích hợp, theo `BRIEF.md` mục 7, ghi cụ thể theo những gì cổng B học được:
  - luật cần biết lớp bất hoại;
  - nạp `terrain.json` hay đọc thẳng alpha;
  - cách giữ ảnh và luật khớp khi chơi mạng sau này;
  - tệp nào sẽ vào `art/maps/<map-id>/`.
- Lệnh dựng lại từ gốc repo.

## 9. Nghiệm thu

- Hai sân chạy trong cảnh nháp với luật thật; đất bất hoại không bao giờ mất.
- Ảnh và luật lệch ≤ 1 cột 4 px sau sáu phát.
- Có đủ ca rơi khỏi sân mỗi sân; người rơi thua (rơi khỏi sân là thua, như `_settle`).
- Hố có viền đúng chất liệu, mép không răng cưa; minimap đúng hố.
- Đọc rõ ở 640 × 360.
- Nhịp đạn < 2 ms, khung vẽ < 4 ms.

## 10. Ràng buộc

- Không sửa ngoài `captures/2026-12-11/sd-09-map-goc/out/`. Không đổi luật, vũ khí, thể lực, gió.
- Không dùng ảnh hay tài nguyên của game khác.
- Không commit. Dừng khi xong cả hai sân.
