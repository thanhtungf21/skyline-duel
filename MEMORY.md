# Bộ nhớ dự án Skyline Duel

Đọc [tiến độ](docs/STATUS.md) để biết tình trạng các hạng mục. Dùng trang này để nối tiếp công việc trên nhánh đang mở.

## Tiếp tục từ đây

- **SD-11 · Mũ Thuyền trưởng 2026-12-07** — Concept F đã duyệt (bước 1), tọa độ đã phân tích (bước 2). Bước 3 đang làm: sprite `art/equipment/body/chuan/hat_captain_{side,front}.png`, `StyleB` vẽ với gốc ngang (254,242), chính diện (402,297), tóc dưới mũ; mũ **vẫn ẩn** trong `Catalog.HIDDEN_HATS`. Tiếp trên WSL: `godot --headless --path . --import`, rồi `tools/capture-script.sh res://tools/captures/sd11_captain_hat.gd` (ảnh detail, 960, 640) và trình người dùng duyệt. Sau duyệt mới sang bước 4: bỏ khỏi `HIDDEN_HATS`, test, tài liệu. Script dựng sprite: `captures/2026-12-07/sd11-mu-thuyen-truong/warp.py`, `stage2.py`.

- **SD-11 · Ẩn bốn mũ** — Đã chặn Trinh sát, La bàn, Thuyền trưởng và mũ thuộc bộ Thuyền trưởng; giữ NY (dùng ID Mây cũ); P2 mặc định không đội mũ. Món cũ vẫn giữ trong hồ sơ, chờ làm lại rig theo quy tắc tọa độ khi tiếp tục.

- **SD-11 · Bốn mũ cũ, người dùng cho phép tự duyệt** — Phải tuân thủ prompt tọa độ: hai góc chung khung đầu, đo ít nhất hai mốc đầu và sai số, mặt nạ tóc cùng khung; chưa có dữ liệu ghép B đáng tin cho cả bốn. `hat_cloud_cap` hiện đã trỏ NY theo thay đổi đang làm, tránh ghi đè. Chưa sửa rig; tiếp tục dựng/đo từng bản ghép từ atlas gốc và kiểm Godot.

- **SD-11 · Mũ NY đã tích hợp** — Thay Mũ Mây, giữ ID `hat_cloud_cap` và chỉ số, cấp trong Túi hồ sơ cũ/mới. Kiểm thử rig/UI PASS, xem Túi và trận 960/640. Dùng lớp tóc dưới mũ Phi công để tránh xuyên; cần xem xét cắt tóc riêng nếu muốn tóc lộ nhiều hơn. Ảnh `captures/2026-12-05/sd11-rework-bon-mu/ny-*.png`.

- **SD-11 · Bốn mũ cũ** — Người dùng xác nhận Mây, Trinh sát, La bàn, Thuyền trưởng và yêu cầu chỉnh cơ chế atlas. Mây cũ đã bị thay dữ liệu bằng NY trong cây làm việc hiện tại; Trinh sát/La bàn chưa mở rig B; Thuyền trưởng dùng atlas profile khác. Cần dựng preview trên cơ sở atlas gốc, đối chiếu mốc trước khi thay vị trí trong rig.

- **SD-11 · Mũ Thuyền trưởng góc ngang** — Rà theo ảnh người dùng: `_atlas_hat` trộn mốc sọ/cổ atlas cũ với tỷ lệ đầu B; chưa thể suy ra sai số 16 đơn vị trận từ hai mốc khác hệ tọa độ; cần đo trên bản ghép. Cần dựng bản so sánh và kiểm mốc, che tóc, hai hướng trên Godot; chờ duyệt trước đổi rig.

- **SD-11 · Mũ NY thử Godot** — Đã tạo ảnh ghép theo hai concept và tờ Godot 960/640 trong `captures/2026-12-05/sd11-rework-bon-mu/ny-*-probe.png`; fit_check hai góc OK. Điểm căn còn ước lượng, chưa đo sai số mốc thứ ba, phối tóc hay cảnh trận thật; chưa đủ cổng B, chưa tích hợp.

- **SD-11 · Mũ NY cổng B** — Người dùng duyệt concept hai góc và giao triển khai. Tách thử bằng imagegen đổi khung: ngang 1618×972 thay vì 1479×1464, thẳng 1536×1024 thay vì 1705×1625, fit_check FAIL; thẳng có quầng. Ảnh thử trong `captures/2026-12-05/sd11-rework-bon-mu/`. Cần map mốc từ concept, so bản ghép rồi render Godot và chờ duyệt cổng B trước tích hợp.

- **SD-11 · Mũ NY** — Người dùng đưa ảnh tham chiếu mũ nhìn ngang: mặt bên chiếm chính, lưỡi nhô theo hướng mặt. Đã dựng `captures/2026-12-05/sd11-rework-bon-mu/ny-concept-ngang-v4.png`, chờ phản hồi; chưa đo mốc hoặc tích hợp.

- **SD-11 · Mũ NY** — Góc ngang v2 bị trả: mũ phải thẳng theo góc mặt. Đã thử `captures/2026-12-05/sd11-rework-bon-mu/ny-concept-ngang-v3.png`, chờ duyệt, chưa kiểm mốc; chính diện đã được chấp nhận.

- **SD-11 · Mũ NY** — Chính diện được chấp nhận; góc ngang bị báo lệch, đã dựng lại `captures/2026-12-05/sd11-rework-bon-mu/ny-concept-ngang-v2.png`, chờ phản hồi. Chưa đủ cổng A, chưa đo fit hay tích hợp.

- **SD-11 · Mũ lưỡi trai NY** — Người dùng đổi hướng: bỏ Mũ Mây, thay mũ NY. Hai concept thô ở `captures/2026-12-05/sd11-rework-bon-mu/ny-concept-*.png` chờ phản hồi; chưa đủ cổng A, chưa dựng bản nháp ingame, chưa tích hợp.

- **SD-11 · Mũ Mây** — Người dùng chấp nhận góc chính diện, báo góc ngang lệch. Đã dựng lại `captures/2026-12-05/sd11-rework-bon-mu/may-concept-ngang-v2.png`, chờ phản hồi; chưa duyệt đủ cổng A, chưa tách sprite hay tích hợp.

- **SD-11 · Rework bốn mũ** — Mây, Trinh sát, La bàn chưa mở trong bảng rig B; Thuyền trưởng ghép atlas và từng ghi nhận tụt. Hai concept Mây thô trong `captures/2026-12-05/sd11-rework-bon-mu/`, chưa đủ cổng A, chưa duyệt; tiếp tục kiểm mốc, phối tóc, vùng che và cỡ chơi.

- **SD-11 · Tóc Rối nâu** — Đã tích hợp sau duyệt, cấp trong Túi cho hồ sơ cũ và mới. Kiểm thử rig và UI đạt, ảnh Túi/trận trong `captures/2026-12-05/sd11-toc-mu-gioi-tinh/integrated-*-hair_tousled-*.png`. Mũ Bưu tá và Thuyền trưởng còn tụt trong trận.

- **SD-11 · Mào Tù Trưởng** — Tích hợp sau duyệt, ID `hat_chieftain`, cấp trong Túi cho hồ sơ cũ và mới. Mũ ngoại hình không cộng chỉ số, dùng hai sprite duyệt cùng gốc đo, tắt tóc khi đội và tắt nét tai ở góc ngang Model B. Ảnh rig tích hợp hai cỡ trong `captures/2026-12-05/mao-tu-truong/`; kiểm rig đạt.

- **SD-11 · Tích hợp tóc model B** — Tóc Nâu cúp (Bob) đã có trong Túi cả hồ sơ cũ và mới. Vuốt xanh mua tại Cửa hàng 100 Xu khóa. Cả hai dùng sprite B và icon từ lớp chính diện; test rig/UI đạt, ảnh Túi/trận Xvfb ở `captures/2026-12-05/sd11-toc-mu-gioi-tinh/integrated-*.png`. Rối nâu là concept kế tiếp; Tóc Buộc và Tóc Bạc xéo từ atlas cũ vẫn ẩn. Mũ Bưu tá/Thuyền trưởng tụt trong trận, ảnh mũ Phi công còn lọn nâu.

