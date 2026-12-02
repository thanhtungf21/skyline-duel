# Sảnh và HUD

- Game mở vào **sảnh chính** [`ui/lobby.tscn`](../../ui/lobby.tscn). Sân đấu và Phòng tập nằm cạnh hai công trình trên đảo bay. Người chơi có thể vào bằng chuột hoặc chuyển focus qua hai lối bằng phím.
- Phòng chọn sân [`ui/hub.tscn`](../../ui/hub.tscn) có tab **Đấu 1v1 · 2 người** và **Phòng tập**, nút **Sảnh chính** cạnh logo. Esc về sảnh chính. Rời trận bằng nút Về phòng hoặc Esc sẽ quay lại đúng tab và sân vừa chơi.
- Phòng 1v1 đặt thẻ P1/P2 hai bên ảnh sân đã chọn. Dùng hai nút dưới ảnh để đổi sân. Dải cuối phòng đặt công tắc đạo cụ và nút Vào trận. Bến Mây được chọn mặc định.
- Tab 1v1 có nút bật/tắt đạo cụ cho cả hai người. Chơi lại và về phòng giữ lựa chọn của trận. HUD ghi trạng thái khi đạo cụ tắt.
- HUD đặt gió, lượt và bản đồ nhỏ ở trên. Thẻ máu, thể lực và Nộ đi theo nhân vật. Đồng hồ góc, thanh lực và nút bắn dùng chung một dải ở cạnh dưới, với di chuyển, đạo cụ và kỹ năng ngay phía trên. Khi đạn bay, điều khiển được làm mờ.
- Dùng màu nhận diện đi kèm nhãn P1/P2. Dùng cả mũi tên và số để đọc gió. Giữ chữ số góc/lực dễ thấy trong lúc thao tác và dùng trạng thái vô hiệu khi lệnh không hợp lệ.
- Space luôn giữ–thả để bắn trong trận, kể cả khi một nút điều hướng đang có focus. Menu hướng dẫn làm mờ HUD, hủy lần tích lực đang giữ và khóa thao tác trận tới khi đóng. Đạn đã bắn tiếp tục bay.
- Khi trận 1v1 kết thúc, màn kết quả tự mở và cho chọn một trong ba thẻ úp bằng chuột, chạm hoặc bàn phím. Ba thẻ được xáo vị trí, mỗi thẻ có 1 mảnh kính và lần lượt 40, 50 hoặc 60 Vàng. Lật một thẻ sẽ lưu thưởng vào hồ sơ local hiện tại đúng một lần, rồi mở nút Chơi lại và Về phòng. Nếu lưu lỗi, người chơi có thể thử lưu lại cùng thẻ hoặc về phòng. Phòng tập không có phần thưởng này.
- Kiểm tra phím, chuột và luồng chạm tương ứng. Khi bàn giao thay đổi thao tác cảm ứng, ghi rõ thiết bị thật đã thử hay còn chờ.

## Minh họa sảnh

