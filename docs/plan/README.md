# Kế hoạch phát triển

[Tiến độ](../STATUS.md) theo dõi trạng thái và tiêu chí nghiệm thu. Trang này lưu thứ tự, cách triển khai dự kiến và các quyết định cần chốt trước từng mốc.

Thứ tự tổng thể: **bắn thử thấy vui → chơi trọn một trận → chơi ổn định qua mạng → có lý do quay lại → phát hành**. Điều cần kiểm chứng sớm nhất là người chơi quan sát được phát bắn, hiểu vì sao trượt và tự chỉnh phát tiếp theo.

## Thứ tự các mốc

| Thứ tự | Mốc | Điều kiện để sang bước tiếp theo |
| --- | --- | --- |
| Nền hiện tại | SD-01, SD-02 — Đấu cục bộ, sảnh, HUD, chibi | Giữ luồng 1v1, đổi lượt, chơi lại và về sảnh qua các thay đổi sau này. |
| Song song | SD-03 — Tài liệu và đồng bộ | Máy thứ hai lấy đúng nhánh, đọc bộ nhớ và chạy dự án từ điểm bàn giao. Phụ thuộc URL remote dùng chung. |
| Ưu tiên chơi thử | [SD-04 — Phòng tập](sd-04-practice.md) | Bản web chạy trên máy tính và điện thoại. Mốc chơi thử 1 cho thấy người mới đọc và chỉnh phát bắn ra sao. |
| Đang triển khai nền local | [SD-05 — Lượt và trận hoàn chỉnh](sd-05-full-turn.md) | Bắt đầu với địa hình cố định. Thêm đồng hồ, giới hạn lượt và xử lý bỏ trận. Qua mốc chơi thử 2 rồi chốt cấu trúc trạng thái để đưa lên mạng. |
| Chen trong SD-05 | [SD-07 — Đạo cụ trận](sd-07-items.md) · đã triển khai, chờ chơi thử | +1, +2, x3, Băng, Bay và Nộ theo thang 1000 HP, thể lực 240 mỗi lượt. Gộp với SD-05 sau khi có đồng hồ để thêm ca hết giờ, trước khi chốt cấu trúc trạng thái. |
| Đề xuất, chờ chốt | [SD-08 đến SD-10 — Delay, địa hình bị phá, chỉ số](sd-08-gunny-core-systems.md) · [phân tích chỉ số](sd-10-stats.md) | Người dùng chốt bảng G1–G16. Phương án khuyến nghị làm cả ba trước khi chốt cấu trúc trạng thái của SD-05 và trước SD-06. |
| Sau SD-05 | [SD-06 — PvP bằng mã phòng](sd-06-room-pvp.md) | Hai máy chơi liên tiếp nhiều trận, kể cả khi kết nối lại, và thấy cùng trạng thái do máy chủ quyết định. Qua mốc chơi thử 3 rồi dự báo lại tiến độ. |
| Sau SD-06 | [Lộ trình tới phát hành](#lộ-trình-tới-phát-hành) | Gán mã task khi bắt đầu từng giai đoạn. |

SD-06 triển khai trận PvP sau khi SD-05 chốt cấu trúc trạng thái. Có thể kiểm tra riêng kết nối `wss://` trong lúc chờ phản hồi chơi thử SD-04. Địa hình, vị trí, đồng hồ lượt và điều kiện kết thúc đều ảnh hưởng đến dữ liệu đồng bộ và kết nối lại.

## Đã chốt

| Ngày | Quyết định | Lý do | Ảnh hưởng |
| --- | --- | --- | --- |
| 2026-12-02 | **Đạo cụ trận theo cấu trúc Gunny** (SD-07): 1000 HP, trúng thẳng 220, thể lực đầy 240 mỗi lượt, Băng bỏ 2 lượt, mỗi người 1 Băng + 1 Bay mỗi trận. | Có lựa chọn chiến thuật trong lượt mà không để một tổ hợp hạ gục từ máu đầy. Thang số theo mốc Gunny người dùng yêu cầu. | [Luật đạo cụ](../rules/health-and-skills.md#đạo-cụ). Cấu trúc trạng thái SD-05 bước 6 phải gồm trường đạo cụ. |
| 2026-12-02 | **Phòng tập tắt kỹ năng mặc định**, có công tắc bật lại. Bia cố định ở vị trí P2, gió giữ nguyên đến khi người chơi đổi, không giới hạn số phát. | Mốc chơi thử 1 cần tách cảm nhận về góc, lực, gió khỏi ảnh hưởng của kỹ năng. Giữ bia và gió cố định để so hai phát liên tiếp. | [Luật phòng tập](../rules/practice.md) |
| 2026-12-02 | **Địa hình cố định cho trận local đầu tiên của SD-05.** | Kiểm chứng di chuyển, đồng hồ và cách kết thúc trận với hai bản đồ hiện có. | [Luật di chuyển](../rules/match-flow.md#di-chuyển-trên-địa-hình-cố-định). Việc khoét địa hình được đánh giá riêng sau khi vòng lượt ổn định. |
| 2026-12-02 | **Nền tảng chính là web.** Ưu tiên trình duyệt máy tính, dùng trình duyệt điện thoại để thử cảm ứng. Bản PC xuất từ cùng mã nguồn khi cần, ví dụ để lên Steam. | Mời người chơi thử chỉ cần một link, không vướng cài đặt hay cảnh báo bản chưa ký số. Game theo lượt do máy chủ quyết định không cần UDP. Dự án đã dùng renderer `gl_compatibility` (WebGL2) và GDScript nên export web được ngay. | SD-04 thêm bước export và đăng bản web. SD-05 giữ địa hình nhẹ cho bản web không chạy nhiều luồng. SD-06 dùng WebSocket làm lớp truyền tải duy nhất, máy chủ cần tên miền và TLS cho `wss://`. Bản PC sau này dùng chung máy chủ. |

## Quyết định cần chốt

| Quyết định | Hạn chốt | Ảnh hưởng |
| --- | --- | --- |
| Có thử khoét địa hình trên một sân không? Nếu thử, phần nào bị khoét và nhân vật rơi ra sao? | Sau khi vòng lượt local ổn định, trước khi chốt trạng thái cho SD-06 | Xác định dữ liệu cần đồng bộ. Vai trò vũ khí khoét địa hình trong bản ra mắt phụ thuộc kết quả thử. |
| Cách giảm lợi thế người đi trước. Định hướng 2026-12-02: Nhanh nhẹn và Delay như Gunny, bốc thăm khi Nhanh nhẹn bằng nhau. | Cùng bảng G1–G16 | [Đề xuất SD-08](sd-08-gunny-core-systems.md#4-sd-08--delay-và-thứ-tự-lượt). Luật trận và cân bằng. |
| Chỉ số, Nhanh nhẹn, Delay và địa hình bị phá theo hướng Gunny: thứ tự triển khai, công thức và chế độ công bằng PvP. | Trước SD-05 bước 6 | [Bảng xác nhận G1–G16](sd-08-gunny-core-systems.md#bảng-xác-nhận-chốt). Ảnh hưởng cấu trúc trạng thái, SD-06 và giá đạo cụ SD-07. |

Khi chốt, ghi điều đã chốt, lý do và ảnh hưởng vào [luật](../rules/README.md) hoặc [thiết kế](../design/README.md), rồi cập nhật bảng này.

## Mốc chơi thử

Mời 3–5 người ngoài người làm sau mỗi mốc bằng link bản web. Ghi kết quả vào [bàn giao](../STATUS.md#bàn-giao) và chuyển điều cần sửa thành tiêu chí của mốc kế tiếp.

| Mốc | Sau | Câu hỏi cần trả lời |
| --- | --- | --- |
| 1 | SD-04 | Sau một phát trượt, người chơi có tự biết chỉnh góc, lực hay bù gió không? Chỉ báo nào họ bỏ qua? |
| 2 | SD-05 | Hai người có tự chơi hết một trận đến màn kết quả không? Trận kéo dài bao lâu, có bị bế tắc hay kết thúc quá nhanh? |
| 3 | SD-06 | Hai máy qua mạng có hoàn thành trận không? Dùng thời gian thực tế của SD-06 để dự báo lại các giai đoạn sau. |

## Lộ trình tới phát hành

Phạm vi bản ra mắt nhỏ: phòng tập, phòng đấu bằng mã, 2 bản đồ, 3 vũ khí, hướng dẫn trận đầu và lịch sử đấu cơ bản. Dùng mốc dưới đây thay cho ước lượng theo tuần. Sau mốc chơi thử 3, ghi dự báo thời gian cho từng giai đoạn.

| Giai đoạn | Hạng mục | Khi nào xem là xong |
| --- | --- | --- |
| Bản chơi thử gần ra mắt | 2 bản đồ. 3 vũ khí có vai trò khác nhau: vũ khí chuẩn, một loại sát thương tập trung, một loại khoét địa hình rộng. Hướng dẫn trận đầu, hình ảnh và âm thanh đủ đọc tình huống. Định danh khách và lịch sử đấu cơ bản. Tách tài khoản và lưu trữ phía máy chủ thành task riêng nếu cần. | Người mới tự vào phòng, chơi xong trận và hiểu góc, lực, gió, địa hình ảnh hưởng đến kết quả. |
| Alpha và beta | Mời người chơi ngoài nhóm. Sửa lỗi lệch trạng thái, cân bằng bản đồ và vũ khí, thử tải máy chủ. | Không còn lỗi làm kẹt trận hoặc sai kết quả. Máy chủ đã thử ở mức tải dự kiến khi ra mắt. |
| Ra mắt giới hạn | Mở cho một nhóm người chơi, theo dõi lỗi và tải thực tế, chuẩn bị cập nhật và khôi phục phiên bản. | Người chơi tự vào trận, chơi lại và nhận kết quả ổn định. Nhóm phát hiện và xử lý được sự cố khi game đang chạy. |

Các chỉ số theo dõi từ alpha: tỷ lệ hoàn thành trận, mất kết nối, bỏ trận, tỷ lệ thắng của người đi trước và tỷ lệ thắng theo vị trí xuất phát trên từng bản đồ. Bắt đầu ghi sự kiện trận từ SD-06 để có dữ liệu khi cần.

Sau khi PvP 1v1 ổn định, mở rộng theo thứ tự: ghép trận tự động → xếp hạng → đấu đội 2v2 → nhiệm vụ và tiến trình → trang bị, sự kiện hoặc PvE. Ghép trận chỉ có ích khi đủ người online cùng lúc. Trang bị thay đổi chỉ số nên đến sau khi có dữ liệu cân bằng của trận cơ bản.

## Khi mở rộng phạm vi

Thêm mã task khi công việc có đầu ra và tiêu chí nghiệm thu riêng. Ghi theo thứ tự phụ thuộc. Khi một lựa chọn làm đổi luật chơi, hợp đồng mạng hoặc cấu trúc dữ liệu, ghi điều đã chốt, lý do và ảnh hưởng vào tài liệu tương ứng. Dùng [bộ nhớ](../../MEMORY.md) để lưu điểm tiếp tục và liên kết đến quyết định mới.