- **SD-11 · Tọa độ trang bị model B** — Prompt tóc, mũ, kính dùng chung tọa độ đầu ở từng góc. Preview ngoại hình dùng cùng lớp và phép ghép với game. Prompt áo/vũ khí dùng mốc theo tư thế. Đã kiểm cấu hình và kích thước ảnh vùng. Các món atlas cũ cần chuyển khi có hình mới.

- **SD-11 · Tọa độ tóc model B** — Người dùng yêu cầu tóc và đầu cùng hệ tọa độ từ khâu thiết kế. Đã ghi khung gốc, mốc, vùng cắt và phép chuyển sang texture tại [body size chuẩn](docs/design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b), cập nhật prompt. `fit_check` chỉ chứng minh khung/biên, không chứng minh tóc vừa đầu; cần dựng lại hai kiểu đã duyệt trên cùng khung và kiểm render trước khi tích hợp.

- **SD-11 · Căn tóc 2026-12-05** — Nguyên nhân ảnh thử là hai lớp tách rời không chung khung/gốc ma-nơ-canh, còn script ghép áp cùng phép phóng 1,16 và độ lệch ước lượng. Đã thử biến đổi riêng và render lại `captures/2026-12-05/sd11-toc-mu-gioi-tinh/hair-fit-probe.png`; chưa kiểm mặt trước, mũ, cỡ chơi hoặc tích hợp rig. Không kết luận ma-nơ-canh lỗi.

- **SD-11 · Godot WSL 2026-12-05** — `/home/gbx/.local/bin/godot` 4.7.2, Xvfb và Xauth đã hoạt động. Ảnh ghép sơ bộ `captures/2026-12-05/sd11-toc-mu-gioi-tinh/hair-fit-probe.png` cho thấy hai tóc còn hở quanh đầu; cần căn, kiểm mũ và render trước khi nối rig. `tools/capture-script.sh` lỗi CRLF khi chạy WSL; chạy trực tiếp `xvfb-run` thành công.

- **SD-11 · Tích hợp tóc** — Người dùng yêu cầu tích hợp trực tiếp bob và vuốt xanh. Đã tạo lớp tóc trong suốt hai góc trong `captures/2026-12-05/sd11-toc-mu-gioi-tinh/`; `fit_check` lớp ngang FAIL sai khung 1261×1247 so với 1479×1464. Chưa nối rig hoặc mở trong Túi: cần căn ma-nơ-canh và kiểm che mũ trên Godot WSL.

- **SD-11 · Quy tắc chung trang bị** — Người dùng cho phép triển khai quy tắc tóc, mũ, áo, kính và các món khác: phù hợp ma-nơ-canh đã chốt; che/lộ theo thiết kế. Prompt, body size và cấu hình kiểm vùng tóc/mũ đã cập nhật; vùng mặt/tai là thông tin, kiểm lỗi khung giữ nguyên. `fit_check --self-test` PASS.

- **SD-11 · Tiêu chí tóc/tai** — Người dùng chốt tóc chỉ cần phù hợp ma-nơ-canh; che hay lộ tai không quan trọng. Prompt, thiết kế và `fit_check` đã cập nhật: tai là số liệu tham khảo, không cảnh báo. Tự kiểm công cụ PASS.

- **SD-11 · Tóc che tai 2026-12-05** — Căn bob theo vùng mặt không che vẫn FAIL 9,01 > 6; cần xử lý khung trước bản nháp ingame. Quy tắc tai xem dòng trên.

- **SD-11 · Tóc nam 2026-12-05** — Người dùng duyệt hướng tóc vuốt xanh; bob cũng đã duyệt hướng hình. Cả hai còn lỗi căn khung và chưa có bản nháp ingame được duyệt. Đang chuẩn bị tóc nam rối nâu `hair_tousled`.

- **SD-11 · Tóc nam/nữ 2026-12-05** — Người dùng duyệt hướng tóc bob v2 và yêu cầu hai tóc nam, hai tóc nữ; cần làm rõ bob có tính trong hai tóc nữ. Bob còn sai lệch khung 20,49 > 6; tiếp tục căn, kiểm fit và trình cổng B trước tích hợp. Chuẩn bị concept tóc nam vuốt xanh. Model nữ B và đổi giới tính chưa hoàn thiện. Brief `captures/2026-12-05/sd11-toc-mu-gioi-tinh/BRIEF.md`.

- **SD-11 · Icon Tóc ngắn 2026-12-05** — Đã đổi icon từ atlas cũ sang chính lớp tóc model B, giữ nguyên tóc mặc định. Cần kiểm render UI; tóc bob mới vẫn qua hai cổng duyệt.

- **SD-11 · Tóc ngắn 2026-12-05** — Đã xác định tóc ngắn là mặc định của model B: cả ô tóc rỗng và `hair_short` dùng cùng hình, nên mặc/tháo không tạo khác biệt trên avatar. Các tóc khác đang ẩn chờ chuyển model B; chưa sửa hình hoặc quy tắc.

- **SD-11 · Mũ, tóc, giới tính 2026-12-05** — Rà mũ: Phi công dùng khung B; Bưu tá/Thuyền trưởng chính diện còn đặt atlas độc lập, cần so render thực tế. `frame` bị ép nam và chưa có model nữ B duyệt; chưa bật đổi giới tính. Brief hai tóc, hai mũ và hai cổng tại `captures/2026-12-05/sd11-toc-mu-gioi-tinh/BRIEF.md`. Tiếp tục từ cổng A tóc bob và kiểm mũ trong Godot trên màn hình ảo.

- **SD-11 · Tóc và Set 2026-12-05** — Giữ tóc ngắn và ba set nam đã chuyển model B; các mẫu chưa tương thích tiếp tục ẩn khỏi Túi/Cửa hàng và không áp từ hồ sơ cũ. Đã mở rộng kiểm thử bao quát danh mục; tiếp tục chuyển từng mẫu theo [kế hoạch](docs/plan/sd-11-model-b-migration.md) và hai cổng duyệt.

- **Bàn giao nhánh 2026-12-05** — `sd-11/tho-va-trung-don` tại `619fcca`, đồng bộ với nhánh remote cùng tên; các commit sau PR #6 chưa có bằng chứng đã vào `main`. `tools/captures/probe_args.gd` chưa được Git theo dõi, là script in tham số để thăm dò; chưa xác định cần giữ hay bỏ. Tiếp tục SD-11 theo kế hoạch model B, xử lý Pow Pháo ba viên và kiểm render/chơi thử theo tiến độ.

- **Rà trạng thái duyệt 2026-12-04** — Băng/Lựu Đạn đã duyệt và tích hợp, Bay dùng tia xanh đã duyệt; còn kiểm render sau tích hợp và chơi thử. Preview Áo Tù trưởng, Xưởng và icon Hạt nhân mới vẫn được ghi chờ quyết định nếu tiếp tục. Godot Windows 4.7.2 chạy lại `tests/ui_smoke.gd` và `tests/match_rules_items.gd` headless đều PASS, dù báo lỗi đọc kho chứng chỉ. Các ghi chú bản nháp cũ bên dưới là lịch sử. [Rà hiệu ứng](docs/plan/sd-11-review-bang-bay-luu-dan.md)

- **Rà tài liệu 2026-12-04 (cuối phiên)** — Đối chiếu MEMORY/README/STATUS với mã hiện tại: README đã cập nhật bảng phím (1=+2, 2=×3, 3=+1, 4=+50%, 5=+40%, 6=+30%, 7=+20%, 8=+10%, F=Bay, Băng/Hạt nhân/Khiên bằng nút) và sân mặc định Cầu Vồng. PR #6 đã merge `sd-11/tho-va-trung-don` vào `main` tại `8802652` (hết `d2ee95a`); các commit sau đó đã push lên nhánh làm việc đến `619fcca`, chưa xác nhận đã merge vào `main`. Các dòng "chưa commit" cũ cho ngoại hình ba vũ khí, D1 thân chính diện và Thở khi nằm đã lỗi thời, đã chỉnh.

