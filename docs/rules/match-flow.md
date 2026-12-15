# Trạng thái trận

| Pha | Hành vi |
| --- | --- |
| `AIM` | Người đang lượt có thể di chuyển trong 1v1, chọn góc, chọn đạo cụ, giữ–thả để bắn và dùng kỹ năng nếu đủ thể lực. |
| `FLIGHT` | Mô phỏng tiến từng bước mọi viên của loạt. Từ chối lệnh đi, bắn, dùng kỹ năng và đạo cụ. |
| `FINISHED` | Chốt kết quả khi ít nhất một bên về 0 HP, kể cả do rơi khỏi sân (`finish_reason` là `fall`). Một bên còn máu thì bên đó thắng. Cả hai cùng 0 HP trong một loạt thì người bắn thắng. |

Trong 1v1, chênh lệch Nhanh từ cấu hình vũ khí quyết định ai mở trận. Nếu bằng nhau, seed trận bốc thăm người mở trận với cơ hội ngang nhau. Loạt đầu dùng sát thương bình thường. Bốc thăm dùng luồng ngẫu nhiên riêng để giữ chuỗi gió theo seed. Phòng tập luôn bắt đầu với P1.

Thứ tự lượt sau lượt mở dùng **Delay** ([SD-12 GM-1](../plan/sd-12-gunny-mechanics.md#gm-1--thứ-tự-lượt-theo-delay-thay-sd-08-g2g3)). Khi loạt kết thúc, người vừa bắn cộng `roundi(gốc(Nhanh) + Công / 10 + 6 × thể lực đã tiêu)` với `gốc(Nhanh) = 1600 − 1200 × Nhanh / (Nhanh + 1200)`. Thể lực đã tiêu là kỹ năng và đạo cụ còn chọn lúc nhả. Lượt kế thuộc người có Delay thấp hơn. Hòa thì người vừa được chọn nhường lượt. Sau mỗi lần chọn, trừ Delay thấp nhất khỏi cả hai. Hai người bắt đầu với Delay 0, nên khi bắn thường và bằng Nhanh thì hai bên vẫn xen kẽ. Dùng đạo cụ có thể cho đối thủ đi liền hai lượt.

Mỗi lần chọn người tăng số lượt và tiến một bước gió theo seed. Gió 1v1 bắt đầu từ mốc 0 và đi về phía mốc nội bộ theo nấc 0,1, có thể vượt mốc. Trận có người cấp 1–9 giữ gió lặng. Trận local lấy cấp hồ sơ P1 cho cả hai ghế, nên ở phòng chỉ số thật, hồ sơ mới (cấp 1) chơi 1v1 không có gió cho đến cấp 10; phòng tập luôn có gió. Ngoại lệ (2026-12-04): phòng Công bằng không khóa gió, nên bản thử mặc định có gió ở cấp nào cũng được; phòng chỉ số thật giữ luật theo cấp. Người đang bị [Băng](health-and-skills.md#đạo-cụ) bị bỏ qua: lượt bỏ vẫn tăng số lượt, tiến một bước gió và đặt Delay của họ thành `max(delay + gốc(Nhanh), delay đối thủ)`, nên đối thủ luôn được ngắm giữa hai lần bỏ. Chơi lại trong 1v1 khởi tạo trạng thái trận, Delay và seed mới.

## Bỏ lượt và hết giờ

Đầu mỗi lượt có thể chơi trong trận 1v1, kể cả khi cùng một người được đi tiếp hoặc đối thủ bị Băng bỏ lượt, màn hình báo người đến lượt trong 1,5 giây và camera di chuyển về phía người đó. Trong thông báo không nhận thao tác đánh và đồng hồ giữ nguyên 20 giây; sau khi thông báo biến mất mới bắt đầu đếm. Lượt bị Băng bỏ qua không hiện thông báo riêng. Khi cùng một người ngắm hai lượt liền, vì đối thủ bị Băng hoặc vì Delay, thông báo ghi thêm dòng "Được thêm một lượt" và dòng phản hồi ghi "Px được thêm một lượt". Phòng tập không có khoảng chờ này.

Trong pha ngắm, nút **Bỏ lượt** hoặc phím **P** chuyển lượt ngay, không cần xác nhận. Đạo cụ đang chọn (kể cả +30%, +50%) được hoàn thể lực. Khiên đã bật vẫn giữ và chi phí của nó vẫn tính vào Delay. Người bỏ lượt nhận 20 Nộ. Hết 20 giây ngắm xử lý giống bỏ lượt nhưng không có Nộ. Delay cộng `gốc(Nhanh) + Công / 10 + 6 × kỹ năng đã trả`. Phòng tập không có bỏ lượt.

Trận 1v1 tối đa 30 lượt, tính cả lượt bị Băng bỏ. Sau khi lượt 30 kết thúc và loạt đạn đã giải xong, ưu tiên kết quả KO; nếu chưa KO, so tỷ lệ HP còn lại bằng phép nhân chéo. Tỷ lệ cao hơn thắng, bằng nhau thì hòa, kể cả khi cả hai đã gây sát thương. Không gây sát thương và cùng đầy HP cũng hòa. Phòng tập không giới hạn lượt.

Trong menu hướng dẫn, mỗi ghế có nút đầu hàng. Đầu hàng kết thúc trận ngay, hủy đạn đang bay và ghế còn lại thắng. P1 đầu hàng không nhận kinh nghiệm hoặc thưởng thẻ. Trong trận local, P1 là chủ hồ sơ: bấm về phòng hoặc chơi lại khi trận chưa xong tính P1 đầu hàng và mở kết quả trước khi chọn bước tiếp theo. Chỉ số thật là lựa chọn đầu tiên và mặc định, dùng vũ khí đã chọn cùng chỉ số trang bị và cấp nhân vật. Phòng Công bằng cho cả hai ghế chọn bất kỳ vũ khí demo nào, giữ đặc tính gốc từng vũ khí nhưng dùng chỉ số chuẩn, 1.000 HP và không cộng cường hóa. Khi chuyển sang Chỉ số thật, vũ khí P1 chưa sở hữu được thay bằng Pháo. Phòng tập giữ cấu hình riêng. [Danh sách vũ khí demo](../plan/sd-11-equipment.md#ba-vũ-khí-chính-của-demo)

Thứ tự lượt là phép tính ẩn như DDTank41 và Gunny: HUD chỉ hiện số lượt (`Lượt 7/30`) dưới thẻ "Đến lượt" trong pha ngắm, không dự báo ai đi tiếp. `MatchRules.forecast()` vẫn có trong luật cho test. [Đối chiếu](../design/so-sanh-co-che-tran-ddtank-gunny.md#so-với-skyline)

## Rơi sau vụ nổ (SD-09)

Mỗi vụ nổ phân xử theo thứ tự: trừ HP của cả hai → khoét hố → tìm mặt đỡ mới cho cả hai → kiểm kết quả, rồi mới xét viên tiếp theo. Viên sau bay trên địa hình đã khoét.

- Còn mặt đỡ bên dưới: chân xuống mặt đỡ cao nhất phía dưới và giữ nguyên HP. Luật phát sự kiện `fall` với `out = false`.
- Không còn gì bên dưới (chỉ xảy ra khi sàn phá được): nhân vật rơi khỏi sân, HP về 0, `fallen` của ghế đó bật, sự kiện `fall` có `out = true`. Rơi luôn tính thua, không áp sàn 1 HP (G14). HP mất do đối thủ khoét hố được tính vào sát thương gây ra của người bắn để tính kinh nghiệm.
- Đạn của mình không giết được mình: tự trúng tối đa còn 1 HP, như DDTank41 ([`Player.TakeDamage`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/Phy/Object/Player.cs#L2733)). Vì vậy người bắn chỉ về 0 khi rơi khỏi sân.
- Cả hai về 0 trong cùng loạt (người bắn rơi, đối thủ hết máu hoặc cũng rơi) thì **người bắn thắng**, như DDTank41 ([`PVPGame.GameOver`](https://github.com/pnkl1999/DDTank41/blob/7fcb55290e4c7aabd6887d3c1ccd2621b5080924/Game.Logic/PVPGame.cs#L329) lấy đội của `CurrentPlayer` khi không còn ai sống). Hòa chỉ còn ở giới hạn 30 lượt. Phản hồi chơi thử 2026-12-14.
- Màn hình vẽ cú rơi theo trọng lực từ `from` tới `to` của sự kiện. Thẻ thưởng chờ cú rơi chạy xong mới hiện.

## Di chuyển trên địa hình cố định

Trong 1v1, giữ ←/→ hoặc nút **Trái/Phải** để bò trước khi tích lực. Nhân vật nhìn theo hướng lệnh và giữ hướng khi dừng. Mỗi đơn vị đi tốn 1 thể lực từ cùng ngân sách với đạo cụ và kỹ năng ([GM-7](../plan/sd-12-gunny-mechanics.md#gm-7--di-chuyển-tốn-thể-lực)), tốc độ 60 đơn vị/giây. Không dùng đồ thì đi được 240 đơn vị, chọn +1 (110) thì còn 130. Đi theo cả hai hướng đều tốn thể lực, hết thể lực thì dừng nhưng vẫn quay trái hoặc phải tại chỗ miễn phí; HUD báo "Thể lực không đủ để di chuyển.". Thể lực dùng để đi không cộng Delay và không được hoàn. Đạo cụ cũng không hoàn: dùng là chốt, kể cả khi bỏ lượt hay hết giờ ([SD-07](../plan/sd-07-item-use-immediate.md)). Chọn đạo cụ sau khi đi chỉ được khi còn đủ thể lực. Đứng trước vách hoặc mép sân không tốn thể lực. HUD ghi **Đi còn N** đơn vị, và khi vừa đi tới mức không còn đủ cho một món, dòng phản hồi báo "Hết thể lực cho …". Tooltip ô đạo cụ bị mờ ghi thiếu bao nhiêu thể lực.

Chạm ↑/↓ hoặc bấm nút góc trên HUD đổi 1°. Giữ phím khoảng 0,23 giây thì bắt đầu lặp mỗi khoảng 0,115 giây, nhanh hơn 30% so với nhịp cũ 0,30 và 0,15 giây (phản hồi chơi thử 2026-12-14). Khi loạt +1/+2 còn viên chờ, ↑/↓ và mặt số góc chỉnh góc viên kế, dòng phản hồi ghi `Viên 2/3 · ↑/↓ chỉnh góc · 55°` ([bắn nhiều viên](health-and-skills.md#đạo-cụ)). Giữ Space hoặc giữ chuột/chạm ở phần dưới thanh lực để tích. Dải đi từ 0 lên 100% trong 3,9 giây rồi chạy ngược về 0% trong 3,9 giây. Thả khi dải đang chạy sẽ bắn ở phần trăm nguyên hiển thị. Nếu vẫn giữ khi dải về 0%, người chơi mất lượt, không bắn và không nhận Nộ như khi chủ động bỏ lượt. Phòng tập hủy lần tích lực và cho thử lại.

Đồng hồ lượt dừng trong lúc tích lực. Nếu lần tích bị hủy trong cùng lượt, đồng hồ tiếp tục từ số giây còn lại. Bấm hoặc kéo trên hàng vạch bên trong thanh để đặt mốc từng 1%, chuột phải để xóa. Vạch xanh giữ vị trí qua các lượt và việc đặt vạch không dừng đồng hồ. Hằng số điều khiển nằm ở `battle/arena.gd`, bước di chuyển nằm ở `battle/match_rules.gd` (`MOVE_PER_STEP`).

Chân đứng trên đất ngay dưới tâm (±2 px), như DDTank41 `GameLiving.canStand` xét x±1. Bò vào hố thì chân theo lòng hố xuống đáy; khi tâm qua mép một hố có đáy, chân xuống ngay mặt đỡ phía dưới. Dưới tâm là hư không tới đáy sân thì cả thân 28 px vẫn bắc qua, nên khe toa tàu 20–24 px đi qua được. Bước bị chặn khi có đất trên đầu ở tâm, hoặc vách cao hơn chân quá 16 px trong nửa thân phía trước; vách sau lưng không chặn. Hai nhân vật bò xuyên qua nhau và đứng chồng được, như DDTank41 (phản hồi chơi thử 2026-12-14). Di chuyển ngang leo được mặt cao hơn chân tối đa 7 px mỗi bước (`MAX_CLIMB`, bằng `STEP_Y` của DDTank41), nên đi được lên dốc toa tàu và bậc thang đền. Bậc cao hơn vẫn chặn. Hai sân ảnh không có sàn kín: chỗ không còn mặt đỡ thì lệnh đi dừng, và mất mặt đỡ sau khoét là rơi khỏi sân. Đi vào hố có đáy thì rơi xuống đáy hố. Lệnh đi không bước vào chỗ không còn mặt đỡ nào bên dưới. Phòng tập khóa lệnh bò và đặt lại địa hình cùng vị trí xuất phát khi đặt lại bia.

Luật đặt dáng bò và hộp trúng đạn 28 × 42 nghiêng theo cùng mặt đỡ, kể cả bậc thang đền (khoảng 41°) và dốc 45° toa tàu. Góc lấy như DDTank41 `PhysicalObj.calcObjectAngle`: dò mặt đất mỗi 2 px trong khoảng 15 px hai bên, trong dải ±10 px quanh mặt đất ngay dưới chân, rồi lấy đường thẳng khớp nhất. Điểm dò rơi vào vách hoặc hố chỉ bị bỏ qua. Hộp được nâng tới khi cạnh dưới không lún vào cột cao nhất. Còn dưới hai điểm dò thì hộp nằm ngang và dùng vị trí chân từ luật đi. Đạn, độ giảm sát thương theo khoảng cách và Băng dùng hộp trúng đạn đó. Góc bắn đo theo phương ngang của sân. Nòng và minimap lấy vị trí từ luật trận.
