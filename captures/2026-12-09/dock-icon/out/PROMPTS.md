# SD-02 · Prompts cổng A

Bốn ảnh được tạo riêng bằng ImageGen tích hợp, dùng cùng đoạn phong cách. Ảnh tham chiếu chỉ dùng để lấy nét, chất liệu và độ chi tiết. Pillow chuẩn hóa nền hồng sen, ghép tờ cỡ thật và mô phỏng trên ảnh Sảnh.

## person

Tham chiếu: `art/equipment/outfit_male_pilot_battle.png`, `art/lobby_map/market.png`.

```text
Original Skyline Duel floating-island game dock icon. Create one isolated square 1024×1024 illustration for a cohesive set of four. Supplied local game artwork is only an art direction reference for warm clean outlines, materials, shapes and density. Straight-on view, minimal depth. Use an even, strong exterior ink contour in dark warm brown #3b2414, bold clean silhouette easily understood at 24 pixels, flat local colors with one clearly bounded cel-shadow and modest block highlights lit from upper left. Cartoon storybook adventure art matching the illustrated island buildings, with a few larger readable material details rather than microtexture. Optically centered, fill about 84% along its longest dimension, 8% minimum margin on every side. Solid perfectly flat hot magenta #ff00ff on the whole canvas outside the artwork, including visible gaps. Magenta is exclusively a backdrop. No text, letters, numbers, emblems, logos, watermark, tile, frame, floor, backdrop elements, or cast shadow onto the background.

Draw a friendly smiling chibi aviator bust from chest upward, face front, big readable face, brown leather flight cap and two brass-rimmed blue flight goggles pushed up high on the forehead so both eyes are clear, short deep teal pilot jacket shoulders with a simple cream fleece collar. Give priority to face and goggles over jacket trim.
```

## bag

Tham chiếu: `art/lobby_map/market.png`, `art/lobby_map/forge.png`.

```text
Original Skyline Duel floating-island game dock icon. Create one isolated square 1024×1024 illustration for a cohesive set of four. Supplied local game artwork is only an art direction reference for warm clean outlines, materials, shapes and density. Straight-on view, minimal depth. Use an even, strong exterior ink contour in dark warm brown #3b2414, bold clean silhouette easily understood at 24 pixels, flat local colors with one clearly bounded cel-shadow and modest block highlights lit from upper left. Cartoon storybook adventure art matching the illustrated island buildings, with a few larger readable material details rather than microtexture. Optically centered, fill about 84% along its longest dimension, 8% minimum margin on every side. Solid perfectly flat hot magenta #ff00ff on the whole canvas outside the artwork, including visible gaps. Magenta is exclusively a backdrop. No text, letters, numbers, emblems, logos, watermark, tile, frame, floor, backdrop elements, or cast shadow onto the background.

Draw a front-facing compact tan canvas expedition backpack with a broad rounded top flap, two dark leather fastening straps and two chunky brass buckles. Include a single visible teal rolled item peeking out at a corner and a small handle. Warm parchment canvas against darker chestnut straps. Use the silhouette of a soft, slightly full backpack.
```

## shop

Tham chiếu: `art/lobby_map/market.png`, `art/lobby_map/forge.png`.

```text
Original Skyline Duel floating-island game dock icon. Create one isolated square 1024×1024 illustration for a cohesive set of four. Supplied local game artwork is only an art direction reference for warm clean outlines, materials, shapes and density. Straight-on view, minimal depth. Use an even, strong exterior ink contour in dark warm brown #3b2414, bold clean silhouette easily understood at 24 pixels, flat local colors with one clearly bounded cel-shadow and modest block highlights lit from upper left. Cartoon storybook adventure art matching the illustrated island buildings, with a few larger readable material details rather than microtexture. Optically centered, fill about 84% along its longest dimension, 8% minimum margin on every side. Solid perfectly flat hot magenta #ff00ff on the whole canvas outside the artwork, including visible gaps. Magenta is exclusively a backdrop. No text, letters, numbers, emblems, logos, watermark, tile, frame, floor, backdrop elements, or cast shadow onto the background.

Draw a compact front-facing wooden market stall, wide scalloped red-and-cream striped cloth canopy with four broad alternating stripes, a dark rectangular service opening and sturdy wooden counter, a small barrel and a woven produce basket with a few large pieces of fruit in front. Echo the local reference Cloud Market through wood and canopy. Omit the balloon and the second stall.
```

## forge

Tham chiếu: `art/lobby_map/forge.png`, `art/lobby_map/market.png`.