- **Quyết định 2026-12-04 · Pow Pháo 3 viên** — Người dùng chốt Pow Pháo bắn **3 viên** (trước đó luật hiện 1 viên, 3 viên chỉ là đề xuất ở các bản preview). Việc nợ: đổi luật/hệ số và trình bày Pow Pháo từ 1 sang 3 viên, kèm kiểm thử; Pow Sấm Sét đã 3 tia, cần rà lại độ chồng bó và cú chạm nhỏ/nhạt đã ghi ở review trận thật.

- **Di chuyển sang model B 2026-12-04** — Người dùng yêu cầu dọn model cũ và sửa trang phục cho tương thích model B. Đã làm: `outfit_male_captain` và `outfit_male_scout` nay dùng thân atlas thu về tỉ lệ B với đầu B lớn; mũ captain và courier piece neo lại trên đầu B; 7 kính dùng cơ chế mắt–tai B; `HAIR_IDS` rút về chỉ `hair_short` để ẩn tóc chưa làm; shop item đổi sang `hat_aviator`. Test PASS. Ảnh `captures/2026-12-04/sd11-model-b/`. Tóc bob feedback "hơi ngố" (giảm độ phồng) chờ duyệt cổng 2 lại. Còn nợ: 4 mũ lẻ, 4 áo lẻ, 9 bộ nữ + nam còn lại, 4 tóc → brief Codex theo lượt. [Kế hoạch](docs/plan/sd-11-model-b-migration.md)

