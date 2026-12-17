# SD-02 · C0b · Khóa phong cách V2.5

Cổng A, chờ duyệt. Giữ góc nhìn, vị trí và dấu hiệu nhận diện của chín công trình Skyline. Giữ sprite và khóa phong cách nhân vật hiện có.

## Khối tiếng Anh · Công trình và khung

```text
Original 2D casual game art for Skyline Duel. Preserve its silhouettes, camera and
landmark placement. Use rounded volumes and a single upper-left sun, with three
broad value tiers softly blended within large surfaces. Give shadow planes a
subtle sky-blue fill. At a 1920x1080 lobby frame, aim for 1.5–2 px of outer edge
(4–5 px at 1024 source for a building shown about 400 px wide). Tint each edge
with the material's shadow hue. Fade or lose it on upper-left lit contours.
Interior seams are about half as wide and disappear in bright areas. Use a
narrow sunlit rim on less than one quarter of the perimeter.

Keep amethyst and cream arena canvas with teal pennants and banners. Keep
terracotta roof, orange fire, blue-gray anvil and brass gear on the forge.
Use jewel-tone accents, cream stone and warm metal highlights. Keep foliage,
flowers and pebbles at ground level. Preserve larger, clean architectural
surfaces. Keep gold-colored pixels to 8–14% of the visible building area.
Use 65–75% median lit HSV saturation as the default for colorful buildings;
the C0b arena intentionally leaves pale stone and cream canvas as large surfaces.

Render UI frames straight-on. Keep the avatar plate behind the portrait and
an inner ring around it. Place accents at corners or ends, and reserve
uniform stretches in the wallet, dock tray and primary button for nine-slice.
Use deep teal, warm wood, and a tangerine primary face. Target 15–25% gold-
colored pixels over the strip. Keep the locked tile desaturated with a
readable lock. Render without words, digits, logos or borrowed shapes.
```

## Khối tiếng Anh · Nền đảo

```text
Paint original Skyline Duel floating-island terrain with the existing layout
as a coordinate lock. Preserve coastline, altitude breaks, cream stone
footpath routing, plaza dimensions, fountain anchor and lawn boundaries.
Leave quiet flat terrain beneath every building footprint and around label
anchors. Use saturated grassy planes, yellow-green in sunlight and deeper
green in shadow. Give cream paths softly shaded edges and sparse joints.
Cluster round tree canopies along the island rim, with upper-left highlights
and small rose, violet and yellow flowers. Layer two or three strata of
mauve and blue-gray rock with soft clouds and light mist under the cliff.
Use thinner outlines than buildings, lost edges in lit areas and almost no
linework on grass or paths. Paint near-to-far depth with color and values.
Leave the fountain as the plaza prop. Keep the plate free of buildings,
characters, text, logos and UI. Check label contrast at 960x540 and 640x360.
```

## Chỉ tiêu và số đo trên mẫu

Các số bên dưới lấy từ [do-so.txt](do-so.txt). Tỉ lệ vàng dùng HSV của brief, gồm cả màu lửa lọt vào ngưỡng. S là trung vị trên các pixel có V ≥ 0,25.

| Mẫu V2.5 | Vàng | Tối | S trung vị | Đối chiếu |
| --- | ---: | ---: | ---: | --- |
| Sân Đấu | 10,84% | 0,04% | 41,59% | Vàng đạt 8–14%. S thấp hơn 65–75% vì vòm, bậc, cột và múi kem chiếm diện tích lớn. Giữ mảng kem để đọc mái tím xen kem và phân biệt đá với kim loại. |
| Xưởng Rèn | 8,47% | 0,02% | 72,82% | Đạt hai dải. Màu gạch và mái cam đỏ mạnh hơn V2. |
| HUD | 13,10% | 8,79% | 78,95% | Thấp hơn mục tiêu vàng 15–25% 1,90 điểm %. Sau lượt chỉnh, mặt nút cam đỏ và vành mảnh đưa vàng từ 28,14% xuống 13,10%. Giữ bản này để duyệt mức vàng trước khi dày vành. |
| Nền đảo | 1,81% | 1,38% | 71,06% | Nền V2 dùng ảnh hiện tại, S 52,24%. Nền V2.5 tăng sắc độ ở cỏ và tán, giữ lát đá kem và bóng vách xanh tím. |

Viền 1,5–2 px, nét trong bằng khoảng nửa viền ngoài và rim dưới 25% là mục tiêu vẽ. Trên mẫu raster, cạnh sáng thường hòa thẳng vào nền và đường phân mảng thường là bóng chuyển sắc. Số HSV không chứng thực được bề dày viền hay độ dài rim. Rà theo tỷ lệ thật trước khi khóa các thông số này cho C1.

## Phân tích concept Sảnh

1. **Thành phần.** Nền gồm mép trái đảo, vách, đường, cây, các bãi trống và đài phun. Hai công trình mẫu cùng năm mảnh HUD gồm avatar, ví, nút cột phải, dock và nút chính.
2. **Chức năng.** Nền dẫn mắt theo đường vào quảng trường và tách điểm bấm của công trình. HUD dành diện tích cho hồ sơ, số dư, điều hướng và Đấu ngay. Dấu cộng là hình minh họa.
3. **Đối chiếu Sảnh hiện tại.** Giữ vị trí sprite và nhãn hiện hành. Các khúc đường gần chân Xưởng và bãi tập có thay đổi cục bộ khi bỏ công trình để vẽ nền. Điểm nối sang phần đảo cũ cần khớp hình học nếu mở toàn đảo. HUD V2.5 trình riêng, bản ghép giữ HUD của ảnh chụp.
4. **Cách dựng.** Vùng cắt x=60, y=80, w=560, h=400 ở 960×540, tương đương (90,120)–(930,720) trên WebP. Hai ô vẽ nguồn 1123×1401 nối rồi thu về 1680×1200. Sprite ghép theo `layer_rect`. Nhãn lấy màu và mặt chữ từ ảnh Godot C0 bằng mặt nạ raster. Dải HUD minh họa vùng có thể kéo giãn, kiểm 9 mảnh thực tế thuộc đợt kế.
5. **Màu và phong cách.** Cỏ chuyển vàng lục sang lục đậm, cây phủ dày ở mép, vách xanh tím và chân vách có sương. Sân Đấu tím–kem và xanh ngọc, Xưởng cam đỏ, HUD xanh ngọc đậm, gỗ ấm và gờ vàng.
6. **Prompt bàn giao.** Dùng hai khối tiếng Anh phía trên nếu V2.5 được duyệt. Bám tọa độ đường, mép đảo và đài phun của Skyline. Chừa nền phẳng sau công trình và nhãn, giữ chín hình dáng quen thuộc. Dựng khung HUD theo mảnh ở C2 và để Godot vẽ chữ. Trình ảnh nguồn và ảnh ghép ở 960×540 và 640×360 tại cổng A. Dừng chờ duyệt trước bản nháp Godot ở cổng B.
