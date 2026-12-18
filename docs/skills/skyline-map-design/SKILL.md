---
name: skyline-map-design
description: Thiết kế, vẽ, rà hoặc tích hợp sân đấu (map) Skyline Duel theo quy chuẩn đúc rút từ SD-09 (Đoàn Tàu Mây, Đền Đỉnh Gió). Dùng khi người dùng nói "làm map …", "thêm sân …", "vẽ lại sân …", "review map Codex", "brief map cho Codex", kể cả khi chỉ nói ngắn.
---

# Thiết kế sân đấu Skyline Duel

Skill này là **bộ quy chuẩn** làm sân. Mỗi quy tắc đều đến từ một việc đã làm và đã đo trong SD-09. Không thêm quy
tắc theo cảm tính: quy tắc mới chỉ vào đây khi có lỗi thật hoặc số đo thật làm căn cứ (mục 9).

Hồ sơ gốc: [brief hai sân](../../../captures/2026-12-11/sd-09-map-goc/BRIEF.md), brief Codex
[tàu](../../../captures/2026-12-11/sd-09-map-goc/BRIEF-CODEX-TAU.md),
[đền](../../../captures/2026-12-11/sd-09-map-goc/BRIEF-CODEX-DEN.md),
[cổng B](../../../captures/2026-12-11/sd-09-map-goc/BRIEF-CODEX-CONG-B.md). Luật trận:
`battle/match_rules.gd`, [luật trận](../../rules/README.md).

## 1. Nguyên tắc không đổi

1. **Sân là thiết kế gốc.** Không chép bố cục, mặt nạ địa hình, ảnh, kiến trúc, tên của map game khác (DDTank, Gunny).
   Chỉ học cơ chế chung (bậc leo, hố khoét, khe rơi, đối xứng) và mức hoàn thiện. Không mở ảnh map game khác làm tham
   chiếu vẽ. Tờ so mặt nạ chỉ để chứng minh bố cục khác.
2. **Ảnh đất là nguồn duy nhất của hình và va chạm** (D2). Không sửa tay `terrain.json`.
3. **Claude dựng khối và đo; Codex vẽ tranh.** Claude không vẽ tranh thành phẩm bằng code: người dùng đã chê bản tô
   bằng code là "vẽ nhanh bừa". Script chỉ dùng để phác khối, tách nền, làm sạch alpha, đo và dựng tờ.
4. **Hai cổng duyệt**, dừng ở mỗi cổng (mục 5, 6). Không tự duyệt.
5. **Giữ luật hiện hành** (D4): gió, thể lực, vũ khí không đổi theo sân.

## 2. Hằng số và cơ chế đã đo

| Mục | Giá trị | Nguồn |
| --- | --- | --- |
| Cỡ sân | 1440 × 810 (D1), `Maps.WIDTH`, `HEIGHT` | `battle/duel_map.gd` |
| Ngưỡng đất | pixel alpha > 100 là đất | `alpha_to_terrain.py` |
| Cột va chạm | `Rect2` rộng 4 px; một hàng của cột là đất khi ≥ 2 trong 4 pixel là đất | `alpha_to_terrain.py` |
| Leo bậc | `MAX_CLIMB` 7 px giữa hai cột 4 px liền nhau. Dốc 45° (4 px lên mỗi cột) leo được | `match_rules.gd` |
| Nhân vật | thân 28 × 42; khoảng trống chui qua phải cao > 42. Chân đứng trên đất dưới tâm ±2 px; khe không đáy hẹp hơn 28 px thì cả thân bắc qua | `FIGHTER_SIZE`, `FOOT_HALF_WIDTH` |
| Thể lực | 240 mỗi lượt, 1 thể lực mỗi px đi | `MAX_STAMINA`, `MOVE_STAMINA_PER_UNIT` |
| Gió | ±4.0 | `match_rules.gd` |
| Hố thường | tròn r28: khoét sâu 28 px dưới điểm nổ | `_cut_platform` |
| Hố thang (Lu Gạch) | miệng 56, đáy 42, sâu 24 | `TRAPEZOID_FLOOR`, `TRAPEZOID_RISE` |
| Rơi | rơi khỏi đáy sân là thua | `_settle` |
| Khe nhỏ nhất | 20 px (hẹp hơn thì công cụ báo lỗi) | `alpha_to_terrain.py` |

