# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Vừa xong** — Chốt thiết kế gameplay SD-08–SD-10, cách nối với SD-05/07 và cấu hình demo. Hai người local mặc định Công bằng trên Bến Mây, cùng 1.000 HP và 240 thể lực, đạo cụ bật. [Thiết kế](docs/plan/sd-08-gunny-core-systems.md) · [Demo và dữ liệu](docs/plan/sd-05-demo-data.md)
- **Bước kế tiếp** — Làm đồng hồ, giới hạn và kết quả SD-05 song song Delay SD-08. Sau đó thử hố ở Bến Mây, thêm bộ mẫu chỉ số, cân lại đạo cụ rồi khóa dữ liệu trước SD-06. Smoke test và kiểm thử đạo cụ hiện hành đạt trên Godot 4.7.2. [Trình tự](docs/plan/sd-05-demo-data.md#trình-tự-đưa-vào-game)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-10 | Phân tích chỉ số Gunny/DDTank, mô phỏng cân bằng, review SD-08 đã duyệt. [Mô phỏng](docs/plan/sd-10-stats.md#mô-phỏng-cân-bằng) | Mô phỏng `tools/sim_stats_balance.py` (mục 8–9 theo phạm vi đã duyệt). Chốt G21 (giữ ATK `/1000`, DEF `1000/(1000+DEF)`) và G22 (loạt lượt 1 × 0,5 khi cùng AGI). Cân lại bộ mẫu: Công HP 870, Nhanh HP 950, các cặp 48–52%. Rule mới: hỏi trước khi commit. Nhánh `sd-10/mo-phong-chi-so`, chưa commit. |
| 2026-12-02 | SD-05, SD-06, SD-07 | Review vòng lượt, sát thương và đạo cụ trên `1a021a2`, đối chiếu Gunny PC/DDTank, mô phỏng lớp luật. [Báo cáo](docs/design/gameplay-review-1v1.md) | Hai bộ kiểm thử đạt. +2 bị +1 áp đảo, +1 + x3 (+ Nộ) hạ trong 2 loạt, P1 thắng mọi trận cùng chiến thuật, Băng thưởng bắn trượt. Định hướng mới: chỉ số, Delay, địa hình bị phá như Gunny. Đã dùng kết quả để xây bản thiết kế SD-08 đến SD-10. |
| 2026-12-02 | SD-05, SD-06, SD-07 | Rà soát luồng 1v1 cục bộ, tính lượt, gió, lực và đạo cụ trên `main` ở `c619330`. | Hai bộ kiểm thử đạt. Còn đối chiếu mô tả thời hạn Khiên khi bị Băng bỏ lượt, hoàn thiện SD-05 và triển khai PvP qua mạng. |
| 2026-12-02 | SD-02 | Dựng preview, nhận duyệt và tích hợp sảnh trên đảo, phòng 1v1 và HUD trong Godot. | Smoke test, kiểm thử đạo cụ và render 960×540 / 640×360 đạt. |
| 2026-12-02 | SD-02 | Đối chiếu Gunny PC/Mobi, thêm cấu hình đạo cụ 1v1 và sửa cách bắt phím khi mở hướng dẫn hoặc bắn. | Smoke test và kiểm thử đạo cụ đạt. Đã xem render 960×540 và 640×360. Còn chơi thử và thử điện thoại. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
