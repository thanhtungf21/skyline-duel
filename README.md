# Skyline Duel

Game bắn tọa độ 2D theo lượt. Hai người chơi trên cùng thiết bị, với các sân có địa hình và vật cản có thể bị khoét.

[Cơ chế gameplay](#cơ-chế-gameplay) · [Tra cứu các bản Gunny](#repo-tham-khảo-gunny) · [Đối chiếu cường hóa và đá cấp 5](docs/design/gunny-reference-sources.md#cường-hóa-trang-bị)

## Chạy và chơi

Mở `project.godot` bằng Godot 4 rồi nhấn **F5**. Nếu dùng dòng lệnh ngay sau khi clone, chạy `godot --headless --path . --editor --import` một lần để nhập tài nguyên, rồi chạy `godot --path .`. Phòng mới và cảnh trận mở mặc định trên **Đền Đỉnh Gió**; có thể đổi sang **Đoàn Tàu Mây** trong phòng chọn sân (ba sân cũ Cầu Vồng, Bến Mây, Mái nhà đã [lưu trữ](art/archive/map-cu/README.md)) rồi nhấn **Vào trận**.

| Thao tác | Bàn phím | Nút trên màn hình |
| --- | --- | --- |
| Di chuyển | ← / → | Trái / Phải |
| Chỉnh góc (tùy vũ khí) | ↑ / ↓ | Kéo thanh góc hoặc dùng + / − |
| Tích lực và bắn | Giữ rồi thả Space | Giữ rồi thả trên thanh lực |
| Tăng sát thương +30% / +40% / +50% | 6 / 5 / 4 | +30% / +40% / +50% |
| Chọn +1 / +2 / x3 / +10% / +20% | 3 / 1 / 2 / 8 / 7 | Ô đạo cụ tương ứng |
| Bay (teleport) | F | Bay |
| Băng / Hạt nhân / Khiên | nút trên màn hình | Ô hỗ trợ cạnh hàng đạo cụ |
| Bật Nộ hoặc bỏ lượt | Q hoặc P | Nộ hoặc Bỏ lượt |
| Xem đối thủ hoặc chỗ khác trên sân | V (bấm lại để về) | Bấm hoặc kéo trên bản đồ nhỏ |
| Bắt đầu lại trận | R | Chơi lại |
| Về sảnh | Esc | Về sảnh |

HUD hiển thị lượt, máu, thể lực và hướng gió. Sân rộng gấp 1,5 màn hình và camera cuộn theo lượt và theo đạn. Bản đồ nhỏ đánh dấu hai người chơi, vật cản, viên đạn và khung màn hình chia 10 ô để đo khoảng cách. Bấm hoặc kéo bản đồ nhỏ, hoặc bấm V, để xem chỗ khác. Thanh lực lưu vạch của phát vừa bắn để căn phát tiếp theo. Gió tác động theo chiều chỉ trên HUD và sát thương giảm theo khoảng cách đến điểm nổ.

[Xem phòng chọn sân](screenshots/sd-02/phong-va-tran/01-phong-chon-san-960.png) · [Xem trận ở Cầu Vồng cũ](screenshots/sd-02/phong-va-tran/02-tran-cau-vong-960.png) · [Xem HUD khi tích lực](screenshots/hud/02-tich-luc.png)

## Cơ chế gameplay

| Cơ chế | Skyline Duel | Nguồn đối chiếu |
| --- | --- | --- |
| **Lượt, Delay và đồng hồ** | Sau lượt mở, người có Delay thấp hơn đi tiếp. Dùng đạo cụ có thể cho đối thủ đi liền hai lượt. Pha ngắm có 20 giây. [Luật lượt](docs/rules/match-flow.md) | [DDTank 4.1 · Chọn lượt PvP](docs/design/gunny-reference-sources.md#ddtank-41-cho-skyline-duel) |
| **Góc, lực, gió và va chạm** | Góc và lực quyết định quỹ đạo cùng với gió. Sát thương giảm theo khoảng cách từ mục tiêu đến vụ nổ. [Luật quỹ đạo](docs/rules/ballistics.md) · [Phòng tập](docs/rules/practice.md) | [Gunny Java · Bảng lực HF48](docs/design/gunny-reference-sources.md#gunny-java-7922-cho-skyline-duel) · [Gunny 3.8 · Dữ liệu đạn](#đối-chiếu-với-gunny-38) |
| **Thể lực và di chuyển** | Mỗi lượt có `240 + floor(Nhanh / 30)` thể lực. Đi bộ, kỹ năng và đạo cụ dùng chung ngân sách. [Luật thể lực](docs/rules/health-and-skills.md#thể-lực) · [Luật di chuyển](docs/rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định) | [Căn cứ và thiết kế SD-12](docs/plan/sd-12-gunny-mechanics.md#gm-7--di-chuyển-tốn-thể-lực) |
| **Đạo cụ, Khiên và Băng** | +1/+2 tăng số lần bắn, x3 tỏa ba tia, Bay đổi vị trí, Băng khóa tối đa hai lượt, Hạt nhân nổ rộng ×1,75 và khoét hố 90 px. Khiên giảm một nửa sát thương nhận vào và tốn 85 thể lực. +30% và +50% cộng dồn. [Chi phí và tổ hợp](docs/rules/health-and-skills.md#đạo-cụ) | [Danh mục và đối chiếu SD-12](docs/plan/sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny) |
| **Nộ, Pow, sát thương và chí mạng** | Bắn, mất HP do đối thủ và chủ động bỏ lượt tích Nộ. Khi đầy, Nộ kích hoạt Pow của vũ khí. Công, Thủ và May mắn tác động lên sát thương. [Luật Nộ](docs/rules/health-and-skills.md#nộ) · [Máu và chí mạng](docs/rules/health-and-skills.md) | [DDTank 4.1 · Sát thương và chí mạng](docs/design/gunny-reference-sources.md#ddtank-41-cho-skyline-duel) · [Gunny Java · Bpow và hiệu ứng nổ](docs/design/gunny-reference-sources.md#gunny-java-7922-cho-skyline-duel) |
| **HP, kinh nghiệm, trang bị và cường hóa** | 1v1 local đọc HP theo cấp và trang bị. Cấu hình mặc định và bia tập dùng 1.000 HP. Phòng Công bằng đã có, mặc định bật. Túi, Xưởng và thưởng sau trận đã có. [Cấp và HP](docs/plan/sd-13-level-and-hp.md) · [Trang bị và Xưởng](docs/plan/sd-11-equipment.md) | [Hai Xưởng rèn và đá cấp 5](docs/design/gunny-reference-sources.md#cường-hóa-trang-bị) · [Bảng HP và kinh nghiệm DDTank](docs/plan/sd-13-level-and-hp.md#cơ-chế-gunny-ddtank) |
| **Địa hình phá được và PvP qua mạng** | Đạn khoét vật cản và cập nhật va chạm. Trong 1v1, hai sân ảnh không có sàn chung: hết mặt đỡ thì rơi khỏi sân và thua, hai bên cùng về 0 trong một vụ nổ thì hòa. Mặt nạ lưới và PvP qua mạng còn trong kế hoạch. [Luật rơi](docs/rules/match-flow.md#rơi-sau-vụ-nổ-sd-09) · [Địa hình SD-09](docs/plan/sd-09-terrain-interface.md) · [PvP SD-06](docs/plan/sd-06-room-pvp.md) | [Gunny Java · Hố nổ, đồng bộ phát bắn và nối lại](docs/design/gunny-reference-sources.md#gunny-java-7922-cho-skyline-duel) |

[Các cơ chế Gunny còn thiếu hoặc mới có một phần](docs/design/gunny-reference-sources.md#các-cơ-chế-trận-còn-thiếu).

## Trạng thái phát triển

Bản local đã có trận 1v1, phòng tập, trang bị và HUD. Model B áp dụng cho Phi công, Thuyền trưởng và Trinh sát; Tóc Nâu cúp, Vuốt xanh, Rối nâu, Mào Tù Trưởng và mũ NY đã tích hợp. NY thay Mũ Mây và giữ ID cũ; mũ Trinh sát, La bàn và Thuyền trưởng tạm ẩn để sửa vị trí đeo, vật phẩm cũ vẫn giữ trong hồ sơ. Pow Pháo đã chốt ba viên nhưng luật hiện tại chưa cập nhật. Còn kiểm render Băng/Lựu Đạn và chơi thử; xem [tiến độ và bàn giao](docs/STATUS.md) để biết chi tiết.

## Tiếp tục phát triển

- [Mục lục tài liệu](docs/README.md)
- [Tiến độ và tiêu chí nghiệm thu](docs/STATUS.md)
- [Bộ nhớ phiên và điểm tiếp tục](MEMORY.md)
- [Guide thiết kế sảnh, HUD, chibi và sân](docs/design/README.md)
- [Luật trận và ranh giới kỹ thuật](docs/rules/README.md)
- [Kế hoạch phòng tập và PvP](docs/plan/README.md)
- [Quy trình phát triển và đồng bộ](docs/workflow/README.md)
- [Chỉ dẫn làm việc trong repo](AGENTS.md)

Chạy kiểm thử luồng ngoài trận bằng `godot --headless --path . --script res://tests/ui_smoke_client.gd`, luồng trận bằng `tests/ui_smoke_battle.gd`, đường vẽ avatar bằng `tests/avatar_stage.gd`. [Sửa gì chạy test nào](docs/workflow/git-sync.md#chọn-test-theo-thay-đổi).

## Repo tham khảo Gunny

| Phiên bản | Nên tra khi cần | Mã nguồn |
| --- | --- | --- |
| **DDTank 4.1 PC** · C# và Flash/ActionScript | Lượt PvP, Delay, sát thương, chí mạng và Xưởng rèn PC | [`pnkl1999/DDTank41` · `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924) |
| **Gunny Java 7.9.22** · Java ME cho Nokia E72/E6 | Quỹ đạo, địa hình phá được, đồng bộ phát bắn, Bpow và rèn bằng đá cấp 1–5 | [`khang001108/gunny-online-main` · `65a65c7`](https://github.com/khang001108/gunny-online-main/tree/65a65c7c599a550249f15be5bfb136cac5163145) |
| **Gunny 3.8 PC** · Bộ RAR cục bộ | Dữ liệu theo phiên bản cho đạn, hiệu ứng, trang bị và bảng cường hóa | [Đường dẫn và gói cần mở](#đối-chiếu-với-gunny-38) |

| Chủ đề | Mở nhanh |
| --- | --- |
| Cường hóa, đá cấp 5, bùa và tụt cấp | [Đối chiếu hai Xưởng rèn](docs/design/gunny-reference-sources.md#cường-hóa-trang-bị) · [Thiết kế Xưởng Skyline Duel](docs/plan/sd-11-equipment.md#cường-hóa-hợp-thành-và-dung-luyện-cấp-15) |
| Lượt PvP, Delay và chí mạng | [Tệp và hàm phía DDTank 4.1](docs/design/gunny-reference-sources.md#ddtank-41-cho-skyline-duel) |
| Góc, lực, gió, địa hình, Bpow và phát bắn qua mạng | [Mã, tài liệu và ca kiểm thử phía Gunny Java](docs/design/gunny-reference-sources.md#gunny-java-7922-cho-skyline-duel) |
| Đọc bằng Codex hoặc Claude | [Đọc trên GitHub, clone đúng commit hoặc cấp quyền đọc repo private](docs/design/gunny-reference-sources.md#tra-hai-repo-bằng-codex-hoặc-claude) |

## Đối chiếu với Gunny 3.8

Khi có yêu cầu đối chiếu hai dự án, đọc hướng dẫn Gunny 3.8 ở `../GUNNY3.8/README.md`. Trên máy hiện tại, tệp nằm ở `/home/f1/Documents/dev/GUNNY3.8/README.md`. Hướng dẫn chỉ tới từng gói RAR và đường dẫn bên trong để có thể trích riêng nội dung cần đọc.

| Chủ đề | Skyline Duel | Bắt đầu tra ở Gunny 3.8 |
| --- | --- | --- |
| Sát thương, lượt, Delay và đạn | [Luật trận](docs/rules/README.md), `battle/match_rules.gd`, [SD-12](docs/plan/sd-12-gunny-mechanics.md) | `ServerNew.rar` → `ServerNew/road/ScriptsPVE/` cho hành vi PvE. `Request.rar` → `Request/BallList.xml` và `Request/TemplateAlllist.xml` cho thông số đạn và chỉ số. |
| Cấp, HP và trang bị | [SD-13](docs/plan/sd-13-level-and-hp.md), [SD-11](docs/plan/sd-11-equipment.md) | `Request.rar` → `Request/TemplateAlllist.xml` và `Request/ItemStrengthenList.xml` cho mẫu trang bị và dữ liệu cường hóa. Kiểm tra riêng bằng chứng cho công thức cấp và HP. |
| Nhân vật, HUD và hiệu ứng | [Thiết kế](docs/design/README.md), `ui/match_hud.gd`, `battle/arena.gd` | `Resource.rar` → `Resource/characterDefine.xml`, `Resource/image/equip/`, `Resource/image/bomb/` và `Resource/image/skilleffect/`. `Flash.rar` → `Flash/ui/` cho giao diện. |

Khi ghi kết quả, nêu hành vi tương ứng ở Skyline Duel, gói RAR và đường dẫn hoặc tên hàm phía Gunny 3.8. Phân biệt giá trị cấu hình, hành vi thấy trong mã và kết quả đo từ bản chạy. Công thức sát thương cuối và thứ tự lượt PvP của Gunny 3.8 hiện chưa được xác minh.