**Độ dày sàn quyết định số hố làm rơi** (đã đo bằng `MatchRules`):

| Độ dày sàn trên hư không | Kết quả |
| --- | --- |
| 16 px | một hố r28 ngay dưới chân làm rơi |
| 32 px | một hố còn 4 px; hai hố chồng mới rơi |
| ≥ 40 px, hoặc khối dày như thân toa 90 px | một hố r28 không làm rơi |

Hố r28 đặt tâm đúng mép khe không làm rơi người đứng sát mép (còn một cột đỡ); hai hố liền nhau thì rơi.

**Mốc lực tham chiếu** của hai sân SD-09 ở góc 45°: 48% gió 0, 44% gió xuôi 4, 52% gió ngược 4. Sân mới lệch xa mốc
này thì ghi lý do.

## 3. Bố cục (cổng A, bước 1: Claude dựng khối)

Quy chuẩn:
- **Công bằng:** đối xứng gương về hình khối (dựng nửa trái rồi lật gương alpha), hoặc đối xứng chức năng. Hai điểm
  đứng cùng độ cao, cùng bộ góc trúng; lệch lực hai phía ≤ 2% ở mọi góc 15–80°, gió 0 và ±4.
- **Điểm đứng** quen dùng: x 200 và 1240. Sau lưng mỗi điểm đứng có một vật chặn (ống khói, cột đá) để người không đi
  ra mép sân.
- **Vật chắn giữa** buộc bắn vòng (vòm kính, cổng đền). Vật chắn chặn đi bộ có ý thì khai báo khoảng x trong
  `chan.json`; mép mái, mép xà phải nằm trong khoảng này (lỗi đã gặp: mái cổng rộng hơn khoảng chặn 4 px).
- **Chỗ hiểm** là sàn mỏng trên hư không (sàn nối toa 16 px, cầu đá 32 px). Đất bất hoại không được lấn xuống dưới chỗ
  hiểm, khe phải thông xuống đáy ảnh.
- **Đi bộ** từ điểm đứng tới giữa sân tốn khoảng 1,8–2 lượt thể lực; chỗ chặn chỉ ở nơi có ý.
- Đất bất hoại (`nen-cung.png`) không được tràn qua khe (lỗi đã gặp: mây tròn lấn khe làm khe còn 16 px).
- **Đường cong mềm** (dây, cầu võng, sườn): một đường có đạo hàm liên tục, không ghép đoạn làm trơn riêng. Độ dốc chỉ đổi dấu ở chỗ có ý; chênh độ dốc giữa hai cột 4 px liền nhau ≤ 0,15 (lỗi đã gặp: dây ghép smoothstep có 5 chỗ phẳng mỗi nhịp, bị chê thô cứng).

Các bước:
1. Script `dung-bo-cuc.py` vẽ `dat.png`, `nen-cung.png`, `chan.json`, `bo-cuc.json` (điểm đứng, khe, mốc).
   Mẫu: `captures/2026-12-11/sd-09-map-goc/out/skytrain/a/dung-bo-cuc.py` (ba hướng),
   `out/wind-temple/a/dung-bo-cuc.py` (một hướng, lật gương).
2. `alpha_to_terrain.py dat.png --hard nen-cung.png --block chan.json --spawn 200,1240 --out terrain.json --preview kiem.png`
   phải báo **0 lỗi**.
3. `do-luot.gd` (chạy headless từ gốc repo) đo góc trúng, lực, đi bộ, ba–bốn ca khoét ở chỗ hiểm. Mẫu đền có thêm ca
   "khoét rồi đi bộ".
4. `dung-to.py` dựng `tong-quan.png`. Trình người dùng chọn hướng và các điểm mở (chặn đi bộ, độ dày sàn).

## 4. Tranh (cổng A, bước 2: Codex vẽ)

