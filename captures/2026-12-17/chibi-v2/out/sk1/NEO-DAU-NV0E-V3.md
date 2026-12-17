# SD-11 · MB-22 · Neo đầu SK1 trên NV0e V3

Đo trên PNG 1200 × 1800, gốc ở góc trên trái. Trái/phải tính theo người xem. Sọ, cằm và ổ cổ giữ các mốc kết cấu SK1. Canvas, tỉ lệ và thứ tự lớp của đầu giữ nguyên.

| Mốc | Nam (trái / phải) | Nữ (trái / phải) |
| --- | --- | --- |
| Tâm tròng | (529, 552.5) / (671.5, 552.5) | (530, 548.5) / (672.5, 549) |
| Mép trên mày | (516, 472) / (687.5, 471) | (509, 449) / (690, 449) |
| Đỉnh tai (ước lượng) | (435, 532) / (760, 532) | (442, 542) / (750, 542) |
| Dái tai (ước lượng) | (451, 632) / (741, 632) | (458, 632) / (735, 632) |
| Cầu kính | (600.25, 552.5) | (601.25, 548.75) |
| Neo nón | (600, 471) | (600, 449) |
| Ổ cổ | (600, 751) | (600, 751) |

- Tâm tròng là trung điểm hộp bao của các mốc đường viền IRIS trong [script V3](../nv0e-v3/dung-nv0e-v3.py). Alpha tròng chứa cả hệ số hòa màu nên hộp pixel alpha ≥128 có thể lệch, nhất là mắt phải nữ.
- Mày lấy trung điểm ngang của hộp alpha ≥128 và hàng trên cùng. Tai ước lượng trên [lưới nam](luoi-do-nv0e-v3-nam.png) và [lưới nữ](luoi-do-nv0e-v3-nu.png), với đầu tách tóc. Ổ cổ là mốc ghép Áo.
- Tóc giữ trục x600 và mép mái NV0e V3, lọn giữa nam tới y527, mái nữ tại y484. Nón bám neo mày và biên đầu. Kính bám cầu kính và hai tai. [Dữ liệu SK1](skeleton-avatar.json)
- Lưới đo và tờ NV1 dùng để duyệt concept. Kiểm khớp từng sprite và render Godot ở cổng B sau khi duyệt.
