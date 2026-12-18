# Hướng art kiểu Gunny Mobi và khóa tính năng chưa có (SD-02)

Ghi ngày 2026-12-17 theo skill `ui-flow` (REVIEW). Người dùng hỏi giao diện Skyline khác DDTank41 và Gunny mobile thế nào, vì sao giao diện chưa khớp concept mong muốn. Người dùng thích art của Gunny mobile hơn, và thấy giao diện hiện tại chưa khóa các tính năng chưa làm.

**Quyết định 2026-12-17:** làm **A** (khóa tính năng chưa có) trước, rồi **C** (đổi hướng art). C chia thành các chặng nhỏ, mỗi chặng giao Codex bằng một brief có hai cổng duyệt ([lộ trình C](#lộ-trình-c-đổi-hướng-art)).

- [So sánh 3 client](#so-sánh-3-client)
- [Khoảng cách](#khoảng-cách-xếp-theo-ảnh-hưởng)
- [Phương án A: khóa tính năng chưa có](#phương-án-a-khóa-tính-năng-chưa-có)
- [Lộ trình C: đổi hướng art](#lộ-trình-c-đổi-hướng-art)
- [Học gì và không được chép gì](#học-gì-từ-gunny-mobi-và-không-được-chép-gì)

## So sánh 3 client

Nguồn đã đọc:
- DDTank41, commit `7fcb552`: `Source Flash/src`, `Source Flash/FlashSV1/ui/vietnam/xml`.
- gunny-online-main, commit `65a65c7`: `client/src`, `client/assets2`.
- Ảnh Sảnh Skyline chụp ngày 2026-12-17.
- Ảnh tham chiếu `tham-chieu/sd-02/03-gunny-sanh-mobile.jpg`.

**Có hai thứ cùng gọi là "Gunny mobile", cần phân biệt.** Art người dùng thích là bản Gunny Mobi thương mại (ảnh tham chiếu 03). Repo `gunny-online-main` là bản dựng lại bằng Java ME cho máy Nokia E72, E6. Hình của repo xuất từ SWF của DDTank, nên cùng họ art với DDTank41. Ảnh Sảnh của repo (`lobby780`) nằm trong JAR phát hành, không có trong repo.

| Mặt | Skyline | DDTank41 (PC, Flash) | gunny-online-main (Java ME) |
| --- | --- | --- | --- |
| Khung hình | 960×540, `stretch canvas_items` | 1000×600 cố định (`Source Launcher/.../RunFlashStandAlone.cs`) | Khung logic 320×240. Mỗi máy có bộ PNG dựng sẵn ×1 hoặc ×2 (`PhoneCanvas.java`) |
| Sảnh | Đảo nổi 9 công trình, 4 cái mở. Trên trái: avatar. Trên phải: 3 ví và nút Cài đặt. Cột phải: Sự kiện, Xếp hạng. Dưới trái: "Đấu ngay". Dưới phải: dock 6 ô | Thị trấn 12 công trình mở theo cấp (`hall/HallStateView.as`). Cột sự kiện bên phải, chat ở dưới trái. Thanh công cụ đáy 9 nút: Nạp, Shop, Túi, Thư, Nhiệm vụ, Bạn bè, Cài đặt, Kênh, Quay lại (`ddt/view/MainToolBar.as`, `xml/ToolBar.xml`) | Ảnh Sảnh gồm 3 công trình và bảng xếp hạng. Thanh icon đáy: Túi, Shop, Nhiệm vụ, Bạn bè (chỉ khi online), Thiết lập, Thoát (`HomeScreen.java`). Không có thanh tiền |
| Cách dựng | Code `StyleBoxFlat` và `_draw`. Không có Theme, không có 9 mảnh. Khoảng 463 lần gọi `Color(` trong `ui/`, ít nhất 7 bảng màu | `com/pickgliss` `ComponentFactory`: bố cục bằng XML, skin bằng SWF. Trạng thái nút dùng filter, khóa thì xám (`ComponentSetting.as:27`) | `Graphics` của MIDP: 9 mảnh dựng từ PNG rồi cache (`NativeUi`, `NativePopup`). Font bitmap mỗi màu một atlas (`ArmyFont.java`). Màu viết cứng |
| Tính năng chưa có | Không thống nhất ([mục A](#phương-án-a-khóa-tính-năng-chưa-có)) | Khóa 3 tầng: cấu hình máy chủ (`config.xml`, `PathManager.solveXxxEnable`), theo cấp (`WeakGuildManager.checkLevelFunction`, nút xám không bấm được), lúc bấm (`showBuildPreview` hiện ảnh xem trước, toast `ddt.functionLimitTip` "đạt cấp {0}"). Khi mở khóa có hiệu ứng sáng (`buildShine`) | Ẩn hẳn icon. Phó bản chưa đủ cấp thì báo popup (`DungeonScreen.levelAllowed`). Máy chủ chưa hỗ trợ thì báo toast (`OnlineClient.capabilities`) |

| Tính năng | Skyline | DDTank41 | gunny-online-main |
| --- | --- | --- | --- |
| PvP mạng, ghép trận | Chưa có, chỉ chơi 2 người cùng máy | Có | Có (1v1, 3v3) |
| Bot, phó bản | Chưa có | Có | Có bot và 2 phó bản |
| Túi, Shop, Rèn | Có | Có | Có |
| Nhiệm vụ, Bạn bè, Chat, Xếp hạng | Chưa có | Có | Có |
| Thư, Hội, Pet, Cưới, Sự kiện | Chưa có | Có | Chưa có |
| Đăng nhập, màn tải | Chưa có | Có | Có |

Bố cục Sảnh Skyline đã theo Gunny mobile: đảo nổi, avatar và ví ở góc, cột phải, dock. Chênh lệch nằm ở **art, chất liệu khung và cách khóa tính năng**.

## Khoảng cách, xếp theo ảnh hưởng

| # | Skyline | Bản tham khảo làm thế nào | Mức |
| --- | --- | --- | --- |
| 1 | Còn chỗ trông bấm được nhưng chưa có tính năng | DDTank41 làm xám và tắt chuột. Gunny Java ẩn hẳn | Cao |
| 2 | 5/9 công trình khóa nhưng vẫn đủ màu, hơn nửa Sảnh không dùng được | DDTank41 hiện công trình theo cấp, bấm vào thì xem trước | Cao |
| 3 | Art hoạt hình phương Tây: viền nâu dày, tô phẳng, bão hòa vừa | Gunny Mobi: màu đậm như đá quý, viền kim loại vàng, có điểm bóng, viền mảnh hơn, trang trí dày | Cao (theo ý người dùng) |
| 4 | HUD Sảnh là khối navy phẳng, avatar tạm, thanh ví mảnh | Khung avatar vàng có huy hiệu cấp và VIP. Ví có nút "+". Nút tròn có nhãn dưới. Dock là khay có icon tràn khỏi khay | Vừa |
| 5 | Mỗi màn một bảng màu: Sảnh navy, Phòng chờ gỗ kem, HUD trận navy | Mỗi bản một bộ skin | Vừa |
| 6 | Còn Label dùng font mặc định của Godot. Cài đặt chỉ có 1 mục | Font và skin thống nhất | Thấp |

## Phương án A: khóa tính năng chưa có

Claude làm A, không giao Codex. Các chỗ còn bấm được hoặc giữ chỗ lúc review (số dòng theo `674b56b`):

1. Sảnh, cột phải Sự kiện và Xếp hạng ([player_menu.gd:161-170](../../ui/player_menu.gd#L161-L170)): chỉ xám bằng shader, chưa `disabled`, vẫn nhận focus.
2. Túi, nút "Danh hiệu" ([equipment.gd:585](../../ui/equipment.gd#L585)): bấm chỉ in "Danh hiệu sắp có.".
3. Túi, các trường Xếp hạng, Hội, Chức vụ, Công trạng ([equipment.gd:588-592](../../ui/equipment.gd#L588-L592)): hiện "—".
4. Xưởng, tab Khảm nạm và Dát vàng ([forge_panel.gd:112-138](../../ui/forge_panel.gd#L112-L138)): mở bố cục xem trước.
5. Túi, tab Đạo cụ ([equipment.gd:1148](../../ui/equipment.gd#L1148)): khoảng 10 thẻ ghi "Dự kiến".
6. Phòng chờ, Trận đơn: tìm trận giả lập 2–4 giây ([room_state.gd:16-19](../../ui/room_state.gd#L16-L19)). Ghế trống ghi "Mời bạn vào".
7. Nút "Admin" ở thanh trên trong bản debug.

**Đã làm 2026-12-17** (nhánh `sd-02/khoa-tinh-nang`). Người dùng đồng ý quy tắc đề xuất. Áp vào code như sau: **nút điều hướng thì khóa và vẫn hiện, nội dung giả thì ẩn**. Vì vậy 8 tab trang Túi, nút Mật mã và các ô đeo khóa (đã duyệt ở concept 02, đã có ổ khóa) vẫn giữ nguyên.

| Chỗ | Trước | Sau |
| --- | --- | --- |
| Nguồn trạng thái | Cờ `open` trong `ui/lobby_map.json`, danh sách riêng ở từng tệp | Bảng `FEATURES` trong [`ui/feature_gate.gd`](../../ui/feature_gate.gd): `OPEN`, `SOON`, `HIDDEN`. Công trình Sảnh đọc `Gate.building_open`, JSON bỏ khóa `open` |
| Cột phải Sự kiện, Xếp hạng | Chỉ xám, bấm được | `Gate.lock`: `disabled`, con trỏ cấm, tooltip "Sắp có · …". Vẫn nhận focus để thẻ "Sắp có" giải thích, giống dock |
| Dock Nhiệm vụ, Bạn bè | Đã khóa | Dùng chung `Gate.lock` |
| Túi, nút Danh hiệu | Bấm in "Danh hiệu sắp có." | Khóa bằng `_in_development` như tab trang (ổ khóa, ra khỏi vòng Tab) |
| Túi, Xếp hạng, Hội, Chức vụ, Công trạng | "—" giữ chỗ | Ẩn (`profile_fields`), dải tên còn một hàng (Danh hiệu, tên) |
| Túi, tab Đạo cụ | 25 thẻ đạo cụ trận, 11 thẻ "Đang thiết kế" | Bỏ hẳn (2026-12-18): đạo cụ trận mua ở Phòng chờ, dùng trên HUD, không nằm trong Túi. Xóa `ui/combat_item_gallery.gd` và cờ `design_items` |
| Xưởng, Khảm nạm, Dát vàng | Mở bố cục xem trước mờ | Tab khóa bằng `Gate.lock`, `_switch` bỏ qua. Xóa `_build_inlay`, `_build_gild`, `_soon_*`, `INLAY_HOLES` |
| Nút Admin | Chỉ có ở bản debug (`Admin.enabled()`) | Giữ nguyên |
| Phòng chờ, ghế "Mời bạn vào" | Nhãn, không bấm được | Giữ nguyên |

Mở một tính năng: đổi trạng thái trong `FEATURES` sang `OPEN` và nối hành động ở lối vào. Test: `ui_smoke` (cột phải khóa, công trình theo gate, tab Xưởng khóa, Danh hiệu khóa, không còn ô "—"), `dock_pages`. Ảnh: `captures/2026-12-17/khoa-tinh-nang/` (không commit).

## Lộ trình C: đổi hướng art

Mỗi chặng là một brief trong `captures/2026-12-17/art-gunny-mobi/`, đi qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Codex dừng ở mỗi cổng. Claude rà ảnh trước khi người dùng duyệt, rồi Claude tích hợp. Chặng sau chỉ bắt đầu khi chặng trước đã qua cổng A, riêng C0 phải duyệt xong hẳn.

| Chặng | Việc | Đầu ra chính | Phụ thuộc | Brief | Trạng thái |
| --- | --- | --- | --- | --- | --- |
| C0 | Khóa phong cách v2: 3 mức đậm dần, áp lên 2 công trình và một dải khung HUD, đặt cạnh nhân vật chibi | Tờ so sánh, `style-lock-v2.md` có số đo | — | [C0](../../captures/2026-12-17/art-gunny-mobi/C0-BRIEF.md) | Cổng A đã nộp V1–V3, chưa duyệt ([kết quả rà](#rà-cổng-a-c0)) |
| C0b | Vòng V2.5: viền mảnh, tô mềm. Thêm mẫu nền đảo, ô kiểm nhân vật phóng to, số đo khớp ảnh | `style-lock-v25.md`, `nen-dao-V25.png`, `kiem-nhan-vat.png` | Rà C0 | [C0b](../../captures/2026-12-17/art-gunny-mobi/C0b-BRIEF.md) | Nền đảo duyệt. Công trình, HUD chưa duyệt ([kết quả rà](#rà-cổng-a-c0b)) |
| C0c | Sửa trên V2.5: viền ngoài bằng script, nét phân mảng, cổng vòm Sân Đấu về vàng, HUD dày gờ vàng | `style-lock-v25c.md`, công trình và HUD V25c | Rà C0b. Đối chiếu nét với [chibi v2](chibi-v2.md) | [C0c](../../captures/2026-12-17/art-gunny-mobi/C0c-BRIEF.md) | Cổng A đã rà: đạt số đo; chờ chọn đá Sân Đấu và gờ HUD |
| C1 | Vẽ lại Sảnh đảo nổi theo v2, giữ id và vị trí 9 công trình | `lobby_map.webp`, `buildings/<id>.png`, `hotspots.json` | C0c duyệt (nền theo C0b) | [C1](../../captures/2026-12-17/art-gunny-mobi/C1-BRIEF.md) | Chưa bắt đầu |
| C2 | Khung HUD Sảnh: khung avatar, thanh ví và nút "+", nút tròn cột phải, khay dock, ô dock, nút Đấu ngay, bảng tên công trình, ổ khóa, tooltip | Mảnh 9 mảnh 2x đủ trạng thái | C0 duyệt. Chạy song song C1 được | [C2](../../captures/2026-12-17/art-gunny-mobi/C2-BRIEF.md) | Chưa bắt đầu |
| C3 | Icon dock và cột phải theo v2 | 8 icon 128×128, thêm Thư và Cài đặt | C2 qua cổng A | [C3](../../captures/2026-12-17/art-gunny-mobi/C3-BRIEF.md) | Chưa bắt đầu |
| C4 | Bộ khung cửa sổ ([ui-kit-brief](ui-kit-brief.md)) đổi sang v2, làm Phòng chờ trước, sau đó Túi, Cửa hàng, Xưởng | Mảnh cửa sổ, tấm nền, ô, tab, nút 4 trạng thái | C2 duyệt | [C4](../../captures/2026-12-17/art-gunny-mobi/C4-BRIEF.md) | Chưa bắt đầu |
| C5 | Tranh VS phòng chờ, màn tải và đăng nhập, hiệu ứng mở khóa công trình | Chưa viết brief | C1, C4 | — | Sau |

### Rà cổng A C0

Claude rà ngày 2026-12-17, ảnh ở `captures/2026-12-17/art-gunny-mobi/out/c0/`. Nộp đủ tệp, không chép hình Gunny. Codex đề xuất V2. Claude chưa đề nghị chốt vì:
- Ba mức khác nhau ít, vẫn viền đen dày đều. Ở 640×360 gần như giống nhau. V3 chưa đạt "viền mảnh, mất viền ở vùng sáng".
- Cảm giác Gunny Mobi đến chủ yếu từ nền đảo, nhưng C0 chưa thử nền và `style-lock-v2.md` chưa có quy tắc nền.
- Ảnh V2 vượt số đo của chính khóa phong cách: vàng khoảng 17% trên Sân Đấu (mục tiêu 5–12%), khoảng 25% trên dải HUD (mục tiêu 10–22%).
- Nhân vật đối chiếu cao 21 px, không kiểm được độ hợp tông.
- HUD V3 đặt huy hiệu giữa cạnh, khó kéo giãn 9 mảnh.

Người dùng chọn làm thêm vòng V2.5 kèm mẫu nền đảo ([brief C0b](../../captures/2026-12-17/art-gunny-mobi/C0b-BRIEF.md)).

### Rà cổng A C0b

Claude rà ngày 2026-12-17, ảnh ở `captures/2026-12-17/art-gunny-mobi/out/c0b/`. Nộp đủ tệp, không chép hình Gunny, không đính kèm ảnh Gunny vào ImageGen.

| Hạng mục | Số đo (`do-so.txt`) | Kết luận |
| --- | --- | --- |
| Nền đảo | Bão hòa trung vị 71% (hiện tại 52%) | **Duyệt hướng.** Cỏ chuyển sáng tối, tán dày ở mép, vách đá nhiều lớp, sương chân vách. Nhãn vẫn đọc được ở 640×360. Đường quanh bãi tập và chân Xưởng xê dịch so với WebP, sửa khi vẽ toàn đảo ở C1 |
| Xưởng Rèn | Vàng 8,5%, bão hòa 73% | Màu đạt |
| Sân Đấu | Pixel tối 0,04% (V2 2,87%), vàng 10,8%, bão hòa 42% | **Không đạt.** Mất hẳn viền. Prompt tự đổi cổng vòm vàng thành đá kem, mất dấu hiệu nhận diện và nhạt màu |
| HUD | Vàng 13,1% (mục tiêu 15–25%) | **Không đạt.** Không viền, gờ vàng mảnh, trông như nhựa. Khung avatar đã có tấm nền và vành trong, hai đầu kéo giãn 9 mảnh được |
| Nhân vật | — | Chibi viền đậm cạnh công trình không viền như hai game khác nhau |

Prompt có ghi viền mảnh 4–5 px nhưng ImageGen bỏ qua. Vì vậy C0c dựng viền ngoài bằng script.

Cùng ngày người dùng quyết định vẽ lại nhân vật chibi theo Gunny Mobi ([MB-22](chibi-v2.md)). Từ đây nét của Sảnh khớp với khóa nét nhân vật mới (nét mảnh màu theo vật liệu, mất nét ở mép sáng), không khớp với sprite phi công cũ. Người dùng duyệt nền đảo V2.5 và giao [brief C0c](../../captures/2026-12-17/art-gunny-mobi/C0c-BRIEF.md).

Sau C2, Claude gom màu và font vào Theme chung (phương án B của đợt review) để thay `StyleBoxFlat` bằng `StyleBoxTexture` ở một chỗ.

Cách gửi:
- Mỗi chặng gửi Codex một câu: "Đọc `captures/2026-12-17/art-gunny-mobi/C<n>-BRIEF.md`, làm cổng A rồi dừng chờ duyệt."
- Duyệt cổng A xong thì gửi: "Làm cổng B của C<n> theo brief rồi dừng."

## Học gì từ Gunny Mobi và không được chép gì

Đặc điểm quan sát từ ảnh tham chiếu 03, dùng làm hướng cho khóa phong cách v2:

| Đặc điểm | Gunny Mobi | Skyline hiện tại |
| --- | --- | --- |
| Độ bão hòa | Rất đậm, màu đá quý: tím, hồng, cam, xanh ngọc, vàng kim | Vừa, ngả pastel |
| Viền | Mảnh hơn, tối và đổi màu theo vật. Mép sáng có viền sáng | Nâu ấm dày đều mọi nơi |
| Tô bóng | Chuyển màu mềm, 2–3 tầng, điểm bóng trắng rõ trên mái và kim loại | Tô phẳng, một tầng bóng |
| Kim loại vàng | Viền mái, cột, khung UI đều có vàng ánh kim | Đồng thau phẳng, ít |
| Mật độ | Dày: hoa, cây, đèn, bậc đá. Đảo có chiều sâu, có sương và mây dưới | Thoáng, nhiều mặt cỏ trống |
| Chữ nhãn | To, trắng hoặc vàng, viền nâu đậm, đổ bóng | Nhỏ hơn, trắng viền tối, có ổ khóa đứng trước |
| Khung UI | Khung vàng chạm, nút tròn bóng, khay dock gỗ và vàng | Khối navy phẳng |

**Không được chép:** hình công trình (mái vòm đấu trường, lâu đài hồng, học viện…), tên khu, logo, nhân vật, bố cục y nguyên, icon, khung UI cụ thể. Chỉ học các đặc điểm trong bảng. Nhân vật chibi và trang bị giữ [khóa phong cách hiện tại](../skills/skyline-equipment-art/prompts/style-lock.md). Vì vậy C0 phải chứng minh art mới vẫn hợp khi đặt cạnh nhân vật.