Brief Codex chép khuôn [BRIEF-CODEX-TAU.md](../../../captures/2026-12-11/sd-09-map-goc/BRIEF-CODEX-TAU.md): đọc trước,
đầu vào, mô tả từng phần, bảng lớp, bảng hình học có sai số, tờ trình, cổng B, nghiệm thu, ràng buộc, prompt mẫu.

**Lớp** (thứ tự vẽ từ sau ra trước):

| Lớp | Tệp | Va chạm |
| --- | --- | --- |
| Trời | `troi.png` | không |
| Cảnh xa | `canh-xa.png` | không |
| Đất bất hoại | `nen-cung.png` | có |
| Đất khoét được | `dat.png` | có |
| Trang trí | `trang-tri.png` | không |
| (nhân vật, đạn) | | |
| Mây gần | `may-gan.png` | không |
| Viền hố | `vien-ho*.png`, một bản mỗi chất liệu | không |

Tỉ lệ cuộn đã duyệt: trời 0,06–0,10, cảnh xa 0,20–0,30, đất và trang trí 1,00, mây gần 1,12–1,15.

**Quy chuẩn tranh** (mỗi dòng là một lỗi đã gặp):
- **Tranh quyết định đường viền, khối chỉ là khuôn đăng ký.** Không cắt tranh bằng mặt nạ bản phác. Brief phải có
  bảng biên độ cho từng phần: mặt đi được ±2, bậc 0 lỗi, sàn mỏng dày ±2, sườn và đáy tự do trong vùng cho phép, vật
  chắn ±4. Dấu hiệu sai: mặt nạ mới trùng bản phác 0 pixel.
- **Mép mềm:** pixel đất giữ alpha > 100; thêm dải 1–2 px alpha 1–100 màu lấy từ pixel đất kề bên để khử răng cưa mà
  không đổi va chạm. Không viền xanh nền tách.
- **Mặt đi được** có dải sáng ở mép trên. Chi tiết nhô trên mặt đi không quá 3 px; cao hơn thì đưa sang trang trí.
- **Dốc hoặc bậc phải đọc là lối đi** (bậc ván, tay vịn), không giống mái nhà.
- **Đất bất hoại khác hẳn đất khoét được** về màu và chất liệu (mây đặc, đá xanh có vân sáng).
- **Đầu khối tự nhiên:** mây có đầu tròn, núi có sườn lởm chởm, không cắt phẳng.
- **Không gây hiểu nhầm:** cửa sổ không có ánh giống lửa; vết nứt không giống dòng nham thạch.
- **Không lặp hoa văn** như đóng dấu; chất liệu chính là vân, nứt, bóng khối.
- **Cảm giác sân sống:** cảnh xa có chiều sâu, khói hoặc gió, mây gần thấy rõ nhưng không che quá nửa đất bất hoại.
- Nhân vật ghép bằng rig trận thật (`chup-nhan-vat.gd`), không để AI vẽ. Rig hiện vẽ đầu và thân trên, P2 có tư thế
  như nằm: đó là rig, không phải lỗi sân.
- Không chữ, logo, nhân vật trong ảnh lớp. Sinh lớn rồi thu nhỏ; không chi tiết < 2 px.

**Tờ trình cổng A** (`codex/a/`): `00-concept`, `01-so-phac` (bảng số lệch), `01-lan-N-va-lan-M` khi làm lại, tờ phóng
3× ở chỗ đã sửa, `02-lop` (thử hố), `02-va-cham`, `03-loi`, `04-co-choi` (960 × 540, 640 × 360, minimap 144 × 81),
`05-luot-ban`, `06-the-sanh` (296 × 150), `GHI-CHU.md`, `PROMPTS.md`.

## 5. Rà bản Codex (Claude làm trước khi người dùng duyệt)

