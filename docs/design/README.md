# Hướng dẫn thiết kế

Skyline Duel là game bắn tọa độ 2D theo lượt. Người chơi đọc sân và gió, chọn góc, lấy lực, quan sát điểm rơi rồi điều chỉnh ở lượt sau. Mỗi chỉ báo trên màn hình cần phục vụ một bước trong vòng chơi đó.

## Các chủ đề

- [Rà soát rủi ro pháp lý trước khi phát hành](ra-soat-phap-ly.md) — SD-20 (2026-12-18): ai nắm quyền Gunny/DDTank và hai repo tham khảo, mức được dùng và cấm, bảng PL-1 đến PL-16 (vũ khí, đạo cụ, tỉ lệ rèn, rương, giao diện, chú thích mã) kèm mức rủi ro và thứ tự xử lý.
- [Danh mục đạo cụ và hiệu ứng Gunny](dao-cu-gunny.md) — Hình, công dụng, trạng thái Skyline và [quy trình vẽ icon theo mẫu đã duyệt](dao-cu-gunny.md#phong-cách-và-quy-trình-vẽ-icon-đạo-cụ).
- [Bóng bay thưởng đạo cụ](bong-bay-thuong-dao-cu.md) — Hiện trạng (bóng Cầu Vồng chỉ là hình nền, quá to), hộp thưởng DDTank41, gunny-online không có, cơ chế đã chốt cho 1v1, brief vẽ hai cổng và phần tích hợp 2026-12-14.

- [Set hóa thân](set-hoa-than.md) — Set đổi hẳn dáng nhân vật theo kiểu DDTank, năm concept và cách đưa vào trận.
- [Set Nhẫn Giả Gió](set-nhan-gia-gio.md) — Set dáng người trên model B: ảnh cần vẽ, ảnh trong game và prompt cổng A.
- [Set Idol Sân Khấu và Set Cầu Thủ](set-idol-va-cau-thu.md) — Hai Set nhân vật trọn vẹn thay Set Phi công, cách gỡ Set Phi công và điểm cần chốt.
- [Sảnh và HUD](hub-and-hud.md) — Bố cục, cách hiển thị trạng thái và điều khiển.
- [Đối chiếu Phòng chờ và HUD 1v1 theo pha](../plan/sd-02-phong-cho-hud-nghiem-thu.md) — Kế hoạch và tiêu chí nghiệm thu cho cấu hình phòng, gió/HP/lực, Delay, minimap và đạo cụ.
- [Đối chiếu luồng chơi Gunny](gunny-ux-review.md) — Sảnh, phòng, thao tác, HUD và kết quả ở Gunny PC/Mobi so với Skyline Duel.
- [Sảnh, danh sách phòng và phòng chờ DDTank 4.1](gunny-41-sanh-phong.md) — Mã client DDTank41 so với Sảnh và Phòng 1v1, khoảng cách và ba phương án.
- [Rework phòng chờ trước trận](room-rework.md) — Trận đơn và Khiêu chiến theo ảnh Gunny, máy trạng thái Bắt đầu/Chuẩn bị/Hủy, phân tích concept theo mẫu, prompt chuẩn và phần đã làm.
- [Khung giao diện so với tranh vẽ và concept Gunny](ui-style-gap.md) — Vì sao màn ngoài trận phẳng hơn concept, thiếu UI kit và chuyển động, ba phương án.
- [Hướng art kiểu Gunny Mobi và khóa tính năng chưa có](art-gunny-mobi.md) — So sánh giao diện Skyline, DDTank41, gunny-online-main (2026-12-17); quyết định A (khóa tính năng chưa có) rồi C (khóa phong cách v2); lộ trình C0–C5 và brief Codex từng chặng.
- [Brief bộ khung giao diện (UI kit)](ui-kit-brief.md) — Mảnh 9 mảnh theme gỗ, khóa phong cách, prompt theo mảnh, hai cổng duyệt và cách thay vào `ui/room_kit.gd`.
- [Prompt thanh buff của lượt bắn (Nộ)](pow-buff-strip-prompt.md) — Hiện trạng dải "Đang bật", trạng thái cần vẽ cho cả hai bên, ràng buộc và prompt giao thiết kế (SD-11 HK-2).
- [Thiết kế gameplay 1v1 đã duyệt](../plan/sd-08-gunny-core-systems.md) · [Cấu hình demo và dữ liệu](../plan/sd-05-demo-data.md).
- [Review gameplay 1v1](gameplay-review-1v1.md) — Bản đối chiếu luật cũ với Gunny PC/DDTank và căn cứ của các quyết định cân bằng.
- [Cơ chế trận so với DDTank41 và gunny-online](so-sanh-co-che-tran-ddtank-gunny.md) — Delay, +1/+2, đạn Băng, trần sát thương, sát thương mép nổ, góc cộng dốc, cách DDTank41 triển khai từng đạo cụ, bộ vũ khí và đạo cụ chuẩn để test, Sấm Sét so với DDTank41 (việc còn thiếu, cần vẽ), đường bay, va chạm, đạo cụ Bay và bò xuyên người, có đường dẫn mã và việc đề xuất.
- [Định hướng mở rộng trận sau mốc 1v1](gunny-reference-sources.md#định-hướng-mở-rộng-trận) — Đào hố và xử thua khi rơi, đạo cụ hỗ trợ, rương trong trận, vũ khí phụ và pet.
- [Nhân vật và bản đồ](characters-and-arena.md) — Cấu tạo chibi, điểm đặt chân và nòng, các lớp sân.
- [Vũ khí Gunny: thông số, hình đạn và gợi ý mở rộng](vu-khi-gunny.md) — 19 vũ khí Gunny Java đối chiếu DDTank 4.1: chỉ số, BallList, luật gunny-online, cách đạn đổi hình khi Bpow và gợi ý cho Thương Cổ, Boomerang, Minotaure.
- [Quy tắc chỉ số vũ khí mới](../plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow) — Ngân sách bốn thuộc tính, vai trò và các mốc cường hóa.
- [Xếp lớp trang bị và hoạt ảnh nhân vật](avatar-layering-and-animation.md) — Rà soát lớp trước/sau của mũ, tóc, tay, vũ khí và các trạng thái hoạt ảnh; phương án rig rãnh và đặc tả thời lượng.
- [Dáng niệm lực: chuẩn Sấm Sét và Lu Gạch](vu-khi-gunny.md#dáng-niệm-lực-chuẩn-sấm-sét-và-lu-gạch-người-dùng-chốt-2026-12-18) — Mọi món quỳ khi niệm lực; món bắn cầm phía trước như Sấm Sét, món ném (kể cả Pháo) giơ tay ra sau như Lu Gạch. Đối chiếu khi thiết kế dáng cầm.
- [Ba vũ khí demo và chuẩn nghiệm thu SD-11](../plan/sd-11-equipment.md#ba-vũ-khí-chính-của-demo) — Pháo, Lựu Đạn và Sấm Sét làm mẫu cho động tác cầm, nhả, vệt bay và va chạm của các món mở lại.
- [Đối chiếu trang phục và hoạt ảnh DDTank 4.1](avatar-layering-and-animation.md#17-đối-chiếu-trang-phục-và-hoạt-ảnh-ddtank-41) — Lớp ảnh Túi/trận, cách đi và bắn, bộ hình cần giao cho một áo Skyline Duel.
- [Nhân vật trên dốc Cầu Vồng](avatar-layering-and-animation.md#18-nhân-vật-trên-dốc-cầu-vồng) — Điểm tì, tỷ lệ sprite, độ nghiêng khi đi và bắn, phạm vi thử sửa.
- [Tay ném, cất vũ khí và tỷ lệ sân Cầu Vồng](avatar-layering-and-animation.md#hoạt-ảnh-tay-ném-dùng-chung) — Động tác Lựu Đạn trên rig chung, tư thế nghỉ và kích thước thực của hai sân.
- [Nhân vật chibi v2 theo hướng Gunny Mobi](chibi-v2.md) — MB-22 (2026-12-17): so sánh chibi hiện tại với Gunny Mobi, phần giữ nguyên để rig còn chạy, khóa nét chung với Sảnh, phạm vi lớp phải vẽ lại, lộ trình NV0–NV5.
- [Quy chuẩn thiết kế avatar chibi v2](chibi-v2-quy-chuan.md) — MB-22: khung 1200 × 1800, mốc dọc, khớp và độ dài đốt chi theo giới, bề dày nét, ngưỡng chi tiết theo cỡ hiển thị, hộp vẽ, neo và mức che của món ở đầu, nối cổ hướng A, bảng kiểm cổng A/B.
- [Body size chuẩn và ma-nơ-canh trang bị](body-size-chuan.md) — Khung cố định và ma-nơ-canh cho tóc, mũ, kính, áo phong cách B; `tools/fit_check.py` chặn lỗi khung, báo phần trăm phủ.
- [Tỉ lệ nam và nữ từ ảnh tham chiếu](nam-nu-ti-le-tham-chieu.md) — Số đo đầu nam, nữ theo H từ Gunny Java, kết luận cho đầu nữ B (MB-6).
- [Skill icon đạo cụ](../skills/skyline-item-icon/SKILL.md) — Phong cách SD-07, brief, mẫu prompt, duyệt ở 19 px và tích hợp ô 192×192.
- [Đánh giá map, chốt Đền Đỉnh Gió (2026-12-14)](map-danh-gia-2026-12-14.md) — Đối chiếu năm map với yêu cầu thiết kế và map cơ bản DDTank41, lý do lưu trữ ba map cũ.
- [Độ nét trong trận: map so với nhân vật (2026-12-15)](do-net-tran-dau-2026-12-15.md) — Map 0,5 texel/px ở 1080p, nhân vật 4–5,5; đối chiếu DDTank41, gunny-online. Bước 1 đã tích hợp: lớp đất 2× (`tools/upscale_map_layers.py`), khoét hố trên luồng phụ.
- [Phân tích map Dây điện (2026-12-15)](map-day-dien-phan-tich.md) — Cơ chế ba tầng dây mỏng của map DDTank41 1024 và hướng làm sân gốc tương tự cho Skyline.
- [Skill thiết kế sân đấu](../skills/skyline-map-design/SKILL.md) — Quy chuẩn làm map đúc rút từ SD-09: hằng số và cơ chế đã đo, bố cục khối, tranh Codex, rà, cổng B, bảng bài học.
- [Skill thiết kế trang bị Skyline Duel](../skills/skyline-equipment-art/SKILL.md) — Duyệt preview, đo vị trí đeo theo concept và đối chiếu cùng bộ phối trong Godot.
- [Skill thiết kế nhân vật trong trận](../skills/skyline-ingame-character/SKILL.md) — Kích thước, hình bóng, ma-nơ-canh và phiếu nghiệm thu Godot cho trang phục và Set.
- [Sảnh bản đồ đảo nổi](lobby-map-brief.md) — Brief giao Codex vẽ mới sảnh chín công trình, vùng chừa giao diện, hai cổng duyệt và prompt ảnh.
- [Áo Tù trưởng Cuồng Nộ](shirt-chieftain-brief.md) — Brief đã duyệt và prompt tạo ảnh, chờ ảnh từ người dùng.
- [Quy trình triển khai](implementation.md) — Từ tiêu chí nghiệm thu đến smoke test và ảnh bàn giao.
- [Tham chiếu thiết kế](references.md) — Nguồn đối chiếu đã dùng cho SD-02.
- [Nguồn tham khảo Gunny và hướng styling](gunny-reference-sources.md) — DDTank 4.1, Gunny Java 7.9.22, bộ Gunny 3.8 và hướng dẫn tra mã bằng Codex hoặc Claude. Có đối chiếu [Xưởng rèn và đá cấp 5](gunny-reference-sources.md#cường-hóa-trang-bị), [hào quang Nimbus theo cấp cường hóa](gunny-reference-sources.md#hào-quang-nimbus-theo-cấp-cường-hóa), sân Cầu Vồng, số chí mạng và biểu tượng đạo cụ.
- [Thanh công cụ, gió và bản đồ nhỏ so với Gunny](gunny-hud-toolbar-analysis.md) — Cách Gunny làm thanh lực, mặt số góc, gió, thanh dưới và bản đồ nhỏ; khoảng cách với HUD hiện tại và ba phương án.
- [3 tia, gió và lực bắn so với Gunny 4.1](gunny-reference-sources.md#đối-chiếu-3-tia-gió-và-lực-bắn) — Mốc mô phỏng định lượng và đường dẫn tới kế hoạch đo trước khi chỉnh.
