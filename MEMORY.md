# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

Chỉ ghi việc còn mở. Các bước đã xong tra bằng `git log -p -- MEMORY.md docs/STATUS.md`.

- **SD-14 · SD-02 · Tia đỏ admin và chuyển động HUD** — Đã chạy test và quay video trên máy `/home/f1` ngày 2026-12-07 (`captures/2026-12-07/hud-motion/`, kịch bản `tools/captures/hud_motion_record.gd`). Chờ người dùng xem video và duyệt; sau đó chụp ảnh 960×540 và 640×360 để lưu vào `screenshots/`.
- **SD-02 · Sảnh bản đồ đảo nổi** — Đã tích hợp local (2026-12-07): `ui/lobby.gd`, `ui/player_menu.gd`, `ui/lobby_hud.gd`, `ui/lobby_map.json`, `art/lobby_map*`. UI smoke đạt. Chờ người dùng chơi thử trên desktop; sau đó chụp lại 960 và 640 bằng `captures/2026-12-07/sanh-ban-do/out/tich-hop/capture.gd` và lưu ảnh nghiệm thu vào `screenshots/sd-02/`. [Sảnh chính](docs/design/hub-and-hud.md#sảnh-chính)
- **SD-11 · Mũ Thuyền trưởng (đang ở bước 3)** — Concept F đã duyệt; sprite `art/equipment/body/chuan/hat_captain_{side,front}.png` và nhánh vẽ `StyleB` (gốc ngang (254,242), chính diện (402,297)) đã vào commit `2261793`. Mũ **vẫn ẩn** trong `Catalog.HIDDEN_HATS`. Tiếp trên WSL: `godot --headless --path . --import`, chạy `tools/captures/sd11_captain_hat.gd`, trình ba ảnh (detail, 960, 640) cho người dùng duyệt. Sau duyệt mới sang bước 4: bỏ khỏi `HIDDEN_HATS`, chạy `avatar_layers` và `ui_smoke`, cập nhật [body size chuẩn](docs/design/body-size-chuan.md). Script dựng sprite nằm trong `captures/2026-12-07/sd11-mu-thuyen-truong/` (không commit).
- **SD-11 · Mũ Bưu tá (đang ở bước 3, tạm gác)** — Concept B và tọa độ đã duyệt (gốc ngang (248,279), chính diện (418,318)). Code nằm trên **nhánh nháp `draft/sd-11-mu-buu-ta`** (commit `eb6e6c5`), chưa vào nhánh này vì mũ đang hiện cho người chơi. Làm tiếp trên WSL: `git switch draft/sd-11-mu-buu-ta`, `godot --headless --path . --import`, chạy `tools/captures/sd11_courier_hat.gd`, trình ba ảnh. Sau duyệt: hỏi rồi đưa commit sang nhánh này (dòng MEMORY trên nhánh nháp đã cũ, giữ bản ở đây), chạy `avatar_layers` và `ui_smoke`, sửa dòng atlas trong [body size chuẩn](docs/design/body-size-chuan.md). Script dựng sprite ở `captures/2026-12-07/sd11-mu-buu-ta/` (máy `/home/f1`, không commit).
- **SD-11 · Các mũ còn lại** — Trinh sát, La bàn vẫn ẩn, chưa có lớp đầu B. Mũ NY dùng tạm lớp tóc dưới mũ Phi công; cắt tóc riêng nếu muốn tóc lộ nhiều hơn. P2 mặc định không đội mũ.
- **SD-11 · Chuyển model B** — Còn ẩn: Tóc Buộc, Tóc Bạc xéo và các set chưa chuyển; model nữ B và đổi giới tính chưa xong; trang phục mặc định B nam còn chờ Codex làm lại tờ đứng (thân ngắn). Làm theo [kế hoạch model B](docs/plan/sd-11-model-b-migration.md) và [quy chuẩn tọa độ](docs/design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b).
- **SD-07 · SD-11 · Vũ khí và đạo cụ** — Băng/Lựu Đạn đã tích hợp, còn kiểm render. Teleport tia xanh còn chơi thử. Pow Pháo 3 viên đã chốt nhưng luật vẫn 1 viên ([quyết định](docs/plan/sd-11-equipment.md#ba-vũ-khí-chính-của-demo)).
- **SD-12 · GM-14 chỉnh góc +1/+2** — Đã làm 2026-12-08 (luật, arena, HUD tối thiểu, test, render). Còn chơi thử: +2 có quá mạnh không, nhịp 1 giây có đủ để chỉnh không. Kế hoạch ở `docs/plan/sd-12-gunny-mechanics.md#gm-14`.
- **Chờ người dùng** — Duyệt preview Áo Tù trưởng Cuồng Nộ và thiết kế Xưởng rèn; chơi thử HUD nổi khối, chuyển lượt, phòng Công bằng, Túi SD-15. Danh sách đầy đủ ở bảng [tiến độ](docs/STATUS.md).
- **Quy trình tài sản hình** — Mọi món đeo đi đủ bốn bước, dừng chờ trả lời ở mỗi bước: concept chính diện và góc ngang → duyệt → phân tích tọa độ → ảnh chụp Godot sau xử lý → duyệt → code. Ghi chú "cho phép tự duyệt" trước đây không thay được bước duyệt concept. [Hai cổng duyệt](docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau)
- **Môi trường** — Máy Linux `/home/f1` (từ 2026-12-07): Godot 4.7.2 chính thức ở `~/.local/opt/godot/` (liên kết `~/.local/bin/godot`), Xvfb giải nén từ `apt-get download` ở `~/.local/opt/xvfb/` (không cần sudo). Trước đó các phiên tải Godot vào `/tmp` nên mất sau mỗi lần khởi động lại. Quay hoặc chụp: `env -u WAYLAND_DISPLAY PATH=~/.local/opt/xvfb/usr/bin:$PATH xvfb-run -a -s "-screen 0 1920x1080x24 -nolisten tcp -xkbdir ~/.local/opt/xvfb/usr/share/X11/xkb" godot --display-driver x11 --audio-driver Dummy --path . --script <kịch-bản> -- <thư-mục>`; thêm `--fixed-fps 30 --write-movie <tệp>.avi` để quay video. Không có ffmpeg. Máy WSL: Godot ở `/home/gbx/.local/bin/godot`; `tools/capture-script.sh` lỗi CRLF khi chạy bằng `sh`.
- **Nhánh** — Đang làm trên `sd-11/tho-va-trung-don`; các commit sau PR #6 chưa vào `main`. `tools/captures/probe_args.gd` (script in tham số để thăm dò) đã được commit ở `7198ee3`, chưa quyết giữ hay bỏ.

## Làm gần đây

- **2026-12-08 · SD-12** — GM-14 xong: +1/+2 rời nòng mỗi 1 giây (đạn bay chồng), ↑/↓ và mặt số chỉnh góc viên kế, lực và hướng khóa. Bỏ khoảng dừng 0,2 giây giữa viên, vệt đạn tách theo viên. Smoke chạy trên bản sao sạch vì phiên khác đang sửa Xưởng (`economy.gd`, `forge_*`).
- **2026-12-07 · SD-02** — Tích hợp sảnh bản đồ và HUD biểu tượng, UI smoke đạt, chờ chơi thử. Review Cổng B: thêm font Baloo 2 (OFL), nhãn chữ nổi không nền, HUD biểu tượng (cột phải, dock đáy, Đấu ngay); UI smoke đạt; đã duyệt lượt 2. Trước đó: dựng Cổng B sảnh bản đồ theo concept lượt 2 đã duyệt. Sửa mép trời, tách chín công trình và chụp sáu ảnh Godot ở 960×540 và 640×360. UI smoke đạt trên sảnh hiện hành. Chờ duyệt Cổng B.
- **2026-12-07 · SD-14 · SD-02** — Tia đỏ admin (B) và chuyển động HUD (phương án 2) đã code, chưa chạy test/render. Gió: cắt nấc của Gunny trùng `roundi` ở mọi nấc, không cần sửa.
- **2026-12-07 · SD-11** — Mũ Thuyền trưởng: concept F duyệt, đã đưa vào code (vẫn ẩn), chờ chụp Godot trên WSL. Mũ Bưu tá: concept B duyệt, code trên nhánh nháp, chờ chụp.
- **2026-12-05 · SD-11** — Giữ mũ NY, ẩn mũ Trinh sát, La bàn và Thuyền trưởng; rig và UI smoke đạt, xem Túi/trận hai cỡ.

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
