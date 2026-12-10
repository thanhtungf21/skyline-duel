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
