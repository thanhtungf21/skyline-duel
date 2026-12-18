# SD-02 · SD-12 · Phòng chờ và HUD 1v1

Kế hoạch đề xuất ngày 2026-12-14. Mục tiêu của mốc chơi thử là để người chơi tự chuẩn bị một trận 1v1, biết ai sắp đi, đọc được gió và máu hai bên, rồi chỉnh phát tiếp theo từ kết quả vừa thấy. Phạm vi là hai màn đã có trên desktop, dùng chuột và bàn phím. Mạng, 2v2, thay đổi giá đạo cụ và cân bằng trận theo các hạng mục riêng. [Lộ trình](README.md#đã-chốt) · [Luật hiện hành](../rules/README.md) · [Màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành)

## Đối chiếu thiết kế

Dùng concept A 09/12 cho Phòng chờ, concept đối kháng SD-02 cho bố cục HUD, và mẫu SD-12 cho gió, lịch lượt, góc và bản đồ nhỏ. Mốc render là nhánh `feat/bong-bay-thuong`, HEAD `fb53a1a` cùng working tree lúc chụp. Bản render gồm 960×540 và 640×360, có luồng Khiêu chiến → Bến Mây → bắn → sang P2. Gió so sánh dùng trạng thái đặt bằng kịch bản để kiểm va chữ. Phần bóng thưởng SD-07 Q7 tích hợp sau lượt chụp đối chiếu, đã được đưa vào các ca hồi quy trong kế hoạch này. [Phòng chờ và bảng màu](../design/room-rework.md#đối-chiếu-concept-và-bản-chạy-2026-12-14) · [HUD và bảng màu](../design/hub-and-hud.md#đối-chiếu-concept-và-hud-đang-chạy-2026-12-14) · [Bóng thưởng Q7](../design/bong-bay-thuong-dao-cu.md#tích-hợp-2026-12-14)

| Vùng | Concept và bản đang chạy | Việc cần làm |
| --- | --- | --- |
| **Phòng · Ghế bên trái** | Cùng bố cục ba cột. Concept Trận đơn nhấn avatar chủ phòng bằng thẻ cao, Khiêu chiến có 2×2 ghế đội. Godot dùng thẻ đồng cỡ, có rig và icon vũ khí riêng. Nhãn “2v2 · hai người cùng máy” và “2/4 ghế” dễ làm người chơi hiểu sai sức chứa. | Ghi rõ 1v1 cùng máy. Phân biệt vai, đội, sẵn sàng và chỗ P2 có thể chuyển. Giữ vị trí ghế nhất quán khi đổi trạng thái. |
| **Phòng · Cấu hình giữa và nút chính** | Concept gom sân, thời gian và cặp luật chỉ số. Godot có năm sân hai hàng ở Khiêu chiến, sân ngẫu nhiên ở Trận đơn, luật đặt sát mép dưới. VS và đồng hồ tìm đã có. Chữ nhỏ lại ở 640×360 và tooltip Công bằng vẫn nhắc chọn vũ khí. | Gom các lựa chọn theo thứ tự đọc, hiện dấu đang chọn, cho thấy 20 giây là luật cố định. Viết rõ trạng thái tìm thử và lý do nút chính bị khóa. |
| **Phòng · Đạo cụ bên phải** | Concept có dropdown vũ khí, ba ô mang theo và giá. Luồng đã chốt chuyển vũ khí sang Túi trang bị, Phòng hiển thị món đang đeo. Godot giữ ba ô hỗ trợ nhưng ví, dự chi và mô tả dùng một lần bị dồn vào chữ nhỏ. | Đặt tên “Đạo cụ mang vào”. Tách ví và dự chi, phân biệt ô trống/đã chọn/khóa và bảo đảm dự chi khớp dữ liệu mua. |
| **HUD · Trên giữa** | Concept có P1 • 1v1 • P2, số lượt và đồng hồ tách khỏi gió. Mẫu SD-12 có gió lần trước và dải “Tiếp”. Godot có mũi tên, số lẻ và gió lần trước của cùng ghế, nhưng dòng “Hiệp trước” chồng đồng hồ. Hai chân dung rời thiếu HP cố định và chưa hiện dự báo. | Xếp gió, đồng hồ và trạng thái lượt thành các vùng riêng. Gắn dấu người đang chơi và HP vào hai ghế. Lấy lịch “Dự kiến tiếp” từ luật. |
| **HUD · Góc phải và sân** | Concept thấy cả hai người trên sân và minimap đơn giản. Camera của bản chạy chỉ thấy một phần sân. Minimap có thêm khung nhìn, đạn, vị trí va chạm và người đang đi, nhưng vùng vẽ chỉ khoảng 96×54 px tại 640×360. | Giữ minimap toàn sân. Phân biệt các dấu, ghi cách xem đối thủ và giữ HP đối thủ đọc được khi camera cuộn. |
| **HUD · Thanh điều khiển đáy và cột đạo cụ** | Concept có nút Giữ để bắn, số lực và mốc phát trước bằng chữ. Godot thu gọn nút vào thước, có kéo mặt số và góc cạnh nhân vật. HUD chỉ hiện số lực trong tooltip. Đạo cụ nằm trong cột phím tắt và nhóm hỗ trợ, biểu thị trạng thái bằng icon và độ mờ. | Đưa % lực và mốc phát trước lên vùng nhìn chính. Tách cách đọc món mua, Bay nội tại, buff đang bật và thưởng 0 thể lực. |
| **Chất liệu, màu và chữ** | Phòng giữ gỗ–giấy nhưng có mái sọc, gờ nổi và nhiều chip màu hơn concept. HUD giữ nền navy và màu đội nhưng dock kim loại dày, nhiều vạch thước. | Ưu tiên tương phản và phân cấp chữ ở cỡ 640 trước. Đồng bộ cách dùng màu đội, cảnh báo và trạng thái chọn giữa hai màn. Xử lý chất liệu sau khi đã chơi thử bố cục. |

Vị trí định hướng ở khung 960×540: Phòng giữ ghế x≈30–374, cấu hình x≈384–700, đạo cụ x≈710–932, nút chính ở dưới phải. HUD giữ minimap góc trên phải, gió và lượt ở giữa trên, thước góc/lực và tài nguyên sát đáy. Các tọa độ là mốc so ảnh. Tiêu chí đạt dựa trên độ đọc, vùng bấm và khoảng trống cho sân. [Concept Khiêu chiến](../../captures/2026-12-09/phong-cho-concept/kc-1-960.png) · [HUD concept](../../screenshots/sd-02/hud-doi-khang-p1-preview.png) · [HUD thực tế 640](../../screenshots/sd-02/doi-chieu-concept/luong-that/02-p1-dau-luot-640.png) · [Ca gió chồng đồng hồ](../../screenshots/sd-02/doi-chieu-concept/luong-that/06-gio-so-sanh-640.png)

**Lỗi dự chi đã tái hiện bằng Godot headless với hồ sơ tạm.** Vào Khiêu chiến, thêm một Băng cho P2, chuyển sang Trận đơn rồi bắt đầu. Phòng báo “Ví P1: 300 vàng · Trừ khi vào: 0”. Trận bắt đầu với P2 có một Băng và ví P1 giảm 50 vàng. Giá xem trước đếm theo chế độ, trong khi lúc mua và truyền vào trận nhận cả hai túi. Đây là ca bắt buộc của pha 1. [Màn Phòng chờ](../../ui/hub.gd)

## Thứ tự đề xuất

| Pha | Mã | Đầu ra có thể nghiệm thu riêng | Phụ thuộc |
| --- | --- | --- | --- |
| 1 | SD-02 · SD-07 | Phòng ghi đúng 1v1, đọc được cấu hình và tính đúng số vàng vào trận | Có thể bắt đầu độc lập |
| 2 | SD-02 | HUD đọc được gió, đồng hồ, HP hai ghế và lực khi đang thao tác | Có thể bắt đầu độc lập với pha 1 |
| 3 | SD-12 GM-1 | Hiện số lượt và dự báo Delay dựa trên MatchRules | Dùng vùng HUD đã chốt ở pha 2 |
| 4 | SD-12 GM-11 · SD-07 | Làm rõ minimap/camera và trạng thái đạo cụ trong trận | Sau pha 2. Kiểm cả trạng thái Q7 đã tích hợp |
| 5 | SD-02 | Hoàn thiện chữ, vân, viền và nút từ bộ hình đã duyệt | Sau khi chơi thử bố cục. Có thể dời khỏi mốc gameplay |
| 6 | SD-02 · SD-15 | Một thanh dock chung trên Sảnh, Phòng và các trang Túi, Cửa hàng, Xưởng, Nhân vật | Sau pha 5 (dock trong Phòng). Không cần hình mới |

Đề xuất đưa **pha 1–3** vào mốc chơi thử desktop kế tiếp. Pha 4 cải thiện khả năng quan sát trong trận sau khi luồng chính đã đọc được. Pha 5 chỉ bắt đầu khi có vấn đề mỹ thuật cụ thể được duyệt từ bản chơi thử. [Mốc chơi thử](README.md#mốc-chơi-thử)

## Pha 1 — Phòng chuẩn bị và dự chi

**Phạm vi.** `ui/hub.gd`, `ui/room_state.gd`, kiểu hiển thị của Phòng và dữ liệu chuyển sang Arena. Dùng cùng danh sách món hợp lệ của chế độ cho dự chi, thanh toán và truyền vào trận. Đề xuất giữ lựa chọn P2 khi người chơi quay lại Khiêu chiến trong cùng phiên Phòng. Khi ở Trận đơn, chỉ tính và truyền các món của P1. Phòng tập bỏ qua cả hai túi.

- [ ] **1.1 · Số người và trạng thái.** Khiêu chiến ghi “1v1 cùng máy”. Chờ P2 hiển thị “1/2 sẵn sàng”, sau khi P2 chuẩn bị hiển thị “2/2”. Chuyển vị trí P2 chỉ dịch người đang có. Khi một đội trống hoặc P2 chưa sẵn sàng, nút Bắt đầu khóa và lý do nằm cạnh nút.
- [ ] **1.2 · Cấu hình.** Trận đơn ghi sân ngẫu nhiên và hiện sân đã ghép ở bước đếm ngược. Khiêu chiến chọn được đủ năm sân, tên sân xem trước khớp sân thực tế. “20 giây/lượt” là nhãn chỉ đọc. Chỉ số thật/Công bằng có dấu chọn ngoài màu. Đổi sân hoặc chế độ chỉ số ở Khiêu chiến buộc P2 xác nhận lại và mở khóa túi P2. Tooltip Công bằng nói rõ dùng vũ khí đang đeo với chỉ số chuẩn.
- [ ] **1.3 · Vũ khí và ô mang.** P1 xem đúng vũ khí đã đeo, P2 dùng Sấm Sét. Tháo vũ khí P1 rồi mở Phòng, nút Bắt đầu bị khóa và dòng hướng dẫn chỉ cách trang bị trong Túi. Thử thêm, bỏ, lấp đủ 3 ô và bấm món thứ tư. Các ô trống, đã chọn, đầy và túi P2 đã khóa có phản hồi riêng. Số thứ tự ô, nếu dùng, được hiểu là vị trí trong túi.
- [ ] **1.4 · Dự chi và giao dịch.** Kiểm 0 món, hai món của P1 và một món mỗi bên. Lúc vào trận, chênh lệch ví đúng với số đã báo và số lượt dùng của mỗi ghế đúng với món hợp lệ. Ca hồi quy Khiêu chiến P2 thêm Băng → Trận đơn phải báo 0, trừ 0 và P2 có 0 lượt Băng mua. Chuyển lại Khiêu chiến kiểm món P2 xuất hiện lại nếu còn trong cùng phiên.
- [ ] **1.5 · Thiếu vàng và hủy.** Ví có đúng số tiền thì vào được và trừ đúng một lần. Thiếu vàng thì ở lại phòng, thấy thông báo và ví giữ nguyên. Hủy tìm hoặc hủy chuẩn bị giữa đếm ngược Khiêu chiến giữ nguyên ví. Đếm ngược Trận đơn đã tìm thấy giữ hành vi đã chốt. Kiểm lại Enter, Esc, P2 hủy chuẩn bị, túi P2 khóa, và Vào phòng tập.
- [ ] **Bằng chứng.** `room_state` và `ui_smoke` đạt. Chụp chờ P2, sẵn sàng, túi khóa, cấu hình có dự chi và lý do không vào được ở hai cỡ. Kèm bản ghi ví trước/sau và số lượt dùng P1/P2 của ca 1.4.

## Pha 2 — HUD đọc được khi ngắm và bắn

**Phạm vi.** `ui/match_hud.gd`, `ui/match_dock_art.gd`, và điểm đồng bộ dữ liệu ở `battle/arena.gd`. Dùng vạch HP gọn ở cụm hai ghế trên. Thể lực, Nộ và số HP chi tiết của ghế đang điều khiển vẫn nằm ở đáy.

- [ ] **2.1 · Gió và thời gian.** Kiểm gió trái, phải, lặng, số lẻ và gió lần trước của cùng ghế. Khi chưa có phát/lượt trước của ghế, vùng gió lần trước ẩn. Khi có, nhãn và các chữ số đồng hồ cách nhau ít nhất 6 px trên khung 960×540, tương đương 4 px tại 640×360. Kiểm 20, 19, 5 giây, hết giờ, tích lực và đạn bay. Số gấp có thể nhận ra từ số đếm và cách nhấn, đồng hồ vẫn tạm dừng khi tích lực theo luật.
- [ ] **2.2 · HP và nhận diện ghế.** P1/P2 luôn đọc được ở HUD, kể cả khi chỉ một người trong camera. Ghế đang đi có chữ hoặc viền phân biệt bên cạnh màu đội. Lấy HP và HP tối đa từ luật, thử một trận Công bằng và một trận Chỉ số thật có hai HP tối đa khác nhau. Bắn trúng, đổi lượt và chơi lại phải cập nhật đúng ghế. Cụm dưới đủ số HP hiện tại/tối đa của ghế đang chơi mà không cần rê chuột.
- [ ] **2.3 · Góc và lực.** Thấy góc và % lực hiện tại khi nhắm/tích lực. Mốc phát trước và mốc tự đặt phân biệt được bằng nét, nhãn hoặc hình. Nhắc giữ/thả nằm trong khu vực thước. Kiểm giữ Space/thả, dùng chuột tích lực, kéo mặt số, bấm hàng số đặt mốc, và chỉnh góc giữa các viên theo GM-14. Mở hướng dẫn khi tích phải hủy tích lực, Esc đóng hướng dẫn trước khi thoát trận.
- [ ] **2.4 · Cỡ ảnh và vùng tương tác.** Số gió, thời gian, HP, góc và % lực đọc ở cả 960×540 lẫn 640×360. Mốc đề xuất cho chữ quan trọng là 10 px thực tại ảnh 640×360. Chụp P1 và P2, một nền sáng và một nền tối, đạn bay và hộp hướng dẫn. Kiểm thước, Bỏ lượt, Hướng dẫn, Chơi lại và Về phòng còn bấm đúng vùng.
- [ ] **Bằng chứng.** `ui_smoke` đạt. Kèm ảnh trước/sau ca “Hiệp trước”, ảnh HP khi đối thủ ngoài camera và ảnh tích lực có hai loại mốc.

## Pha 3 — Số lượt, thứ tự lượt ẩn

**Phạm vi.** Hiện số lượt từ MatchRules trong vùng trên. Thứ tự lượt là phép tính ẩn như DDTank41 và Gunny: không dự báo ai đi tiếp, chỉ báo sau khi một ghế được thêm lượt. Đổi 2026-12-15 theo người dùng sau khi rà hai repo; hàng "Dự kiến tiếp" làm ở 3.1–3.2 bản cũ đã bỏ. [Đối chiếu](../design/so-sanh-co-che-tran-ddtank-gunny.md#so-với-skyline) · [Thiết kế](../design/hub-and-hud.md#số-lượt-và-thứ-tự-lượt-ẩn-sd-02-pha-3-2026-12-15)

- [ ] **3.1 · Số lượt.** Ô "Lượt x/30" dưới thẻ "Đến lượt" khớp `MatchRules.turn`, hiện trong pha ngắm kể cả khi tích lực, ẩn khi đạn bay, khi trận kết thúc và ở phòng tập. HUD không hiện ai đi tiếp.
- [ ] **3.2 · Báo thêm lượt.** Khi cùng một ghế ngắm hai lượt liền (đối thủ bị Băng hoặc Delay), băng "Đến lượt" ghi thêm "Được thêm một lượt". Lượt xen kẽ, băng mở trận và sau khi chơi lại không ghi. Dòng phản hồi không nhắc Delay.
- [ ] **3.3 · Khả năng đọc.** Ở 640×360 đọc được số lượt và dòng thêm lượt, nhận ra ai đang ngắm kể cả khi chân dung hai bên giống nhau. Ô số lượt không lấn vùng gió, đồng hồ, thông báo giữa sân hoặc minimap.
- [ ] **Bằng chứng.** `match_rules_items`, `ui_smoke` và `hud_turn_count` đạt. Ảnh hai cỡ cho mở trận, lượt cuối, thêm lượt do Delay, đối thủ bị Băng và đạn bay.

## Pha 4 — Minimap, camera và đạo cụ trong trận

**Phạm vi.** Hai nhóm có thể nghiệm thu riêng. Chỉnh hình dấu và gợi ý điều hướng trong nhóm bản đồ. Chỉnh thông tin nguồn, lượt dùng và trạng thái khóa trong nhóm đạo cụ. HUD đọc dữ liệu sẵn có của Arena và luật trận.

- [ ] **4.1 · Minimap.** Tên sân đọc được. Có gợi ý ngắn cho thao tác xem đối thủ. Chấm P1/P2, vòng lượt, khung camera, đạn, vòng điểm chạm và dấu bóng thưởng Q7 phân biệt bằng hình hoặc nét. Khi dấu gần nhau vẫn nhận ra người đang đi. Giữ lưới tính theo tầm nhìn hiện tại. Kiểm Cầu Vồng, Bến Mây và một sân ảnh PNG đã khoét địa hình, ở hai cỡ. *Làm 2026-12-15: Cầu Vồng và Bến Mây đã lưu trữ nên kiểm Đền Đỉnh Gió và Đoàn Tàu Mây, `tests/hud_minimap_marks.gd`, [ghi chú](../design/hub-and-hud.md#minimap-đọc-bằng-hình-sd-02-pha-41-2026-12-15). Chờ chơi thử đánh dấu.*
- [ ] **4.2 · Camera.** Click/kéo minimap và V xem vị trí khác trong pha ngắm, V quay về người đang đi. Khung minimap bám camera khi xem đối thủ, khi đạn bay và khi đổi lượt. Bật Giảm chuyển động thì dấu ghế và khung nhìn vẫn đọc được. *Làm 2026-12-15: cơ chế có từ SD-12; thêm nhãn "Đang xem… · V quay về", gợi ý minimap "V · quay về" và khung vàng khi nhìn chỗ khác, `tests/hud_camera_look.gd`, [ghi chú](../design/hub-and-hud.md#báo-đang-xem-chỗ-khác-sd-02-pha-42-2026-12-15). Chờ chơi thử đánh dấu.*
- [ ] **4.3 · Đạo cụ và buff.** Nhìn được món nào sẵn, đang bật hoặc bị khóa. Tooltip hoặc phản hồi gần ô nêu đúng lý do: thiếu thể lực, chưa mang, đã dùng hết, hồi Bay hoặc xung đột. Giữ phím hiện hành. Thử P1 mang Băng + Bay, P2 túi trống, chuyển lượt rồi dùng một lượt mua. Số Bay thể hiện được đâu là lượt mua và đâu là lượt nội tại đang sẵn hoặc đang hồi. Dải buff phản ánh chọn/bỏ, tích lực, loạt đạn và đổi lượt.
  - *Chốt 2026-12-15, chờ [SD-07 dùng là mất](sd-07-item-use-immediate.md) (`35e50c3` trên `fix/phan-hoi-choi-thu-20261214`) vào dev rồi merge dev vào nhánh 4.3:*
    - *Ba ô cạnh thanh máu là đúng ba ô túi chọn ở Phòng chờ, cùng thứ tự; không cố định Băng/Bay/Hạt nhân. Món trùng (2 Băng) là hai ô riêng, mỗi ô một lần. Ô trống hiện khung trống có chữ, không ẩn.*
    - *Ô phải nhận mọi món mua được. Danh mục sẽ thêm Ẩn thân, Hồi máu, Xuyên giáp… theo [SD-07 D3–D6](sd-07-items.md); 4.3 chỉ dựng khung ô chung, chưa thêm luật món mới.*
    - *Khiên rời khỏi dải túi, sang ô riêng cạnh nút Bay sẵn có (F) ở dock trái: hai kỹ năng nội tại không mua.*
    - *Bay mua là một ô túi riêng, không dính hồi chiêu của Bay sẵn có. Bay sẵn có tự hồi sau 2 lượt bắn; dùng Bay mua không làm Bay sẵn có hồi và ngược lại. Cần sửa `charges_left`/`fire` trong luật trận.*
    - *Giữ từ phương án A: bấm phím hoặc chuột vào ô khóa thì dòng phản hồi nêu lý do (dùng chung `_block_text`).*
  - *Đã làm 2026-12-15, chờ chơi thử: ô túi, Khiên cạnh Bay, Bay mua tách hồi chiêu, lý do khi bấm ô khóa. Test `hud_item_bag`. [Ghi chú](../design/hub-and-hud.md#túi-đạo-cụ-trong-trận-và-lý-do-khi-ô-bị-khóa-sd-02-pha-43-2026-12-15)*
- [ ] **4.4 · Hồi quy bóng thưởng.** Khi bóng tồn tại, dấu của nó phân biệt với P2 và dấu va chạm. Nhặt bóng cập nhật dấu và chỉ báo lượt dùng 0 thể lực đúng người sở hữu. Sau khi dùng hoặc chơi lại, chỉ báo được xóa theo Q7. Kiểm cả Phòng tập và trận tắt đạo cụ bằng kịch bản hiện có. *Làm 2026-12-15: dấu, nhặt, chủ sở hữu, Phòng tập, tắt đạo cụ giữ đúng. Sửa hai chỗ: ô thưởng bị món khác khóa không còn viền vàng; Chơi lại xóa dòng thưởng còn bay. `tests/hud_reward_balloon.gd`, [ghi chú](../design/hub-and-hud.md#hồi-quy-bóng-thưởng-trên-hud-mới-sd-02-pha-44-2026-12-15). Chờ chơi thử đánh dấu.*
- [ ] **Bằng chứng.** `ui_smoke`, `match_rules_items` đạt. Hai cỡ ảnh có ngắm, xem đối thủ, đạn bay, điểm va chạm, Q7 và trạng thái ô khóa. Đính kèm ít nhất một lượt sử dụng đạo cụ mua khi xem quay lại. *Làm 2026-12-15: hai ảnh ghép 960 và 640 đủ sáu cảnh, ảnh động 640 dùng Băng mua đến khi P2 bị đóng băng. `tools/captures/sd02_hud_pha4_bang_chung.gd`, [ghi chú](../design/hub-and-hud.md#bằng-chứng-pha-4-sd-02-2026-12-15). Chờ chơi thử đánh dấu.*

## Pha 5 — Hoàn thiện phong cách sau chơi thử

**Phạm vi.** Dùng kết quả chơi thử để chốt mục cần chỉnh trong bộ gỗ–giấy của Phòng và dock kim loại HUD. Ưu tiên chữ, khoảng trống, viền focus, trạng thái chọn và khóa. Mảnh khung, icon hoặc tranh mới dùng brief và hai cổng duyệt đã có. [Brief UI kit](../design/ui-kit-brief.md) · [Hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau)

**Đợt 1 (2026-12-15), làm trước khi có kết quả chơi thử theo yêu cầu người dùng, chỉ bằng code nên không qua 5.1–5.2.** Rà thang xám và so concept A cho hai loại phòng. Phòng: thẻ chủ phòng cao ở Trận đơn, avatar lớn hơn ở Khiêu chiến, nhãn "Chủ phòng"/"Đã chuẩn bị" có dấu vẽ, tên "Khách P1/P2", vũ khí thành huy hiệu 28 px, thanh Nhân vật · Túi · Cửa hàng · Xưởng mở đè lên Phòng, dấu tick cho mọi lựa chọn, Bắt đầu khóa có ổ khóa, ô túi đánh số, giá kèm đồng xu, sửa dòng ví mất màu. HUD: nền cho dòng phản hồi, ổ khóa lớn cho ô bị khóa. [Phòng](../design/room-rework.md#bố-cục-ghế-theo-concept-a-và-thanh-thao-tác-nhanh-sd-02-pha-5-2026-12-15) · [HUD](../design/hub-and-hud.md#dòng-phản-hồi-và-ô-khóa-đọc-được-trên-nền-sáng-sd-02-pha-5-2026-12-15). Chưa kiểm viền focus bằng bàn phím. Chờ chơi thử đánh dấu.

- [ ] **5.1 · Cổng A nếu có hình mới.** Trình concept đủ cơ chế, có trạng thái thường, đang chọn, sẵn sàng và khóa. So hai cỡ với bản hiện tại. Dừng chờ duyệt trước khi dựng ingame.
- [ ] **5.2 · Cổng B nếu có hình mới.** Đưa bản nháp Godot vào `captures/`. Rà chữ trên gỗ/giấy và nền sáng/tối, khoảng chữ, mép vát khi khung đổi cỡ, độ nét icon và trạng thái focus. Dừng chờ duyệt trước khi tích hợp asset.
- [ ] **5.3 · Kiểm bản tích hợp.** Bố cục, vùng bấm và cách diễn đạt trạng thái tiếp tục qua các ca pha 1–4. Nhận ra trạng thái chọn và khóa khi nhìn thang xám. Nếu thay cách dựng màn, dọn mã, test và kịch bản chụp đã bị thay, cập nhật bảng màn hiện hành. [Quy trình thay giao diện](../workflow/ui-refactor.md)

## Pha 6 — Thanh dock chung trên các trang

Viết ngày 2026-12-15. Mục tiêu là người chơi luôn có cùng một lối tắt Nhân vật · Túi · Cửa hàng · Xưởng ở đáy màn, dù đang ở Sảnh, Phòng hay đang mở một trang. Như vậy họ chuyển thẳng từ Cửa hàng sang Túi mà không phải đóng trang về Sảnh. Pha này chỉ sửa code và dùng lại ô dock cùng icon trong `art/ui/dock/`, nên không qua hai cổng duyệt. Nút Thư, Nhiệm vụ và Bạn bè không thêm vì các tính năng đó đang đóng băng. [Ưu tiên gameplay](README.md#đã-chốt)

**Đối chiếu DDTank41** (repo `7fcb552`, `Source Flash/src/`). DDTank41 chỉ có một `MainToolBar` ở góc phải dưới. Màn nào cần thanh này thì gọi `MainToolBar.Instance.show()` khi vào, `hide()` khi rời, và chỉ khóa bớt nút bên trong từng màn.

| Màn | DDTank41 | Skyline trên `dev` `ffe9224` | Việc |
| --- | --- | --- | --- |
| Sảnh | Hiện (`hall/HallStateView.as:262`) | Hiện, `PlayerMenu` có `dock_origin` (660, 464) | Giữ |
| Cửa hàng | Hiện, khóa nút Túi (`shop/ShopController.as:250`, `MainToolBar.setShopState`) | **Ẩn** dock và số dư (`player_menu.gd` `_show`, `full_screen`) | Hiện dock |
| Túi | Khung nổi trên màn đang mở, thanh vẫn còn | **Ẩn** dock | Hiện dock |
| Xưởng, Nhân vật | Xưởng khóa Túi (`setStoreEnableFalse`) | Hiện, ô của trang đang mở sáng | Giữ |
| Phòng chờ | Hiện (`room/view/states/BaseRoomState.as:48`). Khi đã Sẵn sàng hoặc phòng bắt đầu thì khóa Túi, Cửa hàng, Thư, Cài đặt, Quay lại (`setRoomStartState`, gọi ở `BaseRoomView.as:433`, `:616`). Hủy thì mở lại (`enableAll`) | Hiện từ pha 5 (`compact`, `dock_origin` (40, 444)), khóa khi đang tìm hoặc đếm vào trận | Giữ, ghi lý do khóa |
| Tải trận, trong trận | Ẩn (`roomLoading/RoomLoadingState.as:37`, `game/view/GameViewBase.as:149`) | Ẩn | Giữ |

**Phạm vi.** `ui/player_menu.gd` (đặt và ẩn hiện dock theo trang), `ui/equipment.gd` và `ui/shop_panel.gd` (chừa dải dưới cho dock), `ui/hub.gd` (khóa trong Phòng), `ui/lobby_hud.gd` (`dock_tile` khi thu nhỏ). Đã làm (commit `39b82da`, merge vào `dev` `a3390de`): Túi và Cửa hàng kết thúc ở y 482, dock giữ x và hạ xuống dải dưới ở tỉ lệ 0,85.

**Đã chốt (người dùng, 2026-12-15).**

1. **Cửa hàng không khóa ô Túi**, khác DDTank41. Bấm Túi thì Túi thay Cửa hàng theo `open_from_dock`. Cửa hàng đã có Phòng thử riêng nên không cần chặn.
2. **Phòng không khóa dock khi P2 đã Chuẩn bị**, vì các trang dock chỉ sửa hồ sơ P1 và không đổi cấu hình P2 đã xác nhận. Vẫn khóa khi đang tìm trận và đếm vào trận.
3. **Bấm lại ô của trang đang mở thì đóng trang đó**, giống bấm ×.

- [x] **6.1 · Một dock, một thứ tự.** Sảnh, Phòng và mọi trang mở từ hai màn đó đều có Nhân vật · Túi · Cửa hàng · Xưởng theo cùng thứ tự. Cài đặt chỉ có ở Sảnh. Trong một màn, dock không đổi x khi mở hay đóng trang. Ẩn khi tải trận và trong trận.
- [x] **6.2 · Không đè trang.** Ở Túi và Cửa hàng, dock nằm trong dải dưới trang, không chồng vùng bấm của trang (nút ×, ô đồ, nút Mua, Trang bị) ở 960×540 và 640×360. Số dư ở Túi và Cửa hàng vẫn đọc được trong trang.
- [x] **6.3 · Đang mở và chuyển trang.** Ô của trang trên cùng sáng. Bấm lại ô đó thì đóng trang như bấm ×. Bấm ô khác thì thay trang trên cùng theo `open_from_dock`, Nhân vật vẫn là đáy chồng. Ở Cửa hàng, ô Túi vẫn bấm được. Đóng trang cuối thì về đúng Sảnh hoặc Phòng như lúc mở. Phòng đọc lại vũ khí, ngoại hình, HP và ví.
- [x] **6.4 · Khóa có lý do.** Ô bị khóa nhận ra được khi xem thang xám (mờ và ổ khóa, không chỉ đổi màu). Rê chuột hoặc focus vào ô khóa thì hiện lý do, ví dụ "Đang tìm trận". Bấm ô khóa không mở trang và không bắt đầu trận. Ở Phòng, dock chỉ khóa khi đang tìm trận và đếm vào trận, P2 đã Chuẩn bị thì vẫn mở.
- [x] **6.5 · Đọc và bấm được ở 640×360.** Chú thích dưới icon không cắt chữ ở tỉ lệ 0,85. Vùng bấm mỗi ô tối thiểu 39×35 px ở 640×360, tương đương 70×62 × 0,85 ở 960×540.
- [x] **6.6 · Bàn phím.** Tab và mũi tên đi qua dock theo thứ tự trái sang phải, viền focus thấy được trên gỗ, giấy và nền tối. Enter mở trang của ô có focus. Esc đóng trang trên cùng, và Esc khi không có trang thì ra như trước (Phòng về Sảnh). Enter khi có trang mở không bấm nút chính của Phòng.
- [x] **6.7 · Kiểm thử và ảnh.** Mở rộng `tests/room_dock.gd`, thêm test cho dock trên từng trang của Sảnh: dock hiện, đúng thứ tự, không giao vùng bấm của trang, ô đang mở sáng, ô khóa không mở. Chạy `ui_smoke` và các test Phòng, Túi, Cửa hàng. Chụp bằng `tools/captures/sd02_dock_chung.gd` ở hai cỡ, ảnh nghiệm thu đưa vào `screenshots/sd-02/pha-6-dock-chung/`. Sửa mục "Thanh dock trên các trang" trong [HUD và Sảnh](../design/hub-and-hud.md) theo kết quả, gồm dòng Phòng chờ đã có dock từ pha 5.

**Kết quả (2026-12-15).** Đạt 6.1–6.7 bằng test và ảnh, chưa chơi thử. 6.1–6.2 ở `39b82da` (merge `a3390de`), 6.3–6.7 ở nhánh `sd-02/dock-pha-6`. `dock_pages` và `room_dock` đạt, thử tắt hai tính năng mới thì hai test báo lỗi. Mép trái dock giữ nguyên khi thu 0,85; các ô dịch vào trong. [Hành vi dock](../design/hub-and-hud.md#thanh-dock-trên-các-trang-đối-chiếu-ddtank41) · [Ảnh](../../screenshots/sd-02/pha-6-dock-chung/)

## Phản hồi chơi thử main 2026-12-18

Ghi nhận trên desktop, bản `main` tại `28b5e6a`. Trạng thái chờ làm bản fix. Khi bắt đầu sửa, đối chiếu màn hiện hành và các nhánh chưa merge.

| Mã | Phản hồi và tiêu chí nghiệm thu |
| --- | --- |
| SD-09 | **Đục quá yếu khi bắn trúng.** So sánh hố từ phát trúng nhân vật với phát chạm đất sát chân trên cùng sân và cùng vũ khí. Rà tâm và kích thước hố khi trúng nhân vật. Chốt độ đục sau khi kiểm độ sâu, bề rộng và khả năng mất điểm tựa. |
| SD-02 | **Thêm mốc 5 trên thanh lực.** Thêm vạch giữa mỗi cặp mốc cách nhau 10, ở 5, 15, 25… đến 95. Phân biệt được vạch chính và vạch giữa khi ngắm và tích lực. |
| SD-02 | **Hủy được thao tác Thoát hoặc Chơi lại.** Có xác nhận cho từng hành động. Nút Hủy và Esc khi hộp xác nhận đang mở trả về trận hiện tại. Kiểm cả nút HUD và phím tắt hiện hành. |
| SD-05 · SD-09 | **Nhân vật bò qua khoảng không.** Tái hiện trên mép hố và khe giữa hai nền. Khi mất điểm tựa, nhân vật bắt đầu rơi theo luật sân. Kiểm cả hai hướng trên nền dốc và nền liền. |
| SD-02 | **Thu cỡ chữ thể lực, góc và máu còn 75% cỡ hiện tại.** Kiểm cả ba nhãn còn đọc được ở hai cỡ render. |
| SD-02 | **Ô đạo cụ ngoài cùng bên trái đè nhẹ lên viền thanh lực trong HUD trận.** Giữ khoảng hở rõ giữa viền ô và viền thanh lực. Ba ô và thanh lực phải nhìn, đọc và thao tác được riêng ở cả hai cỡ render, với túi trống và túi đủ ba món. |
| SD-02 · SD-07 | **Thiếu nhãn phím tắt cho Khiên và ba ô đạo cụ.** Hiện phím trên từng ô, khớp thao tác thực tế. Kiểm ô có món, ô trống và ô khóa. |
| SD-02 | **Dải trạng thái trên giữa.** Thanh máu nằm gọn trong dải của từng nhân vật. Khung chân dung vuông, bo góc 5 px. Kiểm hai bên ở máu đầy và máu thấp, không lấn đồng hồ hay vùng gió. |
| SD-09 | **Chuẩn hóa độ phân giải và độ nét vật thể trên sân.** Ghi kích thước nguồn, mật độ pixel theo kích thước hiển thị và thiết lập lấy mẫu cho các lớp sân. Đối chiếu Đền Đỉnh Gió và Đoàn Tàu Mây ở hai cỡ render, kiểm độ nét khi camera di chuyển và khi hiện hố. |
| SD-02 | **Nút Thoát và Chơi lại gọn, dễ hiểu.** Dùng biểu tượng phân biệt rõ, có nhãn gợi ý. Giữ cả hai trong vùng điều khiển HUD, không chườm lên bản đồ. Kiểm nhận diện, bố cục và vùng bấm ở hai cỡ render. |

Khi nghiệm thu, kiểm HUD trong Godot ở 960×540 và 640×360. Chạy `tests/ui_smoke_battle.gd` cho thay đổi HUD và kiểm hồi quy luật trận cho ca đục, mất điểm tựa và rơi.

## Phiếu bàn giao mỗi pha

1. Đối chiếu với [bảng Màn hiện hành](../workflow/ui-refactor.md#màn-hiện-hành) và nhánh chưa merge trước khi sửa. Ghi nhánh, SHA, cấu hình trận và kịch bản của ảnh trước/sau. Ưu tiên dùng các kịch bản [Phòng chờ](../../tools/captures/sd02_phong_cho.gd), [camera/minimap](../../tools/captures/sd12_camera_minimap.gd), [thanh điều khiển](../../tools/captures/sd12_bottom_hud.gd) và [bóng thưởng](../../tools/captures/sd07_bong_bay_thuong.gd) theo pha.
2. Chạy bộ test đã ghi trong pha. Với thay đổi phòng, điều khiển hoặc HUD, dùng `godot --headless --path . --fixed-fps 60 --script res://tests/ui_smoke.gd` và render qua Xvfb. Lưu ảnh nháp dưới `captures/`. Đưa ảnh được chọn giữ vào kho theo [quy trình ảnh chụp](../workflow/screenshots.md).
3. Mỗi mục nghiệm thu ghi **Đạt / Chưa đạt / Chưa kiểm**, kèm ảnh, kết quả test hoặc số liệu. Ghi rõ trạng thái dựng bằng kịch bản và các bước thực hiện bằng chuột hoặc bàn phím.
4. Sau pha 1–3, cho người chơi desktop tự vào Phòng, chọn luật và đạo cụ, bắt đầu, đọc hướng gió, chỉnh phát thứ hai và nói ai dự kiến đi tiếp. Thu kết quả cùng mốc chơi thử 1–2 đang có. Tiêu chí trải nghiệm là người chơi hoàn thành các thao tác mà người quan sát không phải chỉ vị trí của các chỉ báo mới. Những chỗ chưa đọc được đưa về đúng pha để sửa. [Các câu hỏi chơi thử](README.md#mốc-chơi-thử)

Tình trạng hiện tại: đã có phân tích, ảnh chuẩn và ca tái hiện dự chi. Các ô nghiệm thu để trống cho đợt triển khai.
