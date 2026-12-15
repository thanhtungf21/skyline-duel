# SD-11 · Nimbus v3 · Cổng A

## Đặc tính học từ ảnh tham khảo

- [Ba vòng gốc](../../ref-ddtank-circles.png) cho thấy đường bao sáng sắc, khoảng trống lớn giữa các nét. Mốc 1 dồn hoa văn ở vành và mở toàn bộ lòng. Mốc 2 có hai đường bao cấp sáng khác nhau, điểm tâm sáng và các nhánh nét giao nhau. Mốc 3 chia rõ văn tự ở vành và hình học ở lớp trong.
- [Dải khung VIP](../../ref-vip-ring.png) cho thấy các mảng sáng chọn lọc di chuyển theo đĩa, khoảng tối lớn vẫn giữ khi xoay. Quầng màu sít quanh lõi gần trắng và tắt nhanh, nên các cụm chi tiết sát nhau vẫn tách được.
- [Tờ trích từ SWF](../../swf/_sheet.png) cho thấy độ tương phản của vành, chấm chia độ và điểm lóe. Mốc 1 sáng ấm hơn và có vành hoa văn rộng. Mốc 2 và 3 cho thấy rõ hơn nét sáng mảnh, nhiều cấp đậm nhạt và lòng vòng rỗng. Mật độ chi tiết cần tăng dần qua mốc nhưng chữ nhỏ được thiết kế cho cỡ ảnh lớn.
- Khóa phong cách B áp cho nhân vật và đồ có sẵn. Nimbus v3 dùng nét phát sáng mảnh không viền đen và tán xạ bốn lớp Gaussian để thể hiện chiều sâu. Các glyph trong master là bộ nét móc, chạc, đường cong và chấm do đợt này tự vẽ.

## Nguồn và cách dựng

ImageGen tích hợp được dùng để thăm dò từng lớp. Các lượt sinh trả về 1254×1254, kể cả lần yêu cầu lại ở 2048×2048. Mẫu ImageGen ở `nguon/` là ảnh nghiên cứu bị loại theo yêu cầu độ phân giải. Master `lop/` được vẽ lại bằng hình học gốc ở 2048×2048 với Cairo và Pillow. Không phóng bất kỳ ảnh ImageGen nào. Mỗi tờ lấy trực tiếp từ 11 master RGB, với ô kiểm nét 1024×1024 trên tờ lớp xoay.

| Tờ | Cách dựng |
| --- | --- |
| [Lớp xoay](lop-xoay.png) | 11 lớp RGB đen thuần, từ 1 lớp ở mốc 1 đến 4 lớp ở mốc 5. Đọc theo hàng. |
| [Trên ma-nơ-canh](tren-ma-no-canh.png) | Cộng sáng dưới đầu và thân đứng chuẩn D1.3. Nền tối giả lập từ Đền Đỉnh Gió, nền sáng từ Đoàn Tàu Mây. Tâm cách đế giày 37% H. Đường kính vành chính 1,13 / 1,17 / 1,21 / 1,25 / 1,29 H. |
| [Chuyển động](chuyen-dong.png) | Sáu thời điểm cách đều từ 0 tới ¼ chu kỳ vành chính. Chấm và mũi tên cho biết thứ tự lớp từ ngoài vào. Hạt, cung chạy và nhịp thở là mô phỏng ngoại tuyến bằng Pillow. |
| [Ghép với đồ](ghep-voi-do.png) | Tư thế đứng của Phi công, Kính Tròn, Pháo và Sấm Sét. Ghép cộng sáng dưới lớp nhân vật và vũ khí. Vị trí đeo chéo là bố trí concept. |
| [Thử nhỏ](thu-nho.png) | Ảnh ghép trên các lớp PNG gốc của Đoàn Tàu Mây. Hình đứng cao 50 px ở 960×540, 33 px ở 640×360, dựa vào `POW_AURA_HEIGHT`. Dùng bộ lọc giữ nét sáng và giữ màu cho cỡ nhỏ. |
| [So sánh với gốc](so-sanh-voi-goc.png) | Mốc 1–3 đặt cạnh ảnh tham khảo trong cùng điều kiện nền tối. Mốc 3 tách lớp trong của mẫu tham khảo ra để thấy cấu trúc hai lớp. |