Tự đo, không tin báo cáo:
1. Chạy lại `alpha_to_terrain.py` trên `lop/dat.png` và `lop/nen-cung.png`: 0 lỗi, kết quả trùng `lop/terrain.json`.
2. Khe, điểm đứng, mặt đi được trong sai số; `chan.json` không đổi.
3. So mặt nạ với bản phác: số pixel lệch **> 0** (tranh dẫn đường viền) và trong biên độ.
4. Lật gương alpha nếu sân đối xứng gương: lệch 0 pixel.
5. Đếm alpha: có dải 1–100; không có pixel bán trong suốt màu nền tách.
6. Đọc `lop/do-luot.json`: lệch lực ≤ 2%, cùng bộ góc hai phía, đi bộ và các ca khoét đúng bố cục.
7. Xem `00-concept`, tờ phóng, `04-co-choi` ở 640 × 360 theo các dòng quy chuẩn tranh mục 4.
8. Khi chưa đạt: ghi `codex/a/GOP-Y[-N].md` gồm "Giữ nguyên", "Cần sửa" (mỗi mục có cách đo đạt), "Trình lại", rồi dừng.

## 6. Cổng B · bản nháp ingame

Chép khuôn [BRIEF-CODEX-CONG-B.md](../../../captures/2026-12-11/sd-09-map-goc/BRIEF-CODEX-CONG-B.md):
- Luật chưa biết lớp bất hoại: lớp con trong `captures/` chép `_cut_platform`, chỉ thêm điều kiện giữ `Rect2` bất hoại.
- Khoét hố trên `Image` của `dat.png`, đúng hình hố của luật, dán viền đúng chất liệu, cập nhật vùng texture một lần mỗi
  vụ nổ. Ảnh và `Rect2` lệch ≤ 1 cột 4 px.
- Kịch bản sáu phát tất định, có ca rơi khỏi sân. Chụp 960 × 540 và 640 × 360 trên màn hình ảo, GIF mỗi phía, GIF lia
  camera.
- Bench: nhịp đạn nặng nhất < 2 ms. Khung vẽ cả sân: CPU < 4 ms. Nếu máy đo dựng hình bằng phần mềm (llvmpipe), GPU
  chỉ so tỉ lệ với một sân đã đo cùng máy: Cầu Vồng đã lưu trữ (`art/archive/map-cu/`), nên lấy Đền Đỉnh Gió làm mốc từ 2026-12-14; đo lại trên GPU thật khi tích hợp.
- Có một hố Lu Gạch trên bậc hoặc dốc. Phóng to ×4 mép hố: không sọc kéo dọc, không mẩu đất lơ lửng sau khoét.

## 7. Tích hợp (Claude, sau cổng B)

Khung sân ảnh đã có từ SD-09 (Đoàn Tàu Mây, Đền Đỉnh Gió). Thêm một sân mới:
1. Ảnh và `terrain.json` (sinh bằng `tools/alpha_to_terrain.py`) vào `art/maps/<map-id>/`. Tạo bản hiển thị 2× cho
   đất, trang trí và viền hố: `tools/upscale_map_layers.py <lớp>.png <lớp>-2x.png --preset min` (viền `--preset mem`),
   cần venv có numpy, opencv-python-headless, pillow. Chạy `godot --headless --import`, bật `mipmaps/generate=true`
   trong `*-2x.png.import`, import lại; `tests/art_import.gd` kiểm. Ảnh 1440 giữ làm nguồn va chạm.
2. `battle/duel_map.gd`: thêm `Id` ở **cuối** enum, `IMAGE_MAP_DIRS`, `IMAGE_MAP_SPAWN`, nhánh `terrain` và `floor_bounds`.
3. `battle/image_map_art.gd`: hệ số cuộn trong `PARALLAX`, chất liệu viền trong `_rim`. Tạo `battle/<id>_art.gd`
   (đặt `map_id` trong `_init`) và `battle/<id>.tscn`; thêm nút cảnh vào `arena.tscn` và tên vào `MAP_NODES` của `arena.gd`.
4. `ui/hub.gd`: `ARENAS`, `PREVIEWS`, `NAMES`, `SHORT_NAMES`, `SUBTITLES`, `MAP_TIPS`, `MAP_ORDER`, `PREVIEW_LIFT` nếu mặt
   sân thấp hơn nhãn thẻ; `ui/room_state.gd` `MAP_COUNT`. Quá 6 sân thì hàng nút hai hàng không đủ: chạy `ui-flow`.
