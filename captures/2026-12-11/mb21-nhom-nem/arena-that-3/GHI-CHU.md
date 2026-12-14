# MB-21 tích hợp · Arena thật sau sửa tự trúng (Claude, 2026-12-11)

Người dùng chọn **cách 2**: mốc ném quỳ Phi công (13,25; −24,25) → **(15,0; −24,25)**, ra ngoài `HITBOX` (nửa rộng 14).
Loadout cộng `GROUND_SINK` nên luật nhận (15,0; −22,25). Phân tích lỗi ở [`../arena-that-2/GHI-CHU.md`](../arena-that-2/GHI-CHU.md).

Đổi trong worktree `../skyline-duel-mb21`:

- `art/equipment/body/chuan/hand/hand_layer.json`: `poses.0.throw_release`.
- `tests/avatar_layers.gd`, `tests/match_rules_items.gd`: số mốc mới; test mới `_check_launch_clears_own_hitbox`
  (6 vũ khí cầm tay × Phi công/Nhẫn Giả Gió × Sân Thượng/Cầu Vồng × 2 ghế: mốc ngoài hitbox, bắn thật 6 bước
  không mất máu). Đặt lại 13,25 thì test báo lỗi, đúng như mong đợi.
- `docs/rules/ballistics.md`, `docs/design/body-size-chuan.md`, `MEMORY.md`: số mới và quy tắc mốc ngoài hitbox.

Kết quả: 4 bộ test đạt. Bảng `bang-*.png`: cả 4 vũ khí, 2 ghế, Thường/Pow, đạn rời tay và bay đi, không tự trúng.
Khe hở mặt sân khít. Vệt vung vẽ tại mốc mới, lệch nắm tay 1,75 đơn vị, mắt thường không thấy.
