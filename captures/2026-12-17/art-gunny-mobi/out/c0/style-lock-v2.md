# SD-02 · C0 · Khóa phong cách v2 cho Sảnh và khung UI

Đề xuất **V2**. Trạng thái **Cổng A, chờ duyệt**. C1–C4 dùng khối dưới đây sau khi chốt. Các con số là mục tiêu nghiệm thu cho lượt vẽ tiếp theo.

## Khối tiếng Anh để dán vào prompt

```text
Original 2D casual game art for Skyline Duel. Keep big rounded volumes and the existing
Skyline Duel silhouettes and identities. Match the current three-quarter top-down lobby
camera for scenery; render interface frames straight-on and preserve blank stretchable
centers for nine-slicing. Keep frame decoration at corners and edges. Paint with a single
upper-left light and broad, readable material planes. Use a base and one or two shadow
values with short soft transitions, retaining contact shadows and clear silhouettes.

At a 1920 × 1080 final frame, use an approximately 3 px outer outline on buildings and
2 px on UI frames. Use dark material-tinted edges: plum #3B254D for violet cloth,
petrol #193D43 for teal, umber #452818 for wood and masonry. Add a short inset upper-left
rim on selected convex surfaces (1 px typical), leaving the dark silhouette intact.
Use amethyst #8953CC, teal #239E99, tangerine #E47B31, rose #CB5688 and cream #F7E5BC.
Keep recognizers: purple-and-cream arena canvas with teal flags and banners, terracotta
forge roof, orange furnace opening. Use polished gold sparingly on trim and fittings,
with #A66122 shadow, #DFAA43 body, and #FFF3D5 reflection. Keep warm wood #78452E and
deep teal #163D46 as the major UI surfaces. Use amber on the primary action,
and readable desaturated gray-brown with a lock glyph for locked slots.

Keep matte areas quiet. Place small pale specular marks on gold and lacquered buttons;
keep them coherent with the upper-left light. No scattered sparkle, outer halo,
painterly haze, photoreal textures, text, numbers, logos, or borrowed shapes.
Check the sunlit edges, unambiguous silhouettes and lock state at 640 × 360.
Existing chibi character and equipment assets keep their own current style lock.
```

## Quy ước nghiệm thu

| Hạng mục | Mục tiêu áp dụng ở C1–C4 |
| --- | --- |
| Viền công trình | 2,5–3,5 px tại khung 1920×1080, đo vuông góc với cạnh ngoài ở đoạn cong nhẹ và bỏ pixel khử răng cưa. Ở 640×360 tương đương 0,8–1,2 px. Nét phân mảng bên trong 1,5–2,5 px tại 1920. |
| Viền HUD và khung | 2–3 px tại 1920×1080, với đường bao tối, gờ dưới tối và mặt giữa phẳng để đặt chữ. Ô khóa xám nâu, độ bão hòa HSV tối đa 25%, giữ dấu khóa rõ. |
| Tầng bóng | Hai hoặc ba tầng giá trị trên một vật liệu gồm màu nền, bóng khối, và bóng tiếp xúc khi cần. Chuyển mềm trong mặt lớn, giữ tương phản rõ ở chỗ vật liệu giao nhau. Dải phản sáng của vàng nằm trên nền kim loại. |
| Rim light và điểm bóng | Rim hẹp khoảng 1 px, tối đa 2 px ở 1920; tổng chiều dài dưới 20% chu vi, chỉ ở mép cong trên-trái. Điểm bóng dùng kem nhạt `#FFF3D5`, một vệt chính và tối đa một chấm phụ mỗi cụm kim loại hoặc nút; diện tích cộng dồn tối đa 3% vùng vật liệu nhận bóng. |
| Độ bão hòa HSV | Đo vùng màu nền, bỏ viền, bóng sâu, điểm bóng và pixel bán trong suốt. Màu nhấn 55–80% S, vật liệu nền 25–65% S, kem/đá sáng 15–35% S. Miệng lò/cổng có thể lên đến 95% S, vùng sáng mạnh phải nhỏ. |
| Vàng kim | Mục tiêu 5–12% diện tích pixel nhìn thấy trên mỗi công trình và 10–22% trên toàn bộ dải HUD. Tính vùng được tô như kim loại (cả bóng và phản chiếu) trên các pixel alpha ≥ 128. Đo cả dải HUD vì vành avatar riêng lẻ sẽ có tỉ lệ vàng cao hơn. Màu vàng của mặt nút và ánh lửa tính riêng. |
| Nhân vật và trang bị | Giữ asset, rig, tỉ lệ chibi, góc nhìn và khóa hiện tại tại `docs/skills/skyline-equipment-art/prompts/style-lock.md`. Nét tối dày đều, tô phẳng một lớp bóng, bão hòa vừa và ánh sáng trên-trái. Con số viền trong trận của khóa cũ tiếp tục áp dụng cho nhân vật. |

## Phân tích concept Sảnh

### 1. Thành phần