```text
Original Skyline Duel floating-island game dock icon. Create one isolated square 1024×1024 illustration for a cohesive set of four. Supplied local game artwork is only an art direction reference for warm clean outlines, materials, shapes and density. Straight-on view, minimal depth. Use an even, strong exterior ink contour in dark warm brown #3b2414, bold clean silhouette easily understood at 24 pixels, flat local colors with one clearly bounded cel-shadow and modest block highlights lit from upper left. Cartoon storybook adventure art matching the illustrated island buildings, with a few larger readable material details rather than microtexture. Optically centered, fill about 84% along its longest dimension, 8% minimum margin on every side. Solid perfectly flat hot magenta #ff00ff on the whole canvas outside the artwork, including visible gaps. Magenta is exclusively a backdrop. No text, letters, numbers, emblems, logos, watermark, tile, frame, floor, backdrop elements, or cast shadow onto the background.

Draw a compact charcoal-blue and steel-gray blacksmith anvil with a broad nearly horizontal top, pronounced left-pointing horn, clearly pinched waist and flared base. A stout forged hammer with wood handle rests diagonally across the anvil top, distinguish its steel head with a warm light edge. Add two or three compact gold sparks just above the horn, tightly grouped with the main icon. No platform, hearth, flames or building.
```

## Lượt 2 · Sửa theo review

Dùng ImageGen tích hợp để sửa nguồn Cửa hàng và Xưởng của lượt 1. Giữ nguồn Nhân vật và Túi. Pillow căn cả bốn hình vào vùng tối đa 860×860 trong khung 1024×1024, rồi ghép hai phương án có và không có đĩa kem. Đĩa `#fff4db` có độ mờ 0,85, đường kính 86% chiều rộng ô, đặt tại tâm ô ở sau icon. Hai tờ dock giữ nhãn từ ảnh Godot và dùng cùng bản icon cho hai phương án.

### shop · Lượt 2

Ảnh cần sửa là `source/shop.png`. Kết quả lưu ở `source/shop-luot-2.png`.

```text
Edit the attached original Skyline Duel market dock icon for a 24-pixel interface. Keep its exact artistic treatment and existing warm palette: the same vivid red and pale cream cloth stripes, the same golden brown wood, dark warm-brown #3b2414 outlines, upper-left highlight, flat cel shade, and solid hot magenta #ff00ff backdrop. Simplify drastically: make the scalloped cloth awning occupy about TWO THIRDS of the visible silhouette height. Preserve four broad alternating red / cream stripes and a gently tapered front-on awning outline. Immediately underneath, attach one short compact wooden counter with a simple light honey-colored front and just two wide planks. No gap and no dark service window between the awning and counter. Remove all barrels, baskets, fruit, side posts and gold finials. The large canopy and small wooden counter alone should still read as a compact market stall. Keep a closely centered square composition with at least 8% padding. A clean standalone icon in the same style as the input, no other elements, no text or tile.
```

### forge · Lượt 2

Ảnh cần sửa là `source/forge.png`. Lượt thử đầu làm tia nhỏ chạm đe, lưu tại `source/forge-luot-2-thu-1.png`.

```text
Precise edit of the attached Skyline Duel blacksmith dock icon. Enlarge the two existing yellow diamond sparks near the left side of the hammer by approximately 25% in linear dimensions so their gold centers remain visible at 24 pixels. Keep both spark silhouettes, their original colors and brown contour. If needed, nudge the two sparks slightly apart within the same left-side pocket so they remain clearly separated from each other, the hammer and the anvil. Preserve the anvil and hammer drawing, dimensions, colors, outlines, materials, shading, poses and location exactly. Keep the solid hot magenta #ff00ff chroma key background, original square canvas, and margins. Add nothing else.
```

Lượt thử sau dời hai tia lên để giữ khoảng hở. Dùng kết quả này cho các tờ duyệt, lưu tại `source/forge-luot-2.png`.

```text
Precision retouch of this existing Skyline Duel editor icon. Keep the hammer and anvil at their exact same positions and preserve all their shapes and coloring. Modify ONLY the two yellow four-point sparkles to make them easy to see when the entire icon becomes 24 pixels. Scale each of the two gold diamonds up by 25%, same brown contours and yellow fill, and MOVE BOTH UP within the empty magenta pocket to the left of the hammer. The small lower-left sparkle must float clearly above the anvil horn, with at least 55 pixels of visible magenta between its dark contour and the closest part of the anvil. Also leave at least 40 pixels of visible magenta between the two sparkle outlines and between a sparkle and the hammer, so there are exactly THREE disconnected silhouettes: the larger yellow sparkle, the smaller yellow sparkle, and the original combined hammer and anvil. Arrange the pair beside the upper half of the hammer head, not near the anvil rim. Keep the tall tips near or below the top of the hammer and keep the pair within the original silhouette width. Original reddish-brown outlines, clean solid hot magenta backdrop, no extra objects, no lighting effects, no text, no tile. Do not move or redraw the anvil or hammer.
```
