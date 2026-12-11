# MB-6 · Mặt nữ F2 · Cổng B

Dùng mặt F2 mắt lục ngọc đã duyệt ngày 2026-12-10 từ [ảnh khung gốc](../concept/khung-goc/), gồm nhắm, khóc và buồn sau lần sửa ô da. Cắt đúng gốc và thu một nửa bằng bộ lọc BOX có trọng số alpha. Ghép RGB F2 trong vùng mặt với mép hòa khoảng 8 px ở khung gốc. Alpha của từng ảnh xuất lấy trực tiếp từ sprite nam tương ứng, giữ nguyên lớp viền và diện tích trong suốt. Dữ liệu kiểm nằm trong [alpha-check.json](alpha-check.json).

| Sprite nữ | Sprite nam | Cỡ (px) | Pixel alpha lệch |
| --- | --- | --- | ---: |
| `head_female_side.png` | `head_side.png` | 569×534 | 0 |
| `face_female_side_blink.png` | `face_side_blink.png` | 569×534 | 0 |
| `face_female_side_cry.png` | `face_side_cry.png` | 569×534 | 0 |
| `face_female_side_sad.png` | `face_side_sad.png` | 569×534 | 0 |
| `head_female_front.png` | `head_front.png` | 462×465 | 0 |

| Hướng | Gốc và cỡ vùng cắt trên khung gốc | Mốc trên khung gốc | Mốc tương ứng trên sprite |
| --- | --- | --- | --- |
| Ngang | (217, 242), 1138×1068 | Mắt (922, 790), tai (605, 862), cổ dưới hàm (700, 1060), đỉnh sọ y=366 | Mắt (352,5, 274), tai (194, 310), cổ (241,5, 409), đỉnh sọ y=62 |
| Thẳng | (395, 301), 924×930 | Tâm đường mắt (852, 895), vùng mặt (406, 406, 893, 813) | Tâm đường mắt (228,5, 297), vùng mặt (5,5, 52,5, 446,5, 406,5) |

Sau khi thu nửa, mép màu F2 hòa vào RGB của ảnh đang dùng. Tròng mắt có màu ở ảnh thường và buồn. Ảnh nhắm và khóc giữ nét mí đã duyệt. Trong trận 640×360, mũ Phi công và Kính Tròn che bớt nét mi, nên xem tờ biểu cảm để duyệt chi tiết.

- Tờ biểu cảm bốn trạng thái cạnh nam B. [960×540](godot/bieu-cam-ngang-960.png) · [640×360](godot/bieu-cam-ngang-640.png)
- Ảnh Túi, Sảnh và trận Bến Mây ở hai cỡ. [Bảng ảnh chụp](../../toc-nu/ingame/GHI-CHU-INGAME.md#ảnh-godot)

## Sau khi duyệt Cổng B

Claude mở đường model B cho `frame == "female"` qua `ProfileArt.look()` và `StyleB.applies()`. Truyền `frame` đến chỗ chọn bộ đầu chính diện và bộ bốn mặt ngang. Dùng chung thân B, gốc cắt, điểm cổ, mốc mắt và thứ tự lớp với nam. Giữ nhịp biểu cảm hiện hành của MB-16. Ảnh buồn có trong bộ để gọi khi cần. Xem mục tóc T1 trong [ghi chú tóc](../../toc-nu/ingame/GHI-CHU-INGAME.md#sau-khi-duyệt-cổng-b).