5. Kiểm: `match_rules_items`, `room_state`, `ui_smoke_battle`, kịch bản khớp ảnh và luật
   ([`tich-hop/kiem.gd`](../../../captures/2026-12-11/sd-09-map-goc/out/tich-hop/kiem.gd)), chụp trận và phòng
   ([`chup.gd`](../../../captures/2026-12-11/sd-09-map-goc/out/tich-hop/chup.gd),
   [`chup-phong.gd`](../../../captures/2026-12-11/sd-09-map-goc/out/tich-hop/chup-phong.gd)).
6. Hỏi người dùng sân nào thay hoặc lưu trữ. Cập nhật [Nhân vật và bản đồ](../../design/characters-and-arena.md).

Quy chuẩn độ nét ([báo cáo 2026-12-15](../../design/do-net-tran-dau-2026-12-15.md)):
- Ở 1080p mọi lớp trong trận có ít nhất 1 texel mỗi pixel màn hình. Đất, đất bất hoại, trang trí và viền hố vẽ từ bản
  2× ở `ART_SCALE` của `image_map_art.gd`; trời, cảnh xa, mây gần giữ 1× vì độ mềm cho chiều sâu.
- Mép alpha > 100 của bản 2× phải trùng ảnh 1440 dưới 1 đơn vị sân (tool kéo alpha quanh tâm 160/255 cho việc này).
- Sân mới hoặc vẽ lại: Codex giao đất và trang trí ở 2880 × 1620, ghép nhiều mảnh ImageGen, giữ ảnh nguồn trong
  `captures/.../nguon/` đến khi tích hợp. Khi có bản vẽ 2× thì bỏ bản phóng của tool.

Quy chuẩn khoét ảnh:
- Khoét ảnh chạy trên luồng phụ (`WorkerThreadPool`): luồng phụ không nạp resource, ảnh cần dùng giải nén sẵn ở
  `_reset_ground()`. Kịch bản kiểm gọi `finish_cuts()` trước khi đọc `_soil`.
- Pixel bị xoá chỉ hạ alpha, giữ màu; `Color.TRANSPARENT` (trắng) lan vệt sáng vào mép qua lọc và mipmap.
- Chỉ xoá trên ảnh pixel mép mềm (alpha ≤ 100) lơ lửng. Mẩu đất đặc còn lại sau khoét vẫn là đất trong luật: xoá nó
  trên ảnh sẽ thành đất vô hình.
- Viền dạng dải (strip atlas) trải theo toạ độ sân, không theo góc quanh tâm hố: theo góc bị kéo sọc dọc ở thành hố thang.
- Lớp mây gần chỉ vẽ trước nhân vật trong trận; ở thẻ xem trước phòng chờ phải nằm dưới nhãn.

Việc tồn: vệt gió 1 px trên trời tàu trông như vạch lỗi; vết nứt dọc sườn phải đền. Cần Codex vẽ lại lớp tương ứng.

## 8. Quy ước tệp

```
captures/<ngày>/<mã>-map-<tên>/
  BRIEF.md, BRIEF-CODEX-<SAN>.md, BRIEF-CODEX-CONG-B.md
  out/cong-cu/alpha_to_terrain.py
  out/<map-id>/a/          bố cục khối, do-luot.gd, GHI-CHU.md
  out/<map-id>/codex/a/    tranh cổng A, lop/, GOP-Y*.md
  out/<map-id>/codex/b/    bản nháp ingame
```

Commit file text (md, py, gd, json nhỏ). Không commit ảnh trong `captures/` và `do-luot.json` (~220 KB, dựng lại được).
Ảnh cần giữ đưa qua `tools/screenshots.py add`.

## 9. Cập nhật skill

