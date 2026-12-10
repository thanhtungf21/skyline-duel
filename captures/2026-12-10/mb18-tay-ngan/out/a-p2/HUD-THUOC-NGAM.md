# MB-18 P2 · Concept HUD thước ngắm cạnh nhân vật

## 1. Giao diện gồm gì

Thước nằm trước mặt Phi công. Cung có bảy vạch từ 0° đến 90°, vạch dài ở 0°/45°/90°, một kim và chấm trục. Nhãn xanh đậm ghi 15°, 45° hoặc 78°. Kim vàng cam khi tới lượt mình, xanh nhạt khi xem đối thủ. Quay trái lật hình học cung và kim, giữ chiều chữ. Mỗi khung trình sáu trường hợp độc lập trên nền Bến Mây. Tờ concept tập trung vào lớp thước trên sân; đồng hồ góc tương tác ở HUD đáy được mô tả bên dưới.

| Phương án | Lượt mình | Xem lượt đối thủ |
| --- | --- | --- |
| Cung có kim | [960×540](thuoc-ngam/cung-kim-minh-960.png) · [640×360](thuoc-ngam/cung-kim-minh-640.png) | [960×540](thuoc-ngam/cung-kim-doi-thu-960.png) · [640×360](thuoc-ngam/cung-kim-doi-thu-640.png) |
| Mũi tên | [960×540](thuoc-ngam/mui-ten-minh-960.png) · [640×360](thuoc-ngam/mui-ten-minh-640.png) | [960×540](thuoc-ngam/mui-ten-doi-thu-960.png) · [640×360](thuoc-ngam/mui-ten-doi-thu-640.png) |
| Vệt chấm | [960×540](thuoc-ngam/vet-cham-minh-960.png) · [640×360](thuoc-ngam/vet-cham-minh-640.png) | [960×540](thuoc-ngam/vet-cham-doi-thu-960.png) · [640×360](thuoc-ngam/vet-cham-doi-thu-640.png) |

## 2. Chức năng và trạng thái

| Vai hoặc trạng thái | Thước cạnh nhân vật | Điều khiển |
| --- | --- | --- |
| Mình đang ngắm hoặc tích lực | Bám người đến lượt, kim vàng cam và số góc hiện hành | Kéo kim ở dải đáy hoặc dùng ↑/↓. Thước trên sân chỉ hiển thị |
| Mình được chỉnh giữa các viên +1/+2 | Dùng góc hiện hành và cùng màu lượt mình | Theo điều kiện chỉnh góc hiện tại |
| Xem đối thủ ngắm trong đối kháng local | Bám người đang bắn, kim xanh nhạt và số góc hiện hành | Người xem đọc; bên cầm lượt điều khiển |
| Đạn đang bay, đã xong lượt hoặc người ngắm ra ngoài khung | Ẩn; hiện lại khi có chủ lượt đang ngắm trong khung | Theo trạng thái điều khiển và camera của trận |

Dùng giá trị float để xoay kim và góc làm tròn để in số. Cả hai thước lấy cùng góc và hướng. Với mạng về sau, phía xem dùng góc do chế độ trận công bố.

## 3. So với Skyline hiện tại

| Chức năng trong concept | Skyline hiện tại | Lệch | Ghi chú |
| --- | --- | --- | --- |
| Cung, kim và số ở dải đáy | ui/match_hud.gd, angle_dial, angle_label, _draw_angle_dial | Có sẵn | Kéo kim qua _angle_dial_input; min/max theo MatchRules |
| Hướng ngắm cạnh người chơi | equipment/battle_avatar.gd, _draw_weapon_pose xoay súng cầm tay theo góc | Khác | P2 đọc góc trên thước, ảnh vũ khí giữ dáng theo món |
| Thước cho người đang ngắm và người xem | battle/arena.gd có người đến lượt, camera và góc hiện hành | Thiếu | Cần phối hợp nhãn HP và lớp HUD |
| Kiểm soát góc giữa các viên +1/+2 | ui/match_hud.gd, dial_enabled và state.next_round_pending() | Có sẵn | Dùng chung trạng thái với dải đáy |
| Đường đạn và điểm rơi | battle/arena.gd có đường phát trước ở Phòng tập | Không làm | Thước chỉ diễn tả hướng ban đầu |

