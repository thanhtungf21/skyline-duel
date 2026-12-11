# Cổng B · Đạn Sấm Sét sét giật · Bản nháp ingame

Dựng trên **bản sao dự án**, chưa sửa `battle/` và `equipment/` thật. Thay đổi ở [ban-va-nhap.patch](ban-va-nhap.patch) (hai tệp: `battle/arena.gd`, `equipment/battle_weapon_art.gd`). Ảnh Godot đủ bộ (Cầu Vồng, 960×540 và 640×360) ở [b/](b/). Tờ cắt: [b-nhip-sam-set-960.png](b-nhip-sam-set-960.png) (thường, Pow, ×3, ×3+ST, bốn nhịp giật), [b-640-giam-sam-set.png](b-640-giam-sam-set.png) (640×360, giảm chuyển động).

## Đã dựng

- `WeaponArt.lightning_tail`: đuôi sét gãy khúc bám đường bay thật của từng viên (lấy từ `trail`), lõi trắng, thân xanh, viền xanh sẫm, thu nhỏ về đuôi. Dài 46, Pow 62 đơn vị.
- Dáng đổi 12 lần mỗi giây (`ELECTRIC_TICKS`), đầu đạn đứng yên, độ lệch tăng từ đầu ra đuôi.
- **Nhánh bên màu vàng** (`ELECTRIC`, `ELECTRIC_CORE`, `ELECTRIC_EDGE`), cùng bộ với sét ở nòng và chỗ nổ. Thường 1 nhánh, Pow 2 nhánh dày hơn 25%. Thêm 2–3 đốm sáng dọc đuôi.
- Mỗi viên của Pow và ×3 có đuôi riêng. Vòng vàng +ST giữ nguyên.
- Bỏ đường thẳng `beam_trail` cũ cho Sấm Sét. Pháo vẫn dùng `beam_trail`.
- Giảm chuyển động: giữ cơ chế cũ (chỉ còn chấm tròn, không đuôi).

## Nhận xét

- Đọc là sét ngay ở 640×360: nhánh vàng nổi trên nền trời xanh, viền xanh sẫm giữ được thân xanh.
- Pow ba tia: gần điểm phóng ba đuôi chồng nhau nên rối, tản ra sau nửa giây khi các viên tách. Có thể giảm số nhánh Pow từ 2 xuống 1 nếu muốn gọn hơn.
- Chưa kiểm: bay qua tháp Bến Mây và Mái nhà, quay trái, hiệu năng khi ×3 với +1/+2 chồng nhiều viên.

## Khi tích hợp (sau khi duyệt)

Áp patch vào `battle/arena.gd` và `equipment/battle_weapon_art.gd`, chạy `ui_smoke`, `match_rules_items`, `avatar_layers`, chụp lại bằng `tools/captures/sd11_phao_sam_set_pow.gd` (thêm ca đuôi sét nếu muốn giữ làm kịch bản).

## Đã tích hợp (2026-12-09)

Cổng B đã duyệt. Áp patch vào `battle/arena.gd` (`_draw_lightning_tails`, bỏ `beam_trail` cho Sấm Sét) và `equipment/battle_weapon_art.gd` (`lightning_tail`). Theo góp ý, Pow giảm còn **1 nhánh** (như thường, dài 18). Ảnh sau tích hợp: [tich-hop/](tich-hop/). `match_rules_items` và `avatar_layers` đạt. `ui_smoke` đang lỗi ở phần sảnh và phòng chờ (`lobby.mode`, ô vào phòng) do thay đổi dang dở của phiên khác trong `ui/lobby_hud.gd`, `ui/equipment.gd`, `tests/ui_smoke.gd`, không thuộc hiệu ứng đạn.
