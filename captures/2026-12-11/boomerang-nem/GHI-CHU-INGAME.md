# SD-11 · Boomerang trên dải ném MB-19 · Bản nháp cổng B

Ảnh, đạn, nổ và Pow của Boomerang đã duyệt ở A1/A2 ([ghi chú A2](../../2026-12-10/vu-khi-boomerang/out/a2/GHI-CHU-A2.md)). Bản này chỉ làm lại cơ chế ném theo lớp tay đè MB-19, như Búa Minotaur. Chưa sửa `art/` hay `equipment/catalog.json`: kịch bản [`chup-boomerang.gd`](chup-boomerang.gd) bơm ảnh `sprite/` và mục `weapon_boomerang` lúc chạy.

## Ảnh

- [`xuat-sprite.py`](xuat-sprite.py) lấy ảnh cầm vòng 2b (từ A1 dáng B và B Pow v1) và tờ nổ A2 nền xanh lá.
  - Thu về 0,111 đơn vị trận/px như Búa Minotaur: Thường 220×211 (dài 24,42), Pow 222×235 (bay 26,07, cầm 20,86).
  - Làm đậm viền: Thường 7 px ảnh (≈1,55 px màn hình), Pow 7,5 px (≈1,7 khi bay, ≈1,33 khi cầm). Chuẩn MB-20 là 1,2–2,0.
  - Tám khung nổ tách nền, khung Pow lớn nhất rộng 66 đơn vị. Hai vệt bay hồng và hồng-vàng.
- Mốc trong `sprite/moc.json`. Thông số cầm và bay trong [`moc-cam.json`](moc-cam.json).

## Cầm và ném

- Dải ném như Pháo và Minotaur (`MOTION` 0,23 / 0,13 / 0,25 s). Lúc nghỉ, Boomerang đeo lưng kiểu `kit` (nghiêng như Minotaur), rút ra tay theo dải.
- Thường cầm đầu một cánh, góc 60°, chữ Y treo trước ngực dưới cằm.
  - Góc dựng lên như A2 (−80°) bị đầu che gần hết, vì nắm tay MB-19 nằm dưới cằm.
  - Ở hai khung lấy đà, Boomerang vẽ đè đầu (`over_head`) như Minotaur.
- Pow (`pow_morph`): rời lưng là Boomerang thường, tới tay (0,23 s) mới đổi.
  - `pow_assemble` 0,25 s: ảnh Pow tách bốn góc quanh tâm, mỗi thùy bắt đầu ở xa và xoay lệch, rồi bay vào khớp lại (giảm tốc bậc ba). Xong lúc 0,48 s.
  - Pow cầm ở 40° (`turn` −20 so với Thường), thùy thành hình X.
  - Khi giữ lực, Pow ở khung lấy đà 2 nằm trên má, che phần lớn mặt (như đầu bò Minotaur).
- Nhả dùng vệt vung trắng chung.

## Bay, nổ, hố

Vẽ ngay trong kịch bản, chưa nối `battle_weapon_art.gd`.
- Thường xoay 2 vòng/s, Pow 4 vòng/s, thuận chiều kim đồng hồ khi bay sang phải.
- Pow có quầng hồng đứng yên, bán kính 0,67 lần cạnh dài.
- Vệt 0,12 s: hồng (Thường), vàng (Pow).
- Nổ bốn pha, Thường 0 / 0,08 / 0,18 / 0,32 – 0,46 s, Pow 0 / 0,12 / 0,20 / 0,42 – 0,58 s. Pha cuối mờ 58 %.
- Hố bán kính 24 cho cả hai dạng.

## Tệp

- `nhip-thuong.png`, `nhip-pow.png`: từng khung, ba bộ đồ.
- `co-that-960.png`, `co-that-640.png`: cỡ thật.
- `bay-no.png`: đường bay, nổ và hố.
- `nem-boomerang.gif` (30 fps), `nem-boomerang-cham4.gif` (bung cánh và nhả, chậm 4 lần), `bay-no-boomerang.gif`.

## Code nháp (nhánh `sd-11/boomerang-nem`)

- `MOTION.boomerang`.
- `WeaponArt.ITEMS.boomerang` (kiểu `kit`, cỡ 24,42).
- `held_pow.turn`.
- `pow_assemble`: `HandLayer._draw_assembling`.

## Đã tích hợp (2026-12-11)

Người dùng duyệt bản nháp. Nhánh `sd-11/boomerang-nem`:
- Ảnh vào `art/equipment/arsenal/boomerang/` và `arsenal/boomerang.png` (mipmap). Hai vệt `vet_*.png` không dùng: vệt bay vẽ bằng đường như bản nháp.
- `weapon_boomerang` vào catalog và `DEMO_WEAPONS`, số liệu như kịch bản nháp. Thứ tự chỉ số Công 145, Thủ 25, Nhanh 145, May 145 theo Template 7035.
- `WeaponArt.boomerang_shot`, `boomerang_blast` và nhánh Boomerang trong `trail_point`. `arena.gd` không đổi.
- Test `avatar_layers` (`_check_boomerang`), `match_rules_items`, `ui_smoke`.
- Ảnh kiểm sau tích hợp ở `tich-hop/`: dải tay từ `tools/captures/sd11_mb19_tich_hop.gd`, đạn và nổ vẽ bằng `WeaponArt` thật (`bay-no-game.png`).
- `chup-boomerang.gd` bơm thêm một mục `weapon_boomerang`. Sau khi tích hợp, bỏ dòng `weapons.append(...)` trước khi chạy lại.
- Còn: thêm vào bảng quay rương (SD-18).
