# Kế hoạch phát triển

[Tiến độ](../STATUS.md) theo dõi trạng thái và tiêu chí nghiệm thu. Trang này lưu thứ tự, cách triển khai dự kiến và các quyết định cần chốt trước từng mốc.

Thứ tự tổng thể: **bắn thử thấy vui → chơi trọn một trận → chơi ổn định qua mạng → có lý do quay lại → phát hành**. Điều cần kiểm chứng sớm nhất là người chơi quan sát được phát bắn, hiểu vì sao trượt và tự chỉnh phát tiếp theo.

## Thứ tự các mốc

| Thứ tự | Mốc | Điều kiện để sang bước tiếp theo |
| --- | --- | --- |
| Nền hiện tại | SD-01, SD-02 — Đấu cục bộ, sảnh, HUD, chibi | Giữ luồng 1v1, đổi lượt, chơi lại và về sảnh qua các thay đổi sau này. |
| Song song | SD-03 — Tài liệu và đồng bộ | Máy thứ hai lấy đúng nhánh, đọc bộ nhớ và chạy dự án từ điểm bàn giao. Phụ thuộc URL remote dùng chung. |
| Ưu tiên chơi thử | [SD-04 — Phòng tập](sd-04-practice.md) | Bản web chạy trên máy tính và điện thoại. Mốc chơi thử 1 cho thấy người mới đọc và chỉnh phát bắn ra sao. [Ca rà 3 tia, gió và lực bắn](sd-04-practice.md#rà-lại-3-tia-gió-và-lực-bắn). |
| Đang triển khai nền local | [SD-05 — Lượt và trận hoàn chỉnh](sd-05-full-turn.md) · [Cấu hình demo và dữ liệu](sd-05-demo-data.md) | Thêm đồng hồ và luật kết thúc song song SD-08. Duyệt [bò, quay hướng và nằm bắn](sd-05-full-turn.md#tư-thế-nhìn-ngang-bò-và-nằm-bắn). Khóa cấu trúc dữ liệu sau chơi thử 2. |
| Thiết kế đã duyệt | [SD-08 đến SD-10 — Delay, địa hình bị phá, chỉ số](sd-08-gunny-core-systems.md) · [Chỉ số SD-10](sd-10-stats.md) | Làm Delay → thử hố trên Bến Mây và dựng mặt nạ → thêm khung chỉ số và bộ mẫu. Trước khi dựng mặt nạ, [bọc giao diện địa hình](sd-09-terrain-interface.md) để thay ruột mà không đụng luật. |
| Sau khi có Delay và hố nổ | [SD-07 — Đạo cụ trận](sd-07-items.md) | Đưa Băng và Nộ về luật đã duyệt. Đo lại giá từng món với cấu hình bật/tắt rồi hoàn tất chơi thử 2. |
| Đã làm, chờ chơi thử | [SD-12 — Chuyển cơ chế trận theo Gunny](sd-12-gunny-mechanics.md) | GM-1 đến GM-5, GM-7 đến GM-18 đã làm (GM-6 chuyển sang SD-13). Còn mở: giới hạn độ nghiêng thân và tốc độ khung của GM-17, cân bằng sau chơi thử. Luật 2v2 (GM-18.5–18.8) đã chốt, chờ mở chế độ đội. Thay một phần quyết định của SD-07 và SD-08. |
| Đang phân tích | [SD-13 — Cấp, kinh nghiệm và HP nhân vật](sd-13-level-and-hp.md) | Cấp 1–50, kinh nghiệm sau trận 1v1 và HP gốc theo cấp chép từ bảng DDTank (500 → 5.650). Đã chốt L1–L7, làm LV-1 đến LV-5. Thay phần HP theo cấp của SD-12 GM-6. |
| Bản local | [SD-14 — Bảng quản trị bản debug](sd-14-admin-panel.md) | Ctrl+Shift+D ở Sảnh: tiền tệ, cấp, chỉ số thêm, đá, cường hóa. Chỉ bản debug, quản trị online để phía máy chủ. |
| Sau SD-11 bản local | [SD-15 — Túi, trang bị và chỉ số theo Gunny 4.1](sd-15-bag-info-ui.md) | Pha A sửa lỗi và hiện chênh lệch, Pha B gộp Nhân vật vào Túi theo bố cục DDTank41, Pha C tùy chọn sau chơi thử. Pha A, B, kiểm tra cuối và C3 xong; Q1–Q6 đã chốt. Còn chơi thử tay, rồi quyết C1, C2. |
| Bản local | [SD-17 — Hòm may mắn](sd-17-loot-box.md) | Hòm 120 Vàng ở Đạo cụ, 1 món theo trọng số, mở 1–10 hòm, pity 10, tỉ lệ công khai, trang phục hiếm. Hình hòm chờ hai cổng duyệt; Rương Thần Tài làm sau. |
| Đang làm | [SD-18 — Rương Thần Tài](sd-18-fortune-chest.md) | Vòng 18 ô rút từ bảng 39 dòng theo Rương Thần Tài DDTank 4.1, tối đa 8 lượt, lượt thứ k tốn k chìa (40 Vàng), ít nhất 2 ô hiếm. FC-1 luật và FC-2 màn xong; còn hình (FC-3). Có danh sách đồ còn thiếu so với DDTank. |
| Bản local | [SD-16 — Cửa hàng phòng thử](sd-16-shop.md) | Phương án B: phòng thử nhiều món, các khu Nổi bật, Trang phục, Vũ khí, Cường hóa, mua cả giỏ trong một giao dịch. Mọi trang phục +5 bốn chỉ số, Mũ và Áo thêm Hộ giáp 60 (chỉ tính vào Lực chiến). Chờ chơi thử. |
| Sau SD-05 bước 6 | [SD-06 — PvP bằng mã phòng](sd-06-room-pvp.md) | Hai máy thấy cùng trạng thái do máy chủ quyết định, kể cả khi kết nối lại. |
| Đã có bản local | [SD-11 — Trang bị, ngoại hình và chỉ số nâng cao](sd-11-equipment.md) · [Trang bị local](sd-11-equipment-preparation.md#bản-local) · [Rà hiệu ứng Băng, Bay, Lựu Đạn](sd-11-review-bang-bay-luu-dan.md) · [Thay avatar cũ bằng chibi v2 và lưu trữ](sd-11-mb22-thay-avatar-cu.md) · [Nhân vật trong sân đấu chibi v2, dáng thiết kế bằng dummy](sd-11-mb23-nhan-vat-tran.md) | Có Túi, Cửa hàng, Xưởng và ví ba số dư thử nghiệm. Chỉ số trang bị sau SD-10, kho đồ online sau SD-06, xuyên giáp trước bạo kích. Băng và Lựu Đạn đã duyệt và tích hợp; Bay dùng phương án tia xanh đã duyệt. Cần kiểm render Băng/Lựu Đạn sau tích hợp và chơi thử. |
| Sau mốc 1v1 hiện tại | [Mở rộng cơ chế trận · SD-09, SD-11, SD-12](sd-12-post-duel-expansion.md) | Thứ tự đề xuất là đào hố và xử thua khi rơi, đạo cụ hỗ trợ, rương trong trận, rồi vũ khí phụ và pet. |
| Đang phân tích · OA-0 đến OA-4 làm trước SD-06 | [SD-19 — Tài khoản và lưu trữ online](sd-19-online-account.md) | Godot là FE, backend TypeScript repo riêng + MongoDB giữ đăng nhập khách, hồ sơ, ví, kho, bộ đồ và mọi thao tác kinh tế. Dựng khung BE (OA-0), tách hàm thuần và xuất ca kiểm thử chung (OA-1). Khóa bộ đồ và thưởng trận (OA-5) sau SD-06. Thay E4 và phần lưu trữ P5/P7 của SD-11. |
| Sau SD-06 | [Lộ trình tới phát hành](#lộ-trình-tới-phát-hành) | Gán mã task khi bắt đầu từng giai đoạn. |

SD-06 triển khai trận PvP sau khi SD-05 chốt cấu trúc trạng thái. Có thể kiểm tra riêng kết nối `wss://` trong lúc chờ phản hồi chơi thử SD-04. Địa hình, vị trí, đồng hồ lượt và điều kiện kết thúc đều ảnh hưởng đến dữ liệu đồng bộ và kết nối lại.

## Đã chốt

Từ 2026-12-04, Bay hồi theo từng ghế vào lượt N+2 kể từ lượt bắn N. Quyết định này thay giới hạn một lần mỗi trận của riêng Bay. [Luật đạo cụ](../rules/health-and-skills.md#đạo-cụ)

| Ngày | Quyết định | Lý do | Ảnh hưởng |
| --- | --- | --- | --- |
| 2026-12-17 | **Delay là cơ chế ẩn, không hiển thị cho người chơi.** HUD không hiện giá trị Delay, thứ tự lượt dự kiến hay dự báo Delay khi chọn đồ; chỉ báo sau khi xảy ra ("Được thêm một lượt"). Cân bằng (mục 4 hạng mục ưu tiên) tạm duyệt, chờ chơi thử; riêng sát thương thường và Pow đối chiếu DDTank41 rồi báo cáo. | Người chơi tự căn và tính toán lượt như DDTank41/Gunny, không công khai. | Bỏ mục "Delay đọc được ở HUD" khỏi danh sách việc ưu tiên; không thêm UI Delay. Giữ Pha 3 SD-02 (số lượt, thứ tự ẩn). |
| 2026-12-14 | **Ưu tiên hoàn thiện cơ chế gameplay; các tính năng khác giữ ở mức bản mẫu.** Đóng băng mở rộng: XR-N6 Khảm nạm và Dát vàng, pet, nhóm đồ còn thiếu của Rương Thần Tài, vũ khí hoặc trang phục mới, Bot nhiều mức khó, 2v2, PvE, ranked, backend ngoài trận (SD-19). Vẫn sửa lỗi trên tính năng đã có. | Vòng chơi một trận chưa có bằng chứng chơi thử người thật, trong khi trang bị, Xưởng, Hòm và Cửa hàng đã đi rộng. Đối chiếu [báo cáo BA/Dev](../phan-tich-review-ba-dev-2026-12-11.md) và lộ trình hiện có, cùng hướng *bắn thử thấy vui → chơi trọn một trận*. | Việc gameplay làm trước, theo thứ tự: (1) chơi thử desktop mốc 1–2 với người ngoài; (2) địa hình, hố và rơi sau nhiều vụ nổ; (3) Delay đọc được qua HUD; (4) cân bằng chờ chơi thử: Pow Pháo 3 viên, teleport tia xanh, render Băng và Lựu Đạn, Chỉ số thật so với Công bằng; (5) đạo cụ trận GM-8b–d; (6) mức lún thân quỳ Model B; (7) song song, thử một phát bắn qua `MatchRules` và chốt D8. Mở lại phần đóng băng khi mốc chơi thử 2 xong và người dùng đồng ý. |
| 2026-12-04 | **Bản hiện tại chỉ thiết kế cho PC và desktop.** Giao diện, bố cục và thao tác nhắm tới chuột và bàn phím trên trình duyệt máy tính hoặc bản PC. Bản chơi được trên điện thoại sẽ nghiên cứu sau. | Tập trung hoàn thiện vòng chơi và giao diện cho một kiểu thao tác trước khi mở rộng. | Thu hẹp phần thử điện thoại của quyết định nền tảng web ngày 2026-12-02. Nghiệm thu giao diện kiểm chuột, bàn phím và render 960×540, 640×360. Không bắt buộc kiểm cảm ứng hay thiết bị thật. Khi bắt đầu bản điện thoại, mở hạng mục riêng để rà vùng chạm, nút ảo và bố cục dọc. |
| 2026-12-04 | **Hoàn thiện ba vũ khí trước, dùng làm chuẩn cho cả danh mục (SD-11).** Demo chỉ mở Pháo, Lựu Đạn và Sấm Sét. Các món còn lại tạm ẩn và để lại cho đợt hoàn thiện tổng thể. | Ba món đại diện cho bắn có độ giật, ném tay và phát điện. Phạm vi này đủ để duyệt cách cầm, nhả, theo dấu đạn và va chạm trước khi mở rộng. | Giữ dữ liệu, quyền sở hữu và cấp rèn của món ẩn. Mỗi món mở lại phải qua [chuẩn nghiệm thu SD-11](sd-11-equipment.md#chuẩn-nghiệm-thu-khi-mở-lại-vũ-khí). |
| 2026-12-02 | **Đạo cụ trận theo cấu trúc Gunny** (SD-07): 1000 HP, trúng thẳng 220, thể lực đầy 240 mỗi lượt, Băng bỏ 2 lượt, mỗi người 1 Băng + 1 Bay mỗi trận. | Có lựa chọn chiến thuật trong lượt mà không để một tổ hợp hạ gục từ máu đầy. Thang số theo mốc Gunny người dùng yêu cầu. | [Luật đạo cụ](../rules/health-and-skills.md#đạo-cụ). Cấu trúc trạng thái SD-05 bước 6 phải gồm trường đạo cụ. |
| 2026-12-02 | **Phòng tập tắt kỹ năng mặc định**, có công tắc bật lại. Bia cố định ở vị trí P2, gió giữ nguyên đến khi người chơi đổi, không giới hạn số phát. | Mốc chơi thử 1 cần tách cảm nhận về góc, lực, gió khỏi ảnh hưởng của kỹ năng. Giữ bia và gió cố định để so hai phát liên tiếp. | [Luật phòng tập](../rules/practice.md) |
| 2026-12-02 | **Gameplay 1v1 cho demo.** AGI chọn người mở trận, bằng nhau thì bốc thăm và loạt đầu giữ đủ sát thương. Delay chọn các lượt sau. 20 giây ngắm, 30 lượt tối đa, Bến Mây thử phá xuyên sàn, phòng mặc định Công bằng. | Chấp nhận lợi thế đi trước. Dùng địa hình cố định để đối chứng và đo nhịp lượt, tỷ lệ thắng của người mở trận và tần suất dùng đạo cụ. | [Quyết định gameplay](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt) · [Cấu hình demo](sd-05-demo-data.md#bản-demo-mặc-định) |
| 2026-12-02 | **Nền tảng chính là web.** Ưu tiên trình duyệt máy tính, dùng trình duyệt điện thoại để thử cảm ứng. Bản PC xuất từ cùng mã nguồn khi cần, ví dụ để lên Steam. | Mời người chơi thử chỉ cần một link, không vướng cài đặt hay cảnh báo bản chưa ký số. Game theo lượt do máy chủ quyết định không cần UDP. Dự án đã dùng renderer `gl_compatibility` (WebGL2) và GDScript nên export web được ngay. | SD-04 thêm bước export và đăng bản web. SD-05 giữ địa hình nhẹ cho bản web không chạy nhiều luồng. SD-06 dùng WebSocket làm lớp truyền tải duy nhất, máy chủ cần tên miền và TLS cho `wss://`. Bản PC sau này dùng chung máy chủ. |

## Quyết định cần chốt

| Quyết định | Hạn chốt | Ảnh hưởng |
| --- | --- | --- |
| Có chỉnh Delay, giá món, bán kính hố hoặc đồng hồ sau chơi thử không? | Mốc 2, trước SD-05 bước 6 | [Dữ liệu chơi thử](sd-05-demo-data.md#dữ-liệu-cần-thu-trong-mốc-chơi-thử-2). |
| SD-12: hệ số Delay `w`, giá đạo cụ, tỷ lệ Nộ, phá Băng, HP theo Thủ, thể lực khi đi, danh mục đạo cụ. | Trước khi làm từng task GM | [Câu hỏi theo task](sd-12-gunny-mechanics.md#quyết-định-đã-duyệt-sẽ-bị-thay). |
| Hộ giáp, May mắn và lực chiến ảnh hưởng thế nào tới chế độ có tiến trình? | Sau khi ổn định PvP cơ bản | [SD-10 G17–G20](sd-10-stats.md#6-câu-hỏi-bổ-sung). |
| Backend ngoài trận, vai trò và giới hạn May mắn, cách rút bạo kích, bạo kích nhờ ngắm chuẩn (E4–E9). | Trước P5 cho E4, trước P4/P6 cho E5–E9 | [SD-11](sd-11-equipment.md#quyết-định-cần-chốt). |


Khi chốt, ghi điều đã chốt, lý do và ảnh hưởng vào [luật](../rules/README.md) hoặc [thiết kế](../design/README.md), rồi cập nhật bảng này.

## Mốc chơi thử

Kế hoạch [SD-02 · SD-12 · Phòng chờ và HUD 1v1](sd-02-phong-cho-hud-nghiem-thu.md) chia các đợt sửa theo tiêu chí nghiệm thu và bằng chứng cần thu ở mốc desktop.

Mời 3–5 người ngoài người làm sau mỗi mốc bằng link bản web. Ghi kết quả vào [bàn giao](../STATUS.md#bàn-giao) và chuyển điều cần sửa thành tiêu chí của mốc kế tiếp.

| Mốc | Sau | Câu hỏi cần trả lời |
| --- | --- | --- |
| 1 | SD-04 | Sau một phát trượt, người chơi có tự biết chỉnh góc, lực hay bù gió không? Chỉ báo nào họ bỏ qua? |
| 2 | SD-05, SD-08–10 và SD-07 | Hai người có tự chơi hết trận và hiểu Delay, hố, rơi không? Đo thời lượng, nhịp đáp trả, tỷ lệ thắng người mở trận và lựa chọn đạo cụ. |
| 3 | SD-06 | Hai máy qua mạng có hoàn thành trận không? Dùng thời gian thực tế của SD-06 để dự báo lại các giai đoạn sau. |

## Lộ trình tới phát hành

Phạm vi bản ra mắt nhỏ: phòng tập, phòng đấu bằng mã, 2 bản đồ, 3 vũ khí, hướng dẫn trận đầu và lịch sử đấu cơ bản. Dùng mốc dưới đây thay cho ước lượng theo tuần. Sau mốc chơi thử 3, ghi dự báo thời gian cho từng giai đoạn.

| Giai đoạn | Hạng mục | Khi nào xem là xong |
| --- | --- | --- |
| Bản chơi thử gần ra mắt | 2 bản đồ. Ưu tiên hoàn thiện Pháo, Lựu Đạn và Sấm Sét theo [chuẩn demo SD-11](sd-11-equipment.md#ba-vũ-khí-chính-của-demo). Hướng dẫn trận đầu, hình ảnh và âm thanh đủ đọc tình huống. Định danh khách và lịch sử đấu cơ bản. Tách tài khoản và lưu trữ phía máy chủ thành task riêng nếu cần. | Người mới tự vào phòng, chơi xong trận và hiểu góc, lực, gió, địa hình ảnh hưởng đến kết quả. |
| Alpha và beta | Mời người chơi ngoài nhóm. Sửa lỗi lệch trạng thái, cân bằng bản đồ và vũ khí, thử tải máy chủ. | Không còn lỗi làm kẹt trận hoặc sai kết quả. Máy chủ đã thử ở mức tải dự kiến khi ra mắt. |
| Ra mắt giới hạn | Mở cho một nhóm người chơi, theo dõi lỗi và tải thực tế, chuẩn bị cập nhật và khôi phục phiên bản. | Người chơi tự vào trận, chơi lại và nhận kết quả ổn định. Nhóm phát hiện và xử lý được sự cố khi game đang chạy. |

Các chỉ số theo dõi từ alpha: tỷ lệ hoàn thành trận, mất kết nối, bỏ trận, tỷ lệ thắng của người đi trước và tỷ lệ thắng theo vị trí xuất phát trên từng bản đồ. Bắt đầu ghi sự kiện trận từ SD-06 để có dữ liệu khi cần.

Sau khi PvP 1v1 ổn định, mở rộng theo thứ tự: ghép trận tự động → xếp hạng → đấu đội 2v2 ([luật sát thương đã chốt](sd-12-gunny-mechanics.md#luật-sát-thương-2v2)) → nhiệm vụ và tiến trình → trang bị, sự kiện hoặc PvE. Ghép trận chỉ có ích khi đủ người online cùng lúc. Trang bị thay đổi chỉ số nên đến sau khi có dữ liệu cân bằng của trận cơ bản. Thời trang và nhân vật ghép lớp không đổi số nên có thể làm trước. [Kế hoạch SD-11](sd-11-equipment.md)

## Khi mở rộng phạm vi

Thêm mã task khi công việc có đầu ra và tiêu chí nghiệm thu riêng. Ghi theo thứ tự phụ thuộc. Khi một lựa chọn làm đổi luật chơi, hợp đồng mạng hoặc cấu trúc dữ liệu, ghi điều đã chốt, lý do và ảnh hưởng vào tài liệu tương ứng. Dùng [bộ nhớ](../../MEMORY.md) để lưu điểm tiếp tục và liên kết đến quyết định mới.