Chạy từ gốc repo bằng `PYTHONDONTWRITEBYTECODE=1 python3 captures/2026-12-15/nimbus/out/concept/ve-vfx.py` rồi `PYTHONDONTWRITEBYTECODE=1 python3 captures/2026-12-15/nimbus/out/concept/dung-to.py`. Dùng Pillow và Pycairo hệ thống.

## Công thức VFX dự kiến cho cổng B

Các tốc độ tính theo hướng nhìn màn hình. ↻ là thuận kim đồng hồ. Scale thở quanh pivot chung, với alpha nhân trên cường độ gốc. Mốc 4 dùng vành chính nhanh hơn mốc 3 và giữ một la bàn 30 giây/vòng để thấy chuyển động tương đối.

| Mốc | Các lớp từ ngoài vào, độ/giây | Nhịp thở | Xung, cung và flare | Hạt đồng thời dự kiến |
| --- | --- | --- | --- | --- |
| 1 · Băng lam | ↻ 16,36. Chu kỳ 22 s | Scale ±1,4%, alpha ±10%, 3,1 s | Thở bằng sine ở material. Bốn flare nhỏ khắc sẵn trên vành đi theo vòng. | 0 |
| 2 · Hồng thạch anh | ↻ 25,71. Chu kỳ 14 s | Scale ±1,8%, alpha ±12%, 2,8 s | Vệt sáng 40° chạy trên vành bằng mask góc. Tia lấp lánh dồn sát đầu cung, flare ngắn 0,12–0,20 s. | 4 hạt hồng trắng, 1,45 s, đi theo cung. |
| 3 · Chàm điện | ↺ 40 và ↻ 40. Chu kỳ 9 s | Scale ±1,8%, alpha ±11%, 2,5 s | Điểm lóe ở các đỉnh được khắc sẵn. Flare ngắn ngẫu nhiên từ nhóm hạt, cường độ giảm sát mép. | 8 hạt chàm trắng, 1,9 s, đi thuận 106°/s, ngược với vành văn tự. |
| 4 · Ngọc bích | ↻ 52,94 và ↺ 60 và ↻ 12. Chu kỳ tương ứng 6,8 / 6 / 30 s | Scale ±2,1%, alpha ±11%, 2,2 s | Cung chạy bằng mask góc trên lớp vành. Tăng sáng flare bốn cánh theo nhịp 0,12–0,23 s, mỗi lần chỉ một đến hai đỉnh. | 12 hạt bạc hà trắng, 2,15 s, trôi quanh vòng rồi nhấc lên. |
| 5 · Vàng hổ phách | ↺ 72 và ↻ 84 và ↺ 96 và ↻ 108. Vành chính 5 s | Scale ±2,3%, alpha ±12%, 1,9 s | Shader xung từ bán kính 0,16R ra R trong 1,34 s, alpha lên xuống theo bình phương sine. Giữ chùm tia trong texture ngoài để quay cùng vành. Flare ngẫu nhiên 0,12–0,25 s lấy từ cùng emitter. | 18 hạt vàng trắng, 2,35 s, trôi khỏi vành rồi bay lên. |

Dùng một texture RGB cộng sáng mỗi lớp, pivot chính giữa, không cần mask alpha vẽ tay ở master. Cung chạy và xung mặt sóng nằm trong cùng shader của lớp ngoài để tránh thêm quad. Dùng tối đa một `GPUParticles2D` mỗi nhân vật, với chung atlas chấm và flare. Ưu tiên glow đã nằm trong texture. Bloom toàn cảnh để tắt mặc định, chỉ thử bloom nhẹ ở bước đo cổng B nếu renderer hỗ trợ và có ngân sách.

