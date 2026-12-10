# Prompt thiết kế: thanh buff của lượt bắn (SD-11 HK-2)

Dùng để giao cho người thiết kế hoặc công cụ tạo ảnh concept. Theo [quy trình hai cổng](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau): concept đủ trạng thái → duyệt → bản nháp ingame trong `captures/` → duyệt → mới tích hợp vào `ui/match_hud.gd`. Prompt này chỉ giao tới hết cổng A.

## Hiện trạng cần thay

- Dải "Đang bật" nằm trên dock HUD, ở góc `POWER_STRIP_AT` = (155, 7); khung 102×32 px (rộng ra theo số buff), nền `DOCK_FILL` `#283b53`, viền `RAGE_COLOR` `#ffcb70`, ô icon 28×28 px cách nhau 32 px. Mã: `_build_buff_panel`, `_refresh_buffs` ở `ui/match_hud.gd`.
- Chỉ hiện buff **người đang ngắm đã chọn**, và mất khi phát bắn rời nòng hoặc đổi lượt. Đối thủ không thấy gì sau khi người kia bắn. Nộ chỉ là chữ "Nộ".
- Buff có thể hiện: +1, +2, x3, +30%, +50% (và +10/+20/+40%), Băng, Bay, Hạt nhân, Khiên, Nộ. Mỗi loại có màu riêng trong `ItemIcon.COLORS`.

## Điều cần thiết kế

Sau khi người chơi **bắn**, dải này hiện **các buff của đúng lượt bắn đó** cho **cả hai bên** cùng thấy, tới khi đạn nổ xong và lượt kết thúc. Người xem phải đọc ra ngay: ai bắn, bắn với buff nào, và có phải phát Nộ không.

Cần vẽ đủ các trạng thái:
1. Đang ngắm: như hiện tại (chỉ phía người bắn thấy).
2. Vừa bắn: buff "khóa" lại, hiện cho cả hai bên. Có chuyển động ngắn khi chuyển từ đang chọn sang đã bắn.
3. Đạn đang bay và nổ: giữ nguyên, không che đạn và nhân vật.
4. Hết lượt: biến mất gọn.
5. Các tổ hợp: một buff; ba buff (+2, +50%, Khiên); Nộ + +2 + Khiên; dải dài nhất (Nộ + x3 bị loại trừ nên không cần).
6. Hai phía: buff của P1 gắn với phía P1 (trái), của P2 gắn với phía P2 (phải); màu viền theo màu ghế (`UI.PLAYERS`).

**Nộ** phải nổi hơn các buff còn lại: icon riêng (không chỉ chữ), ăn khớp với hào quang vàng trắng quanh nhân vật (sét trắng viền xanh đậm, ánh sáng vàng hắt từ đất, xem `equipment/pow_aura.gd`).

## Ràng buộc

- Cỡ thật: 960×540 là chuẩn, 640×360 vẫn phải đọc được. Icon tối thiểu 28×28 px, chữ phụ không dưới 12 px.
- Phong cách đồng bộ với HUD trận đang dùng (dock xanh đậm, viền vàng nhạt, icon vẽ tay trong `art/items/illustrated/`). Không đổi bộ icon đạo cụ.
- Không đè lên thước lực, đồng hồ góc, minimap, chân dung hay đường ngắm.
- Không dùng màu làm tín hiệu duy nhất: mỗi buff có hình riêng và nhãn khi di chuột.
- Không cần bản giảm chuyển động.
- Chỉ concept: không viết mã, không sửa `ui/match_hud.gd`.

## Prompt

