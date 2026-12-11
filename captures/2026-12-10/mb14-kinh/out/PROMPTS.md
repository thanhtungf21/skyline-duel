# Prompt ImageGen · SD-11 MB-14 · Kính Tròn

Hai lượt dùng ImageGen tích hợp, mỗi lượt một ma-nơ-canh và một ảnh atlas cũ cùng góc.

## Ngang quay phải

```text
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.

Edit Image 1 by adding only Kính Tròn, a round bronze-gold eyeglass frame, to the approved right-facing mannequin on head_side.png, 1479×1464 px. Use the second attached image only for the exact legacy glasses design. The origin is (0,0) at top left, X right and Y down. Neck (700,1060), skull top y=366, eye (922,790), ear (605,862). Center the single visible rim at (922,804), near 248 px tall with perspective width near 210 px, lying beneath the eyebrow. Far lens completely hidden by face. A small gold curved bridge at the front facial edge about (1040,795). Square gold hinge with one round rivet at (801,790), slim gold arm back to (605,810), brown temple curving down behind the ear, ending around (570,855). Bronze gold, bright yellow upper-left metallic highlight, cocoa outlines as legible as the reference hair stroke. Maintain proportions and canvas padding, flat clean outlines and one cel shadow. Export full resolution, at least 1479×1464. Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through. Preserve source alpha instead of the generic green style-lock background. No glare, extra outlines, numbers, guide lines, hair, clothes or labels. Return a single fitted composite.
```

## Chính diện

```text
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.

Edit Image 1 by adding only Kính Tròn, a round bronze-gold eyeglass frame, to the approved front-view mannequin on head_front.png, 1705×1625 px. Use the second attached image only for the exact legacy glasses design. The origin is (0,0) at top left, X right and Y down. Eye-line midpoint (852,895), face rectangle (406,406,893,813). Equal circular lenses centered at (686,895) and (1018,895), diameter near 274 px, connected with the small upward-arched gold bridge centered around (852,878). The little square gold hinges with one round rivet each connect the outer rims toward the head edges about (522,895), (1183,895). Brown temple sections recede behind the edges with at most tiny visible ends. Keep eyebrow arcs clear above the rims. Bronze gold, bright yellow upper-left metallic highlight, dark cocoa outlines with the visual thickness of the original hair on Model B. Export full resolution, at least 1705×1625. Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through. Preserve source alpha instead of the generic green style-lock background. No glare, extra outlines, numbers, guide lines, hair, clothes or labels. Return a single fitted composite.
```

## Lượt 2 · yêu cầu ảnh nguồn lớn hơn

Cùng hai cặp ảnh và hai prompt trên, nối thêm đoạn sau vào từng prompt.

```text
Output at high resolution, 2048 × 2048 pixels or higher. If exact canvas dimensions are unavailable, place the original composition in the high-resolution frame preserving its proportions and all padding. This must be a true native high-res render, with both image axes at least 2048 px.
```

| Góc | Lượt 1 | Lượt 2 | Canvas chuẩn |
| --- | --- | --- | --- |
| Ngang | 1261×1247 | 1254×1254 | 1479×1464 |
| Chính diện | 1284×1225 | 1284×1225 | 1705×1625 |

Ảnh ImageGen gốc nằm trong `glasses_round/imagegen/`. Cả hai lượt xuất khung nhỏ hơn ma-nơ-canh. Concept trình duyệt vẽ lại dựa trên hai góc ImageGen và atlas, ngay trên canvas chuẩn. Không phóng ảnh nguồn và không thay pixel đầu ngoài phần gọng che.

# Prompt ImageGen · SD-11 MB-14 · Kính Lam

Hai lượt dùng ImageGen tích hợp. Mỗi lượt đính kèm một ma-nơ-canh và atlas Kính Lam cùng góc.

## Ngang quay phải

```text
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.

For this mannequin composite preserve the original source alpha instead of the generic green background. Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through. Origin at top left, X right and Y down. Image 1 is the exact mannequin edit target. Image 2 is the legacy glasses shape reference. Use teal-blue jade rims (#337b9c main tone, dark teal outline, light blue top-left highlight), square gold hinges with round rivets, and a brown temple end behind the ear where visible. Return a single full-canvas fitted composite without glare on the lenses, labels, guides or new accessories.
Add Kính Lam to the right-facing head_side.png, 1479×1464 px. Neck (700,1060), skull top y=366, eye (922,790), ear (605,862). The sole visible rounded-rectangle opening centers at (930,803), inner 210×152, with gently bowed sides and slightly narrower bottom, 30 px rim. Hide the far lens. Preserve small bridge near (1057,795), gold riveted hinge on the outer rim toward the ear, slim blue arm crossing (623,823), and curved brown end behind the ear. Keep the brow legible. Export at least 1479×1464, ideally the exact canvas.
```

## Chính diện

```text
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.

For this mannequin composite preserve the original source alpha instead of the generic green background. Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through. Origin at top left, X right and Y down. Image 1 is the exact mannequin edit target. Image 2 is the legacy glasses shape reference. Use teal-blue jade rims (#337b9c main tone, dark teal outline, light blue top-left highlight), square gold hinges with round rivets, and a brown temple end behind the ear where visible. Return a single full-canvas fitted composite without glare on the lenses, labels, guides or new accessories.
Add Kính Lam to head_front.png, 1705×1625 px. Eye-line midpoint (852,895), face rectangle (406,406,893,813). Two gently rounded rectangular openings centered at (687,892) and (1017,892), inner 209×166 each, 32 px rims. A slim jade-blue bridge arches through (852,876), same color as the rims, with square gold riveted hinges at (533,892) and (1171,892). Keep temple ends subtle and brows legible. Use jade blue instead of the old navy reference color. Export at least 1705×1625, ideally the exact canvas.
```

