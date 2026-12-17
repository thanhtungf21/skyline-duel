# Brief C0b: vòng V2.5 và mẫu nền đảo (SD-02)

C0 đã nộp V1, V2, V3 ở `out/c0/`. Kết quả rà của Claude (2026-12-17):
- Ba mức khác nhau quá ít. Cả ba vẫn là kiểu hoạt hình viền đen dày đều. V3 chưa đạt "viền mảnh, có chỗ mất viền".
  Ở 640×360, V1, V2, V3 gần như giống nhau.
- Cảm giác Gunny Mobi chủ yếu đến từ **nền đảo** (cỏ, đường, mật độ cây, vách đá, sương, ánh sáng), không từ
  công trình. `style-lock-v2.md` chưa có quy tắc cho nền.
- Ảnh mẫu V2 vượt số đo của chính `style-lock-v2.md`: tỉ lệ vàng Sân Đấu khoảng 17% (mục tiêu 5–12%),
  dải HUD khoảng 25% (mục tiêu 10–22%).
- Nhân vật đối chiếu cao 21 px nên không kiểm được có hợp tông không.

C0b làm **một mức V2.5**: khối tròn và màu đá quý như V2, nhưng viền mảnh và tô mềm gần V3 hơn. Thêm một
**mẫu nền đảo**, vì đây là phần quyết định cảm giác của Sảnh.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè
tệp của C0. Mọi kết quả mới ghi vào `captures/2026-12-17/art-gunny-mobi/out/c0b/`.

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

## 1. Đọc trước

- `captures/2026-12-17/art-gunny-mobi/C0-BRIEF.md`: ràng buộc và quy ước chung vẫn áp dụng
- `captures/2026-12-17/art-gunny-mobi/out/c0/style-lock-v2.md`, `PROMPTS.md`, `dung-to.py`
- `docs/design/art-gunny-mobi.md`, mục "Học gì từ Gunny Mobi và không được chép gì"
- `docs/design/lobby-map-brief.md`, mục 2 và mục 6: nội dung và prompt của Sảnh hiện tại
- `ui/lobby_map.json`: `layer_rect` của 9 công trình, tọa độ theo khung 960×540
- Ảnh: `art/lobby_map.webp` (1440×810, gấp 1,5 lần khung 960), `art/lobby_map/<id>.png`,
  `art/equipment/outfit_male_pilot_battle.png`, `tham-chieu/sd-02/03-gunny-sanh-mobile.jpg` (chỉ để
  quan sát phong cách)

## 2. Quy tắc V2.5

| Mặt | V2.5 | So với V2 |
| --- | --- | --- |
| Viền ngoài công trình | 1,5–2 px ở khung 1920×1080. Với công trình chiếm khoảng 400 px ở 1920, ảnh nguồn 1024 px có viền ngoài khoảng 4–5 px. Màu tối theo vật liệu, không đen. Phía nhận sáng trên-trái được nhạt dần hoặc mất viền | V2 đen đều khắp vòng |
| Nét bên trong | Mảnh hơn viền ngoài khoảng một nửa. Màu là bóng của chính vật liệu đó. Bỏ hẳn trong vùng sáng | V2 còn nét tối rõ |
| Tô | 3 tầng giá trị, chuyển mềm trong mặt lớn. Có ánh sáng môi trường nhẹ từ trời xanh ở mặt bóng | V2 có 2–3 tầng, ranh giới tầng còn cứng |
| Rim light | Hẹp, ở mép cong trên-trái, tổng dài dưới 25% chu vi | Giữ như V2 |
| Màu | Bão hòa trung vị (HSV) của công trình 65–75% | V2 khoảng 60% |
| Vàng kim | 8–14% diện tích nhìn thấy trên công trình, 15–25% trên dải HUD | V2 khoảng 17% và 25% |
| Chi tiết | Thêm chi tiết nhỏ ở chân công trình: hoa, bụi, đá. Không thêm hoa văn chạm lên cột, mái hay cổng | V3 thêm hoa văn, quá rối ở 640 |

