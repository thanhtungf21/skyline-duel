# Brief: Cổng B bản nháp ingame Set Cầu Thủ và Set Idol (SD-11)

Thiết kế: [docs/design/set-idol-va-cau-thu.md](../../../docs/design/set-idol-va-cau-thu.md). Brief cổng A: [BRIEF.md](BRIEF.md).

| Set | Cổng A | Đợt này |
| --- | --- | --- |
| Cầu Thủ · `set_soccer_striker` | Đã duyệt 2026-12-18: dáng 1 · Chạm bóng, giữ màu và dải lam tươi giữa hai sọc ([tờ duyệt](out/set_soccer_striker/concept/GHI-CHU-CONG-A.md)) | Đã duyệt 2026-12-18, đã tích hợp (`b850806`) |
| Idol Sân Khấu · `set_stage_idol` | Đã duyệt 2026-12-18: phương án 1 · cầm micro ([tờ duyệt](out/set_stage_idol/concept/GHI-CHU-CONG-A.md)) | **Chưa làm.** Người dùng làm sau. Giao Codex bằng [PROMPT-CODEX-IDOL-CONG-B.md](PROMPT-CODEX-IDOL-CONG-B.md) |

**Chỉ avatar ngoài trận.** Hình trận vẽ ở đợt 2, sau khi MB-23 chốt skeleton. Đạo cụ (bóng, micro) chỉ ở avatar.

**Chỉ cổng B.** Không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`, `docs/` của repo. Mọi thay đổi mã để xem thử làm trong một **bản sao tạm** (mục 3) rồi xóa. Kết quả ghi vào `out/<item_id>/ingame/`. Trình xong **dừng**, chờ người dùng duyệt. Không commit.

## 0. Cơ chế loại món: Set

Chép từ `docs/skills/skyline-equipment-art/co-che-loai-mon.md`:

- Set là **một nhân vật trọn vẹn vẽ riêng**, một lớp `set.png`. Không tháo lẻ, không ghép lên đầu, mặt NV0e của người chơi.
- Không theo khung mẫu. Chỉ giữ canvas 1200 × 1800, hình trong x 20–1180 và y 20–1580, điểm chạm đất y1560, cỡ đầu bằng bộ mặc định ±10%.
- **Không đổi theo giới người chơi.** Cầu Thủ luôn là nam, Idol luôn là nữ, kể cả trên tài khoản giới kia.
- Khi mặc Set, avatar chỉ vẽ Set, Vũ khí và Cánh. Mặt, Mắt, Tóc, Nón, Kính, Áo bị ẩn nhưng vẫn lưu và vẫn tính chỉ số.
- Trong trận: bộ sprite riêng, làm ở đợt 2. Đợt này không đụng hình trận.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` mục Hai cổng duyệt, bước 4.
- `docs/workflow/screen-capture.md`: chụp trên màn hình ảo, không mở game trên desktop.
- `equipment/nv1_avatar.gd` (`draw`, `layers`, `item_icon`, `_paint`) và `art/equipment/nv1/layers.json`: avatar ngoài trận vẽ trên canvas SK1, gốc tọa độ mỗi lớp lấy từ `layers.json`, đế ở `SOLE` (600, 1560).
- `equipment/figure_stage.gd`: khung Túi, thẻ Nhân vật, Cửa hàng, Phòng chờ dùng chung `layout` (`REACH` 30 px rig ≈ ±702 px canvas quanh x600).
- `ui/match_hud.gd` `_draw_portrait`: chân dung HUD trong trận cũng vẽ qua `Nv1.draw`, cắt dải SK1 y170–780.
- Mẫu ghi chú cổng B: `captures/2026-12-18/chibi-v2-rework/out/r1/shirt_pilot/ingame/GHI-CHU-INGAME.md`.

## 2. Nguồn

| Set | Lớp trọn đã duyệt |
| --- | --- |
| Cầu Thủ | `out/set_soccer_striker/concept/set.png` (dáng 1). Dùng nguyên, không vẽ lại, không sửa dải lam |
| Idol | `out/set_stage_idol/concept/ghep-nu.png` là hình trọn đã duyệt. Làm phẳng thành `set.png` cùng canvas, kiểm không còn lớp đầu, mặt nào của khung mẫu bị lệch |

## 3. Xem thử trong Godot bằng bản sao tạm

> **Đã cũ với Idol (2026-12-18).** Mã đã vẽ Set trọn từ `b850806` (cờ `full_avatar`), không còn sửa `Nv1.layers` hay `NV_ART`. Idol theo bước trong [PROMPT-CODEX-IDOL-CONG-B.md](PROMPT-CODEX-IDOL-CONG-B.md).

Mã hiện tại chưa vẽ được Set một lớp (`Nv1.layers` mới thay Áo, Tóc, Nón và giữ đầu của khung). Không sửa repo. Làm như sau:

