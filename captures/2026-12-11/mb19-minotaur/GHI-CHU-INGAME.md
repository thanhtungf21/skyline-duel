# Búa Minotaur vào dải ném MB-19 (cổng B, chờ duyệt)

Nhánh `sd-11/minotaur-nem`, worktree `../skyline-duel-mino`. Chụp bằng `tools/captures/sd11_mb19_tich_hop.gd`.

- `hold.hand` ném: góc cầm −30°, mốc lưng (−15,79; −11,16) góc −14,32° (khớp dáng đeo lưng cũ), `over_head` (búa vẽ đè đầu ở hai khung lấy đà), phóng (21,4; −8,6) như Pháo, Lu Gạch.
- Pow: búa rời lưng là búa, tới tay mới hoá đầu bò `dau_bo.png` (cờ mới `pow_morph`).
- Nhịp N1 như Pháo: `MOTION` 0,23 / 0,13 / 0,25.
- Bỏ nhánh `minotaur` cũ trong `_draw_action`.
- Test đạt: avatar_layers (thêm Minotaur), body_fit, match_rules_items, combat_power, art_import, ui_smoke.

Ảnh: `nhip-minotaur-thuong.png`, `nhip-minotaur-pow.png`, `co-that-960.png`, `co-that-640.png`.
Chưa làm: vệt chém tím `vet_chem.png` lúc nhả Pow.
