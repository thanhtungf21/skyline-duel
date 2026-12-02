# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **Vừa xong** — G22 chạy trong Godot và mô phỏng. Bằng AGI thì bốc thăm người mở trận theo seed. Loạt đầu giữ đủ sát thương, và bốc thăm dùng luồng riêng với gió. Hai bộ kiểm thử Godot 4.7.2 đạt. [Luật hiện hành](docs/rules/match-flow.md) · [Demo và dữ liệu](docs/plan/sd-05-demo-data.md)
- **Bước kế tiếp** — Làm đồng hồ, giới hạn và kết quả SD-05 song song Delay SD-08. Sau đó thử hố ở Bến Mây, thêm bộ mẫu chỉ số, cân lại đạo cụ rồi khóa dữ liệu trước SD-06. Smoke test và kiểm thử đạo cụ hiện hành đạt trên Godot 4.7.2. [Trình tự](docs/plan/sd-05-demo-data.md#trình-tự-đưa-vào-game)
- **SD-11 · Bước kế tiếp** — Bản local P1–P2 có 25 mẫu. Thử lưu khi export web. Nối chỉ số trong P3 sau SD-10 bước 3, rồi chốt E4 trước kho online P5. [Trang bị local](docs/plan/sd-11-equipment-preparation.md#bản-local)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-11 | Triển khai rig, màn Trang bị local, 25 mẫu ImageGen và lưu hồ sơ. Bộ đã lưu theo P1 từ sảnh vào trận. [Trang bị local](docs/plan/sd-11-equipment-preparation.md#bản-local) | Smoke test và luật đạo cụ đạt. Đã kiểm tra lưu/mở lại, bản dự phòng và render 960×540, 640×360. Còn lưu trên web, P3 sau SD-10 và P5 sau SD-06. |
| 2026-12-02 | SD-08, SD-10 | Áp dụng G22 trong trận local. AGI cao hơn mở trận. Khi bằng AGI, seed bốc thăm và loạt đầu giữ đủ sát thương. G21 và các bộ mẫu ghi ở [SD-10](docs/plan/sd-10-stats.md). | Hai bộ kiểm thử Godot đạt. Mô phỏng 10.000 trận mỗi ô cho người mở trận thắng 52–60% khi đấu gương bắn thường. Theo dõi Công–Nhanh khi trúng cao hoặc cùng dùng +2. Bước kế tiếp là Delay, đồng hồ và luật kết thúc. |
| 2026-12-02 | SD-05, SD-06, SD-07 | Review vòng lượt, sát thương và đạo cụ trên `1a021a2`, đối chiếu Gunny PC/DDTank, mô phỏng lớp luật. [Báo cáo](docs/design/gameplay-review-1v1.md) | Hai bộ kiểm thử đạt. +2 bị +1 áp đảo, +1 + x3 (+ Nộ) hạ trong 2 loạt, P1 thắng mọi trận cùng chiến thuật, Băng thưởng bắn trượt. Định hướng mới: chỉ số, Delay, địa hình bị phá như Gunny. Đã dùng kết quả để xây bản thiết kế SD-08 đến SD-10. |
| 2026-12-02 | SD-05, SD-06, SD-07 | Rà soát luồng 1v1 cục bộ, tính lượt, gió, lực và đạo cụ trên `main` ở `c619330`. | Hai bộ kiểm thử đạt. Còn đối chiếu mô tả thời hạn Khiên khi bị Băng bỏ lượt, hoàn thiện SD-05 và triển khai PvP qua mạng. |
| 2026-12-02 | SD-02 | Dựng preview, nhận duyệt và tích hợp sảnh trên đảo, phòng 1v1 và HUD trong Godot. | Smoke test, kiểm thử đạo cụ và render 960×540 / 640×360 đạt. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
