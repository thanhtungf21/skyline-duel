# Ranh giới kỹ thuật và kiểm thử

| Khu vực | Trách nhiệm |
| --- | --- |
| [Luật trận](../../battle/match_rules.gd) | Kiểm tra pha và chi phí kỹ năng, mô phỏng đạn, tính sát thương, đổi lượt và kết quả. Dùng seed truyền vào để tái hiện ca kiểm thử. |
| [Điều khiển trận](../../battle/arena.gd) | Dịch thao tác phím và nút thành lệnh trận, tích lực, cập nhật HUD và hiệu ứng. |
| [HUD](../../ui/match_hud.gd) | Hiển thị trạng thái và phát tín hiệu thao tác. Đọc dữ liệu người chơi và vị trí sân từ luật trận. |
| [Sảnh chính](../../ui/lobby.gd) | Hiển thị các khu, khóa khu chưa có và mở phòng chọn sân với chế độ tương ứng. |
| [Phòng chờ](../../ui/hub.gd), [trạng thái phòng](../../ui/room_state.gd) và [rig chibi](../../equipment/avatar_rig.gd) | Điều hướng vào chế độ chơi, vai và cờ chuẩn bị (không phụ thuộc giao diện), truyền ngoại hình theo ghế và vẽ nhân vật. |
| [Smoke ngoài trận](../../tests/ui_smoke_client.gd), [smoke trận](../../tests/ui_smoke_battle.gd), [phần dựng chung](../../tests/support/smoke_base.gd) | Ngoài trận: hồ sơ, Sảnh, Túi, Cửa hàng, Xưởng, Phòng chờ. Trận: luật, điều khiển, HUD, đạo cụ, phòng tập. |
| [Đường vẽ avatar](../../tests/avatar_stage.gd) | Thứ tự lớp `Nv1.layers` cho mọi ô, cầu nối món cũ, Set, ô ẩn; bốn màn cùng gọi `FigureStage`. |
| [Kiểm thử đạo cụ](../../tests/match_rules_items.gd) | Chỉ dùng lớp luật: ngân sách, kết hợp, loạt +1/+2/x3, Bay, Băng, Hạt nhân, rơi sau vụ nổ. Chạy `godot --headless --path . --script res://tests/match_rules_items.gd`. |

Giữ lớp luật độc lập với scene, UI, âm thanh và mạng. Khi sửa logic, thêm hoặc cập nhật ca kiểm thử cho thay đổi quan sát được. Với mô phỏng, cố định seed và kiểm tra cả kết quả khi trúng, trượt hoặc không đủ điều kiện thao tác nếu nằm trong phạm vi thay đổi.

## Tay cầm vũ khí của nhân vật chibi

