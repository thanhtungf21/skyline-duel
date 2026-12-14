# Thanh công cụ, góc bắn, thanh lực, bản đồ nhỏ và gió: đối chiếu với Gunny

## SD-02 · Ảnh trận rừng do người dùng gửi ngày 2026-12-04

Ảnh đính kèm trong cuộc trao đổi HUD ngày 2026-12-04, kích thước hiển thị 1009×633. Nhận diện ảnh bằng nền rừng, đồng hồ đỏ số 1, hai nhân vật ở giữa sân và thanh **Ma pháp** ở đáy phải. Phiên bản client chưa được xác minh từ ảnh. Ảnh này khác `vng-gameplay.png` (ảnh nền trời xanh đã lưu ở lần đối chiếu trước). Cần lưu đúng tệp gốc vào sổ ảnh loại `chi-tiết` khi có đường dẫn đến bản tải xuống.

| Cụm trong ảnh | Cách đọc | Ánh xạ sang Skyline |
| --- | --- | --- |
| Giữa trên | Chân dung hai bên gió, gió hiệp trước ở dòng dưới. Số đếm lớn, PASS nằm ngay dưới. | Giữ gió, ghế và đồng hồ của trận. Đặt **Bỏ lượt** dưới đồng hồ, đi qua tín hiệu bỏ lượt hiện có. |
| Trái trên | Chân dung lớn, cấp, huy hiệu và dòng chat hệ thống. | Giữ thông tin ghế Skyline. Chừa vùng chat và huy hiệu chưa có. |
| Phải trên | Minimap với khung vùng nhìn, cột ô 1–8 chạy dọc sát mép. | Giữ minimap, điều khiển camera và cột đạo cụ thật. |
| Trái dưới và ngang đáy | Mặt số có kim ở đầu thước. Thước 0–100 có vạch chia đậm và phần tô lực. | Giữ kéo góc, phím chỉnh góc, đặt mốc, giữ/thả bắn. Viền góc ôm trong thanh đáy. |
| Phải dưới | Ô mang theo nằm trên chỉ số, thể lực và máu xếp tầng, POW chốt cạnh phải. | Giữ ô mang theo, HP, thể lực và Nộ Skyline. Vòng Nộ gọn trong dock. Chừa thanh Ma pháp và các ô phím chưa có. |
| Phản hồi thao tác | Ảnh không bắt được trạng thái hết thể lực. | Dùng chữ sáng, viền sẫm và bóng lệch xuống cho cảnh báo Skyline. Đây là quyết định của bản nháp. |

Bản duyệt dùng một bố cục ở 960×540 và 640×360, dựng bằng các control Skyline trên sân Cầu Vồng. Tiêu chí nghiệm thu: chữ Góc/Nộ nằm trong khung, chữ cảnh báo dễ đọc, Bỏ lượt hoạt động đúng pha ngắm và dùng chung luật với phím P.

Người dùng chốt cách làm ngày 2026-12-04: tự vẽ HUD bằng code của dự án, dùng ảnh trận rừng để tham chiếu bố cục và cách tạo tương phản. Bản thử từng dùng ảnh thước lực và nhãn gió trong thư mục tham chiếu; bản hiện tại thay toàn bộ các ảnh đó bằng nét vẽ, màu và chữ Godot. Thước dùng cùng trục 0–100 cho vạch chia, lực hiện tại, lực phát trước và mốc đặt. Mặt số và vòng Nộ nhô lên khỏi hàng thước có chủ ý, nằm trọn trong khung màn hình. Cảnh báo có viền và bóng chữ. Cụm Góc, Lực, Nộ, Bỏ lượt, minimap và đạo cụ dùng control và dữ liệu trận Skyline. Chat, Ma pháp và các ô chưa có chức năng được chừa trống. Chờ duyệt bản nháp trước khi áp dụng vào HUD chính.

### Chốt bố cục HUD nổi khối trong phiên 2026-12-04

