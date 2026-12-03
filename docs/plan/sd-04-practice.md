# SD-04 — Phòng tập

Mục tiêu: kiểm chứng người chơi đọc được phát bắn và tự chỉnh phát sau. Phòng tập cũng là bản đưa đi [mốc chơi thử 1](README.md#mốc-chơi-thử).

Đợt hoàn thiện Bến Mây đạt khi HUD không chồng nút hoặc nhãn ở 960×540 và 640×360, người chơi đọc được lực hiện tại và lực đã bắn, thấy địa hình và điểm va chạm trên bản đồ nhỏ, và phân biệt được trượt do chạm tháp, chạm sàn hay ra ngoài sân. Bến Mây phải chơi hết trận 1v1 từ cả hai phía và mở được trong Phòng tập với cùng địa hình. Nộ hiển thị riêng với thể lực trong 1v1, có thao tác bấm và phím tắt, chỉ dùng khi đầy và được kiểm thử cùng các kỹ năng hiện có.

1. **Xong** — Lối vào: sảnh chính có khu Phòng tập, phòng chọn sân có tab Phòng tập. Arena nhận `practice` khi được tạo. [Thiết kế](../design/hub-and-hud.md#sảnh-chính)
2. **Xong** — Đặt lại bia, cách đếm và đổi gió. [Luật phòng tập](../rules/practice.md)
3. **Xong** — Giữ trọn quỹ đạo phát trước dưới dạng bóng mờ đến khi phát kế tiếp chạm đích. [HUD phòng tập](../design/hub-and-hud.md#hud-phòng-tập)
4. **Xong** — Công tắc kỹ năng, tắt mặc định.
5. **Xong** — Smoke test qua luồng bắn tập, bóng mờ, đặt lại bia, về phòng và về sảnh, cùng luồng 1v1. Đã sửa bố cục HUD và kiểm tra render ở 960×540 và 640×360. Bến Mây chơi được ở cả hai chế độ, có phản hồi va chạm, thước lực và Nộ trong 1v1. [Ảnh và ghi nhận](../STATUS.md#bàn-giao)
6. Lưu cấu hình export web vào Git. Chạy thử bản export qua máy chủ cục bộ trước khi đưa lên link chơi thử.
7. Kiểm tra link trên trình duyệt máy tính và điện thoại, gồm thời gian tải lần đầu, tỷ lệ khung, thao tác giữ–thả bằng cảm ứng và thời điểm bật âm thanh nếu bản thử có âm thanh. Ghi kích thước bản export và trình duyệt đã thử vào [bàn giao](../STATUS.md#bàn-giao).
8. Tổ chức mốc chơi thử 1. Quan sát người mới tự vào Phòng tập, bắn rồi xem họ chỉnh gì sau khi trượt. Sửa lỗi cản việc chơi trước khi nghiệm thu, ghi các chỉnh sửa nhỏ vào tiêu chí SD-05 hoặc task HUD riêng.

Khi rà bước 8, thử điểm phát sát tường, nhả lực ở 0% và cách người chơi đọc góc/lực/gió của phát trước. [Hiện trạng và ca kiểm tra đề xuất](../design/gunny-reference-sources.md#đi-và-bắn-điểm-có-thể-cải-thiện)
