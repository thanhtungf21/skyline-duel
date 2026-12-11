# Prompt ImageGen · Hai bùa rèn · Cổng A

Công cụ ImageGen tích hợp, bật nền trong suốt cho cả hai lượt.

## Lượt 1 · Dựng cặp bùa

Thứ tự ảnh tham chiếu

1. `captures/2026-12-08/sd11-bua/ref-bua-tham-khao.png`
2. `art/items/illustrated/teleport.png`
3. `art/items/illustrated/freeze.png`
4. `captures/2026-12-08/sd11-da-cuong-hoa/out/concept/cong-a-bo-da-cuong-hoa-v3.png`

```text
Use case: stylized-concept
Asset type: one two-column forge charm icon concept for Skyline Duel, two game icons shown side by side for approval. Draw original artwork on genuine transparent RGBA. The whole panel is landscape, two equally sized square cells side by side, no dividers. Each composition is centered inside its own cell with equal scale, clean generous empty margin, and both feet on the same baseline.
Image 1 is the forge reference sheet. Learn the object above a small wood table composition from the top row, and follow the approved Skyline linework in section 3. Image 2 (Teleport) and image 3 (Freeze) are the approved finish and linework references. Image 4 is the current approved stones comparison palette. Treat all images as references for original artwork.
Left icon: a chunky solid warm golden-yellow FIVE POINT star, tip up, two symmetrical upper-side points and two lower points, gently rounded tips and very clear notches, with a little visible thickness on its lower right edge. A creamy lemon edge highlight at upper left, a honey gold base and a restrained warm ochre shadow. Favor golden yellow over the orange amber C4 stone in image 4. Floating directly over the table, with a tiny, clean transparent gap.
Right icon: a chunky solid opaque bright azure blue heraldic shield, top shoulders wide, rounded corners, a plain curved lower body narrowing to a clear bottom tip. One simple broad pale blue diagonal gleam clipped inside the face from lower left toward upper right. Use a subtly greener sky blue than the deep cobalt C2 stone of image 4, bright enough against a dark green HUD. Floating with the same tiny visible transparent gap above the table.
Shared table: the two icons must repeat the exact same warm brown wooden table, geometry, camera, lighting, colors and size. Think one reusable simple chibi drawing of a low hardwood table viewed from slightly above the front, with the light brown top plane visible, a darker thick front apron and two clearly visible short legs separated by a broad unfilled opening. Use broad planes, minimal details, no fine grain. Compact width roughly 95–110% of the subject width, flat stable stance. The object occupies about 60% of the composition's visible height, the table 35% and the gap about 5%. Keep both object and table visually distinct and compact enough to be readable in a 19 x 19 px UI slot.
Finish: consistent softly rounded deep navy outlines, 3–4 clean flat tones per material, one cel shadow shape, one restrained light edge, lit from top left. Crisp, chunky, friendly 2D game icon art like the Skyline references; clean flat colors and bold silhouettes. Transparency outside the subjects and tables and inside their negative space. Omit any tile background, outer decorative ring, orbit, glow, cast shadow below the table, radiant rays, detached sparkles, floating particles, letters, numerals, or labels.
```

## Lượt 2 · Khoảng hở và vệt sáng

Ảnh đầu vào là kết quả của lượt 1.

```text
Use case: precise-object-edit
Edit the supplied two-icon concept on genuine transparent RGBA. Keep the original shape and finish of the left five-point golden star, the right bright azure shield, and the low warm brown table with two distinct feet. Keep the same side-by-side layout and table alignment. Add a clear, continuous strip of empty transparent canvas between each floating symbol and its table, around five percent of the visible total height, by reducing the height of each symbol slightly and raising it. The star and shield must never touch the table and there must be no lines, glow, or shadow joining them. Keep the two tables identical and repeat the left table under both objects. On the shield keep the clean pale diagonal band and the subtle blue upper rim, and remove the detached white swoosh inside the upper-left part of the shield face. Keep the heavy soft navy line weights and the controlled flat colors. About 60 percent symbol, 35 percent table, 5 percent transparent gap. Crisp art for 19 px. Keep all four silhouettes fully within the two cells on a genuine transparent canvas. No letters, numerals, dividers, or labels.
```

Tờ duyệt dùng hình ở lượt 2 và lặp lại đúng bàn gỗ bên trái cho cả hai bùa. Khi dàn bằng PIL, chủ thể cao 60%, bàn cao 35% và khoảng hở chiếm 5%. Các nhãn do PIL vẽ.