1. Tạo bản sao tạm ngoài repo, ví dụ `git worktree add --detach <thư-mục-tạm>/set-xem-thu HEAD`.
2. Trong bản sao tạm:
   - Cắt `set.png` theo hộp alpha, lưu `art/equipment/nv1/<item_id>.png`, ghi gốc tọa độ góc trên trái vào `layers.json` với khóa `<item_id>`. Thêm icon `<item_id>_icon.png` 192 × 192.
   - Trong `Nv1.layers`, khi `gear.outfit` là một Set trọn thì trả về đúng một lớp `{"layer": "<item_id>"}` và bỏ mọi lớp thân, đầu, mặt, mắt, tóc, nón, kính. Thêm `<item_id>` vào `NV_ART` để `item_icon` tìm được icon.
   - Thêm mục tạm vào nhóm `outfit` của `equipment/catalog.json`, mẫu `outfit_male_wind_ninja`: `kind: cosmetic`, `slot_type: outfit`, `designed_for` (`male` cho Cầu Thủ, `female` cho Idol), tên tạm "Cầu Thủ", "Idol Sân Khấu". Thêm vào `offers` để chụp Cửa hàng.
3. Chạy kịch bản chụp với `XDG_DATA_HOME="$(mktemp -d)"` để không đổi hồ sơ thật. Kịch bản đặt trong bản sao tạm, chép từ `tools/captures/sd15_tui_ingame.gd` và `tools/captures/sd16_shop.gd`.
4. Lưu `git diff` của bản sao tạm thành `out/<item_id>/ingame/xem-thu.patch` (không kèm PNG), để Claude dùng khi tích hợp. Chép kịch bản chụp vào `out/<item_id>/ingame/`. Xóa bản sao tạm bằng `git worktree remove`.

## 4. Cổng B · tờ phải trình (`out/<item_id>/ingame/`)

| Tệp | Nội dung |
| --- | --- |
| `<item_id>.png` | Lớp đã cắt theo hộp alpha, kèm gốc tọa độ trong ghi chú |
| `<item_id>_icon.png` | Icon Túi và Cửa hàng 192 × 192, nền trong suốt, ghép từ avatar. Cầu Thủ: thân trên và bóng phải đọc được ở ô Túi. Kèm bản 64 px để xem ở ô nhỏ |
| `tui-960.png`, `tui-640.png` | Túi, mặc Set trên tài khoản cùng giới |
| `tui-khac-gioi-960.png` | Túi trên tài khoản giới kia: vẫn hiện đúng nhân vật của Set |
| `tui-an-set-960.png` | Bật Ẩn Set trong Túi: hiện lại đúng bộ đang mặc bên dưới (có tóc, nón, áo khác mặc định) |
| `nhan-vat-960.png`, `nhan-vat-640.png` | Thẻ Nhân vật |
| `phong-960.png`, `phong-640.png` | Phòng chờ, Set đứng cạnh ít nhất một nhân vật mặc định nam và một nữ, cùng đường đế |
| `cua-hang-960.png`, `cua-hang-640.png` | Cửa hàng: ô hàng có icon và khung thử đồ |
| `hud-chan-dung-960.png` | Chân dung HUD trong trận khi mặc Set, kèm crop 3× ô chân dung. Kiểm mặt nằm trong ô, không bị cắt mất mắt hay chỉ thấy tóc, băng đô |
| `vu-khi-960.png` | Một vũ khí và Cánh (nếu có) cùng Set ở khung nào đang vẽ chúng. Ghi rõ nếu khung ngoài trận chưa vẽ vũ khí |
| `GHI-CHU-INGAME.md` | Mục 5 |

Mọi ảnh chụp bằng Godot trên màn hình ảo. Nhãn, khung, thước trên tờ ghép vẽ bằng script PIL.

## 5. Kiểm và ghi chú

Ghi vào `GHI-CHU-INGAME.md`:

- Gốc tọa độ, kích thước lớp đã cắt, đế y1560 sau khi cắt.
- **Cỡ đầu trên màn**: đo sọ tới cằm của Set và nhân vật mặc định đứng cạnh ở Phòng 960, tính bằng px màn hình. Lệch quá ±10% là lỗi.
- Set nằm gọn trong khung `figure_stage` ở mọi màn (chân sút, bóng, đuôi băng đô, micro không bị cắt). Ghi màn nào sát mép.
- Ở 640 còn đọc được: Cầu Thủ là áo lam sọc trắng, giày cam, bóng. Idol là tóc bạch kim, headset, áo khoác trắng.
- Ẩn Set và tháo Set trả lại đúng bộ cũ. Mặc Set rồi tải lại hồ sơ vẫn giữ.
- Chân dung HUD: phần nào của mặt nằm trong ô. Nếu lệch, đề xuất cách sửa (khung cắt riêng cho Set), **không** sửa ảnh Set.
- Bảng chỗ lệch so với concept đã duyệt, nếu có.
- Việc cần làm khi tích hợp: những gì trong `xem-thu.patch` phải viết lại cho đúng (Set trọn thay cầu nối `SETS`, `SET_HEADS`), test cần thêm, `catalog_revision`, mipmap trong `.import`.

## 6. Ràng buộc

- Không sửa repo ngoài `captures/2026-12-18/set-idol-chien-tuong/out/`. Không commit. Không mở game trên desktop.
- Không vẽ lại hay chỉnh màu Set. Thấy lỗi hình thì ghi vào ghi chú để người dùng quyết.
- Không đọc, nạp hay chép từ `archive/` và `art/archive/`.
- Trình Cầu Thủ xong thì dừng. Idol làm sau khi người dùng xem Cầu Thủ, trừ khi người dùng bảo làm cả hai một lượt.