| Mốc | Số lượt vẽ ước tính mỗi nhân vật, trước khi gom lệnh |
| --- | ---: |
| 1 | 1 |
| 2 | 2 |
| 3 | 3 |
| 4 | 4 |
| 5 | 5 |

Với 8 nhân vật cùng mốc 5, trần bố trí này là 40 lượt vẽ trước khi gom lệnh và 144 hạt. Ở 960×540, nếu mỗi quad lớp nằm trong vùng xấp xỉ 80×80 px thì 32 quad vòng cộng tối đa khoảng 0,2 triệu lượt tô điểm ảnh theo khung, chưa tính hạt. Đây là ước lượng theo bố trí, chưa đo Godot hay GPU. Giữ các master 2048 ở hồ sơ duyệt. Đề xuất bản chạy 256² và mức lọc 128² riêng để giữ nét sáng ở 33–50 px. Cả 11 texture 256² RGBA8 có mipmap ước khoảng 3,67 MiB dùng chung, bản 128² là 0,92 MiB nếu lưu thêm riêng. Cần đo độ sáng và chi phí theo renderer ở cổng B.

## Kiểm cổng A và điểm chờ duyệt

| Mốc | Độ mảnh | Lõi sáng | Mật độ |
| --- | --- | --- | --- |
| 1 | Đạt, nét viền và glyph thoáng trên nền tối | Đạt, lam sáng, quầng hẹp | Đạt, giữ khoảng đen lớn bên trong |
| 2 | Đạt, sao tám cánh dạng nét | Đạt, mắt và tâm sáng tách khỏi vành | Đạt, vòng đôi, vạch chia và dải glyph rõ |
| 3 | Đạt, hai đường bao có khe tối | Đạt, lõi chàm gần trắng trên nền tối | Đạt, văn tự dày dọc vành và lục giác thoáng ở giữa |

Ở 640×360, glyph và vạch chia hầu như nhập thành nét sáng. Mốc 1 dễ nhận nhờ một vành mảnh có lòng rỗng. Mốc 3 giữ được phần khung lục giác nhưng khó thấy cạnh nằm sau thân. Mốc 5 nhận ra qua viền dày ánh vàng, tia và hạt, nhưng các chi tiết khảm và ấn tâm dễ cháy trắng trên nền trời sáng. Cần duyệt độ sáng mốc 5 trên nền sáng trước khi chốt. Tờ phối đồ cho thấy Pháo, Sấm Sét và mặt nằm trước các lớp vòng. Phần chân vòng vẫn phủ sáng lên nền sân vì tâm đặt ở thân và đường kính lớn hơn hình đứng.

Chờ duyệt màu năm mốc, hoa văn mốc 4 và 5, độ tách mốc ở 640×360, độ đọc của mặt và vũ khí, và ngân sách vẽ tại cỡ trận.

## Prompt nguyên văn đã gửi ImageGen

### 01-vanh-rune

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Glacial cyan and aquamarine. A single hollow thin ring structure containing a very narrow invented handwritten angular-and-hook glyph band near the outside; thin single main rim, a faint orbit of dots plus slim radial graduations; four subtle cross points. Completely black empty center inside 76% radius. Airy tier 1.
```

### 02-sao-hai-luu

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Rose-quartz and magenta. A double concentric outer circle with fine tick marks and short invented glyph sequences, intersecting outline-only eight-point star and smaller offset octagon, tiny horizontal lens and luminous white-rose bead precisely at center. Star arms thin sleek paired lines with generous black interiors, original glyphs. Small flare sparks at four vertices.
```

