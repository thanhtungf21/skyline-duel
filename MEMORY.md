# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

Chỉ ghi việc còn mở. Các bước đã xong tra bằng `git log -p -- MEMORY.md docs/STATUS.md`.

- **SD-14 · SD-02 · Tia đỏ admin và chuyển động HUD (chưa kiểm)** — Code ở `battle/match_rules.gd` (`aim_path`, tham số `trace` của `_aim_impact`), `battle/arena.gd` (`_update_admin_path`, `_draw_admin_path`), `ui/match_hud.gd` (`_track_trail`, `_slide_in_plate`, `_pop_in`, `_animate_rewards`), `ui/match_dock_art.gd` (vệt trễ). Trên WSL: `godot --headless --path . --script res://tests/match_rules_items.gd` và `ui_smoke.gd --fixed-fps 60`, sửa lỗi phân tích cú pháp nếu có, rồi chụp trận, phòng tập và màn kết quả ở hai cỡ cho người dùng xem.
- **SD-11 · Mũ Thuyền trưởng (đang ở bước 3)** — Concept F đã duyệt; sprite `art/equipment/body/chuan/hat_captain_{side,front}.png` và nhánh vẽ `StyleB` (gốc ngang (254,242), chính diện (402,297)) đã vào commit `2261793`. Mũ **vẫn ẩn** trong `Catalog.HIDDEN_HATS`. Tiếp trên WSL: `godot --headless --path . --import`, chạy `tools/captures/sd11_captain_hat.gd`, trình ba ảnh (detail, 960, 640) cho người dùng duyệt. Sau duyệt mới sang bước 4: bỏ khỏi `HIDDEN_HATS`, chạy `avatar_layers` và `ui_smoke`, cập nhật [body size chuẩn](docs/design/body-size-chuan.md). Script dựng sprite nằm trong `captures/2026-12-07/sd11-mu-thuyen-truong/` (không commit).
- **SD-11 · Mũ Bưu tá (đang ở bước 3, tạm gác)** — Concept B và tọa độ đã duyệt (gốc ngang (248,279), chính diện (418,318)). Code nằm trên **nhánh nháp `draft/sd-11-mu-buu-ta`** (commit `eb6e6c5`), chưa vào nhánh này vì mũ đang hiện cho người chơi. Làm tiếp trên WSL: `git switch draft/sd-11-mu-buu-ta`, `godot --headless --path . --import`, chạy `tools/captures/sd11_courier_hat.gd`, trình ba ảnh. Sau duyệt: hỏi rồi đưa commit sang nhánh này (dòng MEMORY trên nhánh nháp đã cũ, giữ bản ở đây), chạy `avatar_layers` và `ui_smoke`, sửa dòng atlas trong [body size chuẩn](docs/design/body-size-chuan.md). Script dựng sprite ở `captures/2026-12-07/sd11-mu-buu-ta/` (máy `/home/f1`, không commit).
- **SD-11 · Các mũ còn lại** — Trinh sát, La bàn vẫn ẩn, chưa có lớp đầu B. Mũ NY dùng tạm lớp tóc dưới mũ Phi công; cắt tóc riêng nếu muốn tóc lộ nhiều hơn. P2 mặc định không đội mũ.
- **SD-11 · Chuyển model B** — Còn ẩn: Tóc Buộc, Tóc Bạc xéo và các set chưa chuyển; model nữ B và đổi giới tính chưa xong; trang phục mặc định B nam còn chờ Codex làm lại tờ đứng (thân ngắn). Làm theo [kế hoạch model B](docs/plan/sd-11-model-b-migration.md) và [quy chuẩn tọa độ](docs/design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b).
- **SD-07 · SD-11 · Vũ khí và đạo cụ** — Băng/Lựu Đạn đã tích hợp, còn kiểm render. Teleport tia xanh còn chơi thử. Pow Pháo 3 viên đã chốt nhưng luật vẫn 1 viên ([quyết định](docs/plan/sd-11-equipment.md#ba-vũ-khí-chính-của-demo)).
- **Chờ người dùng** — Duyệt preview Áo Tù trưởng Cuồng Nộ và thiết kế Xưởng rèn; chơi thử HUD nổi khối, chuyển lượt, phòng Công bằng, Túi SD-15. Danh sách đầy đủ ở bảng [tiến độ](docs/STATUS.md).
- **Quy trình tài sản hình** — Mọi món đeo đi đủ bốn bước, dừng chờ trả lời ở mỗi bước: concept chính diện và góc ngang → duyệt → phân tích tọa độ → ảnh chụp Godot sau xử lý → duyệt → code. Ghi chú "cho phép tự duyệt" trước đây không thay được bước duyệt concept. [Hai cổng duyệt](docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau)
- **Môi trường** — Máy WSL: Godot 4.7.2 ở `/home/gbx/.local/bin/godot`, Xvfb và Xauth chạy được; `tools/capture-script.sh` lỗi CRLF khi chạy bằng `sh`, gọi thẳng `xvfb-run -a godot --display-driver x11 --audio-driver Dummy --path . --script <kịch-bản> -- <thư-mục>`. Máy Linux `/home/f1` không có Godot/Xvfb: chỉ dựng ảnh bằng Python, test và chụp phải làm trên WSL.
- **Nhánh** — Đang làm trên `sd-11/tho-va-trung-don`; các commit sau PR #6 chưa vào `main`. `tools/captures/probe_args.gd` (script in tham số để thăm dò) đã được commit ở `7198ee3`, chưa quyết giữ hay bỏ.

## Làm gần đây

- **2026-12-07 · SD-14 · SD-02** — Tia đỏ admin (B) và chuyển động HUD (phương án 2) đã code, chưa chạy test/render. Gió: cắt nấc của Gunny trùng `roundi` ở mọi nấc, không cần sửa.
- **2026-12-07 · SD-11** — Mũ Thuyền trưởng: concept F duyệt, đã đưa vào code (vẫn ẩn), chờ chụp Godot trên WSL. Mũ Bưu tá: concept B duyệt, code trên nhánh nháp, chờ chụp.
- **2026-12-05 · SD-11** — Giữ mũ NY, ẩn mũ Trinh sát, La bàn và Thuyền trưởng; rig và UI smoke đạt, xem Túi/trận hai cỡ.
- **2026-12-05 · SD-11** — Tích hợp Mào Tù Trưởng cùng ba tóc model B và quy tắc tọa độ phụ kiện.
- **2026-12-04 · SD-07** — Tích hợp teleport tia xanh, Băng và Lựu Đạn; còn kiểm render Băng/Lựu Đạn.

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
