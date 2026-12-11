# Brief: hai sân gốc Đoàn Tàu Mây và Đền Đỉnh Gió (SD-09)

Người dùng muốn thêm hai sân 1v1 mới: một sân đoàn tàu và một sân đền trên núi. Cả hai phải là
**thiết kế gốc của Skyline Duel**. Không chép bố cục, mặt nạ địa hình, ảnh hay tên của map game
khác (DDTank41 1026 "Xe lửa", "Olympus", Gunny). Chỉ học cơ chế chung của thể loại: bậc leo,
hố khoét, khe rơi, đối xứng cho công bằng. Khi hai sân xong, người dùng sẽ quyết định thay sân
nào. Tới lúc đó **giữ nguyên Bến Mây**, Mái nhà và Cầu Vồng.

Đợt này **chưa tích hợp**: không sửa `art/`, `battle/`, `ui/`, `tests/`. Mọi kết quả ghi vào
`captures/2026-12-11/sd-09-map-goc/out/`.

**Làm từng sân, qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: đủ các tờ ở mục 4. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A của sân đó đã duyệt.

Thứ tự: Đoàn Tàu Mây, rồi Đền Đỉnh Gió. Đền Đỉnh Gió bắt đầu cổng A khi Đoàn Tàu Mây đã qua cổng A.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt) và `docs/workflow/brief-tai-san-hinh.md`
- `docs/design/characters-and-arena.md` (mục Bến Mây là mẫu mô tả sân)
- `docs/plan/sd-09-terrain-interface.md`, nhất là mục "Đo map DDTank41 trên `Rect2`": bậc leo
  7 px, chi phí bò, kết quả đo hiệu năng
- `docs/rules/architecture.md` (địa hình phá được, luật rơi) và `docs/rules/ballistics.md`
- `battle/duel_map.gd`: hình học các sân, `floor_bounds`, `floor_breakable`, `spawn`.
  Cầu Vồng dựng dốc bằng cột 4 px.
- `battle/rainbow_art.gd`, `rainbow.gdshader`: cách vẽ sân hiện tại (va chạm và tranh tách
  riêng). Sân mới **không** làm theo cách này, xem D2.
- Cách hai game tham chiếu dùng một ảnh cho cả hình và va chạm (chỉ học cơ chế):
  DDTank41 `7fcb552` `Game.Logic/Phy/Maps/Tile.cs` (alpha > 100 là đất),
  `Source Flash/src/phy/maps/Tile.as` `Dig` (xóa pixel khi khoét);
  gunny-online `65a65c7` `docs/MAP-SCALE.md` (alpha ảnh land là mask, chỉ dựng lại lát bẩn).
- `battle/match_rules.gd`: `MAX_CLIMB` 7, `WIDTH` lấy từ `Maps.WIDTH`, rơi khỏi đáy
- `tools/captures/sd09_big_field.sh`, `sd09_ddtank_bench.gd`, `sd09_crater_walk.gd`: dựng bản
  sao luật cho sân thử, đo đi bộ, đạn, khoét. Dùng các script này để đo sân mới.
- `docs/workflow/screen-capture.md` (chụp trên màn hình ảo)

## 2. Hai sân

