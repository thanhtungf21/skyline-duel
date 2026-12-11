# Prompt SD-09 · Đoàn Tàu Mây

## Lần 1

Dùng ImageGen tích hợp. Lớp toa dùng `khuon.png` làm ảnh đăng ký; lớp trời sinh độc lập; cảnh xa và mây gần sinh với alpha trong suốt. Lớp khói, vệt gió và viền hố dựng bằng script.

## tau

```text
Edit this exact side elevation strip into finished, finely hand-painted 2D casual artillery game terrain, side profile, no perspective changes. The reference is a registration template, not the style. Keep exactly five separate platforms in their same horizontal and vertical positions, with the tiny uninterrupted vertical gaps and matching outer silhouettes. Do not crop or recenter. Every pixel outside the old silhouettes is flat pure key green #00ff00, in place of magenta; no scenery or text. Inside silhouette paint a long miniature coral-red steam engine with brass strapped horizontal cylindrical boiler, round gold headlamp, rivets, tall flared chimney with soot and cabin, a sky-blue painted wood coach with softly reflective framed windows and curtains, a central honey-gold two-story coach with two rows of windows and visibly planked 45 degree slopes, glazed small central cupola, a mint coach, and lavender caboose with tall watchtower and tail lamp. No extra vehicles. Render steel spoked wheels, bevels, brush texture, soft internal shadows, bright pale gold walkable roof lips and platforms, every contour dark and fine, early afternoon top-left illumination. Give separate small compact cloud cushions pearly dense top and light purple shaded underside, within their exact same positions and outline. Painterly gouache illustration with confident curves, rich craft, subtle highlights and strong readability at very small scale. No figures. Preserve the template's unusually wide framing.
```

## troi

```text
Wide 16:9 hand-painted 2D casual artillery game sky backdrop, full bleed, no land, no buildings, no train, no foreground, no text. Painterly gouache and watercolor blending with layered soft pigment and a little subtle paper texture. Upper two thirds largely clear powder cornflower azure, warm peach yellow and rose horizon in the lower third, early afternoon warm sunlight from above-left, low soft luminous sun left of center barely behind thin distant clouds. A delicate sparse span of wispy high clouds, with most visible detail near the far edges; keep the mid and lower middle clear of conspicuous cloud detail because a small train silhouette and two characters will be overlaid there. Calm atmospheric depth and sophisticated color mixing, no saturated pink overload. Output a wide high resolution asset.
```

## canh-xa

```text
Wide 16:9 alpha-transparent game environment layer. Only a thin far-distance band of hand-painted atmospheric pale lavender-blue and cream cloud banks in three receding tiers across the bottom part of frame, a few very tiny, faint floating islands softened by air perspective at the far sides in this band. Keep top 60 percent completely empty transparent and keep density low with very soft edges. Soft antique gouache with luminous early afternoon lighting from the upper left. This is a background parallax layer for a toy-cloud railroad. No sky plate, no sun, no train, no text, no foreground. Output wide high resolution.
```

## may-gan

```text
Wide 16:9 alpha-transparent hand-painted game foreground overlay with only a very thin, soft wispy stream of pale ivory cloud mist along the absolute bottom, hugging lower frame edge. Sparse scalloped silhouette, soft cream highlights and subtle lavender shadows, airbrushed semi-transparency. Upper 90 percent entirely empty and transparent. No sky plate, no train, no islands, no text. Warm light from upper left. A single subtle bottom-edge parallax strip for a 2D toy railroad in the sky. Output wide high resolution.
```

## Lần 2 · theo góp ý cổng A

Dùng ImageGen tích hợp. `tau-v2.png` dùng `khuon.png` làm ảnh đăng ký và sinh trên nền xanh. `may-v2.png` sinh riêng làm đệm. `khoi-v2.png` sinh với alpha. Trời, cảnh xa và mây gần giữ tranh nguồn lần 1, đặt lại cảnh xa và mây gần ở khung ghép. Vệt gió và tay vịn dựng bằng script. Chỉ các lớp đất và đệm tham gia va chạm.

### tau-v2

```text
Repaint the attached five-car side elevation registration strip as a finished original hand-painted 2D game terrain sprite. Keep the five platforms, their relative dimensions and their positions precisely as registered: left coral steam engine with round illuminated headlamp, bronze boiler bands, brass flared smokestack; sky blue wood coach; honey-gold two-level coach; mint coach; lavender observation caboose with brass top cap and red tail lamp. Important: remove ALL cloud supports from the reference, leaving solid bright green beneath and between everything; include bottom of each wheel. Keep the outer horizontal platform decking flat including on far left and right. Rounding lower body corners and curving chimney and watchtower cap is welcome. The center is a double decker train car with a long visible wood staircase along each 45 degree outer slope, all steps clearly painted within the 45 degree envelope. Draw repeating warm lit wooden tread edges and contrasting dark risers, right and left mirror silhouettes, polished brass handrails laid flush against the stairs. Keep central flat roof and its tiny glass cupola. Use material rendering with painted carved wood, steel spokes and top-left sunlight. Preserve exact silhouettes for roof/deck and slopes but round corner contours below these areas. Five fully separate silhouettes, strictly flat side view, nothing crosses narrow gaps. Large wide output, exact framing including original empty margin. Replace magenta and clouds with pure flat #00ff00 green including under wheels, no objects, shadows or effects on the green, no haze, no text, no figures.
```

### may-v2

```text
One isolated very wide, shallow, puffy pearl-and-lavender cloud cushion, side view, painted gouache 2D casual game prop with warm upper left light, seen all in one piece against pure #00ff00 green chroma background. It is one compact solid cushion, width to height roughly 3:1, a mostly flat long central top ridge with very softly shaded cream tops, fully bulbous rounded left and right ends, scalloped purple lower lip with four irregular billows. Nothing cropped. Single cloud only, wider than tall, no rail or train, no cast shadow, no tiny stray drops, no lettering. Hand painted painterly brush texture and gentle form shading, a clear solid crisp perimeter so the cloud can serve as game terrain.
```

### khoi-v2

```text
Hand painted 2D game steam-train smoke overlay on alpha transparency. One continuous elongated side-view ribbon of warmly illuminated soft gray lavender steam, stretched horizontally around 6 times wider than tall. Dense curled steam emerges from one tiny rounded narrow exhaust point at the very lower left, rises to the right then trails back almost horizontally along the bottom half to the far right, where the plume becomes thin, diffuse and almost invisible. Subtle warm ivory upper rim, cool lavender grey inner shadows, broad low-contrast wisps on the fading right. A few fine wispy trailing filaments in the same direction as the smoke. Entire trail visible, no crops, translucent alpha fade, nothing else in frame, no sky, no train, no lettering.
```

## Lần 3 · kính và mép mềm

Dùng lại kính xanh phản sáng chéo và rèm kem của tranh tàu lần 1, ghép bằng `a/sua_lan_3.py` vào lòng các khung cửa của lần 2. Script thêm dải mép mềm ngoài alpha cũ bằng màu pixel đất kề bên. Lần 3 dùng hình nguồn sẵn có, không sinh ảnh hay prompt mới.
