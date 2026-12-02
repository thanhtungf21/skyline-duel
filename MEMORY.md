# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **SD-11 · Ngoại hình trang bị** — Rig và phản ứng trong trận đã commit ở `54a9977`. Khi chỉnh tai Mũ Phi công, dùng [skill `skyline-equipment-art`](docs/skills/skyline-equipment-art/SKILL.md) để trình preview trên đầu gốc và nghiệm thu vị trí đeo theo mẫu duyệt.

- **SD-11 · Cửa hàng, Túi và Nhân vật** — Đã tích hợp vào Godot cùng Xưởng, Nạp Xu mô phỏng và giảm chuyển động. Ví local v2 giữ bản ghi thưởng và giao dịch. Đã kiểm tra migration v1 và render hai kích thước. Còn thử export web và triển khai kho online P5. [Thiết kế và ảnh](docs/design/hub-and-hud.md#preview-sd-11--cửa-hàng-túi-và-nhân-vật)
- **Vừa xong** — G22 chạy trong Godot và mô phỏng. Bằng AGI thì bốc thăm người mở trận theo seed. Loạt đầu giữ đủ sát thương, và bốc thăm dùng luồng riêng với gió. Hai bộ kiểm thử Godot 4.7.2 đạt. [Luật hiện hành](docs/rules/match-flow.md) · [Demo và dữ liệu](docs/plan/sd-05-demo-data.md)
- **Bước kế tiếp** — Làm đồng hồ, giới hạn và kết quả SD-05 song song Delay SD-08. Sau đó thử hố ở Bến Mây, thêm bộ mẫu chỉ số, cân lại đạo cụ rồi khóa dữ liệu trước SD-06. Smoke test và kiểm thử đạo cụ hiện hành đạt trên Godot 4.7.2. [Trình tự](docs/plan/sd-05-demo-data.md#trình-tự-đưa-vào-game)
- **SD-11 · Bước kế tiếp** — Rig xếp lớp và hoạt ảnh (phương án B) đã chạy trên nhánh `sd-11/xep-lop-hoat-anh`, đi cùng giao diện SD-11. Rig có luật gắn phụ kiện, mũ nghiêng quanh trán, kính trên tóc mái và lõi ẩn mũ/kính (`Rig.hidden`). Đã kiểm tra lắc đầu theo kết quả phát bắn và hoạt ảnh Bay theo đúng người bắn. Còn chờ duyệt công tắc ở màn Trang bị + lưu `hidden_slots`, vẽ lại Mũ Phi công, chơi thử và quay video Gunny. [Mũ, tóc và ẩn đồ](docs/design/avatar-layering-and-animation.md#10-mũ-tóc-và-ẩn-đồ) [Đã triển khai](docs/design/avatar-layering-and-animation.md#9-đã-triển-khai) Bản local P1–P2 có 25 mẫu. Thử lưu khi export web. Nối chỉ số trong P3 sau SD-10 bước 3, rồi chốt E4 trước kho online P5. [Trang bị local](docs/plan/sd-11-equipment-preparation.md#bản-local)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

| Ngày | Hạng mục | Đã làm | Xác minh hoặc việc còn lại |
| --- | --- | --- | --- |
| 2026-12-02 | SD-11 | Chuyển phần rig đang làm sang nhánh SD-11, sửa phản ứng Băng/Bay theo kết quả và gắn hiệu ứng Bay vào đúng ghế. | Ba bộ test đạt. Test bắt được neo Kính Tròn dịch 80 px atlas. Đã xem hai đạo cụ ở 960×540 và 640×360. Đã thêm skill duyệt preview trang bị. Còn chỉnh tai Mũ Phi công. [Bàn giao](docs/STATUS.md#bàn-giao) |
| 2026-12-02 | SD-11 | Triển khai rig xếp lớp phương án B: mũ trước/sau và cắt tóc theo vành, đuôi tóc sau thân, tay cầm súng xoay theo góc ngắm có khớp vai, 4 biểu cảm, 15 trạng thái hoạt ảnh nối từ sự kiện trận, preview sảnh/phòng/Trang bị thở và nhún khi đổi đồ. [Đã triển khai](docs/design/avatar-layering-and-animation.md#9-đã-triển-khai) | `ui_smoke`, `match_rules_items`, `avatar_layers` đạt trên Godot 4.7.2. Đã xem tờ mẫu 42 ô và render 960×540, 640×360. Còn chơi thử và đối chiếu video Gunny. Giảm chuyển động đã có trong Cài đặt. |
| 2026-12-02 | SD-11 | Tích hợp Cửa hàng, Túi, Nhân vật, Xưởng, ví và cài đặt vào sảnh Godot. [Bàn giao](docs/STATUS.md#bàn-giao) | Smoke, luật đạo cụ và rig đạt. Đã xem sáu màn ở 960×540, 640×360. Nạp mô phỏng, kho online thuộc P5. |
| 2026-12-02 | SD-11 | Triển khai rig, màn Trang bị local, 25 mẫu ImageGen và lưu hồ sơ. Bộ đã lưu theo P1 từ sảnh vào trận. [Trang bị local](docs/plan/sd-11-equipment-preparation.md#bản-local) | Smoke test và luật đạo cụ đạt. Đã kiểm tra lưu/mở lại, bản dự phòng và render 960×540, 640×360. Còn lưu trên web, P3 sau SD-10 và P5 sau SD-06. |
| 2026-12-02 | SD-08, SD-10 | Áp dụng G22 trong trận local. AGI cao hơn mở trận. Khi bằng AGI, seed bốc thăm và loạt đầu giữ đủ sát thương. G21 và các bộ mẫu ghi ở [SD-10](docs/plan/sd-10-stats.md). | Hai bộ kiểm thử Godot đạt. Mô phỏng 10.000 trận mỗi ô cho người mở trận thắng 52–60% khi đấu gương bắn thường. Theo dõi Công–Nhanh khi trúng cao hoặc cùng dùng +2. Bước kế tiếp là Delay, đồng hồ và luật kết thúc. |

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