- **SD-02 · HUD:** Đã tích hợp HUD nổi khối. Thể lực xanh mảnh có vạch, Máu đỏ dày, số giữa thanh và nhãn nằm trong ô tối bên phải. Bay cạnh Góc, Băng mua kèm vào ô đầu cụm giữa. UI smoke và render 960×540, 640×360 tại `captures/2026-12-04/sd02-mau-the-luc-tham-chieu/`. Còn chơi thử tương tác. [Chốt phiên](docs/design/gunny-hud-toolbar-analysis.md#chốt-bố-cục-hud-nổi-khối-trong-phiên-2026-12-04)

- **SD-02 · SD-07 · Phòng chờ icon** — Đã đổi khu đạo cụ sang túi ba ô từng ghế và cửa hàng biểu tượng; bấm món thêm, bấm ô bỏ, có ví/tổng và báo đầy. UI smoke và render Godot qua Xvfb 960×540/640×360 đạt; còn chơi thử. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-07 · Mua đạo cụ; SD-05 · Chọn súng** — Phòng chọn ba ô Băng/Bay/Hạt nhân mỗi ghế, 50 vàng/ô từ ví P1 khi vào trận; mỗi ô dùng một lần, chơi lại không cấp lại. Sấm Sét mặc định khi mở phòng mới. Luật, UI smoke và kiểm riêng mua trùng/đổi ghế/thiếu vàng đạt. Cần xem render 960×540/640×360 và chơi thử; WSL bị từ chối. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-07 · Tốc độ teleport** — Pha biến mất nhanh gấp đôi, pha xuất hiện giữ nhịp; cần xem render/chơi thử. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-05 · Báo hết thể lực di chuyển** — HUD báo khi lệnh đi hết ngân sách, vẫn cho quay hướng tại chỗ. Cần xem render Godot trên màn hình ảo; WSL hiện từ chối truy cập. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-07 · Ném máy bay** — Đã tích hợp máy bay trên tay, động tác ném và vệt bong bóng theo bản duyệt; giữ tia dịch chuyển. Godot scene thật kiểm hai ghế, hai kích thước, thường/giảm và phát đáp; còn kiểm trực tiếp tình huống phát bị chặn và chơi thử.

- **SD-07 · Rà động tác Bay trước tích hợp** — Ghi chú cũ: bản trước dùng động tác vũ khí đang trang bị. Trạng thái mới là động tác ném máy bay đã tích hợp theo dòng phía trên.

- **SD-07 · Khung buff vuông** — Người dùng duyệt mẫu và yêu cầu đồng bộ; đã áp dụng khung 30×30 cho tám ô, bỏ nút/phím 9, giữ luật Băng. UI smoke đạt với `C:/Users/gbx/Documents/dev/godot-4.7.2/Godot_v4.7.2-stable_win64_console.exe` và APPDATA `captures/godot-test-profile`. Cần xem render 960×540/640×360 trên màn hình ảo; WSL bị từ chối.

- **SD-02 · HUD gió và lượt** — Đã bỏ dải người đi tiếp, nền bao cụm gió, dòng trạng thái trên gió và chữ “Lực gió”; giữ hướng, giá trị gió và chân dung. Cần chạy `godot --headless --path . --script res://tests/ui_smoke.gd` và xem render 960×540/640×360 trên màn hình ảo; Godot không có trên PATH, WSL từ chối truy cập.

- **SD-07 · Teleport tia xanh** — Đã tích hợp tia xanh và bỏ cung bay, thời lượng 3,15 giây. Bay bị chặn không tạo hiệu ứng; giảm chuyển động hiện ngay tại đích. UI smoke và kiểm thử luật đạt; đã xem render sự kiện luật ở 960×540 và 640×360 trong `captures/2026-12-04/vu-khi-gunny41/out/dan/teleport-implemented/`. Chưa chơi thử tương tác.

- **SD-07 · SD-11 · Băng/Lựu Đạn và teleport** — Người dùng duyệt Băng và Lựu Đạn, yêu cầu Bay biến mất tại chỗ cũ và xuất hiện ở chỗ mới. Đã đưa sprite đạn, khối Băng, tan/vỡ và nổ Lựu Đạn vào trận; luật và UI smoke đạt Godot 4.7.2 với APPDATA riêng trong `captures/godot-test-profile`. Cần xem render Băng/Lựu Đạn qua desktop ảo; teleport đã tích hợp tia xanh.

- **SD-05 · Quay khi hết thể lực** — Đã sửa để quay trái/phải tại chỗ trong pha ngắm 1v1 khi thể lực bằng 0; cần chạy kiểm thử luật, UI smoke và xem render Godot qua màn hình ảo khi có môi trường phù hợp. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-05 · Báo lượt liên tiếp** — Đã đồng bộ số lượt trước đồng hồ và thêm kiểm thử lượt thêm, bỏ lượt do Băng; cần chạy UI smoke và xem render Godot để xác nhận lỗi người chơi báo. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-02 · SD-05 · Sân demo** — Cầu Vồng mặc định trong phòng mới và cảnh trận trực tiếp. UI smoke kiểm 1v1, Phòng tập, chơi lại và chọn sân khác. Render `captures/2026-12-04/sd02-map-demo/`. [Cấu hình demo](docs/plan/sd-05-demo-data.md#bản-demo-mặc-định)

- **SD-02 · SD-07 · HUD** — Cột 1–8 là +2, ×3, +1, +50%, +40%, +30%, +20%, +10%; đã bỏ ô Băng số 9. Bay dùng F, Hạt nhân và Khiên nằm cùng nhóm Bay. Ba mức mới +40%/+20%/+10% dùng phí thử 80/60/50. Render cũ `captures/2026-12-04/sd07-thu-tu-phim/`. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-05 · SD-11 · Vũ khí Công bằng** — Đã cho hai ghế chọn ba vũ khí demo, giữ cơ chế gốc và chỉ số nhân vật chuẩn; Chỉ số thật là chế độ đầu và mặc định. Chờ UI smoke, render 960×540/640×360, kiểm vũ khí mượn, đổi chế độ và chơi lại; máy không có Godot, WSL bị từ chối.

- **SD-11 · Hiệu ứng và model** — Tia mới chỉ cho đạn thường Pháo/Sấm Sét, giảm chuyển động vẽ chấm, va chạm vẫn cũ; Lựu Đạn đã duyệt và tích hợp, còn kiểm render. Model B chỉ dành bộ Phi công, tóc ngắn và không mũ/mũ phi công; bộ khác dùng atlas cũ. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-05 · Chuyển lượt** — Đã thêm thông báo 1,5 giây, khóa thao tác và giữ đồng hồ 20 giây trong lúc camera chuyển; chưa kiểm thử hoặc xem render vì máy không tìm thấy Godot và WSL từ chối truy cập. Cần kiểm cả lượt đầu, bỏ lượt, hết giờ, lượt thêm, Băng, chơi lại và phòng tập.

- **SD-02 · Nhịp thanh lực** — Đã giảm còn 2/3 tốc độ cũ, 3,3 giây mỗi chiều; chờ chạy `tests/ui_smoke.gd --fixed-fps 60`, kiểm render qua màn hình ảo và chơi thử. Máy hiện không tìm thấy Godot; WSL báo từ chối truy cập. [Luật](docs/rules/match-flow.md)

- **SD-07 · Bay** — Đã sửa chỗ đứng trên dốc Cầu Vồng và hồi mỗi ghế vào lượt N+2 kể từ phát Bay. Luật và UI smoke đạt, ảnh `captures/2026-12-04/sd07-bay-hoi/`. [Luật](docs/rules/health-and-skills.md#đạo-cụ)

- **SD-07 · SD-11 · Băng/Bay/Lựu Đạn — bản duyệt cũ** — Bản chạy ở `captures/2026-12-04/vu-khi-gunny41/out/dan/ban-duyet/index.html`. Băng/Lựu Đạn đã duyệt và tích hợp; Bay sau đó đổi sang tia xanh. Cần kiểm bản trận thật sau tích hợp. [Checklist](docs/plan/sd-11-review-bang-bay-luu-dan.md#bản-chạy-cổng-b)

- **SD-11 · Vệt đạn mới** — Đã duyệt và tích hợp: Pháo và Sấm Sét vẽ đầu đạn bằng ảnh tia `art/equipment/arsenal/shots/` (thu từ `phao-tia.png`, `sam-set-tia.png`) và vệt mảnh cam/xanh; Pow đầu ×1,4 có quầng, vệt dày sáng hơn (Pháo Pow cũng nhận ra); giảm chuyển động là chấm có viền. Hiệu ứng chạm giữ bản cũ. Bảng duyệt `screenshots/sd-11/dan-tia/01-bang-so-sanh-1200.png`, kịch bản `tools/captures/sd11_dan_tia.gd`.

- **SD-11 · Tia thử scene thật** — `captures/2026-12-04/vu-khi-gunny41/out/dan/kiem-tran-that.gd` gắn lớp thử trên Bến Mây, lấy vị trí đạn và va chạm từ luật thật. Đã chụp thường/Pow, thường/giảm chuyển động ở 960/640 cho Pháo và Sấm Sét: mỗi ca có va chạm; Pow Pháo hiện 1 viên, Sấm Sét 3 viên. Lớp thử chồng hình và hiệu ứng cũ, chưa thay trình bày trong game; chưa kiểm trực tiếp tương tác, Băng/Bay hay chốt đề xuất Pow Pháo. Cần duyệt bản ingame rồi Claude rà trước tích hợp.

- **SD-11 · Tia đạn chuyển động nháp** — Đã dựng `captures/2026-12-04/vu-khi-gunny41/out/dan/preview-chuyen-dong.gd`, render 4 pha Pháo/Sấm Sét thường nhìn và giảm chuyển động ở 960/640 (`bay-<0|1>-<pow|giam>-<0..3>-<rộng>.png`). Quỹ đạo và va chạm mô phỏng để xem hình, nền là ảnh trận cũ có đạn/HUD cũ, không phải trận thật; chưa kiểm trong scene, luồng bắn hoặc tích hợp. Pow Pháo ba viên chỉ là đề xuất.

- **SD-11 · Sprite tia mới** — Người dùng duyệt concept. Đã tạo `captures/2026-12-04/vu-khi-gunny41/out/dan/phao-tia.png`, `sam-set-tia.png`; bảng Godot tĩnh `preview-tia-960.png`, `preview-tia-640.png` chờ duyệt. Chưa thử bay, va chạm hoặc giảm chuyển động; Pow Pháo 3 viên chỉ là đề xuất, luật hiện một viên.

- **SD-11 · Tia đạn theo ảnh** — Bản concept tham khảo người dùng `captures/2026-12-04/vu-khi-gunny41/out/dan/tham-khao-tia-nang-luong.png`: Pháo tông ấm, Sấm Sét tông xanh, một và ba viên. Chờ duyệt; chưa kiểm cỡ trong trận hoặc tích hợp. Ba viên Pow Pháo vẫn là đề xuất.

- **SD-11 · Đạn/Pow ba món** — Có ba sprite đạn và bảng Godot tĩnh tại `captures/2026-12-04/vu-khi-gunny41/out/dan/preview-dan-960.png`, `preview-dan-640.png`. Pow Pháo ba viên là đề xuất, luật hiện là một viên; hình dùng chung sprite, chưa có hiệu ứng riêng, chuyển động, va chạm, giảm chuyển động hay thử trong scene trận. Chờ duyệt; chưa tích hợp.

- **SD-11 · Ngoại hình ba vũ khí demo · đã chốt 2026-12-04** — Người dùng chốt sprint ngoại hình: Sấm Sét súng ngắn, Pháo ống pháo hoa, Lựu Đạn quả xanh chốt cam, cả ba đeo chéo lưng, thay sprite trong `art/equipment/arsenal/` và `equipment/catalog.json`. Rig: Sấm Sét lật theo trục nòng khi đeo, xoay dần khi rút (`_carry_turn`); Pháo và Sấm Sét rút qua điểm trước ngực rồi nắm báng/đỡ nòng; Lựu Đạn treo lưng bằng dây, tay ném lấy từ lưng. Thông số ở `ITEMS` của `equipment/battle_weapon_art.gd`. `avatar_layers`, `match_rules_items`, `ui_smoke` đạt. Ảnh nghiệm thu `screenshots/sd-11/ngoai-hinh-ba-vu-khi/`. Đã commit `05d9808`, `938aa5f`, `883e2f5`. **Tiếp:** người dùng tự làm sprint hiệu ứng đạn; review trận thật trước đó ghi Pow Sấm Sét ba tia chồng thành bó, cú chạm nhỏ/nhạt, chưa chụp giảm chuyển động (ảnh tạm `captures/2026-12-04/vu-khi-gunny41/out/sam-set/tran-that/`).

- **SD-11 · Phi công B · đã tích hợp** — `equipment/style_b_art.gd` vẽ bộ Phi công (áo phi công, tóc ngắn, không mũ hoặc mũ phi công, kính bất kỳ, gồm bộ khởi đầu) bằng ảnh `art/equipment/body/chuan/` với tỉ lệ đầu ×1,35, thân ×0,75, đầu che cổ; mặt khóc/nhắm/buồn/chớp; tư thế cầm A2. Món khác giữ atlas. Test rig, UI smoke, luật đạt; ảnh `captures/2026-12-04/phong-cach-b-demo/godot/`. Thân chính diện D1 đã tích hợp (đã commit `85db488`, `4f6dbd8`). Còn: A1/A2 bỏ cổ (tuỳ chọn), vẽ lại các món khác trên ma-nơ-canh. [Cách làm](docs/design/body-size-chuan.md#trong-game)

- **Quy trình hai cổng duyệt tài sản hình** — Chốt 2026-12-04: trang phục, vũ khí, icon đạo cụ, hiệu ứng đều qua cổng A (concept đủ cơ chế, món đeo vẽ trên ma-nơ-canh, số vẽ đè bằng script) → duyệt → cổng B (sprite, `fit_check`, Godot 960×540 và 640×360 trong `captures/`) → duyệt → mới tích hợp. Brief cho Codex phải ghi rõ hai cổng và điểm dừng. Mỗi mẫu `outfit.md`, `weapon.md`, `accessory.md` có mục **Cổng A phải trình**. [Quy tắc](docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) · [Mẫu brief Codex](docs/workflow/brief-tai-san-hinh.md)

- **SD-11 · Vũ khí theo Gunny 4.1** — Lượt Codex đầu chỉ ra `out/phao-ong-phao-hoa.png` (một ảnh AI, chưa đạt: thiếu đạn, nổ, Pow, tọa độ, tỉ lệ H; báng súng lục; nền lâu đài). Đã sửa `captures/2026-12-04/vu-khi-gunny41/BRIEF-VU-KHI.md` theo hai cổng (mục 5). Bước tiếp: Codex làm cổng A cho Pháo, Claude rà, người dùng duyệt.

- **SD-11 · Sản xuất Phi công B** — Lượt 1: B3a xong sau khi căn `nhap/B3a-lan-1.png` về B1 bằng `tools/align_to_mannequin.py align --patch`. Lượt 2 đã tạo và chờ kiểm như ghi ở trên.

- **SD-09 · Phá sàn và xử rơi** — Đã merge vào `main` ở `4bb39d3` cùng D7 Hạt nhân, SD-15 và SD-02 (PR #5). `Maps.floor_breakable` (chỉ Bến Mây, không áp ở phòng tập), `_settle` sau khi khoét, sự kiện `fall`, `fallen`, rig `start_fall`. Bước tiếp: chơi thử tay, cân số Hạt nhân, cân nhắc mặt nạ T1. [Cách làm](docs/rules/architecture.md#địa-hình-bị-phá-và-rơi-sd-09-nguyên-mẫu-rect2)

- **Sảnh và Phòng theo DDTank 4.1** — Phương án A đã làm trên nhánh `sd-02/phong-1v1-gon` (tách từ SD-15): nút hai nấc Công bằng/Chỉ số thật, ô vũ khí ghi luật, dải đạo cụ chỉ xem, màn đối đầu 1,1 giây trước 1v1. UI smoke đạt, ảnh `captures/2026-12-04/phong-phuong-an-a/`. Bước tiếp: chơi thử tay; B (3 ô Mang vào trận) chờ chốt GM-8c, C (preview SD-06) khi bắt đầu SD-06. [Phân tích và nghiệm thu](docs/design/gunny-41-sanh-phong.md#đã-làm-phương-án-a-2026-12-04)

- **Phong cách nhân vật B** — Người dùng đã duyệt demo (đầu to, mắt to, màu tươi, viền xanh than như icon SD-07). Brief `captures/2026-12-04/phong-cach-b-demo/BRIEF-SAN-XUAT.md` cho Codex, ảnh ra `san-xuat/`: thân A1/A2, đầu B1/B2, bộ mặt B3 (nhắm, khóc, buồn — thay `_draw_hurt_face`), tóc và mũ C vẽ chồng lên đầu trọc. Đã chốt [body size chuẩn](docs/design/body-size-chuan.md): một cỡ `chuan`, món vẽ trên ma-nơ-canh, `tools/fit_check.py` chỉ chặn sai khung và chạm mép, phủ gáy chỉ báo số. Bước tiếp khi có ảnh: dựng ma-nơ-canh, vùng và `fit.json` ở `art/equipment/body/chuan/`, gom bảng `HAIR/HATS/GLASSES/OUTFITS` về khung chung, cập nhật `style-lock.md`.

- **Thở khi nằm và trúng đòn (T2 + H2)** — Đã làm, đã commit và push trên nhánh `sd-11/tho-va-trung-don`: `battle_avatar.gd`, `avatar_rig.gd`, `profile_avatar_art.gd`, một dòng `play_hit` trong `arena.gd`, kiểm thử trong `tests/avatar_layers.gd`, kịch bản `tools/captures/sd11_tho_va_trung_don.gd`. Ba bộ test đạt. Ảnh ở `captures/2026-12-04/sd11-tho-va-trung-don/`. [Thiết kế](docs/design/avatar-layering-and-animation.md#thở-khi-nằm-và-phản-ứng-trúng-đòn)

- **SD-07 · Icon đạo cụ** — Đã tích hợp Khiên, Dẫn đường, Hồi máu nhóm, Ẩn nhóm và +10%/+20%/+40%. Tám món tham chiếu phòng chờ Gunny 4.1 và cả năm mức tăng sát thương đã đồng bộ hình. Ảnh Godot và prompt ở `captures/2026-12-04/sd07-hoan-thien-nhom-phong-cho/`. [Phong cách](docs/design/dao-cu-gunny.md#phong-cách-và-quy-trình-vẽ-icon-đạo-cụ) · [Danh sách](docs/design/dao-cu-gunny.md#đạo-cụ-chọn-ở-phòng-chờ-ddtank-41)

- **SD-15 · Túi và chỉ số cá nhân** — Pha A, B, C3 (ba tab cùng nền navy) và kiểm tra cuối (bàn phím, giảm chuyển động, trạng thái rỗng) xong trên nhánh `sd-15/tui-thong-tin-nhan-vat` (đối chiếu DDTank41 `7fcb552`, `bagAndInfo`); Q1–Q6 đã chốt. Số chỉ số ở Túi và Sảnh lấy từ `Economy.profile_summary`, đừng tính lại trong UI. Bước tiếp: chơi thử tay luồng mặc, lưu, hoàn tác; quyết C1, C2 sau chơi thử; C4 chờ giới hạn túi. Kịch bản chụp `tools/captures/sd15_bag_info.gd`. [Kế hoạch](docs/plan/sd-15-bag-info-ui.md)

- **SD-11 · Ba vũ khí chính của demo** — Đã tích hợp Pháo, Lựu Đạn, Sấm Sét vòng 2. Pháo là hình và hiệu ứng của Công bằng và là lựa chọn thay thế khi hồ sơ còn món ẩn. Dữ liệu món cũ được giữ. Ảnh Xvfb ở `captures/2026-12-04/sd11-demo-roster/`. Rig, UI smoke và luật đạt. Hoàn thiện ba món trước, dùng chuẩn đã chốt để duyệt từng món ở đợt mở lại. [Quyết định](docs/plan/README.md#đã-chốt) · [Chuẩn nghiệm thu](docs/plan/sd-11-equipment.md#chuẩn-nghiệm-thu-khi-mở-lại-vũ-khí)

- **SD-05 · Dải Tiếp và màn hình ảo** — Đã sửa dự báo tính cả lượt Băng và dừng ở lượt 30; HUD ẩn ô dư hoặc cả dải. Luật, UI smoke và `git diff --check` đạt; đã xem render Xvfb 1600×900, 960×540, 640×360, ảnh `captures/2026-12-04/sd05-forecast/` (đã commit theo luồng SD-05 sau đó). Lượt 29 hiện một ghế, lượt 30 ẩn dải; chữ 640×360 nhỏ. Chưa kiểm trình duyệt/cảm ứng thực tế. [Nghiệm thu](docs/plan/sd-05-full-turn.md#sd-05--dải-tiếp-ở-giới-hạn-lượt)

- **SD-05 · Kết thúc trận và phòng Công bằng** — Đã đưa commit `f06d6a3` lên `origin/main`. Còn chơi thử và SD-09. [Kế hoạch](docs/plan/sd-05-full-turn.md)

- **SD-07 · Icon đạo cụ** — Đã tích hợp 14 hình duyệt vào danh mục Túi; HUD và phòng đấu dùng hình món hiện có. UI smoke, luật và danh mục đạt. Cần xem render Godot 960×540/640×360 trên màn hình ảo; Hạt nhân phương án mới ở `captures/2026-12-03/sd-07-icon-luot-3/06-hat-nhan-phuong-an-moi.png` chờ duyệt. [Chi tiết](docs/design/dao-cu-gunny.md#sd-07--icon-trận-đã-duyệt).

- **SD-07 · SD-12 · Đạo cụ** — Chờ duyệt ưu tiên; tra tiếp ID, mã và hình hai repo, nhất là Xuyên giáp/Hạt nhân. [Danh mục](docs/design/dao-cu-gunny.md).
- **SD-07 D7 · Hạt nhân** — Đã có trên `main`: luật (×1,75 bán kính, hố 90 px, 150 thể lực, 1 lần/trận, phím 9), hiệu ứng nổ, dải đạo cụ phòng 1v1 và test. Bước tiếp: chơi thử tay, cân số. [Cách làm](docs/rules/architecture.md#hạt-nhân-sd-07-d7)

- **SD-12 · HUD bo cong, đạo cụ dọc** — Bản duyệt đã vào HUD trận. Kéo mặt số hoặc dùng ↑/↓ để chỉnh góc, Bay cạnh mặt số, cột đạo cụ dưới minimap. Ô mua kèm chờ GM-8c. Render hai kích thước trong `captures/2026-12-03/sd12-hud-doc-live/`. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-12 · Thanh điều khiển và dải buff** — Thanh đáy gom mặt số góc, thước lực, đạo cụ, HP, Thể lực và nút Nộ. Dải **Đang bật** hiện đạo cụ được chọn, Khiên và Nộ. Đã kiểm tra 1v1, phòng tập và trận tắt đạo cụ ở 960×540 và 640×360. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-14 · Tính góc và lực** — Ctrl+Shift+D trong trận debug tính phát một tia từ phía đang quay, ưu tiên góc đang ngắm rồi đặt góc và vạch lực. Phát thật khớp điểm dự đoán qua tháp và trên Cầu Vồng đã khoét. Luật trận, UI smoke và kiểm thử admin đạt. [Cách dùng](docs/plan/sd-14-admin-panel.md#tính-góc-và-lực-trong-trận)

- **SD-12 · GM-13 Quỹ đạo và thang lực viên thường** — Thang lực 0–2000 và mô phỏng đạn 25 Hz theo mẫu Gunny 4.1. Bến Mây lặng gió dùng 45°/45% hoặc 65°/54% để trúng từ vị trí xuất phát. Sáu ca đối chiếu đạt dưới 1 px theo cả hai hướng, luật và UI smoke đạt. Bước tiếp theo khi rà cơ chế bắn là so x3 và Pow riêng. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-12 · GM-12 Lực gió Gunny 4.1** — Gió 1v1 theo nấc 0,1 và khóa ở cấp 1–9. Lực cản áp lên phần vận tốc do gió để giữ mốc bắn lúc gió lặng. HUD hiện số lẻ và Hiệp trước của cùng ghế. UI smoke và luật trận đạt. Ảnh Godot ở `captures/2026-12-03/sd12-wind-41/`. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-12 · Thước lực, gió và đồng hồ** — Nhánh `sd-12/tinh-goc-luc-gio` từ `origin/main` ở `72c6558`. Đã tích hợp phần tô 478×18, thước nằm trong dải, góc 1°, mũi tên gió và Hiệp trước của cùng ghế. Giữ tích lực dừng đồng hồ, lực chạy ngược sau 100%, về 0% thì mất lượt trong 1v1 hoặc hủy tích trong phòng tập. UI smoke và luật trận đạt trên Godot 4.7.2. Ảnh bản tích hợp ở `captures/2026-12-03/sd12-hud-live/`. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-12 · GM-11 Sân rộng và camera** — Nhánh `sd-12/co-che-gunny`, đã commit và push. Sân 1440 × 810, `Maps.ART_SCALE` 1,5, lớp vẽ sân vẽ trang trí ở tọa độ cũ dưới phép nhân. Lực `MAX_SPEED × p` (từ GM-13 là 0–2000). HUD nằm trong `Overlay` (CanvasLayer). Camera dịch `position` của node Arena trong `_update_camera`, không dùng `Camera2D` vì nó dịch cả canvas sảnh khi test tạo trận phụ. Phát mẫu GM-13 trong test: Bến Mây 45° 45%, 65° 54% (số 62%/71% của GM-11 đã cũ). Khi cân lại gió hoặc bán kính nổ, đo trên sân mới. [GM-11](docs/plan/sd-12-gunny-mechanics.md#gm-11--sân-rộng-camera-lực-tuyến-tính-và-bản-đồ-nhỏ-10-ô)
- **SD-04 · SD-12 · Rà đường đạn** — Có hình mô phỏng Gunny 4.1/GM-11 và bảng kết quả Gunny Java HF48 ở góc 25° và 75°, gần 25% và xa 60% sân. [Gunny Java](docs/design/gunny-reference-sources.md#cách-bắn-trong-gunny-online-main-hf48) Khi cân nhắc chỉnh, rà tầm bắn trước gió và độ xòe. [Số đo](docs/design/gunny-reference-sources.md#góc-thấp-và-góc-cao-ở-gần-và-xa) · [Kế hoạch và tiêu chí](docs/plan/sd-04-practice.md#rà-lại-3-tia-gió-và-lực-bắn)
- **SD-05 · SD-09 · SD-11 · Bò bám dốc** — Cầu Vồng đã dùng mặt đỡ chung cho rig và hộp trúng đạn. Góc và điểm phát theo sân, nhịp bò theo quãng đi. Rig ghép được kiểm tra bằng preview riêng vì bộ lọc trang bị trận local ưu tiên các bộ nam có atlas. [Thiết kế và cách dùng lại rig](docs/design/avatar-layering-and-animation.md#18-nhân-vật-trên-dốc-cầu-vồng)
- **SD-09 · SD-11 · SD-12 · Mở rộng sau 1v1** — Sau mốc 1v1 hiện tại, thứ tự đề xuất là phá nền và xử thua khi rơi, đạo cụ hỗ trợ GM-8b–d, rương trong trận, vũ khí phụ rồi pet. Bốn hạng mục đang ở kế hoạch. [Thứ tự và nghiệm thu](docs/plan/sd-12-post-duel-expansion.md)
- **SD-03 · Lưu repo tham khảo** — README và AGENTS dẫn tới phiên bản, tệp nên đọc và cách dùng Codex hoặc Claude. Hai bare clone đã có ở `/tmp/skyline-reference-mirrors.jgkyadNu/`. Đã xác minh tài khoản `thanhtungf21` và SHA-256 của 9 tệp LFS. Chờ duyệt tạo hai repo private và push. [Hướng dẫn tra cứu](docs/design/gunny-reference-sources.md#tra-hai-repo-bằng-codex-hoặc-claude)
- **SD-11 · Áo Tù trưởng Cuồng Nộ (`shirt_chieftain`)** — Preview bốn tư thế ở `captures/2026-12-03/shirt-chieftain/`, gồm atlas RGBA 2172×724, ảnh so sánh và khung trận Xvfb 960×540, 640×360. Chờ duyệt ngoại hình. Khi tích hợp, rà lại cổ và độ rộng vai lộ da ở bò thấp và nằm bắn, khai báo mốc atlas và `ProfileArt.KITS`, rồi kiểm thử bộ phối thật. [Brief](docs/design/shirt-chieftain-brief.md) · [Quy trình](docs/workflow/asset-requests.md)
- **SD-12 · Cơ chế trận theo Gunny** — Nhánh `sd-12/co-che-gunny`. Xong GM-8a, GM-1 (Delay, bỏ lượt P, dải Tiếp), GM-2 (giá 110, ngân sách theo Nhanh), GM-3 (+30%/+50% thay kỹ năng Tăng, phím 1 và 8) , GM-4 (+10 Nộ mỗi phát, loại trừ Nộ và x3) , GM-5 (trúng là tan kể cả 0 HP, bỏ miễn Băng) và GM-7 (đi 1 thể lực/đơn vị, không cộng Delay, HUD "Đi còn N"). GM-6 chuyển sang **SD-13** (cấp, kinh nghiệm, HP): đã phân tích từ bảng giả lập DDTank, đã chốt L1–L4: chép nguyên HP Gunny 500 → 5.650, bảng lên cấp tự đặt ~590 trận, P1 là hồ sơ, mọi trận 1v1 xong cho kinh nghiệm. L5–L7 cũng đã chốt (bỏ trận 0 KN, chưa khóa theo cấp, kèo khó +20 × chênh cấp). LV-1 xong (bảng cấp, `duel_xp`, hồ sơ v3 lưu `xp`, test `tests/character_level.gd`). LV-2 xong (`max_hp` theo ghế, P1 cấp 1 có khoảng 510 HP trong 1v1, phòng tập giữ 1.000). LV-3 xong (KN lưu ngay khi hết trận, dải KN dưới thẻ thưởng theo phương án A). LV-4 xong (cấp ở Sảnh, Nhân vật, phòng 1v1, huy hiệu trận). GM-9 (chí mạng ngẫu nhiên thuần, hệ số theo May mắn, trần ×2,5, chí mạng ở mọi chế độ kể cả tự trúng, Công bằng dùng May 100) và GM-10 (số sát thương bay, chí mạng đỏ trên khung nổ vàng, không chữ) xong; review ảnh sửa R1–R3 và HUD trong suốt 74%, đã commit. Styling HUD theo Gunny đã làm (commit `5d59c2f`: icon đạo cụ, gió có gió lượt trước, quạt góc, dock lực xám + góc xanh lá đậm, khối trên thu nhỏ); commit `07ca93c` (đã push) thêm sân **Cầu Vồng** làm sân thử mặc định (vòm cột 4 px trong `duel_map.gd` cho va chạm, hình vẽ từng pixel bằng shader `battle/rainbow.gdshader` và `battle/rainbow_art.gd`, hố lấy từ `craters`, luật leo bậc `MAX_CLIMB` 6 px) và thanh lực kiểu Gunny 4.1 (bỏ nút bắn, giữ trên thanh hoặc Space, phần xám là phát trước, bấm thước đặt vạch lực). Phương án 3 vẫn chờ SD-09. `ui_smoke.gd --fixed-fps 60` đạt toàn bộ ([ghi chú](docs/design/gunny-hud-toolbar-analysis.md#sân-cầu-vồng-và-thanh-lực-gunny-41)). **SD-14** bảng quản trị Ctrl+Shift+D ở Sảnh (bản debug) đã có. LV-5 xong (`tools/sim_level_ttk.py`): cấp 30–40 chạm trần 30 lượt 20–23% (lệch cấp: chốt không cân bằng, chỉ ghi nhận), đề xuất L8 Công +20 mỗi cấp, chờ chốt. Kiểm thử thêm: `tests/character_level.gd`, `tests/admin_tools.gd`. Còn thiếu: công tắc phòng Công bằng và luật 30 lượt. Sau SD-13 còn GM-8b–d. Đã push GM-4, GM-5, GM-7. [SD-13](docs/plan/sd-13-level-and-hp.md) Smoke UI cần `--fixed-fps 60`. Xvfb giải nén bằng `apt-get download xvfb xserver-common libxfont2 libfontenc1 x11-xkb-utils xkb-data` rồi `dpkg -x` vào scratchpad, thêm `-xkbdir <pkg>/usr/share/X11/xkb` cho Xvfb. Đổi tên vũ khí và bảng WOW để sau SD-12. [Kế hoạch](docs/plan/sd-12-gunny-mechanics.md)

- **SD-11 · Vai áo chính diện đã duyệt** — Ba Áo dùng sprite đủ hai vai. Khi thêm mẫu, tách vũ khí khỏi áo và đối chiếu cùng bộ trong Túi ở 960×540 và 640×360, rồi kiểm lúc rút và cất vũ khí theo hai hướng trong trận. [Quy tắc](docs/design/avatar-layering-and-animation.md#quy-tắc-vai-áo-và-vũ-khí) · [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-05 · SD-11 · Trang phục từ Túi vào trận** — Giữ ba mẫu mỗi nhóm Áo, Tóc, Kính, Mũ và hai Set tương thích. Đã cân lại vai và cổ, tăng độ rõ mũi miệng, thêm chuột phải để mặc nhanh trước khi lưu. [Kế hoạch](docs/plan/sd-11-equipment.md#áo-trọn-thân-và-phụ-kiện-dùng-chung-giữa-túi-và-trận) · [Ảnh trước và sau](screenshots/sd-11/can-lai-ao-co/so-sanh-avatar.png)

- **SD-05 · SD-11 · Dựng lại khung mẫu trong trận** — Bốn ảnh đã bị trả vì đầu, đổi chân và mũ/kính. Đã ghi cách dựng ba dáng Phi công, chia lớp theo tờ duyệt và kiểm điểm tì/điểm đeo trước khi thêm bộ khác. [Khung mẫu tối thiểu](docs/design/avatar-layering-and-animation.md#16-khung-mẫu-tối-thiểu-cho-trang-phục-trong-trận)

- **SD-11 · Preview chính diện và phụ kiện đầu** — Túi đã bỏ góc ¾. Ba bộ phối render ở `%TEMP%/skyline-front-review/` dùng rig hiện tại. Bước tiếp theo là duyệt tờ mốc đầu và thân, một Áo ôm và một Áo có tà hoặc giáp để thử chuẩn Áo từ cổ xuống và neo phụ kiện. [Phân tích và nghiệm thu](docs/design/avatar-layering-and-animation.md#15-rà-soát-áo-trọn-bộ-và-phụ-kiện-đầu)

- **SD-02 · SD-05 · SD-07 · SD-11 · Bản đã tích hợp** — F5 để xem Sảnh, Phòng 1v1, Túi, Cửa hàng và HUD. Cả hai ghế nằm thấp qua lượt, chỉ hơi vươn lúc bắn. Súng chuẩn dùng chung nâng cấp cho các kiểu. Ảnh bản chạy ở `%TEMP%/skyline-prone-live-*.png`. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-02 · SD-11 · Canh Sảnh và preview Xưởng** — Icon, nhãn thanh dưới và ví đã căn giữa trong Godot. Hai preview dùng đá đặt theo ô và kho bên phải. Luật XP đang chạy đến +5, đã kiểm tra trực tiếp với Lu Gạch. Phương án tỷ lệ trong preview đến +5 chờ duyệt. Nếu mở đến +12, cần chốt tỷ lệ và hậu quả thất bại dựa trên bảng đối chiếu Gunny PC đời đầu. [Preview](docs/plan/sd-11-equipment.md#preview-xưởng-rèn-theo-gunny-1) · [Bảng Gunny PC](docs/plan/sd-11-equipment.md#cường-hóa-gunny-pc-đời-đầu-đến-12)

- **SD-11 · Cân bằng vũ khí và Hộ giáp** — Bản local dùng sát thương gốc 220, riêng Pháo 225. Cường hóa tăng 10% lũy tiến mỗi cấp, làm tròn cuối. Có bảng +0 đến +12 và mốc đối chiếu HP. Khi thiết kế tiến trình HP, đo số phát hạ gục và tổ hợp Pow, đạo cụ trên hai sân. [Công thức](docs/plan/sd-11-equipment.md#công-thức-sát-thương-cường-hóa-theo-gunny-pc) · [Cấu hình local](docs/plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận)

- **SD-11 · Bốn thuộc tính vũ khí Gunny WOW** — Túi, Xưởng và trận đã dùng bảng Công, Thủ, Nhanh, May với ×1,20 ở +10/+11 và ×1,56 ở +12. Vũ khí rèn bằng XP đến +12. Vũ khí mới theo ngân sách và công thức chung. Bước tiếp theo của cân bằng là đo kèo lệch cấp sau khi có tiến trình HP. [Bảng mốc và tiêu chí](docs/plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow)

- **SD-02 · SD-11 · Sảnh, Túi và Xưởng** — F5 để chạy bản đã tích hợp. Đạo cụ đọc kho, Bộ mặc đổi ba phần, Set phủ toàn thân. Bưu tá Mây nữ có góc ¾ vẽ riêng. Xưởng thử đá cấp 1–5 bằng gói cấp một lần và thưởng trận. Số về phí, XP, tỷ lệ và chỉ số chờ chơi thử cân bằng. Ảnh ở `%TEMP%/skyline-revised-live-*.png`. [Sảnh](docs/design/hub-and-hud.md#preview-sd-02--sảnh-ở-1600900) · [Xưởng](docs/plan/sd-11-equipment.md#cường-hóa-hợp-thành-và-dung-luyện-cấp-15) · [Nhân vật](docs/design/avatar-layering-and-animation.md#13-vẽ-lại-góc-nghiêng-và-nhịp-đứng)

- **Hồ sơ chơi thử local** — Ngày 2026-12-02 đã cộng một lần 100.000 Vàng, Xu và Xu khóa. Đối chiếu số dư và sổ cái cho đúng một giao dịch. Khoản cấp đã hoàn tất.

- **SD-11 · Ghép từng món và Túi rộng** — F5 rồi vào Túi để xem bản chạy. Mặc bộ điền các món theo bộ, đổi một ô giữ các ô khác. Tab Vũ khí có bộ lọc Cơ bản và Ống gió, tab Đạo cụ mở phòng 1v1. Commit `daa62ae` đã đẩy lên `origin/sd-11/boc-tham-thuong-tran`. Render Godot ở `%TEMP%/skyline-wardrobe-live-*.png`. [Tiêu chí](docs/plan/sd-11-equipment.md#preview-ghép-từng-món-và-túi-rộng)

- **SD-05 · SD-11 · Ngoại hình vũ khí trong trận** — Đã đưa chín mẫu duyệt vào trận local. Có các động tác rút theo món, đạn và vệt ba đường Pow, hiệu ứng chạm và mép hố bám địa hình. Ảnh Godot ở `%TEMP%/skyline-weapon-implemented-*.png`; storyboard duyệt tám món ở `%TEMP%/skyline-weapon-review-v2/`. [Thiết kế và tích hợp](docs/plan/sd-11-equipment.md#tám-storyboard-theo-mẫu-pháo-đã-duyệt)

- **SD-05 · SD-11 · Bò và chín vũ khí** — Đã tích hợp trong nhánh local. Túi cấp chín món cho hồ sơ cũ và mới. Phòng chọn theo ghế. Bộ Phi công nam dùng atlas nhìn ngang, các bộ khác dùng rig ghép lớp và giữ đồ đã chọn. Đã xem ảnh phòng, bò, tích lực, Pow và hố ở `%TEMP%\skyline-weapon-live-*.png`. Bước sau là chơi thử cân bằng và SD-09 khoét xuyên sàn. [Kế hoạch](docs/plan/sd-11-equipment.md#chín-vũ-khí-cơ-bản-và-cách-đeo-trong-trận)

- **SD-11 · Bộ đồ chính diện** — Đã tích hợp 5 bộ nam và 5 bộ nữ qua ô Bộ đồ. Bộ đã lưu hiện vào trận, đuôi tóc Trinh sát nữ dùng lớp tóc sau. Bố cục Túi 1440×810 đã duyệt concept và nằm ngoài phạm vi lượt tích hợp trang phục. Cánh và pet để sau theo yêu cầu. [Cách mặc và hoạt cảnh](docs/plan/sd-11-equipment.md#bộ-nam-bộ-nữ-và-phụ-kiện-có-hoạt-cảnh)

- **SD-11 · Bốc thăm thưởng sau trận** — Nhánh `sd-11/boc-tham-thuong-tran` tự mở ba thẻ khi 1v1 kết thúc. Chọn một thẻ nhận 40, 50 hoặc 60 Vàng và 1 mảnh kính vào hồ sơ local. Kho và thưởng online vẫn thuộc SD-11 sau SD-06. [Bàn giao](docs/STATUS.md#bàn-giao)

- **SD-11 · Ngoại hình trang bị** — Rig và phản ứng trong trận đã commit ở `54a9977`. Khi chỉnh tai Mũ Phi công, dùng [skill `skyline-equipment-art`](docs/skills/skyline-equipment-art/SKILL.md) để trình preview trên đầu gốc và nghiệm thu vị trí đeo theo mẫu duyệt.

- **SD-11 · Tư thế tay buông** — Preview và lúc chờ trong trận dùng tay buông. Rig nâng vũ khí khi giữ tích lực, nhận `launch` cho mỗi phát và hạ tay sau cú giật. Đặc tả hoạt ảnh theo nhóm vũ khí khi lên kế hoạch mở rộng SD-11. [Cách hiển thị](docs/design/avatar-layering-and-animation.md#9-đã-triển-khai)

- **SD-11 · Cửa hàng, Túi và Nhân vật** — Đã tích hợp vào Godot cùng Xưởng, Nạp Xu mô phỏng và giảm chuyển động. Ví local v2 giữ bản ghi thưởng và giao dịch. Đã kiểm tra migration v1 và render hai kích thước. Còn thử export web và triển khai kho online P5. [Thiết kế và ảnh](docs/design/hub-and-hud.md#preview-sd-11--cửa-hàng-túi-và-nhân-vật)
- **Vừa xong** — G22 chạy trong Godot và mô phỏng. Bằng AGI thì bốc thăm người mở trận theo seed. Loạt đầu giữ đủ sát thương, và bốc thăm dùng luồng riêng với gió. Hai bộ kiểm thử Godot 4.7.2 đạt. [Luật hiện hành](docs/rules/match-flow.md) · [Demo và dữ liệu](docs/plan/sd-05-demo-data.md)
- **Bước kế tiếp** — Làm đồng hồ, giới hạn và kết quả SD-05 song song Delay SD-08. Sau đó thử hố ở Bến Mây, thêm bộ mẫu chỉ số, cân lại đạo cụ rồi khóa dữ liệu trước SD-06. Smoke test và kiểm thử đạo cụ hiện hành đạt trên Godot 4.7.2. [Trình tự](docs/plan/sd-05-demo-data.md#trình-tự-đưa-vào-game)
- **SD-11 · Bước kế tiếp** — Rig xếp lớp và hoạt ảnh (phương án B) đã chạy trên nhánh `sd-11/xep-lop-hoat-anh`, đi cùng giao diện SD-11. Rig có luật gắn phụ kiện, mũ nghiêng quanh trán, kính trên tóc mái và lõi ẩn mũ/kính (`Rig.hidden`). Đã kiểm tra lắc đầu theo kết quả phát bắn và hoạt ảnh Bay theo đúng người bắn. Còn chờ duyệt công tắc ở màn Trang bị + lưu `hidden_slots`, vẽ lại Mũ Phi công, chơi thử và quay video Gunny. [Mũ, tóc và ẩn đồ](docs/design/avatar-layering-and-animation.md#10-mũ-tóc-và-ẩn-đồ) [Đã triển khai](docs/design/avatar-layering-and-animation.md#9-đã-triển-khai) Bản local P1–P2 có 25 mẫu. Thử lưu khi export web. Nối chỉ số trong P3 sau SD-10 bước 3, rồi chốt E4 trước kho online P5. [Trang bị local](docs/plan/sd-11-equipment-preparation.md#bản-local)
- **Vướng mắc** — Máy này không có `godot` trên PATH. Dùng Godot 4.7.2 qua `/tmp/skyline-godot`; Xvfb ở `/tmp/skyline-xvfb.PmmpYJ/pkg/usr/bin` (thêm vào PATH trước `xvfb-run`). Chưa có máy thứ hai để nghiệm thu SD-03. Kiểm thử giữ–thả trên điện thoại vẫn chờ thiết bị.

## Làm gần đây

- **2026-12-07 · SD-11** — Mũ Thuyền trưởng: concept F duyệt, đã đưa vào code (vẫn ẩn), chờ chụp Godot trên WSL.
- **2026-12-05 · SD-11** — Giữ mũ NY, ẩn mũ Trinh sát, La bàn và Thuyền trưởng; rig và UI smoke đạt, xem Túi/trận hai cỡ.
- **2026-12-05 · SD-11** — Tích hợp Mào Tù Trưởng cùng ba tóc model B và quy tắc tọa độ phụ kiện.
- **2026-12-04 · SD-07** — Tích hợp teleport tia xanh, Băng và Lựu Đạn; còn kiểm render Băng/Lựu Đạn.
- **2026-12-04 · SD-02** — Tích hợp HUD nổi khối đã duyệt.

## Duy trì bộ nhớ

- Cập nhật **Tiếp tục từ đây** khi hoàn thành một mốc, khi có vướng mắc làm đổi bước tiếp theo và trước khi kết thúc phiên hoặc đổi thiết bị. Ghi cụ thể tệp, lệnh kiểm thử hoặc kết quả cần kiểm tra để có thể mở lại ngay.
- Ghi một dòng ngắn cho phiên có thay đổi đáng bàn giao, mới nhất ở trên cùng. Gộp các cập nhật thuộc cùng một phiên vào dòng đang có. Ghi bằng chứng đã chạy hoặc đánh dấu còn chờ.
- Giữ tối đa **5 dòng** trong **Làm gần đây**. Trước khi bỏ dòng cũ nhất, chuyển quyết định còn hiệu lực vào guide, luật trận hoặc kế hoạch, và đưa việc đang dang dở vào tiến độ hay **Tiếp tục từ đây**. Các phiên cũ tra bằng `git log -p -- MEMORY.md`.
- Commit bộ nhớ cùng mã, tài liệu và kiểm thử có liên quan. Xem [quy trình bàn giao](docs/workflow/git-sync.md#kết-thúc-phiên) để đồng bộ đúng nhánh.
