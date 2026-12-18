# Sảnh và HUD

- Game mở vào **sảnh chính** [`ui/lobby.tscn`](../../ui/lobby.tscn). Sân đấu và Phòng tập nằm cạnh hai công trình trên đảo bay. Người chơi có thể vào bằng chuột hoặc chuyển focus qua hai lối bằng phím.
- Phòng chờ [`ui/hub.tscn`](../../ui/hub.tscn) có tab **Trận đơn**, **Khiêu chiến** và **Phòng tập**, nút **‹ Sảnh** ở góc trái. Nút chính đổi theo vai và trạng thái (Bắt đầu, Hủy khi tìm, Vào trận khi đếm), xem [rework phòng chờ](room-rework.md). Esc hủy tìm trận, hoặc về Sảnh khi phòng đang chờ. Rời trận bằng nút Về phòng hoặc Esc sẽ quay lại đúng tab và sân của phòng.
- Phòng 1v1 đặt thẻ P1/P2 hai bên ảnh sân đã chọn. Dùng ba nút dưới ảnh để đổi sân. Dải cuối phòng đặt công tắc đạo cụ và nút Vào trận. Cầu Vồng là sân demo mặc định khi mở phòng 1v1 hoặc Phòng tập mới từ sảnh.
- Phòng 1v1 có hai tab Đấu 1v1 và Phòng tập, lựa chọn Chỉ số thật/Công bằng. Phòng không chọn vũ khí: P1 dùng vũ khí đang trang bị trong Túi, P2 dùng Sấm Sét ([vũ khí lấy từ Túi](room-rework.md#vũ-khí-lấy-từ-túi-2026-12-14)). Khu đạo cụ có túi ba ô cho từng ghế và ba biểu tượng Băng, Bay, Hạt nhân: chọn P1/P2, bấm món để thêm vào ô trống, bấm ô đã mang để bỏ. Giá thử 50 vàng/ô (Bay mua kèm bỏ qua thời gian chờ của Bay nội tại, vốn có sẵn miễn phí), tổng và ví P1 hiện tại chỗ, thanh toán khi bắt đầu. Bắt đầu 1v1 mở màn đối đầu khoảng 1,1 giây; Esc ở lại phòng. Phòng tập vào thẳng. [Luật mua](../rules/health-and-skills.md#đạo-cụ) · [Đối chiếu DDTank41](gunny-41-sanh-phong.md#phòng-chờ-và-tìm-trận)
- Tab 1v1 có nút bật/tắt đạo cụ cho cả hai người. Chơi lại và về phòng giữ lựa chọn của trận. HUD ghi trạng thái khi đạo cụ tắt.
- HUD đặt gió, lượt và bản đồ nhỏ ở trên. Thanh đáy có mặt số góc bên trái, thước lực ở giữa, HP, Thể lực và Nộ bên phải. Chỉnh góc bằng ↑/↓, W/S hoặc kéo kim. Di chuyển bằng ←/→ hoặc A/D. Giữ Space để tích lực, bấm lên thước để đặt mốc. [Thước lực theo DDTank41](#thước-lực-theo-ddtank41-sd-12-gm-17) [Đối chiếu và render](gunny-hud-toolbar-analysis.md#sd-12--hud-bo-cong-đã-tích-hợp)
- Cột dưới minimap đánh số 1–8 theo thứ tự +2, ×3, +1, +50%, +40%, +30%, +20%, +10%. Khiên nằm bên trái ba ô mua kèm; ba ô hiện món đã mua của ghế đang chơi và mờ khi đã dùng. Dải **Đang bật** hiện đạo cụ đã chọn, Khiên và Nộ. Phòng tập giữ công tắc kỹ năng và nút đổi gió.
- Dùng màu nhận diện đi kèm nhãn P1/P2. Dùng cả mũi tên và số để đọc gió. Giữ chữ số góc/lực dễ thấy trong lúc thao tác và dùng trạng thái vô hiệu khi lệnh không hợp lệ.
- Space luôn giữ–thả để bắn trong trận, kể cả khi một nút điều hướng đang có focus. Menu hướng dẫn làm mờ HUD, hủy lần tích lực đang giữ và khóa thao tác trận tới khi đóng. Đạn đã bắn tiếp tục bay.
- Cấp nhân vật ([SD-13](../plan/sd-13-level-and-hp.md)) hiện ở bốn chỗ: nhãn Sảnh "Khách P1 · Cấp N" kèm thanh KN mỏng (tooltip ghi số), trang Nhân vật "Cấp N · KN x / y" và HP tối đa, hàng tên mỗi ghế trong phòng 1v1 "LvN · HP", và nhãn "P1 LvN" dưới chân nhân vật trong trận (từ 2026-12-18, [huy hiệu máu dưới chân](#huy-hiệu-máu-dưới-chân-sd-02-mở-2026-12-18)). Phương án chọn qua `ui-flow` ngày 2026-12-03.
- Khi trận 1v1 kết thúc, màn kết quả tự mở và cho chọn một trong ba thẻ úp bằng chuột, chạm hoặc bàn phím. Ba thẻ được xáo vị trí, mỗi thẻ có 1 mảnh kính và lần lượt 40, 50 hoặc 60 Vàng. Lật một thẻ sẽ lưu thưởng vào hồ sơ local hiện tại đúng một lần, rồi mở nút Chơi lại và Về phòng. Nếu lưu lỗi, người chơi có thể thử lưu lại cùng thẻ hoặc về phòng. Phòng tập không có phần thưởng này.
- Dưới ba thẻ có dải kinh nghiệm của P1 ([SD-13](../plan/sd-13-level-and-hp.md)): "Cấp N +X KN", thanh tiến độ màu hổ phách và số "đã có / cần". Kinh nghiệm được lưu ngay khi trận kết thúc, không chờ lật thẻ. Khi lên cấp, dải đổi màu hổ phách, ghi "Lên cấp N! +X KN · HP cũ → mới" (HP gốc theo cấp) và ẩn thanh để đủ chỗ. Lưu lỗi thì dải ghi "Chưa lưu được KN" màu mờ. Phương án A chọn qua `ui-flow` ngày 2026-12-03, đã xem render 960×540 và 640×360.
- **Chuyển động HUD** (phương án 2 qua `ui-flow` ngày 2026-12-07, chờ chơi thử và render):
  - Thanh HP dưới chân nhân vật, thanh HP và Thể lực ở thanh đáy và thẻ Phòng tập đổi giá trị ngay. Phần vừa mất để lại vệt nhạt, giữ 0,35 giây rồi thu dần về giá trị mới. Mất thêm trong lúc giữ thì đếm lại thời gian giữ. Trong 1v1, người bị trúng thấy vệt ở thanh dưới chân, vì thanh đáy hiện ghế đang đến lượt và xóa vệt khi đổi ghế. Đồng hồ Nộ theo DDTank41 `DanderBar.setDander` (commit `7fcb552`): vòng chạy tới giá trị mới trong 0,3 giây, nhanh trước chậm sau, cả khi tăng lẫn giảm; số % chạy theo vòng. Phần vừa mất (bắn Pow) để vệt nhạt mờ dần trong 0,45 giây. Vừa đầy thì một vòng vàng lan ra 0,45 giây; còn đầy thì quầng vàng sáng dịu theo nhịp 1,2 giây (DDTank41 lặp clip `dander.animate`). Đổi ghế thì đồng hồ nhảy ngay. Test `tests/hud_rage_dial.gd`, kịch bản chụp `tools/captures/sd02_hud_no_hoat_canh.gd`.
  - Đổi lượt: chữ "Đến lượt P#!" mang màu ghế. Bảng "Đến lượt" ở trái trên trượt vào 14 px và hiện rõ dần trong 0,18 giây.
  - Dải **Đang bật**: dải hiện rõ dần khi có món đầu tiên. Mỗi món, Khiên hoặc Nộ vừa bật lớn từ 70% lên, nảy nhẹ qua 100% rồi về, trong 0,22 giây. Cùng lúc, một đĩa mờ và một vòng sáng theo màu của món lan từ tâm ô, bán kính 13 → 26 px, mờ dần trong 0,45 giây (người dùng yêu cầu 2026-12-07).
  - Màn kết quả: nền tối dần trong 0,2 giây, tiêu đề hiện ra, rồi ba thẻ lần lượt lớn dần từ 90%, mỗi thẻ cách nhau 0,06 giây. Thẻ bấm được ngay từ đầu.
  - Chỉ đổi vị trí, cỡ và độ trong suốt. Không có nhánh giảm hiệu ứng (chỉ làm khi người dùng yêu cầu). Mã ở [match_hud.gd](../../ui/match_hud.gd).
  - Tham khảo: [Sacred Gambit](https://cadex.itch.io/sacred-gambit/devlog/902155/devlog-5) (băng đổi lượt mang màu đội), [thanh máu vệt trễ](https://forum.godotengine.org/t/delayed-health-reduction-with-indicator-in-textureprogressbar/27228), [Tweens & feedback](https://bjamba.github.io/teach-me-engineering/learn-godot/module-06-juice-polish/lesson-01-tweens-feedback.html) (hiệu ứng vừa phải cho game theo lượt).
- Bản hiện tại chỉ thiết kế cho PC và desktop: kiểm phím, chuột và render 960×540, 640×360. Thao tác chạm và bản điện thoại sẽ nghiên cứu sau. [Quyết định](../plan/README.md#đã-chốt)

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

**Từ 2026-12-07, sảnh là bản đồ đảo nổi** (SD-02, Cổng B lượt 2 đã duyệt, [brief](lobby-map-brief.md)). `ui/lobby.gd` vẽ [tranh nền](../../art/lobby_map.webp), chín lớp công trình trong `art/lobby_map/` và đọc vùng bấm, vị trí nhãn từ `ui/lobby_map.json` (khung 960×540). Bộ chữ và nút dùng chung nằm ở `ui/lobby_hud.gd`.

| Điều khiển | Hành vi |
| --- | --- |
| Công trình mở | Sân Đấu → tab Đấu 1v1, Phòng Tập → tab Phòng tập, Xưởng Rèn → Xưởng, Chợ Mây → Cửa hàng. Rê chuột hoặc focus: viền sáng quanh công trình, nhãn vàng, thẻ "<chế độ> · Vào". |
| Công trình khóa | Bến Khí Cầu, Tháp Vinh Danh, Học Viện Gió, Đấu Trường Đội, Hang Gió: xám nhẹ (bão hòa 40%, tối 15%), ổ khóa cạnh tên, thẻ "Sắp có · <chế độ>". Bấm không mở gì. |
| Nhãn | Baloo 2 ExtraBold 18 px, chữ kem viền nâu `#3b2414`, bóng nhẹ, không tấm nền. |
| Bàn phím | Sân Đấu nhận focus khi mở sảnh. Tab đi vòng Sân Đấu → Phòng Tập → Xưởng Rèn → Chợ Mây → Đấu Trường Đội → Hang Gió → Bến Khí Cầu → Học Viện Gió → Tháp Vinh Danh → Đấu ngay → ảnh đại diện. Mũi tên chọn công trình gần nhất theo hướng. Enter kích hoạt. |
| HUD | Trên trái: ảnh đại diện tròn (mở Nhân vật), huy hiệu cấp, tên, thanh kinh nghiệm. Trên phải: ba ô số dư (rê để xem tên đơn vị) và nút bánh răng Cài đặt. Cột phải: Sự kiện, Xếp hạng đang khóa, đen trắng. Đáy phải: dock Nhân vật, Túi, Cửa hàng, Xưởng, Nhiệm vụ, Bạn bè; hai ô cuối khóa, đen trắng (2026-12-15). Đáy trái: "Đấu ngay" vào Đấu 1v1. Không có lối Nạp Xu. |

Dock đáy và cột phải dùng icon minh họa trần: `art/ui/dock/` (bốn ô đầu commit `3cb4f14`, Nhiệm vụ và Bạn bè 2026-12-15) và `art/ui/side/` ([bốn icon khóa](#bốn-icon-khóa-nhiệm-vụ-bạn-bè-sự-kiện-xếp-hạng-2026-12-15)). Ảnh kiểm tích hợp nằm ở `captures/2026-12-07/sanh-ban-do/out/tich-hop/`. [Concept icon dock](#concept-icon-dock-sd-02) đã duyệt và tích hợp.

### Concept icon dock SD-02

**Trạng thái (2026-12-09):** người dùng duyệt bản lượt 1 nguyên trạng và cho tích hợp luôn (commit `3cb4f14`). Các chỉnh ở lượt 2 bên dưới (quầy rút gọn, tia lửa to, so đĩa kem) **không được dùng**; **Sửa 2026-12-10 (phương án A):** bản dựng lệch concept Gunny vì icon nằm trong đĩa kem và ô vuông tô màu trông như nút. Đã bỏ ô và đĩa; `dock_tile` giờ vẽ icon trần 46 px (48 px khi rê/chọn) trên bóng nền mờ, hover/chọn nhô 3 px, có quầng vàng và nhãn vàng. Ảnh kiểm ở `captures/2026-12-10/dock-tran/` (kịch bản `tools/captures/sd02_dock_trang_thai.gd`).

#### 1. Thành phần

Dải đáy phải gồm sáu icon minh họa đứng trần trên thanh tối mờ (không ô, không đĩa), nhãn do Godot vẽ ở chân icon. Theo thứ tự từ trái sang phải là phi công bán thân, ba lô hai khóa, quầy mái sọc, đe có búa, cuộn giấy có dấu tích (Nhiệm vụ) và hai chibi kề vai (Bạn bè).

#### 2. Chức năng

| Nút | Khi bấm hoặc kích hoạt bằng bàn phím |
| --- | --- |
| Nhân vật | Mở thẻ Nhân vật. |
| Túi | Mở kho đồ. |
| Cửa hàng | Mở phòng thử và mua hàng. |
| Xưởng | Mở khu rèn. |

Ở trạng thái thường, ô nằm cùng hàng và dùng nhãn kem. Khi rê chuột, nhận focus hoặc đang chọn, ô nhô 3 px, viền và nhãn chuyển vàng.

#### 3. So với Sảnh hiện tại

| Thành phần | Hiện tại | Concept |
| --- | --- | --- |
| Hình trong ô | Glyph vẽ bằng đa giác và nét. | Bốn hình minh họa, cỡ đặt 36 px ở 960×540 và 24 px ở 640×360. Lượt 2 tăng diện tích mái sọc, rút quầy gỗ và phóng hai tia lửa của Xưởng. |
| Ô và nhãn | Ô 46×46 px ở khung thiết kế 960×540. | Bản ghép mô phỏng đĩa kem sau mỗi hình và giữ nhãn Baloo từ ảnh Godot. |

Lượt 2 giữ phi công bán thân và ba lô hai khóa. Cả bốn hình chiếm tối đa 860 px theo chiều dài nhất trong khung 1024 px, chừa ít nhất 82 px mỗi cạnh. Ở 24 px, mái sọc đỏ kem và dáng quầy dùng mảng lớn, đĩa kem làm đường viền Túi và Cửa hàng nổi rõ trên hai ô màu ấm. [Tờ cỡ thật](../../captures/2026-12-09/dock-icon/out/concept/luot-2/02-kich-thuoc-that.png)

#### 4. Dựng đồ họa

Dùng ImageGen vẽ riêng bốn hình theo tranh Phi công, Chợ Mây và Xưởng Rèn. Dùng Pillow để ghép bốn ô 1024×1024 trên nền hồng sen, thu đúng cỡ và thay hình trong dải cắt từ hai ảnh Godot. Vùng phủ bởi glyph cũ được tô lại theo màu ô và cung sáng trong `dock_tile`. Bản có đĩa và không đĩa dùng cùng nguồn icon, vị trí và cỡ. [Prompt ảnh](../../captures/2026-12-09/dock-icon/out/PROMPTS.md)

#### 5. Màu và phong cách

Viền nâu ấm, mảng bóng rõ, ánh sáng từ trên trái và chi tiết vật liệu theo tranh đảo. Ô Nhân vật xanh `#4f8fd8`, Túi cam `#e0913a`, Cửa hàng đỏ `#d9574a`, Xưởng xanh ngọc `#3fa39a`. Đĩa kem `#fff4db`, độ mờ 0,85, đường kính 86% chiều rộng ô, nằm tại tâm ô. Nhãn Baloo 2 ExtraBold 16 px ở khung 960×540, viền `#3b2414`.

#### 6. Prompt cho cổng B và tích hợp

> Sau khi người dùng duyệt cổng A của cả bộ, đọc brief SD-02 tại `captures/2026-12-09/dock-icon/BRIEF.md`, bảng Màn hiện hành và mục này. Dùng concept đã duyệt xuất bốn sprite 128×128 theo tên trong brief. Khử viền hồng ở mép sprite và kiểm trên nền xanh, cam, đỏ, xanh ngọc và trắng. Dựng preview trong `captures/` với ô 46×46, tâm ở (683, 487), (757, 487), (831, 487), (905, 487) trên khung 960×540 và tâm icon cao hơn 3 px. Dùng màu ô, nhãn và trạng thái từ `Hud.dock_tile` và `DOCK`. Chụp thường, rê chuột và đang chọn ở 960×540 và 640×360 trên màn hình ảo. Ghi chỗ lệch và dừng chờ duyệt cổng B.
>
> Sau khi duyệt cổng B, thay hình trong `dock_tile` bằng sprite đã duyệt và để Godot vẽ đĩa kem theo thông số đã duyệt. Giữ hành vi chuột, bàn phím và trạng thái của bốn nút. Dọn bốn glyph nếu phần còn lại của HUD không dùng chúng. Chạy `godot --headless --path . --script res://tests/ui_smoke.gd` và xem lại render hai cỡ. Cập nhật bảng Màn hiện hành, tiến độ và bộ nhớ. Báo thay đổi và chờ trước khi commit.

### Concept bốn icon khóa của dock và Sảnh (SD-02, 2026-12-15)

Cổng A đã chốt 2026-12-15: cột phải **A · icon trần**, Nhiệm vụ giữ cuộn giấy, Bạn bè vẽ lại bỏ mũ phi công để không lặp icon Nhân vật. Cổng B chờ duyệt: [tờ 960](../../captures/2026-12-15/side-icon/out/ingame/01-cong-b-960.png) · [tờ 640](../../captures/2026-12-15/side-icon/out/ingame/01-cong-b-640.png) · [ghi chú](../../captures/2026-12-15/side-icon/out/ingame/GHI-CHU-INGAME.md). Icon khóa có hình vẽ đủ alpha, chỉ dùng shader xám, bỏ lớp mờ 0,42 của đĩa glyph tạm. Bản ghép Cổng A dùng bố cục tại `5589b8e` trên `origin/dev`. [Brief](../../captures/2026-12-15/side-icon/BRIEF.md) · [960×540](../../captures/2026-12-15/side-icon/out/concept/04-doi-chieu-960.png) · [640×360](../../captures/2026-12-15/side-icon/out/concept/04-doi-chieu-640.png)

#### 1. Thành phần

Dock sáu ô ở Sảnh và Phòng chờ gồm Nhân vật, Túi, Cửa hàng, Xưởng, Nhiệm vụ và Bạn bè. Hai ô cuối là cuộn giấy có dấu tích và hai chibi kề vai. Ở Sảnh, cột phải gồm hộp quà Sự kiện và cúp Xếp hạng. Phương án A đặt icon trần trên bóng mờ. Phương án B đặt cùng hình trên huy hiệu tròn viền kim loại. Bốn hình mới có ổ khóa góc trên phải và nhãn Baloo 2 ExtraBold do Godot vẽ.

#### 2. Chức năng

Nhiệm vụ, Bạn bè, Sự kiện và Xếp hạng đều ở trạng thái khóa. Bấm không mở trang. Rê chuột hoặc focus hiển thị thẻ “Sắp có · <tên>” theo cơ chế hiện tại của Sảnh và dock chung. Trạng thái màu trên tờ mẫu mô tả ngoại hình khi tính năng được mở sau này. Ảnh ghép chỉ thể hiện trạng thái khóa thông thường.

#### 3. So với bố cục hiện hành

| Thành phần | Hiện tại ở `5589b8e` | Mức lệch | Ghi chú |
| --- | --- | --- | --- |
| Nhiệm vụ và Bạn bè | `SOON` trong `ui/player_menu.gd`, glyph trên đĩa tròn trong `Hud.dock_tile` | Khác cách dựng | Giữ ô 5 và 6. Đổi đĩa glyph thành hình minh họa trần. |
| Sự kiện và Xếp hạng | `SIDE`, glyph trên đĩa trong `Hud.round_button` | Khác cách dựng | Giữ tâm x = 918, y = 116 và 184. Chọn A trần hoặc B tròn cho cả hai. |
| Tính năng và trạng thái | Bốn mục hiển thị khóa và thẻ “Sắp có” | Có sẵn | Ảnh màu phục vụ duyệt hình. Tính năng vẫn chờ làm. |

#### 4. Cách dựng

ImageGen dựng từng hình theo đoạn phong cách dock 2026-12-09. Pillow chuẩn hóa lề 8%, ghép bản màu và xám, giữ alpha và tính Rec.601 × 0,8 như shader. Godot chụp Sảnh và Phòng chờ qua Xvfb ở hai độ phân giải. Ảnh ghép giữ nhãn, vị trí và lớp bóng dock từ bản render. Bản B dùng đĩa đồng viền kim loại theo `round_button` và nhận cùng shader xám như huy hiệu khóa hiện tại. [Prompt ảnh](../../captures/2026-12-15/side-icon/out/PROMPTS.md)

#### 5. Màu và phong cách

Viền nâu sẫm theo `Hud.INK` `#3b2414`, bóng cel và sáng trên trái như bộ dock. Giấy vàng kem và da nâu gần dải `BAG_PARCH` và `BAG_WOOD`. Dấu tích xanh dương, khăn xanh lá, hộp hồng và đế cúp điểm tím giúp phân biệt bản màu. Mẫu lượng tử hóa 8 màu của bốn hình, bỏ nền hồng sen, cho `#411a03` 25,5%, `#c5573e` 16,0%, `#f9b332` 15,2%, `#fad389` 14,7%, `#fddf95` 11,3%, `#832b2a` 8,3%, `#bb8a3c` 4,9%, `#3a2c2a` 4,2%. Khi xám, hình dáng cuộn giấy, hai đầu chibi, nơ lớn và miệng cúp hai quai làm nhiệm vụ nhận diện. [Tờ nền trắng](../../captures/2026-12-15/side-icon/out/concept/02-co-that-nen-trang.png) · [Tờ nền đảo](../../captures/2026-12-15/side-icon/out/concept/02-co-that-nen-dao.png)

#### 6. Prompt cho cổng B sau khi duyệt

Đọc [brief](../../captures/2026-12-15/side-icon/BRIEF.md), [Màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành) và ảnh A/B đã duyệt. Tách bốn PNG 128×128 đã khử viền hồng vào `captures/2026-12-15/side-icon/out/ingame/`. Dựng cảnh thử với `Hud.dock_tile`, `Hud.round_button` và nhãn Baloo của Sảnh. Nhiệm vụ và Bạn bè ở hai ô cuối, cỡ 46/31 px, hoặc 39/26 px trên các trang thu dock 0,85. Sự kiện và Xếp hạng dùng cỡ 40/27 px, tâm x = 918, y = 116 và 184 ở khung tham chiếu. Dùng hình dáng và phương án cột phải người dùng chốt. Giữ nút khóa, ổ khóa, nhãn, thẻ “Sắp có”, điều hướng bàn phím và tên trợ năng. Chụp trạng thái khóa thường, khóa khi rê hoặc focus và mở ở 960×540 và 640×360 trên Xvfb. Ghi sai khác trong `GHI-CHU-INGAME.md` và dừng chờ duyệt trước khi sửa `art/` hoặc `ui/`. Sau duyệt cổng B, cập nhật bảng Màn hiện hành, dọn glyph cũ nếu hết nơi dùng, chạy `ui_smoke` và kiểm lại bố cục ở hai cỡ.

### Phân tích concept sảnh Gunny PC và mobile (2026-12-15)

Ảnh: [Gunny PC](../../tham-chieu/sd-02/01-gunny-sanh-pc.png), [Gunny mobile](../../tham-chieu/sd-02/03-gunny-sanh-mobile.jpg). Phân tích qua `ui-flow`, theo [mẫu sáu mục](../workflow/ui-concept-analysis.md). Chỉ học cơ chế, không chép hình hay tên.

#### 1. Thành phần

Sảnh gồm ba lớp chồng nhau:

| Lớp | Gồm |
| --- | --- |
| Nền | Một tranh lớn: đảo nổi, quảng trường, cây, thác, mây, trời. Chỗ đặt nhà chỉ có nền đất và bóng. |
| Công trình | Mỗi phòng là một hình cắt riêng (Phòng Thi Đấu, Tiệm Rèn, Mê Cung, Lễ Đường…), tên chữ viền đậm đặt cạnh. |
| HUD đè | Trên trái: avatar, cấp, tên, chỉ số. Trên phải: số dư các loại tiền, bánh răng. Cột phải: huy hiệu tròn minh họa (Hàng Ngày, Cộng Đồng, Tính Năng, Phúc Lợi, giải đấu). Cột trái: Thư, Cẩm Nang, mục tiêu 7 ngày. Thanh đáy: Shop, Túi, Pet, Nhiệm Vụ, Phụ Kiện, Bạn Bè, Thư. Bản PC thêm khung chat góc trái dưới. |

#### 2. Chức năng

- Rê chuột lên công trình: viền sáng vàng quanh hình cắt (thấy rõ ở Tiệm Rèn bản mobile). Bấm: vào phòng. Vùng bấm theo dáng nhà, không theo khung chữ nhật (đoán, vì nhà sát nhau mà không bấm nhầm).
- HUD không cuộn theo bản đồ, luôn ở bốn góc. Mỗi nút là icon minh họa cộng nhãn viền; bấm mở bảng tương ứng.

#### 3. So với Sảnh hiện tại

| Chức năng trong concept | Skyline hiện tại | Lệch | Ghi chú |
| --- | --- | --- | --- |
| Nền + công trình tách lớp | `art/lobby_map.webp` + 9 hình cắt `art/lobby_map/`, vùng bấm và nhãn trong `ui/lobby_map.json` | Có sẵn | |
| Sáng viền khi rê | `ui/lobby_building.gdshader` (`outline`), `lobby.gd` `_refresh`, `_pop` | Có sẵn | Thêm phóng 3% và thẻ "Vào" |
| Phòng khóa | Cùng shader: bão hòa 40%, tối 15%, ổ khóa | Có sẵn | |
| Thanh đáy icon minh họa | `Hud.dock_tile`, sáu ô: bốn icon `art/ui/dock/`, Nhiệm vụ và Bạn bè khóa, vẽ tạm đĩa + glyph | Có sẵn | Nhiệm vụ, Bạn bè chờ icon, [brief](../../captures/2026-12-15/side-icon/BRIEF.md) |
| Cột phải icon minh họa | `Hud.side_button` vẽ hộp quà và cúp trần (Sự kiện, Xếp hạng, đều khóa) | **Có** | Icon trần như dock, không huy hiệu tròn (2026-12-15) |
| Cột trái (Thư, Cẩm nang) | Chưa có | Thiếu | Làm khi có tính năng |
| Khung chat | Chưa có | Không làm | Chờ mạng SD-06 |

#### 4. Dựng đồ họa

Nền và công trình là tranh raster vẽ riêng, xếp lớp theo chiều sâu (nhà thấp hơn trên màn hình vẽ sau). Viền sáng và làm xám do engine làm trên alpha của hình cắt, nên hình cắt phải sạch mép. Tên phòng và nhãn nút là chữ engine (font + viền), không vẽ sẵn vào tranh. Icon HUD là sprite minh họa riêng. Skyline làm giống vậy; icon cột phải đi qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).

#### 5. Màu và phong cách

Tranh sáng, bão hòa cao, viền nâu tối, bóng một lớp, sáng từ trên trái. Nhãn chữ kem hoặc trắng viền nâu dày. HUD nền tối trong mờ để không tranh màu với đảo. Skyline giữ tông ấm hơn và nhãn Baloo 2 viền `#3b2414`.

#### 6. Prompt sửa theo concept

> Đọc `captures/2026-12-15/side-icon/BRIEF.md`. Làm cổng A cho bốn icon: Nhiệm vụ, Bạn bè (ô dock, icon trần như bốn icon dock) và Sự kiện, Xếp hạng (cột phải Sảnh). Dùng lại đoạn phong cách chung trong `captures/2026-12-09/dock-icon/out/PROMPTS.md`, trình tờ cỡ thật có bản màu và bản xám khóa, ghép thử dock sáu ô và cột phải (hai phương án icon trần, huy hiệu tròn) ở 960×540 và 640×360. Không sửa `art/`, `ui/`. Dừng chờ duyệt.

#### Thanh dock trên các trang (đối chiếu DDTank41)

DDTank41 (`7fcb552`, `Source Flash/src/`) dùng **một** `MainToolBar` (Cửa hàng, Túi, Thư, Nhiệm vụ, Bạn bè, Cài đặt, Kênh, Quay lại) làm lối tắt ở góc phải dưới. Màn nào cần thì gọi `MainToolBar.Instance.show()` khi vào và `hide()` khi rời; trong từng màn chỉ khóa bớt nút.

| Màn | DDTank41 | Skyline | Lệch |
| --- | --- | --- | --- |
| Sảnh | Hiện (`hall/HallStateView.as:262`) | Hiện, góc phải dưới | Có sẵn |
| Cửa hàng | Hiện, khóa nút Túi (`shop/ShopController.as:250`, `MainToolBar.setShopState`) | Hiện ở dải đáy, nút Cửa hàng sáng (2026-12-15) | Có sẵn, khác: bấm Túi chuyển sang Túi thay vì khóa |
| Túi | Là khung nổi trên màn đang mở, thanh vẫn còn | Hiện ở dải đáy, nút Túi sáng (2026-12-15) | Có sẵn |
| Nhân vật, Xưởng, Cài đặt | (Xưởng: `setStoreEnableFalse` khóa Túi) | Hiện, nút đang mở sáng | Có sẵn |
| Danh sách phòng | Hiện (`roomList/pvpRoomList/RoomListController.as:231`) | Chưa có màn này | Chờ SD-06 |
| Phòng chờ | Hiện (`room/view/states/BaseRoomState.as:48`). Khi đã Sẵn sàng hoặc phòng bắt đầu: khóa Túi, Cửa hàng, Thư, Cài đặt, Quay lại (`setRoomStartState`, gọi ở `BaseRoomView.as:433`, `:616`); hủy thì mở lại (`enableAll`) | Hiện ở góc trái dưới, trang mở đè lên Phòng; khóa khi tìm hoặc đếm vào trận ([SD-02 pha 5](room-rework.md#bố-cục-ghế-theo-concept-a-và-thanh-thao-tác-nhanh-sd-02-pha-5-2026-12-15)) | Có sẵn |
| Tải trận, trong trận | Ẩn (`roomLoading/RoomLoadingState.as:37`, `game/view/GameViewBase.as:149`) | Ẩn | Có sẵn |

**Dock dùng chung (2026-12-15, phương án "chừa dải đáy").** Một bộ dock trong `ui/player_menu.gd` phục vụ cả Sảnh và Phòng (`compact`, `dock_origin`). Túi và Cửa hàng không còn ẩn dock: cả hai trang kết thúc ở y 482 (khung 960×540), dock giữ tọa độ x của màn, xuống `FULL_DOCK_Y` 484 và thu `FULL_DOCK_SCALE` 0,85 để nhãn nằm trong màn hình (`_place_dock`). Để chừa dải đáy:

- Túi: cửa sổ `Rect2(16, 8, 928, 474)` (trước `Rect2(16, 26, 928, 488)`), bảng chỉ số thấp 120 px, hàng chỉ số cách 52, thanh cách 30. Lưới đồ cuộn nên chỉ thấy ít hơn khoảng một phần ba hàng.
- Cửa hàng: hai cửa sổ cao 460 (trước 510). Lưới Nổi bật 3 hàng × 2 (`PAGE_SIZE` 6, trước 8). Mua nhiều giữ 5 hàng, mỗi hàng 76 px (`BULK_STEP`). Phòng thử: sân thử 174, ô thử cách 56, giỏ 150, nút Về sảnh/Mua cao 36.

Kiểm: `ui_smoke` (dock hiện trên Cửa hàng, bốn ô trong dải y 480–540, nút Cửa hàng sáng, bánh răng ẩn), `room_dock` và các test khác đạt; `combat_item_gallery` và `avatar_layers` lỗi sẵn trên `dev`. Ảnh `tools/captures/sd02_dock_chung.gd` (Sảnh và Phòng, mỗi trang, 960 và 640).

**Pha 6 · Hành vi dock (2026-12-15).** Theo ba quyết định trong [kế hoạch pha 6](../plan/sd-02-phong-cho-hud-nghiem-thu.md#pha-6--thanh-dock-chung-trên-các-trang): bấm lại ô của trang đang mở thì đóng trang như ×; ở Cửa hàng ô Túi vẫn bấm được và Túi thay Cửa hàng; trong Phòng dock chỉ khóa khi đang tìm hoặc đếm vào trận, P2 đã Chuẩn bị thì vẫn mở. Khi dock thu 0,85, mép trái ô Nhân vật giữ nguyên (`_place_dock`). Ô khóa vẽ icon mờ 42%, ổ khóa góc và chú thích tối (`Hud.dock_tile`), nên vẫn nhận ra ở thang xám. Từ 2026-12-15 lớp mờ chỉ còn cho ô khóa tạm (Phòng đang tìm); ô chưa có tính năng đã xám bằng shader nên vẽ đủ alpha. Rê chuột hoặc focus vào ô khóa thì thẻ phía trên ô ghi lý do, lấy từ `tooltip_text` (`PlayerMenu._show_lock_reason`). Ô có focus có vòng vàng viền nâu bán kính 27. Tab, ←/→ đi Nhân vật · Túi · Cửa hàng · Xưởng (`dock_tiles()`), Enter mở trang của ô, Esc đóng. Test `tests/dock_pages.gd` (Sảnh: thứ tự, mép trái, không che nút của trang, ô sáng, cỡ ô ≥ 39×35 px ở 640, phím) và thêm ca trong `tests/room_dock.gd`. [Cửa hàng 640](../../screenshots/sd-02/pha-6-dock-chung/dock-tren-cua-hang-640.png) · [Focus trong Phòng 640](../../screenshots/sd-02/pha-6-dock-chung/dock-focus-phong-640.png) · [Phòng đang tìm, dock khóa 960](../../screenshots/sd-02/pha-6-dock-chung/dock-khoa-ly-do-960.png)

**Dock sáu ô (2026-12-15).** Người dùng chốt đưa Nhiệm vụ và Bạn bè vào dock vì sẽ dùng thường xuyên ở mọi màn, như `_goTaskBtn` và `_goFriendListBtn` trong `MainToolBar` của DDTank41; Sự kiện và Xếp hạng ở lại cột phải Sảnh. Hai ô mới hiện ngay ở trạng thái khóa: `PlayerMenu.SOON`, `disabled`, cả ô (chú thích kèm) đen trắng qua `ui/grayscale.gdshader` (`_grey_out`), ổ khóa góc, thẻ "Sắp có · <tên>" khi rê hoặc focus, bấm không mở gì. Icon minh họa của hai ô vào game cùng đợt [bốn icon khóa](#bốn-icon-khóa-nhiệm-vụ-bạn-bè-sự-kiện-xếp-hạng-2026-12-15). Cột phải còn hai nút, cũng đen trắng. Dock Sảnh dời trái (`dock_origin` (512, 464)) để mép phải giữ ở x 940; dock Phòng giữ góc trái dưới, dài tới x 468. Trên Túi và Cửa hàng dock vẫn thu 0,85 trong dải đáy. Phòng Khiêu chiến không còn chỗ cho hai nút P2 ở chân, nên người dùng chọn đưa "Đổi đội" và "Chuẩn bị" lên góc trên thẻ ghế của P2 ([Phòng](room-rework.md#bố-cục-ghế-theo-concept-a-và-thanh-thao-tác-nhanh-sd-02-pha-5-2026-12-15)). Test: `dock_pages` (sáu ô, hai ô khóa không mở trang, Enter trên ô khóa chỉ hiện "Sắp có"), `room_dock` (nút P2 trên thẻ, dock không che), `ui_smoke`. Ảnh `tools/captures/sd02_dock_chung.gd`.

#### Bốn icon khóa: Nhiệm vụ, Bạn bè, Sự kiện, Xếp hạng (2026-12-15)

Đã tích hợp sau hai cổng. [Brief](../../captures/2026-12-15/side-icon/BRIEF.md) · [Cổng B 960](../../captures/2026-12-15/side-icon/out/ingame/01-cong-b-960.png) · [Cổng B 640](../../captures/2026-12-15/side-icon/out/ingame/01-cong-b-640.png) · [Ghi chú cổng B](../../captures/2026-12-15/side-icon/out/ingame/GHI-CHU-INGAME.md)

- Cổng A chốt: cột phải là **icon trần** như dock (không huy hiệu tròn), Nhiệm vụ là cuộn giấy có dấu tích, hộp quà nơ to cho Sự kiện, cúp vàng hai quai cho Xếp hạng. Bạn bè sẽ vẽ lại, bỏ mũ phi công vì lặp icon Nhân vật và trông nhỏ hơn bộ dock (prompt ở `captures/2026-12-15/side-icon/out/PROMPTS.md`, chưa chạy). Hình hiện tại là bản Cổng A.
- Sprite 128×128 cắt bằng `key` của `tools/cut_dock_icons.py` (`captures/2026-12-15/side-icon/out/cat-ingame.py`), bật mipmaps. `DOCK_ICONS` thêm `scroll`, `friends`; `SIDE_ICONS` mới cho `gift`, `trophy`.
- `Hud.side_button` thay `round_button`: icon 40 px tại tâm cũ (918, 116 + 68 × i), bóng bầu dục mờ dưới chân, nóng thì nhấc 3 px, phóng 42 px và quầng vàng; vòng focus bán kính 24.
- Ô chưa có tính năng xám bằng `grayscale.gdshader` ở **đủ alpha** (người dùng duyệt bỏ lớp mờ 0,42, vì icon minh họa mờ thì tan vào mây và nền dock). Ô khóa tạm không có shader vẫn mờ 42%. Ổ khóa vẽ sau vòng focus ở cả hai hàm (`Hud.focus_ring`).
- Nhãn khi rê hoặc focus vẫn xám vì shader phủ cả nút; thẻ "Sắp có · <tên>" và vòng focus báo trạng thái.
- Xóa glyph `scroll`, `gift`, `trophy`, `friends`, đĩa glyph dự phòng và cột màu trong `DOCK`, `SOON`, `SIDE`. `dock_pages` kiểm mọi ô có hình. Ảnh: `tools/captures/sd02_icon_khoa.gd`.

Khi tính năng mở thì bỏ `disabled`, shader và ổ khóa.

### Sảnh chibi tối giản (đã thay)

Sảnh dùng phương án chibi tối giản đã duyệt. Đảo chính có đấu trường và thác nước, cầu đá nối sang nhà tập với bia trên đảo nhỏ. Tranh dùng nét cọ mềm, mái đất nung và ánh sáng ấm. Vùng nền kem bên trái đặt tiêu đề serif và nhân vật P1 mặc bộ đã lưu.

| Điều khiển | Hành vi |
| --- | --- |
| Sân đấu | Nút nền hổ phách, nhận focus mặc định và mở tab Đấu 1v1. |
| Phòng tập | Nút viền xanh, mở tab Phòng tập. Nhấn Tab hoặc ↓ từ Sân đấu để chuyển focus. |
| Cụm người chơi | Chân dung mở Nhân vật. Vàng, Xu và Xu khóa hiện bên phải tên game. |
| Thanh công cụ | Mở Sảnh, Nhân vật, Túi, Cửa hàng, Xưởng, Nạp Xu và Cài đặt. Esc đóng trang trên cùng và về màn bên dưới (SD-15 Pha D). |

Godot vẽ chữ, nút, viền focus và các biểu tượng phía trên [tranh nền WebP 1440×810](../../art/archive/sanh-cu/lobby_chibi.webp). Noto Serif Bold được đóng gói cùng [giấy phép OFL](../../art/fonts/OFL-Noto.txt) để giữ kiểu tiêu đề tiếng Việt trên các thiết bị. [Ảnh Godot 960×540](../../screenshots/sanh-chibi/sanh-960x540.png) · [Ảnh 640×360](../../screenshots/sanh-chibi/sanh-640x360.png)

Mẫu bảy công trình, khung trò chuyện và thanh công cụ thuộc [lần triển khai trước](../../screenshots/sd-04/01-sanh-chinh.png), dùng [tranh nền cũ](../../art/archive/sanh-cu/lobby_island.webp).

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

> **Đã thay.** Cửa hàng nay là [SD-16](../plan/sd-16-shop.md) (`ui/shop_panel.gd`). Túi, thẻ Nhân vật, Xưởng và Cài đặt theo [SD-15 Pha D](../plan/sd-15-bag-info-ui.md#pha-d--trang-thông-tin-cá-nhân-theo-concept-gunny). Nạp Xu đã bỏ khỏi client. Phần dưới chỉ là lịch sử; màn đang dùng ở [bảng Màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành).

- **Cửa hàng** đặt ảnh, tên, thời hạn và giá ngay trên thẻ món. Chọn thẻ để mặc thử trên chibi ở khung bên phải, rồi xác nhận mua bằng đơn vị đã ghi. Có bộ lọc theo loại món và tìm theo tên. [Preview Cửa hàng](../../screenshots/sd-11/cua-hang-preview.png) · [Tham chiếu Shop Gunny PC 3.0](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/gunny-3-0-cua-hang-khoac-ao-moi.html)
- **Túi** đặt nhân vật và các ô đang mặc cạnh lưới vật phẩm sở hữu. Chọn một ô để xem chỉ số, chênh lệch, thời hạn và thao tác phù hợp. Tab Trang bị, Thời trang và Nguyên liệu dùng cùng lưới. Món hết hạn mở Gia hạn từ khung chi tiết. [Preview Túi](../../screenshots/sd-11/tui-do-preview.png) · [Tham chiếu Túi Gunny PC](https://gunnypc.vnggames.com/tin-tuc/hang-ngay/mot-so-thay-doi-giao-dien-trong-phien-ban-suc-manh-thoi-trang.html)
- **Nhân vật và thanh công cụ** đặt chân dung, tên và trạng thái hồ sơ bên trái thanh trên. Ba số dư nằm bên phải. Thanh dưới dùng biểu tượng kèm nhãn cho Sảnh, Nhân vật, Túi, Cửa hàng, Xưởng, Nạp Xu và Cài đặt. Khung Nhân vật mở ngay trên đảo, hiện bộ đang mặc và phần chỉ số cộng từ đồ. [Preview Nhân vật](../../screenshots/sd-11/thanh-nguoi-choi-preview.png) · [Thanh menu Gunny PC](https://gunnypc.vnggames.com/thuvien/huong-dan-29/giao-dien-game.html) · [Thông tin nhân vật Gunny Mobi](https://gunnymobi.vn/bai-viet/huong-dan/giao-dien-tro-choi.html)

Đã đưa bố cục duyệt vào Godot. Túi dùng Lưu bộ đồ và Hủy khi có thay đổi. Xưởng hiện thẻ rèn và ghép, Nạp Xu hiện gói mô phỏng và tỷ lệ đổi, Cài đặt lưu lựa chọn giảm chuyển động. Đã kiểm tra bố cục ở 960×540 và 640×360 trên Xvfb cùng luồng chuột và bàn phím trong smoke test. Kiểm tra chạm trên thiết bị thật còn chờ. [Cửa hàng trong Godot](../../screenshots/sd-11/cua-hang-godot-960x540.png) · [Túi trong Godot](../../screenshots/sd-11/tui-do-godot-960x540.png) · [Nhân vật trong Godot](../../screenshots/sd-11/nhan-vat-godot-960x540.png)

**SD-15 (2026-12-04):** Túi đổi tab đầu thành **Nhân vật** theo bố cục DDTank41: tên, cấp và thanh kinh nghiệm; sáu ô đeo quanh hình (thêm ô Vũ khí mở tab Vũ khí); bốn chỉ số tổng có ▲▼ khi bản nháp khác bản đã lưu; cột Sát thương, HP tối đa, Giảm sát thương, Thể lực, Chí mạng. Chọn món làm sáng ô đeo; bấm lại món đang chọn để mặc. Chân Túi có ví. Khung Nhân vật ở Sảnh thành thẻ tóm tắt cùng nguồn số `Economy.profile_summary`. [Kế hoạch và ảnh](../plan/sd-15-bag-info-ui.md#pha-b--tab-nhân-vật-theo-bố-cục-41)

**SD-15 Pha D (2026-12-07):** Túi thành cửa sổ nổi trên sảnh theo bố cục concept Gunny: thông tin cá nhân (huy hiệu cấp, ô đeo 3 + 3, thanh KN, bảng chỉ số và tấm màu chỉ số suy ra) luôn ở bên trái, lưới 7 cột với tab dọc Trang phục, Vũ khí, Đạo cụ ở mép phải, hộp chi tiết dưới lưới, ví và Sắp xếp. Mặc hoặc tháo là lưu ngay, không có Hoàn tác hay Lưu; ▲▼ cạnh chỉ số cho thấy món đang chọn đổi gì nếu mặc. Không có Ma công, Ma kháng, Lực chiến; vòng hào quang quanh nhân vật để dành cho đẳng cấp trang bị. Theme theo concept: khung gỗ nâu viền vàng, tấm giấy kem, ô kem, nút chính vàng bóng, mục đang bật màu cam, nút đóng đỏ; Nhân vật, Cửa hàng, Xưởng và Cài đặt dùng chung khung này. Mọi trang mở từ sảnh (Nhân vật, Túi, Cửa hàng, Xưởng, Cài đặt) là modal: đóng bằng ×, Esc hoặc bấm ngoài khung thì về đúng màn bên dưới, sảnh giữ nguyên. [Pha D](../plan/sd-15-bag-info-ui.md#pha-d--trang-thông-tin-cá-nhân-theo-concept-gunny)

## Duyệt lại Sảnh, phòng chờ và HUD Bến Mây

**Đã tích hợp theo bố cục duyệt:** [Túi Vũ khí](../../screenshots/sd-11/vu-khi-chung-preview.png), [Sảnh](../../screenshots/sd-02/sanh-bo-cuc-preview.png) và [Phòng 1v1](../../screenshots/sd-02/phong-1v1-bo-cuc-preview.png). Súng chuẩn có một mục, các ống gió là kiểu dáng.

Gunny PC dùng các khu trên bản đồ Sảnh làm lối vào, có thanh chức năng riêng bên dưới. Phòng chờ cho thấy vị trí người chơi và cấu hình trước trận. Hướng dẫn chiến đấu minh họa dáng hạ thấp khi giữ trái hoặc phải, mũi tên lên/xuống chỉnh góc, giữ–thả Space để bắn. Danh sách hỗ trợ phân biệt thêm phát, tỏa tia, tăng sát thương, Băng và Bay. [Sảnh Gunny PC](https://gunnypc.vnggames.com/gioi-thieu-2020/huong-dan-29/giao-dien-game.html) · [Phòng Đấu Classic](https://gunnypc.vnggames.com/su-kien/phien-ban-moi-gunny-dau-truong-classic/dau-classic.html) · [Cách di chuyển và bắn](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html) · [Đạo cụ Gunny PC](https://gunnypc.vnggames.com/gioi-thieu-2020/gioi-thieu-28/dao-cu-99.html)

| Chốt cần duyệt | Phương án đề xuất | Tiêu chí khi triển khai |
| --- | --- | --- |
| Sảnh và phòng chờ | Nhân vật bên trái, Đấu 1v1 ở giữa, Phòng tập bên phải. Ví ở đầu màn hình, Túi, Cửa hàng, Xưởng, Cài đặt ở chân. Phòng 1v1 đặt hai ghế với lựa chọn vũ khí cạnh nhau. Bản đồ và cấu hình ở bên phải, Hỗ trợ trận và Bắt đầu ở dưới. | Mỗi lối vào mở đúng chế độ. Đổi sân cập nhật ảnh và tên. Phòng tập thay ghế P2 bằng bia và hướng dẫn tập. Hai ghế hiển thị đúng đồ, sân và hỗ trợ được giữ khi về phòng. Ví đọc đủ số dư tối đa. |
| Súng và ống gió | Một mục Súng chuẩn trong danh sách Vũ khí. Các kiểu Ống gió Mây, Đồng, Đất nung, Bạc, Cuộn nằm trong ô Kiểu dáng của mục này và dùng chung thông số, cách cầm và đạn. Chín vũ khí có cơ chế riêng vẫn có ô riêng trong cùng danh sách. | Gỡ hai bộ lọc Cơ bản và Ống gió. Lưu và đọc lại kiểu đã chọn. Kiểu đã sở hữu trong hồ sơ cũ vẫn chọn được. Các kiểu dùng chung bộ thông số hiện có, trang bị khác giữ đúng vai trò. Phòng chờ dùng cùng tên và hình kiểu đang chọn. |
| Dáng nhân vật | Giữ bò sát đất và nằm bắn. Dùng chu kỳ chung cho mọi bộ, thân thấp, tay chân luân phiên, quay theo phím di chuyển. Vũ khí cất ở lưng hoặc hông theo món, đưa lên tay lúc tích lực. | Chạy chu kỳ theo quãng thực đi, dừng khi nhả phím, vướng vật cản hoặc hết quãng. Phi công nam, Bưu tá Mây nữ và một bộ ghép cũ giữ cùng bộ trạng thái. [Đặc tả đồng bộ trang phục](avatar-layering-and-animation.md#14-giữ-bò-sát-đất-và-nằm-bắn) |
| Hỗ trợ và HUD | Người đến lượt ở trên trái, hai phía và gió ở trên giữa, bộ đếm lớn ở giữa, minimap và hỗ trợ bên phải. Góc, lực và số liệu người đang điều khiển ở dải đáy. | Đọc được độ và lực khi tích. Nhìn ra món đã chọn, xung đột, thiếu thể lực và hết lượt dùng. Giữ–thả Space, nút bắn và chỉnh góc bằng chuột đều hoạt động. Nhân vật và quỹ đạo đọc rõ ở 960×540 và 640×360. |
| Phạm vi luật | Giữ quãng đi 180 mỗi lượt và thể lực 240 hiện hành, tách hai thước. Giữ các mức phí +1/+2/×3/Băng/Bay là 70/130/120/150/150 và quy tắc kết hợp hiện có. | +1 và +2 thay nhau, ×3 được dùng kèm +1 hoặc +2 theo ngân sách thể lực, Băng và Bay thay nhau. Bấm bỏ hỗ trợ đã chọn khi đang ngắm hoàn phí. Khung Nộ báo mức tích và chỉ cho bật khi hợp lệ. Theo dõi riêng đề xuất gắn đi bộ với thể lực khi có số liệu chơi thử. |

### HUD chi tiết để duyệt

Bố cục theo ảnh người dùng đã vào bản Godot. Đồng hồ 1v1 chạy 20 giây theo bước mô phỏng khi đang ngắm, dừng đếm trong lúc đạn bay và khi mở hướng dẫn local. Hết giờ hủy tích lực và chuyển lượt mà không phát đạn. Phòng tập dùng các điều khiển riêng và không giới hạn thời gian ngắm. Bản dựng chạy thật được kiểm tra ở 960×540 và 640×360.

Bản bố cục mới nhất dựa trên ảnh đối kháng người dùng gửi. Góc trái trên hiện chân dung, ghế và vũ khí của người đến lượt. Tâm phía trên hiện hai ghế đối kháng, gió và số lượt. Số giây đếm ngược lớn ở giữa màn, tách khỏi hàng gió. Góc phải trên là minimap. Mép phải là thanh buff dọc. Dải đáy có đồng hồ góc bên trái, thước lực ở giữa và HP, thể lực, Nộ dạng số kèm thước của người đang điều khiển ở bên phải. Nhãn HP nhỏ theo từng nhân vật. [HUD lượt P1](../../screenshots/sd-02/hud-doi-khang-p1-preview.png) · [HUD lượt P2](../../screenshots/sd-02/hud-doi-khang-p2-preview.png)

Nghiệm thu khi tích hợp: chuyển lượt đổi đồng thời chân dung và bộ chỉ số đang điều khiển, giữ số đếm và gió ở vị trí cố định. Số đếm không che nhân vật hoặc đường ngắm. Đọc được vạch lực trước, số lực hiện tại, cung góc theo hướng quay và lý do khóa buff ở 960×540 và 640×360. Mẫu 1v1 hiển thị một chân dung cho mỗi phía, lấy danh sách ghế thực của mode khi mở rộng tổ đội. Ô chân dung cắt hình theo góc bo của khung (`clip_children`), nên mũ cao như Mào Tù Trưởng không đè lên góc; mặt giữ cùng cỡ với các mũ khác (chốt 2026-12-10).

**Gió và đồng hồ (SD-02 2.1, 2026-12-14).** Ô "Hiệp trước" (gió ở lượt ngắm trước của cùng ghế) dời từ dưới mũi tên sang bên phải mũi tên, giữa mũi tên và chân dung P2 (`PREVIOUS_WIND_RECT` trong `ui/match_hud.gd`): tiêu đề cỡ 11, số cỡ 15, viền mảnh. Ô cách số đồng hồ khoảng 19 px ở 960×540 (tối thiểu 6 px, tương đương 4 px ở 640×360) và cách đầu mũi tên gió ít nhất 4 px ở mọi hướng. Lượt đầu của mỗi ghế ẩn ô. Đồng hồ giữ chỗ cũ: vàng khi còn giờ, từ 5 giây đổi số đỏ viền vàng, "Tạm dừng" khi tích lực, ẩn khi đạn bay, hết giờ báo "Hết thời gian ngắm." và sang lượt. Test `tests/hud_wind_clock.gd`, kịch bản chụp `tools/captures/sd02_hud_gio_dong_ho.gd`.

**Ghế và HP (SD-02 2.2, 2026-12-14).** Dưới mỗi chân dung ở cụm ghế trên có vạch HP rộng 60 px theo màu đội và số HP hiện tại cỡ 15 (`SEAT_HP_*` trong `ui/match_hud.gd`). Nhờ đó HP đối thủ vẫn đọc được khi camera chỉ thấy người đang đi. Ghế đang đi có viền vàng quanh chân dung. Khi trận kết thúc, viền chuyển sang người thắng. Rê chuột lên chân dung để xem "P1 · Đang đi" và "Máu x / tối đa". Thanh Máu ở cụm dưới ghi số hiện tại/tối đa của ghế đang chơi. HP và HP tối đa lấy từ `MatchRules.health`/`max_hp`, nên trận Công bằng và trận Chỉ số thật có HP tối đa khác nhau đều đúng. Phòng tập giữ thẻ HP trên đầu nhân vật và bia, không hiện vạch ở cụm trên. Test `tests/hud_seats_hp.gd`, kịch bản chụp `tools/captures/sd02_hud_ghe_hp.gd`.

**Góc và lực (SD-02 2.3, 2026-12-14, đã thay bằng [GM-17](#thước-lực-theo-ddtank41-sd-12-gm-17)).** Mặt số góc ghi góc hiện tại. Khi tích lực, một chip trên hàng số chạy theo đầu thanh và ghi % lực chính xác. Nhãn số nằm dưới chip được ẩn. Hai loại mốc phân biệt bằng hình và nét:
- Mốc tự đặt: tam giác đỏ đặc phía trên thước, kèm nét liền.
- Mốc phát trước: nét đứt màu sáng, kèm tam giác rỗng dưới thước. Phần xám mờ vẫn tô tới mức này. Nét đứt vẽ đè lên phần đang tích, nên vẫn thấy khi tích vượt qua.

Rãnh thước chứa lời nhắc. Khi ngắm, rãnh ghi "Giữ Space hoặc giữ thanh để tích lực". Khi tích, rãnh ghi "Thả để bắn" cạnh đầu thanh. Khi viên +1/+2 còn chờ (GM-14), rãnh ghi cách chỉnh góc cho viên tiếp. Hộp hướng dẫn thêm hai dòng giải thích hai loại mốc. Mở hướng dẫn khi đang tích sẽ hủy lực. Esc đóng hướng dẫn trước khi rời trận. Test `tests/hud_ruler_readout.gd`. Kịch bản chụp cũ `sd02_hud_goc_luc.gd` đã thay bằng `tools/captures/gm17_thanh_luc.gd`.

**Cỡ chữ và vùng bấm (SD-02 2.4, 2026-12-14).** HUD dựng ở 960×540 và co theo `canvas_items`. Ở 640×360, mọi thứ thu còn 2/3. Vì vậy chữ quan trọng phải có cỡ ít nhất 15 px trong tọa độ 960 thì mới đạt 10 px thật ở 640. Cỡ chữ đã tính cả tỷ lệ của nút cha.

| Chữ | Cỡ ở 960 | Ở 640 |
|---|---|---|
| Số gió | 21 | 14 px |
| Gió hiệp trước | 15 | 10 px |
| Đồng hồ | 62 | 41 px |
| HP ghế | 15 | 10 px |
| Số Máu, Thể lực dock (trước 11, rồi 15; 2026-12-15 còn 13 rồi 85% → 11) | 11 | 7,3 px |
| Góc (11 × 1,4) | 15,4 | 10,3 px |
| Số thước Lực (chip % cũ 17; GM-17 18 × 0,88; 2026-12-15 còn 85% → 15 × 0,88) | 13,2 | 8,8 px |

Thay đổi khác:
- Chữ nhắc trong rãnh thước giữ cỡ 13 (khoảng 7,6 px ở 640) để nằm lọt giữa các vạch chia. Dòng "Space / Thanh lực · Giữ rồi thả" trong hộp hướng dẫn cũng ghi lại nội dung này.
- Hộp hướng dẫn nới từ 780×444 lên 880×492. Trước đó, ở trận có đạo cụ, cột luật tràn khỏi khung, cột Điều khiển cũng tràn 3 px. Nút đầu hàng dùng chữ 15.

Test `tests/hud_readable_sizes.gd` chạy ở cả hai cỡ. Test đo cỡ chữ thật và kiểm hai cột hướng dẫn nằm gọn trong khung. Test còn đưa chuột qua phép co của cửa sổ và kiểm các nút sau:
- thước: tích lực, thả để bắn, bấm hàng số đặt mốc;
- mặt số;
- Bỏ lượt;
- Hướng dẫn và Đóng;
- Chơi lại và Về phòng ở góc trên và trên bảng kết quả.

Khi trả lại cỡ chữ cũ và khung hướng dẫn cũ, test báo HP dock 7,3 px, chip 9,97 px và cả hai cột hướng dẫn tràn. Kịch bản chụp `tools/captures/sd02_hud_co_anh.gd` gồm:
- P1 trên nền trời sáng;
- đạn đang bay;
- P2 đang ngắm;
- P2 với tháp xanh đậm sau Bỏ lượt và dòng thông báo;
- hộp hướng dẫn.

Mỗi ảnh chụp ở cả hai cỡ, kèm ảnh cắt cụm trên và dock. Ảnh chụp trên sân Bến Mây, trước khi `dev` lưu trữ sân này. Bến Mây không có trời tối. Ca nền tối nhất là tháp đậm nằm sau cụm giữa, còn gió và đồng hồ vẫn nằm trên trời. Từ khi merge, test và kịch bản chụp mở Đền Đỉnh Gió (`battle/wind_temple.tscn`). `DARK_POINT` chưa được chỉnh lại cho sân này.

#### Dòng phản hồi và ô khóa đọc được trên nền sáng (SD-02 pha 5, 2026-12-15)

Rà thang xám ở 640×360 cho thấy dòng phản hồi dưới Bỏ lượt ("Đã dùng Băng.", "Bấm ? hoặc H…") là chữ nhỏ nằm thẳng trên trời, và ô đạo cụ bị món khác khóa chỉ có ổ khóa 9 px ở góc. Đã sửa bằng code, không thêm tài sản hình:

- `feedback_label` có nền thuôn xanh đậm 78% viền kem mờ, ôm theo bề rộng chữ (`_fit_feedback`) và căn giữa trong dải 246 px. Dòng rỗng thì ẩn.
- `ItemIcon` khi khóa: icon đen trắng mờ còn 42% (ô chỉ thiếu thể lực mờ 58%), ổ khóa 14 px đặt giữa icon thay cho huy hiệu góc.

Kiểm: `ui_smoke`, `hud_item_bag`, `hud_turn_count`, `hud_camera_look` và các test HUD pha 2–4. Ảnh `tools/captures/sd02_hud_pha4_bang_chung.gd`, [ô khóa và dòng phản hồi ở 640, màu và xám](../../screenshots/sd-02/pha-5-phong-cach/hud-phan-hoi-o-khoa-640.png).

#### Bằng chứng pha 4 (SD-02, 2026-12-15)

Nhánh `sd-02/hud-pha-4`, sau commit 4.4 `ef30391`. Đền Đỉnh Gió, gió 0, P1 súng trái cây mang Băng + Bay từ Phòng chờ, P2 lựu đạn túi trống. Kịch bản `tools/captures/sd02_hud_pha4_bang_chung.gd`. `ui_smoke`, `match_rules_items` và 12 test HUD, Phòng chờ khác đạt.

Ảnh ghép, đọc trái sang phải, trên xuống dưới:
1. P1 ngắm, ba ô túi Băng, Bay, Trống
2. V xem đối thủ: nhãn "Đang xem đối thủ · V quay về", minimap ghi "V · quay về", khung camera vàng
3. P1 bấm ô Băng mua: các món chồng nhau hiện ổ khóa, F cũng khóa
4. Đạn Băng đang bay, camera theo đạn, minimap có chấm đạn trắng
5. Điểm chạm: P2 bị đóng băng, minimap có dấu ✕, P1 được thêm một lượt
6. Lượt sau của P1: bóng thưởng trên sân và thoi tím trên minimap, ô +2 miễn phí viền vàng, ô Băng đã dùng mờ kèm 0

Ảnh động 640 quay lại lượt dùng Băng mua: bấm ô túi, tích lực, đạn bay, trúng và đóng băng P2.

[960, ghép](../../screenshots/sd-02/pha-4-nghiem-thu/bang-chung-960-ghep.png) · [640, ghép](../../screenshots/sd-02/pha-4-nghiem-thu/bang-chung-640-ghep.png) · [ảnh động dùng Băng mua, 640](../../screenshots/sd-02/pha-4-nghiem-thu/bang-chung-dung-bang-mua-640.gif)

#### Hồi quy bóng thưởng trên HUD mới (SD-02 pha 4.4, 2026-12-15)

Rà bóng thưởng Q7 ([tích hợp](bong-bay-thuong-dao-cu.md#tích-hợp-2026-12-14)) sau minimap 4.1, camera 4.2 và túi 4.3. Món thưởng chỉ là +1, +2, x3 và các mức sát thương, nên luôn nằm ở cột số bên phải, không đụng ba ô túi.

- **Giữ nguyên:** dấu thoi tím trên minimap khác hình và màu với P2 (vuông) và điểm chạm (✕ trắng). Đạn đi qua bóng thì dấu mất, dòng "+ tên món" hiện, icon bay vào đúng ô ở cột số. Viền vàng chỉ hiện ở lượt của người sở hữu; người kia không thấy. Dùng món thì viền mất. Phòng tập và trận tắt đạo cụ không có bóng và không viền ô nào.
- **Sửa 1, ô thưởng bị khóa:** từ SD-07 (dùng là mất, món chồng nhau thì khóa), Bay khóa +2. Trước đây ô +2 vừa có ổ khóa xám vừa có viền vàng, như thể vẫn bấm được. Nay ô bị khóa chỉ hiện ổ khóa, món thưởng vẫn giữ, và viền vàng hiện lại ở lượt sau khi ô hết khóa (`_free_frame_shown()`).
- **Sửa 2, chơi lại:** dòng "+ tên món" của trận trước có thể còn bay tới 1,6 s sau khi bấm Chơi lại. Nay Chơi lại xóa luôn (`hud.clear_balloon_rewards()`).

Test `tests/hud_reward_balloon.gd` chạy arena thật: bóng nở trên điểm hợp lệ, minimap vẽ dấu, đạn P1 nhặt bóng, HUD phát dòng thưởng, dấu mất, viền theo người sở hữu, ô bị Bay khóa ẩn viền rồi hiện lại lượt sau, phím 1 dùng +2 miễn phí, Chơi lại xóa hết; Phòng tập và trận tắt đạo cụ không có bóng. Thử phá: bỏ một trong hai chỗ sửa thì test báo lỗi đúng ca đó. Kịch bản chụp: `tools/captures/sd02_hud_reward_balloon.gd` (ô khóa) và `tools/captures/sd07_bong_bay_thuong.gd` (nở, nhặt).

Ảnh nghiệm thu. Ảnh ghép 640: hàng trên là trước, hàng dưới là sau; ba cột là +2 miễn phí sẵn sàng, sau F (Bay khóa +2), lượt sau vẫn giữ. Ảnh cột số 960: trước sẵn sàng, trước khi khóa, sau sẵn sàng, sau khi khóa. Ảnh nhặt 960: Đền Đỉnh Gió ở trên, Đoàn Tàu Mây ở dưới; trái là bóng lơ lửng, phải là 1 s sau khi nhặt.

[Ô khóa, 640](../../screenshots/sd-02/pha-4-nghiem-thu/bong-thuong-khoa-640-truoc-sau.png) · [cột số, 960](../../screenshots/sd-02/pha-4-nghiem-thu/bong-thuong-cot-960-truoc-sau.png) · [nở và nhặt, 960](../../screenshots/sd-02/pha-4-nghiem-thu/bong-thuong-nhat-960.png)

#### Túi đạo cụ trong trận và lý do khi ô bị khóa (SD-02 pha 4.3, 2026-12-15)

Rà hiện trạng (P1 mang Băng + Bay, P2 túi trống) cho thấy ba chỗ hụt:
- Bấm 1–8, F hay chuột vào ô không dùng được thì không có phản hồi. Lý do chỉ có trong tooltip khi rê chuột.
- Ô Băng không mang bị ẩn, để lại khung trống. Ô Hạt nhân không mang thì vẫn hiện mờ kèm số 0.
- Số trên ô Bay cộng lượt mua với lượt nội tại, nên không biết lần tới tiêu lượt nào và bản nội tại có đang hồi không.

Tham khảo: [Diigii's Ability Tracker](https://www.curseforge.com/wow/addons/diigiis-ability-tracker) báo bằng chữ giữa màn khi kỹ năng không dùng được. [Ghi chú vá Blink của Overwatch](https://us.forums.blizzard.com/en/overwatch/t/quality-of-life-dream-patch-notes/333009) tách số lần còn lại khỏi tiến độ hồi.

Người dùng chốt (2026-12-15), làm sau khi [SD-07 dùng là mất](../plan/sd-07-item-use-immediate.md) vào `dev`:
- **Ô túi:** ba ô cạnh thanh máu là đúng ba ô túi chọn ở Phòng chờ, giữ thứ tự. Món trùng là các ô riêng, mỗi ô dùng một lần. Ô trống ghi "Trống". Ô đã dùng ở lượt trước mờ và ghi 0. Ô nhận mọi món mua được, để thêm Ẩn thân, Hồi máu, Xuyên giáp… theo [SD-07](../plan/sd-07-items.md) sau này; 4.3 chưa thêm luật món mới.
- **Khiên** rời dải túi, sang cạnh Bay sẵn có (F) ở đầu dock. Thước lực dời phải 30 px (`POWER_STRIP_AT` 185, rộng 493) để hai ô không đè chữ "Lực".
- **Bay mua tách khỏi Bay sẵn có:** F chỉ dùng bản nội tại, tự hồi sau 2 lượt trận. Ô Bay mua dùng được khi F đang hồi và không làm F hồi lại. Ô F không còn ghi số lần; khi đang hồi, ô mờ và ghi số lượt còn chờ (số giữ đậm trên ô mờ). Luật ở [Bay nội tại và Bay mua](../rules/health-and-skills.md).
- **Lý do khi bấm:** phím 1–8, F, Q và chuột vào ô khóa (kể cả ô Khiên, Nộ) đều ghi lý do lên dòng phản hồi, dạng "+2 · Không dùng cùng Bay." hay "Bay sẵn có · Hồi sau 1 lượt nữa.". Chữ ngắn để vừa dòng 246 px (cỡ 11). Chỉ báo khi đang ngắm. Lý do dùng chung hàm với tooltip (`item_block_text`, `bag_block_text`, `rage_block_text`, `skill_block_text`).

Luật: `MatchRules.set_bags()`, `bags`, `bag_spent`, `bag_turn`, `bag_block()`, `use_bag()`, `Block.EMPTY`. Trong túi, `use_item(FREEZE)` tiêu ô đầu tiên chưa dùng chứa Băng. HUD: `bag_buttons`, `bag_icons`, `bag_empty_labels`, tín hiệu `bag_requested`. Bỏ `carried_loadouts` và `set_carried_loadouts`.

Test `tests/hud_item_bag.gd` chạy arena thật theo kịch bản của kế hoạch. Test kiểm:
- thứ tự ô, ô trống, Khiên cạnh Bay và cách thước;
- F không tiêu ô mua, ô mua ghi đã dùng Bay sẵn có;
- ô khóa, phím khóa, ô trống, Nộ khóa đều báo lý do vừa dòng;
- P2 túi trống vẫn dùng được Bay sẵn có và cột số;
- F đang hồi ghi số lượt, ô Bay mua vẫn dùng được và không đổi hồi chiêu;
- dải buff giữ Bay lúc tích lực và khi đạn bay, xóa khi sang lượt;
- ô đã dùng mờ kèm 0 ở lượt sau.

`match_rules_items` thay ca Bay mua cũ bằng ca ô riêng. `ui_smoke` và `room_purchases` đọc túi theo ô.

Thử phá: bỏ dòng báo lý do thì test báo 7 lỗi. Cho Bay mua làm F hồi lại thì test báo 1 lỗi. Kịch bản chụp: `tools/captures/sd02_hud_bag_slots.gd`.

Ảnh nghiệm thu. Ô của ảnh ghép, theo thứ tự:
1. P1 ngắm
2. P1 dùng F
3. P2 túi trống
4. P2 bấm ô trống
5. P1 bấm F khi đang hồi
6. P1 dùng Bay mua

[Trước, 640](../../screenshots/sd-02/pha-4-nghiem-thu/dao-cu-truoc-640-ghep.png) · [sau, 640](../../screenshots/sd-02/pha-4-nghiem-thu/dao-cu-sau-640-ghep.png) · [dock 960: hai hàng trên là trước, bốn hàng dưới là sau](../../screenshots/sd-02/pha-4-nghiem-thu/dao-cu-dock-960-truoc-sau.png)

#### Báo đang xem chỗ khác (SD-02 pha 4.2, 2026-12-15)

Camera, bấm/kéo minimap và phím V có từ SD-12 GM-11. `ui_smoke` đã kiểm camera mở trên người đang đi, V xem đối thủ, bấm minimap, tích lực thì quay về, camera theo đạn và đổi lượt. Chỗ hụt: khi đang xem đối thủ hay chỗ khác, màn hình không báo gì. Dòng tiêu đề minimap vẫn ghi "V · đối thủ", dù lúc đó V đưa về người đang đi. DDTank41 (`7fcb552`, `smallMap`) cũng không báo. [Sims 4](https://thenerdstash.com/how-to-get-out-of-free-camera-in-the-sims-4) là ví dụ ngược: chế độ camera tự do không nói cách thoát, nên người chơi bị kẹt.

- **Nhãn "Đang xem…":** viên nhãn cỡ 15 (khoảng 10 px ở 640) giữa màn, y198, dưới dòng phản hồi. Chữ là "Đang xem đối thủ · V quay về", "Đang xem bia · V quay về" ở phòng tập, hoặc "Đang xem chỗ khác · V quay về" sau khi bấm minimap. Nền tối, viền vàng `#ffd475`, rộng vừa chữ.
- **Minimap:** gợi ý đổi thành "V · quay về" màu vàng, khung camera đổi từ kem sang vàng.
- **Khi nào ẩn:** chỉ hiện trong pha ngắm khi `camera_peek` hoặc `camera_manual` bật. Arena gửi trạng thái qua `hud.camera_look` (`SEAT`, `OPPONENT`, `FIELD`). Nhãn ẩn dưới băng "Đến lượt" và khi đang báo thiếu thể lực di chuyển, nhưng gợi ý trên minimap vẫn đổi. Tích lực, đạn bay và đổi lượt đưa camera về nên mọi dấu hiệu tắt.
- Bấm minimap khi đạn bay vẫn không có tác dụng: khung đang bám đạn nên người chơi thấy camera không đổi. Không thêm mũi tên ở mép màn hình chỉ người đang đi, vì minimap đã cho thấy vị trí.

Test `tests/hud_camera_look.gd` chạy arena thật, cả thường lẫn Giảm chuyển động, rồi phòng tập. Test kiểm:
- chữ của gợi ý minimap, màu vàng và nhãn khi bấm V, khi bấm minimap, khi bấm V lần nữa và khi bấm V sau minimap;
- nhãn cỡ ≥15, nằm giữa màn, vừa chữ, không chạm minimap, dòng phản hồi hay chữ "Giây còn lại";
- nhãn ẩn dưới băng lượt rồi hiện lại, tắt khi tích lực, khi đạn bay và khi sang lượt sau;
- khung minimap bằng đúng khung camera khi xem đối thủ, khi đạn bay và khi đổi lượt.

Thử phá: để HUD luôn coi là không xem chỗ khác thì test báo lỗi ở cả hai chế độ chuyển động. Kịch bản chụp: `tools/captures/sd02_hud_camera_look.gd`.

Ảnh nghiệm thu, các ô theo thứ tự: ngắm, V đang chạy, V đã tới, bấm minimap, đạn bay, đổi lượt. [Trước, V xem đối thủ, 640](../../screenshots/sd-02/pha-4-nghiem-thu/camera-truoc-xem-doi-thu-640.png) · [sau, 640](../../screenshots/sd-02/pha-4-nghiem-thu/camera-sau-640-ghep.png) · [sau, Giảm chuyển động, 640](../../screenshots/sd-02/pha-4-nghiem-thu/camera-sau-giam-chuyen-dong-640-ghep.png) · [cận nhãn và minimap, cột trái 960, cột phải 640](../../screenshots/sd-02/pha-4-nghiem-thu/camera-nhan-dang-xem-960-640.png)

#### Minimap đọc bằng hình (SD-02 pha 4.1, 2026-12-15)

Minimap cũ chỉ phân biệt dấu bằng màu. Đạn và vòng điểm chạm dùng hổ phách `#ffc87c`, gần trùng P2 `#ffc17d`. Khi hai ghế sát nhau, chấm P2 đè mất người đang đi. Ở 640 cạnh dọc khung camera mảnh 1 px nên mất. Tiêu đề "Bản đồ · 1 ô = 1/10 màn" cỡ 11 (khoảng 7 px) không có tên sân. DDTank41 (`7fcb552`, `smallMap/SmallPlayer.as`, `SmallMapTitleBar.as`) có tên sân trên thanh tiêu đề nhưng cũng chỉ tách ghế bằng màu. Bản này theo hướng "màu chỉ củng cố hình" của [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-fixed-colour-alone/) và [Xbox XAG 103](https://devdocs.xbox.com/gaming/accessibility/xbox-accessibility-guidelines/103).

- **Dòng tiêu đề:** tên ngắn của sân cỡ 13 bên trái ("Đền Gió", "Tàu Mây"), gợi ý "V · đối thủ" cỡ 12 bên phải. Tên sân chuyển từ `ui/hub.gd` sang `battle/duel_map.gd` (`Maps.NAMES`, `Maps.SHORT_NAMES`) để phòng và HUD dùng chung. Tooltip ghi tên đầy đủ, tỉ lệ "1 ô = 1/10 màn" và thao tác bấm/kéo/V.
- **Dấu ghế:** P1 là chấm tròn, P2 ô vuông, bia phòng tập hình thoi. Mỗi dấu có viền tối `#07111f`. Ghế đang đi luôn vẽ sau cùng, cùng vòng nhịp và mũi tên có viền tối. Hai ghế cách nhau dưới 12 px trên minimap thì tách ngang cho đủ 12 px, giữ thứ tự trái phải như trên sân.
- **Đạn và điểm chạm:** đạn là chấm trắng viền tối, điểm chạm là dấu ✕ trắng viền tối. Dấu ✕ vẽ trên ghế không đang đi, dưới ghế đang đi.
- **Khung camera:** nét kem 2 px trên dải tối 3.5 px, có góc nhấn 5 px và vạch giữa. Khung vẽ trước các dấu nên không che dấu. Lưới vẫn tính theo khung camera.
- Bóng thưởng Q7 giữ hình thoi tím.

Kế hoạch ghi Cầu Vồng và Bến Mây, nhưng hai sân này đã lưu trữ. Bản này kiểm Đền Đỉnh Gió và Đoàn Tàu Mây. Cả hai là sân ảnh PNG có địa hình khoét được.

Test `tests/hud_minimap_marks.gd` chạy arena thật trên cả hai sân và kiểm:
- tên ngắn và tooltip tên đầy đủ, gợi ý V hiện trên màn, cỡ chữ ≥13 và ≥12;
- tên sân không chạm gợi ý V, chữ nằm trên vùng bản đồ và trong khung;
- màu đạn xa màu P1, P2 và màu bóng thưởng;
- hai ghế xa nhau nằm đúng điểm của mình; ghế cách 12 px trên sân thì tách ít nhất 12 px trên minimap, đúng phía, vẫn trong vùng vẽ.

Thử phá: bỏ bước tách ghế và bỏ tên sân thì test báo 6 lỗi. Kịch bản chụp: `tools/captures/sd02_hud_minimap.gd`.

Ảnh nghiệm thu, phóng 4 lần gồm các ca sát nhau, bóng thưởng cùng điểm chạm, đạn bay và Tàu Mây: [trước, 640](../../screenshots/sd-02/pha-4-nghiem-thu/minimap-truoc-640-4x.png) · [sau, 640](../../screenshots/sd-02/pha-4-nghiem-thu/minimap-sau-640-4x.png) · [sau, 960](../../screenshots/sd-02/pha-4-nghiem-thu/minimap-sau-960-4x.png) · [sát nhau, toàn màn 640](../../screenshots/sd-02/pha-4-nghiem-thu/minimap-sat-nhau-640.png) · [Tàu Mây, toàn màn 960](../../screenshots/sd-02/pha-4-nghiem-thu/minimap-tau-may-960.png)

#### Số lượt và thứ tự lượt ẩn (SD-02 pha 3, 2026-12-15)

Thứ tự lượt là phép tính ẩn, như DDTank41 và Gunny: HUD không dự báo ai đi tiếp. DDTank41 giữ Delay ở máy chủ và gói sang lượt không gửi Delay hay thứ tự lượt. Khi một người được đi liền, máy chủ chỉ báo sau khi việc đã xảy ra. Gunny Java 7.9.22 không có Delay. [Đối chiếu nguồn](so-sanh-co-che-tran-ddtank-gunny.md#so-với-skyline)

Hàng "Dự kiến tiếp" làm ở 3.1–3.2 (`6cbd69d`, `3d661b6`) đã bỏ cùng test `hud_turn_forecast`, `hud_forecast_updates` và kịch bản chụp `sd02_hud_luot_du_bao`. HUD giờ chỉ giữ:

- **Số lượt:** ô 96×28 ngay dưới thẻ "Đến lượt" (x12–108, y67–95), chữ "Lượt 7/30" cỡ 15 (khoảng 10 px ở 640). Số lấy từ `MatchRules.turn`. Ô hiện trong pha ngắm, kể cả khi tích lực. Ô ẩn khi đạn bay, khi trận kết thúc và ở phòng tập. Tooltip ghi giới hạn 30 lượt và cách xử sau lượt cuối. Nút Admin nằm dưới ô.
- **Báo thêm lượt sau khi xảy ra:** khi cùng một ghế ngắm hai lượt liền, vì đối thủ bị Băng hoặc vì Delay, băng "Đến lượt P1!" giữa sân có thêm dòng "Được thêm một lượt" cỡ 20 (khoảng 13 px ở 640). Dòng này mờ và trượt cùng băng. Arena nhớ ghế của băng trước (`intro_seat`) và xóa khi chơi lại, nên băng mở trận không bao giờ ghi thêm lượt. Dòng phản hồi đổi từ "Px đi liền nhờ Delay thấp" thành "Px được thêm một lượt" để không lộ cách tính.

Hai ghế vẫn phân biệt được khi chân dung giống nhau: thẻ "Đến lượt" ghi "P1 · Sấm Sét" màu ghế, ghế đang đi có viền vàng, còn băng ghi tên ghế. Từ SD-11 MB-22 A7 (2026-12-18), người dùng chốt cụm giữa trên cùng chỉ còn mặt và máu: bỏ nhãn P1/P2 trên ô và chữ "P1" trong tooltip (tooltip còn "Đang đi" và máu). Tên ghế và vũ khí chỉ hiện ở thẻ Đang bắn; màu đội nằm ở thanh máu dưới ô.

Test `tests/hud_turn_count.gd` chạy arena thật và kiểm:
- số lượt khớp `MatchRules.turn` lúc mở trận, sau phát thường, sau lượt bị Băng bỏ và sau khi chơi lại;
- ô còn khi tích lực, ẩn khi đạn bay, khi trận kết thúc và ở phòng tập;
- băng mở trận và lượt xen kẽ không có dòng thêm lượt; cùng ghế hai lượt liền (Delay) và đối thủ bị Băng thì có; sau Bỏ lượt dòng này khớp việc ghế có lặp hay không; chơi lại thì xóa;
- ô không đè thẻ, ghế P1, đồng hồ, gió, minimap, dòng thông báo giữa hay nút Admin; HUD không còn chữ "Dự kiến".

Thử phá: luôn tắt dòng thêm lượt thì test báo 2 lỗi; bỏ bước xóa khi chơi lại thì test báo 1 lỗi. Kịch bản chụp: `tools/captures/sd02_hud_so_luot.gd`.

Ảnh nghiệm thu: [mở trận 640](../../screenshots/sd-02/pha-3-nghiem-thu/01-mo-tran-640.png) · [lượt cuối 640](../../screenshots/sd-02/pha-3-nghiem-thu/02-luot-cuoi-640.png) · [thêm lượt 960](../../screenshots/sd-02/pha-3-nghiem-thu/03-them-luot-960.png) · [thêm lượt 640](../../screenshots/sd-02/pha-3-nghiem-thu/03-them-luot-640.png) · [đối thủ bị Băng 640](../../screenshots/sd-02/pha-3-nghiem-thu/04-doi-thu-bang-640.png) · [đạn bay 960](../../screenshots/sd-02/pha-3-nghiem-thu/05-dan-bay-960.png)

#### Bằng chứng SD-02 pha 2 (2026-12-14)

Các test sau đều đạt trên nhánh `sd-02/hud-pha-2` ở commit `9472f61`:
- `tests/ui_smoke.gd`;
- `tests/hud_wind_clock.gd`;
- `tests/hud_seats_hp.gd`;
- `tests/hud_ruler_readout.gd`;
- `tests/hud_readable_sizes.gd`.

Ảnh trước chụp trên `dev`, trước khi làm pha 2. Ảnh sau chụp lại ở commit trên, bằng các kịch bản `sd02_hud_gio_dong_ho.gd`, `sd02_hud_ghe_hp.gd` và `sd02_hud_goc_luc.gd`. Ảnh lưu ở `screenshots/sd-02/pha-2-nghiem-thu/`. Cả hai bộ ảnh đều chụp trên sân Bến Mây. Sau khi merge vào `dev`, các test chạy lại trên Đền Đỉnh Gió và vẫn đạt.

| Ca | 960 | 640 |
| --- | --- | --- |
| Hiệp trước · trước: chip đè lên số đồng hồ | [01](../../screenshots/sd-02/pha-2-nghiem-thu/01-hiep-truoc-truoc-960.png) | [01](../../screenshots/sd-02/pha-2-nghiem-thu/01-hiep-truoc-truoc-640.png) |
| Hiệp trước · sau: chip nằm giữa mũi gió và ghế P2 | [02](../../screenshots/sd-02/pha-2-nghiem-thu/02-hiep-truoc-sau-960.png) | [02](../../screenshots/sd-02/pha-2-nghiem-thu/02-hiep-truoc-sau-640.png) |
| HP khi P2 ngoài camera · trước: không thấy HP P2 | [03](../../screenshots/sd-02/pha-2-nghiem-thu/03-hp-ngoai-camera-truoc-960.png) | [03](../../screenshots/sd-02/pha-2-nghiem-thu/03-hp-ngoai-camera-truoc-640.png) |
| HP khi P2 ngoài camera · sau: P2 còn 323, dock ghi 506/506 | [04](../../screenshots/sd-02/pha-2-nghiem-thu/04-hp-ngoai-camera-sau-960.png) | [04](../../screenshots/sd-02/pha-2-nghiem-thu/04-hp-ngoai-camera-sau-640.png) |
| Tích 71% có hai mốc · trước: phần đang tích che mất mốc phát trước, không có số % | [05](../../screenshots/sd-02/pha-2-nghiem-thu/05-tich-hai-moc-truoc-960.png) | [05](../../screenshots/sd-02/pha-2-nghiem-thu/05-tich-hai-moc-truoc-640.png) |
| Tích 71% có hai mốc · sau: chip 71%, nét đứt và tam giác rỗng cho phát trước, tam giác đỏ cho mốc tự đặt | [06](../../screenshots/sd-02/pha-2-nghiem-thu/06-tich-hai-moc-sau-960.png) | [06](../../screenshots/sd-02/pha-2-nghiem-thu/06-tich-hai-moc-sau-640.png) |

#### Bố cục thử trước khi nhận ảnh đối kháng

Tham chiếu Gunny cho vị trí đồng hồ góc cạnh thước lực, vạch chia theo số, thông tin HP gần nhân vật và thao tác giữ–thả. Skyline dùng khung xanh đậm, giữ lực vừa bắn bằng phần xám và nét đứt trên cùng thước lực, còn lực đang tích tô vàng kèm chip %. Kim góc đổi theo hướng quay của người chơi. Phím lên/xuống và nút trên máy khách dùng chung giới hạn góc của món đang cầm. [Thước góc và lực của Gunny PC](https://gunnypc.vnggames.com/huong-dan/tieu-hoc/cach-ban.html)

- Hàng Hỗ trợ trận hiện +1/+2/×3/Băng/Bay, phí 70/130/120/150/150 thể lực, phím 3–7, một lượt dùng cho Băng/Bay. Dòng phản hồi nêu món đã chọn và phím bỏ. Món xung đột tô mờ và hiện lý do khi rê, focus hoặc chạm để xem. +30%, Khiên và Nộ ở hàng riêng. Luật hiện hành điều khiển khả năng chọn, hoàn phí, chỉ số và thời điểm chốt lượt dùng.
- Khung P1/P2 ở góc trên ghép tên vũ khí, HP hiện tại/tối đa, thanh HP và Nộ. Nhãn nhỏ ở trên nhân vật giữ nhận diện khi theo dõi quỹ đạo; hiệu ứng có thời hạn như Băng gắn cạnh nhãn của người chịu hiệu ứng. Dùng màu và chữ cho ghế và trạng thái. Lượt, đồng hồ và hướng gió nằm giữa; minimap bên phải.
- Mẫu tích lực có +1 đã chọn, thể lực 170/240, góc 42°, lực đang tích 62%, lực trước 58%. Mẫu nạp Băng có thể lực 90/240 và lực hiện tại 0%. Thanh di chuyển giữ ngân sách riêng. [HUD tích lực](../../screenshots/sd-02/hud-tich-luc-preview.png) · [HUD nạp Băng](../../screenshots/sd-02/hud-dan-bang-preview.png) · [Luật Hỗ trợ trận](../rules/health-and-skills.md)

### Thước ngắm cạnh nhân vật (MB-18)

Từ MB-18 P2 (2026-12-10) vũ khí giữ dáng cầm cố định nên góc ngắm không còn thấy qua hình vũ khí hay nét đứt từ nòng. `Arena._draw_aim_gauge` vẽ một cung 0–90° có vạch mỗi 15°, kim và nhãn góc làm tròn cạnh người đang ngắm:

- Chỉ **hiển thị**; `angle_dial` ở dock vẫn là chỗ chỉnh góc. Hiện khi đang ngắm và khi còn chỉnh được góc viên +1/+2 kế tiếp; ẩn lúc đạn bay, khi hết trận, khi người bắn đã gục hoặc ngoài khung nhìn, và không vẽ cho bia ở Phòng tập.
- **Cung cố định theo thân, trước mặt (phản hồi chơi thử 2026-12-18)** (`_aim_gauge_layout`). Gốc cung đặt ở `(43, −14)` tính từ chân theo hướng quay, đẩy thêm qua khỏi vũ khí dài, và **xoay theo dốc cùng thân** như `MatchRules.muzzle_at`. Nhãn số độ giữ khoảng lệch thẳng đứng `(27, −31)` từ gốc nên chữ luôn nằm ngang. Ngoài hướng quay, dốc và độ dài vũ khí, **không gì dời cung hay nhãn**: không né người, không né huy hiệu máu (kể cả của chính mình khi lên dốc gắt), không kẹp vào mép khung nhìn. Cung và nhãn vẽ đè lên thứ nằm dưới, giống cung ngắm DDTank41. Đánh đổi đã chấp nhận: ở sát mép camera cung có thể ra ngoài khung nhìn. Từ 2026-12-18 huy hiệu máu nằm dưới chân nên cung không còn đè chữ "Lv" khi lên dốc gắt ([huy hiệu máu dưới chân](#huy-hiệu-máu-dưới-chân-sd-02-mở-2026-12-18)).
- **Lịch sử.** Bản 2026-12-18 bỏ ba cơ chế dời của bản 2026-12-17: trượt ngang tối đa 48 px khi cung chạm huy hiệu của mình trên dốc gắt, nhãn nhảy qua ba chỗ (trên đỉnh cung `(14, −54)`, đầu vạch 0° 42 px) khi che huy hiệu, và kẹp cả nhóm vào sân tránh thanh trên và dock. Người chơi thấy góc "bị đẩy đi chỗ khác" thay vì cố định theo hướng mặt. Test `aim_gauge_close`: đối thủ đi ngang qua, cung và nhãn không dời; mọi dốc ≥ 0,15 rad gốc cung đúng bằng độ lệch xoay theo thân và nhãn đúng độ lệch thẳng đứng. Ảnh `captures/2026-12-18/goc-co-dinh/`. Bản 2026-12-16 (`9dbd231`) né hai người, vũ khí, huy hiệu và cột đồng hồ HUD bằng cách lùi ra sau lưng 121 px hoặc nâng từng 8 px tới 88 px; gốc cung lại không xoay theo dốc (lệch ~23 px ở dốc 30°). Kết quả: khi bò, đứng cạnh người khác hay trên đất gồ ghề, góc rời khỏi chỗ trước mặt. Bản 2026-12-17 bỏ né và gắn gốc vào thân. Test `aim_gauge_close`: đối thủ đi ngang qua từng 2 px, hai hướng, cung không dời, luôn trước mặt sát thân, nhãn không che huy hiệu, đổi chỗ tối đa 3 lần (một chiều: trên cung → đầu vạch 0° → về chỗ gốc); trên các dốc ≥ 0,15 rad gốc cung đúng bằng độ lệch xoay theo thân. Kịch bản chụp `tools/captures/sd12_goc_sat_nhau.gd` (đi ngang và hai dốc gắt nhất). Người đang tới lượt vẫn vẽ sau cùng. Đã sửa 2026-12-17: lên dốc gắt cung trượt tới trước, test `aim_gauge_close` kiểm mọi dốc ≥ 0,15 rad với Lv12 (cung không chạm huy hiệu của mình). Hai huy hiệu "P1/P2 Lv" chồng chữ khi đứng sát: đã sửa 2026-12-17, xem mục dưới.

#### Huy hiệu P1/P2 khi đứng sát (2026-12-17)

**Đã thay 2026-12-18:** huy hiệu chuyển xuống dưới chân và xếp tầng theo hướng hạ, xem [huy hiệu máu dưới chân](#huy-hiệu-máu-dưới-chân-sd-02-mở-2026-12-18). Kịch bản chụp cũ `sd12_huy_hieu_sat.gd` đã thay bằng `sd02_mau_duoi_chan.gd`. Ghi chép gốc: phản hồi chơi thử 2026-12-15: hai nhân vật cách nhau dưới khoảng 75 px thì vòng tròn P1/P2, chữ "Lv" và thanh máu trên đầu đè lên nhau. Người dùng chọn qua `ui-flow` phương án xếp tầng: người tới lượt giữ huy hiệu ở chỗ cũ, huy hiệu của người kia nâng lên đúng một hàng (`BADGE_ROW` 30 px, từ đỉnh vòng tới đáy thanh máu) khi hai vùng huy hiệu chạm nhau theo chiều ngang, trượt tới chỗ mới khoảng 0,15 giây (`BADGE_LIFT_RATE`); đổi lượt thì hai huy hiệu đổi tầng. `Arena._hud_badge_center` đã gồm độ nâng nên vòng ngắm vẫn né đúng chỗ huy hiệu. Test `hud_badge_stack` (đối thủ đi ngang từng 2 px, hai hướng, Lv12: không chồng, người tới lượt không dời, xa nhau thì không nâng, trượt qua vài khung, đổi lượt thì đổi tầng). Kịch bản chụp `tools/captures/sd12_huy_hieu_sat.gd`; ảnh trước/sau `captures/2026-12-17/huy-hieu-sat/` của checkout chính.
- Màu theo dock (`DOCK_TRACK`, `DOCK_FILL`, `GAUGE_MUTED`, `AMBER`): kim vàng cam. Trận local coi mọi ghế là lượt của mình, nên nhánh xanh nhạt "xem đối thủ" chưa dùng tới.
- Không thêm nhánh giảm chuyển động.

#### Huy hiệu máu dưới chân (SD-02, mở 2026-12-18)

Nguồn: MB-23 Q4. Nhân vật trận v2 có dáng quỳ, dáng nửa và đuôi tóc cao hơn trần hitbox, đè thanh máu đặt trên đầu 6–13 đơn vị (ở cỡ thân 0,72, [tờ trình D1](../../captures/2026-12-18/mb23-tran/out/d1/GHI-CHU-D1.md), checkout `../skyline-duel-mb23-dummy`). Ngày 2026-12-18, người dùng chốt đưa huy hiệu và thanh máu xuống dưới chân, giống DDTank41. Trạng thái: **người dùng chọn A (theo DDTank41) 2026-12-18, đã làm, chờ duyệt ảnh**.

**Hiện tại** (`battle/arena.gd`): `_hud_badge_base` đặt tâm vòng P1/P2 ở `visual_feet − 52` (hoặc −64 khi có mũ, kính), và nâng thêm `KNEEL_HUD_RISE` 4 px khi quỳ. Thanh máu 50 × 4 nằm ở `tâm + 13`. Khi hai huy hiệu chạm nhau theo chiều ngang, huy hiệu của người không tới lượt nâng lên một hàng (`BADGE_ROW` 30, `badge_lift`). Test `hud_badge_stack`.

**DDTank41** (`7fcb552`, `Source Flash/src/game/objects/GameLiving.as`, `initView()`): nền và thanh máu `y = 20` tính từ gốc chân, căn giữa. Tên (`_nickName`) đặt ngay dưới thanh (`y = thanh + cao/2 + 4`), cùng màu đội (`setFrame(info.team)`). Phía trên đầu chỉ có thanh buff (`y = −98`) và số sát thương bay lên.

| Nguồn | Cách làm | Vì sao hiệu quả | Áp cho Skyline |
| --- | --- | --- | --- |
| DDTank41 `GameLiving.as` | Thanh máu, rồi tên, nằm dưới chân | Đầu, tóc và mũ cao bao nhiêu cũng không chạm. Vùng trên đầu dành cho số sát thương và buff | Có. Đây là mẫu chính |
| [Worms Armageddon](https://pixeltwelve.com/guides/worms-armageddon-health-time-wind) · [Worms Wiki · Energy](https://worms.fandom.com/wiki/Energy) | Tên và số máu trên đầu, màu chữ theo đội. Có tùy chọn tên sáng hơn cho người khó phân biệt màu | Màu đội đi kèm chữ, không dựa riêng vào màu | Giữ chữ P1/P2 cạnh màu đội |
| [WoW Personal Resource Display](https://warcraft.wiki.gg/wiki/Personal_Resource_Display) · [bàn luận trên diễn đàn Unreal](https://forums.unrealengine.com/t/best-way-to-do-floating-health-bars-for-an-mmo-style-game/34941) | Thanh của bản thân nằm dưới chân | Thanh dưới chân ít chồng lên nhau và ít bị hiệu ứng trên đầu che | Củng cố hướng dưới chân |

| Hiện tại | DDTank41 | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Huy hiệu trên đầu, phải né dáng quỳ (`KNEEL_HUD_RISE`) và mũ (−64) | Dưới chân, không phụ thuộc thân | Dáng v2 vẫn đè thanh máu, cỡ thân bị bó | Cao |
| Vòng ngắm lên dốc gắt đè chữ "Lv" (đánh đổi đã chấp nhận ngày 2026-12-18) | Thước góc không chung chỗ với tên | Vướng nhau ngay trước mặt nhân vật | Vừa |
| Hai huy hiệu sát nhau thì nâng một hàng | Tên dưới chân vẫn có thể chồng khi đứng sát | Vẫn cần xếp tầng, chỉ đổi hướng xuống dưới | Vừa |
| Viền vàng quanh vòng báo người tới lượt | DDTank không có vòng P1 | Bỏ vòng thì cần chỗ khác cho dấu tới lượt | Vừa |

Rủi ro khi đặt dưới chân: cụm che mặt sân ngay chỗ đứng (dốc 38° ở Đền Đỉnh Gió, mép toa Tàu Mây), có thể rơi vào dock khi người chơi đứng thấp gần đáy khung nhìn, và lẫn với `PowAura` hoặc khối băng (`feet − 24 … feet`, nằm trên chân nên không trùng).

**Phương án**

- **A · Theo DDTank41.** Thanh máu 50 × 4 ngay dưới chân. Nhãn "P1 Lv12" màu đội, viền tối, nằm dưới thanh. Bỏ vòng tròn. Người tới lượt có viền vàng quanh nhãn. Khi hai cụm chồng nhau, cụm của người không tới lượt **hạ** một hàng. Cụm thấp (~22 px), che sân ít nhất. Công sức vừa: sửa vẽ huy hiệu, xếp tầng, `hud_badge_stack`, ảnh chụp.
- **B · Lật nguyên cụm hiện tại.** Thanh máu ngay dưới chân, vòng P1 và chữ Lv nằm dưới thanh. Giữ nguyên đồ họa và viền vàng báo lượt. Cụm cao 30 px, che sân nhiều hơn A. Công sức thấp nhất.
- **C · Tách.** Thanh máu xuống chân, vòng P1/Lv giữ trên đầu. Vòng vẫn chạm tóc khi quỳ nên không giải hết Q4. Không đề xuất.

**Đề xuất: A**, vì đúng mẫu DDTank41, che sân ít nhất, và bỏ hẳn `KNEEL_HUD_RISE` cùng nhánh −64 khi có mũ.

**Đã làm (A).** `battle/arena.gd`:
- `_hud_badge_base` = `visual_feet + (0, BADGE_DROP 9)`, là mép trên thanh máu. Đã bỏ `KNEEL_HUD_RISE` và nhánh −64 khi có mũ.
- Thanh máu 50 × 4, viền tối 1 px. Ngay dưới là nhãn "P1 Lv12" trên nền viên thuốc `#17263c`: P1/P2 màu đội cỡ 12, "Lv" kem cỡ 11.
- Người tới lượt có viền màu đội 1,5 px quanh nhãn, thay cho vòng P1 cũ.
- Cao cả cụm `BADGE_ROW` 22. Huy hiệu vẽ sau mọi nhân vật nên thân người này không che thanh của người kia; người tới lượt vẽ sau cùng.
- Khi hai cụm chạm nhau theo chiều ngang, cụm của người không tới lượt hạ một hàng (`badge_lift` nay là độ hạ).
- Phòng tập: bia không có thanh, P1 dùng cùng cụm.

Kịch bản chụp `tools/captures/sd02_mau_duoi_chan.gd` (thay `sd12_huy_hieu_sat.gd`): Đền Đỉnh Gió năm khoảng cách mỗi hướng, dốc 38,1° hai hướng, sàn thấp nhất (y 624) và Tàu Mây lúc mở màn. Ảnh ở `captures/2026-12-18/mau-duoi-chan/sau/` của worktree. Ở sàn thấp nhất, cụm cách dock khoảng 70 px ở 640 × 360.

**Nghiệm thu**

- Huy hiệu không phụ thuộc dáng hay mũ: xóa `KNEEL_HUD_RISE` và nhánh −64.
- Dáng quỳ của Model B và mũ cao không chạm cụm. Đo bằng hình bao trong ảnh chụp.
- Hai nhân vật đi ngang sát nhau, hai hướng, Lv12: không chồng nhau, người tới lượt không dời (`hud_badge_stack` viết lại theo hướng hạ).
- Thước góc không đè cụm của chính mình trên mọi dốc ≥ 0,15 rad (`aim_gauge_close`).
- Đọc được ở 960 × 540 và 640 × 360 trên Tàu Mây, Đền Đỉnh Gió (dốc 38°) và Bến Mây. Cụm không lọt dưới dock khi camera theo người đứng thấp nhất.
- Phòng tập: thẻ HP của nhân vật và bia theo cùng chỗ.
- Test chạy: `ui_smoke_battle`, `hud_badge_stack`, `aim_gauge_close`, `hud_seats_hp`, `hud_camera_look`. Kịch bản chụp mới thay `tools/captures/sd12_huy_hieu_sat.gd`.

### Thước lực theo DDTank41 (SD-12 GM-17)

Concept là ảnh ghép asset thước lực DDTank41 (`asset.game.power.back`, `rulingLightStripAsset`, `rulingGrayStripAsset`, `rulingAsset`, `rulingBtnAsset`, `power.ShootMsg` trong `Source Flash/FlashSV1/ui/vietnam/swf/game.swf`, repo `7fcb552`) theo tọa độ `game.xml`. Ảnh xuất chỉ để tham chiếu, nằm ở `captures/2026-12-15/thanh-luc-ddtank/` và không commit. Người dùng chọn hướng A (sát DDTank41) ngày 2026-12-15; có thể đổi sang tông Sảnh sau. Luật đi kèm ở [GM-17](../plan/sd-12-gunny-mechanics.md#gm-17--góc-lực-và-thước-lực-theo-ddtank41).

1. **Giao diện gồm gì.** Khung nền 554×46 với chữ "Lực" lớn ở đầu trái và số 0–100 mỗi 10 in phía trên. Rãnh 498×20. Dải đang tích. Dải phát trước. Lớp vạch 497×16. Con trượt mốc 24×34. Dòng gợi ý "Nhấn giữ thanh ngang lấy lực bắn, buông phím để bắn" chỉ hiện tới phát đầu.
2. **Chức năng.** Giữ Space để tích, thả để bắn. Lực tăng 20/2000 mỗi khung, chạm đỉnh thì dội ngược, về 0 thì bỏ lượt (`EnergyView.calcForce`). Dải phát trước đặt độ rộng lúc đầu lượt và giữ cả lượt. Bấm lên thước chỉ dời con trượt, không tích lực.
3. **Lệch so với HUD trước GM-17.** Skyline tích bằng cả chuột; lực liên tục rồi làm tròn khi thả; phát trước là dải xám, nét đứt và tam giác rỗng dưới thước; có chip % theo đầu dải và chữ nhắc trong rãnh; vạch có thêm mức 5%; mốc chỉ có nét ngắn.
4. **Đồ họa dựng bằng cách nào.** Bitmap xếp chồng: nền, dải sáng, dải "gray" (thật ra là lớp đỏ có alpha 56–243 phủ lên dải sáng), lớp vạch, con trượt. Độ rộng dải là `498 × lực / 2000`. Skyline vẽ lại bằng primitive Godot trong `DockArt.draw_ruler`, không dùng ảnh DDTank.
5. **Màu và phong cách.** Khung đen xám viền bạc. Chữ "Lực" xanh băng viền tối. Số xám sáng. Dải tích vàng nhạt `#e0e775` xuống cam `#ab622a`. Phát trước đỏ `#f15935` trong suốt. Mốc tam giác đỏ có kim sáng. Vạch tối có viền sáng một điểm ảnh, treo từ mép trên, mỗi 1% (5 px) và dài hơn mỗi 10%.
6. **Prompt chỉnh theo concept.** "Vẽ lại thước lực HUD trận theo DDTank41 `EnergyView`: khung tối viền bạc, 'Lực' lớn bên trái, số 0–100 mỗi 10 trên rãnh (đạt 10 px ở 640×360), dải tích vàng sang cam, lớp đỏ trong suốt cho phát trước phủ lên dải tích suốt lượt, vạch treo từ mép trên mỗi 1% và dài hơn mỗi 10%, mốc tam giác đỏ có kim xuyên rãnh. Bỏ chip %, nét đứt, tam giác rỗng, chữ trong rãnh. Chỉ Space tích lực; bấm hoặc kéo trên thước dời mốc, chuột phải xóa."

**Đã làm.** `ui/match_dock_art.gd` (`draw_ruler`, `CHARGE_STOPS`, `PREVIOUS_STOPS`), `ui/match_hud.gd` (thước chỉ dời mốc, bỏ chip và lời nhắc). Số trên thước cỡ 18 thay vì nhỏ như DDTank; ngày 2026-12-15 người dùng giảm còn 15 (85%). Vòng ngắm cạnh nhân vật xoay theo độ nghiêng thân. Kịch bản chụp `tools/captures/gm17_thanh_luc.gd`.

### Dock sáng theo DDTank41 (SD-02, 2026-12-15)

Người dùng thấy HUD "mờ". Chụp ở 960, 1600, 1920 cho thấy nét vẽ và chữ sắc ngang nhân vật; cảm giác mờ đến từ màu: khung nâu đen, đỏ Máu ngả nâu, xanh Thể lực ngả ô liu, số Máu cỡ 15 tràn khỏi rãnh cao 14 px và chữ "Thể lực" bị cắt. Người dùng chọn phương án B: làm sáng cả dock theo DDTank41.

- **Nguồn.** `asset.game.health.back`, `asset.game.blood.SelfBack`, `asset.game.energy.back` trong `Source Flash/FlashSV1/ui/vietnam/swf/game.swf`; chữ số theo `asset.toolHPStripTxt` (`game.leftPlayerViewZN_text`: Arial đậm 12, trắng, viền đen) trong `game.xml`; DDTank41 repo `7fcb552`.
- **Khung.** Nền dock kính xám xanh `DOCK_GLASS` `#56789a`, viền bạc `DOCK_GLASS_EDGE` `#c9d2d8`, vệt sáng nửa trên. Mặt đồng hồ góc, mặt Nộ và dải đáy khung màn đổi từ đồng sang thép bạc (`METAL_*`). Khung thước Lực viền bạc.
- **Máu.** Thanh cao 20 (rãnh 16), đỏ cam tươi `#ff8458` → `#f84a17` → `#b51d00`. Chú thích "Máu" vàng `#ffd65c` viền nâu.
- **Thể lực.** Thanh cao 18, xanh lá `#8ff076` → `#37e01d` → `#0a8f00` với sọc chéo tối như DDTank41; vạch 10% giữ ở đáy. Chú thích xanh `#9dff7c`, tự thu nhỏ cho vừa cột 44 px.
- **Cỡ chữ (người dùng chỉnh 85%, 2026-12-15).** Số Máu, Thể lực cỡ 11, trắng, viền đen 4, căn giữa theo chiều cao chữ; chú thích "Máu", "Thể lực" cỡ 9; "Trống" ở ô đạo cụ cỡ 9; số trên thước Lực cỡ 15. Các chữ này dưới sàn 10 px ở 640 theo quyết định của người dùng; test `hud_readable_sizes` đòi ≥ 7 px và chữ số lọt trong thanh.
- **Bỏ "%" ở chữ chỉ Lực.** Chú thích thước ("Lực 62 · Phát trước 48 · Mốc 70"), nhãn đường bay phát trước ("45° · Lực 48"), dòng phản hồi ("Lực về 0 · Mất lượt.", "Phát trước: 45° · Lực 70 · …"). "%" của Nộ và đạo cụ giữ nguyên.
- Mã: `ui/match_dock_art.gd` (`draw_meter`, `_draw_stamina_stripes`, `_draw_meter_text`, `draw_frame`, `draw_dock_rim`), `ui/match_hud.gd` (nền dock, cỡ thanh, chú thích thước), `battle/arena.gd` (chữ Lực). Kịch bản chụp `tools/captures/sd02_hud_sang.gd`.

## HUD phòng tập

- Thẻ P2 thành thẻ **Bia**, với máu, số lần trúng và trạng thái vỡ trên các dòng riêng. Thẻ P1 ghi "Kỹ năng tắt" và làm mờ thanh thể lực khi kỹ năng tắt.
- Ô giữa ghi "Phòng tập · Phát N", gió kèm "giữ nguyên" và tóm tắt phát trước, ví dụ "Phát trước: 45° · Lực 70 · Bia mất 220 HP".
- Quỹ đạo trọn vẹn của phát trước là nét đứt nhạt, có dấu ✕ ở điểm rơi kèm góc và lực. Bóng mờ được thay khi phát kế tiếp chạm đích. Vạch trên thanh lực đánh dấu lực phát trước.
- Nút **Đặt lại** (phím R) thay Chơi lại. Khung kỹ năng thành **Công cụ tập**: công tắc Kỹ năng, nút Tăng 30% (chỉ dùng được khi bật) và **Đổi gió** (phím G, trước GM-17 là W).
- Bia vẽ ở vị trí P2 thay nhân vật, nứt khi mất máu và gạch chéo khi vỡ. Hình bia đánh dấu mục tiêu ngay trên sân và nhường chỗ cho nhãn góc/lực tại điểm rơi.

## Đọc phát bắn ở Bến Mây

- Nhóm điều khiển dưới màn hình theo thứ tự chỉnh góc, bắn và dùng kỹ năng. Thước lực 0–100 dùng màu hổ phách cho lực hiện tại, màu xanh cho vạch và số lực phát trước. Giữ Space hoặc giữ trên thanh lực, rồi thả để chốt lực. Phần xám và nét đứt có tam giác rỗng bên dưới là phát trước. Tam giác đỏ phía trên là mốc người chơi đặt (SD-12, nét và hình theo SD-02 2.3).
- **Hàng đạo cụ** nằm dưới ô lượt và gió, giữa khung di chuyển và nút Chơi lại, để không che sân. Năm ô +1, +2, x3, Băng, Bay ghi tên và chi phí thể lực, phím 3–7. Ô đang chọn có viền vàng và dấu ✓. Ô không đủ thể lực, bị loại trừ hoặc hết lượt dùng thì mờ, chữ "hết" thay chi phí khi hết lượt. Phòng tập chỉ hiện ba ô đầu. Nhân vật bị băng có khối băng phủ kèm số lượt còn lại, thẻ người chơi ghi "Băng N". [Luật đạo cụ](../rules/health-and-skills.md#đạo-cụ) · [960×540](../../screenshots/sd-07/dao-cu-960x540-aim.png) · [640×360](../../screenshots/sd-07/dao-cu-640x360-aim.png) · [Loạt x3 đang bay](../../screenshots/sd-07/dao-cu-960x540-flight.png) · [Phòng tập](../../screenshots/sd-07/dao-cu-960x540-practice.png)
- **Dải Tiếp** nằm ngay dưới ô lượt, trên đồng hồ: chữ "Tiếp" và hai ô P1/P2 theo màu ghế cho hai lượt ngắm kế tiếp. Khi đạo cụ đang chọn cho đối thủ thêm lượt, viền đổi hổ phách và ghi `+N lượt cho Px`. Khi người đang ngắm được đi liền, dải ghi `Px đi liền lượt nữa`. Tooltip hiện Delay hai bên. Nút **Bỏ lượt** (phím P) nằm giữa hàng kỹ năng và nút **?**, bấm là bỏ luôn như Gunny. Hàng kỹ năng gồm `+30% · 70` (phím 1), `+50% · 85` (phím 8), `Khiên · 85` (phím 2) và `Nộ` (Q). Hai món % đã chọn có viền vàng và dấu ✓, dòng phản hồi ghi hệ số tổng như `Sát thương ×1,8`. Phương án này được chọn qua ảnh so sánh ba bố cục 960×540 và 640×360. Ảnh kiểm tra 960×540 và 640×360 dựng bằng Xvfb trong phiên SD-12. [Luật Delay và bỏ lượt](../rules/match-flow.md#bỏ-lượt-và-hết-giờ)
- Trong 1v1, mỗi người có thanh máu, thể lực và Nộ. Nút **Nộ** (phím Q) sáng khi có thể bật. Dòng phản hồi xác nhận món vừa chọn hoặc bật. [Luật Nộ](../rules/health-and-skills.md#nộ)
- **Menu hướng dẫn:** nút **?** cạnh Về phòng hoặc phím **H** mở bảng hướng dẫn giữa màn hình. Bảng gom toàn bộ phím tắt, chi phí và hiệu lực kỹ năng, đạo cụ, Nộ, nên nút trên HUD chỉ ghi tên, chi phí và trạng thái. Phím tắt còn trong tooltip khi rê chuột. Đóng bằng nút **Đóng · H**, nút **×**, phím H hoặc Esc; Esc khi bảng đang mở chỉ đóng bảng, không về phòng. Phòng tập hiện bản rút gọn không có Khiên, Băng, Bay, Nộ và di chuyển. Lần đầu vào trận, dòng phản hồi nhắc "Bấm ? hoặc H để xem hướng dẫn." [Đấu 960×540](../../screenshots/huong-dan/huong-dan-960x540-duel-open.png) · [Đấu 640×360](../../screenshots/huong-dan/huong-dan-640x360-duel-open.png) · [Tập 640×360](../../screenshots/huong-dan/huong-dan-640x360-practice-open.png) · [HUD đóng 960×540](../../screenshots/huong-dan/huong-dan-960x540-duel-closed.png)
- Minimap ghi tên sân và gợi ý V, hiển thị địa hình, P1 tròn, P2 vuông hoặc hình thoi cho bia. Chấm trắng chạy theo viên đạn, dấu ✕ trắng giữ điểm va chạm của phát vừa xong đến khi bắn tiếp. [SD-02 4.1](#minimap-đọc-bằng-hình-sd-02-pha-41-2026-12-15)
- Nếu phát không gây sát thương, dòng phản hồi phân biệt chạm tháp, bục, bệ, sàn và bay ra ngoài sân. Các dấu va chạm giúp người chơi biết nên xem lại góc hay lực trước. [Đối chiếu thiết kế với Gunny](references.md#sd-04--hud-chiến-đấu-và-bến-mây)

## Đối chiếu concept và HUD đang chạy 2026-12-14

Các đợt sửa và ca nghiệm thu nằm trong [kế hoạch Phòng chờ và HUD 1v1](../plan/sd-02-phong-cho-hud-nghiem-thu.md).

**SD-02 · SD-12 · Tiêu chí của đợt rà.** Đối chiếu vị trí, dữ liệu và độ đọc ở 960×540 và 640×360 trong các pha ngắm, tích lực, đạn bay và đổi lượt. Concept gốc là hai ảnh đối kháng Bến Mây. Mẫu SD-12 về gió, góc và bản đồ là vòng thiết kế sau, cùng với các quyết định về HUD kim loại và cột đạo cụ. Bản chạy lấy từ nhánh `feat/bong-bay-thuong` HEAD `fb53a1a` cùng working tree lúc chụp, đi từ Khiêu chiến → Công bằng → Bến Mây. Ảnh gió so sánh đặt số theo kịch bản để kiểm khoảng cách giữa ô gió và đồng hồ. [Concept P1](../../screenshots/sd-02/hud-doi-khang-p1-preview.png) · [Concept P2](../../screenshots/sd-02/hud-doi-khang-p2-preview.png) · [Mẫu SD-12](../../screenshots/sd-12/hud-gunny-thiet-ke/12-phuong-an-2-goc-ban-do-960.png) · [Phòng chờ](room-rework.md#đối-chiếu-concept-và-bản-chạy-2026-12-14)

### 1. Thành phần và vị trí

Concept có thẻ người đến lượt trên trái, dải P1 • 1v1 • P2 với gió và số lượt trên giữa, đồng hồ lớn ở vùng trời, minimap và nhóm hỗ trợ phải, dải đáy chứa Góc/Lực/HP/Thể lực/Nộ, nút Giữ để bắn. Bản chạy giữ các cụm theo bốn mép, bỏ tấm nền chung ở giữa trên, đưa đồng hồ lên vùng y≈52–118 và Bỏ lượt ngay dưới. Góc phải gồm nút Chơi lại/Về phòng ở y≈9, minimap 160×110 ở (790,33), cột phím tắt 1–8 bắt đầu tại y≈145. Dải đáy y≈480–531, có mặt đồng hồ góc và Nộ nhô lên hai đầu. [Thực tế 960](../../screenshots/sd-02/doi-chieu-concept/luong-that/02-p1-dau-luot-960.png) · [Thực tế 640](../../screenshots/sd-02/doi-chieu-concept/luong-that/02-p1-dau-luot-640.png)

### 2. Chức năng và trạng thái

- Thẻ “Đến lượt” đổi chân dung, ghế, màu và vũ khí. Đồng hồ 20 giây đổi màu ở ngưỡng gấp, tạm dừng khi tích lực, ẩn khi đạn bay cùng Bỏ lượt. Cụm dưới phải đọc HP/Thể lực/Nộ của ghế đang điều khiển. HP tối đa đọc từ luật; số hiện tại nằm trên thanh, cặp hiện tại/tối đa ở tooltip. Trên nhân vật có badge P1/P2, cấp và thanh HP màu đội.
- Minimap biểu diễn toàn sân 1440×810 ở tỉ lệ 1/10, khung trắng là phần camera đang thấy, 10 cột trong khung cho phép ước khoảng cách. Có dấu ghế, vòng người đến lượt, dấu đạn và vòng điểm chạm nếu có. Bấm/kéo hoặc phím V để xem ở pha ngắm. Sân chính theo người bắn và viên đạn. [Đạn bay và camera](../../screenshots/sd-02/doi-chieu-concept/luong-that/04-dan-bay-960.png)
- Giữ Space hoặc giữ phần dưới thanh lực để tích, thả để bắn. Bấm hàng số đặt mốc lực. Kéo mặt số hoặc ↑/↓ đổi góc, đọc thêm góc ngay cạnh nhân vật. Di chuyển bằng phím. Ô buff ngay trên thước phản ánh lựa chọn đã bật, giữ trong loạt bắn. Icon mờ khi thiếu điều kiện, giải thích trong tooltip. [Tích lực](../../screenshots/sd-02/doi-chieu-concept/luong-that/03-p1-tich-luc-960.png) · [Hành vi trong code](../../ui/match_hud.gd#L575)

### 3. Điểm lệch và ưu tiên

| Hạng mục | Concept | Bản chạy | Đề xuất |
| --- | --- | --- | --- |
| Gió và đồng hồ | Hướng gió ở hàng riêng, bản SD-12 có dòng so lượt trước, đồng hồ nằm thấp hơn | Gió có số lẻ, mũi tên lật và giá trị “Hiệp trước” của cùng ghế. Dòng “Hiệp trước” chạm/đè mép trên số đồng hồ khi có dữ liệu. Nhãn “Lực gió” nhỏ ở 640 | **Ưu tiên cao.** Chia khoảng dọc giữa gió hiện tại, gió lần trước của người bắn và đồng hồ. Dành tối thiểu 6 px ở hệ tọa độ 960 giữa các vùng chữ, kiểm gió âm/dương/0, 19 và 05 giây |
| Số người và thứ tự lượt | P1 • 1v1 • P2 và số lượt, mẫu SD-12 còn có dải “Tiếp” | Hai chân dung rời ở hai bên gió, bên trái lại có chân dung người bắn. Dòng trạng thái ẩn. Không thấy số lượt, 1v1 hay dải dự báo. Luật có `forecast()` | **Ưu tiên cao.** Gom nhận diện hai ghế, lượt hiện tại và “Tiếp” vào một cụm, giữ chỉ báo đang bắn bằng viền/nhãn. Lấy dự báo từ MatchRules và cập nhật theo lựa chọn đạo cụ **Đổi 2026-12-15:** thứ tự lượt để ẩn, chỉ còn số lượt ([SD-02 pha 3](#số-lượt-và-thứ-tự-lượt-ẩn-sd-02-pha-3-2026-12-15)) |
| HP, Thể lực và Nộ | HP và thể lực dạng hiện tại/tối đa, Nộ có số + thanh. Hai người cùng nằm trong khung concept | Camera chỉ thấy một phần sân. Khi đối thủ ngoài khung, HUD không có HP cố định của họ. Thanh HP của người bắn có số hiện tại, còn số tối đa phải rê chuột. Nộ là đồng hồ tròn bên phải | **Ưu tiên cao.** Thêm vạch HP nhỏ cùng tên hai ghế cố định, đủ đọc khi đổi camera. Giữ cụm dưới cho nguồn lực ghế đang chơi và hiện rõ HP hiện tại/tối đa |
| Minimap và điều hướng | Thumbnail gọn mang tên Bến Mây, hai chấm. Mẫu sau đề xuất vòng người chơi và dấu điểm rơi | Có vòng ghế, khung camera, lưới, đạn và điểm chạm. Ở 640 vùng vẽ chỉ ~96×54 px, chấm thường chỉ ~5 px. Nhãn “1 ô = 1/10 màn” chiếm chỗ, không cho biết có thể xem đối thủ | **Đã làm ở SD-02 4.1–4.2.** Tên sân, gợi ý V, dấu khác hình, khung camera dày; nhãn "Đang xem… · V quay về" khi nhìn chỗ khác. [4.1](#minimap-đọc-bằng-hình-sd-02-pha-41-2026-12-15) · [4.2](#báo-đang-xem-chỗ-khác-sd-02-pha-42-2026-12-15) |
| Góc, lực, nút bắn | Nhãn số lực lớn, mốc phát trước có chữ, nút Giữ để bắn rõ | Thước dày vạch tới 100, lực tích thể hiện bằng dải màu; số % hiện tại và phát trước ở tooltip. Kéo góc và thước được. Thiếu lời nhắc bắn trong vùng nhìn chính của dock | **Ưu tiên cao.** Hiện phần trăm lực khi tích, làm dấu mốc phát trước nhìn được trong cả hai cỡ, gắn lời nhắc “Giữ Space / thả để bắn” vào dải. Giữ vùng đặt mốc và vùng tích lực phân biệt |
| Đạo cụ và buff | Cột tên/phím/giá và dải nút bổ trợ có nhãn | Cột nút icon mở rộng từ 1–8, Băng cạnh cụm hỗ trợ dưới khi lượt có mang. Bay nằm cạnh góc, Hạt nhân/Khiên dưới phải. Số Bay gộp nội tại và mua. Giá và lý do khóa chủ yếu trong tooltip | **Đã làm ở SD-02 4.3** ([ghi chú](#túi-đạo-cụ-trong-trận-và-lý-do-khi-ô-bị-khóa-sd-02-pha-43-2026-12-15)): ba ô túi theo Phòng chờ, Khiên cạnh Bay F, Bay mua tách hồi chiêu, bấm ô khóa báo lý do. Trước đó:  Phân biệt ô món mua với kỹ năng nội tại, làm rõ “không mang”, “đã hết”, “thiếu thể lực”. Giữ phím theo luật hiện có. Công cụ debug “Admin · Tính bắn” xuất hiện trong hồ sơ chụp, đọc HUD người chơi theo các cụm còn lại |

Điểm lệch gió và đồng hồ ở cả hai kích cỡ đến từ bố cục, xem [960](../../screenshots/sd-02/doi-chieu-concept/luong-that/06-gio-so-sanh-960.png) và [640](../../screenshots/sd-02/doi-chieu-concept/luong-that/06-gio-so-sanh-640.png). Trạng thái ngoài khung nhìn xuất hiện ngay khi đổi từ [P1](../../screenshots/sd-02/doi-chieu-concept/luong-that/02-p1-dau-luot-960.png) sang [P2](../../screenshots/sd-02/doi-chieu-concept/luong-that/05-p2-dau-luot-960.png).

### 4. Cách dựng đồ họa

Concept dùng khung xanh bo nhẹ, thước lực và thanh HP vẽ phẳng, icon minh họa và chữ rõ trên panel. Godot dùng `StyleBoxFlat` và Control vẽ trực tiếp cho khung camera, gió và gauge. `match_dock_art.gd` vẽ gờ kim loại, mặt số, thước và thanh máu/thể lực. `arena.gd` vẽ badge và thước ngắm theo vị trí nhân vật. Minimap lấy hình va chạm trong MatchRules, có thể đổi cách vẽ dấu bằng UI. Các thông tin đọc nhanh và vùng va chữ sửa được bằng code. [HUD](../../ui/match_hud.gd) · [Đồ họa thanh đáy](../../ui/match_dock_art.gd)

### 5. Màu và phong cách

Mẫu lượng tử hóa toàn ảnh 960×540, 8 cụm màu mỗi ảnh. Tỷ lệ chịu ảnh hưởng của khung camera và diện tích tranh sân.

| Ảnh | Màu và tỷ lệ diện tích |
| --- | --- |
| Concept Bến Mây P1 | `#3D6E96` 17,5% · `#162F44` 15,8% · `#0E2335` 15,6% · `#628099` 14,7% · `#A8A696` 9,4% · `#264C62` 9,1% · `#495767` 9,1% · `#537491` 8,8% |
| Godot Bến Mây P1 | `#274350` 23,4% · `#46759F` 19,6% · `#668193` 12,2% · `#505858` 11,8% · `#1C3143` 10,8% · `#A19F95` 9,9% · `#5D7A93` 8,6% · `#374A57` 3,9% |

Concept dùng nền navy, nét mảnh và nhấn cyan/hổ phách. Bản chạy dùng nền navy nổi trên sân, kết hợp chân đế kim loại dày màu `METAL_LIGHT` #E8C88B và `METAL_MID` #9E7848. Hai màu này cùng họ vàng/nâu với `BAG_TRIM` và `BAG_WOOD` ở phòng, nhưng bề mặt và cảm giác khác nhau. Mật độ vạch và chữ nhỏ là khác biệt lớn hơn màu. Nên giữ màu đội thống nhất giữa chân dung, badge và minimap, ưu tiên chữ sáng trên nền đậm cho số cần đọc.

### 6. Prompt chỉnh HUD theo concept

> Đọc mục này, mẫu HUD SD-02/SD-12, [luật trận](../rules/README.md) và [màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành). Trên khung 960×540, giữ minimap góc trên phải và dock đáy gần y=480, dành vùng x≈300–660 phía trên cho hai ghế, gió và lượt. Bố trí gió hiện tại, gió trước và đồng hồ theo ba hàng có khoảng hở. Hiện HP hai bên và chỉ thị người bắn kể cả khi nhân vật ở ngoài camera. Giữ thứ tự lượt ẩn như DDTank41 và Gunny: chỉ hiện số lượt, báo khi một ghế được thêm lượt sau khi việc đã xảy ra. Rà cột đạo cụ 1–8, nhóm ô mua, dải buff ngay trên thước, giữ phím và thao tác điều khiển hiện hành. Trên thước hiện % tức thời và mốc phát trước, gợi ý giữ/thả gần điểm thao tác. Dùng nền đậm hiện có, vàng cho thông tin thao tác, màu đội cho nhận diện, viền chữ đơn giản. Đặt chữ quan trọng ít nhất 12 px tại 960 và ưu tiên 10 px thực tại 640. Giữ các pha ngắm/tích lực/đạn bay/đổi lượt, Phòng tập, Giảm chuyển động và menu hướng dẫn. Kiểm P1/P2, sát thương và đổi HP, lịch Delay, gió lặng/trái/phải và gió trước, xem đối thủ bằng minimap, nạp Băng/Bay, ngắm và tích lực. Chạy `tests/ui_smoke.gd` và render cả hai cỡ qua Xvfb. Nếu phát sinh tài sản hình, trình concept, dừng đợi duyệt, trình bản nháp Godot rồi dừng đợi duyệt tiếp trước tích hợp.

### Phương án tiếp theo

1. **Chỉnh khả năng đọc trên khung hiện tại.** Sửa nhãn phòng local, ưu tiên gió–đồng hồ, HP hai bên và phản hồi lực. Đây là đề xuất cho mốc chơi thử gameplay.
2. **Dựng lại dải thông tin trên và chuẩn hóa các nhóm dưới.** Thêm lịch Delay trực quan, nối màu đội giữa phòng và trận, tạo cấp thứ bậc cho minimap và công cụ. Phù hợp sau khi bố cục chữ đã được duyệt.
3. **Đồng bộ bộ hình Phòng và HUD.** Làm sau khi chốt bố cục, bàn giao theo hai cổng của UI kit. Tập trung nẹp, chất liệu và trạng thái nút.

`tests/ui_smoke.gd` đạt với hồ sơ tạm. Ảnh kịch bản xác nhận bố cục và đường truyền hai đạo cụ P1 từ phòng, chưa thay cho đánh giá thao tác trực tiếp khi thi đấu.

## Đối chiếu HUD trận Gunny PC, hai ảnh (2026-12-15)

Ảnh: [sân nhà gỗ 960×602](../../tham-chieu/sd-02/10-gunny-tran-nha-go-gunnypc01.jpg) · [sân rừng 1013×627](../../tham-chieu/sd-02/11-gunny-tran-rung-chiko.jpg). Phiên bản client chưa xác minh. Số đo đọc bằng mắt từ ảnh (sai số vài px), quy về phần trăm khung. Skyline lấy từ code `ui/match_hud.gd` và ảnh [02-p1-dau-luot-960](../../screenshots/sd-02/doi-chieu-concept/luong-that/02-p1-dau-luot-960.png) (chụp 2026-12-14, trước GM-17, cần chụp lại trước khi sửa). Phân tích qua `ui-flow` (REVIEW, chưa sửa code); bỏ B3 tra web vì chính Gunny là nguồn tham khảo.

### 1. Thành phần, vị trí, tỉ lệ

Khung Gunny là **8:5** (1,60 và 1,62), Skyline là **16:9** (1,78): Gunny cao hơn 10%, nên dải đáy và cột phải của Gunny có thêm chỗ.

| Cụm | Gunny (% khung, ảnh 1 / ảnh 2) | Skyline 960×540 | Lệch |
| --- | --- | --- | --- |
| Thẻ người chơi (góc trái trên) | x 0–17%, y 0–25% / x 0–12%, y 0–18%: chân dung lớn trong vòng phép, VIP, cấp, tên, nhãn "Gunner 13 Tuổi" | x 1–19%, y 2–12% (thẻ ngang "Đến lượt", tên, lượt) | Gunny to gấp 2 chiều cao, là điểm nhìn đầu tiên; Skyline mảnh, đúng vai chỉ báo lượt |
| Gió | Giữa, y 0–8%, tâm x 50%; mũi tên gió + "Hiệp trước" nằm trong **cùng một tấm**, ô nhân vật P1 (ảnh 1) hoặc P1 và P2 (ảnh 2) kẹp hai bên | Tâm x 50%, y 0–10%; ô P1 x 33–37%, P2 x 63–67% ngoài tấm; "Hiệp trước" ở x 18–25% | Tương đương. Gunny gom gió lượt trước dưới mũi tên, Skyline đặt bên trái |
| Đồng hồ lượt + PASS | Số lớn y 11–23%, PASS y 25–30%, tâm x 50% | Số y 10–23%, Bỏ lượt y 24–29%, tâm x 50% | **Khớp**, kể cả cỡ chữ lớn |
| Bản đồ nhỏ | x 79–99%, y 1–20% (ảnh 1, có thanh "Dễ 4/200" + nút); x 84–98%, y 6–22% (ảnh 2, không tiêu đề). Rộng 14–20%, cao 16–19% | x 82–99%, y 6–26%, 160×110, có tiêu đề + lưới 10 cột | Rộng khớp, Skyline cao hơn một chút nhờ tiêu đề |
| Nút hệ thống | Chỉ cài đặt và thoát, góc trên phải, trên minimap | Chơi lại + Về phòng, x 92–99%, y 2–7% | Khớp vị trí |
| Cột buff/đạo cụ phải | x 95–99%, y 20–47%, **4 ô** (x2, x3, +1, Pow max) cao ~165 px | x 95–99%, y 27–79%, **8 ô** bước 34 px, cao 280 px | Skyline dài gấp 1,7 và kéo xuống sát dock; Gunny ngắn, nằm sát minimap |
| Bảng INFO / nhiệm vụ | x 78–94%, y 25–41% (TURN 4/200, mục tiêu 0/16) trong ảnh 1; không có ở ảnh 2 | Không có (lượt nằm dưới thẻ người chơi) | Thiếu, không cần (chế độ phó bản) |
| Khung chat/thông báo trái | x 1–30%, y 26–42% (ảnh 1), 4 nút xanh bên trái | Không có; dòng hướng dẫn nhỏ y 31% | Thiếu, ngoài phạm vi (chưa có mạng) |
| Dải đáy | Cao **22%** (y 78–100%) / 20% (ảnh 2) | Cao **14%** (y 84–98%) | Skyline thấp hơn 8 điểm, chữ và icon nhỏ hơn |
| Mặt số góc | Trái dưới, đường kính ~16% khung cao (95 px trên 602), nhô lên khỏi dải, số góc ở giữa mặt | Trái dưới, 70 px trên 540 (13%), nhô nhẹ | Gunny to hơn; khớp vị trí |
| Thước lực | x 15–65%, thanh y 90–95% (rộng 50%), số 0–100 đặt **trên** thanh | x 15–64%, y 92–96% (rộng 49%), số đặt trên thanh | **Khớp** (GM-17 đã làm theo DDTank41) |
| Hàng ô kỹ năng/đạo cụ trên thước | 2 hàng: F, R, G + 3 ô trống + 3 icon thuật (x 15–48%); T, Y, U + khóa (x 69–90%) | 1 cụm: Bay F (x 9–12%), 3 buff (x 65–77%) | Gunny có ~12 ô; Skyline 4–5 ô. Chỉ có ý nghĩa khi có thêm kỹ năng |
| Thanh Ma pháp | x 73–89%, y 85–87%, tím | Không có | Không làm (Skyline có Nộ thay) |
| Thể lực + Máu | x 78–89%, hai thanh xếp dọc: Thể xanh lá mảnh (y 89–91%), Máu đỏ dày (y 92–95%), số ở giữa, nhãn ở phải | x 78–91%, Thể xanh y 91%, Máu đỏ y 94% | **Khớp** |
| POW/Nộ | Nút tròn đường kính ~15%, x 89–99%, chữ POW lấy nét, nhô lên khỏi dải | Vòng Nộ x 91–99%, 70 px (13%) | Gunny hiển thị nút bấm POW; Skyline là mặt đồng hồ % |
| Thước ô 1–10 sát đáy | Dải y 96–100%, vạch + số 1…10 trên nền gỗ | Không có; lưới 10 ô chỉ trong minimap | Thiếu. Cột lưới chỉ có ý nghĩa nếu sân có 10 cột |
| Nhân vật + tên + thanh máu | Cao ~7,5% khung (45 px/602), tên + máu dưới chân | Cao 7% (38 px/540), thanh máu và nhãn "P1 Lv1" dưới chân (từ 2026-12-18) | **Khớp** |

### 2. Chức năng (đọc từ ảnh, "đoán" khi không rõ)

- PASS: bỏ lượt, nằm ngay dưới số giây (đoán theo ảnh, khớp mã `GameView.as`). Skyline: `PASS_RECT`.
- Bấm thước lực đặt vạch hoặc giữ Space tích lực; POW bật nộ (đoán). Skyline: đã có.
- Hàng ô F R G / T Y U là phím tắt kỹ năng và đạo cụ, ô khóa chưa mở (đoán theo chữ cái và ổ khóa).
- Cột phải là buff đang bật hoặc đạo cụ trận; ảnh 2 hiện "x2, x3" với khung xanh/đỏ, ảnh 1 thêm ô "Pow max".

### 3. Khớp hiện tại

| Chức năng | Skyline hiện tại | Lệch | Ghi chú |
| --- | --- | --- | --- |
| Đồng hồ + Bỏ lượt giữa | `COUNTDOWN_RECT`, `PASS_RECT` | Có sẵn | |
| Gió + gió lượt trước | `PREVIOUS_WIND_RECT` | Có sẵn | Có thể gom vào tấm gió như Gunny (Khác nhẹ) |
| Minimap tỉ lệ 1/10 | `MAP_AREA` | Có sẵn | |
| Góc, lực, máu, thể lực | Dải đáy `match_dock_art.gd` | Có sẵn | |
| Cột đạo cụ phải | `COMBAT_ORDER` 8 ô | Khác | Gunny chỉ 4 ô buff đang bật; 8 ô của Skyline là kho chọn, vai trò khác |
| Thẻ người chơi lớn | Thẻ "Đến lượt" | Khác | Chờ SD-15 chân dung |
| Chat, INFO, Ma pháp, F/R/G/T/Y/U | Chưa có | Thiếu / Không làm | Chat chờ SD-06 mạng; Ma pháp thay bằng Nộ |
| Thước 1–10 đáy | Chưa có | Thiếu | Cần sân dựng theo 10 cột |

### 4. Cách dựng đồ họa

Khung đáy là tranh gỗ 9-slice vẽ tay (vân gỗ, viền vàng, đinh), thước lực và vòng góc là tranh kim loại; vòng POW là sprite sáng. Chữ có viền tối dày. Skyline dùng khung kim loại xanh vẽ bằng code (`DOCK_FILL`, `DOCK_EDGE`), nên **khác phong cách** (xanh thép so với gỗ nâu), không chỉ khác cách dựng.

### 5. Màu và phong cách

Mẫu 8 màu của dải đáy: ảnh 1 `#4f3c23` 14,9% · `#dbc782` 14,3% · `#a37b43` 14,0% · `#636e3a` 12,8% · `#313519` 12,5% · `#1d1409` 11,3% · `#9ab266` 10,3% · `#7f3c20` 9,9%; ảnh 2 `#3e3716` 18,5% · `#5c612d` 14,4% · `#272a17` 13,0% · `#907839` 13,0% · `#dec79c` 12,5% · `#a9a56b` 12,2% · `#110d05` 11,6% · `#703c1a` 4,7%. Lẫn cả cỏ nền, nhưng lõi là nâu gỗ + vàng kem + xanh lá (thanh Thể). Casual cartoon, nét viền tối dày, sáng từ trên, chữ có viền. Skyline dùng `#283b53` / `#aebecf`: lạnh hơn nhiều.

### 6. Kết luận và phương án (chưa sửa code)

Vị trí các cụm chính **đã khớp** Gunny (đồng hồ, gió, minimap, thước lực, Thể/Máu, POW). Lệch đáng kể còn lại:
1. Dải đáy thấp hơn 8 điểm % và chữ nhỏ hơn (mức vừa).
2. Cột phải 8 ô dài gấp 1,7 so với 4 ô của Gunny, che sân phía phải (vừa).
3. Thẻ người chơi nhỏ hơn nhiều, không có chân dung lớn (thấp, chờ SD-15).
4. Khác phong cách vật liệu: thép xanh so với gỗ nâu (thấp, hướng đã chọn là giữ).
Phương án: **A** giữ nguyên, chỉ tăng dải đáy 14→17% và chữ lên; **B** như A + thu cột phải còn 4 ô buff đang bật, 8 ô đạo cụ vào dock; **C** đổi vật liệu sang gỗ nâu theo Gunny (cần hai cổng duyệt tài sản mới). Khuyến nghị **A**, rồi B nếu bạn thấy cột phải che tầm nhìn. Chờ bạn chọn.

### Đối chiếu sâu: gió, lượt, thẻ người chơi, số người, ai đang đến lượt (2026-12-15)

Ảnh zoom 3 lần: `captures/2026-12-15/hud-gunny-2anh/` (không commit). Đo từ ảnh 960 px, sai số vài px.

| Cụm | Gunny | Skyline | Lệch |
| --- | --- | --- | --- |
| Mũi tên gió | Mũi tên lớn ~65×33 px, nền tím xanh có vạch chéo, số hai chữ vàng chéo ("0·1", "1·1", đọc là 0,1 và 1,1), đuôi có chấm tròn xám. Nhãn "Lực gió" trắng viền tối nằm trên, lệch phải | Mũi tên 90×28 px, đặc xanh, một số "0.9" ở giữa, không có nhãn lệch | Khác nhẹ: Gunny nhỏ hơn và có đuôi; nhãn cùng ý |
| Gió lượt trước | Một dải tối ngang ~90 px ngay **dưới** mũi tên: "Hiệp trước" + mũi tên cyan + số (0.8) | Ô vuông 64×34 hai dòng nằm **bên trái** mũi tên, x 178–242 | Khác. Dải dưới mũi tên gọn hơn, nhưng Skyline đặt riêng để tránh đè số giây ([2.1](hub-and-hud.md)) |
| Số giây + PASS | Số cam/đỏ bóng kim loại ~60 px cao; PASS xám nhạt, viền sáng | Số vàng, đỏ khi ≤5 giây; Bỏ lượt dạng viên thuốc | Khớp vị trí; Gunny đổi màu theo từng ảnh (đỏ "0", cam "5") |
| "Thanh lượt" | Không có thanh riêng: chỉ số giây. Đếm lượt chỉ có ở bảng INFO "TURN 4/200" (ảnh 1, chế độ ải) | Số giây + dòng "Lượt n" dưới thẻ "Đến lượt" ([`TURN_RECT`](../../ui/match_hud.gd)) | Skyline thêm đếm lượt mọi chế độ; hợp lý |
| Số người trong trận | **Ô chân dung nhỏ ~44×40 px + thanh máu đỏ 45×6 px** cho từng người, xếp hai bên mũi tên: ảnh 1 một ô (đánh quái), ảnh 2 hai ô (1v1). Tâm cách giữa khoảng ±80 px. Không có nhãn P1/P2, không có số máu | Hai ô cố định 44×50 + thanh máu 60 px + số máu, tâm ±145 px. Bỏ nhãn P1/P2 từ A7 (2026-12-18) | Khác: Skyline xa hơn gần gấp đôi, có số máu (nhiều thông tin hơn). Gunny để ô tăng theo số người (đoán); Skyline chỉ có 2 ghế vì luật 1v1 |
| Thẻ người chơi mình | Góc trái trên, **luôn hiện**: chân dung lớn trong vòng phép (ảnh 1 ~165×150 px, ảnh 2 ~125×110 px), nhãn tên + danh hiệu, huy hiệu VIP/cấp, hai nút tròn (thú cưng "LV:60", nâng cấp) | Thẻ "Đến lượt" 176×54 px, mất đi khi phòng tập | Khác hẳn vai trò: Gunny là danh tính của **mình**, Skyline là chỉ báo **ai đang bắn** |
| Ai đang đến lượt | Không có thẻ riêng. Báo bằng: ngôi sao đỏ trên đầu và quầng sáng quanh nhân vật đang bắn (ảnh 2), số giây ở giữa. Ô chân dung không viền sáng | Ba nơi: thẻ "Đến lượt" trượt vào, viền vàng quanh ô chân dung, chữ "Đến lượt P%d!" lúc đổi lượt, thêm vòng P1 trên đầu nhân vật | Skyline thừa báo hiệu, nhưng rõ hơn. Có thể bỏ thẻ "Đến lượt" nếu có thẻ người chơi lớn kiểu Gunny |

Phương án cho nhóm này (chưa sửa code):
- **A (khuyến nghị):** giữ thẻ "Đến lượt", kéo hai ô chân dung vào ±100 px quanh mũi tên và đưa "Hiệp trước" xuống dải ngang dưới mũi tên. Sửa nhỏ ở [`match_hud.gd`](../../ui/match_hud.gd), có thể dọn khoảng trống dưới đồng hồ.
- **B:** làm A, rồi thay thẻ "Đến lượt" bằng thẻ người chơi lớn góc trái (chân dung + tên + cấp), báo lượt chỉ bằng viền vàng ở ô chân dung và dấu trên đầu nhân vật. Cần chân dung lớn (SD-15), qua hai cổng duyệt.
- **C:** giữ nguyên, chỉ thêm nhãn "Lực gió" lệch và đuôi mũi tên cho giống.

**Đã làm phương án A (2026-12-15), chờ duyệt ảnh.** Ba cụm đổi ở [`ui/match_hud.gd`](../../ui/match_hud.gd):
- Hai ô chân dung dời vào `SEAT_TOKEN_OFFSET` = 100 px quanh tâm gió (x 480), trước là ±145 px.
- "Hiệp trước" thành một dải 120×20 ngay dưới mũi tên (`PREVIOUS_WIND_RECT`): chữ bên trái, mũi tên và số bên phải, số cỡ 15 px. Đồng hồ và Bỏ lượt dời xuống 16 px (`COUNTDOWN_RECT` y 68, `PASS_RECT` y 146), chú thích "Giây còn lại" và dòng phản hồi dời theo.
- Thẻ góc trái đổi nhãn thành "Đang bắn", thêm vạch dọc và viền chân dung theo màu ghế (`_refresh_shooter_plate`), để thẻ đọc là người đang bắn. Số lượt, viền vàng ở ô chân dung và dấu P trên đầu nhân vật giữ nguyên.
- Test: `hud_wind_clock` đo khoảng cách theo nét chữ của số giây (72% cỡ chữ) thay vì khung chữ; `hud_wind_clock`, `hud_seats_hp`, `hud_readable_sizes`, `hud_turn_count`, `ui_smoke` đều đạt. Kịch bản chụp: [`tools/captures/sd02_hud_dau_tran_a.gd`](../../tools/captures/sd02_hud_dau_tran_a.gd), ảnh ở `captures/2026-12-15/hud-top-a/`.
- Dải đáy 14→17% (phương án A của lượt đầu) **chưa làm**.