| Góc | Kích thước ảnh sinh | Nguồn |
| --- | --- | --- |
| Ngang | 1261×1247 | [Ảnh sinh](glasses_lam/concept/imagegen-lam-ngang.png) |
| Chính diện | 1284×1225 | [Ảnh sinh](glasses_lam/concept/imagegen-lam-thang.png) |

Concept vẽ lại trên hai canvas chuẩn theo ảnh sinh và atlas Kính Lam.


# Prompt ImageGen · SD-11 MB-14 · Kính Dạ Hội `glasses_gala` (thay Kính Tím)

Đổi thiết kế: Kính Tím cũ bỏ, ô số 2 của `ProfileArt.GLASSES_IDS` (đang `glasses_purple`, đổi thành `glasses_gala` khi tích hợp) thành mắt mèo dạ hội gọng đỏ mận viền vàng, đá hồng ở hai đầu cánh. Người dùng chốt 2026-12-10: tên **Kính Dạ Hội**, `item_id` và `appearance_id` `glasses_gala`. Hai lượt ImageGen, mỗi lượt một ma-nơ-canh và atlas Kính Tím cùng góc làm ảnh tham chiếu tư thế, cỡ.

## Ngang quay phải

```text
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.

For this mannequin composite preserve the original source alpha instead of the generic green background. Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through. Origin at top left, X right and Y down. Image 1 is the exact mannequin edit target. Image 2 is a pose and scale reference only (the glasses in it are being REPLACED by a new design). Design: evening-gala cat-eye glasses (kính dạ hội), a glamorous film-star silhouette that looks nothing like round or rectangular frames: upswept winged outer corners, lower rounded inner corners. Deep ruby-wine frame (#8c1f3f main tone, dark wine outline, light rose highlight top-left), thin gold inner trim line along the lens edge, and one round pale-pink rhinestone (about 26 px across, white sparkle dot) set at each winged outer corner. Gold hinge at the wing tip. Return a single full-canvas fitted composite without glare on the lenses, labels, guides or new accessories.
Add the cat-eye glasses to the right-facing head_side.png, 1479×1464 px. Neck (700,1060), skull top y=366, eye (922,790), ear (605,862). The sole visible lens opening is centered near (930,803), inner about 205×140, shaped as a cat-eye: lower front (nose-side) corner rounded, the back (ear-side) upper corner swept up and back like a wing, top edge rising toward the wing, bottom edge nearly flat. 30 px rim. The pupil and iris must stay inside the clear opening. Hide the far lens. Small gold bridge near (1057,795). Gold hinge and rhinestone at the wing tip near (700,760). Slim wine arm continues from the hinge past (623,823) to the ear, with a short curved wine end behind the ear. Keep the brow legible and do not let the wing reach the hair line. Export at least 1479×1464, ideally the exact canvas.
```

## Chính diện

```text
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.

For this mannequin composite preserve the original source alpha instead of the generic green background. Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through. Origin at top left, X right and Y down. Image 1 is the exact mannequin edit target. Image 2 is a pose and scale reference only (the glasses in it are being REPLACED by a new design). Design: evening-gala cat-eye glasses (kính dạ hội), a glamorous film-star silhouette that looks nothing like round or rectangular frames: upswept winged outer corners, lower rounded inner corners. Deep ruby-wine frame (#8c1f3f main tone, dark wine outline, light rose highlight top-left), thin gold inner trim line along the lens edge, and one round pale-pink rhinestone (about 26 px across, white sparkle dot) set at each winged outer corner. Gold hinge at the wing tip. Return a single full-canvas fitted composite without glare on the lenses, labels, guides or new accessories.
Add the cat-eye glasses to head_front.png, 1705×1625 px. Eye-line midpoint (852,895), face rectangle (406,406,893,813). Two cat-eye openings centered at (687,892) and (1017,892), inner about 222×151 each, mirrored: inner (nose) corners rounded and lower, outer (temple) corners swept up about 30 px above the eye line like wings, 32 px rims. A short gold bridge at (852,880). Gold hinge and a pale-pink rhinestone at each wing tip near (545,850) and (1159,850). Keep temple ends subtle and brows legible; wing tips stay below the brow line. Export at least 1705×1625, ideally the exact canvas.
```

### Hai lượt thực tế · 2026-12-10

Hai khối prompt ngay trên là nguyên văn đã gửi qua ImageGen tích hợp, với nền trong suốt bật cho cả hai lượt.

| Lượt | Ảnh 1 · Ma-nơ-canh sửa | Ảnh 2 · Chỉ lấy tư thế và cỡ | Kết quả |
| --- | --- | --- | --- |
| Ngang | `art/equipment/body/chuan/fit/head_side.png` | `tham-chieu/glasses_purple-atlas-ngang.png` | [1261×1247 px](glasses_gala/concept/imagegen-gala-ngang.png) |
| Chính diện | `art/equipment/body/chuan/fit/head_front.png` | `tham-chieu/glasses_purple-atlas-thang.png` | [1284×1225 px](glasses_gala/concept/imagegen-gala-thang.png) |

Hai ảnh nhỏ hơn canvas chuẩn. Gọng trình duyệt được vẽ lại theo dáng cánh, gọng đỏ mận, viền vàng và mặt đá của ảnh sinh, ngay trên canvas gốc. Hai ảnh sinh giữ nguyên kích thước.
