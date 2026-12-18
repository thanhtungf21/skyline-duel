# SD-11 · MB-22 · Thay avatar cũ bằng chibi v2 và đưa bản cũ vào lưu trữ

Mục tiêu: mọi avatar chính diện vẽ theo [quy chuẩn chibi v2](../design/chibi-v2-quy-chuan.md). Đó là avatar ở Nhân vật, Túi, Phòng, Cửa hàng, chân dung HUD và icon món. Phần cũ đã được thay thì chuyển vào lưu trữ. Code, test và kịch bản chụp đang chạy không được nạp lại phần đã lưu trữ, trừ khi người dùng yêu cầu rõ.

Ngoài phạm vi: nhân vật trong trận (rig Model B, T3r). Rig trận còn cần nhiều tệp cũ ([mục 3.3](#33-tệp-cũ-trận-còn-cần-không-lưu-trữ)). Kế hoạch này không đụng tới các tệp đó.

Kiểm kê trên `dev` `2b45902` (2026-12-18). Chi tiết dòng code ghi ở từng mục.

## 1. Hiện trạng

- **Avatar mặc định chưa đi qua NV1.** `FigureStage.draw` (`equipment/figure_stage.gd:62-65`) chỉ gọi `Nv1.draw` khi bộ đồ có ít nhất một món `avatar_only` và không mặc Set. Các trường hợp còn lại đi qua `rig.draw`, rồi tới `StyleB.draw_front` hoặc `ProfileArt.draw_front` (`equipment/avatar_rig.gd:452-462`). Trong đó có cả bộ khởi đầu Phi công của `Catalog.starter()` (`equipment/catalog.gd:122-131`).
- **Chân dung HUD trong trận** (`ui/match_hud.gd:742,2088`) vẽ bằng `avatar_rig` với `battle_look`, nên không bao giờ hiện NV1.
- **NV1 vẫn nạp đồ cũ.** `nv1_avatar.gd` có cầu nối `_legacy_head_layer` và `_draw_legacy_body` cho món chưa vẽ lại. Tệp này preload `ProfileArt`, `StyleB`, `HeadLayers`.
- **Icon món** (`Catalog.icon`, `equipment/catalog.gd:299-349`) đang trộn ảnh NV1, Model B, atlas `profile/` và các tờ atlas cũ nhất.

## 2. Danh sách cần làm lại theo quy chuẩn

### 2.1. Bảy món NV1 đã tích hợp

Đo theo [quy chuẩn](../design/chibi-v2-quy-chuan.md) bằng `tools/measure_line_width.py` và mặt nạ alpha ≥128, trên tọa độ xuất hướng A (2026-12-18).

| Món | Lệch | Đề xuất xử lý |
| --- | --- | --- |
| Áo Cổ động viên (`shirt_nv1_cheerleader`) | Hai pom-pom chồng lên tóc và đầu. | Giữ nguyên. Người dùng chốt Q1: Áo được chèn qua đầu và tóc khi admin duyệt; bộ này đã duyệt ([ngoại lệ](../design/chibi-v2-quy-chuan.md#24-vùng-vẽ-áo-và-vùng-cấm-chốt)). |
| Áo Tay đua (`shirt_nv1_rider`) | Viền chân và xe 6 px (tứ phân vị 5–9), nét trong 3 px (2–6). Mảnh hơn chuẩn 7–9 và 4–7. | Làm đậm viền ngoài xe và chân, khoảng +1–2 px trên canvas. Duyệt lại cổng B bằng ảnh 640. |
| Kính râm (`glasses_nv1_shades`) | Có đoạn nét trong 1 px, dưới ngưỡng 18 px canvas. | Bỏ hoặc gộp nét mảnh vào phản quang. Sửa nhỏ, không cần vẽ lại. |
| Tóc Undercut, Mũ Fullface, Mặt Cười, Mắt Xanh lam | Đạt hộp vẽ, mức che và nét. | Giữ nguyên. |

### 2.2. Món cũ còn mặc hoặc bán được: vẽ lại theo chuẩn

| Ô | Món | Đợt |
| --- | --- | --- |
| Tóc | `hair_short`, `hair_bob`, `hair_swept` (đang bán), `hair_tousled`. Tóc mặc định nữ (`hair_female_default`) đã có bản NV0e. | NV3 |
| Nón | `hat_aviator` (đang bán), `hat_captain`, `hat_chieftain`, `hat_cloud_cap` | NV3 |
| Kính | `glasses_round`, `glasses_lam`, `glasses_gala` | NV3 |
| Áo | `shirt_pilot` (bộ khởi đầu), vẽ theo giới hoặc khóa một giới. `shirt_commander`, `shirt_utility` đã lưu trữ ở A3 (Q3). | NV4 |
| Set | `outfit_male_pilot`, `outfit_male_wind_ninja` (đang bán). Set vẽ trọn cả avatar và trận. | NV5 |

### 2.3. Món đang ẩn hoặc không mặc được: đề xuất lưu trữ, không vẽ lại

`hat_scout`, `hat_compass`, `shirt_scout`, `shirt_quilt`, `glasses_angular`, `glasses_oval`, `glasses_red`, `glasses_mist`, `hair_ponytail`, `hair_silver`, `outfit_male_captain`, `outfit_male_scout`, `outfit_male_courier`, `outfit_male_mechanic` và năm Set `outfit_female_*`. Tổng 19 món. Người dùng đồng ý lưu trữ (Q2, 2026-12-18). Thêm `shirt_commander` và `shirt_utility` theo Q3, thành 21 món.

- `glasses_red`, `glasses_mist`, `outfit_male_captain`, `outfit_male_scout`, `shirt_commander` vẫn có dòng bán trong `offers`. Lưu trữ thì phải gỡ cả dòng bán.
- Hồ sơ local đang giữ món ẩn thì không mất món. Món đó chuyển sang dạng không hiển thị và có thể đổi bù sau ([Q2](#6-quyết-định)).

### 2.4. Đường vẽ cần đổi

| Chỗ | Việc |
| --- | --- |
| `FigureStage.draw` | Luôn vẽ bằng NV1. Ô trống vẽ đồ nền NV0e, không rơi về rig. |
| `Catalog.starter()` | Bộ khởi đầu dùng đồ nền NV0e cho tới khi Áo Phi công NV4 được duyệt. |
| Chân dung HUD | Cắt theo khung mặt chính diện SK1 từ lớp NV1, theo luật avatar. |
| `Catalog.icon` | Icon Tóc, Nón, Kính, Áo lấy từ lớp NV. Bỏ nhánh atlas khi món tương ứng đã vẽ lại. |
| `nv1_avatar.gd` | Xóa `_legacy_head_layer`, `_draw_legacy_body` và ba preload cũ sau khi NV3 và NV4 xong. |

Ngoài kế hoạch, cần kiểm riêng: `outfit_male_wind_ninja` không có dòng trong `SET_STYLES`, nên `Wardrobe.parts` có thể lấy `SET_HATS[-1]` (`equipment/wardrobe_art.gd:208-213`). Chưa kiểm chứng.

### 2.4b. Ngoại hình khi tháo hết đồ

Theo [Set gốc và bộ đồ nền](../design/chibi-v2.md#set-gốc-và-bộ-đồ-nền), khi không trang bị gì, avatar mặc bộ đồ nền NV0e. Nam mặc áo phông kem viền mòng két và quần short. Nữ mặc áo phông kem viền san hô và váy xếp ly. Tóc nền màu nâu hạt dẻ, mắt màu mặc định (nam hổ phách, nữ mòng két).

Hiện tại (đo 2026-12-18 trên `dev`): tháo hết đồ thì vẫn vẽ bằng Model B. Avatar hiện mặt cũ, bộ Phi công vẽ sẵn trong thân. Tóc nữ là kiểu vàng cũ. [So hiện tại và NV0e](../../captures/2026-12-18/avatar-mac-dinh/so-hien-tai-va-nv0e.png)

A2 đổi như sau:

- Mỗi ô trống vẽ phần nền NV0e của ô đó. Áo trống vẽ thân đồ nền, Tóc trống vẽ tóc nền, Mắt trống dùng màu mặc định. Mặt, Nón, Kính trống thì không vẽ gì.
- Ô bị ẩn bằng công tắc ẩn trang phục trong Túi cũng vẽ phần nền.
- Hồ sơ mới khởi đầu bằng đồ nền NV0e, chỉ cầm vũ khí ([Q6](#6-quyết-định)). `starter()` bỏ Áo, Tóc, Mũ Phi công cũ ở A2.

### 2.5. Danh mục món của đợt rework

Đủ 42 món ngoại hình trong `catalog.json` (2026-12-18). Giá là dòng `offers` hiện tại.

| Ô | Giữ (NV1, đã theo chuẩn) | Sửa nhỏ (A1) | Vẽ lại | Lưu trữ (A3) |
| --- | --- | --- | --- | --- |
| Áo | Cổ động viên (nữ, ngoại lệ đã duyệt) → bán 150 | Tay đua đường phố (nam): làm đậm nét → bán 150 | Phi công (NV4, bộ khởi đầu) | Chỉ huy (đang bán 150), Dã ngoại, Giáp vai, Chần xanh |
| Nón | Fullface Đường phố | — | Phi công (bán 90), Thuyền trưởng, Mào Tù Trưởng, Lưỡi trai Mây (NV3) | Trinh sát, La bàn |
| Kính | — | Kính râm Đường phố: bỏ nét 1 px | Tròn, Lam, Dạ Hội (NV3) | Hổ phách, Ôvan, Đỏ (bán 90), Sương (bán 80) |
| Tóc | Undercut | — | Ngắn, Nâu cúp, Vuốt xanh (bán 100), Rối (NV3) | Buộc, Bạc xéo |
| Mặt | Cười dán má (nữ) | — | — | — |
| Mắt | Xanh lam (nữ) | — | — | — |
| Set | — | — | Phi công · Nam, Nhẫn Giả Gió · Nam (bán 320) (NV5) | Trinh sát · Nam (bán 260), Thuyền trưởng · Nam (bán 300), Bưu tá Mây · Nam, Thợ máy · Nam, năm Set nữ (Phi công, Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng) |

Tổng: giữ 5, sửa nhỏ 2, vẽ lại 14 (NV3 11, NV4 1, NV5 2), lưu trữ 21. Đầu, mặt, thân, tóc nền NV0e không phải món bán, đã theo chuẩn.

## 3. Quy ước lưu trữ

### 3.1. Chỗ đặt

Người dùng chốt ngày 2026-12-18: phần avatar bị thay thì đưa vào lưu trữ, không xóa. Đây là ngoại lệ của [quy trình thay giao diện](../workflow/ui-refactor.md#khi-thay-một-màn), vốn yêu cầu xóa và để Git giữ lịch sử. Tài liệu đó sẽ được cập nhật để ghi ngoại lệ này.

| Loại | Thư mục | Ghi chú |
| --- | --- | --- |
| Ảnh art, `.import` | `art/archive/avatar-cu/<đợt>/` | Theo `art/archive/README.md` có sẵn (`.gdignore`, bảng thư mục, ngày, lý do). Không giữ `.import`. |
| Code GDScript, dữ liệu catalog đã gỡ | `archive/avatar-cu/<đợt>/code/` | Thư mục `archive/` ở gốc repo có `.gdignore`, Godot không parse. Lưu đoạn catalog bỏ ra dạng JSON. |
| Test, kịch bản chụp, công cụ Python | `archive/avatar-cu/<đợt>/tests/`, `…/tools/` | Không chạy trong bộ test thường. |

Mỗi đợt có một `README.md` ghi: đã thay bởi gì, commit trước khi lưu trữ, cách khôi phục.

### 3.2. Chặn tái sử dụng

- Thêm `tools/check_archive_refs.py`. Lệnh báo lỗi khi code, test hay tool đang chạy (`equipment/`, `ui/`, `battle/`, `tests/`, `tools/`, `*.tscn`, `catalog.json`) nhắc tới đường dẫn `archive/` hoặc id món đã lưu trữ.
- Chạy lệnh này trước khi commit, theo [quy trình đồng bộ](../workflow/git-sync.md).
- Thêm một dòng vào `AGENTS.md`: không đọc, nạp hay sao chép từ `archive/` và `art/archive/` khi người dùng chưa yêu cầu.

### 3.3. Tệp cũ trận còn cần (không lưu trữ)

Các tệp sau vẫn ở chỗ cũ cho tới khi có kế hoạch thay nhân vật trận:

- Toàn bộ `art/equipment/body/chuan/` (đầu, mặt, thân, tóc, nón, kính bản nghiêng, `layers.json`, `hand/`, `fit/`).
- `profile/atlas-ao`, `atlas-ao-trinh-sat`, `atlas-cam-vu-khi`, `atlas-dau`, `atlas-phu-kien`.
- `outfit_male_pilot_battle.png`.
- Các hàm trận trong `StyleB`, `ProfileArt`, `HeadLayers`, `avatar_rig`.

Các tệp bị preload ở đầu `style_b_art.gd`, `profile_avatar_art.gd`, `wardrobe_art.gd`, `catalog.gd`. Lưu trữ tệp nào thì phải gỡ preload của tệp đó trong cùng commit.

## 4. Các bước

| Bước | Việc | Phụ thuộc | Nghiệm thu |
| --- | --- | --- | --- |
| **A0** | Lập `archive/` với `.gdignore`, thêm `tools/check_archive_refs.py`, một dòng trong `AGENTS.md`, ngoại lệ trong `ui-refactor.md` | — | Lệnh kiểm chạy sạch trên `dev`. Cố ý thêm một tham chiếu thì lệnh báo lỗi. **Xong 2026-12-18:** sạch 130 tệp; cây thử có đường dẫn preload, chuỗi đường dẫn và id món trong `.gd`, `.py`, `catalog.json` báo đủ 4 lỗi, mã 1. Chú thích nhắc `art/archive/` được bỏ qua. |
| **A1** | Sửa hai món NV1 lệch chuẩn: nét Tay đua, nét Kính râm ([2.1](#21-bảy-món-nv1-đã-tích-hợp)). Đưa Áo Tay đua và Áo Cổ động viên vào Cửa hàng thay chỗ `shirt_commander` (Q3) | Giá và cách cấp sẵn ([Q5](#6-quyết-định)) | Đo lại đạt mục 3 của quy chuẩn. Ảnh Godot 960 và 640 ở Túi, Phòng được duyệt. **Xong 2026-12-18:** `offers` thay `shirt_commander` bằng `shirt_nv1_rider`, `shirt_nv1_cheerleader` giá 150 (`catalog_revision` 22); `ui_smoke_client` kiểm giá, mục Trang phục, mua một món không kèm quần giày hay chỉ số. Ảnh Cửa hàng `captures/2026-12-18/a1/`. Phần thưởng hiếm Áo Chỉ huy ở Hộp May mắn (10) và Rương Thần Tài (35) chia đôi cho hai áo mới: hộp 5 và 5, rương 18 và 17 (rương thành 40 dòng, 16 Hiếm). Nét Tay đua, Kính râm theo bản Codex R0 đã duyệt (`d04f2e9`): viền ngoài Tay đua 7 → 8 px, ảnh Túi và Phòng `captures/2026-12-18/a1/r0-*`. |
| **A2** | Avatar luôn qua NV1: `FigureStage`, `starter()`, ô trống vẽ đồ nền NV0e. Món cũ tạm qua cầu nối như hiện tại | — | Hồ sơ mới, hồ sơ cũ, mặc rồi tháo từng ô đều vẽ NV1. `ui_smoke`, `avatar_layers` đạt. Ảnh Nhân vật, Túi, Phòng, Cửa hàng ở hai cỡ. **Xong 2026-12-18:** `FigureStage.draw` luôn gọi `Nv1.draw`; `fitting_look` không thêm Phi công, `battle_look` giữ Phi công cho trận; `Catalog.profile_starter()` cho hồ sơ mới; hồ sơ mới đặt sẵn `nv1_granted`. Thân Model B (Áo Phi công, Set Phi công, Set Nhẫn Giả Gió) kéo từ đế lên cổ y728, rộng ×1,15 (cầu nối tạm, phương án C). Test avatar, túi, giới, admin đạt. `ui_smoke` chập chờn ở ba ca thể lực trong trận (mới 4/8 lần, gốc 1/4 lần ở ca khác), theo dõi riêng; các ca này nay ở `ui_smoke_battle`. Sau A2, `ui_smoke` tách thành `ui_smoke_client`, `ui_smoke_battle` và test nhanh `avatar_stage` cho đường vẽ chung (`Nv1.layers`), xem [bảng chọn test](../workflow/git-sync.md#chọn-test-theo-thay-đổi). Ảnh `captures/2026-12-18/a2/`. |
| **A3** | Lưu trữ 21 món ẩn ([2.3](#23-món-đang-ẩn-hoặc-không-mặc-được-đề-xuất-lưu-trữ-không-vẽ-lại)): gỡ khỏi catalog và offers, chuyển ảnh chỉ món đó dùng (`outfits_female.png`, `courier_front.png`, vùng trong atlas cũ nhất), chuyển test và kịch bản chụp chỉ phục vụ chúng | Q2 | `check_archive_refs` sạch. Hồ sơ có món ẩn vẫn tải được. Test đạt. **Xong 2026-12-18:** 21 món và 34 mảnh Set vào [`archive/avatar-cu/a3/`](../../archive/avatar-cu/a3/README.md), `catalog_revision` 23. Hai ảnh `outfits_female.png`, `courier_front.png` vào `art/archive/avatar-cu/a3/`; atlas dùng chung giữ nguyên. Sáu kịch bản chụp chỉ rà món cũ vào lưu trữ; `sd11_mb20_do_texel` và `sd11_dung_yen_trung_don` còn được tài liệu dẫn nên ở lại, chỉ gỡ id. Hành vi của Set Phi công, Set Nhẫn Giả Gió và Áo Phi công giữ y hệt (so 144 mục trước và sau). Set Nhẫn Giả Gió vẫn nhận mảnh mũ Thuyền trưởng như trước, nay ghi rõ trong `UNLISTED_SET_HAT`. Hồ sơ giữ bản ghi món đã lưu trữ cùng `instance_id`; món không hiện, không mặc được, ô đang mặc thành trống. Test dùng id giả `retired_fixture_*`. `check_archive_refs` sạch 55 id, import Godot không lỗi, cả 36 test trong `tests/` đạt. Còn hỏi: `art/equipment/body/chuan/layers.json` vẫn ghi mảnh mũ Bưu tá, Thuyền trưởng (để kế hoạch nhân vật trận quyết); mảnh mũ nam qua rig lớp vẫn cắt vùng mũ Bưu tá trên `outfits_male.png` (lỗi có sẵn, chờ A9). |
| **A4** | NV3: vẽ lại 4 tóc, 4 nón, 3 kính theo chuẩn. Làm lô thử 2 tóc, 1 nón có vành, 1 kính trước | A2 | Hai cổng mỗi món. `fit_check`, đo nét, thu nhỏ 1/18 vẫn đọc được. **2026-12-18:** lô thử R2 (Tóc Ngắn, Tóc Nâu cúp, Mũ Phi công, Kính Tròn) qua cổng A và B, đã tích hợp: `Nv1.NV_ART` vẽ tóc sau dưới Áo, nón sau dưới cùng, nón trước trên cùng, mặt nạ nón cắt mọi lớp tóc. R3 cổng A giao Codex. |
| **A5** | Sau mỗi lô NV3: bỏ nhánh cũ của món đó trong `_legacy_head_layer` và `Catalog.icon`. Chuyển bản chính diện cũ (`*_front.png` của món, vùng trong `atlas-chinh-dien.png`) vào lưu trữ. Giữ bản `*_side.png` cho trận | A4 từng lô | Như A3. **2026-12-18 (lô R2):** chưa lưu trữ. `NV_ART` được xét trước nên bốn món không còn đi nhánh cũ. `hair_short_front`, `hat_aviator_front` còn dựng icon Set Phi công (`Catalog._set_icon`), dời tới R4/A8. `hair_bob_front`, `glasses_round_front` gỡ cùng lúc khi `HeadLayers` bỏ hướng `front`. |
| **A6** | NV4: Áo Phi công (`shirt_pilot`, Codex R1, cả nam và nữ). Áo Chỉ huy và Tiện dụng đã lưu trữ ở A3, không vẽ lại. Đổi `starter()` sang Áo Phi công NV. Bỏ `_draw_legacy_body`. Lưu trữ `body_front.png`, `wardrobe_faces.png` và phần chính diện của `atlas-chinh-dien.png` nếu trận không cần | A2 | Như A2. Chân dung HUD dùng NV (A7). **2026-12-18:** R1 qua cổng A và B. Đã tích hợp: lớp `male_pilot`, `female_pilot`, icon `pilot_icon`, `profile_starter()` mặc lại Phi công. `_draw_legacy_body` và tờ chính diện cũ giữ lại vì Set còn dùng, dời sang A8. |
| **A7** | Chân dung HUD cắt từ lớp NV1. Lưu trữ `head_front.png`, `head_female_front.png` nếu không còn ai dùng | A2 | Ảnh HUD 960 và 640. `ui_smoke_battle` đạt. **2026-12-18 (nhánh `sd-11/mb22-a7`, chờ duyệt ảnh):** `MatchHud.portrait_look` lấy `Catalog.fitting_look` (như ghế Phòng chờ, món NV1 hiện) trừ ô ẩn; `_draw_portrait` vẽ `Nv1.draw` cắt dải SK1 y170–780 (đỉnh tóc tới dưới cằm) khít chiều cao khung. Người dùng chốt bỏ nhãn P1/P2 và chữ "P1" trong tooltip ở hai ô cụm giữa; tên và vũ khí chỉ ở thẻ Đang bắn, ô lấy trọn 44×50 cho mặt. Bỏ `avatar_rig` + `battle_look` khỏi chân dung. Kịch bản `tools/captures/sd11_a7_chan_dung_hud.gd`, ảnh `captures/2026-12-18/a7/`. `hud_seats_hp` (thay ca màu nhãn bằng ca ô không có chữ), `hud_turn_count`, `hud_readable_sizes`, `hud_badge_stack` đạt; `ui_smoke_battle` đạt 2/4 lần, hai lần trượt ở ba ca thể lực chập chờn đã biết từ A2. Chưa lưu trữ `head_front.png`, `head_female_front.png`: `StyleB` còn preload cho thân Set cũ và `fit.json` dùng làm khung đo, dời sang A8/A9. |
| **A8** | NV5: Set Phi công và Nhẫn Giả Gió vẽ trọn cả avatar và trận. Lưu trữ `body_ninja_front.png` và tờ Set cũ | A6, kế hoạch nhân vật trận | Theo brief NV5. |
| **A9** | Dọn cuối: gỡ preload cũ khỏi `nv1_avatar.gd`; chuyển `tools/avatar_sheet.gd`, `capture_avatar_sheet.gd`, `wardrobe_pose_preview.gd` và các kịch bản chụp chính diện cũ (`sd11_khung_nhan_vat`, `sd11_phi_cong_b`, `sd11_ra_trang_phuc_cu`, `sd11_model_b_outfits`…) vào lưu trữ. Rút các ca chính diện cũ khỏi `avatar_layers`, `wardrobe_gender`, `ui_smoke`, `bag_hide_slots`, `gender_change` và thay bằng ca NV | A5, A6, A7 | Mọi test đạt. `check_archive_refs` sạch. Grep không còn hàm chỉ dùng cho chính diện cũ. |

Mỗi bước là một nhánh cắt từ `dev`. Bước nào có lưu trữ thì lưu trữ trong cùng nhánh với bước thay, theo [quy trình thay giao diện](../workflow/ui-refactor.md).

## 5. Test và kịch bản chụp

| Tệp | Hiện kiểm | Xử lý |
| --- | --- | --- |
| `tests/avatar_layers.gd` | Bảng chính diện cũ, đầu B, trận | Giữ ca trận. Ca chính diện cũ chuyển vào lưu trữ ở A9. Thêm ca NV: neo, hộp ô, thứ tự lớp, cờ ẩn ô |
| `tests/art_density.gd` | Mật độ và viền `chuan/` | Giữ cho trận. Thêm kiểm NV bằng số đo của quy chuẩn |
| `tests/wardrobe_gender.gd`, `gender_change.gd`, `bag_hide_slots.gd` | `ProfileArt.look` chính diện | Đổi sang NV ở A2 và A9 |
| `tests/ui_smoke_client.gd` (`_profile_look` ở Túi), `tests/ui_smoke_battle.gd` (bộ đồ vào trận) | Mã tóc `_profile_look` | Đổi sang id món và lớp NV |
| `tests/art_import.gd`, `body_fit.gd` | Import, khung trận | Giữ |
| `tools/fit_check.py`, `align_to_mannequin.py`, `measure_outline.py` | Pipeline Model B | Giữ cho trận. Món avatar mới dùng `measure_line_width.py` và kiểm hộp quy chuẩn |
| `tools/bake_avatar_faces.py`, `avatar_sheet.gd`, `capture_avatar_sheet.gd` | Rig ghép lớp cũ nhất | Lưu trữ ở A3 hoặc A9 |

## 6. Quyết định

| Mã | Câu hỏi | Kết quả |
| --- | --- | --- |
| Q1 | Áo chèn qua đầu và tóc | **Chốt 2026-12-18:** cho phép khi admin duyệt riêng món. Cổ động viên đã duyệt. Ghi ở [quy chuẩn 2.4](../design/chibi-v2-quy-chuan.md#24-vùng-vẽ-áo-và-vùng-cấm-chốt). |
| Q2 | 19 món ẩn | **Chốt 2026-12-18:** lưu trữ. Đề xuất: món trong hồ sơ giữ id nhưng không hiển thị. |
| Q3 | Áo Chỉ huy, Tiện dụng | **Chốt 2026-12-18:** ẩn `shirt_commander` và `shirt_utility` (Áo Dã ngoại), lưu trữ cùng A3. Đưa Áo Tay đua và Cổ động viên vào Cửa hàng. |
| Q4 | Thứ tự A2 và NV3 | **Chốt 2026-12-18:** A2 trước. Món cũ tạm co giãn qua cầu nối tới khi NV3 xong. |
| Q5 | Giá Áo Tay đua, Cổ động viên. Có còn cấp sẵn cho hồ sơ local không | **Chốt 2026-12-18:** 150 mỗi áo. Bỏ cấp sẵn bảy món NV1 cho hồ sơ mới; hồ sơ đã nhận giữ nguyên. |
| Q6 | Hồ sơ mới khởi đầu mặc gì cho tới khi Áo Phi công NV4 xong | **Chốt 2026-12-18:** đồ nền NV0e, không mặc gì, chỉ cầm vũ khí. Phi công trở lại `starter()` ở A6. |
