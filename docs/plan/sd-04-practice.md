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

## Rà lại 3 tia, gió và lực bắn

Hạng mục phân tích của SD-04 và SD-12. GM-13 dùng mốc tuyệt đối 1088 đơn vị từ nòng cho phát 45°, 50% lực, gió lặng. Mốc này bằng khoảng 76% bề ngang Skyline và 73% bề ngang sân 1021 của Gunny 4.1. Trên Bến Mây, phát 45° ở 45% lực trúng đối thủ ở vị trí xuất phát. [Luật hiện hành](../rules/ballistics.md#lực-và-khoảng-cách) · [Bảng đối chiếu trước GM-13](../design/gunny-reference-sources.md#đối-chiếu-3-tia-gió-và-lực-bắn)

| Thứ tự rà | Khi nào cân nhắc sửa | Phương án thử riêng | Số cần ghi |
| --- | --- | --- | --- |
| **1. Tầm bắn và thanh lực** | Nhiều cự ly thường gặp phải dùng lực gần đỉnh, hoặc tăng một ít lực đã vượt bia quá xa. Rà riêng trường hợp người chơi nhả nhầm khi chờ đầy. | Rà đường đổi phần trăm lực sang vận tốc trước. Nếu vấn đề nằm ở nhịp nhả, thử riêng cách giữ đỉnh hiện tại và cách đảo chiều ở đỉnh. Chốt riêng hành vi ở 0%. | Phần trăm bề ngang sân mà viên giữa bay được và độ dịch điểm rơi khi tăng một điểm phần trăm lực. Ghi số lần nhả quá lực khi chơi thử. |
| **2. Gió** | Người chơi khó nhìn ra khác biệt khi đảo gió, hoặc gió nhẹ làm phát góc cao trượt quá xa. | So hệ số tác động của gió hiện tại với một phương án nhẹ hoặc mạnh hơn. Thử độ mịn và cách chuyển gió giữa lượt riêng với hệ số bẻ đường đạn. | Độ lệch ngang so với gió 0 ở cùng góc/lực, thời gian bay và mức chênh gió giữa hai lượt liên tiếp. |
| **3. Độ xòe 3 tia** | Cần phân biệt rõ vai trò dồn sát thương của x3 và Pow, hoặc ba viên thường rơi quá sát hay quá xa so với mục tiêu. | So bản hiện tại với bản giảm mức bù vận tốc để xòe hơn. Đo x3 và Pow ba tia riêng, sau khi xác định tầm viên giữa và gió. | Ba tọa độ va chạm, khoảng cách giữa hai điểm ngoài cùng, số viên trúng và tổng sát thương trên một bia. |

**Ca đối chiếu.** Lấy mốc hiện tại trước khi thử biến thể. Dùng các góc 25°, 45°, 65° và một góc gần giới hạn vũ khí. Thử lực 25%, 50%, 75%, 100% với gió 0, rồi dùng gió −1/+1 và −3/+3 ở vài mốc tiêu biểu. Đo trên mặt phẳng ngang nòng trước, sau đó thử hai hướng trên Bến Mây và Cầu Vồng với chênh cao, vật cản hoặc hố. Ghi góc, lực, gió, thời gian bay, điểm va chạm và loại kết quả: chạm đích, chạm đất, chạm vật cản hoặc ra sân.

**Tiêu chí đánh giá.** Cùng seed và chuỗi thao tác phải cho kết quả lặp lại. So từng biến thể với luật hiện tại ở cùng điều kiện. Ghi rõ lợi ích và thay đổi về tầm, độ lệch do gió hoặc khả năng trúng nhiều viên. Chỉ đưa phương án vào luật trận khi đã chốt cảm giác bắn mong muốn và kiểm lại Phòng tập lẫn 1v1. [Luật đạn hiện tại](../rules/ballistics.md) · [Đạo cụ SD-12](sd-12-gunny-mechanics.md#gm-2--chi-phí-đạo-cụ-theo-gunny-thay-giá-sd-07)
