# SD-15 — Túi, trang bị và chỉ số cá nhân theo Gunny 4.1

Kế hoạch sửa giao diện Túi (`ui/equipment.gd`) và trang Nhân vật (`ui/player_menu.gd`) sau khi rà với cửa sổ Túi và Thông tin của DDTank41. Làm theo thứ tự **Pha A → Pha B → Pha C**. Mỗi bước có tệp, hàm cần sửa, tiêu chí nghiệm thu và cách kiểm. Đánh dấu ô `[ ]` khi xong bước.

- [Mục tiêu và phạm vi](#mục-tiêu-và-phạm-vi)
- [Hiện trạng](#hiện-trạng)
- [Đối chiếu với DDTank41](#đối-chiếu-với-ddtank41)
- [Quyết định cần chốt trước khi làm](#quyết-định-cần-chốt-trước-khi-làm)
- [Quy ước chung cho mọi bước](#quy-ước-chung-cho-mọi-bước)
- [Pha A · Sửa lỗi và hiện thông tin đã có](#pha-a--sửa-lỗi-và-hiện-thông-tin-đã-có)
- [Pha B · Tab Nhân vật theo bố cục 4.1](#pha-b--tab-nhân-vật-theo-bố-cục-41)
- [Pha C · Tùy chọn sau chơi thử](#pha-c--tùy-chọn-sau-chơi-thử)
- [Pha D · Trang thông tin cá nhân theo concept Gunny](#pha-d--trang-thông-tin-cá-nhân-theo-concept-gunny)
- [Pha E · 16 ô đeo và styling ô theo concept Gunny rõ nét](#pha-e--16-ô-đeo-và-styling-ô-theo-concept-gunny-rõ-nét)
- [Pha F · Cả cửa sổ theo số đo concept 02 và công tắc Ẩn](#pha-f--cả-cửa-sổ-theo-số-đo-concept-02-và-công-tắc-ẩn)
- [Kiểm tra cuối và tài liệu cần cập nhật](#kiểm-tra-cuối-và-tài-liệu-cần-cập-nhật)

## Mục tiêu và phạm vi

Người chơi mở Túi phải trả lời được ba câu hỏi mà không cần bấm thử: **mình đang mạnh bao nhiêu**, **món này hơn hay kém món đang mặc**, và **làm sao để mặc nó**.

| Trong phạm vi | Ngoài phạm vi |
| --- | --- |
| Tab đầu của Túi, khung chi tiết, lưới ô, chân Túi, trang Nhân vật ở Sảnh | Luật trận và công thức chỉ số (`battle/match_rules.gd`, `equipment/economy.gd` chỉ được đọc, không đổi số) |
| Hiển thị chỉ số tổng và chỉ số suy ra từ hàm sẵn có | Thêm ô trang bị mới của 4.1 (cánh, nhẫn, dây chuyền, huy hiệu, vũ khí phụ) |
| Cách mặc: bấm lại món đang chọn, bấm đúp, chuột phải, phím | Kho đồ online (SD-06, SD-11 P5) |
| Kéo thả, tooltip nhiều tầng, thống nhất ba tab (Pha C, tùy chọn) | Ảnh asset mới trong `art/` (nếu cần icon ô trống thì theo [quy trình trang bị](../workflow/asset-requests.md)) |

## Hiện trạng

Ảnh chụp bằng `tools/captures/sd15_bag_info.gd` trên màn hình ảo, hồ sơ mặc định.

| Màn | Ảnh |
| --- | --- |
| Nhân vật ở Sảnh | [01-nhan-vat-sanh-960](../../screenshots/sd-15/hien-trang/01-nhan-vat-sanh-960.png) |
| Túi · Thông tin cá nhân | [02-tui-trang-phuc-960](../../screenshots/sd-15/hien-trang/02-tui-trang-phuc-960.png) · [05-tui-trang-phuc-640](../../screenshots/sd-15/hien-trang/05-tui-trang-phuc-640.png) |
| Túi · Vũ khí | [03-tui-vu-khi-960](../../screenshots/sd-15/hien-trang/03-tui-vu-khi-960.png) |
| Túi · Đạo cụ | [04-tui-dao-cu-960](../../screenshots/sd-15/hien-trang/04-tui-dao-cu-960.png) |

### Các điểm lệch

Mã `L*` được dẫn trong từng bước bên dưới để kiểm không sót.

| Mã | Hiện tại | Gunny 4.1 (DDTank41) | Mức | Xử lý ở |
| --- | --- | --- | --- | --- |
| L1 | Chỉ hiện phần **cộng từ trang bị**. Không có tổng chỉ số, không có Sát thương, Giáp, Thể lực, Chí mạng. | 4 chỉ số gốc dạng tổng (lưới 2×2) và cột Sát thương, Giáp, HP, Thể lực. Mỗi chỉ số có tooltip một dòng. | Cao | B3, B4 |
| L2 | Chỉ số nằm ở hai nơi: trang Nhân vật (Sảnh) và tab "Thông tin cá nhân" của Túi. Tên tab không khớp nội dung (tủ trang phục). | Một cửa sổ: thông tin bên trái, túi bên phải. | Cao | B1, B6 |
| L3 | Tab trang phục chỉ có dải chi tiết 48 px. `_compare()` tính "Nếu mặc: …" nhưng `detail_note` bị ẩn. | Tooltip đầy đủ, không có so sánh. | Cao | A5 |
| L4 | Mặc bằng chuột phải, chỉ được nhắc trong tooltip. Không có phản hồi ở ô đích. | Bấm đúp để mặc, kéo thả. Khi kéo, ô hợp lệ nhấp nháy (`playerInfoCellShine`). | Cao | A8, B5, C1 |
| L5 | Chip "Nhanh +..." bị cắt ở trang Nhân vật. Tab Vũ khí: ô chọn kiểu dáng đè dòng "Công 100 · Thủ 100". Nhãn lọc "Nguyên li..." bị cắt. | Không có. | Cao | A1, A2, A3 |
| L6 | Hình nhân vật có 5 ô, Vũ khí nằm ở tab riêng. | Ô Vũ khí nằm dưới hình nhân vật. | Vừa | B2 |
| L7 | Túi ẩn ví (`player_menu.open` ẩn `wallet_chips` khi `page == "bag"`) dù có nút Gia hạn tốn Xu khóa. | Vàng, Xu, Quà, Huân chương ở chân túi, mỗi loại có tooltip. | Vừa | A6 |
| L8 | Cấp và kinh nghiệm chỉ là chữ "Cấp 1 · KN 0/4". Túi không có. | Thanh KN 108×18 hiện %, tooltip "hiện tại/cần". | Vừa | B3 |
| L9 | Ba tab ba kiểu: ô navy nhỏ, thẻ to, nền giấy kem. | Một lưới 7 cột, 48 ô mỗi trang, số đếm, nút Sắp xếp. | Vừa | C3, C4 |
| L10 | Ô chỉ có dấu ✓. Không hiện +N, hạn dùng. | Món hết hạn có lớp phủ và xám. +N chỉ có trong tooltip. | Thấp | A7 |
| L11 | Ở 640×360, chữ phụ khoảng 8 px. Nút "Mở Xưởng" cao 20 px. | Không áp dụng. | Vừa | A4, A9 |

**Giữ nguyên:** ~~thử đồ trong bản nháp với Lưu và Hoàn tác~~ (bỏ ở Pha D9 2026-12-07: mặc là lưu ngay như 4.1), bấm ô đeo để lọc lưới, dấu ✓ món đang mặc, hình nhân vật lớn, tìm kiếm và lọc theo loại.

## Đối chiếu với DDTank41

Repo `pnkl1999/DDTank41`, commit `7fcb552`. Đường dẫn tính từ `Source Flash/`. Clone theo [hướng dẫn tra hai repo](../design/gunny-reference-sources.md#tra-hai-repo-bằng-codex-hoặc-claude).

| Phần | Tệp và hàm | Điều lấy về |
| --- | --- | --- |
| Khung và chia đôi | `src/bagAndInfo/BagAndGiftFrame.as`, `BagAndInfoFrame.initView` | 868×545. Trái `PlayerInfoView`, phải `BagView`. Esc đóng. |
| Ô đeo | `src/bagAndInfo/info/PlayerInfoView.as` → `creatCells`, `initPos`, `getCellIndex`; XML `pos1..19` trong `FlashSV1/ui/vietnam/xml/bagAndInfo.xml` | Ô đặt hai bên hình nhân vật, Vũ khí ở hàng dưới (137,271). |
| Chỉ số | `PlayerInfoView.updatePersonInfo`; `StaticFormula.getDamage/getRecovery/getMaxHp/getEnergy`; `PropTxtTip` | Lưới 2×2 Công, Nhanh, Thủ, May. Cột suy ra x=305. Mỗi chỉ số có tooltip. |
| Cấp và KN | `src/bagAndInfo/info/LevelProgress.as` | Thanh hiện %, tooltip số hiện tại/cần. |
| Phản hồi khi kéo | `BagAndInfoFrame.__startShine` → `PlayerInfoView.startShine` | Chỉ ô hợp lệ sáng, lọc theo giới tính. |
| Mặc | `src/bagAndInfo/bag/BagView.as` → `__cellClick`, bấm đúp → `getDressEquipPlace` | Bấm đúp để mặc, từ chối khi hết hạn hoặc sai giới tính. |
| Tooltip món | `src/ddt/view/tips/GoodTip.as` → `updateView` | Thứ tự: tên (+N) theo màu chất lượng, loại, chỉ số chính, 4 chỉ số, yêu cầu, mô tả, khóa, thời hạn. |
| Tiền | `BagView.initMoneyTexts` | Ví ở chân túi, mỗi loại có tooltip cách kiếm. |

**Lệch có chủ ý:** không phân trang 48 ô (web cuộn dọc tiện hơn), Lực chiến chỉ để khoe (Q1), bỏ bản nháp thử đồ từ Pha D (D9).

## Quyết định cần chốt trước khi làm

| Mã | Câu hỏi | Đề xuất | Chặn bước |
| --- | --- | --- | --- |
| Q1 | Có hiện **Lực chiến** không? Luật chưa có chỉ số này ([SD-10 G17–G20](sd-10-stats.md#6-câu-hỏi-bổ-sung)). | **Đã chốt 2026-12-08:** công thức DDTank, chỉ để khoe ([SD-10](sd-10-stats.md#lực-chiến)). Hiện ở hàng tên của Túi (B3). | B3 |
| Q2 | Thao tác mặc chính là gì? | **Bấm lần nữa vào món đang chọn** để mặc (chạy được với chuột, chạm, Enter). Giữ chuột phải và bấm đúp làm lối tắt. | A8 |
| Q3 | Trang Nhân vật ở Sảnh giữ hay bỏ? | Giữ dạng thẻ tóm tắt: chân dung, tên, cấp + thanh KN, 4 chỉ số tổng, nút "Mở Túi" mở tab Nhân vật. | B6 |
| Q4 | Cỡ chữ tối thiểu? Dự án dùng `canvas_items` 960×540, nên ở 640×360 chữ thu còn 2/3. | Chữ cần đọc ≥ 15 px ở 960 (≈ 10 px ở 640). Chữ phụ ≥ 13 px. Nút cao ≥ 30 px. | A9 |
| Q5 | Có làm Pha C không? | Quyết sau chơi thử mốc 2. | C1–C4 |
| Q6 | Thống nhất ba tab theo tông nào? | Navy đậm của tab trang phục (hợp nền phòng thay đồ). | C3 |

Ghi kết quả chốt vào bảng [Quyết định đã chốt](#quyết-định-đã-chốt) ở cuối trang trước khi làm bước bị chặn.

## Quy ước chung cho mọi bước

1. Làm trên nhánh `sd-15/tui-thong-tin-nhan-vat`. Hỏi trước mỗi lần commit hoặc push.
2. Dùng màu và hàm dựng sẵn: `BAG_*` trong `ui/equipment.gd`, `S.*` trong `ui/player_ui.gd`, `UI.panel_style` trong `ui/duel_ui.gd`. Không thêm mã màu mới nếu đã có hằng tương ứng.
3. Chỉ đọc số từ `Economy.gear_stats`, `Economy.weapon_combat`, `Level.progress`, `MatchRules.stamina_cap` hoặc các hằng `MAX_STAMINA`, `STAMINA_AGILITY_STEP`. Không chép công thức vào UI.
4. Sau mỗi bước:
   - `godot --headless --path . --script res://tests/ui_smoke.gd` đạt.
   - Chụp lại bằng `tools/capture-script.sh res://tools/captures/sd15_bag_info.gd` (máy không có Xvfb thì đặt `SKYLINE_XVFB`, Godot ngoài PATH thì đặt `GODOT_BIN`) và xem ảnh ở 960×540 và 640×360.
   - Không có chữ bị cắt `…` ngoài chủ ý, không có phần tử chồng nhau.
5. Mỗi bước thêm ít nhất một kiểm tra vào `tests/ui_smoke.gd`, gần các ca Túi hiện có (quanh dòng "The toolbar opens the owned inventory").
6. Chuyển động (nhấp nháy ô đích, …) phải tắt khi `Rig.reduced_motion` bật.

## Pha A · Sửa lỗi và hiện thông tin đã có

Mục tiêu: không đổi bố cục lớn, sửa lỗi hiển thị và đưa ra những gì đã tính sẵn. Ước lượng 0,5–1 ngày.

### A1 · Chip chỉ số trang Nhân vật bị cắt (L5)

- [x] **Sửa:** `ui/player_menu.gd` → `_build_person()`. Năm chip `Rect2(16 + index * 71, 266, 67, 30)` quá hẹp cho "Nhanh +100".
- **Cách làm:** đổi thành hai hàng (3 + 2 chip, mỗi chip rộng ≈ 113 px) hoặc tính rộng chip theo `font.get_string_size`. Nếu làm B6 ngay sau thì chỉ cần không cắt chữ.
- **Nghiệm thu:** các chip hiện đủ "Nhanh +100", "May +100" khi chỉ số đạt 4 chữ số (thử bằng bảng quản trị SD-14, Ctrl+Shift+D, đặt Nhanh 1000).
- **Smoke:** kiểm `label.get_minimum_size().x <= chip.size.x` cho mọi chip.
- **Đã làm (2026-12-04):** hai hàng 3 + 2 chip 115×28, chữ 13 px căn giữa, khung Nhân vật cao 382 px (vẫn trên thanh công cụ). Smoke đo "Nhanh +9999" vừa chip và khung không chạm thanh công cụ. Kèm sửa test: thêm `_scene()` chờ scene mới sau khi đổi scene, vì trên Godot 4.7.2 headless `current_scene` có thể còn null sau 4 `physics_frame` (lỗi có sẵn trên `main`).

### A2 · Tab Vũ khí: ô kiểu dáng đè chỉ số (L5)

- [x] **Sửa:** `ui/equipment.gd` → `_build_bag()` nhánh `bag_tab == "weapons"` (`skin_picker` ở `Vector2(18, 299)`) và `_refresh_bag()` (đặt `detail_note.text` 3 dòng ở y 291).
- **Cách làm:** xếp lại cột chi tiết từ trên xuống: ảnh (19–193), tên (198), loại hoặc góc bắn (238), Sát thương (267), 4 chỉ số trên hai dòng (290–325), ô kiểu dáng (330–360, chỉ hiện với Súng chuẩn), nút chính, nút phụ. Khi có ô kiểu dáng, chuyển "Đang trang bị" thành nhãn trạng thái trên nút chính hoặc trong `detail_type`.
- **Nghiệm thu:** Súng chuẩn, Pháo, Lu Gạch đều không chồng chữ. Khi Súng chuẩn đang mặc vẫn đọc được trạng thái.
- **Smoke:** kiểm `skin_picker.get_rect()` không giao `detail_note.get_rect()` khi chọn Súng chuẩn.
- **Đã làm (2026-12-04):** khung ảnh còn 213×150 (vòng tròn nền tính theo khung), cột tên 172 · loại 206 · Sát thương 233 · 4 chỉ số 260 · kiểu dáng 298 · nhãn trạng thái `detail_status` 330 · nút chính 350 · nút phụ 383, hai nút cao 30 px (tab Vũ khí đã đạt A4). Smoke kiểm 5 phần tử không giao nhau và nằm trong khung. Ảnh 960×540, 640×360 với Súng chuẩn và Pháo đã xem.

### A3 · Nhãn lọc bị cắt (L5)

- [x] **Sửa:** `PROP_FILTERS`, `CLOTHING_FILTERS`, `SHOP_FILTERS` đang ghi cứng chiều rộng (vd `["materials", "Nguyên liệu", 78]`) và `_build_filters()`.
- **Cách làm:** tính rộng = `font.get_string_size(title, …, font_size).x + padding`, bỏ cột rộng cứng. Nếu tổng rộng vượt khung, giảm cỡ chữ 1 bậc hoặc rút "Nguyên liệu" thành "NL" kèm tooltip đầy đủ.
- **Nghiệm thu:** mọi nhãn lọc ở ba danh sách hiện đủ chữ ở 960×540.
- **Đã làm (2026-12-04):** bỏ cột rộng cứng khỏi ba danh sách lọc. `_build_filters(definitions, at, right)` đo chữ bằng font mặc định cộng 16 px, hạ cỡ 14 → 13 → 12 khi hàng vượt mép phải (tab Đạo cụ dừng trước khung chi tiết). Smoke `_filters_fit` kiểm chữ vừa nút và nút không vượt mép ở tab Đạo cụ và Trang phục.

### A4 · Nút phụ quá thấp (L11)

- [x] **Sửa:** `secondary_action` ở `Rect2(18, 395, 201, 20)` trong `_build_bag()`.
- **Cách làm:** cao ≥ 30 px. Dồn nút chính lên hoặc đặt hai nút cạnh nhau (mỗi nút ≈ 98 px) khi có cả hai.
- **Nghiệm thu:** cả hai nút ≥ 30 px, không vượt đáy khung chi tiết (415).
- **Đã làm (2026-12-04):** mặc định (tab Đạo cụ) nút chính 32 px ở y 346, nút phụ 30 px ở y 381, `detail_note` còn 52 px. Tab Vũ khí đã đạt từ A2, tab Trang phục sẵn 31 px. Smoke kiểm nút phụ ≥ 30 px, nằm trong khung và không giao nút chính.

### A5 · Hiện chênh lệch "Nếu mặc" ở tab trang phục (L3)

- [x] **Sửa:** `_build_bag()` nhánh `if cloth:` đang `detail_note.hide()`. `_compare()` đã trả về chuỗi "Nếu mặc: +x Công · −y Nhanh".
- **Cách làm:**
  1. Tăng dải chi tiết từ 48 lên ≈ 64 px (giảm vùng lưới, `scroller.size.y` tương ứng).
  2. Hàng 1: tên + loại, nút Mặc/Tháo và nút phụ bên phải như cũ. Hàng 2: chênh lệch.
  3. Đổi `_compare()` trả về danh sách `[{stat, delta}]`, hoặc thêm hàm mới, để tô **tăng màu xanh, giảm màu đỏ** bằng `RichTextLabel` (BBCode `[color]`). Kèm dấu +/−, không chỉ dựa vào màu.
  4. Món đang mặc: hiện "Đang mặc". Món trang trí: "Chỉ đổi ngoại hình".
- **Nghiệm thu:** chọn Áo Phi công khi đang mặc áo khác hiện đúng chênh lệch theo `Economy.gear_stats`. Món trang trí không hiện số.
- **Smoke:** chọn `Economy.FORGE_ITEM` khi chưa mặc → dòng chênh lệch không rỗng và bắt đầu bằng "Nếu mặc".
- **Đã làm (2026-12-04):** dải chi tiết 64 px (y 410), lưới đáy 405. Hàng 2 là `detail_compare` (`RichTextLabel` 13 px): "Nếu mặc: +x Công" tăng xanh `BAG_UP`, giảm đỏ `BAG_DOWN`, có dấu +/−; món đang mặc "Đang mặc"/"Đang thử"; trang trí "Chỉ đổi ngoại hình"; Set "Đổi toàn bộ ngoại hình". `detail_type` ở tab này giữ loại và thời hạn. Tính chênh lệch tách ra `_stat_changes()`, `_compare()` dùng lại. Tên món ở dải này 17 px.

### A6 · Ví trong Túi (L7)

- [x] **Sửa:** chân Túi trong `_build_bag()` (`footer`, `status` rộng 384 px). Ví ở Sảnh là `wallet_chips` của `ui/player_menu.gd`.
- **Cách làm:** thu `status` còn ≈ 150 px. Thêm 3 chip nhỏ (icon + số) cho Vàng, Xu, Xu khóa giữa `status` và "Hoàn tác". Dùng lại `PlayerMenu._format_balance` (đưa sang `S` nếu cần dùng chung). Mỗi chip có tooltip cách kiếm. Cập nhật khi `profile_changed`.
- **Nghiệm thu:** Gia hạn xong, số Xu khóa ở chân giảm ngay. Số dư 1.000.000.000 vẫn vừa chip (dùng định dạng rút gọn như ở Sảnh).
- **Smoke:** mở Túi, so chip Xu khóa với `PlayerMenu._format_balance(profile.wallet.bound)`.
- **Đã làm (2026-12-04):** chân Túi: trạng thái 190 px (13 px, xuống dòng), ba chip 86 px Vàng · Xu · Xu khóa (đồng xu có chữ V/X/K, tooltip tên và cách kiếm), Hoàn tác 130, Lưu 182. Số dùng `short_balance()` trong `ui/equipment.gd`: dưới 1 triệu giữ dấu chấm như Sảnh, từ 1 triệu rút gọn "1,2 Tr", "1,2 Tỷ". Chip cập nhật trong `_refresh_bag()` (chạy lại sau Gia hạn). Smoke so chip Xu khóa với `short_balance(balance)` và đo "1 Tỷ" vừa chip.

### A7 · Dấu +N và hạn dùng trên ô (L10)

- [x] **Sửa:** `_draw_card()`, `_draw_mark()` (đã vẽ ✓), `_duration()`.
- **Cách làm:**
  - Góc trên trái: "+N" khi cấp cường hóa > 0 (lấy như trong `_refresh_bag`: `Economy.weapon_level` cho vũ khí, `enhance_level` của bản ghi cho mũ, áo).
  - Góc dưới trái: "3n" hoặc "5g" khi còn dưới 3 ngày, màu cam.
  - Hết hạn: phủ mờ toàn ô, icon xám, nhãn "Hết hạn".
- **Nghiệm thu:** dùng bảng quản trị SD-14 nâng một vũ khí lên +5 và cho một món sắp hết hạn → thấy dấu trên ô. Ô vẫn đọc được ở 640×360.
- **Đã làm (2026-12-04):** `_draw_mark(cell, mark, fill, corner)` vẽ được bốn góc. "+N" góc trên trái (vũ khí qua `Economy.weapon_level`, món khác `enhance_level`), ✓ góc trên phải, "2n"/"5g" cam `BAG_WARN` góc dưới trái khi còn dưới 3 ngày (`_short_left()`), hết hạn phủ mờ cả ô và nhãn "Hết hạn". Đã xem ảnh có +5, 2n, Hết hạn ở 960 và 640. Smoke kiểm `_short_left` với 2 ngày, 5 giờ, 4 ngày và vĩnh viễn.

### A8 · Thao tác mặc dễ phát hiện (L4, Q2 đã chốt)

- [x] **Sửa:** `_choose()`, `_quick_equip()`, `_activate()`.
- **Cách làm:**
  1. `_choose(index)`: nếu món đã là `selected_id` thì gọi `_activate(true)` (mặc hoặc tháo). Như vậy bấm lần hai, chạm lần hai hay Enter lần hai đều mặc.
  2. `_quick_equip`: nhận thêm `event.double_click` với chuột trái. Giữ chuột phải.
  3. Đổi tooltip ô từ "Chuột phải để trang bị" thành "Bấm lần nữa để mặc · Chuột phải: mặc nhanh". Thêm gợi ý ngắn ở dải chi tiết khi vừa chọn món chưa mặc.
  4. Không áp dụng cho tab Đạo cụ.
- **Nghiệm thu:** chuột (bấm hai lần, bấm đúp, chuột phải), bàn phím (Tab tới ô, Enter hai lần) đều mặc vào bản nháp và chưa lưu hồ sơ.
- **Smoke:** giữ các ca chuột phải hiện có. Thêm ca bấm trái hai lần và ca `ui_accept` hai lần.
- **Đã làm (2026-12-04):** `_choose()` gọi `_activate(true)` khi chọn lại món đang chọn (tab Trang phục và Vũ khí). Chỉ mặc, không tháo, để bấm nhầm không làm mất đồ; tháo bằng nút ở dải chi tiết. Không cần bắt `double_click` riêng: bấm đúp là hai lần nhấn nên đi cùng đường. Lần chọn đầu một món mặc được thì chân Túi ghi "Bấm lần nữa để mặc"; tooltip ô là "Bấm lần nữa để mặc · Chuột phải: mặc nhanh". Smoke: bấm trái hai lần mặc Áo vào nháp mà chưa lưu, bấm thêm không tháo, Enter hai lần trên ô đang focus cũng mặc.

### A9 · Cỡ chữ và vùng bấm tối thiểu (L11, Q4 đã chốt)

- [x] **Sửa:** các nhãn 11–12 px trong `_build_bag()` và `_build_fitting()` (vd `detail_type` 11–12, nhãn ô đeo 12, `fitting_stats` 13).
- **Cách làm:** áp mức trong Q4. Khi không đủ chỗ, bỏ chữ thừa thay vì thu nhỏ (vd bỏ "Skyline Duel" cạnh "Túi đồ" ở 640×360).
- **Nghiệm thu:** ảnh 640×360 đọc được tên món, loại, chênh lệch, chỉ số.
- **Đã làm (2026-12-04):** nhãn lọc không xuống dưới 13 px, nút lọc cao 30 px (tab Đạo cụ thu ô tìm còn 250 px để hàng lọc vừa ở 13 px). Dải Trang phục: tên 17, loại 13, dòng "Nếu mặc" 15. Nhãn ô đeo 13, chỉ số cộng 15, `detail_note` 13, nhãn kiểu dáng Súng chuẩn 13 (rút chữ thành "Kiểu dáng · cùng chỉ số"). Dấu trên ô (+N, ✓, hạn, số lượng, Hết hạn) 13 px. Giữ "Skyline Duel" vì không thiếu chỗ. Smoke `_bag_sizes` duyệt mọi Label, RichTextLabel, Button đang hiện ở ba tab: chữ ≥ 13 px, nút có chữ ngoài lưới ≥ 30 px. Ảnh 640×360 đọc được tên, loại, chênh lệch và chỉ số.

**Xong Pha A khi:** A1–A9 đánh dấu, smoke đạt, ảnh hai kích thước đã xem. Chụp ảnh `review` vào `screenshots/sd-15/pha-a/`.

**Pha A đã xong (2026-12-04).** Ảnh review:

| Trang phục 960 | Trang phục 640 | Vũ khí 960 |
| --- | --- | --- |
| ![Tab Trang phục 960×540](../../screenshots/sd-15/pha-a/01-trang-phuc-960.png) | ![Tab Trang phục 640×360](../../screenshots/sd-15/pha-a/02-trang-phuc-640.png) | ![Tab Vũ khí 960×540](../../screenshots/sd-15/pha-a/03-vu-khi-960.png) |

| Đạo cụ 960 | Đạo cụ 640 | Cửa hàng 960 |
| --- | --- | --- |
| ![Tab Đạo cụ 960×540](../../screenshots/sd-15/pha-a/04-dao-cu-960.png) | ![Tab Đạo cụ 640×360](../../screenshots/sd-15/pha-a/05-dao-cu-640.png) | ![Cửa hàng 960×540](../../screenshots/sd-15/pha-a/06-cua-hang-960.png) |

## Pha B · Tab Nhân vật theo bố cục 4.1

Mục tiêu: một chỗ duy nhất để xem bộ đồ, chỉ số và túi. Ước lượng 2–3 ngày. Cần A xong trước.

### Khung dự kiến ở 960×540

```text
+- Túi đồ ------ [Nhân vật] [Vũ khí] [Đạo cụ] -------------------------+  y 0–59
| Cột trái x 18–398                | Cột phải x 410–942                |
| Khách P1      Cấp 7 [#####--] 62% | Trang phục sở hữu       [Tìm...]  |  y 66–110
| [Mũ ]                    [Kính]  | [Tất cả][Mũ][Tóc][Kính][Áo][Set]  |
| [Tóc]     (nhân vật)     [Set ]  | +- lưới 8 cột ------------------+ |
| [Áo ]                            | |                               | |
|           [Vũ khí]               | +-------------------------------+ |  y 112–330
| Công  100  Thủ 110 | Sát thương  | Mũ Bưu tá Mây · Mũ/Nón [Mặc][..] |
| Nhanh 100  May 100 | HP · Thể lực| Nếu mặc: +10 Thủ  -5 Nhanh        |  y 335–481
|                    | Chí mạng %  |                                   |
+- [Về sảnh] Bộ đã lưu  V 300  X 0  K 100   [Hoàn tác] [Lưu trang bị] -+  y 490–540
```

### B1 · Đổi tên và vai trò tab đầu (L2)

- [x] **Sửa:** `BAG_TABS` → `[["clothes", "Nhân vật"], …]`. Giữ khóa `"clothes"` để không vỡ `bag_selections` và smoke.
- **Nghiệm thu:** tab đầu ghi "Nhân vật". `ui_smoke` không cần đổi khóa.
- **Đã làm (2026-12-04):** `BAG_TABS` ghi "Nhân vật", khóa vẫn là `"clothes"`. Smoke kiểm nhãn tab.

### B2 · Ô Vũ khí trên hình nhân vật (L6)

- [x] **Sửa:** `FIT_SLOTS`, `_build_fitting()` (mảng `positions`), `_refresh_bag()` (vòng `slots`), `_filter_fit_slot()`.
- **Cách làm:**
  1. Thu hình nhân vật từ 155×251 còn ≈ 140×200 để chừa hàng dưới.
  2. Thêm ô `"weapon"` giữa dưới hình (theo 4.1, `pos7` (137,271)). Ô hiện icon vũ khí đang mặc trong bản nháp, kèm +N.
  3. Bấm ô Vũ khí → `_set_bag_tab("weapons")` và chọn vũ khí đang mặc, vì vũ khí nằm ở tab riêng.
  4. Ô trống: viền đứt, nhãn loại ở giữa, màu `BAG_SLOT_EDGE`. Không cần asset mới.
- **Nghiệm thu:** đổi vũ khí ở tab Vũ khí, quay lại tab Nhân vật thấy ô Vũ khí đổi theo trước khi lưu.
- **Smoke:** `slots.size() == 6`. Bấm ô Vũ khí mở tab Vũ khí với `selected_id` là vũ khí trong nháp.
- **Đã làm (2026-12-04):** `FIT_SLOTS` thêm `"weapon"`; hình nhân vật 155×188, ô Vũ khí 80×58 ở (142, 236) giữa dưới hình, hiện vũ khí của bản nháp (qua `Catalog.demo_loadout`). Ô trống vẽ viền đứt, ô có món cường hóa vẽ +N góc dưới trái. Bấm ô Vũ khí gọi `show_owned()` mở tab Vũ khí trên vũ khí đang mặc. Smoke kiểm `slots.size() == 6` và luồng bấm ô.

### B3 · Hàng tên, cấp và thanh kinh nghiệm (L8, Q1 đã chốt)

- [x] **Sửa:** `_build_fitting()` (hiện là `"Khách P1"` + "Trang bị đang mặc").
- **Cách làm:** tên bên trái. Bên phải "Cấp N" và thanh ≈ 120×12 dựng bằng `UI.meter` với `Level.progress(xp)` (như `guest_xp` ở Sảnh), chữ %. Tooltip "KN x / y". Cấp tối đa thì ghi "KN tối đa" và thanh đầy. Chừa chỗ Lực chiến nếu Q1 đồng ý sau này.
- **Nghiệm thu:** xp 0, giữa cấp và cấp 50 đều hiện đúng. Khớp nhãn ở Sảnh.
- **Đã làm (2026-12-04):** hàng đầu: "Khách P1" trái, "Cấp N" vàng, thanh 80×10 (`UI.meter`) và % bên phải; tooltip "KN x / y", cấp tối đa ghi "Tối đa" và thanh đầy. Chưa có Lực chiến (Q1).
- **Đã làm (2026-12-08):** "Lực chiến N" ở bên phải hàng tên, số màu tiêu đề cỡ 22, tooltip ghi nguồn và việc Phòng Công bằng không dùng. Mũi tên ▲/▼ theo món đang chọn, cùng `_try_on` với ▲▼ của bốn chỉ số. Không thêm vào dòng "Nếu mặc" vì dòng đó đã đầy với bốn chỉ số. Ảnh `captures/2026-12-08/sd15-luc-chien/`.

### B4 · Khối chỉ số tổng và chỉ số suy ra (L1)

- [x] **Sửa:** thay `fitting_stats` ("Chỉ số cộng từ trang bị") bằng khối mới trong `_build_fitting()` và `_refresh_bag()`.
- **Cách làm:**
  1. Tính `stats := Economy.gear_stats(profile, draft)` và `combat := Economy.weapon_combat(profile, draft, level)` với `level = Level.level_for_xp(profile.xp)`.
  2. Trái, lưới 2×2 theo 4.1: Công, Thủ / Nhanh, May. Số là tổng. Nếu bản nháp khác bản đã lưu, hiện mũi tên ▲▼ và chênh lệch so với `committed`.
  3. Phải, cột suy ra:

     | Dòng | Nguồn |
     | --- | --- |
     | Sát thương | `combat.damage` (kèm "×%.2f Công" từ `combat.attack_multiplier` trong tooltip) |
     | HP tối đa | `combat.max_hp` |
     | Giảm sát thương | `combat.armor` hiển thị % |
     | Thể lực | `MatchRules.MAX_STAMINA + floori(stats.agility / MatchRules.STAMINA_AGILITY_STEP)`, tốt nhất thêm hàm static dùng chung với `stamina_cap` |
     | Chí mạng | `combat.crit` hiển thị %, tooltip thêm `combat.crit_mult` |

  4. Tooltip từng chỉ số: một dòng tác dụng (vd May: "Tăng tỷ lệ và sát thương chí mạng") và nguồn cộng: vũ khí, trang bị, cường hóa, quản trị (tách từ `Catalog.stats`, `Economy.upgrade_stats`, `Economy.weapon_attributes`, `Economy.admin_stat_bonus`).
  5. Ghi chú nhỏ dưới khối: "Phòng Công bằng dùng HP 1000" để tránh hiểu nhầm (luật [SD-05](sd-05-full-turn.md)).
- **Nghiệm thu:** với hồ sơ mặc định, số khớp `Economy.weapon_combat` (kiểm bằng smoke). Thử đổi đồ trong nháp thì số và mũi tên đổi ngay, Hoàn tác thì trở về.
- **Smoke:** so từng nhãn với giá trị tính từ `Economy` cho hồ sơ fixture. Đổi nháp sang Áo rèn được thì nhãn Thủ có ▲.
- **Đã làm (2026-12-04):** thêm `Economy.profile_summary(profile, loadout)` trả cấp, tiến độ KN, `stats`, `combat` (`weapon_combat`), `stamina` (`MatchRules.stamina_for_agility`, hàm tĩnh mới mà `stamina_cap` cũng dùng) và nguồn cộng (Trang bị, Cường hóa, Vũ khí, Quản trị). Trái: Công, Thủ, Nhanh, May (15 px) kèm ▲▼ so với `committed`. Phải: Sát thương, HP tối đa, Giảm sát thương %, Thể lực, Chí mạng % (13 px). Tooltip mỗi dòng ghi tác dụng và nguồn cộng. Dòng chân "Phòng Công bằng: mọi người HP 1000". Smoke so mọi số với `profile_summary`, kiểm ▲ khi mặc thử món tăng chỉ số, Hoàn tác xóa mũi tên, và chữ không bị cắt.

### B5 · Ô đeo sáng khi chọn món (L4)

- [x] **Sửa:** `_choose()`, `_refresh_tiles()`, vẽ thêm trên các nút ô đeo trong `_build_fitting()`.
- **Cách làm:** khi `selected_id` là món mặc được, ô đeo cùng loại (`slot_type`, `kit` → ô Áo, `outfit` → ô Set) có viền `BAG_GOLD` 2 px và nhấp nháy nhẹ 0,8 s (tắt khi `Rig.reduced_motion`). Thêm đường nối hoặc mũi tên là không bắt buộc.
- **Nghiệm thu:** chọn mũ thì ô Mũ sáng, chọn Set thì ô Set sáng. Giảm chuyển động bật thì chỉ có viền, không nhấp nháy.
- **Đã làm (2026-12-04):** `_fit_target()` ánh xạ món đang chọn sang ô (`shirt`/`kit` → Áo, `outfit` → Set). Ô đó có viền `BAG_GOLD` 2 px, nhấp nháy chu kỳ 0,8 s trong `_process`; khi `Rig.reduced_motion` bật viền đứng yên. Smoke kiểm chọn món thì đúng ô sáng.

### B6 · Thu gọn trang Nhân vật ở Sảnh (L2, Q3 đã chốt)

- [x] **Sửa:** `ui/player_menu.gd` → `_build_person()`.
- **Cách làm:** giữ chân dung, tên, cấp + thanh KN, 4 chỉ số tổng (cùng nguồn với B4, đưa phần tính vào một hàm dùng chung, vd `Economy.profile_summary(profile)`). Bỏ danh sách chữ "Bộ đang mặc". Nút "Mở Túi" mở tab Nhân vật (`browser._set_bag_tab("clothes")`).
- **Nghiệm thu:** số ở Sảnh và trong Túi luôn giống nhau.
- **Smoke:** giữ ca "The player portrait opens the profile on the island". Thêm ca so số Công giữa hai nơi.
- **Đã làm (2026-12-04):** thẻ tóm tắt: chân dung, tên, "Cấp N · x%" kèm thanh KN, cột Sát thương, HP tối đa, Thể lực, Chí mạng, bốn chip tổng Công/Thủ/Nhanh/May 15 px (2×2), nút "Mở Túi" mở tab Nhân vật. Bỏ danh sách "Bộ đang mặc" và hằng `SLOT_NAMES` không còn dùng. Mọi số lấy từ `Economy.profile_summary`. Smoke so Công ở Sảnh với tab Nhân vật.

### B7 · Ảnh nghiệm thu Pha B

- [x] Mở rộng `tools/captures/sd15_bag_info.gd`: thêm ảnh khi đang thử một món (có ▲▼), ảnh tab Vũ khí sau B2, ảnh ở 640×360 của mọi tab.
- [x] Nén bằng `tools/compress_images.py`, đưa vào `screenshots/sd-15/pha-b/` loại `nghiệm-thu`, chạy `tools/screenshots.py check`.

**Xong Pha B khi:** B1–B7 đánh dấu, smoke đạt, render hai kích thước không cắt chữ, đã chơi thử luồng mặc, lưu, hoàn tác bằng chuột và bàn phím.

**Pha B đã làm (2026-12-04).** Smoke, kiểm thử luật, quản trị và cấp đạt. Luồng mặc, lưu, hoàn tác bằng chuột và Enter chạy trong smoke; **chưa chơi thử tay trên desktop**. Ảnh nghiệm thu:

| Sảnh 960 | Sảnh 640 | Đang chọn món 960 |
| --- | --- | --- |
| ![Thẻ Nhân vật ở Sảnh 960×540](../../screenshots/sd-15/pha-b/01-sanh-nhan-vat-960.png) | ![Thẻ Nhân vật ở Sảnh 640×360](../../screenshots/sd-15/pha-b/02-sanh-nhan-vat-640.png) | ![Chọn mũ, ô Mũ sáng 960×540](../../screenshots/sd-15/pha-b/03-nhan-vat-dang-chon-960.png) |

| Đang thử 960 | Đang thử 640 | Vũ khí 640 | Đạo cụ 640 |
| --- | --- | --- | --- |
| ![Mặc thử, Công có ▲ 960×540](../../screenshots/sd-15/pha-b/04-nhan-vat-dang-thu-960.png) | ![Mặc thử 640×360](../../screenshots/sd-15/pha-b/05-nhan-vat-dang-thu-640.png) | ![Tab Vũ khí 640×360](../../screenshots/sd-15/pha-b/06-vu-khi-640.png) | ![Tab Đạo cụ 640×360](../../screenshots/sd-15/pha-b/07-dao-cu-640.png) |

Ảnh kiểm tra cuối (nghiệm thu):

| Tìm không thấy 960 | Hết hạn, Set trống 640 | Đạo cụ không khớp 640 |
| --- | --- | --- |
| ![Ô báo rỗng khi tìm không thấy 960×540](../../screenshots/sd-15/chot/01-tim-khong-thay-960.png) | ![Món hết hạn và ô Set trống 640×360](../../screenshots/sd-15/chot/02-het-han-640.png) | ![Tab Đạo cụ không khớp tìm kiếm 640×360](../../screenshots/sd-15/chot/03-dao-cu-trong-640.png) |

## Pha C · Tùy chọn sau chơi thử

Chỉ làm khi Q5 đồng ý. Mỗi bước độc lập.

### C1 · Kéo thả từ lưới vào ô đeo (L4)

- [ ] `_get_drag_data` trên ô lưới, `_can_drop_data` và `_drop_data` trên ô đeo và trên vùng hình nhân vật (như `PersonalInfoDragInArea` 450×310 của 4.1). Ngưỡng kéo ≥ 8 px để không cướp thao tác bấm. Khi bắt đầu kéo, mọi ô hợp lệ sáng như B5. Kéo từ ô đeo ra lưới để tháo.
- **Nghiệm thu:** kéo được bằng chuột. Cảm ứng: chạm giữ 300 ms mới bắt đầu kéo, cuộn lưới vẫn hoạt động.

### C2 · Tooltip món nhiều tầng

- [ ] `_make_custom_tooltip` cho ô lưới. Thứ tự theo `GoodTip.updateView`, rút gọn: tên +N, loại, chỉ số chính (sát thương, góc bắn cho vũ khí), 4 chỉ số, chênh lệch so với món đang mặc (tăng xanh, giảm đỏ), thời hạn, mô tả, gợi ý thao tác.
- **Nghiệm thu:** tooltip không tràn mép màn hình ở 640×360. Bàn phím: hiện cùng nội dung ở dải chi tiết khi ô có focus.

### C3 · Thống nhất kiểu ba tab (L9, Q6 đã chốt)

- [x] Tab Đạo cụ dùng nền navy như tab Nhân vật (`_bag_plate`, `_refresh_tiles`, `_draw_detail_frame`). Tab Vũ khí giữ thẻ to nhưng cùng viền, cùng màu chọn.
  - Đã làm: `_bag_plate` chỉ còn tấm navy `BAG_DARK`, ô lưới mọi tab dùng `BAG_SLOT` với viền chọn `BAG_GOLD`. Bỏ `_draw_detail_frame` (đinh tán giấy). Chữ dải chi tiết Vũ khí và Đạo cụ cùng màu trắng, ô báo rỗng cùng nền tối. Smoke kiểm màu nền ô, tấm chi tiết và chữ tab Đạo cụ.
- **Nghiệm thu:** chuyển qua lại ba tab không đổi tông nền và kiểu ô chọn.

| Đạo cụ 960 | Đạo cụ 640 |
| --- | --- |
| ![Tab Đạo cụ nền navy 960×540](../../screenshots/sd-15/pha-c/01-dao-cu-navy-960.png) | ![Tab Đạo cụ nền navy 640×360](../../screenshots/sd-15/pha-c/02-dao-cu-navy-640.png) |

### C4 · Số đếm và Sắp xếp (L9)

- [ ] Chỉ làm khi Túi có giới hạn sức chứa (hiện chưa có). Số "N/Max" ở góc lưới, đỏ khi gần đầy. Nút Sắp xếp theo loại → cấp +N → tên.
- **Nghiệm thu:** theo giới hạn được chốt cùng SD-11 P5.

## Pha D · Trang thông tin cá nhân theo concept Gunny

Người dùng gửi ảnh cửa sổ Túi Gunny (2026-12-07) làm concept: học bố cục, **bỏ Ma công, Ma kháng**. Lượt đầu (phương án A) chỉ đổi khu trái nên nhìn vẫn như cũ; người dùng chọn làm lại cả cửa sổ theo 5 điểm. **Không làm vòng hào quang quanh nhân vật**: để dành cho hiệu ứng đẳng cấp khi nâng cấp trang bị (đã làm 2026-12-09 ở [SD-11 · Hạng vũ khí](sd-11-equipment.md#hạng-vũ-khí-theo-cường-hóa-4-8-12)). Ngoài phạm vi: Lực chiến (Q1), Guild, các tab Tu luyện, Thẻ bài…, xem hồ sơ người chơi khác.

```text
+- [Túi] [Thông tin cá nhân] -------------------------------------- [×] +
| Thông tin (mọi tab)          | Trang phục sở hữu       [Tìm...]  |T |
| (1) Khách P1                 | [Tất cả][Mũ][Tóc][Kính][Áo][Set]  |r |
| [Mũ ]               [Kính]   | lưới 7 cột, ô 60×56, cuộn dọc     |a |
| [Tóc]  (nhân vật)   [Set ]   |                                   |n |
| [Áo ]               [V.khí]  | +- hộp chi tiết ---------------+  |g |
| KN [==============---]  62%  | |(icon) Tên +N        [Mặc   ]|  |V |
| [Công] 275  | Sát thương 225 | |       Loại · hạn    [Xưởng ]|  |ũ |
| [Thủ ]  76▲ | HP tối đa  547 | |       Chênh lệch / chỉ số   |  |  |
| [Nhanh] 44  | Giảm ST     7% | +-----------------------------+  |Đ |
| [May ]  33  | Thể lực 241 …  | (V)300 (X)0 (K)100    [Sắp xếp] |ạ |
| (D9: bỏ thanh này, trạng thái lên dải tiêu đề, cửa sổ thấp 488 px) |
+-----------------------------------------------------------------------+
```

- [x] **D1 · Cửa sổ nổi** (`ui/equipment.gd` → `_build`, `_build_bag`, `_draw_window`): khung `BAG_WINDOW` 928×520 viền vàng nằm trên sảnh (lớp mờ `dim` của `player_menu`), bỏ nền nhà kho. Tiêu đề "Túi", nhãn "Thông tin cá nhân", nút × (Esc vẫn đóng).
- [x] **D2 · Thông tin cá nhân luôn hiện bên trái** (`_build_fitting`, `_refresh_fitting`): huy hiệu cấp, ô đeo 3 + 3 quanh nhân vật, thanh KN rộng, bảng Công/Thủ/Nhanh/May có nền nhãn, tấm màu Sát thương, HP tối đa, Giảm sát thương, Thể lực, Chí mạng (`S.STAT_TINTS`). Bấm ô Mũ/Tóc/… khi đang ở tab khác thì về tab Trang phục.
- [x] **D3 · Lưới và tab dọc** (`BAG_AREA`, `BAG_COLUMNS`, `BAG_TILE`, `_draw_vertical_tab`): ba tab Trang phục, Vũ khí, Đạo cụ dựng đứng ở mép phải (khóa vẫn `clothes`, `weapons`, `props`; tên ở meta `title`). Mọi tab dùng lưới 7 cột ô 60×56; bỏ cột rộng theo cửa sổ (`_wide_columns`) và tên vũ khí vẽ trên ô (tên ở tooltip và hộp chi tiết).
- [x] **D4 · Hộp chi tiết, ví, Sắp xếp** (`BAG_DETAIL`, `_sorted_ids`): hộp 459×132 dưới lưới cho cả ba tab (icon, tên vàng, loại, giá trị, ghi chú hoặc chênh lệch, trạng thái; nút chính, nút phụ, ô kiểu dáng Súng chuẩn bên phải). Ví và nút bật/tắt "Sắp xếp" (loại → cấp +N → tên) dưới hộp.
- [x] **D5 · Thanh dưới**: trạng thái lưu bên trái, Hoàn tác và Lưu trang bị bên phải trong khung. *Thay bởi D9.*
- [x] **D6 · Thẻ Nhân vật ở Sảnh** (`ui/player_menu.gd` → `_build_person`): bốn chỉ số suy ra dùng cùng tấm màu. Sau D8 (2026-12-07): thẻ dùng chung theme Túi qua `_make_page(..., bag_theme)` → `_make_bag_page` (khung gỗ, dải tiêu đề, tấm giấy kem, × đỏ, hằng `BAG_*` lấy từ `ui/equipment.gd`); Công/Thủ/Nhanh/May thành nhãn nâu + số; nút Mở Túi vàng bóng. Xưởng và Cài đặt cũng dùng `_make_bag_page` (xem D10).
- [x] **D7 · Mọi trang là modal trên sảnh** (`ui/player_menu.gd` → `open`, `open_from_dock`, `close_page`, `page_stack`): sảnh không bị dựng lại khi mở trang.
- [x] **D8 · Theme theo concept** (`ui/equipment.gd` → hằng `BAG_*`, `_bag_button`, `_draw_window`, `_draw_gloss`, `_bag_focus`): bỏ tông navy. Khung gỗ nâu `BAG_WOOD` viền vàng `BAG_TRIM`, dải tiêu đề nâu đậm, nhãn "Thông tin cá nhân" cam; tấm giấy kem `BAG_PARCH` cho khu trái và hộp chi tiết, nền lưới be `BAG_GRID`, ô kem `BAG_SLOT`; nút chính vàng có ánh bóng, mục đang bật (tab dọc, bộ lọc, Sắp xếp) cam hoặc vàng; nút × đỏ; nhãn Công/Thủ/Nhanh/May nền nâu chữ trắng; chữ nâu đậm `BAG_INK` trên giấy; viền focus cam. Cửa hàng xem D10.
- [x] **D10 · Cửa hàng, Xưởng, Cài đặt cùng theme Túi** (2026-12-07): hàm dựng chung thành `static` trong `ui/equipment.gd` (`bag_window`, `bag_title`, `bag_close`, `bag_button`, `bag_focus`, `draw_gloss`) để `ui/player_menu.gd` và `ui/forge_panel.gd` gọi qua `preload`. Cửa hàng: khung gỗ, tiêu đề và gợi ý trên dải nâu, nền lưới be, thẻ món kem (chọn thì viền cam), bộ lọc và nút trang như Túi, hộp xem thử giấy kem với sàn giấy, nút Mua vàng bóng; giữ chip giá tím của Xu khóa. Xưởng: bốn chế độ là nút kem, đang chọn cam; hai khung ô kem, tên chế độ màu `BAG_TITLE`, nút làm vàng bóng, danh sách chọn kem viền focus cam. Cài đặt: thẻ kem, nút Giảm chuyển động vàng.
- [x] **D9 · Mặc là lưu ngay** (`ui/equipment.gd` → `_activate`, `_save(done)`, `_try_on`, `_refresh_fitting`): bỏ nút Hoàn tác và Lưu trang bị. Mặc hoặc tháo (bấm hai lần, chuột phải, Enter hai lần, nút Mặc/Tháo) ghi hồ sơ ngay; lưu lỗi thì trả về bộ đang mặc và báo lỗi. Trạng thái ("Đã mặc …", "Đã tháo …", mặc định "Mặc hoặc tháo là lưu ngay") nằm ở dải tiêu đề; cửa sổ còn 928×488. ▲▼ cạnh Công/Thủ/Nhanh/May giờ so **món đang chọn nếu mặc** với đồ đang mặc, thấy trước khi mặc. Bỏ chữ "Đang thử". Smoke: các ca mặc kiểm hồ sơ đã lưu ngay rồi trả bộ cũ bằng `_restore_bag`; ca bàn phím chỉ cần Enter hai lần là lưu.
  - Nút ở thanh dưới và bánh răng thay trang cùng cấp. Thẻ Nhân vật (không che sảnh) vẫn nằm dưới.
  - Lối đi trong trang (Mở Túi từ thẻ Nhân vật, Mở Xưởng từ Túi) chồng trang mới lên.
  - Đóng bằng ×, Esc hoặc bấm ra vùng mờ ngoài khung chỉ đóng trang trên cùng và hiện lại trang bên dưới. Bản nháp Túi chưa lưu vẫn giữ.
  - Đóng trang cuối thì về sảnh như trước khi mở, focus trả về nút đã mở trang. Thẻ Nhân vật không che sảnh nên vẫn bấm được công trình và Đấu ngay khi thẻ đang mở.
- **Smoke đã sửa theo:** tên tab đọc từ meta `title`; bộ lọc chỉ cần không vượt mép lưới; tên món trong hộp chi tiết màu vàng; phím Tab từ nút chính tới Hoàn tác đi qua Sắp xếp và ×; Esc từ Cài đặt mở trên thẻ Nhân vật trở về thẻ, Esc lần nữa về sảnh. Thêm ca đóng Xưởng về Túi và bấm ngoài khung đóng Túi.
- **Nghiệm thu:** UI smoke đạt. Ảnh 960×540 và 640×360 chụp bằng `tools/captures/sd15_bag_info.gd`, người dùng đã duyệt 2026-12-07:

| Thẻ Nhân vật 960 | Thẻ Nhân vật 640 | Túi Trang phục 960 | Túi Trang phục 640 |
|---|---|---|---|
| ![Thẻ Nhân vật 960×540](../../screenshots/sd-15/pha-d/01-nhan-vat-960.png) | ![Thẻ Nhân vật 640×360](../../screenshots/sd-15/pha-d/02-nhan-vat-640.png) | ![Túi Trang phục 960×540](../../screenshots/sd-15/pha-d/03-tui-trang-phuc-960.png) | ![Túi Trang phục 640×360](../../screenshots/sd-15/pha-d/04-tui-trang-phuc-640.png) |
| **Túi Vũ khí 960** | **Túi Đạo cụ 960** | **Đang chọn, có ▲ 960** | **Đã mặc, lưu ngay 960** |
| ![Túi Vũ khí 960×540](../../screenshots/sd-15/pha-d/05-tui-vu-khi-960.png) | ![Túi Đạo cụ 960×540](../../screenshots/sd-15/pha-d/06-tui-dao-cu-960.png) | ![Đang chọn món, có ▲](../../screenshots/sd-15/pha-d/07-tui-dang-chon-960.png) | ![Đã mặc, lưu ngay](../../screenshots/sd-15/pha-d/08-tui-da-mac-960.png) |
| **Đã mặc 640** | **Tìm không thấy 960** | **Món hết hạn 960** | **Cửa hàng 960** |
| ![Đã mặc 640×360](../../screenshots/sd-15/pha-d/09-tui-da-mac-640.png) | ![Tìm không thấy](../../screenshots/sd-15/pha-d/10-tui-tim-khong-thay-960.png) | ![Món hết hạn](../../screenshots/sd-15/pha-d/11-tui-het-han-960.png) | ![Cửa hàng 960×540](../../screenshots/sd-15/pha-d/12-cua-hang-960.png) |
| **Cửa hàng 640** | **Xưởng 960** | **Xưởng Ghép Kính Lam 960** | **Cài đặt 960** |
| ![Cửa hàng 640×360](../../screenshots/sd-15/pha-d/13-cua-hang-640.png) | ![Xưởng 960×540](../../screenshots/sd-15/pha-d/14-xuong-960.png) | ![Xưởng Ghép Kính Lam](../../screenshots/sd-15/pha-d/15-xuong-ghep-960.png) | ![Cài đặt 960×540](../../screenshots/sd-15/pha-d/16-cai-dat-960.png) |

## Pha E · 16 ô đeo và styling ô theo concept Gunny rõ nét

Người dùng gửi ảnh Túi Gunny rõ nét hơn ngày 2026-12-10 ([tham-chieu/sd-15/02-gunny-tui-o-trang-bi-ro.jpg](../../tham-chieu/sd-15/02-gunny-tui-o-trang-bi-ro.jpg), 705×435). Ảnh có đánh số đỏ 1–10 lên các tab và một biểu tượng; người dùng chưa giải thích số, nên phân tích coi đó là chú thích, không phải giao diện. Yêu cầu đã chốt cùng ngày:

- 8 ô trái, 8 ô phải, 3 ô giữa dưới nhân vật, đọc trên xuống dưới, trái qua phải. Trái: Nón, Kính / Tóc, Mặt / Áo, Phụ kiện / Set, Cánh. Phải: Vòng tay, Nhẫn / Vòng tay, Nhẫn / Dây chuyền, Bong bóng / Nhẫn cưới, Khác. Giữa: Vũ khí chính, Vũ khí phụ, Đạo cụ/Huy hiệu thành tựu.
- **Phương án A:** dựng đủ ô; ô chưa có loại hàng để trống, khóa. Ô thứ ba sẽ tăng chỉ số nhưng làm sau.
- Viền hạng cường hóa (+4, +8, +12) áp cả nón và áo, như vũ khí.
- Concept trợ lý dựng lượt đầu (`captures/2026-12-10/tui-16-o-concept/`, kịch bản tạm `sd15_tui_16_o_concept.gd`, đã xóa sau cổng B) **chưa đạt**: người dùng nhận xét ô bo quá tròn và styling khác concept. Chưa chọn bảng màu.
- Người dùng chọn **phương án 1** (2026-12-10): nới khu trái ~474 px, ô 52×52 bo 4 kiểu nổi nhẹ, nhân vật không khung, chỉ số trên tấm tối với thanh bóng, lưới kho 7 cột ô 48 viền tối. Concept lượt 2 (cổng A, chờ duyệt): `captures/2026-12-10/tui-16-o-concept/tui-p1-960.png` và `tui-p1-640.png`, cùng kịch bản trên.
- **Cổng A duyệt 2026-12-10, kèm sửa:**
  - Ô trống vẽ biểu tượng mờ khắc chìm theo loại ô (vẽ bằng code), tên ô hiện trong tooltip khi rê chuột.
  - Bỏ hộp chi tiết dưới lưới. Chi tiết món hiện trong tooltip khi rê chuột; bấm đúp hoặc chuột phải để trang bị.
  - Bỏ thanh Chí mạng. Tỉ lệ và hệ số chí mạng vào tooltip của May mắn (`MatchRules.crit_chance`, `crit_multiplier`).
  - Khối chỉ số làm lại theo concept: tấm nâu ô liu `#b89a5c`, viền trong kem `#fff1cd`, vạch chia đứt; nhãn đậm kem viền nâu `#6b451a` tên đầy đủ (Tấn công, Nhanh nhẹn, Phòng thủ, May mắn); hộp số lõm `#86693d`; 4 thanh bóng Sát thương, Giảm sát thương, Máu, Thể lực.
  - Ảnh concept lượt 3: `tui-p1-960.png`, `tui-p1-640.png`, `tui-p1-may-960.png` (tooltip May mắn), `tui-p1-mon-960.png` (tooltip món), `tui-p1-o-960.png` (tooltip ô trống), cùng thư mục.
- Người dùng chốt 2026-12-10: biểu tượng ô vẽ bằng code (`ui/slot_glyphs.gd`), bấm món mở menu nhỏ (Trang bị/Mặc, Xưởng, Gia hạn).
- **Bản ingame (cổng B, chờ duyệt):** `ui/equipment.gd`.
  - Khu trái `SHEET` 474 px. `_build_fitting` dựng 19 ô qua `_worn_slot`: 6 ô có loại hàng là `Button` trong `fit_tiles` (thứ tự `FIT_SLOTS`), 13 ô khóa trong `locked_tiles` với tooltip "Chưa mở · sắp có". Viền hạng và "+N" vẽ ở lớp phủ trên icon, áp cho vũ khí, nón và áo.
  - Nhân vật không khung (`_draw_preview`), EXP và "LC:" một hàng, tấm chỉ số (`_draw_stat_plate`, `_caption`, `_draw_value_box`, `_draw_gloss_bar`). Chí mạng nằm trong tooltip May mắn.
  - Lưới 7 cột ô 48 px viền tối 2 px; lọc tự xuống hàng khi chật (`_build_filters` trả về đáy hàng). Hộp chi tiết dưới lưới bỏ; `detail_panel` thành menu nổi cạnh ô (`_place_detail`, `detail_open`), đóng khi bấm ra ngoài hoặc món rời lưới. Tooltip ô theo theme nâu viền vàng (`_card_tip`, `_tooltip_theme`).
  - Ảnh: `captures/2026-12-10/tui-ingame/` (kịch bản `tools/captures/sd15_tui_ingame.gd`, sao lưu và trả lại `user://profile.json`). `tests/ui_smoke.gd` đạt; các ca về hộp chi tiết đổi sang menu nổi, thứ tự Tab mở menu trước khi đếm.

Số đo dưới đây lấy bằng quét điểm ảnh trên ảnh 705×435 và quy ra khung 960×540 của Skyline theo hệ số ×1,36. Ảnh là JPEG nén nên sai số ±1 px ở ảnh gốc.

### E1 · Giao diện gồm gì

| Vùng | Thành phần |
| --- | --- |
| Thanh đầu | Nhãn "Túi (B)", nút "Mật mã" có ổ khóa, nút × đỏ vuông. Hàng 9 tab: Thông tin cá nhân (đang chọn, đỏ), Tu luyện, Thẻ bài, Vật Tổ, Châu báu, Phụ kiện, Ma Thạch, Miếu Thần, Thừa Kế, nút "Ẩn" (xám). |
| Khu trái, đầu | Dải nâu vàng: "Chọn Danh" (chọn danh hiệu), tên, Xếp hạng, Guild, chức vụ, Công trạng. Huy hiệu cấp tròn (số 7) đè lên góc phải dải. |
| Khu trái, giữa | 2 cột × 4 hàng ô bên trái, 2 cột × 4 hàng ô bên phải, nhân vật đứng giữa **không có khung**, trên nền giấy của tấm. Dưới nhân vật 3 ô: Vũ khí, ô đã có món (cánh tim), Khác. Biểu tượng nhỏ trôi quanh nhân vật: sách (đánh dấu 10), huy hiệu, chữ ZO, nơ, mũ đen. |
| Khu trái, đáy | Thanh EXP đen, chữ nghiêng "EXP 0%". "LC:" (lực chiến) với số trong hộp tối. Khối "Ẩn" với 4 ô tích: Nón, Kính, Set quần áo, Set. |
| Khu chỉ số | Tấm nâu đậm riêng. Trái 3 hàng × 2 cột: Tấn công, Nhanh nhẹn / Phòng thủ, May mắn / Ma công, Ma kháng. Phải 4 thanh: Sát thương (cam), Hộ giáp (xanh dương), Máu (đỏ), Thể lực (xanh lá). |
| Khu phải | Lưới kho 7 cột × 7 hàng, ô vuông kem. 3 tab dọc bên phải: Trang bị (đang chọn, nền sáng), Đạo cụ, Thời trang. Đáy: hai số dư, Sắp xếp, Cắt, số Xu, Trả phí, Bán. |

### E2 · Chức năng ra sao

- **Ô đeo trống:** chỉ hiện tên loại, chữ khắc chìm cùng tông. Không viền sáng, không nhãn khóa. Đoán: bấm không làm gì.
- **Ô đeo có món:** icon phủ kín ô, nền icon tối của chính món, viền mảnh. Ô trên cùng bên phải có viền vàng sáng hơn, đoán là đang được trỏ. Mũi tên xanh lớn đè lên khu phải là gợi ý "món đang chọn mạnh hơn", nổi trên nhân vật.
- **Khối Ẩn:** ô tích ẩn ngoại hình nón, kính, set. Skyline chưa có.
- **Chỉ số:** chỉ hiển thị, lấy từ tổng trang bị.
- **Lưới kho:** bấm chọn món; tab dọc đổi nhóm.

### E3 · Có khớp thiết kế hiện tại không

| Chức năng trong concept | Skyline hiện tại | Lệch | Ghi chú |
| --- | --- | --- | --- |
| 16 ô đeo hai bên + 3 ô giữa | `ui/equipment.gd` `_build_fitting`, `FIT_SLOTS` 6 ô, 1 cột mỗi bên | **Khác** | Phương án A: 11 ô chưa có loại hàng, để trống và khóa |
| Ô đeo vuông, bo nhỏ, nổi nhẹ | Nút 76×64 qua `_bag_button`, bo 7–8, viền nâu, nhãn chữ trên đầu ô | **Khác** | Chi tiết ở E5 |
| Nhân vật không khung | `preview` là panel kem có viền (`S.panel` 177×204) cộng đĩa nền `Stage.disc` | **Khác** | Bỏ panel, giữ đĩa nền hoặc bóng chân |
| Khu trái chiếm ~51% bề ngang cửa sổ | Tấm `_bag_plate` 365 px (~39%) | **Khác** | Cần nới khu trái nếu giữ cỡ ô theo concept |
| Chỉ số: nhãn chữ viền + hộp số tối, 2 cột | Nhãn nâu dạng mảng + số đen | **Khác** | Bỏ Ma công, Ma kháng (đã chốt Pha D) |
| 4 thanh màu bóng | 7 tấm màu phẳng | **Khác** | Concept chỉ 4 thanh; Skyline có thêm Giảm sát thương, Chí mạng… cần chọn |
| Lưới kho 7 cột kem, viền tối | 7×3 ô kem viền nâu, ô 60×56 | **Có sẵn**, cỡ khác | Concept ô nhỏ hơn, nhiều hàng hơn |
| Khối Ẩn ngoại hình | Chưa có | **Thiếu** | Ngoài phạm vi lượt này |
| Hàng 9 tab chức năng | Chưa có | **Không làm** | Skyline chưa có các hệ đó |
| Mũi tên mạnh hơn | Mũi tên ▲/▼ cạnh Lực chiến (B3) | **Khác** | Giữ cách hiện tại |

### E4 · Đồ họa concept làm bằng cách nào

| Lớp | Dấu hiệu | Cách dựng | Skyline làm bằng |
| --- | --- | --- | --- |
| Ô đeo trống | Mảng phẳng, mép sáng 1 px trên trái, mép tối mờ dưới phải, góc bo ~3 px | Vẽ bằng code, kiểu nổi (bevel) nhẹ | `StyleBoxFlat` hai lớp: thân + viền màu khác từng cạnh, hoặc vẽ 2 đường |
| Ô kho | Ô kem, viền tối dày 2 px như khắc lõm | Ảnh hoặc code | `StyleBoxFlat`, viền 2 px |
| Tấm nền khu trái, khu phải | Vân giấy nhẹ, viền nâu đậm, đường chỉ khâu đứt quanh lưới | Ảnh 9 mảnh | Đang có khung gỗ Pha D; chỉ khâu vẽ bằng `draw_dashed_line` |
| Thanh chỉ số | Bóng sáng nửa trên, viền tối | Ảnh hoặc gradient | `StyleBoxFlat` + dải sáng (`draw_gloss` đã có) |
| Chữ nhãn chỉ số | Chữ kem đậm, viền nâu tối | Font + outline | `outline_size` 3–4 |
| Icon món | Tranh vuông có nền tối riêng | Tranh raster | Icon Skyline nền trong suốt; giữ, thêm nền ô |

### E5 · Màu sắc và phong cách

Bảng màu chính (lượng tử 10 màu toàn ảnh): `#b7a173` 13%, `#ae7b44` 13%, `#e9e1ce` 13%, `#3e2611` 13%, `#8a391a` 12%, `#7d6b4a` 11%, `#cec7a2` 10%, `#f5edd7` 9%.

| Phần | Concept | Skyline (`BAG_*`) | Ghi chú |
| --- | --- | --- | --- |
| Ô đeo trống, thân | `#dcd5b9` be xám | `BAG_SLOT_EMPTY #ecdfc2` | Concept trầm, ngả xám hơn |
| Ô đeo, mép sáng | `#fff0cf` | Không có | Mới: `BAG_SLOT_LIGHT` |
| Chữ ô trống | `#eadfc1` khắc chìm, gần màu nền | `BAG_MUTED` chữ đậm | Concept cố tình mờ |
| Ô kho | `#ebe0cc`, viền `#877358` | `BAG_SLOT #fbf3e0`, `BAG_SLOT_EDGE #c4a372` | Viền concept tối và dày hơn |
| Nền khu lưới | `#8d7e57` | `BAG_GRID #e4d3ae` | Concept tối hơn nhiều |
| Thanh EXP | `#353132` đen xám | `BAG_CHIP` nâu | — |
| Thanh chỉ số | cam `#ea9b1c`, xanh `#0e7ed4`, đỏ `#cd2206`, xanh lá `#93d30a` | Tấm màu trầm | Concept bão hòa, bóng |
| Tab đang chọn | đỏ cam `#b34315` | `BAG_ORANGE #e0791f` | — |

**Kích thước và vị trí** (quy ra 960×540):

| Phần | Ảnh gốc | Quy ra |
| --- | --- | --- |
| Ô đeo | ~40×40, bo ~3 | **~54×54, bo 4** |
| Khoảng ô theo ngang trong một khối | bước 50 (cách 8–10) | bước 68 (cách ~13) |
| Khoảng ô theo dọc | bước 43 (cách 3) | bước 58 (cách ~4) |
| Ô kho | 33×33, bước 37, viền 2 | 45×45, bước 50 |
| Khu trái | x 8–365 (~51% cửa sổ) | ~485 px |
| Nhân vật | cao ~150 | ~200 |

**Phong cách:** casual cartoon, gỗ và giấy, mật độ dày. Ô **gần vuông góc** (bo 3–4 px, không phải 7–8 px), **nổi rất nhẹ** bằng mép sáng/tối thay vì viền màu đậm, màu ô trầm để icon nổi lên. Chữ nhãn chỉ số có viền tối dày. Khác Skyline chủ yếu ở **cách dựng** (ô kiểu nổi, chữ khắc chìm, nhân vật không khung) và ở **mật độ** (concept ô nhỏ, sát nhau), không phải ở tông màu chung, vì cả hai cùng gỗ nâu và giấy kem.

### E6 · Prompt chuẩn

```markdown
# Sửa khu Thông tin của Túi theo concept Gunny rõ nét (SD-15 Pha E, 2026-12-10)

## Mục tiêu
Khu trái Túi có 16 ô đeo hai bên và 3 ô giữa dưới nhân vật, ô vuông bo nhỏ, nổi nhẹ như concept Gunny. Người chơi thấy đủ chỗ trang bị sẽ có, món đang mặc nổi bật trên nền ô trầm.

## Đọc trước
- AGENTS.md, docs/workflow/ui-refactor.md (bảng Màn hiện hành, dọn bản cũ)
- docs/plan/sd-15-bag-info-ui.md, Pha E (E1–E5)
- Ảnh concept: tham-chieu/sd-15/02-gunny-tui-o-trang-bi-ro.jpg
- Code: ui/equipment.gd (`_build_fitting`, `FIT_SLOTS`, `_draw_fit_slot`, `_draw_preview`, hằng `BAG_*`), equipment/gear_rank.gd (`slot_border`)

## Phạm vi
- Làm: 8 ô trái (Nón, Kính / Tóc, Mặt / Áo, Phụ kiện / Set, Cánh), 8 ô phải (Vòng tay, Nhẫn / Vòng tay, Nhẫn / Dây chuyền, Bong bóng / Nhẫn cưới, Khác), 3 ô giữa (Vũ khí chính, Vũ khí phụ, Huy hiệu). Ô có loại hàng (nón, kính, tóc, áo, set, vũ khí chính) nối dữ liệu như hiện tại. Ô khác trống, khóa, tooltip "Chưa mở". Viền hạng `slot_border` cho vũ khí, nón, áo. Bỏ khung panel quanh nhân vật.
- Không làm: hàng 9 tab, khối Ẩn, lưới kho, chỉ số của ô Huy hiệu, loại hàng mới.

## Bố cục
Khung 960×540. Ô 54×54, bo 4. Hai khối 2×4 hai bên nhân vật, bước ngang 68, bước dọc 58. 3 ô giữa dưới nhân vật cùng cỡ. Nhân vật cao ~200 px, không khung. Cỡ chữ ≥ 12 px.

## Phong cách
- Ô trống: thân `#dcd5b9`, mép trên trái 1 px `#fff0cf`, mép dưới phải 1 px tối hơn thân ~20%, tên loại 12–13 px màu `#c9bf9f` có bóng sáng 1 px (khắc chìm).
- Ô có món: cùng thân, icon phủ ~85% ô, nhãn "+N" góc dưới trái, viền hạng nếu có.
- Màu mới thêm thành hằng `BAG_*` trong ui/equipment.gd, không ghi cứng.

## Kiểm tra
- `godot --headless --path . --script res://tests/ui_smoke.gd`, thêm ca: đủ 19 ô, ô khóa không nhận bấm, viền hạng ở nón và áo.
- Chụp 960×540 và 640×360 qua tools/capture-script.sh, so với concept.

## Dọn bản cũ và tài liệu
Xóa bố cục 6 ô cũ, kịch bản chụp concept tạm `tools/captures/sd15_tui_16_o_concept.gd`. Cập nhật bảng Màn hiện hành, Pha E, STATUS, MEMORY.

## Dừng
Không commit. Báo tệp đã đổi, ảnh chụp, chỗ lệch so với concept, chờ duyệt.
```

## Pha F · Cả cửa sổ theo số đo concept 02 và công tắc Ẩn

Ngày 2026-12-16, nhánh `sd-15/tui-theo-concept`. Người dùng thấy Túi Pha E chưa giống concept [02](../../tham-chieu/sd-15/02-gunny-tui-o-trang-bi-ro.jpg) và cần chỗ đặt công tắc Ẩn của SD-11. Đo lại cả cửa sổ rồi chọn **phương án 2: làm lại cả cửa sổ theo số đo concept**. Khung bố cục được duyệt, kèm yêu cầu làm đẹp: bo góc, làm mịn, hoạt ảnh tương tác, màu, chữ.

### F1 · Số đo Pha E so với concept

| Chỗ | Pha E | Concept 02 | Lệch |
| --- | --- | --- | --- |
| Tỉ lệ cửa sổ | 928×474 (1,96) | 705×435 (1,62) | Pha E bè ngang, lưới và tab dọc cách xa khu trái |
| Hàng ô giữa | Thấp hơn khối ô nửa hàng, cách xa khối | Sát đáy khối ô trái, phải | Nhân vật thấp hơn, đầu ở ngang hàng 2 |
| EXP | 55% bề ngang tấm | 37% | EXP Pha E dài, không còn chỗ cho khối Ẩn |
| Khối Ẩn | Không có | 4 ô tích dưới khối ô phải | Thiếu |
| Tấm chỉ số | 23% chiều cao tấm | 29% | Gần đúng sau khi bỏ dòng thừa |
| Lưới | 7 cột, có ô tìm và chip lọc | 7×7, không tìm và lọc | Thừa tìm và lọc |
| Tab kho | Trang phục, Vũ khí, Đạo cụ | Trang bị, Đạo cụ, Thời trang | Sai cách chia |
| Chân lưới | Ví 3 ô một hàng và Sắp xếp | Ví 2×2 và 4 nút 2×2 | Thiếu ba nút |
| Hàng tab trên | Không có | 9 tab | Thiếu |

Ảnh đo ở `captures/2026-12-16/an-trang-phuc/do-bo-cuc/`; khung bố cục đã duyệt ở `captures/2026-12-16/an-trang-phuc/bo-cuc-moi/wireframe-960.png`.

### F2 · Quyết định

| Câu hỏi | Chọn |
| --- | --- |
| Hàng tab trên | Đủ 9 tab. Chỉ Thông tin cá nhân mở. Tám tab còn lại và nút Mật mã khóa xám (`disabled`, `_in_development`): ổ khóa nhỏ ở góc phải, chữ dồn trái ổ khóa, con trỏ cấm, tooltip "<tên>\nTính năng đang được phát triển", ra khỏi vòng Tab (2026-12-17; trước đó bấm được và báo "… sắp có"). Bỏ nút "Ẩn" xám trên hàng tab vì khối Ẩn đã làm việc đó. |
| Dải tên | Hai hàng: Danh hiệu, tên, Xếp hạng; Hội, Chức vụ, Công trạng. Ô chưa có dữ liệu ghi "—" và tooltip "Sắp có". Huy hiệu cấp tròn ở góc phải. |
| Kho | Bỏ ô tìm và chip lọc. Tab như Gunny: **Trang bị** là vũ khí và món có chỉ số (`stat_gear`: mũ có chỉ số, áo), **Đạo cụ** là đá, hòm, thẻ, nguyên liệu, thư nhiệm vụ rồi thẻ xem đạo cụ trận, **Thời trang** là món chỉ đổi hình (`cosmetic`: kính, tóc, Set, mũ thời trang). |
| Chân lưới | Ví 2×2: Vàng, Xu, Xu khóa, một ô trống. Nút 2×2: Sắp xếp chạy được; Cất, Trả phí, Bán khóa xám, tooltip "Sắp có". |
| Cỡ chữ và nút | Sàn chữ 10 px ở 960×540; nút gọn 17–23 px như concept, chỉ trên PC. Thay Q4 (15/13 px, nút 30 px) cho cửa sổ Túi; menu nổi của món giữ nút 30–32 px. |

### F3 · Công tắc Ẩn (SD-11)

- Bốn ô tích Mũ, Kính, Set, Cánh dưới khối ô phải. Bấm là lưu ngay vào `hidden_slots` của hồ sơ (`Profile.save_hidden_slots`), không có nút Lưu.
- Chỉ đổi hình, giữ chỉ số và Lực chiến. Áp cho nhân vật trong Túi, thẻ Nhân vật, ghế Phòng chờ, ảnh chân dung HUD và nhân vật trong trận. Phòng thử đồ ở Cửa hàng không áp.
- Ẩn Mũ không ẩn mũ đi kèm Set, vì Set là một thiết kế trọn bộ. Ẩn Set thì hiện áo, tóc, mũ, kính bên dưới; chưa mặc áo thì hiện áo mặc định.
- Tích được cả khi ô trống. Cờ giữ nguyên, nên món mặc sau đó bị ẩn ngay. Cánh chưa có món nhưng ô tích vẫn lưu.
- Tooltip: "Chỉ ẩn hình, giữ chỉ số"; tooltip Mũ thêm "Mũ đi kèm Set vẫn hiện". Dùng được bằng Tab và Space.

### F4 · Làm đẹp

- Bo góc và làm mịn: mọi khung dùng `K.box` (bo 4–9 px, `anti_aliasing`). Huy hiệu cấp vẽ hình tròn có viền, bóng đổ và lớp bóng sáng.
- Màu: thêm tông `bark` (gỗ sẫm) trong `ui/wood_kit.gd` cho tab chưa chọn; tab chọn là `red`. Thanh tiêu đề gỗ đậm có chỉ vàng, dải tab đỏ.
- Chữ: Baloo ExtraBold (`K.FONT`) cho mọi nhãn; tên 14 px, nhãn 10–12 px, số trong tấm chỉ số có viền nâu.
- Hoạt ảnh: ô lưới phóng 1,08 và ô đeo 1,06 khi trỏ chuột (120 ms vào, 100 ms ra, `hover_lift`); nút co 0,96 khi nhấn (`K.press_motion`); ô tích lớn dần có nảy nhẹ (180 ms, `TRANS_BACK`), bỏ tích 120 ms; menu món nở từ cạnh ô (120 ms); đổi tab kho thì lưới hiện dần (160 ms); mở Túi thì cửa sổ từ 0,97 lớn lên và rõ dần (180 ms).

### F5 · Code

- `ui/equipment.gd`: cửa sổ `BAG_WINDOW` 768×474 ở x 96. Hàm `_c(x0, y0, x1, y1)` đổi số đo concept sang tọa độ cửa sổ (×474/435). Dựng theo vùng: `_build_bag` (thanh đầu, 9 tab, lưới, tab kho, chân), `_build_fitting`, `_build_name_band`, `_build_hide_block`, `_build_detail`, `_build_wallet`. Tab kho theo `_tab_of(definition)`. Bỏ `_build_filters`, `_add_search`, `_set_filter`, `_set_query`, `category`, `query`.
- `equipment/profile.gd`: `HIDEABLE_SLOTS`, `hidden_slots(profile)`, `save_hidden_slots(hidden)`.
- `equipment/avatar_rig.gd`: `HIDEABLE` thêm `outfit`, `wing`; bỏ dòng ẩn mũ của Set.
- `ui/hub.gd` (`fighter_hidden`), `battle/arena.gd`, `ui/match_hud.gd` (`configure(..., hidden)`), `ui/player_menu.gd`: gán `rig.hidden`.
- Test: `tests/bag_hide_slots.gd` (mới), `tests/ui_smoke.gd` và `tests/combat_item_gallery.gd` theo tab mới. Kịch bản chụp `tools/captures/sd15_tui_ingame.gd` chụp ba tab, khối Ẩn và tooltip; bỏ `tools/captures/sd15_bag_info.gd` của Pha D.

### F6 · Lưới bảng chỉ số và Lực chiến (2026-12-18)

Người dùng báo bảng chỉ số trong Túi và thẻ Nhân vật lệch hàng, chữ không vừa khung, có chữ xuống dòng giữa chừng. Đã rà trên render 960 và 1600 px, rồi chọn phương án A: giữ bố cục Gunny và sắp lại lưới.

**Lỗi đã thấy:** "Nhanh nhẹn" bị bẻ thành hai dòng nên hàng lệch đường chân chữ. Ô số rộng 36 px, số "280" đã chạm mép. Delta ▲/▼ đè lên viền ô và viền bảng. Nhãn căn phải nên mép trái lởm chởm. Lực chiến ghi tắt "LC:", ô xám, chữ 12 px nhỏ nhất bảng. Bên trái chữ 11 px, bên phải 10 px. Chữ ExtraBold còn bị đậm thêm 0,8 nên nhòe. Label thấp hơn chiều cao font tự giãn xuống dưới, nên số ngồi thấp trong ô. Thẻ Nhân vật dùng tên khác Túi (Công, Nhanh, May, HP tối đa), có Chí mạng nhưng thiếu Lực chiến, nhãn trông như nút.

**Đã làm (`ui/equipment.gd`, `ui/player_menu.gd`):**

- **Lưới đo trên Baloo ExtraBold.** Ở 11 px, "Nhanh nhẹn" rộng 59 px, "Giảm sát thương" rộng 80 px. Số 4 chữ số ở 13 px rộng 30 px. Mỗi ô gồm nhãn 60 px căn trái, một dòng, khe 4 px, rồi ô số 42×24 (`STAT_CAPTION_W`, `STAT_BOX`). Hai hàng chia đều chiều cao bảng. Vạch chia `PLATE_SPLIT` tính từ lưới.
- **Bốn thanh bên phải:** nhãn nằm trong thanh, căn trái; số căn phải; cùng 11 px. Thanh cao 16 px, khe 3 px, cụm thanh căn giữa theo chiều dọc. Không còn cột nhãn riêng.
- **Căn giữa theo chiều cao font thật** (`_cell_text`, `_center_y`): Label cao bằng một dòng của font và được đặt lùi lên cho cân. Chữ đậm thêm giảm còn 0,3.
- **Lực chiến:** ghi đủ chữ, nhãn vàng viền nâu, ô vàng `POWER_FILL` rộng 83 px, số 14 px. Hàng EXP và Lực chiến cao 18 px, đáy ngang khối Ẩn (`POWER_ROW_Y`).
- **Xem trước khi chọn món:** ô hiện tổng nếu mặc món đó, tô xanh hoặc đỏ (`UP_LIGHT`, `DOWN_LIGHT`), kèm ▲/▼ ở mép phải ô; số dịch sang trái chừa chỗ cho mũi tên (`_tint_preview`). Ô Lực chiến giữ số trắng và hiện bước "▲14" bên phải. Tooltip ghi "Nếu mặc: 38 → 280 (+242)" (`_preview_line`).
- **Thẻ Nhân vật** dùng chung `Bag.TOTAL_STATS` và `Bag.DERIVED`. Có plaque Lực chiến vàng chữ nâu đứng đầu, rồi Sát thương, Giảm sát thương, Máu, Thể lực. Chí mạng chỉ còn trong tooltip May mắn, như Túi. Bốn ô chỉ số có nhãn chữ thường bên trái, số bên phải.
- **Test `tests/ui_smoke_client.gd`:** tổng chỉ số so với bộ đang thử. Mọi nhãn một dòng và vừa khung. Thêm ca lưới: nhãn không chạm ô, mũi tên nằm trong ô, ô nằm trong bảng, nhãn và ô cùng tâm dọc. Thẻ Nhân vật so "Tấn công".

Ảnh, đã duyệt 2026-12-18. Trước khi sửa: [bảng chỉ số](../../screenshots/sd-15/chi-so-luoi/01-truoc-bang-chi-so-1250.png), [thẻ Nhân vật](../../screenshots/sd-15/chi-so-luoi/02-truoc-the-nhan-vat-800.png). Sau khi sửa: [mặc định](../../screenshots/sd-15/chi-so-luoi/03-sau-bang-chi-so-1250.png), [đang chọn món](../../screenshots/sd-15/chi-so-luoi/04-sau-thu-do-1250.png), [đồ +12](../../screenshots/sd-15/chi-so-luoi/05-sau-cuong-hoa-12-1250.png), [thẻ Nhân vật](../../screenshots/sd-15/chi-so-luoi/06-sau-the-nhan-vat-1600.png).

## Kiểm tra cuối và tài liệu cần cập nhật

- [x] `godot --headless --path . --script res://tests/ui_smoke.gd` đạt.
- [x] Render 960×540 và 640×360 của Sảnh/Nhân vật và ba tab Túi đã xem. Không cắt chữ, không chồng.
- [x] Luồng mặc, lưu, hoàn tác, gia hạn, mở Xưởng chạy bằng chuột và bàn phím. Focus đi đúng thứ tự nhìn. Tab Nhân vật dựng cột ô đeo trước, ô tìm trước bộ lọc, nên Tab đi: tab trên → ô đeo → ô tìm → bộ lọc → lưới → nút chi tiết → Về sảnh, Hoàn tác, Lưu. Smoke đi bằng phím: Enter hai lần để mặc, Tab tới Hoàn tác rồi Enter, Enter ở Lưu. Gia hạn và Mở Xưởng là nút thường trong vòng Tab, smoke chưa bấm riêng bằng phím.
- [x] Giảm chuyển động bật thì không còn nhấp nháy. Smoke kiểm `fit_pulse` đứng yên khi bật và chạy lại khi tắt.
- [x] Trạng thái rỗng: tab không có món, ô đeo trống, món hết hạn đều có chữ giải thích. Lưới rỗng có ô báo theo lý do (tìm không thấy, mục lọc trống, chưa có món). Ô đeo trống ghi "Trống" và tooltip nói bấm để lọc. Món hết hạn ghi "Hết hạn · Gia hạn để mặc lại" hoặc "không gia hạn được" trên tooltip ô và dải chi tiết; nút đổi thành "Đã hết hạn" khi không gia hạn được. Món hết hạn khi Túi đang mở rời ô đeo ngay (`_drop_expired`), không báo nhầm "Thay đổi chưa lưu". Hồ sơ còn lưu vũ khí ẩn thì tab Vũ khí ghi Pháo "Đang dùng · vũ khí mặc định" và có ✓, khớp ô Vũ khí và trận.
- [x] Cập nhật [Hub và HUD](../design/hub-and-hud.md#preview-sd-11--cửa-hàng-túi-và-nhân-vật) cho bố cục Túi mới và link ảnh nghiệm thu.
- [x] Cập nhật [SD-11 · Màn Trang bị và xem trước](sd-11-equipment.md#màn-trang-bị-và-xem-trước) bằng một dòng dẫn về SD-15.
- [x] Cập nhật [tiến độ](../STATUS.md) và [bộ nhớ](../../MEMORY.md).
- [ ] Nén ảnh, chạy `tools/compress_images.py --check --since origin/main` trước khi push.

## Quyết định đã chốt

| Ngày | Mã | Quyết định | Ghi chú |
| --- | --- | --- | --- |
| 2026-12-04 | Q2 | Bấm lần nữa vào món đang chọn để mặc (chuột, chạm, Enter). Chuột phải và bấm đúp là lối tắt. | Bấm lại chỉ mặc, không tháo. Làm ở A8. |
| 2026-12-04 | Q4 | Chữ cần đọc ≥ 15 px ở 960×540, chữ phụ ≥ 13 px, nút cao ≥ 30 px. | Làm ở A9, smoke `_bag_sizes` giữ mức này. |
| 2026-12-04 | Q1 | Chưa hiện Lực chiến ở SD-15. | Hàng tên chừa chỗ, làm khi luật có chỉ số này. |
| 2026-12-08 | Q1 | Dùng Lực chiến theo công thức DDTank, chỉ để khoe. | Luật ở [SD-10](sd-10-stats.md#lực-chiến). Hiện ở hàng tên Túi kèm ▲/▼ (B3). |
| 2026-12-08 | Merge | Nhánh SD-11 (Xưởng, icon đá và bùa, SD-16 Cửa hàng, SD-17, SD-18) merge vào nhánh này. | Xưởng và Túi giữ theme Pha D. Cửa hàng SD-16 đóng bằng `close_page` như Túi. |
| 2026-12-04 | Q3 | Giữ trang Nhân vật ở Sảnh dạng thẻ tóm tắt. | Làm ở B6, cùng nguồn số với tab Nhân vật. |
| 2026-12-04 | Q5 | Làm C3 trước chơi thử; C1, C2 quyết sau chơi thử; C4 chờ giới hạn túi. | C3 xong. |
| 2026-12-04 | Q6 | Ba tab dùng navy đậm của tab Nhân vật. | Làm ở C3. |
| 2026-12-07 | Pha D | Làm lại cả cửa sổ Túi theo bố cục concept Gunny (5 điểm), bỏ Ma công, Ma kháng. | Vòng hào quang quanh nhân vật để dành cho hiệu ứng đẳng cấp trang bị; đã làm 2026-12-09 ở SD-11 (hạng vũ khí +4, +8, +12). |
| 2026-12-07 | D9 | Bỏ bản nháp thử đồ, Hoàn tác và Lưu: mặc là lưu ngay như Gunny. | So sánh trước khi mặc đã có ở hộp chi tiết và ▲▼ theo món đang chọn. |
| 2026-12-16 | Pha F | Làm lại cả cửa sổ theo số đo concept 02: 9 tab, dải tên hai hàng, lưới 7×7 không tìm và lọc, tab Trang bị / Đạo cụ / Thời trang, chân 2×2, khối Ẩn. | Sàn chữ 10 px, nút gọn 17–23 px thay Q4 cho cửa sổ Túi. [Pha F](#pha-f--cả-cửa-sổ-theo-số-đo-concept-02-và-công-tắc-ẩn) |