Tay cầm hiện bằng một nắm tròn hoặc bầu nhẹ, tô một mảng và có viền theo nhân vật. Bỏ vạch ngón, ngón rời và đường khớp bàn tay. Đặt nắm sát cổ tay áo và chồng nhẹ lên chỗ cầm của vũ khí. Nếu vũ khí che tay thì để tay khuất tự nhiên. Kiểm hình bóng và điểm tiếp xúc ở 960×540 và 640×360. Tâm nắm là mốc đồ họa, điểm phóng theo [luật góc và lực](ballistics.md#điểm-phóng). [Quy tắc thiết kế vũ khí](../skills/skyline-equipment-art/prompts/weapon.md#quy-tắc-tay-cầm-súng-ở-góc-ngang-2d)

## Sự kiện luật và hiệu ứng

Luật không gọi giao diện. Mỗi thay đổi người chơi cần thấy được ghi vào `MatchRules.events`. `arena.gd` lấy chúng bằng `take_events()` trong `_consume_events()` rồi chạy hiệu ứng, ghi dòng thông báo. Hiệu ứng chỉ diễn lại kết quả luật đã chốt, không tự tính lại vị trí hay HP.

| Sự kiện | Phát từ | Trường | Giao diện làm gì |
| --- | --- | --- | --- |
| `blast` | `_apply_blast` | `point`, `lost`, `crit`, `crater`, `crater_depth`, `terrain_hit`, `nuclear`, `radius` | Vụ nổ theo vũ khí, số sát thương bay. Khi `nuclear` thì bật `nuke_fx`, khựng hình và rung camera. |
| `terrain_changed` | `_cut_platform` | — | Vẽ lại lớp sân và minimap. |
| `fall` | `_settle`, `move_active` | `player`, `from`, `to`, `out`, `lost` khi `out` | `start_fall(from, to, delay)` trên rig. `out = true` thêm dòng "Pn rơi khỏi sân". |

## Địa hình bị phá và rơi (SD-09, nguyên mẫu `Rect2`)

- **Hình học.** `MatchRules.terrain` là danh sách `Rect2`. `_cut_platform(point, radius, depth)` cắt các hình chạm hố thành cột 4 px và ghi `craters` (`Vector4(x, y, bán kính, độ sâu)`). Độ sâu 0 là hố nửa bầu dục: rộng `2 × bán kính`, sâu `bán kính × CRATER_DEPTH_RATIO` (0,8, theo mặt nạ hố DDTank41, [GM-16](../plan/sd-12-gunny-mechanics.md#gm-16--hố-nông-theo-mặt-nạ-ddtank41)). Ba lớp hình đọc cùng hằng số này. Khi vũ khí khai báo `crater_depth` (Lu Gạch) hố là hình thang nông: `crater` là nửa miệng, đáy bằng `TRAPEZOID_FLOOR` (75%) miệng, miệng nằm cao hơn điểm nổ một phần ba độ sâu, hai thành xiên. `image_map_art.gd` (Đoàn Tàu Mây, Đền Đỉnh Gió) cũng đọc `craters` để khoét ảnh đất. Hình trong `Maps.indestructible(map_id)` không bao giờ bị cắt. Hai sân ảnh không có sàn chính chung (đã bỏ `floor_bounds` và `floor_breakable` cùng ba sân cũ, 2026-12-14).
- **Phân xử.** `_apply_blast` trừ HP cả hai trước, rồi khoét hố, rồi `_settle(index)` cho từng ghế: tìm mặt đỡ bằng `_ground_below(x, chân.y)`. Có mặt đỡ thấp hơn thì hạ chân, giữ HP. Không còn gì thì đặt chân dưới đáy sân (`Maps.HEIGHT + FALL_OUT_DEPTH`), bật `fallen`, HP về 0 và cộng phần HP mất vào `damage_dealt` của người bắn nếu là đối thủ. `_end_volley` đặt `finish_reason = "fall"` khi có ghế rơi.
- **Đi bộ.** `move_active` bỏ qua bước không có mặt đỡ (`_ground_below` trả `INF`), nên không tự bước xuống vực. Bước xuống sâu hơn `MAX_CLIMB` thì phát `fall` để rig diễn cú rơi.
- **Hiển thị.** `avatar_rig.gd` dùng `start_fall` / `is_falling` / `visual_feet` để rơi theo trọng lực `FALL_GRAVITY` 1.800 px/s², nén nhẹ khi đáp. `arena.gd` chờ cả hai rig hết rơi mới hiện thẻ thưởng. `skyport_art.gd` vẽ sàn bằng `_draw_platform` như các bệ, `_floor_struts` chỉ vẽ thanh trang trí ở phần sàn còn lại. Minimap đọc thẳng `terrain` nên tự thấy hố.
- **Bản đích T1** (mặt nạ lưới 2 × 2) vẫn theo [kế hoạch bọc địa hình](../plan/sd-09-terrain-interface.md). Khi làm, giữ nguyên thứ tự phân xử và các sự kiện trên.

## Hạt nhân (SD-07 D7)

- **Luật.** `Item.NUCLEAR` nạp `Ammo.NUCLEAR`. Ba món thay đạn khai báo trong `AMMO_ITEMS` nên chọn, đổi, hoàn thể lực và trừ số lần đi chung một đường (`ammo_item()`). `_apply_blast` lấy hố qua `_blast_crater` (Hạt nhân dùng `NUCLEAR_CRATER` thay hố vũ khí) rồi bán kính sát thương qua `_blast_radius`: hố × `DAMAGE_REACH_RATIO` 1,1, khi Nộ nhân thêm `combat.pow_radius` (mặc định 1; Sấm Sét 1,18). `_falloff`/`_body_falloff` đo tới trục thân, trúng thân 100%, mép 75%. Băng giữ `FREEZE_RADIUS` 82 tính từ mép hộp trúng (`_hitbox_falloff`). [Vùng sát thương](health-and-skills.md#vùng-sát-thương-sd-09)
- **Hiệu ứng.** `arena.gd` giữ `nuke_fx` (điểm, bán kính, tuổi), `hit_stop` và `shake_time`. `_physics_process` dừng mọi cập nhật khác trong `NUKE_HIT_STOP`. `_draw_nuke` vẽ lần lượt cầu lửa, mây nấm, sóng xung kích, chớp trắng theo các hằng `NUKE_*`. `_apply_camera` cộng `_shake_offset()`. Cú rơi do Hạt nhân trễ `NUKE_FALL_DELAY`. Khi `reduced_motion`, chỉ vẽ vòng bán kính tĩnh và chớp nhẹ.
- **Giao diện.** HUD thêm nút vào `COMBAT_ORDER`, phím từ `ITEM_KEYS` (Hạt nhân là 9). `item_buttons` đánh số theo `Rules.Item`, hai ô sát thương để trống. Phòng chờ bán món trong `SHOP_ITEMS` của `hub.gd`, tên món ở `ITEM_TITLES`.
- **Kiểm thử và ảnh.** `_check_terrain_falls`, `_check_nuclear` trong `match_rules_items.gd`. Kịch bản chụp `tools/captures/sd09_terrain_fall.gd`, `tools/captures/sd07_nuclear.gd`.