- Giữ bố cục bản nháp. Tự vẽ bằng GDScript. Dùng chung nền kim loại sẫm, viền sáng phía trên và bóng phía dưới để mặt số Góc, Thể lực, Máu và Nộ đọc thành một cụm. Chữ và số nằm trong khung ở 960×540 và 640×360. Nộ có vòng tiến độ chìm và mặt nút nổi.
- Giữ thước lực 0–100 và vùng thao tác cũ. Thu nhỏ nhãn “Lực” và bo đầu thước. Đặt nút **Bay (F)** cạnh mặt số Góc.
- Giữ hình thức và vị trí cụm ba ô giữa thước và chỉ số. Sau khi dời Bay, mẫu để trống ô cũ và giữ nguyên Hạt nhân, Khiên. Ẩn hàng ba ô phía trên trong mẫu. Khi tích hợp, đối chiếu luồng phòng có đạo cụ mua kèm để người chơi vẫn truy cập được món đã mua.
- Giữ cảnh báo hết thể lực có bóng chữ và nút **Bỏ lượt** dưới đồng hồ.
- **Đồng hồ lượt chỉnh lại (2026-12-10, người dùng yêu cầu):** số giây 62 px (75% bản cũ 83 px), vàng `#ffd475` viền tối khi còn thời gian, đỏ `#ff4117` viền vàng từ 5 giây cuối; nút **Bỏ lượt** thành viên thuốc 88×26 màu dock (nền `DOCK_FILL`, viền `RAGE_COLOR`), cách số 4 px; cả cụm canh giữa x = 480 dưới ô gió, dòng phản hồi dời lên theo. Đồng hồ và nút đi cùng nhau như End Turn của Marvel Snap ([FAQ](https://marvelsnap.helpshift.com/hc/en/3-marvel-snap/faq/46-how-long-do-i-have-to-take-my-turn)). Hằng số `COUNTDOWN_*`, `PASS_RECT` ở `ui/match_hud.gd`; ảnh `captures/2026-12-10/buff/dong-ho-*`.

Đã tích hợp sau duyệt vào [HUD trận](../../ui/match_hud.gd). [Phần vẽ thanh đáy](../../ui/match_dock_art.gd) dùng các primitive Godot. Luồng phòng đưa số lần dùng Bay và Hạt nhân vào đúng nút của chúng. Băng mua kèm xuất hiện ở ô đầu cụm giữa trong lượt của ghế đã mua, với số lần dùng gộp theo loại. Ô trống khi ghế không mang Băng và sau khi chơi lại. Kịch bản [chụp HUD chính](../../tools/captures/sd02_hud_reference_preview.gd) render hai cỡ, trường hợp mua trùng Băng và cảnh báo hết thể lực.

Hai thanh Máu và Thể lực có vỏ kim loại vát bao quanh lòng tối. Đối chiếu ảnh Gunny, Thể lực dùng thanh xanh lá mảnh với vạch nhỏ, Máu dùng thanh đỏ dày hơn và chuyển sắc liền. Số nằm giữa lòng thanh với viền tối, nhãn chuyển sang ô nền sẫm ở đầu phải nhưng vẫn bên trong khung. Giữ vệt bắt sáng, bóng đáy và đầu bo đúng mốc chỉ số. Hình và chữ vẽ bằng GDScript.

Ngày 2026-12-03. Nguồn mã client: `realShinchoku/Gunny` → `Source Flash/src/game/view/` (DDTank 4.1, ActionScript). Nguồn thứ hai: `gunny-online-main` (Java ME) chỉ có logic trận (`client/src/Battle.java`) và `docs/MAP-SCALE.md`, không có mã vẽ HUD. Cả hai không có giấy phép: chỉ học bố cục và hành vi, không chép mã hay ảnh. Các giá trị là đọc từ mã, chưa đo từ bản chạy.

## Gunny làm thế nào

| Phần | Tệp nguồn | Hành vi đọc được |
| --- | --- | --- |
| Thanh lực | `EnergyView.as` | Dải sáng (`_lightStrip`) là lực hiện tại, dải xám (`_grayStrip`) giữ độ rộng phát trước (`_recordeWidth`). Lực chạy đi rồi dội ngược (`_dir * _forceSpeed`, trần `_maxForce`). Nhấn Space hoặc bấm vào thước để chốt. Thước có vạch chia (`rulingAsset`) và nút trượt. |
| Góc bắn | `ArrowView.as` | Mặt số tròn bán kính 55. Một hình quạt che vùng góc cho phép, từ `armMinAngle` đến `armMaxAngle` của vũ khí. Bay thì quạt đổi sang màu xanh 0–90°. Số góc là chữ gradient, có hiệu ứng nháy vàng khi đổi và biểu tượng khóa góc. |
| Gió | `VaneView.as`, `GameView.as` | Ở giữa mép trên. Tiêu đề đổi bên theo dấu gió, mũi tên lật theo hướng, số gió là ba ảnh chữ số do máy chủ gửi, gió 0 hiện chữ "0". Khối "gió lượt trước" (mũi tên và số) hiện từ lượt hai. Mũi tên lệch ngẫu nhiên khoảng ±3 px mỗi lần cập nhật để có cảm giác sống. |
| Thanh dưới | `ToolStripView.as`, `PowerStrip.as` | Nền một dải gồm máu, nộ (`DanderBar`, x = 120), thể lực (`PowerStrip`) có số, ánh chạy nhỏ khi chưa đầy và ánh quét khi đầy, tooltip hiện hiện tại/tối đa. Cạnh đó là nút biểu cảm, chat nhanh, trong suốt, chế độ lớp đạo cụ (từ cấp 16). |
| Bản đồ nhỏ | `SmallMapView.as`, `SmallPlayer.as`, `DragScreen.as` | Cao cố định 96 px, rộng tối đa 240 px, nền lưới lặp (`lineAsset`), địa hình là ảnh thật của bản đồ, viền xám 1 px. Khung vùng nhìn (`DragScreen`) có thể kéo để dời camera. Thanh tiêu đề phía trên ghi độ khó hoặc số ải. Người chơi là chấm tròn: bản thân có vòng xung nhịp, đang tấn công thì có tam giác nhấp nhô 4 px phía trên. |
| Số liệu từ `gunny-online-main` | `Battle.java`, `MAP-SCALE.md` | Dải góc theo vũ khí (`weaponMinAngle/MaxAngle`, ví dụ 0–90, 15–70, 20–75), lực 0–100, gió lưu theo phần mười với giới hạn ±30 (`rollWind`). Gió tác động khác nhau theo vũ khí (`windStep` chia 5–11). Bản đồ nhỏ và khung nhìn lấy kích thước từ `Battle.W/H`. |

## Hiện tại và khoảng cách

| Phần | Skyline Duel hiện tại (`ui/match_hud.gd`) | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Gió | Chỉ chữ "Gió ← sang trái · Mức 1" trong thẻ giữa trên (`_wind_text`) | Không có hình mũi tên hay thước, đọc phải đọc chữ. Không có gió lượt trước dù gió là yếu tố người chơi so sánh để chỉnh phát sau | Cao |
| Bản đồ nhỏ | 146×53, địa hình là các hình chữ nhật (`map_state.terrain`), chấm người, vòng điểm rơi, chấm đạn. Không có khung vùng nhìn | Hình địa hình thô. Chưa có dấu hiệu lượt tấn công. Khung vùng nhìn cần khi sân lớn như Cầu Vồng 1500×825 | Vừa |
| Góc bắn | Mặt số 63×54 với kim, nhãn độ, thanh trượt và nút ↑ ↓ | Mặt số không cho thấy dải góc cho phép (ở đây 15–80°). Người chơi phải thử mới biết giới hạn | Vừa |
| Thanh lực | Thanh 425×13, vạch chia 0–100, vạch phát trước ("Trước: 70%") | Đã khớp phần chính của Gunny (dải xám phát trước). Thiếu nhấn mạnh vùng gần tối đa | Thấp |
| Thanh thể lực, máu, nộ | Thẻ ba thanh ở góc phải dưới, có số | Thiếu ánh báo khi thể lực đầy. Đủ thông tin | Thấp |
| Biểu tượng đạo cụ | Đã gắn biểu tượng cho 7 món (hướng A) | — | Xong |

Vấn đề tiếp cận cần giữ khi đổi: hướng gió không chỉ dựa vào màu (cần mũi tên cộng chữ), chấm trên bản đồ nhỏ phân biệt người chơi bằng hình ngoài màu, chữ ≥ 12 px ở 640×360, vùng bấm của khung vùng nhìn ≥ 44 px nếu cho kéo, và tôn trọng giảm chuyển động với vòng xung nhịp và độ rung mũi tên.

## Ba phương án

**1. Gió trước, nhỏ gọn (khuyến nghị).**
Thêm khối gió trong thẻ giữa trên: mũi tên lật theo hướng, số mức lớn, "0" khi lặng, kèm ô "Trước" nhỏ với mũi tên và số của lượt trước. Giữ chữ hiện có làm nhãn đọc màn hình. Bỏ độ rung ngẫu nhiên nếu bật giảm chuyển động. Người chơi thấy hướng gió trong nháy mắt và so được với phát trước. Công sức nhỏ (chỉ `ui/match_hud.gd` và một hàm vẽ, cần thêm trường gió lượt trước vào `match_rules.gd` nếu chưa có). Rủi ro thấp.

**2. Gồm 1 và đổi mặt số góc, bản đồ nhỏ.**
Mặt số vẽ quạt dải góc cho phép của vũ khí. Bản đồ nhỏ thêm vòng xung nhịp cho người đang tới lượt, tam giác nhấp nhô khi đang bắn, đánh dấu điểm rơi phát trước. Công sức vừa. Rủi ro vừa: địa hình bản đồ nhỏ vẫn là hình chữ nhật cho đến khi có mặt nạ của SD-09.

**3. Gồm 2 và khung vùng nhìn kéo được, địa hình thật.**
Bản đồ nhỏ vẽ bóng địa hình từ mặt nạ va chạm, có khung vùng nhìn kéo để dời camera. Cần cho sân lớn như Cầu Vồng. Công sức lớn, phụ thuộc [SD-09](../plan/sd-09-terrain-interface.md) và camera cuộn. Rủi ro cao hơn.

**Khuyến nghị: 1 ngay, 2 sau khi chơi thử, 3 cùng sân Cầu Vồng.**

## Đã triển khai (phương án 2) và ảnh

Người dùng duyệt preview, yêu cầu thu nhỏ khối HUD trên và đổi dock lực, góc sang màu trung tính như Gunny. Đã làm trong commit `5d59c2f`: khối gió có chevron và ô "Trước" (`Rules.previous_wind`), quạt dải góc trên mặt số, vòng xung nhịp và tam giác ngắm trên bản đồ nhỏ, dock lực xám trung tính (phần chỉnh góc giữ xanh lá đậm như bản đầu), biểu tượng cho 7 đạo cụ, số chí mạng chữ vàng-cam trên nền gai đỏ.

- Preview đã duyệt: [hiện tại](../../screenshots/sd-12/hud-gunny-thiet-ke/10-hud-hien-tai-960.png) · [phương án 1](../../screenshots/sd-12/hud-gunny-thiet-ke/11-phuong-an-1-gio-960.png) · [phương án 2](../../screenshots/sd-12/hud-gunny-thiet-ke/12-phuong-an-2-goc-ban-do-960.png) · [chi tiết phóng to](../../screenshots/sd-12/hud-gunny-thiet-ke/13-chi-tiet-phong-to.png). Bản 640 cùng thư mục [hud-gunny-thiet-ke](../../screenshots/sd-12/hud-gunny-thiet-ke/).
- Ảnh bản đã làm (960 và 640): [chí mạng](../../screenshots/sd-12/hud-gunny-review/01-chi-mang-nen-gai-do-960.png) · [đầu trận](../../screenshots/sd-12/hud-gunny-review/02-dau-tran-960.png) · [tích lực, dock xám, góc xanh lá đậm](../../screenshots/sd-12/hud-gunny-review/03-tich-luc-dock-xam-960.png) · [gió lượt trước](../../screenshots/sd-12/hud-gunny-review/04-gio-luot-truoc-960.png).
- Kịch bản chụp: `tools/captures/sd12_hub_gameplay.gd`, `sd12_wind_previous.gd`, `sd12_hud_preview.gd`.
- Chưa làm: phương án 3 (địa hình thật và khung nhìn kéo được, chờ SD-09 và sân Cầu Vồng). Chưa đo tương phản bằng số, chưa xem kỹ chữ "Trước" cỡ 11 ở 640×360. `ui_smoke.gd` đang dừng ở dòng 59 từ trước thay đổi này (kiểm tra cả trên bản chưa sửa), nên HUD mới chưa có test tự động.

## Sân Cầu Vồng và thanh lực Gunny 4.1

Người dùng yêu cầu lấy sân Cầu Vồng 1021 làm sân thử, làm thanh lực theo client Gunny 4.1 và bỏ nút bắn to. Hai lựa chọn đã chốt: chuột hoặc chạm giữ ngay trên thanh lực để tích, và cho leo bậc tối đa 6 px để đi được trên vòm.

**Thanh lực.** Học từ `game/view/EnergyView.as` của `realShinchoku/Gunny`. Client đó dùng dải rộng 498 px với lực tối đa 2000. Phần sáng là lực đang tích, phần xám giữ độ dài phát trước khi sang lượt mới. Space giữ để tích và thả để bắn. Bấm chuột lên dải chỉ dời con trượt đánh dấu lực. Thanh lực đặt cạnh mặt số góc (`ArrowView`) và thanh máu, Nộ (`ToolStripView`). Bản Skyline Duel làm như sau:

- Dải rộng 530 px nằm giữa phần góc xanh lá đậm và ô HP, Thể lực, Nộ. Dải dùng một Control (`power_strip`) tự vẽ, không có nút bắn riêng.
- Giữ chuột hoặc chạm trên dải, hoặc giữ Space, để tích lực. Thả để bắn. Thước số phía trên nhận một cú bấm để đặt vạch lực màu xanh. Chuột phải lên thước xóa vạch. Vạch giữ nguyên qua các lượt như con trượt của Gunny.
- Phần xám là phát trước. Phần sáng chuyển dần sang cam từ 70% lực. Dòng chữ trên dải báo trạng thái ("Giữ để tích lực, thả để bắn", "Đang bay"). Hàng nhãn ghi "Trước N% · Vạch N%".
- Khi không đến lượt ngắm, dải mờ còn 60%, giống client Gunny đặt `alpha = 0.5`.

**Sân Cầu Vồng.** Chỉ học bố cục của 1021: một vòm cầu vồng trên dải mây xoắn, nền trời pastel. Không dùng ảnh, cá voi hay họa tiết gốc. Mọi thứ vẽ bằng code trong `battle/rainbow_art.gd` và shader `battle/rainbow.gdshader`.

- Địa hình là các cột rộng 4 px theo parabol, cao 270 ở đỉnh và 350 ở hai mép. Dải mây bất hoại ở y 420. Cách này giữ nguyên địa hình `Rect2` và cách khoét hố hiện có, nên không phải chờ mặt nạ SD-09. Hàm ở `battle/duel_map.gd` (`rainbow_terrain`, `rainbow_ground`).
- Va chạm vẫn theo cột 4 px, còn hình vẽ tính theo từng pixel. Shader tô vòm theo độ sâu dưới đường cong gốc: 6 dải 12 px chuyển màu mềm, vệt bóng sáng, viền đậm, vân cọ nhẹ, lòng vòm xanh sẫm. Viền vòm và mép hố được khử răng cưa.
- `match_rules.gd` giữ danh sách `craters` (tâm và bán kính mỗi phát đã khoét). Shader trừ từng hình tròn và vẽ mép cháy có môi sáng. Tối đa 128 hố. Quá số đó thì hố cũ nhất hiện lại, chấp nhận vì một trận hiếm khi tới mức này.
- Lớp vẽ từ sau ra trước: trời (shader có mặt trời, tia sáng, sương, đồi xa), mây xoắn và bóng bay, vòm, dải mây đỡ. Mây xoắn có một viền ngoài, bụng tối, đỉnh sáng và nét xoáy ốc. Mây đỡ không được cao quá 43 px dưới mặt vòm để khỏi che chỗ đứng.
- Sân được chọn mặc định trong phòng, đứng trước Bến Mây và Mái nhà hoàng hôn. Lý do trượt ghi "Chạm cầu vồng" hoặc "Chạm mây".
- Vòm phải nằm trên hàng nút di chuyển và kỹ năng (y 384). Bản đầu đặt đỉnh vòm ở y 386 theo tỉ lệ ảnh gốc, nên toàn bộ vòm bị HUD che. Bản vẽ lại nâng vòm thêm 20 px ở đỉnh và 30 px ở mép thay vì hạ hàng nút. Hàng nút không có chỗ hạ vì dock nằm ngay dưới (y 424).

**Kiểm tra.** `match_rules_items.gd` có thêm ca vị trí đứng trên vòm, leo lên và xuống dốc, bậc 6 px leo được còn bậc 8 px bị chặn. `ui_smoke.gd --fixed-fps 60` đạt, gồm cả bấm thước đặt vạch, giữ trên dải để tích và thả để bắn. Render 960×540 và 640×360 chụp bằng `tools/captures/sd12_rainbow_power.gd`. Ảnh duyệt: [phòng chọn sân](../../screenshots/sd-12/cau-vong-duyet/01-phong-chon-cau-vong-960.png) · [mở màn](../../screenshots/sd-12/cau-vong-duyet/02-cau-vong-mo-man-960.png) · [tích lực có vạch](../../screenshots/sd-12/cau-vong-duyet/03-tich-luc-co-vach-960.png) · [hố trên vòm](../../screenshots/sd-12/cau-vong-duyet/05-ho-tren-vom-960.png). Bản 640 cùng thư mục [cau-vong-duyet](../../screenshots/sd-12/cau-vong-duyet/).

**Kích thước hiện hành.** Sau GM-11, sân Skyline là 1440 × 810 và camera cuộn trong khung 960 × 540. Sân 1021 của Gunny đo được 1500 × 825. Skyline dùng vòm parabol đối xứng, cột va chạm và sàn mây riêng. [Dữ liệu sân Skyline](../../battle/duel_map.gd) · [Kích thước Gunny](../design/gunny-reference-sources.md#đối-chiếu-3-tia-gió-và-lực-bắn)

## Căn góc, lực và gió

- Góc hiện số độ nguyên. Một lần bấm chỉnh 1°, giữ 0,30 giây rồi mới bắt đầu lặp. Nhịp lặp do trận điều khiển để thao tác nhất quán giữa các bàn phím.
- Dựa trên thước lực Gunny 4.1, Skyline giữ dải sáng cho lực đang tích, dải xám và nét đứt kèm tam giác rỗng dưới thước cho phát trước, tam giác đỏ đặc phía trên kèm nét liền cho mục tiêu. Khi tích, chip % chạy theo đầu dải (SD-02 2.3). Thước có vạch ở từng 1%, vạch trung ở 5%, vạch dài và nhãn ở 10%. Cả điểm bấm, dải lực và ba dấu dùng chung trục ngang. Vạch mục tiêu đặt bằng bấm hoặc kéo và dùng làm mốc khi giữ–thả.
- Ô gió hiện mũi tên trên sân, mức 0–3 và chữ Thuận, Ngược hoặc Lặng. Dãy ô đi từ tâm theo hướng gió giúp đọc mức bằng hình. Nhãn Trước giữ mũi tên và số của lượt trước trong 1v1. Mức hiển thị lấy từ gia tốc ngang trong [luật đạn đạo](../rules/ballistics.md).

## SD-12 · Thước trong dải lực và ô gió theo Gunny 4.1

- **Thanh lực.** Đo asset Gunny 4.1 được dải màu 498×20 và thước 497×16. Quy đổi dải màu từ khung 1000×600 sang 960×540 cho phần tô 478×18 và chọn viền ngoài 486×25. Đặt cả vạch chia và số 0–100 bên trong dải. Vạch ngắn ở từng điểm, vạch trung ở 5 và vạch dài có số ở 10. Màu vàng cho lực đang tích, xám cho lực phát trước và xanh cho mốc đặt. Dùng chung trục ngang để đọc ba giá trị trên một thước. [Mã `EnergyView.as`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/EnergyView.as#L26-L108)
- **Gió.** Đặt số trong thân mũi tên lớn, lật trái hoặc phải theo hướng gió trên sân. GM-12 hiển thị một chữ số thập phân, riêng gió lặng dùng số `0`. Ô **Hiệp trước** nằm bên phải mũi tên, giữa mũi tên và chân dung P2, có hướng và số riêng, lấy từ lượt ngắm trước của cùng ghế (SD-02 2.1; trước đó dòng này nằm dưới mũi tên và đè số đồng hồ). [Luật gió](../rules/ballistics.md)
- **Bản tích hợp.** Đã render cả 960×540 và 640×360. Ảnh Godot local ở `captures/2026-12-03/sd12-hud-live/`. Đồ họa của Skyline Duel dùng cách bố trí theo tham chiếu 4.1.
- **Điều khiển đã triển khai.** Dải đổi chiều ở `100%`. Thả khi dải đi xuống thì bắn ở lực hiển thị. Về `0%` khi vẫn giữ thì mất lượt và lần nhả sau không sinh đạn. Giữ tích lực tạm dừng đồng hồ, hủy tích trong cùng lượt thì đồng hồ tiếp tục. [Luật trận](../rules/match-flow.md)

## Đối chiếu cụm góc, lực, máu và đạo cụ

Phạm vi rà SD-12 là chỉ ra vị trí và ý nghĩa của góc, lực bắn, thể lực, máu, Nộ và các nhóm đạo cụ trên ảnh tham khảo Gunny PC và render Skyline. Ảnh tham khảo cục bộ nằm ở `captures/2026-12-03/gunny41-hud-reference/vng-gameplay.png`. Phiên bản của ảnh chưa được xác minh. Hành vi buff được đối chiếu bằng mã DDTank41 tại `7fcb552`.

- **Gunny PC trong ảnh.** Mặt số góc ở trái dưới, thước lực 0–100 chạy ngang cạnh dưới, thanh Thể lực nằm trên thanh Máu ở phải dưới và POW ở sát mép phải. Các icon +2 và ×3 đã dùng nằm phía trên thước. Hàng ô đạo cụ mang theo nằm gần mặt số, phía trên phần đầu thước.
- **DDTank41.** Trong `Source Flash/src/game/view/GameViewBase.as`, `setCurrentPlayer()` cập nhật `SelfBuffBar` theo người đang lượt và `updatePlayerState()` đặt `PlayerStateContainer` nối bên phải thanh buff. `GameView.__playerUsingItem()` đưa đạo cụ vừa dùng vào trạng thái người đang lượt khi hợp lệ. [Cập nhật HUD](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/GameViewBase.as#L644-L713) · [Cập nhật đạo cụ](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/GameView.as#L1349-L1395)
- **Skyline Duel.** Từ trái sang phải ở đáy là mặt số góc, thước lực và cụm HP, Thể lực, Nộ. Cột **Hỗ trợ trận** dưới minimap có +1, +2, ×3, Băng và Bay. Hàng trên thước có +30%, +50%, Khiên và Nộ. Đạo cụ được đánh dấu ngay trên ô đang chọn. Render để đối chiếu ở `captures/2026-12-03/sd12-hud-live/03-tich-luc-co-vach-960.png`. [HUD hiện hành](../../ui/match_hud.gd)

## SD-12 · Tích hợp thanh điều khiển và dải buff

Tiêu chí nghiệm thu gồm bố cục đọc được ở 960×540 và 640×360, với góc, lực, máu, thể lực, Nộ và nút đạo cụ cùng ở đáy. Dải phía trên hiện đạo cụ đang chọn, Khiên và Nộ đã bật. Dải cập nhật khi bỏ món, đổi lượt hoặc chơi lại. Chuột, phím tắt, thước, trạng thái tắt đạo cụ và công cụ phòng tập đi qua luồng điều khiển hiện có.

Đã tích hợp trên nhánh SD-12. Mặt số nằm ở trái, hàng đạo cụ nằm trên thước lực ở giữa, HP và Thể lực nằm cạnh nút Nộ ở phải. Dải **Đang bật** hiện ngay khi chọn món, giữ dấu trong loạt đạn và nhường chỗ khi trống. Phòng tập chỉ hiện các món dùng được trong chế độ đó.

UI smoke và bộ kiểm thử luật trận đạt. Đã kiểm tra render Godot ở 960×540 và 640×360 cho 1v1, phòng tập và 1v1 tắt đạo cụ. Ảnh kiểm lưu trong `captures/2026-12-03/sd12-bottom-hud/`. [Kịch bản chụp](../../tools/captures/sd12_bottom_hud.gd)

## SD-12 · Preview HUD ít chữ

Tiêu chí duyệt gồm nhận ra góc, thước lực, máu, thể lực, Nộ và các ô đạo cụ ở 960×540 và 640×360. Các ô dùng biểu tượng và ký hiệu ngắn. Buff đang bật đọc được qua dải biểu tượng phía trên. Bản preview chỉ dùng để duyệt bố cục.

Ảnh preview đã render trên sân Cầu Vồng ở hai trạng thái ngắm và tích lực. Dải đáy dùng mặt số bán cung, thước 0–100 và cặp thanh tim, tia sét cho máu và thể lực. Hai hàng ô phía trên dùng ký hiệu cho đạo cụ và buff. Ảnh và kịch bản nháp nằm trong `captures/2026-12-03/sd12-hud-minimal-duyet/`. Chờ duyệt.

Bản bo cong dùng viền sáng và bóng nhẹ cho thanh đáy, cụm nút đạo cụ cùng dải buff. Thanh lực, máu và thể lực có đầu tròn với lớp sáng nhẹ, màu hổ phách báo món đang bật. Đã xem render ngắm và tích lực ở 960×540 và 640×360 trong `captures/2026-12-03/sd12-hud-bo-cong-duyet/`. Bản này chờ duyệt trước khi tích hợp.

Bản sắp xếp mới tăng cỡ mặt số Góc và nút Nộ. Bay nằm ngay cạnh hai nút chỉnh góc. Ba ô đạo cụ mua kèm nằm cạnh cụm máu và thể lực, ngay dưới dải buff ở phải. Hai nút bò được bỏ khỏi bố cục. Biểu tượng trong ô mua kèm đầu tiên chỉ minh họa vị trí. Đã xem hai trạng thái ở 960×540 và 640×360 trong `captures/2026-12-03/sd12-hud-sap-xep-duyet/`.

Bản cột dọc bỏ hai mũi tên trên mặt số Góc. Dưới minimap lần lượt là +2, ×3, +1, +50%, +30%, Băng và Khiên. Bay nằm cạnh mặt số. Ba ô mua kèm và dải báo buff đang bật vẫn nằm cạnh cụm máu. Ảnh ngắm và tích lực ở 960×540 và 640×360 nằm trong `captures/2026-12-03/sd12-hud-doc-duyet/`.

Tiêu chí tích hợp bản đã duyệt gồm điều khiển góc bằng phím và bằng mặt số, di chuyển bằng phím, cột đạo cụ giữ đúng phím tắt và trạng thái khóa, thước giữ thao tác đặt mốc và tích lực. Phòng tập giữ công cụ riêng. Ô đạo cụ mua kèm phản ánh tính năng GM-8c khi có dữ liệu.

## SD-12 · HUD bo cong đã tích hợp

Đã tích hợp cột đạo cụ dưới minimap, mặt số góc có thể kéo, nút Bay bên cạnh và dải buff phía phải. Bố cục dùng biểu tượng, số và tooltip. Ba ô mua kèm hiện trống chờ luồng chọn và mang vật phẩm GM-8c. Di chuyển dùng phím trái, phải.

UI smoke kiểm tra thứ tự cột, nút Bay mở góc 0–90°, bấm và kéo mặt số, các trạng thái buff và thao tác thước lực. Kiểm thử luật trận cũng đạt. Đã xem render 1v1, phòng tập và trận tắt đạo cụ ở 960×540 và 640×360 trong `captures/2026-12-03/sd12-hud-doc-live/`. [Kịch bản chụp](../../tools/captures/sd12_bottom_hud.gd)

### SD-07 · Phím tắt dọc và buff trên thước lực

HUD xếp 1–9 từ trên xuống theo thứ tự +2, ×3, +1, +50%, +40%, +30%, +20%, +10%, Băng. Bay (F), Hạt nhân và Khiên có nhóm riêng cạnh ô mua kèm. Dải **Đang bật** canh trái ngay trên thước lực, hiện trong lúc ngắm, tích lực và đạn bay khi có buff. Phòng tập hoặc trận tắt đạo cụ chỉ hiện ô hợp lệ với số phím gốc.

Đối chiếu DDTank41 tại `7fcb55290e4c7aabd6887d3c1ccd2621b5080924`. `Source Flash/src/game/view/GameViewBase.as` cập nhật `SelfBuffBar` trong `setCurrentPlayer()` và nối dải đạo cụ tại `updatePlayerState()`. `Source Flash/src/game/view/GameView.as` thêm trạng thái đạo cụ trong `__playerUsingItem()`. Skyline dùng bố cục dải buff trên thước lực với icon và màu hiện có. [GameViewBase.as](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/GameViewBase.as#L644-L713) · [GameView.as](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Source%20Flash/src/game/view/GameView.as#L1349-L1395)

## Việc còn mở

- Chưa đọc `ArrowBg.as` và `ArrowSub.as` để biết đúng chuẩn màu quạt góc.
- `gunny-online-main` không có mã vẽ HUD: mọi số liệu HUD của nó chỉ lấy được qua logic trận.
- `GunnyII/BaseGunnyII` là mã máy chủ, không có HUD. Nếu "hai repo" của bạn là cặp khác, nói để tôi đối chiếu lại.