Thanh trên có vành avatar, ô cấp và thanh ví mẫu có ô tiền và dấu cộng. Cột phải có mặt nút tròn và bảng nhãn. Phía dưới có một đoạn dock gồm ô thường và ô khóa, cùng mặt nút Đấu ngay. Trên bản ghép, chỉ Sân Đấu và Xưởng Rèn được thay hình. Ảnh chibi gốc xuất hiện trong từng ô tờ so sánh để đối chiếu nét.

### 2. Chức năng

Avatar và huy hiệu hiển thị hồ sơ/cấp. Ví hiển thị số dư; dấu cộng là mẫu hình, đích bấm cần chốt riêng. Nút cột phải dùng cùng hệ nhãn và trạng thái khóa của Sảnh. Ô dock thường mở trang tương ứng; ô khóa giữ dấu khóa và thông báo “Sắp có”. Đấu ngay dẫn vào luồng đấu hiện hành.

### 3. Đối chiếu Sảnh hiện tại

| Concept | Skyline hiện tại | Đối chiếu | Ghi chú |
| --- | --- | --- | --- |
| Sân Đấu, Xưởng Rèn | `ui/lobby.gd`, `ui/lobby_map.json` | Khác phần hình | Giữ hai điểm tương tác, vị trí, kích thước và nhãn trong bản ghép. |
| Avatar, cấp và ví | `ui/player_menu.gd`, `ui/lobby_hud.gd` | Có sẵn | Dấu cộng là chi tiết mới trong concept, chưa có hành vi được duyệt. |
| Cột phải và dock | `Hud.side_button`, `Hud.dock_tile`, `PlayerMenu._build_toolbar` | Khác phần khung | Art hiện tại là icon trần. Giữ chức năng và số ô hiện hành khi sang C2. |
| Đấu ngay | `Lobby._add_quick_duel` | Có sẵn | Concept thay mặt nút, chữ vẫn do Godot vẽ. |

### 4. Cách dựng

Công trình là raster RGBA; C0 dùng PIL đưa vào vùng `layer_rect` của Sảnh hiện hành, lấp vành hở bằng màu mẫu ở mép và giữ HUD ảnh Godot. HUD concept là dải RGBA 1536×384 ở 2x. C2 dựng mảnh riêng; thanh ví, bảng nhãn, dock và nút dùng phần giữa đều để giãn 9 mảnh. Avatar và các nút tròn dùng ảnh tỉ lệ cố định. Godot vẽ nhãn, số và xử lý các trạng thái.

### 5. Màu và phong cách

V1 giữ mái xanh ngọc và nét ấm, thay ít nhất. V2 thêm mái tím xen kem, vẫn có cờ/băng xanh ngọc và gỗ nâu đi cùng màu áo phi công. V3 có phản quang mạnh hơn, nhiều hoa văn trên cột, cổng và HUD. Sáu màu mỗi mức nằm trong `bang-mau.png`; các mã màu là mẫu mục tiêu.

### 6. Prompt bàn giao sau khi duyệt

> Dùng khối tiếng Anh và thông số của mức đã duyệt cho Sảnh bản đồ đảo nổi SD-02. C1 giữ chín công trình, id, tọa độ, vùng bấm và nhãn của bản đồ, đồng thời vẽ lại theo C1 brief. C2 giữ vị trí và hành vi HUD hiện hành, tạo các khung và trạng thái theo C2 brief; nội dung chữ và số để Godot vẽ. Dùng ảnh Sảnh Godot làm mốc vị trí, asset Skyline làm mốc nhận diện. Trình Cổng A trong captures, kiểm độ đọc ở 960×540 và 640×360 rồi dừng. Sau khi Cổng A được duyệt mới dựng bản nháp Godot và dừng ở Cổng B.

## Đối chiếu để duyệt

- **Hợp chibi.** V2 giữ ánh sáng trên-trái, viền tối và mảng tròn như sprite phi công. Nét viền màu và điểm bóng tăng ở khung và kim loại; vàng trên áo phi công vẫn cùng họ màu với viền HUD.
- **Cỡ 640×360.** Múi tím–kem, cổng vàng và cờ xanh tách rõ; lò rèn còn nhận ra qua mảng cam, ống khói và đe. Bánh răng là chi tiết phụ ở cỡ này. V3 thêm chi tiết mà người chơi khó phân biệt ở kích thước này.
- **Công vẽ lại chín công trình.** V1 nhẹ nhất vì gần bản hiện tại. V2 thêm chuyển sắc và phản chiếu theo vật liệu nhưng dùng lại ngôn ngữ khối lớn, góc nhìn và họa tiết nhận diện của từng tòa. V3 nặng hơn vì cần riêng hoa văn, vùng rim, xử lý tương phản và rà nhiễu ở cỡ nhỏ cho từng tòa.
- **Giả định đối chiếu.** Sảnh bản đồ hiện không có sprite phi công đứng trên đảo. Tờ so sánh lấy dáng quỳ từ sheet gốc, cao 21 px ở khung 960×540 theo giới hạn nhân vật cảnh dưới 4% trong brief bản đồ. Ảnh ghép là kiểm hình ở cỡ chơi với HUD cũ, có nội suy nền nhỏ quanh mép công trình.
