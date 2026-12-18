# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

Dọn 2026-12-18: chỉ giữ việc đang chạy, việc treo và nợ còn mở. Chi tiết các mục đã xong tra bằng `git log -p -- MEMORY.md` (bản trước dọn: commit cha của lần dọn này).

### Đang chạy

- **SD-11 · Set Idol và Cầu Thủ (2026-12-18)** — Hai Set nhân vật trọn vẹn thay Set Phi công (rút khỏi Cửa hàng; thân trận mặc định, Áo và Mũ Phi công lẻ giữ). Set không theo khung mẫu: đầu, thân tự do theo dáng, chỉ giữ canvas, điểm chạm đất y1560, cỡ đầu ±10%; không đổi theo giới người chơi; hình trận vẽ riêng sau MB-23 D2. Idol (nữ) qua cổng A, cầm micro. Chiến Tướng gác lại, thay bằng Cầu Thủ (nam, đang sút). [Brief](captures/2026-12-18/set-idol-chien-tuong/BRIEF.md). Cầu Thủ qua cổng A 2026-12-18: dáng chạm bóng, giữ màu và dải lam tươi như concept ([tờ duyệt](captures/2026-12-18/set-idol-chien-tuong/out/set_soccer_striker/concept/GHI-CHU-CONG-A.md)); tiếp: cổng B nháp ingame theo [brief cổng B](captures/2026-12-18/set-idol-chien-tuong/BRIEF-CONG-B.md) (Cầu Thủ trước, Idol sau). Còn mở: tên, giá. [Thiết kế](docs/design/set-idol-va-cau-thu.md) · [bảng cơ chế](docs/skills/skyline-equipment-art/co-che-loai-mon.md)
- **SD-11 · MB-23 · Nhân vật trận chibi v2 (2026-12-18)** — **Đổi hướng (người dùng chốt):** bỏ C0b, C0c; cỡ thân (Q1) và sáu dáng thiết kế bằng dummy trong trận ở D1: khung `skeleton-tran.json` SK1, thân khối màu ghế, đầu là sprite đầu ngang có tóc C0a ở H = 33, thử ba mức thân trên Tàu Mây và Đền Đỉnh Gió 960/640. D2 chốt skeleton, D3 dummy vào trận, D4 Codex vẽ art lên ảnh dummy (cổng A lô thử, cổng B lớp PNG). C0a chốt đầu ngang có tóc; đầu trọc, chớp mắt dời sang D4 (vòng 2 lộ vết ghép: `captures/2026-12-18/mb23-tran/out/c0a-r2/RA-CONG-A1.md`, commit `088d4da`, đã vào `dev`). Kế hoạch sửa trên nhánh `sd-11/mb23-dummy` (worktree `../skyline-duel-mb23-dummy`, cắt từ `dev`), chưa commit. Người dùng chốt D1 do Codex làm (Claude viết brief, rà). [Brief D1](captures/2026-12-18/mb23-tran/BRIEF-D1.md) đã viết (trong worktree): FK ba mức thân từ `xuong_nv0d`, tay giữ MB-19, đầu C0a thu 4× rồi vẽ 0,25, neo `goc_co`, ra `out/d1/`. D1 xong, Claude đã rà ([tờ trình](captures/2026-12-18/mb23-tran/out/d1/GHI-CHU-D1.md)). **Q1 chốt 0,72**, Q4 dải máu dưới chân đã vào `dev` (`6c80749`, đã merge vào nhánh này), Q8 tóc nữ chốt (b): D4 rút đuôi tóc không vượt đường tì (2026-12-18). [Brief D2](captures/2026-12-18/mb23-tran/BRIEF-D2.md) đã viết và commit: skeleton v2 ở 0,72 ra `out/d2/skeleton-tran-v2.json`, nắm dummy khớp `fixed_pose().fist` ≤ 0,5 cho Pháo, Sấm Sét, Boomerang, Lu Gạch (chỉnh `tay_g` bằng IK), giới hạn tóc cho D4, dốc a/b (Q9), sửa filter đầu. Tiếp: Codex chạy D2 khi người dùng ra lệnh, Claude rà. Còn hỏi Q7. [kế hoạch](docs/plan/sd-11-mb23-nhan-vat-tran.md)
- **SD-11 · MB-22 · A6, A4 R2 (2026-12-18)** — A6 Áo Phi công đã vào `dev` (`4adfbb0`). R2 qua cổng B, đã tích hợp và commit trên `sd-11/mb22-nv3`, đã vào `dev`: `Nv1.NV_ART` (id món → khóa lớp `<giới>_<khóa>`, `_back` dưới Áo, `_mask` alpha cắt tóc), bốn món và mảnh mũ Set Phi công. A5 lưu trữ hình front cũ dời lại: `hair_short`/`hat_aviator` front còn dựng icon Set Phi công. Tạm: tóc cũ dưới Mũ Phi công dùng `under_hat`, mũ cũ trên tóc mới chưa cắt (hết khi R3 xong). R3 cổng A: không món nào được duyệt. Ba nón cắt sạch tóc vì prompt chép quy tắc mặt nạ của Mũ Phi công; nón hở cần mặt nạ chỉ cắt tóc trên vành (`open_hat_keep` trong `r3/sua/buoc-1.py`). Sửa từng cặp. Bước 1 là Tóc Vuốt xanh và Mũ Thuyền trưởng: hướng sửa đã duyệt, prompt "R3 · Sửa bước 1" trong `PROMPTS.md` chờ Codex. Chốt 2026-12-18: trang phục không phân giới, món đầu vẽ một PNG dùng chung ([chibi-v2](docs/design/chibi-v2.md#quyết-định-đã-chốt)). Bỏ khóa giới: `gender`/`Catalog.fits` thay bằng `designed_for` + `Catalog.cross_wear_note` (cả Set), Túi và Cửa hàng hiện ghi chú, ô thông tin Cửa hàng giãn theo dòng, Thẻ đổi giới chỉ tháo tóc khi sang nữ (đã vào `dev`). [Tờ duyệt R3](captures/2026-12-18/chibi-v2-rework/out/r3/GHI-CHU-CONG-A.md) R4 mở được (Áo và Mũ Phi công đã qua B). Ảnh `captures/2026-12-18/a4-r2-tich-hop/`. [Bàn giao](captures/2026-12-18/chibi-v2-rework/out/BAN-GIAO.md)
- **SD-11 · MB-22 · Câu hỏi còn mở (2026-12-18)** — Đưa dummy T3r vào trận thật? Bán năm món NV1 không còn nguồn (nón fullface, kính râm, tóc undercut, mặt cổ động viên, mắt xanh), giá bao nhiêu? [Kế hoạch thay avatar cũ](docs/plan/sd-11-mb22-thay-avatar-cu.md) · [quy chuẩn](docs/design/chibi-v2-quy-chuan.md)
- **SD-02 · Hướng art Gunny Mobi (2026-12-17)** — C0c cổng A đã rà, chờ người dùng chọn đá Sân Đấu và gờ HUD. Brief C0–C4 ở `captures/2026-12-17/art-gunny-mobi/`. Lỗi nhỏ NV0e V3 dọn gộp sau: viền mờ chân cằm, khấc ống tay phải nữ, sườn áo trái nữ gợn, hạt vụn chỗ tóc chạm tay nữ, mép ngoài tròng trắng nữ. [Thiết kế](docs/design/art-gunny-mobi.md)
- **SD-20 · Rà soát pháp lý (2026-12-18)** — Commit `1c8760e` trên nhánh `sd-20/ra-phap-ly`, đã merge vào `dev`. Viết [bảng rà](docs/design/ra-soat-phap-ly.md) PL-1 đến PL-16. Tiếp: người dùng duyệt bảng và thứ tự xử lý; còn mở: repo private hay public, rà hình vũ khí so sprite Gunny, 6 PNG trong `captures/2026-12-04/vu-khi-gunny41/`. **Ưu tiên cuối (người dùng chốt 2026-12-18):** không làm, không nhắc trong công việc thường; chỉ mở lại khi có yêu cầu phát hành game công khai.

### Việc treo, chờ người dùng chọn hướng

- **Tài sản hình dừng giữa cổng:** Sân gốc SD-09 chờ cổng A lần 2 ([ghi chú](captures/2026-12-11/sd-09-map-goc/out/skytrain/codex/a/GHI-CHU.md)); Phi Tiêu tạm dừng, cổng B chưa duyệt; Đầu bò Pow cầm tay chờ chọn hướng; Lu Gạch cổng B chờ duyệt ([ghi chú](captures/2026-12-10/vu-khi-lu-gach-minotaur/out/lu-gach/b/GHI-CHU-INGAME.md)); Set hóa thân chờ cổng A ([thiết kế](docs/design/set-hoa-than.md)); chớp nòng riêng cho Lựu Đạn chưa vẽ. Phần thân và tay trong các bản nháp này còn theo Model B, cần làm lại theo MB-23.
- **MB-21 lún thân quỳ:** `GROUND_SINK` 2,0 khít Cầu Vồng nhưng thân quỳ chìm 2,19 trên bệ phẳng; Codex đề xuất 0,75, chờ chốt. Có thể thay bằng skeleton trận MB-23.
- **Luật chưa có mã:** XR-N6 Khảm nạm (`Economy.socket_problem`, `inlay`, `unsocket`, `merge_gems`), sát thương 2v2 GM-18.5–18.8, 2v2 đóng băng, XR-N3/N4/N7. Đang đóng băng theo [ưu tiên gameplay](docs/plan/README.md#đã-chốt). SD-19 tài khoản online chưa bắt đầu.

### Chờ chơi thử

Đã vào `dev`, chỉ còn chơi thử hoặc cân bằng. Ghi phản hồi vào [tiến độ](docs/STATUS.md).

- **Trận:** thước góc cố định và sát thân, cung đè chữ Lv trên dốc, góc khi bò dốc và khi hai nhân vật sát nhau, GM-17 góc và lực (bậc Đền nghiêng 34° làm góc 52° bắn ra 87°), GM-14 chỉnh góc +1/+2, dùng đạo cụ là chốt ngay, Bay dịch chuyển, vùng sát thương theo hố, MB-18.
- **Cân bằng:** Pow Giỏ Đồ 0,5 mỗi viên (còn lệch Túi Vũ Khí, Lựu Đạn 1,5 so 1,3, nhóm một viên thấp 6–13%), Pow nhân và thứ tự x3, bỏ trần ×2,5 (đòn đầy ~909 HP), Pow Pháo 3 viên.
- **Đạo cụ:** Kích nộ, Đổi gió (còn chụp HUD trong trận có ô Đổi gió), khung túi hỗ trợ.
- **Ngoài trận:** NV1 bảy món, ẩn trang phục và Túi Pha F (chữ 640 còn ~7 px), Set Nhẫn Giả Gió, ba màn theo concept cửa hàng, icon dock Sảnh (còn chụp rê chuột), đá C4–C5 và nút Admin, Xưởng (cường hóa, tab Di chuyển, ô bùa, Hợp thành, Dung luyện), Hòm may mắn, Rương Thần Tài FC-2, Cửa hàng, rework phòng chờ, Sảnh đảo nổi.

### Nợ nhỏ

- Vẽ lại icon Bạn bè (Codex, chưa chạy). HUD đổi sang tông Phòng chờ cần concept trước.
- `ui/equipment.gd` còn nhánh `is_shop` cũ. Tooltip quần áo ở Túi chưa có dòng "Nếu mặc".
- Rương Thần Tài thiếu nhóm đồ so với DDTank (mục "Đồ còn thiếu" của kế hoạch SD-18).
- `tools/captures/probe_args.gd` chưa quyết giữ hay bỏ. Bảy PNG nguồn Boomerang chưa nén (16 MB) nằm trong lịch sử `main`.
- Thừa chờ quyết: đường vẽ trước Model B trong `profile_avatar_art.gd`, `hub-ben-may.png`, `ben-may.png`.

### Môi trường

- Máy Linux `/home/f1` (từ 2026-12-07): Godot 4.7.2 chính thức ở `~/.local/opt/godot/` (liên kết `~/.local/bin/godot`), Xvfb giải nén từ `apt-get download` ở `~/.local/opt/xvfb/` (không cần sudo). Trước đó các phiên tải Godot vào `/tmp` nên mất sau mỗi lần khởi động lại. Quay hoặc chụp: `env -u WAYLAND_DISPLAY PATH=~/.local/opt/xvfb/usr/bin:$PATH xvfb-run -a -s "-screen 0 1920x1080x24 -nolisten tcp -xkbdir ~/.local/opt/xvfb/usr/share/X11/xkb" godot --display-driver x11 --audio-driver Dummy --path . --script <kịch-bản> -- <thư-mục>`; thêm `--fixed-fps 30 --write-movie <tệp>.avi` để quay video. Không có ffmpeg. Máy WSL: Godot ở `/home/gbx/.local/bin/godot`; `tools/capture-script.sh` lỗi CRLF khi chạy bằng `sh`.
- Nhánh và worktree đang mở: xem `git worktree list`. Tra [bảng Màn hiện hành](docs/workflow/ui-refactor.md#màn-hiện-hành) trước khi sửa giao diện.

## Làm gần đây

- **2026-12-18 · SD-11 · Cầu Thủ Cổng A** — Trình hai dáng sút tự do. Kèm lớp trọn RGBA, tờ đối chiếu bộ mặc định và Idol, tờ biên và bản thu 960/640. Dừng chờ duyệt. [Tờ duyệt](captures/2026-12-18/set-idol-chien-tuong/out/set_soccer_striker/concept/GHI-CHU-CONG-A.md)
- **2026-12-18 · SD-02 · Huy hiệu máu dưới chân** — Nhánh `sd-02/mau-duoi-chan` (worktree `../skyline-duel-mau-duoi-chan`) từ `dev`. MB-23 Q4 chốt theo DDTank41 `GameLiving.as`: thanh máu cách chân 9 px, nhãn "P1 Lv12" dưới thanh, bỏ vòng P1, `KNEEL_HUD_RISE` và nhánh mũ; sát nhau thì cụm người không tới lượt hạ một hàng. Commit `b3a1ce0`, đã merge vào `dev` và push. Ảnh `captures/2026-12-18/mau-duoi-chan/sau/` của worktree. Còn: chơi thử. [Ghi chú](docs/design/hub-and-hud.md#huy-hiệu-máu-dưới-chân-sd-02-mở-2026-12-18)
- **2026-12-18 · SD-11 · MB-22 · A7 chân dung HUD** — Commit `e24808c`, fast-forward vào `dev` và push; nhánh `sd-11/mb22-a7` và worktree đã xóa. `ui/match_hud.gd`: `portrait_look`, `_draw_portrait` qua `Nv1.draw`, dải SK1 y170–780; bỏ nhãn P1/P2 ở hai ô cụm giữa (người dùng chốt), tên + vũ khí chỉ ở thẻ Đang bắn. Người dùng đã duyệt ảnh `captures/2026-12-18/a7/` (checkout chính). `head_front` chưa lưu trữ được (StyleB, fit.json). [A7](docs/plan/sd-11-mb22-thay-avatar-cu.md#4-các-bước)
- **2026-12-18 · SD-15 · Lưới bảng chỉ số Túi và thẻ Nhân vật** — Nhánh `sd-15/chi-so-luoi` (worktree `../skyline-duel-chiso`). Phương án A: giữ bố cục Gunny, nhãn một dòng căn trái, ô số 42 px, thanh có nhãn trong, Lực chiến ô vàng, xem trước bằng ô tô màu + ▲/▼, thẻ Nhân vật cùng tên và có Lực chiến. `ui_smoke_client` đạt. Đã duyệt, commit `a6aa770`, merge vào `dev`. [F6](docs/plan/sd-15-bag-info-ui.md#f6--lưới-bảng-chỉ-số-và-lực-chiến-2026-12-18)
- **2026-12-18 · SD-11 · Mẫu prompt trang bị theo chibi v2** — Nhánh `sd-11/v2-prompt-chuan`. Khóa phong cách, mẫu Áo, mẫu Tóc/Nón/Kính, skill trang bị, mẫu brief, quy trình yêu cầu trỏ về [quy chuẩn chibi v2](docs/design/chibi-v2-quy-chuan.md); Model B chỉ còn cho vũ khí và hình trận tới MB-23. Người dùng hỏi về 3D: chưa chuyển, mở lại khi số món lên vài chục.

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
