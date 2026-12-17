# NV2a · Prompt và thao tác

## Nghiên cứu màu và nếp vải bằng ImageGen

Ảnh đầu vào là [T3r](../../nv2/khung/t3r-dang-tran.png) để đọc dáng, [NV0d nam](../nv0d/chinh-dien-nam-ao-phong.png) và [NV0d nữ](../nv0d/chinh-dien-nu.png) để đọc trang phục và nét. Tùy chọn nền trong suốt. [Tờ nghiên cứu](nghien-cuu-chat-lieu.png) dùng để xem khối sáng tối, đường may và nếp. Khớp của tờ nghiên cứu khác T3r nên bản giao vẽ lại theo tọa độ gốc.

```text
Skyline Duel NV2a concept color study, original game art. Use first reference solely for the locked T3r right-facing side-profile silhouette and six poses, and the next two for the approved ivory and teal costume design, cel shading and brown ink. Draw one clean concept sheet of two rows (male above, female below), six columns in this exact order: prone chin resting on two fists, low crawl A reaching forward, low crawl B switching limbs, prone weapon-ready torso without arms, half-kneel leaning forward 50 degrees without arms, upright kneel without arms. Show torso, legs and shoes only, OMIT ALL HEADS to reveal body construction, no weapons, no labels, no background. Keep body unusually short as shown by the gray T3r mannequin in the first reference. Match shoulder, elbow, knee and toe positions to the individual gray silhouettes. Last three have intact short sleeves ending at the shoulder and no bare arms. Both: ivory #FFF1D6 t-shirt with small gold wing embroidery, teal-low sneakers with cream soles, warm peach skin. Male: teal #278986 collar/cuffs, dark teal #245B63 shorts with little brown belt and gold buckle, cream laces. Female: coral #E6786F collar/cuffs, tucked teal #28777A pleated skort with fitted shorts covering upper thighs, coral laces. Keep the skirt folded against gravity and within the same silhouette. Side-view 2D sprite art with smooth contoured lines, textured-free clean crisp cel shading, artform matching the attached NV0d figures. No added props, no gray mannequin, no guide lines. Place all twelve body studies separately in a clearly aligned grid.
```

## Chỉ dẫn dựng thân và ghép đầu

Áp nguyên toàn bộ chỉ dẫn chung vào từng dòng bên dưới. [Brief NV2a](../../NV2-BRIEF.md) và [mục T3r trong SK1](../sk1/PHAN-TICH.md#32-góc-từng-dáng) quy định khung. Script đọc góc và xương SK1, đối chiếu với JSON T3r, rồi dùng tọa độ tuyệt đối của ma-nơ-canh trên canvas 1400 × 800. Nền alpha, chừa sàn y700. Vẽ mặt vải kem hai sắc độ, viền nâu theo vật liệu, nắm bầu, chi xa tối hơn. Vẽ giữ khớp, đè cổ khoảng 16 px vào vùng đầu. Với ba dáng cầm, dừng nét ở tay áo. Ánh sáng từ trên trái, huy hiệu cánh vàng chỉ vẽ phần thấy từ bên. Giày mòng két, đế kem.

| Tệp thân | Chỉ dẫn riêng |
| --- | --- |
| `than-nam_cho-nam.png` | Nằm chống cằm, hai tay liền thân, chân gần co. Cổ và tay áo mòng két, short mòng két đậm, đai nâu khóa vàng, dây kem. |
| `than-nam_cho-nu.png` | Cùng khớp nằm chống cằm, tay thon. Cổ và tay áo san hô, váy ly ép theo hông, quần trong mòng két, dây san hô. |
| `than-bo_a-nam.png` | Bò A tay gần duỗi, gối gần co dưới hông. Tay liền. Viền mòng két, short có đai, dây kem. |
| `than-bo_a-nu.png` | Bò A tay gần duỗi, gối gần co dưới hông. Tay liền. Viền san hô, váy ly ép theo chân co, quần trong che đùi trên, dây san hô. |
| `than-bo_b-nam.png` | Bò B đảo chi gần/xa của A. Tay liền. Viền mòng két, short có đai, dây kem. |
| `than-bo_b-nu.png` | Bò B đảo chi gần/xa của A. Tay liền. Viền san hô, váy ly ép theo hông, quần trong che đùi trên, dây san hô. |
| `than-nam_cam-nam.png` | Nằm cầm ngực nhổm, chân duỗi theo T3r, để trống hai tay. Viền mòng két, short có đai, dây kem. |
| `than-nam_cam-nu.png` | Nằm cầm, để trống hai tay. Viền san hô, váy ly ép theo hông, quần trong, dây san hô. |
| `than-nua-nam.png` | Nửa quỳ, thân nghiêng 50°, hai gối và cẳng chân theo guide, để trống hai tay. Viền mòng két, short có đai, dây kem. |
| `than-nua-nu.png` | Nửa quỳ, thân nghiêng 50°, để trống hai tay. Viền san hô, ly ép theo đùi co, quần trong, dây san hô. |
| `than-quy-nam.png` | Quỳ gần thẳng, gối và giày làm điểm thấp nhất. Để trống hai tay. Viền mòng két, short có đai, dây kem. |
| `than-quy-nu.png` | Quỳ gần thẳng, gối và giày làm điểm thấp nhất. Để trống hai tay. Viền san hô, váy ly ép gọn, quần trong, dây san hô. |

Mỗi ảnh `ghep-*.png` lấy đúng `than-*.png` cùng tên và đầu ngang NV0b-v2 cùng giới. Dùng neo đầu (700, 1060), nhân tỉ lệ 300/732, xoay riêng nằm cầm −4° theo T3r. Ở nằm chờ đặt nắm tay ra trước mặt tại vùng chống cằm. Tờ chồng khung trộn guide 50%. Tờ cỡ chơi giữ cùng mật độ theo H của SK1.

Chạy từ gốc repo bằng Python 3 có Pillow.

```bash
python3 captures/2026-12-17/chibi-v2/out/nv2/dung-nv2a.py
```