### 03-vanh-ky-tu

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Amethyst-indigo halo, white-lilac core. One dedicated annular layer with fine concentric rims carrying densely spaced distinct invented script of angular paired strokes, dots and hooks, groups of micro ticks, 4 four-point stars distributed around the band, one faint dotted orbit. Empty black center inside 73% radius, independent inner polygon will be added later.
```

### 03-da-giac

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Amethyst-indigo and cool white. One separate inner geometry: nested open six-sided hexagons at slightly different relative angles, short hooked petals and broken triangulated edges, delicate intersecting geometric line-work, 3 sharp pin lights. Keep black interstices open, very small open hub. Exclude enclosing circular outer border, glyph band and outside ring.
```

### 04-kinh-tuyen

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Jade–turquoise with cool mint-white core. One open outer ring plate of curved meridians, fine double border with tiny invented rune strokes in recurring groups, sections of tightly graduated tick marks, 4 narrow bright flares. Inner 77% radius has no artwork. Do not draw any middle or inner layer.
```

### 04-cung-kinh

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Mint and blue-jade. One standalone open middle rotor with 4 slender hooked mirrored arc pairs that face tangentially, loosely connected by thin broken-chord tracery and small diamonds. Open center, clean black. One medium faint dotted orbit, no glyphs and no enclosing primary outside rim.
```

### 04-la-ban

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Electric sea-jade with white mint. Standalone open innermost rotor, a narrow symmetrical quatrefoil compass woven through a fine rotated outline square, tiny flare at each cardinal, almost entirely black interior with small empty hub. No middle or outer border.
```

### 05-quang-mien

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Amber-gold with warm white core. Standalone outer coronet of gossamer concentric circles with four groups of fine outward radial ray clusters, precision dotted orbits and pinprick starlight. Much open black. Entire central 78% radius empty. No glyphs and no interior rotor.
```

### 05-vanh-kham

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Gold and pale ivory. Standalone second outer annulus, spacious band of angular invented glyphs and slender broken channel lines flanked by a narrow pair of bright segmented circles, subtle four-point flares. Black within inside 75% radius. No extended exterior rays, no hub.
```

### 05-tia-kinh

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Amber-white with saturated amber halo. Standalone inner rotor of narrow multiple overlapping outlined polygons, 12 fine radial turbine threads ending in pointed flares, a small black opening at center. No glyph band or enclosing border, no solid rays.
```

### 05-loi-nhat-thuc

```text
2048 × 2048 native square PNG master, original VFX sprite for Skyline Duel. Luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate magic circle with concentric rings, dotted rings, tick marks, nested polygons, invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Render the exact layer specified below; all ring geometry is pure frontal, perfectly centered, at most 83% of canvas diameter, with abundant black everywhere between the linework and beyond the faint halo. White-hot strokes are hairlines only, 2–6 native pixels. Color comes from spatially tight Gaussian falloff, then absolute RGB 0,0,0, never a cloudy wash. Show plentiful fine tactical marks but let each geometric structure breathe. Only one rotating sprite. Warm white with honey-gold falloff. Standalone innermost eclipse star: two very delicate intertwined regular 5-point stars in linework only, a pin-bright center dot and very faint small lens. Empty between lines. No solid disc, no outer radiance that reaches canvas edges.
```

### Lần 2 · Kiểm độ phân giải

```text
Technical retry for native output size: create exactly a 2048×2048 square PNG, 2048 physical image pixels on both axes, finest resolution the generator can export. Full square artwork from a single centered VFX sprite. Original luminous energy line-art, thin bright white-hot core lines with colored glow falloff, additive-blend ready, pure black background #000000, intricate icy-cyan magic circle with concentric rings, dotted rings, tick marks, a narrow invented rune glyph band, 4-point star flares, sparkles, razor sharp, ultra high detail, perfectly symmetric about center, no text in Latin, no characters, no outline, no flat fill, no cartoon, no sticker. Do not imitate any existing game. Single hollow ring, center empty to 77% of radius, widest disc 83% of canvas. Main white lines only 2–6 native pixels.
```
