# SD-11 · Nimbus · Prompt cổng A

Mỗi lớp là một lượt tạo ảnh riêng bằng công cụ ImageGen tích hợp. Các prompt dưới đây là nguyên văn. Phong cách B dùng nét viền tối, tô phẳng và bóng khối giới hạn. Ánh sáng được phân bố theo tâm để lớp có thể xoay. `nguon/` giữ ảnh xanh lá và `lop/` giữ lớp RGBA 768 × 768 để duyệt.

## Cách dựng từng tờ

| Tờ | Nguồn và cách dựng bằng Pillow |
| --- | --- |
| [Lớp xoay](lop-xoay.png) | 10 ảnh ImageGen bên dưới. Tách nền, căn tâm, ghép lên lưới trong suốt và ghi nhãn chiều xoay. |
| [Trên ma-nơ-canh](tren-ma-no-canh.png) | Cùng 10 lớp, chồng dưới thân `body_front.png` D1.3 và đầu `head_front.png` phong cách B, xám hóa bản ghép. Tâm cách đế giày 35% chiều cao. |
| [Chuyển động](chuyen-dong.png) | Với mỗi mốc, xoay từng ảnh RGBA quanh tâm chung qua sáu thời điểm cách đều từ 0 đến ¼ chu kỳ. Chấm và mũi tên do Pillow vẽ. |
| [Ghép với đồ](ghep-voi-do.png) | Dùng mốc 2 và 5, ảnh gốc Phi công, tóc ngắn dưới mũ, mũ Phi công, Kính Tròn, Pháo và Sấm Sét. Mỗi lớp vòng nằm dưới toàn bộ nhân vật và vũ khí. Vị trí đeo chéo là bố trí concept. |
| [Thử nhỏ](thu-nho.png) | Dùng mốc 1, 3, 5 trên nền Bến Mây ở `art/archive/map-cu/skyport.webp`. Ghép mặt sàn theo tọa độ sân lưu trữ. Dùng hình đứng 50 px ở 960 × 540 và 33 px ở 640 × 360, lấy mốc 50 px từ `POW_AURA_HEIGHT` của cảnh trận. |

Chạy `python3 captures/2026-12-15/nimbus/out/concept/dung-to.py` từ gốc repo để dựng lại các tờ.

## Prompt đã gửi ImageGen

### 01-vanh-thuy-trieu

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. One thick narrow ornamental annulus, taking up only the outer quarter of the disc radius, with a large totally empty circular hole. Restrained marine blue and light icy cyan. Six large motifs resembling curling tide crests in the band, one crest has a larger pale tip to make rotation legible. Smooth round circumference and bold silhouette. No other rings or spokes.
```

### 02-ma-phap-tran

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. One unified coral-rose and shell-pink magical array: two clearly separated thin concentric round rims with dark cocoa edges, a broad angular five-point star touching the inner rim, one small warm ivory geometric light at the center. The star should have one pale petal to make movement easy to follow. Green interstices, no opaque disc, no symbols between rims; pink dominant.
```

### 03-vanh-an-gio

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. A clean sturdy annular outer wind-seal band in deep blue-violet and periwinkle, overall round, twelve generously spaced bold original abstract marks resembling pairs of hooked chevrons or folded kites cut or embedded in the rim, mixed alternating light accents. Burgundy-navy outlined. Huge empty green circular center, band confined to outer 23% of radius. No central shapes, no text.
```

### 03-da-giac

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. A single open hollow regular hexagonal frame, isolated on chroma green, cropped as its own small sprite to be nested inside another disc later. One bold continuous deep-violet outline with light lavender and bluish-purple inlay. Six corners with a small chamfer and broad flat-faceted bars, two neighboring corners have slightly paler inlay to show rotation. Exactly one outlined polygon, large truly empty interior. No circle, no extraneous particles.
```

### 04-vanh-la-kep

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. A circular jade outer frame shaped as six broad paired stylized lanceolate leaf blades joined tip-to-root into a bold wreath. Flat sea-jade, muted mint and pine-black contour, one pair pale mint. Large empty chroma-green center, all leaves confined to outer 22% of radius. Completely abstract wind magic ring, no realistic foliage or extras.
```

### 04-nhip-canh

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. A single independent circular ring of four chunky outward-curving curled leaf vanes in mint, jade and dark pine outline. Each vane is in a quadrant, all joined by a very simple thin inner circular band. One vane has a brighter mint facet. The center stays broadly open green; the vanes are broad enough to read. Own centered sprite meant to nest inside another layer. No star, no marks elsewhere.
```