Mái Sân Đấu giữ tím xen kem của V2, cờ và băng rôn giữ xanh ngọc. Nếu Codex thấy hồng xen xanh ngọc hợp hơn
thì vẽ thêm một bản phụ `cong-trinh-sandau-V25-hong.png`, không thay bản chính.

## 3. Mẫu nền đảo

Vẽ lại một vùng của `art/lobby_map.webp` theo V2.5 để thử phong cách nền.

- **Vùng cắt**: khung 960×540, `x=60, y=80, w=560, h=400`. Trên ảnh 1440×810, nhân mọi số với 1,5. Vùng này
  gồm mép trái đảo và vách đá, các đường lát đá quanh đài phun, cây, bãi cỏ, Sân Đấu, Phòng Tập, Xưởng Rèn,
  một phần Chợ Mây. Được xê dịch tối đa 40 px nếu cần lấy đủ vách đá đáy, nhưng ghi lại vùng cắt đã dùng.
- **Nội dung**: chỉ vẽ nền, không có công trình. Giữ đúng hướng đường đi, mép đảo, vị trí đài phun và ranh giới
  bãi cỏ của bản hiện tại. Chỗ có công trình để thành nền cỏ hoặc đất phẳng, vì công trình sẽ được dán lên sau.
- **Phong cách nền**:
  - Cỏ bão hòa, chuyển từ xanh vàng ở vùng sáng sang xanh lục đậm ở vùng bóng.
  - Đường lát đá kem có bóng mềm ở mép.
  - Cây tán tròn dày hơn bản hiện tại, có điểm sáng trên-trái, xen hoa hồng, tím, vàng.
  - Vách đá có 2–3 lớp đá tầng, chân vách tan vào mây và sương nhạt.
  - Viền nền mảnh hơn viền công trình, hoặc không có viền ở cỏ và đường.
  - Mật độ chi tiết cao hơn bản hiện tại nhưng chừa sạch chỗ đặt nhãn công trình.
- **Cỡ nguồn**: ít nhất 1680×1200 (gấp 2 lần vùng cắt ở 1440), không phóng ảnh nhỏ lên.
- **Ghép kiểm**: script dán các công trình theo `layer_rect` (nhân tỉ lệ cho đúng cỡ). Arena và forge lấy bản
  V2.5, các công trình khác lấy bản hiện tại ở `art/lobby_map/`. Xuất thêm bản có nhãn Godot lấy từ ảnh chụp
  `out/c0/sanh-hien-tai-960.png` để thấy nhãn còn đọc được không.

## 4. Cổng A · Tờ cần trình (`out/c0b/`)