Màn hiện hành là battle/arena.tscn và ui/match_hud.gd. [Bảng Màn hiện hành](../../../../../docs/workflow/ui-refactor.md#màn-hiện-hành)

## 4. Dựng đồ họa

Pillow vẽ cung, nét, kim, bảng số và chữ. Godot có thể dùng CanvasItem và nhãn Baloo 2. Ở lưới 960, trục cung cách chân (43; −14) theo hướng mặt, bán kính 23 px và kim dài 19 px. Nhãn tâm tại (70; −45), chữ 14 px ở 960 và 10 px ở 640. Khi sát mép hoặc gần nhãn HP, dịch cụm cung cùng bảng số để giữ khoảng hở quanh nhân vật.

| Phương án | Đọc hai cỡ | Giao với silhouette Phi công và Pháo |
| --- | --- | --- |
| Cung có kim | Vạch chuẩn cho thấy độ dốc, số đọc được ở hai cỡ. Vạch nhỏ ở 640 ít rõ hơn số | 0 px trong 24 ca |
| Mũi tên từ nòng | Hướng trực quan. Vị trí gốc phụ thuộc vũ khí và gần hình nòng | 2/24 ca chạm 1 px ở viền súng |
| Vệt chấm ngắn | Gọn trên sân. Khi các chấm nhỏ, phải nhìn số để phân biệt góc và dễ liên tưởng nét đứt của đường đạn cũ ở Phòng tập | 0 px trong 24 ca |

Đo theo alpha riêng của thước và silhouette nhân vật kèm Pháo trước khi ghép nền. Cần kiểm ở cổng B với HUD đầy đủ, nhãn HP, các bộ áo và vũ khí khác. [Số đo 72 ca](thuoc-chong-nhan-vat.csv)

## 5. Màu và phong cách

Lấy mẫu pixel alpha > 0 của cung ở 45°, lượt mình, 960×540. Phần trăm làm tròn; các màu còn lại do khử răng cưa của chữ.

| Màu | Tỉ lệ | Đối chiếu |
| --- | ---: | --- |
| #283B53 | 42,47% | Nền nhãn, cùng họ DOCK_FILL |
| #152233 | 30,34% | Viền kim/vạch, DOCK_TRACK |
| #ABCEDC | 6,97% | Vạch và kim khi xem, GAUGE_MUTED |
| #FFC87C | 4,83% | Kim lượt mình, AMBER |
| #FFF4DA | 3,48% | Chữ lượt mình, MAP_FRAME |
| #AFAFA8 | 0,56% | Pha viền chữ |
| #2B3D55 | 0,45% | Pha viền chữ |
| #D9D3C2 | 0,34% | Pha viền chữ |

Hình phẳng, nhãn bo góc, viền tối và Baloo 2 đậm theo phong cách HUD trận. BAG_CREAM #FBECC8 và BAG_GOLD #F6C443 cùng nhóm màu sáng; viền gỗ BAG_WOOD #6E4120 thuộc cửa sổ trang bị. Concept lấy màu HUD trận và thêm vị trí vẽ ở sân. [Thiết kế HUD](../../../../../docs/design/hub-and-hud.md#hud-chi-tiết-để-duyệt)

## 6. Prompt chuẩn cho cổng B và tích hợp HUD

> **MB-18 P2 · Thước ngắm cạnh nhân vật trong trận**
>
> Bắt đầu khi người dùng đã duyệt cổng A. Đọc BRIEF-P2.md, bốn ảnh cung có kim ở mục 1, tài liệu HUD và bảng Màn hiện hành. Dựng bản Godot tách khỏi phần tích hợp, trình và chờ duyệt cổng B.
>
> Sau khi B được duyệt, vẽ một cung trong lớp trình bày trận cạnh người đang ngắm. Tâm ở (43; −14) từ chân, bán kính 23, nhãn tại (70; −45), chữ 14 px ở 960×540. Lật hình học theo hướng, giữ chiều chữ. Dịch toàn cụm khi sát biên hoặc gần nhãn HP. Giữ vạch chuẩn 0°–90° và thể hiện đoạn hợp lệ theo giới hạn của đồng hồ đáy. Dùng float xoay kim và làm tròn số như angle_label. Dùng DOCK_FILL, DOCK_TRACK, GAUGE_MUTED, AMBER và chữ Baloo 2. Kim phản hồi tức thì khi chỉnh góc. Nếu thử fade hiện/ẩn 150 ms, tôn trọng giảm chuyển động.
>
> Cung trên sân chỉ đọc. Dải đáy nhận điều khiển kéo và đồng bộ phím ↑/↓. Hiện khi ngắm, tích lực hoặc khi có thể chỉnh viên tiếp theo trong +1/+2. Xem lượt đối thủ local dùng kim xanh nhạt, theo góc người đang ngắm. Ẩn khi đạn bay, trận kết thúc hoặc chủ lượt ra ngoài khung. Đọc battle/arena.gd, ui/match_hud.gd và ui/match_dock_art.gd. Đặt phần vẽ trong lớp trình bày.
>
> Chạy tests/ui_smoke.gd và chụp Xvfb ở 960×540 và 640×360. Kiểm cả hai hướng, hai trạng thái lượt, 15°/45°/78° trong giới hạn món, gần mép sân, nhãn HP, HUD đáy, tích lực và loạt +1/+2. Kiểm thước không bắt chuột và không giao silhouette. Lưu ảnh vào captures và trình duyệt. Sau tích hợp, cập nhật tài liệu HUD, trạng thái, bộ nhớ và dọn cách vẽ góc bằng vũ khí đã thay. Chờ người dùng trước commit.
