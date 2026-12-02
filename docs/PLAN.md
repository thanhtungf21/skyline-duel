# Kế hoạch phát triển

[Tiến độ](STATUS.md) theo dõi trạng thái và tiêu chí nghiệm thu. Trang này lưu thứ tự, cách triển khai dự kiến và các quyết định cần chốt trước từng mốc.

| Thứ tự | Mốc | Điều kiện để sang bước tiếp theo |
| --- | --- | --- |
| Nền hiện tại | SD-01, SD-02 — Đấu cục bộ, sảnh, HUD, chibi | Giữ luồng 1v1, đổi lượt, chơi lại và về sảnh qua các thay đổi sau này. |
| Song song | SD-03 — Tài liệu và đồng bộ | Máy thứ hai lấy đúng nhánh, đọc bộ nhớ và chạy dự án từ điểm bàn giao. Phụ thuộc URL remote dùng chung. |
| Kế tiếp | SD-04 — Phòng tập | Vào từ sảnh, bắn nhiều lần và đặt lại bia. Vẫn chơi được trận 1v1 cục bộ. |
| Sau SD-04 | SD-05 — PvP bằng mã phòng | Hai máy vào cùng phòng, nhận đồng nhất trạng thái và kết quả do máy chủ quyết định. |

## SD-04 — Phòng tập

1. Thêm lối vào từ [sảnh](../ui/hub.gd). Xác định trạng thái riêng của buổi tập và điểm tái sử dụng mô phỏng đạn, HUD và điều khiển.
2. Chốt hành vi đặt lại bia, cách đếm hoặc giới hạn lần thử, và khi nào đổi gió. Ghi quyết định vào [luật trận](RULES.md) khi triển khai.
3. Kiểm tra liên tiếp hai phát, đặt lại bia và về sảnh. Chạy lại luồng 1v1 để bắt lỗi dùng chung điều khiển hoặc trạng thái.

## SD-05 — PvP bằng mã phòng

1. Chốt vòng đời phòng, quyền của từng người chơi, cách nối lại và hành vi khi mất kết nối giữa lượt.
2. Đặt luật và trạng thái trận phía máy chủ. Lệnh từ máy khách phải gắn với người gửi và lượt, được kiểm tra pha, góc/lực hợp lệ và chi phí kỹ năng. Xử lý lệnh trùng hoặc đến muộn trước khi mô phỏng.
3. Dùng ảnh chụp trạng thái hoặc sự kiện có thứ tự để cập nhật HUD trên cả hai máy. Chốt dữ liệu gửi đi khi vào phòng, bắn, đổi lượt và kết thúc trận.
4. Kiểm thử trên hai máy với kết nối bình thường, mất kết nối và gửi lệnh trùng. Trận cục bộ tiếp tục dùng lớp luật chung.

## Khi mở rộng phạm vi

Thêm mã task khi công việc có đầu ra và tiêu chí nghiệm thu riêng. Ghi theo thứ tự phụ thuộc. Khi một lựa chọn làm đổi luật chơi, hợp đồng mạng hoặc cấu trúc dữ liệu, ghi điều đã chốt, lý do và ảnh hưởng vào tài liệu tương ứng. Dùng [bộ nhớ](../MEMORY.md) để lưu điểm tiếp tục và liên kết đến quyết định mới.
