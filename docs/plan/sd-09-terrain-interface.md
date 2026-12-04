# SD-09 — Bọc giao diện địa hình

**Trạng thái** — Kế hoạch ngày 2026-12-03. TI-1 đến TI-4 chưa đổi mã. Ngày 2026-12-04 bản nguyên mẫu `Rect2` đã thêm sàn Bến Mây phá được và luật rơi ngay trong `match_rules.gd` (`_floor_breakable`, `_settle`), chưa qua lớp `Terrain`. [Cách làm hiện tại](../rules/architecture.md#địa-hình-bị-phá-và-rơi-sd-09-nguyên-mẫu-rect2) Đây là bước chuẩn bị cho bản đích T1 (mặt nạ lưới 2 × 2) của [SD-09](sd-08-gunny-core-systems.md#5-sd-09--địa-hình-bị-phá), quyết định [G6](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt). Không đổi luật, vũ khí hay hành vi nhìn thấy được.

Phần phá nền chính và xử thua khi rơi nằm ở [bước mở rộng SD-09 sau mốc 1v1](sd-12-post-duel-expansion.md#đào-hố-và-xử-thua-khi-rơi).

Bản thử Cầu Vồng dùng nhiều cột va chạm hơn Bến Mây. Trước khi chọn cách tối ưu truy vấn, đo bản Web và tái hiện loạt bắn sau nhiều hố. [Phép đo headless và ca đi/bắn đề xuất](../design/gunny-reference-sources.md#đi-và-bắn-điểm-có-thể-cải-thiện)

**Tiếp xúc trên dốc Cầu Vồng (SD-05 · SD-09 · SD-11).** Hai sườn và đỉnh vòm dùng cùng mặt đỡ cho tư thế và vùng trúng đạn. Kiểm tra hai hướng, hai kiểu rig, đường đạn và điểm phát, bậc/vách, mép hố và sân phẳng. Mặt đỡ đọc địa hình hiện tại sau khi khoét. Chi phí thể lực và góc bắn theo sân giữ theo luật hiện hành. [Thiết kế và nghiệm thu](../design/avatar-layering-and-animation.md#18-nhân-vật-trên-dốc-cầu-vồng)

**Mục tiêu.** Mọi truy vấn và thay đổi địa hình đi qua một lớp nhỏ. Hiện lớp này cài bằng danh sách `Rect2` (nguyên mẫu T2). Khi làm T1, chỉ thay ruột lớp này bằng mặt nạ, phần đi, bắn, Bay, vẽ và minimap không phải sửa. Nhờ vậy gameplay và vũ khí đã chốt không bị kéo theo.

## Hiện trạng

`MatchRules.terrain` là `Array` của `Rect2`, nhiều nơi đọc thẳng:

| Nơi | Việc đang làm với `Rect2` |
| --- | --- |
| `_walk` ([match_rules.gd:215](../../battle/match_rules.gd#L215)) | Kiểm tra thân chạm địa hình khi đi |
| `_ground_below` ([match_rules.gd:236](../../battle/match_rules.gd#L236)) | Tìm mặt đứng dưới chân |
| `_advance_shot` ([match_rules.gd:493](../../battle/match_rules.gd#L493)) với `_segment_entry` | Đạn cắt đoạn bay với từng hình chữ nhật |
| `_cut_platform` ([match_rules.gd:603](../../battle/match_rules.gd#L603)) | Khoét hố: cắt hình chữ nhật thành các cột 4 px theo phương trình hình tròn |
| `_teleport_to` ([match_rules.gd:659](../../battle/match_rules.gd#L659)) | Kiểm tra chỗ đáp không nằm trong địa hình |
| Đặt lại ([match_rules.gd:701](../../battle/match_rules.gd#L701)) | Nạp lại `Maps.terrain(map_id)` |
| `rooftop_art.gd`, `skyport_art.gd` | Vẽ phần còn lại bằng cách hỏi `bounds in match_state.terrain` và duyệt từng mảnh |
| `match_hud.gd:719` | Minimap duyệt từng `Rect2` |
| `tests/match_rules_items.gd`, `tests/ui_smoke.gd` | Đọc hoặc gán `state.terrain`, so sánh bằng `==`, `body.intersects(shape)` |

Vũ khí chỉ đưa số vào: `crater` (bán kính hố) và `pow`. Sự kiện `blast` đã mang `point`, `crater`, `terrain_hit`, nên UI và hiệu ứng không đọc địa hình.

## Giao diện đề xuất

Một lớp `battle/terrain.gd` (`RefCounted`, không phụ thuộc giao diện, âm thanh hay mạng, theo [ranh giới kỹ thuật](../rules/architecture.md)). `MatchRules` giữ một thể hiện thay cho mảng.

| Hàm | Ý nghĩa | Thay cho |
| --- | --- | --- |
| `blocks(body: Rect2) -> bool` | Thân có chạm địa hình không | Vòng lặp `intersects` ở `_walk`, `_teleport_to` |
| `ground_below(x, min_y, half_width) -> float` | Mặt đứng thấp nhất từ `min_y` trở xuống, `INF` nếu không có | `_ground_below` |
| `ray_entry(from, to) -> float` | Tỉ lệ 0–1 điểm đạn vào địa hình, `INF` nếu không chạm | Vòng lặp `_segment_entry` ở `_advance_shot` |
| `carve(point, radius) -> bool` | Khoét hố, trả về có đổi địa hình không | `_cut_platform` (phần địa hình) |
| `reset(map_id)` | Trả địa hình về dữ liệu gốc của sân | `terrain = Maps.terrain(...)` |
| `revision() -> int` | Tăng mỗi lần `carve` đổi địa hình | So sánh `updated == terrain` và `terrain_changed` |
| `shapes() -> Array` | Danh sách `Rect2` để vẽ và minimap | Chỉ có trong bản `Rect2`, bản mặt nạ thay bằng truy vấn vẽ (xem bước 4) |

Quy tắc giữ nguyên: `_cut_platform` vẫn bỏ qua sàn bất hoại (`Maps.floor_bounds`), vẫn gắn chân hai người xuống mặt đứng mới sau khi khoét và vẫn bắn `terrain_changed`. Phần gắn chân và bắn sự kiện ở lại `MatchRules`, lớp địa hình chỉ biết hình học.

## Các bước

| Bước | Việc | Nghiệm thu |
| --- | --- | --- |
| TI-1 | Tạo `battle/terrain.gd` cài giao diện bằng `Rect2`, chuyển nguyên logic từ `_ground_below`, `_segment_entry`, `_cut_platform`. `MatchRules` gọi qua lớp này, chưa đổi hành vi. | `match_rules_items.gd` và `ui_smoke.gd --fixed-fps 60` đạt không phải sửa số liệu. Hash địa hình sau cùng một chuỗi hố trước và sau bước này bằng nhau. |
| TI-2 | Đổi hai file vẽ nền và minimap sang `shapes()` hoặc `Terrain`, không còn `in match_state.terrain` hay đọc mảng trực tiếp. | Render Bến Mây và Mái nhà 960×540, 640×360 không đổi so với trước. Minimap vẫn báo hố đúng. |
| TI-3 | Sửa test đọc thẳng `state.terrain`: dùng `blocks`, `ground_below`, `revision`, và thêm hàm `area()` hoặc hash cho `_terrain_area`. Test ghi `flat.terrain = [...]` đổi sang tạo `Terrain` từ danh sách. | Không test nào gọi `Rect2` của địa hình ngoài `terrain.gd` và `duel_map.gd`. |
| TI-4 | Ghi vào [luật trận](../rules/architecture.md) giao diện địa hình và việc `MatchRules` không đọc hình học trực tiếp. Chốt cách vẽ hố cho T1 (tham chiếu SD-09: vẽ từ cùng mặt nạ để khớp va chạm). | Tài liệu và mục lục cập nhật theo [quy ước](../workflow/documentation.md). |

Chỉ làm TI-1 đến TI-4 khi đã chốt **làm T1 trong SD-09**. Nếu chưa, giữ kế hoạch này làm tài liệu và không đổi mã.

## Điều giữ nguyên

- Vũ khí, sát thương, Delay, đạo cụ, HP theo cấp: không đổi.
- `crater` vẫn là bán kính hố tính theo điểm ảnh.
- Cột 4 px của nguyên mẫu hiện tại sẽ thành lưới 2 × 2 ở T1. Hố sẽ trơn hơn một chút, nên vài ca kiểm thử về vị trí biên có thể cần chỉnh số.

## Rủi ro

- Tên hàm trên có thể cần điều chỉnh khi làm T1: bậc leo tối đa 6 px và quy tắc quy tâm hố về lưới của SD-09 phải nằm trong `Terrain` để mọi nơi dùng chung.
- Bản mặt nạ phải tất định: dùng số nguyên, cùng thứ tự khoét, để phát lại và máy chủ khớp nhau ([SD-05 trạng thái trận](sd-05-demo-data.md)).
- Không thêm trạng thái riêng cho hiển thị vào `Terrain`. Hiệu ứng nổ tiếp tục đọc sự kiện `blast`.
