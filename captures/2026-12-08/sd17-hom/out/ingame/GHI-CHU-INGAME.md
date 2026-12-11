# SD-17 · Cổng B · Hòm may mắn

Hướng A lấy từ [ảnh nguồn cổng A](../concept/nguyen-ban-A.png). Hai ảnh RGBA 192×192 dùng chung tỉ lệ và cùng mép đáy tại y = 186 (tọa độ biên, hàng ảnh cuối là 185). Hình đóng rộng 167×142 px, hình mở rộng 171×180 px. Biên trong suốt tối thiểu 6 px, tính đến mép hộp alpha.

## Ảnh Godot

| Trạng thái | 960×540 | 640×360 |
| --- | --- | --- |
| Đạo cụ › Hòm, ba món trong cùng lưới | [960](01-dao-cu-hom-960.png) | [640](01-dao-cu-hom-640.png) |
| Chưa có hòm, sprite đóng ở độ đục 40% | [960](02-chua-co-hom-960.png) | [640](02-chua-co-hom-640.png) |
| Đang có 13 hòm, sprite đóng | [960](03-dang-co-hom-960.png) | [640](03-dang-co-hom-640.png) |
| Sau Mở 10, sprite mở và đủ mười ô kết quả | [960](04-mo-10-960.png) | [640](04-mo-10-640.png) |

Kích thước xấp xỉ của hình, tính bằng hộp alpha ở tỉ lệ vẽ của từng khung:

| Vị trí | 960×540 | 640×360 |
| --- | ---: | ---: |
| Thẻ Cửa hàng | 52×44 px | 35×29 px |
| Bệ gỗ, hòm đóng | 121×103 px | 80×68 px |
| Bệ gỗ, hòm mở | 124×130 px | 82×87 px |

Thẻ dùng ô mục tiêu 56 px và giữ khoảng đệm của cặp đóng–mở. Vì vậy hình đóng chiếm khoảng 52 px ngang ở bản 960. Trên bệ gỗ, 130 px là chiều cao bản mở. Hai ảnh có hàng đáy trùng nhau và bản mở phủ gần hết bệ gỗ. Hòm đỏ cam và khóa mây vẫn phân biệt được với rương vàng trên lưới ở 640×360. Dòng tỉ lệ và ô kết quả hiển thị các món rơi theo bảng hiện tại.

Tái chụp bằng [kịch bản SD-17/SD-18](../../../../../tools/captures/sd17_sd18_gate_b.gd) qua Xvfb:

```sh
SKYLINE_XVFB="$HOME/.local/opt/xvfb" tools/capture-script.sh res://tools/captures/sd17_sd18_gate_b.gd captures/2026-12-08/sd17-hom/out/ingame
```

Chờ duyệt ảnh và hai sprite trước khi tích hợp.