Tham khảo cách Gunny Mobi dùng một cảnh minh họa làm trang chính và đặt lối vào khu thi đấu trên cảnh. Bố cục thẻ chọn sân và minh họa cảng nổi được thiết kế cho Skyline Duel. [Hướng dẫn giao diện Gunny Mobi](https://gunnymobi.vn/bai-viet/huong-dan/giao-dien-tro-choi.html) · [Ảnh sảnh trong Godot](../../screenshots/hub-ben-may.png)

Ảnh [Bến Mây](../../art/skyport.webp) được tạo bằng ImageGen tích hợp, thu nhỏ còn 1440×810 và nén WebP cho game. Cùng tranh nền được dùng trong trận với lớp phủ giảm độ tương phản phía sau quỹ đạo.

> Use case: illustration-story. Asset type: full-bleed 16:9 landscape background illustration for a cheerful original 2D artillery game lobby, Skyline Duel. An original skyport built above a sea of clouds, airy art-deco hangars with teal roofs and brass fittings clustered at the lower edges, sculpted turquoise copper, tiny wind pennants, an orange airship in the upper right, distant floating rooftops, sunlit cream cloudbanks and cerulean sky. Strong atmospheric layering and clean cartoon silhouettes. Hand-painted polished storybook game illustration, solid color masses, creamy highlights, blue shadows, playful. Leave upper center and center-left comparatively calm with softly shaded sky for the real UI; put most architectural detail and a larger skyport tower on the right, a rooftop lookout filling lower left. Edge-to-edge scene. No lettering, no logos, no interface, no frames, no existing game assets, no characters.

## Demo sảnh đảo chibi

Sân đấu nằm giữa đảo chính, với cổng sáng vàng và nhãn vàng cam. Phòng tập dùng nhãn trắng viền xanh. Năm khu dự kiến có nền nhãn tím đậm, ổ khóa và dòng “Sắp có”. Khung trò chuyện và thanh công cụ dùng nền kem viền gỗ, đồng thời thể hiện các chức năng đang khóa.

Hai PNG mô tả bố cục dự kiến cho SD-02 và lối vào phòng tập SD-04. Bản 1920×1080 dùng để xem tổng thể. Bản có ghi chú chỉ vị trí và hành vi dự kiến của từng nhóm điều khiển. Tranh nền được tạo bằng ImageGen tích hợp từ ảnh bố cục sảnh đảo chibi. Nhãn tiếng Việt, biểu tượng và các khung phía dưới được dàn bằng SVG. [Bản tổng thể](../../screenshots/sanh-dao-chibi.png) · [Bản có ghi chú](../../screenshots/sanh-dao-chibi-co-ghi-chu.png)

<details>
<summary>Prompt tạo tranh nền</summary>

> Use case: ui-mockup. Create the ORIGINAL illustrated background plate for a revised Skyline Duel 2D game lobby design. Use the attached local Skyline Duel mockup as the blocking and feature-map reference. Replace its simple shape drawings with lush hand-painted isometric chibi fantasy game environment art. Aim for the visual craft of colorful classic browser RPG hubs: readable oversized silhouettes, warm wood and cream plaster, painterly tile-by-tile roofs, deep PLUM outlines on foreground objects, rounded forms, sunshine with golden rim lights, subtle ambient shadows, bright clear gradients. This is a new Skyline Duel environment with its own building silhouettes and floating islands, not the reproduction of any other game. No lettering, labels, signage text, numbers, UI, red callouts, logos, borders, or badges on the image. We add all game interface over this later. Wide 16:9 framing. Keep the same major layout as the mockup, with each building readable against the sky. Spatial coordinates normalized to the final 16:9 screen: dominant central arena centered at x55% y52%, its highest roof around y35%, not extending past x68%; bright gold pool of light around its entrance, striped red and cream canopy, teal inner arena, tiny flags/bunting, crossed toy cannons emblem over a chunky arched entrance. At x14% y48%, on its own floating island, green-blue tiled training lodge, red-white archery targets, hay bales and a toy cannon. At x32% y24%, a small isolated ranking island and tall cream tower with purple conical roof and glowing star. At x81% y32%, own island with wooden dock, mooring bollards and a large orange balloon floating above and right, tether rope. At x87% y58%, own floating island with brick forge, bright orange furnace arch, chunky anvil, chimney wisps. At x37% y56%, compact quest kiosk on main island with unlabeled parchment notices. At x65% y76%, own small island with miniature violet team arena and purple pennants. Short wooden footbridges connect the islands. All islands have bright fringe grass, clusters of little flowers, hand-painted stratified purple stone undersides and dangling roots and vines. Stone-paved paths, tiny strolling original chibi townsfolk, rounded trees, ornate amber streetlamps and small turquoise fountain. Waterfall tumbles down the front face of the main island around x49%, clearly visible above lower interface area. Voluminous white clouds at varying depth, warm atmospheric sunlight rays, clear blue-to-aqua sky. Reserve upper left and upper right corners for compact UI plaques, leave bottom-left quadrant below y73% predominantly clear blue sky/clouds for chat overlay, and keep the bottom 10% free of important landmarks for a toolbar. Render the entire full bleed canvas, crisp beautiful painted scene, not a diagram, no fake interface or typography. Buildings have circular glowing windows and rounded arch doors. Preserve focal hierarchy, a vivid central arena, quieter surroundings.

</details>

### Bản v2 với nét viền và khối rõ hơn

Bản v2 giữ vị trí bảy khu và dùng ảnh công trình đẳng cự do người dùng cung cấp để tham khảo cách lên nét và đổ bóng. Viền nâu tím tập trung ở góc mái, mối nối và mép đá. Ánh sáng xiên từ trên trái phân rõ mặt sáng, mặt khuất và bóng tiếp xúc ở nền. Các mảng cỏ rêu, ngói xanh xám và gỗ nâu làm dịu toàn cảnh, còn ánh vàng tập trung ở cổng sân đấu, đèn và lò rèn.

Tranh nền được vẽ lại bằng ImageGen tích hợp. Nhãn tiếng Việt và khung gỗ nâu viền màu đồng được dàn bằng SVG. [Bản v2 tổng thể](../../screenshots/sanh-dao-chibi-v2.png) · [Bản v2 có ghi chú](../../screenshots/sanh-dao-chibi-v2-co-ghi-chu.png)

<details>
<summary>Prompt vẽ lại tranh nền v2</summary>

> Use case: stylized-concept, style-transfer. Repaint the full landscape image of the original Skyline Duel floating-island game lobby. The landscape with an oval arena is the layout and edit target. The separate contact sheet of isometric buildings on grass tiles is the rendering and material reference only. Deliver a 16:9 landscape of the original lobby composition, not a contact sheet. Preserve the landmark positions, bridges, island silhouettes, sky gaps, camera framing, and existing architectural identities. Central striped roof round arena and crossed fantasy cannon crest; teal training hall and targets on the left; violet star tower at upper left; orange airship and dock at upper right; furnace and anvil on right; notice kiosk just left of main arena; small purple team arena below and right; waterfall below central plaza. Eliminate the two empty UI boxes in the upper corners and fill those areas cleanly with adjacent sky. No letters, UI, labels, frames, crop changes, or additional buildings taken from the reference.
>
> Rebuild the visual treatment as crisp hand-drawn isometric structures for a polished strategy game. The most important transformation is the drawing itself: dark warm umber and deep blue-purple ink along true silhouette breaks and structural joins, less-heavy interior linework, well-defined straight roof pitch and corners, visibly thick roof eaves and trim on foreshortened side faces, individual angular shingle courses, timber beams, recessed doorways, beveled stone masonry, and separate large faces on cliff rock. Roofs and walls should read as assembled solid three-dimensional materials, including left and right faces and how each sits on the terrain. Use a single late-afternoon light from the upper left. Let it produce one direct warm face, one much darker cool face, layered contact shadows where stone touches grass and where the roof overlaps the wall, and hard-edged cast shadows over cobblestones. Give cliffs clean facets, sturdy bases and deep undersides; foliage grouped into solid shapes with dark bases and modest individual leaves at lit edges. Avoid uniformly illuminated candy colors and soft airbrushed haze. Use aged limestone, sienna wood, terracotta and copper, moss and olive greens, denim-blue slate, and blue-gray cloud shadows. Preserve readable midtones and architectural color, avoiding muddy black-crushed or overly desaturated nighttime lighting. Amber glows are localized to a few lamps, the gate, tower star and forge. Restrained contrast in clouds and distant land, high clarity and local contrast on the buildings and foreground. Smaller ornamental highlights and flowers and slightly more grounded proportions, still a stylized fantasy game. High-craft game key art, with the structural clarity and bevel/line/shadow treatment of the reference sprites rather than plastic highlights or children's picture-book softness.

</details>

### Bốn phương án để chọn hướng mỹ thuật

Các phương án dùng chung bố cục và vị trí nhãn, có bản PNG 1920×1080 cho từng phương án. Tranh nền được tạo bằng ImageGen tích hợp. Nhãn dàn bằng SVG, với màu khung điều chỉnh theo từng cảnh. [Ảnh so sánh bốn phương án](../../screenshots/sanh-phuong-an/so-sanh.png)

| Phương án | Vật liệu và ánh sáng |
| --- | --- |
| [01 Thành đá cổ](../../screenshots/sanh-phuong-an/thanh-da.png) | Đá vôi màu đất, mái đất nung và ánh nắng xiên ấm. |
| [02 Cảng gió lam](../../screenshots/sanh-phuong-an/cang-gio.png) | Đá xám lạnh, mái xanh đồng, cây lá kim và đường nét gọn. |
| [03 Xưởng máy đồng đen](../../screenshots/sanh-phuong-an/dong-den.png) | Gạch sẫm, thép tán đinh, ống đồng và cần cẩu. |
| [04 Hoàng hôn tím đá](../../screenshots/sanh-phuong-an/hoang-hon.png) | Vách đá tím, bóng xanh và ánh đèn vàng tập trung quanh cổng và lò rèn. |

<details>
<summary>Prompt cho bốn phương án</summary>

> Repaint the attached full 16:9 Skyline Duel game lobby concept into an original full-screen landscape art plate. The input is the exact composition guide. Keep the silhouette of the seven locations and their screen coordinates within 3% of the input so the same UI hit regions can be compared: central large circular artillery arena with striped awnings and toy double-cannon crest, training lodge and targets on far left, star ranking tower upper left, balloon dock upper right, working forge at far right, notice kiosk directly to the left of the arena, small purple ring at lower-right foreground. Retain bridges, fountain, cobblestone paths, vines, waterfall and a few tiny townsfolk. Keep clear sky in the same title and lower corners, preserve full island edges within the 16:9 frame. No text, UI, interface decoration, logos, borders, or numbers. Use the visual discipline of hand-drawn isometric strategy game buildings: crisp weighted contour strokes, separate roof planes, convincing wall thickness, distinct stone facets, small surface texture, purposeful cast and contact shadows. Clearly visible masonry edges, mature art direction, controlled saturation and limited glow. The main gate and the training hall must read as the two destinations at thumbnail scale.
>
> **Thành đá cổ** — Render the setting as a fortified old trade town hewn from ochre limestone and dark oak. Give the central arena stacked masonry courses, stepped buttresses, rust-red tile and burgundy canvas. Training lodge has steep charcoal-green roof and external timber braces. Bronze bands and weathered stonework on the tower, tarnished earth-orange balloon. Olive trees, dry moss grass and oatmeal cobbles. Strong late-afternoon sunlight from upper left cuts across roofs and casts long cool shadows, with warm mineral highlights and deep teal-blue shadow tones. Background muted dusty blue, parchment cloud banks. Grounded medieval architecture, stronger plank joints and chipped bevels, dark brown contours. Calm, warm, sun-worn adventure atmosphere.
>
> **Cảng gió lam** — Render the setting as a weather-beaten highland maritime port. Strong graphic cel shading with crisp navy contours, narrow reflected light from the blue sky, clean areas of flat color and visibly layered shadow planes. Central arena pale blue-gray granite, indigo copper roof trim and muted ivory-red sails overstands, solid stone parapets. Roofs have overlapping slate plates and oxidized marine-green copper at joints. Exposed rigging, brass winches and thick timber braces at dock, a muted copper orange airship. Substantial basalt cliffs; windswept conifers, dark muted greens and slate-gray stone paths; cool steel-blue air and narrow bands of cloud. Cool bright overcast with a directional break of neutral sun from upper left, precise shadows. Crisp, cool and nautical, with preserved warm orange at the entrance and furnace.
>
> **Xưởng máy đồng đen** — Reimagine the same lobby as a restrained industrial-fantasy guild with robust mechanical architecture, without clutter. Weighty red-brown brick and dark metal roofs, readable wrought iron brackets, riveted bronze plates and thick bolted beams. Central arena a warm grayed sandstone coliseum reinforced by dark iron trusses, worn maroon and tan striped awnings, an embossed brass twin toy-cannon crest. Forge has a forge hood, copper pipes, brick chimney and cool smoke. Dock is a heavy platform with a small crane, orange canvas balloon with charcoal seams. Rank tower has a brass star above a slate violet roof. Angular iron-scored cliff strata, muted green vegetation limited to patches and vines. Use steel gray-blue sky, graphite shadows, amber furnaces and textured game illustration linework. Dramatic directional sun that remains readable across all buildings. Design each prop with deliberate construction, steampunk restrained and rugged.
>
> **Hoàng hôn tím đá** — Render a cinematic dusk fantasy keep, with crisp graphic outlines and solid angular forms, clearly visible on a blue-hour backdrop. Violet slate, charcoal masonry and deep brown timber with narrow copper rim light from the warm residual sunset on left. Give each building sharply separated violet-blue shadow and dull warm stone light. Terracotta and cream awnings stay readable. Place warm amber pools only around the central arena gate, street lamps, ranking star and forge, with no broad neon bloom. Use dark evergreen trees and muted moss greens. Blue-violet cliffs with readable cut facets, the waterfall cool pearl-blue and the balloon rust-orange. Soft mauve cloud layers and a remaining warm horizon toward upper left. A sophisticated illustrated evening RPG atmosphere with clean architectural details and bright readable midtones; avoid muddy darkness.

</details>

### Bốn kỹ thuật dựng hình chibi

Bốn mẫu dùng cùng bố cục bảy khu và khung giờ chiếu sáng tương tự để so cách xử lý nét, mặt phẳng và khối. ImageGen tích hợp tạo tranh nền, sau đó nhãn tiếng Việt và khung được dàn bằng SVG. Từng ảnh có độ phân giải 1920×1080. [So sánh bốn cách vẽ](../../screenshots/sanh-cach-ve/so-sanh.png)

| Kỹ thuật | Đặc điểm |
| --- | --- |
| [01 Mực và màu bột](../../screenshots/sanh-cach-ve/muc-mau-bot.png) | Nét mực thay đổi độ dày, vân giấy và bóng gạch nét. |
| [02 Hoạt họa cel 2D](../../screenshots/sanh-cach-ve/hoat-hoa-cel.png) | Viền rõ, hình giản lược và mảng bóng có cạnh dứt khoát. |
| [03 Pixel art](../../screenshots/sanh-cach-ve/pixel-art.png) | Cạnh bậc thang, cụm điểm ảnh và chi tiết kiểu sprite. |
| [04 Mô hình 3D](../../screenshots/sanh-cach-ve/mo-hinh-3d.png) | Ảnh minh họa mô phỏng mô hình thu nhỏ với cạnh bo, vật liệu mờ và bóng tiếp xúc. |

<details>
<summary>Prompt cho bốn kỹ thuật dựng hình</summary>

> Rebuild this original Skyline Duel lobby from the ground up in the specific rendering medium below. The input image is a layout diagram ONLY: use its landmark locations, the camera height, and the overall spread of six floating island masses, then discard its rendered contours, shading, materials, textures, and fine detail entirely. Design NEW building shapes made for this medium. Maintain the recognizable chibi fantasy proportions, compact buildings and tiny head-heavy figures. The output medium must be obvious even in a 300px thumbnail. Focus on strong forms and a mature game art finish. Keep this same general value hierarchy and a similar mid-afternoon light level, so medium rather than a color shift is the defining visual change. Full-bleed 16:9 with no type, symbols that read as letters, watermark, UI, or frame. Layout for the text and interface applied afterward: hero landmark is an open circular arena with striped awning and crossed fantasy toy-cannon emblem at x53%, y50%; training chalet, round targets and toy cannon x13% y44%; ranking spire with star x32% y20%; orange airship and wooden dock x82% y26%; forge and anvil x88% y53%; small notice board kiosk right beside the arena on its left x36% y52%; small purple team arena x65% y75%. Islands have rocks and vegetation, stone paths and rope bridges. Include a waterfall in front of the main island around x47% and a fountain near the right side of its plaza. Clear sky near both top corners and under the grass island on the lower left, no blank art panels. Retain all seven distinct landmarks and the full width of the scene.
>
> **Mực và màu bột** — Rendering medium: hand-drawn PEN-AND-INK with opaque GOUACHE on off-white toothy illustration paper, a richly illustrated adventure map. Distinct visible dark sepia variable pressure ink drawings, irregular broken ink edges, loose parallel pen hatching for deepest shadows, dry-brush grain, matte opaque laid-on color patches, and bits of paper tooth showing through paint. Redraw the masonry as irregular varied loose blocks with ink marks and textured mass shadows. Charming, slightly asymmetrical chimneys and roof shapes, substantial front and side surfaces and elegant perspective, carefully finished not a concept pencil sketch. Soft painted sky washes, watercolor-like cloud edges, restrained pigments in sage and terracotta, detailed hand inked foreground. Matte and tactile, clearly a traditional 2D painting scanned flat, absolutely no digital plastic sheen, no vector-smooth strokes, no 3D rendered gradients, no pixel-grid effects.
>
> **Hoạt họa cel 2D** — Rendering medium: hand-crafted 2D ANIMATION CEL art from a mature fantasy adventure, with precise clean variable-width contours and sharply cut, flat shadow shapes. Redesign buildings as strong bold geometric forms, each roof and wall plane filled with one clean opaque base color and a single graphic shadow tone. Graphic angular trees grouped into two or three big faceted masses, simplified cracks, large roof tile segments, thin highlights separated from broad midtones. Strong dark ink outer contours on all foreground architecture, minimal interior lines, near-flat sky with stylized wind streaks. Every pleasant compact chibi shape must read clearly at low resolution, never oversaturated preschool shapes. Deliberately reduced surface detail and confident expressive silhouettes. Crisp 2D anime-style cut shadows, flat fills, no painting texture, no crosshatching, no smooth gradients on props, no 3D render, no pixel grid.
>
> **Pixel art** — Rendering medium: genuine 2D ISOMETRIC PIXEL ART tileset scene, rendered like an authentic 32-bit handheld strategy game. Build the entire landscape at a virtual low canvas resolution of about 384 by 216 pixels and display it as a sharply nearest-neighbor enlarged screen; all edges and pixels must align to the exact same visible square pixel grid. Use hand-placed clusters of solid colors, stepped 2:1 diagonal architecture tile edges, geometric dithering in the cliffs and clouds, tightly limited intentional dark-to-light color ramps, chunky chibi sprite characters, no antialiasing or smooth edges. Redesign structures into modular stone blocks, roof sprites and tile-based grass rims, using strong pixel masses with intentional clusters at all levels. Distinct top and side directions read clearly through pixel shading. Vary broad shadow masses and local focus in a mature adventure-game palette. Avoid illustration with a pixel filter, avoid smooth outlines and microtexture; make it clearly sprite pixel art at thumbnail scale.
>
> **Mô hình 3D** — Rendering medium: a real stylized 3D orthographic DIORAMA render with newly modeled chibi architecture, illustrated board-game miniatures quality. Use solid meshes, interesting silhouettes, bevels big enough to catch light, sculpted and rounded stone blocks, thick timber cross-sections, layered fabric awnings and roof tiles with clear thickness. Volumetric form from broad soft key lighting, global illumination bounce, subtle contact shadows and physically plausible occlusion; the right planes are visibly cooler while top planes catch light. Matte painted wood, slate and stone, with occasional satin bronze fittings, slightly hand-sculpted surface variation. The islands feel like miniature solid carved forms, vegetation clusters in discrete solid forms. Modern premium strategy game aesthetic, controlled tones, architectural solidity. No visible drawn outlines, no cel shading, no pen strokes, no pixel effects, no glossy plastic toy finish, no depth of field blurring of buildings. The distinction from painted 2D must be the actual volumetric geometry and physical lighting.

</details>

## Sảnh chính

Sảnh dùng phương án chibi tối giản đã duyệt. Đảo chính có đấu trường và thác nước, cầu đá nối sang nhà tập với bia trên đảo nhỏ. Tranh dùng nét cọ mềm, mái đất nung và ánh sáng ấm. Vùng nền kem bên trái đặt tiêu đề serif và nhân vật P1 mặc bộ đã lưu.

| Điều khiển | Hành vi |
| --- | --- |
| Sân đấu | Nút nền hổ phách, nhận focus mặc định và mở tab Đấu 1v1. |
| Phòng tập | Nút viền xanh, mở tab Phòng tập. Nhấn Tab hoặc ↓ từ Sân đấu để chuyển focus. |
| Cụm người chơi | Chân dung mở Nhân vật. Vàng, Xu và Xu khóa hiện bên phải tên game. |
| Thanh công cụ | Mở Sảnh, Nhân vật, Túi, Cửa hàng, Xưởng, Nạp Xu và Cài đặt. Esc từ các màn này về Sảnh. |

Godot vẽ chữ, nút, viền focus và các biểu tượng phía trên [tranh nền WebP 1440×810](../../art/lobby_chibi.webp). Noto Serif Bold được đóng gói cùng [giấy phép OFL](../../art/fonts/OFL-Noto.txt) để giữ kiểu tiêu đề tiếng Việt trên các thiết bị. [Ảnh Godot 960×540](../../screenshots/sanh-chibi/sanh-960x540.png) · [Ảnh 640×360](../../screenshots/sanh-chibi/sanh-640x360.png)

Mẫu bảy công trình, khung trò chuyện và thanh công cụ thuộc [lần triển khai trước](../../screenshots/sd-04/01-sanh-chinh.png), dùng [tranh nền cũ](../../art/lobby_island.webp).

<details>
<summary>Prompt ImageGen tích hợp để tách tranh nền từ mẫu đã duyệt</summary>

> Production game background plate. Remove the ENTIRE user interface from the supplied approved concept: erase Skyline Duel wordmark and its cloud logo, the guest label at top right, island name and gold underline, both buttons including arrows, and all of the footer rule, icons, and text. Fill their positions seamlessly with the surrounding warm ivory gouache paper sky. Leave THE REST of the image as close as possible to the source, especially exact 16:9 framing, position of the two islands and trees, battle arena and cottage proportions, bridge, waterfall and blue sky. Preserve the large nearly empty pale cream region on the left, the warm ivory upper left and lower footer region. Keep landscape elements on the right. Do not recenter, zoom, introduce props, or add any new labels. No letters, glyphs, icons, borders or controls anywhere. This is the clean illustration to be placed under the live text and controls of a Godot lobby.

</details>

## Preview SD-02 · Sảnh ở 1600×900

Ảnh Godot hiện tại ở 1600×900 cho thấy hai nút vào trận nằm ở hai cao độ trên hình đảo. Nhân vật ở một vòng tròn riêng, còn chân dung và lối vào Nhân vật xuất hiện ở thanh trên. Bản đề xuất gom hai chế độ vào một cột và đặt hồ sơ ngay tại bục nhân vật. Khung xanh đậm, viền đồng và nền kem lấy từ giao diện Túi đã triển khai.

| Vùng | Thiết kế và tiêu chí nghiệm thu |
| --- | --- |
| Bục nhân vật | Hiện toàn thân theo bộ phối đã lưu, tay buông và chân đặt trên sàn. Nút Nhân vật dưới bục mở hồ sơ. |
| Chọn chế độ | Hai thẻ cùng chiều rộng. Đấu 1v1 dùng màu hổ phách và nhận focus khi mở Sảnh. Phòng tập dùng màu xanh. Bấm vào toàn thẻ để mở đúng tab phòng, nơi người chơi tiếp tục chọn sân. |
| Thao tác ngoài trận | Thanh trên hiện Vàng, Xu và Xu khóa, đủ chỗ cho số dư tối đa 1.000.000.000. Thanh dưới có bốn mục Túi, Cửa hàng, Xưởng và Cài đặt. Mỗi huy hiệu ví và mỗi nút đặt icon và nhãn trên cùng trục giữa theo chiều dọc rồi căn giữa cả cụm. Escape từ màn phụ trả focus về Đấu 1v1. |
| Bố cục nhỏ | Chụp ở 1600×900, 960×540 và 640×360 trên màn hình ảo. Hai thẻ, nút Nhân vật, số dư và thanh dưới đọc được, có vùng bấm riêng. Kiểm tra chuột, bàn phím và `tests/ui_smoke.gd` khi áp dụng. |

Ảnh Godot trước khi cải thiện nằm ở `%TEMP%/skyline-lobby-before.png`. Bản đã tích hợp ở `%TEMP%/skyline-revised-live-*-sanh.png`. Tranh boong được tách bằng ImageGen từ bản duyệt `%TEMP%/skyline-review-v2/sanh.png`, giữ bục, lan can, đảo và ánh sáng. Hai ảnh minh họa thẻ lấy từ tranh trong bản duyệt. Toàn thẻ, ví và thanh công cụ do Godot vẽ.

Client đã gỡ màn Nạp Xu và đổi Xu mô phỏng. Khi thiếu Xu khóa, Cửa hàng hiển thị giá và trạng thái thiếu. Số dư đọc từ hồ sơ và định dạng có dấu chấm hàng nghìn. [Kinh tế và tiêu chí](../plan/sd-11-equipment.md#đạo-cụ-bộ-mặc-và-set)

Ảnh kiểm tra canh hàng và số dư tối đa ở cả ba kích thước nằm tại `%TEMP%/skyline-forge-review-*-sanh*.png`. [Preview giao diện Xưởng rèn](../plan/sd-11-equipment.md#preview-xưởng-rèn-theo-gunny-1)

## Preview SD-11 · Cửa hàng, Túi và Nhân vật

- **Cửa hàng** đặt ảnh, tên, thời hạn và giá ngay trên thẻ món. Chọn thẻ để mặc thử trên chibi ở khung bên phải, rồi xác nhận mua bằng đơn vị đã ghi. Có bộ lọc theo loại món và tìm theo tên. [Preview Cửa hàng](../../screenshots/sd-11/cua-hang-preview.png) · [Tham chiếu Shop Gunny PC 3.0](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/gunny-3-0-cua-hang-khoac-ao-moi.html)
- **Túi** đặt nhân vật và các ô đang mặc cạnh lưới vật phẩm sở hữu. Chọn một ô để xem chỉ số, chênh lệch, thời hạn và thao tác phù hợp. Tab Trang bị, Thời trang và Nguyên liệu dùng cùng lưới. Món hết hạn mở Gia hạn từ khung chi tiết. [Preview Túi](../../screenshots/sd-11/tui-do-preview.png) · [Tham chiếu Túi Gunny PC](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/mot-so-thay-doi-giao-dien-trong-phien-ban-suc-manh-thoi-trang.html)
- **Nhân vật và thanh công cụ** đặt chân dung, tên và trạng thái hồ sơ bên trái thanh trên. Ba số dư nằm bên phải. Thanh dưới dùng biểu tượng kèm nhãn cho Sảnh, Nhân vật, Túi, Cửa hàng, Xưởng, Nạp Xu và Cài đặt. Khung Nhân vật mở ngay trên đảo, hiện bộ đang mặc và phần chỉ số cộng từ đồ. [Preview Nhân vật](../../screenshots/sd-11/thanh-nguoi-choi-preview.png) · [Thanh menu Gunny PC](https://gunnypc.vnggames.com/thuvien/huong-dan-29/giao-dien-game.html) · [Thông tin nhân vật Gunny Mobi](https://gunnymobi.vn/bai-viet/huong-dan/giao-dien-tro-choi.html)

Đã đưa bố cục duyệt vào Godot. Túi dùng Lưu bộ đồ và Hủy khi có thay đổi. Xưởng hiện thẻ rèn và ghép, Nạp Xu hiện gói mô phỏng và tỷ lệ đổi, Cài đặt lưu lựa chọn giảm chuyển động. Đã kiểm tra bố cục ở 960×540 và 640×360 trên Xvfb cùng luồng chuột và bàn phím trong smoke test. Kiểm tra chạm trên thiết bị thật còn chờ. [Cửa hàng trong Godot](../../screenshots/sd-11/cua-hang-godot-960x540.png) · [Túi trong Godot](../../screenshots/sd-11/tui-do-godot-960x540.png) · [Nhân vật trong Godot](../../screenshots/sd-11/nhan-vat-godot-960x540.png)

## HUD phòng tập

- Thẻ P2 thành thẻ **Bia**, với máu, số lần trúng và trạng thái vỡ trên các dòng riêng. Thẻ P1 ghi "Kỹ năng tắt" và làm mờ thanh thể lực khi kỹ năng tắt.
- Ô giữa ghi "Phòng tập · Phát N", gió kèm "giữ nguyên" và tóm tắt phát trước, ví dụ "Phát trước: 45° · 70% · Bia mất 220 HP".
- Quỹ đạo trọn vẹn của phát trước là nét đứt nhạt, có dấu ✕ ở điểm rơi kèm góc và lực. Bóng mờ được thay khi phát kế tiếp chạm đích. Vạch trên thanh lực đánh dấu lực phát trước.
- Nút **Đặt lại** (phím R) thay Chơi lại. Khung kỹ năng thành **Công cụ tập**: công tắc Kỹ năng, nút Tăng 30% (chỉ dùng được khi bật) và **Đổi gió** (phím W).
- Bia vẽ ở vị trí P2 thay nhân vật, nứt khi mất máu và gạch chéo khi vỡ. Hình bia đánh dấu mục tiêu ngay trên sân và nhường chỗ cho nhãn góc/lực tại điểm rơi.

## Đọc phát bắn ở Bến Mây

- Nhóm điều khiển dưới màn hình theo thứ tự chỉnh góc, bắn và dùng kỹ năng. Thước lực 0–100 dùng màu hổ phách cho lực hiện tại, màu xanh cho vạch và số lực phát trước. Giữ Space hoặc nút **Giữ để bắn**, rồi thả để chốt lực.
- **Hàng đạo cụ** nằm dưới ô lượt và gió, giữa khung di chuyển và nút Chơi lại, để không che sân. Năm ô +1, +2, x3, Băng, Bay ghi tên và chi phí thể lực, phím 3–7. Ô đang chọn có viền vàng và dấu ✓. Ô không đủ thể lực, bị loại trừ hoặc hết lượt dùng thì mờ, chữ "hết" thay chi phí khi hết lượt. Phòng tập chỉ hiện ba ô đầu. Nhân vật bị băng có khối băng phủ kèm số lượt còn lại, thẻ người chơi ghi "Băng N". [Luật đạo cụ](../rules/health-and-skills.md#đạo-cụ) · [960×540](../../screenshots/sd-07/dao-cu-960x540-aim.png) · [640×360](../../screenshots/sd-07/dao-cu-640x360-aim.png) · [Loạt x3 đang bay](../../screenshots/sd-07/dao-cu-960x540-flight.png) · [Phòng tập](../../screenshots/sd-07/dao-cu-960x540-practice.png)
- Trong 1v1, mỗi người có thanh máu, thể lực và Nộ. Nút **Nộ** (phím Q) sáng khi có thể bật. Dòng phản hồi xác nhận món vừa chọn hoặc bật. [Luật Nộ](../rules/health-and-skills.md#nộ)
- **Menu hướng dẫn:** nút **?** cạnh Về phòng hoặc phím **H** mở bảng hướng dẫn giữa màn hình. Bảng gom toàn bộ phím tắt, chi phí và hiệu lực kỹ năng, đạo cụ, Nộ, nên nút trên HUD chỉ ghi tên, chi phí và trạng thái. Phím tắt còn trong tooltip khi rê chuột. Đóng bằng nút **Đóng · H**, nút **×**, phím H hoặc Esc; Esc khi bảng đang mở chỉ đóng bảng, không về phòng. Phòng tập hiện bản rút gọn không có Khiên, Băng, Bay, Nộ và di chuyển. Lần đầu vào trận, dòng phản hồi nhắc "Bấm ? hoặc H để xem hướng dẫn." [Đấu 960×540](../../screenshots/huong-dan/huong-dan-960x540-duel-open.png) · [Đấu 640×360](../../screenshots/huong-dan/huong-dan-640x360-duel-open.png) · [Tập 640×360](../../screenshots/huong-dan/huong-dan-640x360-practice-open.png) · [HUD đóng 960×540](../../screenshots/huong-dan/huong-dan-960x540-duel-closed.png)
- Minimap hiển thị bệ, bục hàng, tháp chắn, P1/P2 hoặc hình thoi cho bia. Chấm hổ phách chạy theo viên đạn, vòng hổ phách giữ điểm va chạm của phát vừa xong đến khi bắn tiếp.
- Nếu phát không gây sát thương, dòng phản hồi phân biệt chạm tháp, bục, bệ, sàn và bay ra ngoài sân. Các dấu va chạm giúp người chơi biết nên xem lại góc hay lực trước. [Đối chiếu thiết kế với Gunny](references.md#sd-04--hud-chiến-đấu-và-bến-mây)
