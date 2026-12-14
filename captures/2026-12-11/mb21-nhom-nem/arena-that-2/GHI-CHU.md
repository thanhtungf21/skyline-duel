# MB-21 tích hợp · Kiểm bằng Arena thật (Claude, 2026-12-11)

Nhánh `sd-11/mb21-quy-nem` (worktree `../skyline-duel-mb21`), mục 1–10 của
[brief tích hợp](../BRIEF-TICH-HOP.md). Script chụp: `captures/2026-12-11/mb21-arena/chup.gd` trong worktree
(Arena thật, Cầu Vồng, Phi công, bước tay theo `MatchRules.STEP`, góc 45°, nhả ở 2,4 s ≈ 60% lực).

- Bảng: `bang-brick.png`, `bang-minotaur.png`, `bang-boomerang.png`, `bang-cannon.png`. Mỗi bảng 4 hàng
  (Thường/Pow × ghế 1/2), 8 nhịp: ngắm, nửa, lấy đà, giữ lực, nhả, theo đà, nửa thu, nằm.
- Từng ca: `<vũ-khí>-<thuong|pow>-ghe<n>/<nhịp>-can.png` (cận ×4) và `-1920.png` (toàn sân).
- `arena-that/<vũ-khí>-thuong-ghe1/hud-960.png`: HUD thật ở 960 lúc quỳ lấy đà (lượt chụp đầu, nhả 0,62 s).

## Kết quả

| Hạng mục | Kết quả |
| --- | --- |
| 4 bộ test | Đạt (`avatar_layers`, `match_rules_items`, `combat_power`, `ui_smoke`) |
| Dáng quỳ, nửa, thu tay | Đúng thứ tự cả 4 vũ khí, 2 ghế, Thường và Pow |
| Che mặt khi lấy đà quỳ | Không che (búa, đầu bò, boomerang Pow, pháo ở trước ngực) |
| Vật đeo lưng khi quỳ | Lu gạch sau lưng, không cắm sàn |
| Khe hở với mặt sân (`GROUND_SINK` 2) | Khít trên Cầu Vồng hai ghế, dáng nằm và quỳ |
| HUD 960 | Thanh HP không chạm mũ, thước ngắm không đè người |
| **Tự trúng đạn** | **Lỗi chặn.** Xem dưới |

## Lỗi chặn: đạn sinh trong hitbox người ném

Mô phỏng headless, Cầu Vồng, góc 45°, lực 0,6:

| Nhánh | Mốc ném loadout | Kết quả |
| --- | --- | --- |
| `main` | (21,4; −8,6) | Bay 99–104 bước, không ai mất máu |
| `sd-11/mb21-quy-nem` | (13,25; −22,25) | Trúng chính người ném sau 3 bước: Lu Gạch −143, Pháo −162, cả hai ghế |

Nguyên nhân: `HITBOX` rộng 28 (nửa 14), mốc quỳ x = 13,25 < 14 và y −22,25 nằm trong cao 42. Đoạn bay đầu tiên
bắt đầu trong hitbox nên `_segment_entry` trả 0, tính trúng ngay. `MatchRules` không miễn trừ người ném. Lỗi có cả
trên nền phẳng, không do xoay dốc. Test hiện tại không bắn thật từ mốc quỳ nên không bắt được.

Cách sửa (chờ người dùng chọn):

1. **Miễn trừ người ném tới khi đạn rời hitbox của họ** (đề xuất). Đạn bay ngược rơi lại vẫn trúng. Đổi luật,
   cần test.
2. Đẩy mốc ném ra ngoài hitbox (x ≥ 15 cục bộ). Không đổi luật, nhưng điểm đạn lệch nắm tay ~2 đơn vị.
3. Thu hẹp hitbox. Đổi cân bằng trận, không đề xuất.

## Ghi chú khác

- Dòng "Tạm dừng" trên HUD 960 do script tắt `_physics_process` để bước tay, không phải lỗi game.
- Lượt chụp đầu `../arena-that/` nhả ở 0,62 s, các nhịp sau nhả hỏng vì cùng lỗi tự trúng. Giữ để đối chiếu HUD 960.