> Thiết kế concept cho một dải "buff của lượt bắn" trong HUD một game bắn súng tọa độ theo lượt 2D kiểu Gunny, nhìn ngang, nền trời pastel, nhân vật chibi. Dải nằm phía trên thanh dock đáy màn hình (nền xanh navy `#283b53`, viền vàng nhạt `#ffcb70`, bo góc 12 px), rộng vừa đủ chứa các icon đạo cụ 28×28 px cách nhau 4 px. Sau khi một người chơi bắn, dải hiện các buff của phát bắn đó (cộng sát thương, x3, Băng, Bay, Hạt nhân, Khiên, Nộ) để **cả hai người chơi** đọc được ai bắn và với buff nào. Vẽ: (1) trạng thái đang chọn, (2) khoảnh khắc buff khóa lại khi bắn, (3) trong lúc đạn bay, (4) lúc kết thúc lượt; với 1 buff, 3 buff, và Nộ + +2 + Khiên; cho cả phía người chơi 1 (trái, viền xanh dương) và người chơi 2 (phải, viền cam). Nộ có icon riêng: tia sét trắng viền xanh đậm trên nền quầng vàng. Giữ phong cách icon vẽ tay nét dày viền tối, tô bóng mềm. Ảnh 960×540 và crop 3× của dải. Không chữ nhỏ hơn 12 px, không đè thước lực hay minimap.

## Việc sau khi duyệt concept (cho tôi)

- Dải đọc trạng thái "buff của lượt vừa bắn" từ `MatchRules` (cần giữ lại danh sách buff đã khóa tới hết lượt, không phải `item_selected` của người đang ngắm). Phần này chạm luật trận nên làm riêng, giữ độc lập với giao diện.
- Phân tích concept theo [mẫu phân tích concept](../workflow/ui-concept-analysis.md) và lưu ảnh vào `tham-chieu/sd-11/`.

## Concept trợ lý tự dựng (Cổng A, 2026-12-10)

Người dùng giao trợ lý tự dựng concept thay vì tự thiết kế. Dựng bằng chính helper của HUD (`_dock_panel`, `_centered_label`, `ItemIcon`) trên trận thật Cầu Vồng, không sửa `ui/match_hud.gd`. Kịch bản [`tools/captures/sd11_dai_buff_luot_ban.gd`](../../tools/captures/sd11_dai_buff_luot_ban.gd); ảnh trong `captures/2026-12-10/buff/` (sáu trạng thái ở 960×540 và 640×360, tờ cắt 3× `buff-chi-tiet.png`).

