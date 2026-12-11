# SD-11 · Vệt chém tím khi nhả Pow Búa Minotaur · Bản nháp cổng B

Phương án 1 (người dùng chọn 2026-12-11): khi nhả Pow, Búa Minotaur vẽ `art/equipment/arsenal/minotaur/vet_chem.png` (ảnh và nhịp 0,12 s đã duyệt ở cổng B Minotaur cũ) **thay** vệt vung trắng `swing-1`/`swing-2` của dải ném MB-19. Đòn thường giữ vệt trắng.

- Mốc trong [`moc.json`](moc.json): tâm ảnh ở (29; −18,5) đơn vị trận tính từ chân, xoay 35°, 0,17 đơn vị/px (dây cung ≈ 26 đơn vị, trùng cung vệt trắng từ ngang mắt (≈19,7; −26,3) xuống (≈38,5; −7,5)). Hướng trái lật theo nhân vật.
- Nhịp: hiện từ lúc nhả (thả 0 ms), alpha giảm tuyến tính về 0 ở 120 ms, kéo qua khung theo đà. Vẽ sau tay gần, đầu nhân vật đè lên đầu trái của vệt như vệt trắng.
- Code nháp trên nhánh `sd-11/minotaur-vet-chem`: `HandLayer.draw_pow_slash`, nhánh vẽ trong `_draw_hand_layer` khi `hold.hand.pow_slash` có mặt. Kịch bản [`chup-vet-chem.gd`](chup-vet-chem.gd) bơm `pow_slash` lúc chạy, chưa sửa catalog.
- Ảnh: `nhip-minotaur-{thuong,pow}.png` (×2, ba bộ đồ), `co-that-{960,640}.png`, `nem-minotaur-vet-chem.gif` (30 fps), `nem-minotaur-vet-chem-cham4.gif` (quanh lúc nhả, chậm 4 lần).

Sau duyệt: thêm `pow_slash` vào `hold.hand` của `weapon_minotaur`, test trong `tests/avatar_layers.gd`, cập nhật bộ nhớ và tiến độ.