| Mục | Đoàn Tàu Mây | Đền Đỉnh Gió |
| --- | --- | --- |
| `Maps.Id` dự kiến | `SKYTRAIN` | `WIND_TEMPLE` |
| Ý tưởng | Đoàn tàu hơi nước nhỏ chạy trên cầu cạn bằng mây, xuyên qua tầng trời Skyline. Người chơi đứng trên nóc toa. Nền trời và mây trôi ngang để gợi tàu đang chạy, còn địa hình va chạm đứng yên. | Ngôi đền gió trên hai mỏm núi nổi, nối bằng bậc thang đá và một cổng vòm. Cột đá và chuông gió làm vật chắn. Thung lũng mây ở giữa. |
| Lối chơi muốn có | Sân dài, nhiều tầng thấp. Đi bộ có ý nghĩa vì nóc toa cao thấp khác nhau. Khe nối toa là chỗ hiểm: hố khoét gần khe có thể đẩy người rơi. | Sân dọc hơn: bắn vòng cao qua cổng vòm, hoặc bắn thẳng khi đối thủ xuống bậc thấp. Cột đá khoét dần mở đường bắn. |
| Bố cục bắt buộc | 4 hoặc 5 khối toa (đầu máy và toa cuối tính là khối). Nóc toa lệch nhau 0–42 px, nối bằng dốc hoặc bậc ≤7 px (cột 4 px như Cầu Vồng). Khe nối toa rộng 20–36 px. Bên dưới là cầu cạn mây bất hoại hoặc hư không, xem quyết định D3. | Hai mỏm cao ở hai bên. Bậc thang mỗi bậc ≤7 px xuống sàn đền ở giữa. Cổng vòm hoặc tháp chuông giữa sân chắn đường bắn thẳng, khoét được. |
| Công bằng | Đầu máy và toa cuối có hình khác nhau nhưng **chức năng đối xứng**: hai điểm đứng có cùng độ cao, cùng khoảng cách tới vật chắn giữa và cùng bộ góc trúng ở gió 0. | Đối xứng gương về địa hình. Trang trí được phép lệch. |
| Phần khoét được và bất hoại | Nóc và thân toa khoét được (ảnh `dat.png`). Đáy cầu cạn mây bất hoại (ảnh `nen-cung.png`). Khe nối toa thông xuống hư không. | Đá đền, cột, cổng vòm khoét được (`dat.png`). Chân núi bất hoại (`nen-cung.png`). |
| Tránh trùng | Không dựa trên mặt nạ hay bố cục 1026. Cổng A trình một tờ đặt mặt nạ va chạm mới cạnh `captures/2026-12-11/ddtank-map-thu/1026-1x-mask.png` cùng tỉ lệ để người dùng thấy hai bố cục khác nhau. Tờ này chỉ để kiểm, không dùng tham chiếu khi vẽ. | Không dựa theo map Olympus hay bất kỳ map Gunny/DDTank nào. Không có tờ so vì repo không có mặt nạ Olympus. |

## 3. Quyết định đã chốt (2026-12-11)

| Mã | Chốt |
| --- | --- |
| D1 · Cỡ sân | **1440 × 810** như các sân hiện có (`Maps.WIDTH`, `HEIGHT`). Không tách cỡ theo sân. |
| D2 · Cách vẽ | **Ảnh đất PNG có alpha là nguồn duy nhất cho cả hình và va chạm.** Mỗi sân có hai ảnh cỡ 1440 × 810: `dat.png` (khoét được) và `nen-cung.png` (bất hoại, có thể trống). Pixel có alpha > 100 là đất. Một công cụ chuyển alpha sang cột `Rect2` 4 px cho luật hiện tại; khi làm T1 của SD-09 thì đọc thẳng mặt nạ từ ảnh. Khoét hố xóa pixel trên chính ảnh (`Image` của Godot, cập nhật vùng texture một lần mỗi vụ nổ), nhận mọi hình hố. Trời, mây trôi, trang trí là các lớp PNG riêng phía sau, không có va chạm. |
| D3 · Đáy sân | Tàu: rơi xuống khe nối toa ra khỏi đáy là thua (luật G7 như Bến Mây), đáy cầu cạn bất hoại. Đền: chân núi bất hoại. |
| D4 · Gió | Giữ gió và luật hiện hành, không thêm cơ chế riêng cho sân. |

### Công cụ ảnh → va chạm (làm ở cổng A, `out/cong-cu/`)

`alpha_to_terrain.py <dat.png> [--hard nen-cung.png] --out terrain.json [--preview kiem.png]`:
- Ngưỡng alpha > 100. Cắt ảnh thành cột 4 px; mỗi đoạn đất liền trong một cột thành một `Rect2`
  (một cột có thể có nhiều đoạn, ví dụ mái vòm có khoảng trống bên dưới). Ghi cờ khoét được hoặc
  bất hoại cho từng `Rect2`.
