# Đánh giá map và chốt map hoàn chỉnh (2026-12-14)

**Kết luận.** Chốt **Đền Đỉnh Gió** làm map để hoàn thiện cơ chế, giữ **Đoàn Tàu Mây** làm map thứ hai. Ba map cũ (Mái nhà hoàng hôn, Bến Mây, Cầu Vồng) đã đưa về [`art/archive/map-cu/`](../../art/archive/map-cu/README.md) và bỏ khỏi code, test. `Maps.DEFAULT_MAP` là `WIND_TEMPLE`.

Số đo lấy từ `terrain.json`, hằng số `battle/duel_map.gd` (trước khi dọn), ghi chú nghiệm thu SD-09 cổng A/B và mặt nạ `.map` DDTank41 (`7fcb552`, `Fighting.Service/bin/Debug/net48/map/<ID>/`, gộp `fore` và `dead`). Chưa chạy lại bench hay chơi thử.

## Yêu cầu thiết kế đã đặt

Chuẩn ở [skill map](../skills/skyline-map-design/SKILL.md) và [brief SD-09](../../captures/2026-12-11/sd-09-map-goc/BRIEF.md): ảnh PNG là nguồn duy nhất của hình và va chạm (D2), hai lớp khoét được và bất hoại, đối xứng, leo bậc 7 px, hố làm rơi theo độ dày sàn, công bằng đo bằng `MatchRules` (lệch lực ≤ 2%).

| Map | Nguồn hình | Đạt chuẩn? | Vấn đề |
| --- | --- | --- | --- |
| **Đền Đỉnh Gió** | PNG alpha, đối xứng gương | Đạt hết: 0 lỗi công cụ, trúng 48% lực ở 45° gió 0, cầu 32 px chịu một hố r28, hai hố chồng thì thủng | Vết nứt sườn phải đền cần Codex vẽ lại. Chưa chơi thử rơi và hố trên desktop |
| **Đoàn Tàu Mây** | PNG alpha, đối xứng chức năng | Đạt hết: 0 lỗi, lệch lực 1 điểm %, đi tới giữa sân khoảng 2 lượt thể lực | Vệt gió 1 px trên trời trông như vạch lỗi. Chưa chơi thử |
| Cầu Vồng | Code: 360 cột `Rect2` và shader | Không: vi phạm D2, đáy bất hoại nên không có luật rơi | Hình vòm bắt chước 1021 của Gunny, trái nguyên tắc thiết kế gốc |
| Bến Mây | Code, 6 hình chữ nhật | Không: bản thử | Đáy phá được nhưng chỉ là hình chữ nhật |
| Mái nhà hoàng hôn | Code, sàn phẳng và một hộp | Không: bản thử | Chỉ 2 mức cao, ít chiều sâu chiến thuật |

Hai map PNG chưa đạt tiêu chí khung vẽ dưới 4 ms vì máy đo dựng hình phần mềm (llvmpipe); cần đo lại trên GPU thật. Nhịp đạn dưới 2 ms thì đạt.

## So với map cơ bản DDTank41

Mẫu: map "nhỏ" và "tân thủ" 1v1 (1015–1021, 1054, 1057, 1129, 1131, 1172–1175).

| Chỉ số | Tàu / Đền | Mái nhà / Bến Mây / Cầu Vồng | DDTank41 map nhỏ |
| --- | --- | --- | --- |
| Cỡ sân | 1440×810 | 1440×810 | 1300–1540 × 607–896 (trung vị mọi map PvP 1871×1080) |
| Chênh cao mặt đứng | 0,16 / 0,26 | 0,18 / 0,27 / 0,15 | 0,02–0,32 |
| Số mức cao (bước 20 px) | 7 / 12 | 2 / 4 / 7 | 1–16 |
| Phần đất / diện tích sân | 0,14 / 0,21 | 0,22 / 0,31 / 0,45 | 0,24–0,64 |
| Luật rơi khỏi sân | Có | Chỉ Bến Mây | Có ở 1015, 1019 và nhiều map; 1021, 1131 không rơi |
| Hai lớp khoét được / bất hoại | Có | Không | Có (`fore` và `dead`) |

- Về cơ chế, hai map PNG ngang hoặc hơn map DDTank cơ bản: cùng cỡ, cùng độ chênh cao, cùng mô hình hai lớp.
- Khác biệt chính: ít đất hơn (0,14–0,21 so với 0,24–0,64) nên một hố dễ làm rơi hơn. Đây là chủ ý của D3; cần chơi thử để xác nhận không quá khắc nghiệt.
- Cầu Vồng cũ cùng dạng vòm trên mây với 1021 nhưng là code rời với tranh, còn 1021 là mặt nạ ảnh.

## Gunny Mobile

Chưa so được. Tài liệu repo đã ghi "Gunny Mobile không tìm được nguồn" ([STATUS](../STATUS.md), [room-rework](room-rework.md)) và máy dev không có repo nào của nó. Cần ảnh hoặc nguồn từ người dùng.

## Việc đã làm theo kết luận

- `DEFAULT_MAP` chuyển sang Đền. Enum `Maps.Id` còn `WIND_TEMPLE`, `SKYTRAIN` (id không lưu ở đâu, đổi số an toàn).
- Code, cảnh, shader, ảnh của ba map cũ chuyển vào `art/archive/map-cu/`; test và kịch bản chụp trong `tests/`, `tools/` đã bỏ hoặc đổi sang Đền.
- Luật rơi: sân ảnh không có sàn đáy chung, nên `floor_bounds`, `floor_breakable` và nhánh Cầu Vồng trong `MatchRules` đã bỏ.

## Còn mở

Chơi thử hố và rơi trên desktop, vá vết nứt đền, vệt gió trời tàu, đo khung vẽ trên GPU thật, mặt nạ lưới T1 ([SD-09](../plan/sd-09-terrain-interface.md)).
