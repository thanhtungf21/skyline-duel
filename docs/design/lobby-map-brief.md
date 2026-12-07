# Sảnh bản đồ đảo nổi — brief giao Codex (SD-02)

**Trạng thái** — Brief viết ngày 2026-12-07, chưa giao Codex. Bản làm việc nằm ở `captures/2026-12-07/sanh-ban-do/BRIEF.md` cùng ảnh tham khảo trong `captures/2026-12-07/sanh-ban-do/ref/` (không commit). Gửi Codex: "Đọc `captures/2026-12-07/sanh-ban-do/BRIEF.md`, làm cổng A rồi dừng chờ duyệt." Làm theo [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Khi sửa brief, sửa cả hai bản.

Sảnh chính hiện chỉ có một ảnh nhân vật và hai thẻ chế độ (Đấu 1v1, Phòng tập) trên tranh boong
`art/lobby_deck.webp`. Người dùng muốn đổi sang **sảnh dạng bản đồ**: một hòn đảo nổi nhìn từ trên
xuống chéo, mỗi công trình là một phòng hoặc chế độ. Bấm công trình để vào. Phòng chưa có sẽ hiện
"Sắp có" và không vào được.

Ảnh tham khảo `captures/2026-12-07/sanh-ban-do/ref/tham-khao-bo-cuc.png` (sảnh của một game khác) **chỉ dùng để học bố cục**:
- một đảo lớn ở giữa màn, quảng trường sáng màu, đường đi tỏa ra các công trình;
- công trình chính lớn nhất ở giữa, các công trình phụ xếp thành vòng quanh;
- mỗi công trình có khoảng trống phía trên để đặt nhãn tên;
- bốn mép màn chừa chỗ cho thanh hồ sơ, ví, cột nút bên phải và thanh công cụ dưới.

**Không chép** hình công trình, tên, logo, nhân vật hay bảng màu của ảnh đó. Không dùng lại
tranh cũ `art/lobby_island.webp` hay `art/lobby_chibi.webp`. Vẽ mới hoàn toàn.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`. Mọi kết quả ghi vào
`captures/2026-12-07/sanh-ban-do/out/`.

**Qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: tranh đủ cảnh, ảnh ghi chú và ảnh kiểm vùng giao diện (mục 3).
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt (mục 4).

## 1. Đọc trước

- `docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau`
- `docs/skills/skyline-equipment-art/prompts/style-lock.md` (nét viền, cách tô, hướng sáng)
- `docs/design/hub-and-hud.md` mục "Sảnh chính" và "Preview SD-02 · Sảnh ở 1600×900"
- `ui/lobby.gd`, `ui/player_menu.gd`: vị trí thanh trên (cao 46 px), ví, nút Nhân vật, thanh công cụ
  dưới (y 474–540 ở khung 960×540)
- Ảnh đối chiếu phong cách nhân vật: `captures/2026-12-07/sanh-ban-do/ref/outfit_male_pilot_battle.png`

## 2. Nội dung tranh

Khung chuẩn 16:9. Tọa độ dưới là tâm công trình theo phần trăm chiều rộng / chiều cao màn.
Nhãn do Godot vẽ, **không vẽ chữ lên tranh**.

| # | Công trình (nhãn trong game) | Tâm (x, y) | Trạng thái | Hình dáng gợi ý |
| --- | --- | --- | --- | --- |
| 1 | **Sân Đấu** · Đấu 1v1 | 50%, 38% | Mở | Đấu trường tròn lớn nhất cảnh, mái vải sọc kem–xanh ngọc, viền đồng thau, cổng vòm phát sáng vàng ấm, cờ đuôi nheo. Tiêu điểm của cả tranh. |
| 2 | **Phòng Tập** | 23%, 42% | Mở | Bãi tập ngoài trời có hàng rào gỗ, ba bia tròn, một khẩu pháo đồ chơi, chòi mái ngói xanh. |
| 3 | **Xưởng Rèn** | 21%, 66% | Mở | Lò gạch có miệng lò cam rực, đe sắt, ống khói bốc khói trắng, bánh răng đồng. |
| 4 | **Chợ Mây** · Cửa hàng | 37%, 75% | Mở | Dãy sạp mái vải nhiều màu, thùng hàng, đèn lồng, một khinh khí cầu nhỏ chở hàng buộc dây. |
| 5 | **Bến Khí Cầu** · Đấu mạng | 77%, 37% | Sắp có | Cầu tàu gỗ nhô ra mép đảo, khinh khí cầu cam lớn neo dây, cột buồm và tời. |
| 6 | **Tháp Vinh Danh** · Xếp hạng | 37%, 19% | Sắp có | Tháp cao mảnh mái chóp tím, ngôi sao vàng trên đỉnh, ban công treo cờ. |
| 7 | **Học Viện Gió** · Nhiệm vụ | 65%, 19% | Sắp có | Tòa nhà ba tầng tường kem mái nâu, chong chóng gió và ống kính thiên văn trên mái, bảng ghim giấy trước cửa. |
| 8 | **Đấu Trường Đội** · 2v2 | 62%, 74% | Sắp có | Sân tròn nhỏ hơn Sân Đấu, hai lá cờ hai màu đối nhau, khán đài thấp. |
| 9 | **Hang Gió** · Phiêu lưu | 79%, 61% | Sắp có | Cổng đá vòm khoét vào vách đảo, xoáy mây xanh nhạt bên trong, rễ cây và đèn đá. |

Chung:
- Quảng trường lát đá sáng màu ở 50%, 57%, giữa có đài phun nước và tượng một khẩu pháo
  đồ chơi. Đường lát đá tỏa từ quảng trường tới cả chín công trình.
- Mỗi công trình đứng tách bạch, có **khoảng trống khoảng 8% chiều cao** ngay phía trên mái để đặt
  nhãn, và vùng bấm không chồng lên công trình khác.
- Không vẽ nhân vật lớn. Được vẽ 3–5 người chibi nhỏ (cao dưới 4% màn) đi dạo, không đứng che cửa.
- Đảo nổi trên biển mây, mặt dưới là vách đá nhiều lớp, rễ và dây leo. Vài đảo nhỏ xa mờ trên trời.
  Có cầu gỗ nối Bến Khí Cầu và Hang Gió nếu chúng nằm trên mỏm đảo riêng.

### Vùng chừa cho giao diện (không đặt công trình, chỉ trời hoặc mây)

| Vùng | Phần trăm màn | Giao diện sẽ đặt |
| --- | --- | --- |
| Góc trên trái | x 0–30%, y 0–17% | Ảnh đại diện, tên, cấp, nút Nhân vật |
| Dải trên giữa | x 35–85%, y 0–8% | Ví Vàng, Xu, Xu khóa |
| Cột phải | x 90–100%, y 15–80% | Các nút tròn (Cài đặt, sự kiện) |
| Đáy | y 88–100% | Thanh công cụ: Túi, Cửa hàng, Xưởng, Cài đặt |

## 3. Cổng A · Concept (`captures/2026-12-07/sanh-ban-do/out/concept/`)

| Tệp | Nội dung |
| --- | --- |
| `sanh-1920.png` | Tranh 1920×1080 sạch, không chữ. |
| `sanh-ghi-chu.png` | Bản trên vẽ đè bằng PIL: nhãn chín công trình theo bảng mục 2 (nền xanh đậm `#122a43`, viền đồng `#dca85c`, chữ trắng), công trình "Sắp có" có ổ khóa và dòng "Sắp có", vùng bấm dự kiến viền nét đứt. |
| `sanh-vung-ui.png` | Bản trên phủ bốn vùng chừa giao diện màu đỏ trong mờ, để thấy không công trình nào bị che. |
| `sanh-960.png`, `sanh-640.png` | `sanh-ghi-chu.png` thu về 960×540 và 640×360 để kiểm nhãn còn đọc được và công trình còn nhận ra. |
| `PROMPTS.md` | Prompt ảnh đã dùng và các lần sửa. |

- Chữ, ổ khóa, khung, vùng bấm do script vẽ. Không để AI vẽ chữ.
- Có thể trình 2 phương án nếu chưa chắc hướng màu, ghi rõ khác nhau ở đâu.

Trình xong thì **dừng**. Liệt kê điểm người dùng cần chọn (ví dụ: số công trình, tên, màu mái,
công trình nào mở).

## 4. Cổng B · Bản nháp ingame (`captures/2026-12-07/sanh-ban-do/out/ingame/`)

Chỉ làm khi cổng A đã duyệt. Vẫn không ghi vào `art/`, `ui/`.

| Tệp | Nội dung |
| --- | --- |
| `lobby_map.png`, `lobby_map.webp` | Tranh nền đã duyệt, WebP 1440×810 chất lượng 85 như các tranh sảnh khác. |
| `buildings/<id>.png` | Mỗi công trình tách riêng, nền trong suốt, **cùng khung 1440×810** với tranh nền (đặt chồng là khớp). Dùng để sáng viền khi rê chuột và làm xám khi "Sắp có". |
| `hotspots.json` | Mỗi công trình: `id`, `label`, `subtitle`, `open` (true/false), `polygon` vùng bấm và `label_anchor`, tọa độ theo khung 960×540. `id` dùng: `arena`, `practice`, `forge`, `market`, `airship_dock`, `hall_of_fame`, `wind_academy`, `team_arena`, `wind_cave`. |
| `chup-960.png`, `chup-640.png` | Chụp Godot từ một cảnh preview tạm trong `captures/` (không sửa `ui/lobby.gd`): tranh nền, nhãn, ba trạng thái thường / rê chuột (Sân Đấu) / "Sắp có" (Bến Khí Cầu, làm xám và có ổ khóa), kèm thanh trên và thanh dưới giả. Chụp trên màn hình ảo theo `docs/workflow/screen-capture.md`. |
| `GHI-CHU-INGAME.md` | Chỗ lệch so với concept, công trình nào khó đọc ở 640×360, việc cần làm khi tích hợp. |

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp vào `ui/lobby.gd`.

## 5. Ràng buộc

- Không chép hình, tên riêng, logo hay bố cục y nguyên của game khác. Chỉ học cách sắp xếp.
- Không commit, không sửa `art/`, `ui/`, `equipment/`, `battle/`.
- Tranh không chứa chữ, số, logo, khung giao diện.

## 6. Prompt ảnh (đính kèm `captures/2026-12-07/sanh-ban-do/ref/tham-khao-bo-cuc.png` làm tham khảo bố cục, `captures/2026-12-07/sanh-ban-do/ref/outfit_male_pilot_battle.png` làm tham khảo nét)

```
Use case: game lobby background plate, 16:9, 1920x1080. Original 2D chibi game environment for
"Skyline Duel", a cheerful turn-based artillery game set on floating islands above a sea of clouds.

Style lock: 2D chibi game art, big rounded chunky shapes and slightly oversized props, thick even
dark warm-brown outline on every building and prop, flat colour fills with one cel-shade layer,
medium saturation, single light source from the upper left, small cream highlights. Match the line
weight and shading of the attached character sprite. Not 3D render, not pixel art, not painterly
blur, no airbrushed haze.

Composition: three-quarter top-down isometric view of ONE large floating island filling the centre
of the frame, surrounded by soft white clouds and blue-to-aqua sky. Learn only the layout idea from
the attached lobby screenshot: a bright central plaza with radiating stone paths, the main building
largest in the middle, smaller buildings in a ring, clear space above each roof. Do NOT copy any of
its buildings, characters, colours or decorations.

Coordinates are building centres as % of width, % of height:
- 50%,38% MAIN ARENA: the largest building, round open-air arena, striped cream and teal canvas
  roof, brass trim, glowing warm golden arched gate, pennant flags. Clear focal point.
- 23%,42% training yard: wooden fence, three round archery-style targets, small toy cannon, little
  hut with teal tiled roof.
- 21%,66% forge: brick furnace with bright orange glowing mouth, anvil, chimney with white smoke,
  brass gears.
- 37%,75% cloud market: row of stalls with multicolour canvas awnings, crates, paper lanterns, a
  tiny cargo balloon tethered above.
- 77%,37% airship dock on a rocky outcrop at the island edge: wooden pier, large orange hot-air
  balloon airship moored by ropes, mast and winch.
- 37%,19% hall of fame tower: tall slim tower, purple cone roof, golden star on top, small flags.
- 65%,19% wind academy: three-storey cream building with brown roof, weathervane and brass
  telescope on the roof, pinboard with blank papers by the door.
- 62%,74% team arena: small round arena, two opposing flags in teal and orange, low stands.
- 79%,61% wind cave: stone arch cut into the cliff, swirling pale blue cloud vortex inside, roots
  and stone lanterns.
Centre plaza at 50%,57%: pale cobblestone circle with a small fountain and a statue of a toy cannon.
Stone paths connect the plaza to every building. 3 to 5 tiny chibi townsfolk strolling, each under
4% of screen height, never blocking doors.

Every building stands apart with empty space about 8% of screen height directly above its roof for
a name label, and no building overlaps another. Island underside: layered rock cliffs, hanging
roots and vines, small waterfall at the front. A few small distant islands faint in the sky.

Keep these zones as plain sky or clouds with NO buildings: top-left corner (x 0-30%, y 0-17%),
top strip (x 35-85%, y 0-8%), right column (x 90-100%), bottom band (y 88-100%).

Palette: sky blue, cloud white, cream stone, teal and mint roofs, brass and copper metal, warm
orange accents, moss greens. Gold glow only at the main arena gate, lanterns and forge.

No text, letters, numbers, signs with writing, logos, UI, frames, badges, buttons, or watermarks.
Not a reproduction of any existing game.
```
