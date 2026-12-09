# Sảnh, danh sách phòng và phòng chờ DDTank 4.1 so với Skyline Duel

Đối chiếu ngày 2026-12-04 theo skill `ui-flow` (loại REVIEW, chưa sửa code). Nguồn chính là mã client Flash của [DDTank41 tại `7fcb552`](https://github.com/pnkl1999/DDTank41/tree/7fcb55290e4c7aabd6887d3c1ccd2621b5080924), đọc trong `Source Flash/src/`. Chưa chạy client Flash nên phần hình nằm trong SWF chưa được xem. Ảnh Skyline lúc đối chiếu chụp bằng Xvfb ở 960×540, là ảnh tạm và đã dọn.

## Người dùng và hành động chính

- **Sảnh** ([`ui/lobby.gd`](../../ui/lobby.gd)): người chơi vừa mở game hoặc vừa rời trận. Hành động chính là vào Đấu 1v1. Hành động phụ là Phòng tập, Túi, Cửa hàng, Xưởng.
- **Phòng** ([`ui/hub.gd`](../../ui/hub.gd)) lúc đối chiếu: hai người ngồi chung máy chọn sân, luật chỉ số, vũ khí và đạo cụ rồi bấm Bắt đầu. Đã làm lại theo [rework phòng chờ](room-rework.md). Phòng mạng, danh sách phòng và tìm trận thuộc [SD-06](../plan/sd-06-room-pvp.md).

## DDTank 4.1 làm thế nào

### Sảnh

| Điểm | Cách làm | Mã |
| --- | --- | --- |
| Điểm đến | 12 công trình vẽ trong một cảnh: Phòng đấu, Cửa hàng, Tiệm rèn, Hội, Phó bản, Nhà thờ, Xếp hạng, Suối nước nóng, Đấu giá, Học viện, Dân sự, Phòng thí nghiệm chiến đấu. Phòng đấu mở danh sách phòng, không có nút đấu nhanh ở sảnh. | `hall/HallStateView.as:203-204`, `:935-1097` |
| Mở theo cấp | Công trình chưa đủ cấp bị tắt chuột và ẩn nhãn tên. Bấm công trình đang khóa theo bước hướng dẫn thì hiện khung xem trước có tên. Thông báo "đạt cấp {0} rồi quay lại". | `HallStateView.as:569-597`, `trainer/controller/WeakGuildManager.as:211-254` |
| Vừa mở khóa | Hoạt ảnh mở, âm thanh, thông báo "đã khởi động chức năng {0}", sau đó công trình nhấp nháy và có mũi tên tới lần bấm đầu. | `HallStateView.as:1331-1501` |
| Rê chuột | Cả cảnh chuyển sang khung làm sáng công trình đó, rời chuột thì trở lại. Mỗi lần bấm có âm thanh. | `HallStateView.as:938`, `:1099-1147` |
| Thanh dưới | Nạp, Cửa hàng, Túi, Thư, Nhiệm vụ, Bạn bè, Cài đặt, Kênh, Quay lại. Thư, Nhiệm vụ, Túi phát sáng lặp khi có việc mới và tắt khi bấm. | `ddt/view/MainToolBar.as:113-155`, `:321-349` |
| Cột biểu tượng sự kiện | Hai nhóm thu gọn được, mỗi nhóm có huy hiệu đỏ đếm số mục bên trong. Sự kiện chưa mở hiện mờ 60% kèm đếm ngược. | `hallIcon/view/HallIcon.as:101-155`, `HallIconPanel.as:240-400` |

### Danh sách phòng PvP

| Điểm | Cách làm | Mã |
| --- | --- | --- |
| Hàng phòng | Mã phòng, tên, biểu tượng chế độ, số người `x/y`, ổ khóa nếu có mật khẩu. Phòng đang đánh có nền khác nhưng vẫn bấm được. Hàng không hiện sân. | `roomList/pvpRoomList/RoomListItemView.as:38-74` |
| Nút | Tạo phòng (tên gợi ý sẵn, mật khẩu tùy chọn), Tham gia nhanh, Tìm theo mã phòng. Bấm một phòng thì khóa các lần bấm tiếp theo tới khi danh sách làm mới. | `RoomListBGView.as:393-457`, `RoomListCreateRoomView.as:87-198`, `LookupRoomFrame.as` |
| Phòng khóa | Hộp mật khẩu: Enter để gửi, nút gửi tắt khi ô trống. | `RoomListController.as:206-220`, `PassInputFrame.as:44-136` |
| Cột bên | Nhân vật của mình, rồi danh sách người trong sảnh. Bấm tên để Thách đấu. | `RoomListPlayerListView.as:77-278` |
| Trạng thái rỗng | Không có, danh sách chỉ trống trơn. | `RoomListModel.as:53-58` |

### Phòng chờ và tìm trận

| Điểm | Cách làm | Mã |
| --- | --- | --- |
| Ghế | Lưới 2×2, mỗi ghế có nhân vật cầm súng, cấp, tên, biểu tượng Chủ phòng và Sẵn sàng, bong bóng chat, tín hiệu mạng. Chủ phòng mở/đóng ghế trống, đuổi người. | `room/view/RoomPlayerItem.as:140-767` |
| Chế độ | Chủ phòng chọn Tự do hoặc Hội. Hội xám khi chưa đủ điều kiện. Không chọn sân trong PvP. | `bigMapInfoPanel/MatchRoomBigMapInfoPanel.as:221-250`, `room/model/RoomInfo.as:421-462` |
| Đạo cụ trong phòng | Hàng trên 3 ô đang mang (túi chiến đấu). Lưới dưới là đạo cụ bán bằng Vàng. Bấm món trong lưới để mua vào ô trống: đầy 3 ô thì báo "túi đầy", thiếu Vàng thì hỏi mở mua nhanh. Bấm ô đang mang để bán lại, không hỏi xác nhận. | `room/view/RoomRightPropView.as:33-183`, `room/view/RoomPropCell.as:94-126` |
| Bắt đầu | Chủ phòng thấy Bắt đầu, nút xám và đứng yên tới khi mọi người Sẵn sàng. Khách thấy Sẵn sàng rồi Hủy. Thiếu vũ khí thì báo khi bấm. | `room/view/roomView/BaseRoomView.as:125-153`, `:508-559` |
| Tìm trận | Bảng chế độ đổi thành hình "đang ghép" và đồng hồ giây. Đồng hồ chỉ hiện phần giây (`count % 60`). Sau 20 giây khách mới được rời. Chế độ Hội sau 60 giây gợi ý chuyển sang ghép cả hai kiểu. Thanh công cụ bị khóa trong lúc ghép. | `MatchRoomBigMapInfoPanel.as:132-171`, `MatchRoomView.as:194-276`, `BaseRoomView.as:431-437` |
| Vào trận | Màn tải: hình đối đầu, sân, mẹo ngẫu nhiên, đếm ngược 64 giây. Quá giờ thì trả về danh sách phòng. | `roomLoading/view/RoomLoadingView.as:120-135`, `:360-367` |

**Điểm không nên chép:** nút Bắt đầu xám không ghi lý do, đồng hồ ghép mất phần phút, bán lại đạo cụ không xác nhận, lỗi chỉ hiện bằng thông báo thoáng qua, danh sách rỗng không có chữ, phòng đang đánh xếp đầu và vẫn bấm được.

## Tham khảo ngoài Gunny

| Nguồn | Pattern | Áp cho Skyline |
| --- | --- | --- |
| [Brawl Stars · màn hình chính](https://samurai-gamers.com/brawl-stars/main-menu-guide/) · [Phê bình thiết kế](https://ixd.prattsi.org/2025/02/design-critique-brawl-stars/) | Một nút Chơi lớn màu vàng, chế độ chọn ở ô riêng cạnh nút. Phòng bạn bè là lối phụ. | Sảnh đã theo hướng này: Đấu 1v1 vàng, lớn nhất. Giữ. |
| [Đề xuất hủy hàng chờ (GitHub)](https://www.github.com/BAA-Studios/MOOgiwara/issues/72) | Nút Hủy nằm ngay trong nút đang tìm, cho hủy phía máy khách trước khi gửi yêu cầu. | Áp cho trạng thái Tìm trận ở SD-06. |
| [Góp ý hàng chờ EA](https://forums.ea.com/discussions/fc-27-feedback-en/the-grounds-ui-feedback-make-the-matchmaking-queue-ui-smaller/13824423) | Khung hàng chờ nhỏ, không che giữa màn hình khi chờ lâu. | Trạng thái ghép thu vào dải nút Bắt đầu, phần còn lại của phòng vẫn xem được. |
| [Giải trí khi chờ ghép trận (Game Developer)](https://gamedeveloper.com/design/entertaining-players-while-waiting-for-matchmaking) | Cho người chơi việc nhẹ trong lúc chờ và cam kết trận sẽ bắt đầu khi hết giờ. | Cho đổi vũ khí, đạo cụ trong lúc chờ. Có giới hạn chờ và thông báo kết quả rõ. |

Không tìm được hướng dẫn chính thức về phòng chờ và mua đạo cụ của Gunny Mobi. Phần đó dựa vào mã DDTank 4.1.

## Khoảng cách

| Hiện tại ở Skyline | DDTank 4.1 hoặc tham khảo | Khoảng cách | Mức |
| --- | --- | --- | --- |
| Hàng trên phòng có ba nút cùng kiểu: **Công bằng**, **Đấu 1v1**, **Phòng tập**. Công bằng là công tắc luật, hai nút sau là tab chế độ. Khi bật, cả ba cùng màu xanh. Bấm Công bằng đổi chữ thành "Chỉ số thật", người chơi khó biết đang ở trạng thái nào. | Chế độ và tùy chọn nằm ở hai vùng riêng. Lựa chọn đang bật có hình riêng. | Người chơi nhầm công tắc luật với tab chế độ. Nhãn nút vừa là trạng thái vừa là hành động. | Cao |
| Năm ô đạo cụ (+1, +2, ×3, Băng, Bay) trông như nút nhưng không bấm được. Chỉ có công tắc Bật/Tắt chung. | Ba ô mang vào trận, lưới mua bên dưới, bấm để thêm hoặc gỡ. | Nhìn như chọn được nhưng không phản hồi. Chưa có luồng mang 3 món của GM-8c. | Cao (hiểu sai), luồng mang món chờ GM-8c |
| Ô vũ khí xám khi Công bằng, chữ "Pháo" khoảng 3,2:1 trên nền. Lý do chỉ nằm trong tooltip. | Chặn có lý do qua thông báo. | Người chơi không biết vì sao không đổi được vũ khí. | Vừa |
| Bấm Bắt đầu chuyển thẳng sang sân. | Màn đối đầu có nhân vật, sân, mẹo. | Thiếu nhịp chuyển, mất cơ hội nhắc mẹo và cho hai người thấy ai đánh với ai. | Vừa |
| Sảnh không đánh dấu việc mới. Thẻ thưởng sau trận cho Vàng và mảnh kính nhưng Túi không có dấu "mới". | Túi, Thư, Nhiệm vụ phát sáng tới khi bấm. Huy hiệu đếm. | Người chơi không thấy chỗ cần mở sau khi nhận thưởng. | Vừa |
| Sảnh chỉ có hai lối vào và bốn nút thanh dưới. Không thấy các khu sẽ mở. | Khu chưa mở ẩn nhãn, bấm cho xem trước và ghi cấp cần đạt. Vừa mở thì có hiệu ứng và mũi tên. | Chưa có mục tiêu cấp để người chơi hướng tới. Bản trước có ô "Sắp có" nhưng đã bỏ. | Thấp tới khi có tính năng mới |
| Chưa có danh sách phòng, tìm trận, Sẵn sàng. | Xem hai bảng trên. | Thuộc SD-06. Nên chốt bố cục trước khi viết mã mạng. | Thấp lúc này |
| Phòng chọn được sân, có ảnh xem trước và mẹo sân. | PvP không chọn sân, hàng phòng không hiện sân. | Skyline đang hơn. Khi có danh sách phòng, hàng phòng nên hiện sân. | — |

Tương phản đo được ở phòng: chữ phụ `#c8dce4` trên nền ghế `#224356` 7,4:1; chữ trên nút xanh đã chọn 5,0:1; chữ trên nút vàng 8,4:1; viền ô `#637c86` trên nền navy 3,2:1. Các cặp này đạt mức tối thiểu. Chữ phụ 12–13 px ở 640×360 vẫn là điểm yếu đã ghi ở SD-05.

## Phương án

| Phương án | Người chơi thấy gì | Công sức | Rủi ro |
| --- | --- | --- | --- |
| **A · Gọn phòng 1v1** | Hàng trên chỉ còn tab Đấu 1v1/Phòng tập. Luật chỉ số thành nút hai nấc "Công bằng / Chỉ số thật" cạnh khu Người chơi. Ô vũ khí khi Công bằng ghi "Pháo · Công bằng". Năm ô đạo cụ thành dải biểu tượng không viền nút, mờ đi khi tắt. Bấm Bắt đầu hiện màn đối đầu khoảng 1 giây (P1, P2, sân, một mẹo), bấm phím bất kỳ để bỏ qua, tắt hiệu ứng khi giảm chuyển động. | Khoảng 1 phiên, chỉ `ui/hub.gd` và ảnh chụp, thêm ca vào `tests/ui_smoke.gd`. | Thấp. Không đụng luật. |
| **B · A + khung Mang vào trận** | Mỗi ghế có 3 ô mang theo. Lưới món bên dưới, bấm để thêm, bấm ô để gỡ. Đầy thì báo ngay tại khung. Bản local miễn phí, bản sau trừ Vàng. | Lớn. Cần chốt GM-8c (món nào, theo ghế hay chung, có thay Bật/Tắt không) và sửa luật cùng HUD. | Vừa. Đổi luật trận và cân bằng. |
| **C · A + preview SD-06** | Chưa đổi gì trong game. Có ảnh preview cho Danh sách phòng (Tạo phòng, Vào bằng mã, Tham gia nhanh; hàng phòng có sân, `1/2`, khóa, Đang đánh xếp cuối và không bấm được) và trạng thái Tìm trận (đồng hồ phút:giây, Hủy luôn dùng được, khung nhỏ trong dải nút). | Vừa, chỉ dựng ảnh và cập nhật kế hoạch SD-06. | Thấp. Có thể phải chỉnh khi làm mạng. |

**Khuyến nghị:** làm A trước vì sửa hai lỗi dễ hiểu sai mà không đụng luật. Sau đó làm B khi chốt GM-8c, hoặc C khi bắt đầu SD-06. Dấu "mới" trên Túi có thể đi cùng A nếu hồ sơ đã ghi được món mới nhận.

## Đã làm phương án A (2026-12-04)

Người dùng chọn A. Bản này đã bị thay ngày 2026-12-09 bởi [rework phòng chờ](room-rework.md#đã-làm-2026-12-09): dải đạo cụ và thẻ đối đầu toàn màn không còn; xem bản cũ qua lịch sử Git (commit `7f6d25f`).

| Tiêu chí nghiệm thu | Kết quả |
| --- | --- |
| Hàng trên chỉ chứa tab chế độ. Luật chỉ số là hai nút cùng nhóm, đúng một nút sáng, đổi luật không đổi tab. | Đạt. UI smoke kiểm cả hai. |
| Khi Công bằng, ô vũ khí ghi "Pháo · Công bằng" với chữ khóa `#c8dce4`. Khi Chỉ số thật, ô ghi tên vũ khí đã chọn. | Đạt. UI smoke kiểm cả hai chiều. |
| Dải đạo cụ không còn viền nút. Tắt đạo cụ thì dải mờ còn 38%. | Đạt. |
| Bắt đầu 1v1 mở màn đối đầu. Esc trở lại phòng. Nhấp hoặc phím vào trận. Tự vào sau 1,1 giây. Phòng tập vào thẳng. | Đạt. UI smoke kiểm Esc và nhấp. Chưa có ca tự động chờ hết 1,1 giây. |
| Không cắt chữ ở 960×540 và 640×360. | Đã xem ảnh Xvfb ở `captures/2026-12-04/phong-phuong-an-a/`. Chữ phụ 640×360 vẫn nhỏ như trước. |

Chưa làm: dấu "mới" trên Túi (hồ sơ chưa ghi món mới nhận) và chưa chơi thử tay. Bản hiện tại chỉ thiết kế cho PC và desktop nên không kiểm cảm ứng. [Quyết định](../plan/README.md#đã-chốt)
