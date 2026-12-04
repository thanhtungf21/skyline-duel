# SD-12 — Mở rộng cơ chế trận sau mốc 1v1

**Trạng thái: kế hoạch, chưa triển khai.** Bốn hạng mục mở rộng để sau khi hoàn thành mốc 1v1 hiện tại. Mốc ở đây là bản 1v1 chơi được trọn trận và đã qua đợt chơi thử nền local, gồm luật kết thúc, cấu hình phòng và cấu trúc trạng thái trận theo kế hoạch hiện hành. [Mốc 1v1](sd-05-demo-data.md#trình-tự-đưa-vào-game) · [Ghi chú thiết kế](../design/gunny-reference-sources.md#định-hướng-mở-rộng-trận)

## Thứ tự đề xuất

| Thứ tự | Hạng mục | Phụ thuộc và lý do |
| --- | --- | --- |
| 1 | **Đào hố và xử thua khi rơi · SD-09** | Chốt mặt đứng và thứ tự phân xử vụ nổ trước. Hình học này được dùng lại khi Bay đáp, đặt rương và giải hiệu ứng của vật phẩm. Bắt đầu trên Bến Mây bằng công việc SD-09 đã lên kế hoạch. |
| 2 | **Đạo cụ hỗ trợ · SD-12 GM-8b–d, SD-11** | Có ngân sách thể lực, Delay, Nộ và dữ liệu kho để dựa vào. Tạo một luồng dùng và trừ lượt dùng trong trận trước khi rương có thể cấp thêm món. Luật Đổi gió độc lập với việc thay mặt nạ, nên có thể kiểm thử riêng ở giai đoạn mở rộng. |
| 3 | **Rương trong trận · SD-12, SD-11** | Dùng kết quả hai bước đầu để chọn vị trí đứng hợp lệ, xử lý khi điểm tựa biến mất và cấp món theo cùng quy tắc số lượt dùng. Chơi thử riêng để đo lợi thế người mở trận và tác động của ngẫu nhiên. |
| 4 | **Vũ khí phụ rồi kỹ năng pet · SD-11, SD-12** | Làm một vũ khí phụ trước để chốt cách khóa trang bị, lượt hồi và thứ tự hiệu ứng. Sau đó thử một kỹ năng pet để kiểm tra tương tác với Nộ, Băng, Khiên và kết quả trận. Chỉ mở rộng bộ kỹ năng sau khi đo được ảnh hưởng của từng lớp. |

Các bản thử đầu dùng 1v1 local. Giữ mô phỏng trong lớp luật, để HUD nhận kết quả qua sự kiện. Khi đưa từng cơ chế vào PvP, bổ sung phần trạng thái tương ứng vào hợp đồng phát lại và nối lại của SD-06. [Trạng thái trận](sd-05-demo-data.md#mô-hình-dữ-liệu) · [PvP qua mạng](sd-06-room-pvp.md)

## Đào hố và xử thua khi rơi

- Hiện tại vật cản đã khoét được. Dùng [bước bọc địa hình](sd-09-terrain-interface.md#các-bước) để giữ hành vi đó trước khi thử bản đích T1 trên Bến Mây. Đạn, chỗ đứng, Bay, bản vẽ và minimap cùng dùng một hình học.
- Theo luật SD-09 đã chốt, mỗi vụ nổ chốt HP của cả hai, khoét hố, tìm mặt đỡ cho cả hai rồi phân xử trước viên tiếp theo. Rơi xuống mặt hợp lệ giữ HP. Rơi khỏi đáy đưa HP về 0. Cả hai cùng về 0 trong một vụ nổ thì hòa. Áp dụng ưu tiên KO hoặc rơi trước khi xét % HP ở giới hạn lượt. [Luật đã duyệt](sd-08-gunny-core-systems.md#5-sd-09--địa-hình-bị-phá)
- **Đã làm 2026-12-04 trên nguyên mẫu T2** — Sàn Bến Mây phá được trong 1v1, luật rơi, hoạt cảnh và các ca kiểm thử dưới đây trong `_check_terrain_falls`. Chưa làm mặt nạ lưới T1. [Luật rơi](../rules/match-flow.md#rơi-sau-vụ-nổ-sd-09)
- **Nghiệm thu** — Có ca rơi xuống bệ, rơi một bên, hai bên cùng rơi, một bên hết HP và bên kia rơi trong cùng vụ nổ, và hố đổi đường đi của viên kế tiếp. Cùng seed và lệnh cho cùng địa hình, vị trí và kết quả. Đặt lại bia trả sân về bản gốc.

## Đạo cụ hỗ trợ

- Tiếp tục [GM-8b–d](sd-12-gunny-mechanics.md#gm-8--danh-mục-đạo-cụ-theo-gunny). Thử Đổi gió trước, rồi khung chọn món trước trận và Kích nộ. Sau đó mới xét Hồi máu, Ẩn thân và Dẫn đường vì các món này cần thêm luật HP, hiển thị hoặc quỹ đạo.
- Chốt giới hạn **2 hay 3 món**, cách cấp đồ cho phòng local và vị trí của Băng/Bay khi bắt đầu hạng mục. Dùng cấu hình đã khóa lúc vào trận làm căn cứ cho số lần dùng. Nếu lấy đồ từ kho, xác định rõ thời điểm giữ đồ, tiêu hao và hoàn lại.
- **Nghiệm thu** — Món bất hợp lệ, hết số lần hoặc thiếu thể lực bị từ chối mà không đổi tài nguyên. Món dùng thành công báo đúng tác dụng và số lần còn lại. Đổi gió tác động ngay, cùng chuỗi lệnh vẫn tái hiện được trận. Có ca chơi lại và bỏ trận để kiểm tra tài nguyên theo quy tắc đã chốt.

## Rương trong trận

- Đề xuất thử một loại rương trên một sân, phần thưởng dùng được trong trận. Chốt điều kiện xuất hiện, cách nhận, giới hạn số rương và cách xử lý khi hố làm mất điểm tựa. Đo khả năng tiếp cận từ hai vị trí xuất phát trước khi thêm nhiều loại rương.
- **Nghiệm thu** — Cùng seed và lệnh cho cùng thời điểm, vị trí và phần thưởng. Hai bên tranh cùng rương chỉ nhận một lần theo thứ tự sự kiện đã chốt. Có ca mất mặt đỡ, đầy số lượt dùng, chơi lại và lấy trạng thái giữa trận.

## Vũ khí phụ và pet

- Đề xuất thử một vũ khí phụ có hồi lượt và một hiệu ứng dễ đo trong 1v1. Khi luồng đó ổn định, thử một kỹ năng pet với điều kiện kích hoạt rõ. Chốt hồi lượt đếm theo lượt của ai, có tính lượt bị Băng bỏ hay không, và thứ tự áp dụng hiệu ứng với sát thương, Nộ, Khiên và kết thúc trận.
- **Nghiệm thu** — Hiển thị đúng trạng thái sẵn sàng, chặn dùng ngoài pha hoặc khi đang hồi, xử lý một lần theo lệnh hợp lệ. Có ca chơi lại, Băng bỏ lượt, hiệu ứng trùng thời điểm và kết thúc trận. Khi bật PvP, trạng thái hồi, lượt dùng và hiệu ứng đang chạy khớp sau khi nối lại.