| Tệp | Nội dung |
| --- | --- |
| `cong-trinh-sandau-V25.png`, `cong-trinh-xuongren-V25.png` | Hai công trình theo V2.5. Nền trong suốt, 1024×1024, giữ hình dáng như C0 |
| `hud-dai-V25.png` | Dải HUD giống 5 mảnh của C0, theo V2.5. Khung avatar có vành trong và tấm nền sau ảnh. Trang trí chỉ đặt ở góc hoặc ở hai đầu, để phần giữa của thanh ví, khay dock và nút chính kéo giãn 9 mảnh được. Không đặt huy hiệu giữa cạnh như V3. 2x, nền trong suốt |
| `nen-dao-V25.png` | Mẫu nền theo mục 3, cỡ nguồn |
| `nen-dao-hien-tai.png` | Cùng vùng cắt của `art/lobby_map.webp`, phóng cùng cỡ để đặt cạnh nhau |
| `ghep-nen-V25-960.png`, `ghep-nen-V25-640.png` | Nền V2.5 và công trình dán theo mục 3, thu về đúng cỡ chơi tương ứng với khung 960×540 và 640×360. Vùng ngoài mẫu lấy ảnh Sảnh hiện tại, kèm HUD |
| `kiem-nhan-vat.png` | Phóng to để kiểm nhân vật có hợp tông không. (1) Sân Đấu V2.5 và nhân vật chibi đặt cạnh nhau, giữ đúng tỉ lệ cỡ như trong Sảnh, rồi phóng cả hai lên khoảng 6 lần (nhân vật cao khoảng 120 px). (2) Khung avatar V2.5 có đầu nhân vật cắt từ sprite đặt bên trong. (3) Cùng ô như (1) nhưng dùng bản hiện tại để so |
| `to-so-sanh-V25.png` | 1920×1080, ghép bằng script. Hàng: Hiện tại, V2, V2.5. Cột: Sân Đấu, Xưởng Rèn, HUD, nền đảo thu nhỏ. Góc tờ có ảnh tham chiếu 03, ghi "tham chiếu phong cách" |
| `do-so.py`, `do-so.txt` | Script đo từng ảnh công trình, HUD, nền của Hiện tại, V2, V2.5 trên các pixel có alpha ≥ 128. Đo: (a) tỉ lệ vàng, là pixel có H 0,09–0,16, S > 0,5, V > 0,55; (b) tỉ lệ pixel tối, V < 0,25; (c) độ bão hòa trung vị bỏ pixel tối. Ghi kết quả vào `do-so.txt` |
| `style-lock-v25.md` | Sửa từ `style-lock-v2.md`. Thêm một khối tiếng Anh riêng cho **nền đảo**. Cập nhật số viền và tỉ lệ vàng theo mục 2. Số trong tệp phải **khớp với số đo thật** của ảnh V2.5 trong `do-so.txt`. Chỗ nào không khớp thì sửa ảnh hoặc ghi rõ lý do |
| `PROMPTS.md` | Toàn bộ prompt đã dùng, kể cả các lần sửa, và ảnh nào đính kèm vào prompt nào |

Yêu cầu chung giữ như C0: chữ, số, nhãn trên tờ do script vẽ. Nhân vật không vẽ lại. Công trình phải nhận ra là
cùng công trình với bản hiện tại.

Trình xong thì **dừng** và liệt kê:
1. So sánh V2.5 với V2 và bản hiện tại ở 640×360: điểm nào khác thấy được, điểm nào không còn thấy.
2. Nhân vật có lạc tông không, dựa trên `kiem-nhan-vat.png`.
3. Ước lượng công vẽ lại cả đảo và 9 công trình theo V2.5, so với V2.
4. Các điểm người dùng cần chọn.

## 5. Ràng buộc

- Giữ ràng buộc mục 4 của C0: không chép hình công trình, tên khu, logo, nhân vật, icon, khung UI hay bố cục
  của Gunny Mobi. Không dùng ảnh tham chiếu 03 làm ảnh đầu vào image-to-image hay inpaint.
- Mẫu nền vẽ lại từ bố cục đảo của Skyline (`art/lobby_map.webp`), không theo bố cục đảo trong ảnh 03.
- Không commit. Không sửa tệp ngoài `captures/2026-12-17/art-gunny-mobi/out/c0b/`.

## 6. Gợi ý prompt nền (Codex sửa theo kết quả)

Đính kèm: vùng cắt của `art/lobby_map.webp` (giữ bố cục), `cong-trinh-sandau-V25.png` (giữ cùng phong cách).

```
Use case: style-transfer of a 2D game lobby island terrain patch, 1680x1200.
Image 1 is the layout reference: repaint it keeping the exact path routing, island edge, cliff outline,
fountain position and lawn boundaries. Remove every building and leave flat grass or dirt where buildings
stood. Image 2 is the companion building in the target style; match its rendering, never paint it.
Rendering: lush saturated grass shifting from yellow-green in light to deep green in shadow, cream stone
paths with soft edge shading, dense round tree canopies with upper-left highlights and scattered pink,
violet and yellow flowers, layered rock cliffs with two or three strata fading into soft clouds and light
mist below. Very thin or no outlines on grass and paths, thin material-tinted outlines on trees and rocks.
Soft blended shading, gentle sky-blue ambient light in shadows, single upper-left sun.
Keep clear empty areas where building labels sit. No buildings, characters, text, logos or UI.
Original shapes only; style direction comes from a written description of glossy casual mobile game art.
```