### 04-nhan-suong

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. One centered and isolated six-point rounded jade wind rosette with low valleys and six thick curved petals around a SMALL empty circular green hub. Radially faceted cel painted pale mint, jade and pine-black borders, slight variation of pale petals for spin readability. No external ring. Own centered sprite to be nested as small inner layer.
```

### 05-vanh-vang

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. A rare gilded circular ornamental annulus with six bold stylized flattened gold lozenges oriented tangentially like hammered-gold tile inlays, dark plum-brown outline, amber shadow, rich honey-gold and a small ivory highlight. Broad alternating polished and shadowed panels. The silhouette is a circle, not a spiked sun, 75% of its radius is a totally empty circular hole. One outer annulus only.
```

### 05-vanh-kham-nga

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. A centered ring of eight broad ivory-gold faceted inlays, organized like a simple open octagonal lattice connected into one hollow crown. Dark plum-brown contour, rich amber side facets and pale cream-gold fronts. A few slightly darker facets around the ring to show rotation. Large open green center. No outer round frame, no central object. One isolated sprite intended for middle layer.
```

### 05-loi-mat-troi

```text
Create one ORIGINAL raster game sprite for Skyline Duel, a rear magical disc seen exactly face-on, centered in a square canvas, filling about 78% of the canvas diameter with green margin on all edges. The full silhouette must be visible. Strictly radial, balanced, equal radius along horizontal and vertical axes, central pivot at mathematical center, looks equally intentional as it rotates. 2D chibi game Style B: thick clean deep-tinted near-black outlines, flat moderately saturated colors, one flat cel-shadow value and at most one small flat accent. Strong simple graphic shapes that survive at 32 to 55 px. Treat highlights as repeated radial accents with no fixed light direction. Hard crisp antialiased silhouette, no soft glow, no drop shadow, no material texture. All exposed negative space including holes is the same perfectly flat solid chroma green #00FF00. Do not use chroma green in the artwork. Exactly one centered object and no character, text, logos, arrows, game symbols, UI, or scenery. Invent the ornament, do not imitate any existing game. One small centered sun-seal medallion with five broad blade-shaped rays in alternating pale champagne and vibrant honey-gold, dark brown outline and amber cel shadows. Each ray is the same length, simple geometric edges, tiny deep amber center jewel, angular openings between rays. Exactly one coherent piece, no halo, no circles or extra marks. Own isolated sprite, to be used as the innermost layer.
```

## Bàn giao cổng A

| Mốc | Thứ tự lớp từ ngoài vào | Một vòng |
| --- | --- | --- |
| 1 | Vành sóng ↻ | 22 giây |
| 2 | Vòng đôi, sao năm cánh và điểm sáng cùng xoay ↻ | 14 giây |
| 3 | Vành phù hiệu ↺, khung lục giác ↻ | 9 giây |
| 4 | Vành lá kép ↻, vành cánh xoáy ↺, hoa sáu cánh ↻ | 7 giây |
| 5 | Vành khảm vàng ↺, khung bát giác khảm ngà ↻, ấn mặt trời ↺ | 5 giây |

- Các lớp dùng chung một tâm ở thân. Vành ngoài có đường kính lần lượt 1,14; 1,18; 1,21; 1,25 và 1,29 lần chiều cao hình đứng.
- Ở 640 × 360, mốc 1, 3 và 5 khác nhau rõ về vành ngoài và màu. Khung lục giác mốc 3 bị thân che phần lớn. Ấn trung tâm mốc 5 cũng chỉ lộ một phần.
- Trên tờ ghép đồ, mặt và phần vũ khí lộ khỏi thân đều ở phía trước vòng. Tờ này dùng tư thế đứng và bố trí vũ khí đeo chéo để duyệt ý tưởng.
- Đang chờ duyệt màu từng mốc, hoa văn mốc 4 và 5, độ đọc ở 640 × 360 và độ rõ của mặt, vũ khí. Cấp cường hóa ứng với từng mốc để người dùng chốt sau.