- Làm sạch trước khi cắt: bỏ đảo đất nhỏ hơn 4 × 4 px và lỗ hổng nhỏ hơn 4 × 4 px do mép lem.
- Kiểm và báo lỗi: bậc giữa hai cột liền nhau > 7 px trên đường đi dự kiến (ngoài chỗ có ý chặn
  khai báo trong `chan.json`), khe hẹp hơn 20 px, đảo đất trôi nổi không nối với mặt nào.
- Xuất `terrain.json` (danh sách `Rect2` và cờ) và ảnh kiểm tô màu theo loại cùng chỗ lỗi.
- Script đọc ảnh tất định: cùng ảnh cho cùng kết quả, thứ tự `Rect2` từ trái sang phải, trên xuống dưới.
Công cụ chỉ đọc ảnh của Skyline Duel. Khi tích hợp, Claude chuyển nó vào `tools/`.

## 4. Cổng A · Concept (`out/<map-id>/a/`)

Mỗi sân trình các tờ sau. Nhãn, thước, tọa độ và quỹ đạo vẽ đè bằng script (PIL hoặc Godot),
không để AI vẽ chữ số.

1. **`01-anh-dat.png` · Ảnh đất.** `dat.png` và `nen-cung.png` cỡ 1440 × 810 theo
   [khóa phong cách](../../../docs/skills/skyline-equipment-art/prompts/style-lock.md)
   (chibi, viền rõ, màu pastel như Cầu Vồng và Bến Mây), ghép trên lớp trời và mây. Có hai nhân vật
   mẫu đứng đúng điểm đứng, đúng cỡ (thân rộng 28 px). Ảnh AI phải làm sạch alpha (mép cứng,
   không bán trong suốt lem ra ngoài viền) trước khi đưa vào công cụ.
2. **`02-va-cham.png` · Va chạm sinh từ ảnh.** Ảnh kiểm của `alpha_to_terrain.py`: cột tô màu
   theo loại (khoét được, bất hoại), khe rơi, tọa độ điểm đứng, độ cao từng mặt, bậc lớn nhất, bề
   rộng khe. Nhãn và số vẽ bằng script.
3. **`03-loi.png` · Báo lỗi công cụ.** Danh sách bậc > 7 px, khe hẹp, đảo trôi. Phải bằng 0 ngoài
   chỗ có ý chặn ghi trong `chan.json`. Ghi số `Rect2` sinh ra.
4. **`04-co-choi.png` · Cỡ chơi.** Khung camera 960 × 540 và 640 × 360 ở hai điểm đứng và ở giữa
   sân, cùng minimap. Kiểm khe nối, bậc và cột chắn còn đọc được ở 640 × 360.
5. **`05-luot-ban.png` · Đo lối chơi** bằng `MatchRules` thật (bản sao luật theo
   `sd09_big_field.sh`), gió 0 và gió mạnh nhất hai chiều:
   - Từ mỗi điểm đứng: một cặp góc/lực trúng trực tiếp, một cặp chạm vật chắn giữa, một cặp
     thiếu lực rơi xuống khe hoặc bậc. Hai phía phải cho kết quả như nhau (sai lệch lực ≤2%).
   - Đường đi bộ từ điểm đứng tới giữa sân với `MAX_CLIMB` 7: không kẹt ngoài chủ ý, thể lực
     tiêu hao ghi bằng số.
   - Ba ca khoét: hố r28 cạnh khe nối (tàu) hoặc chân cột (đền), xem người có rơi đúng luật
     D3 không.
6. **`06-the-sanh.png` · Ảnh xem trước cho sảnh chọn sân**, đúng khung nút chọn sân trong
   `ui/hub.gd` (cạnh Cầu Vồng, Bến Mây, Mái nhà).
7. **`07-so-1026.png`** (chỉ Đoàn Tàu Mây): mặt nạ mới cạnh mặt nạ 1026, cùng tỉ lệ, như mục 2.

Ghi prompt ảnh vào `out/PROMPTS.md`. Đề xuất ba hướng bố cục thô (phác khối, chưa tô) cho mỗi sân
trước khi vẽ ảnh đất hoàn chỉnh, để người dùng chọn hướng sớm. Ghi số đo vào `out/<map-id>/a/GHI-CHU.md`. Trình xong thì
**dừng**, liệt kê điểm người dùng cần chọn.

