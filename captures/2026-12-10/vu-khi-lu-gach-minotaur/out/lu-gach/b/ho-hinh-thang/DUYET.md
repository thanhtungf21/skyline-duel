# Lu Gạch · Hố hình thang (mẫu để duyệt)

Hố của Lu Gạch đổi từ tròn sang **hình thang nông**: miệng 56 px, đáy 42 px (75% miệng), sâu 24 px, hai thành xiên. Ảnh chụp từ Godot, luật khoét thật (`MatchRules._cut_platform`), nền cầu vồng.

- [Tờ duyệt](ho-hinh-thang-duyet.png): vừa nổ, hai hố sau nổ (thường và Pow, cùng cỡ), sơ đồ so hố cũ và mới.
- Ảnh gốc 960×540 và 640×360 trong [godot/](godot/).
- Pow một viên giữ hố thường (`pow_crater` mặc định 1). Pow ba viên và vật phẩm tỏa nhân 0,7 cả miệng lẫn độ sâu.
- Cách chỉnh: `crater` (nửa miệng) và `crater_depth` trong `combat` của `weapon_brick`; tỉ lệ đáy `TRAPEZOID_FLOOR` trong `battle/match_rules.gd`.
