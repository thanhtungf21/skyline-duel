# Thanh công cụ, góc bắn, thanh lực, bản đồ nhỏ và gió: đối chiếu với Gunny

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

## Việc còn mở

- Chưa đọc `ArrowBg.as` và `ArrowSub.as` để biết đúng chuẩn màu quạt góc.
- `gunny-online-main` không có mã vẽ HUD: mọi số liệu HUD của nó chỉ lấy được qua logic trận.
- `GunnyII/BaseGunnyII` là mã máy chủ, không có HUD. Nếu "hai repo" của bạn là cặp khác, nói để tôi đối chiếu lại.