## 5. Cổng B · Bản nháp ingame (`out/<map-id>/b/`)

Chỉ làm khi cổng A của sân đó đã duyệt. Vẫn không ghi vào `art/`, `battle/`, `ui/`.

- Tách lớp nền trong suốt từ concept đã duyệt (trời, mây xa, mây gần, vật trang trí). Lớp đất
  là chính `dat.png` và `nen-cung.png` đã duyệt, va chạm là `terrain.json` sinh từ hai ảnh đó.
- Khoét hố trên ảnh: xóa pixel `dat.png` theo đúng hình hố của luật (tròn, thang Lu Gạch), cập nhật
  vùng texture. Sau 6 hố, so ảnh đất còn lại với `Rect2` còn lại của luật: lệch ≤1 cột 4 px.
- Cảnh preview tạm trong `captures/` nạp bản sao luật với địa hình mới. Chụp Godot 960 × 540
  và 640 × 360 trên màn hình ảo: đầu trận hai phía, giữa trận sau 6 hố, một ca rơi, minimap.
- GIF một lượt bắn mỗi phía (như GIF Phi Tiêu: `preview/gif.gd` mô phỏng bằng `MatchRules`).
- Chạy lại `sd09_ddtank_bench.gd` trên sân mới: ms mỗi px đi, mỗi nhịp đạn, mỗi lần khoét
  (luật và ảnh tính riêng), tìm góc admin. Ghi cả thời gian vẽ khung có parallax.
- `GHI-CHU-INGAME.md`: lệch so với concept, số đo, việc cần làm khi tích hợp (mục 7).

Trình xong thì **dừng** chờ duyệt.

## 6. Nghiệm thu

Một sân đạt khi:
- Bố cục khác hẳn map tham chiếu của game khác.
- Va chạm sinh hoàn toàn từ `dat.png` và `nen-cung.png`, không sửa tay `terrain.json`. Công cụ báo
  0 lỗi ngoài chỗ chặn có ý. Chạy lại công cụ trên cùng ảnh cho cùng `terrain.json`.
- Sau khoét, ảnh đất và `Rect2` của luật lệch ≤1 cột 4 px.
- Hai điểm đứng công bằng: cùng bộ góc trúng ở gió 0, sai lệch lực ≤2%.
- Đi bộ hết sân với `MAX_CLIMB` 7, chỗ chặn chỉ có ở nơi thiết kế có ý chặn.
- Khe, bậc, vật chắn đọc được ở 640 × 360. Minimap báo đúng hố.
- Luật đáy theo D3 đúng trong ba ca khoét.
- Nhịp đạn nặng nhất dưới 2 ms. Một khung vẽ cả sân dưới 4 ms trên máy dev.

## 7. Khi tích hợp (Claude làm sau cổng B, không thuộc brief này)

`tools/alpha_to_terrain.py`, ảnh vào `art/maps/<map-id>/`, `duel_map.gd` (thêm `Id`, `terrain`
nạp từ `terrain.json`, `floor_bounds`, `floor_breakable`, `spawn`), cảnh vẽ sân trong `battle/`
(khoét ảnh theo sự kiện `blast`), `arena.gd` (bật cảnh, camera), `ui/hub.gd` (nút chọn sân), `match_rules.gd`
nếu có luật riêng theo sân, test `ui_smoke` và `match_rules_items`, tài liệu
`characters-and-arena.md`. Người dùng quyết định thay sân nào sau khi hai sân xong.

## 8. Ràng buộc

- Không chép hình, bố cục, tên riêng, hiệu ứng hay âm thanh của game khác. Không dùng
  `tools/ddtank_map.py` hay mặt nạ DDTank để tạo địa hình sân mới; chỉ dùng để đo và so (tờ 7).
- Không commit. Không đổi luật trận, vũ khí, thể lực.
- Không xóa hay sửa Bến Mây, Mái nhà, Cầu Vồng.