Khi gặp vấn đề mới (người dùng chê, số đo sai, Codex làm lệch brief):
1. Ghi vào bảng dưới: ngày, sân, lỗi, nguyên nhân, quy tắc rút ra.
2. Sửa hoặc thêm đúng một dòng quy chuẩn ở mục liên quan. Quy tắc phải đo hoặc kiểm được.
3. Quy tắc cũ sai thì sửa tại chỗ, không để hai quy tắc mâu thuẫn.
4. Báo người dùng dòng đã đổi; commit cùng đợt việc gây ra nó.

| Ngày | Sân | Vấn đề | Nguyên nhân | Quy tắc rút ra |
| --- | --- | --- | --- | --- |
| 2026-12-11 | Tàu | Khe đo 16 px thay vì 24 | Mây tròn tràn qua thân toa | Đất bất hoại không tràn qua khe (mục 3) |
| 2026-12-11 | Tàu | Không hố nào làm rơi | Thân toa dày 90 px | Bảng độ dày sàn (mục 2) |
| 2026-12-11 | Tàu | Tranh tô bằng code bị chê | Claude vẽ thành phẩm bằng script | Claude dựng khối, Codex vẽ (mục 1) |
| 2026-12-11 | Tàu, đền | Toa thành hộp, núi như bánh cắt | Codex cắt tranh theo mặt nạ phác | Tranh dẫn đường viền, có bảng biên độ (mục 4, 5) |
| 2026-12-11 | Tàu | Mây cắt phẳng hai đầu | Bản phác cắt mây theo thân toa | Đầu khối tự nhiên (mục 4) |
| 2026-12-11 | Tàu | Dốc trông như mái nhà | Dốc chỉ là dải ván | Dốc phải đọc là lối đi (mục 4) |
| 2026-12-11 | Tàu | Cửa sổ như đang cháy | Ánh cam hình ngọn lửa | Không gây hiểu nhầm (mục 4) |
| 2026-12-11 | Tàu, đền | Mép răng cưa | Alpha chỉ 0 và 255 | Mép mềm alpha 1–100 (mục 4) |
| 2026-12-11 | Đền | Hoa văn mây lặp | Một mẫu đóng nhiều lần | Không lặp hoa văn (mục 4) |
| 2026-12-11 | Đền | Công cụ báo bậc ở mép mái | Mái rộng hơn khoảng `chan.json` | Khoảng chặn phủ cả mái, xà (mục 3) |
| 2026-12-11 | Đền | Cầu 40 px không thủng | Sàn dày hơn hố r28 | Bảng độ dày sàn (mục 2) |
| 2026-12-11 | Tàu, đền | Khung vẽ GPU 16–20 ms, không đạt 4 ms | Máy đo dựng hình phần mềm; Cầu Vồng 67 ms | CPU < 4 ms, GPU so tỉ lệ Cầu Vồng (mục 6) |
| 2026-12-11 | Đền | Viền hố Lu Gạch trên bậc bị sọc dọc | Mẫu viền thang kéo theo cột | Kiểm hố thang trên bậc, phóng ×4 (mục 6) |
| 2026-12-11 | Đền | Sọc dọc ở viền hố thang (tích hợp) | Dải viền lấy u theo góc quanh tâm | Trải dải viền theo toạ độ sân (mục 7) |
| 2026-12-15 | Tàu, đền | Map mờ cạnh nhân vật ở 1080p | Lớp 1 texel/đơn vị bị GPU phóng 2× (0,5 texel/px), nhân vật 4–5,5 | Bản 2× `min` + `ART_SCALE`; Bước 2 giao 2× (mục 7) |
| 2026-12-11 | Đền | Vệt mảnh lơ lửng ở miệng hố | Mép mềm alpha ≤ 100 còn sót | Xoá mép mềm lơ lửng, giữ đất đặc (mục 7) |
| 2026-12-11 | Tàu | Thẻ phòng chờ che toa, mây đè nhãn | Mặt sân thấp; mây gần z cao | `PREVIEW_LIFT`, mây gần z 0 ngoài trận (mục 7) |
| 2026-12-15 | Dây (tên tạm) | Dây thô cứng, thiếu mềm mại | Đường ghép 6 đoạn smoothstep, độ dốc về 0 ở mỗi điểm nối | Đường cong mềm, đo chênh dốc giữa cột (mục 3) |