Tham khảo pattern: lịch sử lá đã đánh của Hearthstone, người chơi xem lại đối thủ vừa đánh gì ở lượt cuối ([wiki](https://hearthstone.wiki.gg/wiki/Gameplay), [bàn luận lịch sử lá](https://outof.games/news/9547-card-game-clients-need-proper-replay-tools/)); dải buff/debuff đặt sát thanh người chơi của Smite ([HUD](https://smite.fandom.com/wiki/File:HUDChat.png)). Không tìm được nguồn công khai về cách Gunny, Worms hay Gunbound hiện đạo cụ đối thủ vừa dùng.

**Bản 2 (tối giản, người dùng chốt 2026-12-10):** chỉ hiện buff, bỏ huy hiệu ghế, chữ "Đang bật"/"Đã bắn" và đổi phía theo ghế, vì tấm "Đến lượt" góc trên trái đã cho biết ai bắn.

### 1. Giao diện gồm gì

Một dải trên dock, luôn ở cùng chỗ dải "Đang bật" cũ (x = 166), cao 34 px, bo 12 px, nền `DOCK_FILL`, viền vàng nhạt `RAGE_COLOR`. Bên trong chỉ có icon buff 28 px cách 32 px, đệm 4 px hai đầu; dải dài theo số buff.

### 2. Chức năng ra sao

| Trạng thái | Hiển thị | Ai thấy |
| --- | --- | --- |
| Đang chọn | Icon buff người đang ngắm đã chọn | Như hiện tại |
| Vừa bắn (0–0,24 s) | Dải phồng 1,1 lần rồi về cỡ thật, vòng trắng lan ra từ viền và mờ đi | Cả hai bên |
| Đạn bay, nổ | Giữ nguyên dải đã khóa | Cả hai bên |
| Phát Nộ | Thêm quầng và viền vàng bao ngoài dải; icon Nộ là đĩa vàng với tia sét trắng viền xanh đậm, cùng màu hào quang | Cả hai bên |
| Hết lượt | Mờ dần và tụt 6 px trong 0,18 s | |

Di chuột lên icon hiện tên buff (tooltip như hiện tại, Nộ là "Nộ (Pow)").

### 3. Có khớp thiết kế hiện tại không

| Chức năng trong concept | Skyline hiện tại | Lệch | Ghi chú |
| --- | --- | --- | --- |
| Dải buff đang chọn | `_build_buff_panel`, `_refresh_buffs` | **Khác** | Bỏ chữ "Đang bật" |
| Buff giữ lại sau khi bắn | Dải ẩn khi đạn rời nòng | **Thiếu** | `MatchRules` cần lưu danh sách buff đã khóa của phát bắn tới hết lượt (Khiên, Nộ, đạo cụ đã tiêu) |
| Icon Nộ | Chữ "Nộ" | **Khác** | Icon vẽ bằng code, dùng màu `PowAura` |
| Chuyển động khóa, rời | `_pop_in` khi hiện | **Khác** | Thêm vòng khóa và mờ khi rời |

### 4. Đồ họa làm bằng cách nào

Toàn bộ là `StyleBoxFlat` và vẽ bằng code: khung, quầng Nộ, vòng khóa (`draw_style_box` với `expand_margin` tăng dần). Icon đạo cụ dùng ảnh có sẵn trong `art/items/illustrated/`. Icon Nộ vẽ bằng `LightningBolt`, không cần tài sản mới.

### 5. Màu sắc và phong cách

Nền `#283b53`, viền vàng nhạt `#ffcb70`; Nộ dùng `PowAura.GOLD` `#ffc21f`, sét trắng viền `#1747c4`. Không dùng màu làm tín hiệu duy nhất: mỗi buff có hình riêng và tooltip.

### 6. Prompt chuẩn để tích hợp

> Trong `ui/match_hud.gd`, thay dải "Đang bật" bằng dải buff của lượt bắn theo concept bản 2 ở `docs/design/pow-buff-strip-prompt.md` và kịch bản `tools/captures/sd11_dai_buff_luot_ban.gd`: chỉ icon, cùng vị trí, không chữ. Trước đó, thêm vào `battle/match_rules.gd` trạng thái chỉ đọc "buff của phát bắn" (đạo cụ đã tiêu, Khiên, Nộ), ghi khi bắn và xóa khi đổi lượt, có test trong `tests/match_rules_items.gd`. HUD đọc trạng thái này: đang ngắm hiện buff đang chọn, sau khi bắn khóa lại cho cả hai bên, vòng khóa 0,24 s, rời 0,18 s, phát Nộ có quầng vàng. Icon Nộ vẽ bằng code từ màu `PowAura`. Kiểm ở 960×540 và 640×360, không đè thước lực, nút "?", minimap; `ui_smoke` đạt. Dừng ở bản nháp ingame trong `captures/` (Cổng B) chờ duyệt.

## Đã tích hợp (2026-12-10, Cổng B đã duyệt)

- Luật: `MatchRules.shot_buffs` (mã đạo cụ, `BUFF_GUARD`, `BUFF_RAGE`) ghi ở `fire()` qua `_lock_shot_buffs()`, xóa ở `_pass_turn`; test `_check_shot_buffs` trong `tests/match_rules_items.gd`.
- HUD: `ui/match_hud.gd` bỏ chữ "Đang bật"; `_refresh_buffs` đọc lựa chọn khi ngắm, đọc `shot_buffs` khi đạn bay; `_lock_buffs` (phồng 1,1 và vòng trắng 0,24 s), `buff_pow_halo` cho phát Nộ, `_leave_buffs` (mờ và tụt 6 px trong 0,18 s, giữ icon cuối). Icon Nộ ở `ui/rage_icon.gd`.
- Ảnh Cổng B: `tools/captures/sd11_dai_buff_luot_ban.gd` → `captures/2026-12-10/buff/` (`buff-01`…`07`, `dong-ho-01`…`03`, `buff-chi-tiet.png`). `match_rules_items`, `ui_smoke` đạt.
