# Set Nhẫn Giả Gió

SD-11 · 2026-12-09 · Hai cổng đã duyệt, đã tích hợp vào game. Bán ở Cửa hàng mục Trang phục, 320. Thiết kế gốc, tách từ Set hóa thân (H7, `docs/design/set-hoa-than.md`). Dáng vẫn là người nên làm như một Set thường trên model B.

`item_id`: `outfit_male_wind_ninja`. Chỉ cho khung nam, như ba Set hiện có.

## Ảnh trong game

Năm tệp, cùng bố cục với các tệp tương ứng của model B trong `art/equipment/body/chuan/`:

| Tệp | Chuẩn bố cục | Nội dung | Hiện ở |
| --- | --- | --- | --- |
| `body_front.png` | `body_front.png` | Thân đứng nhìn thẳng, không đầu | Túi, Cửa hàng, Sảnh, phòng, HUD; icon ghép thân này với đầu Set |
| `body_ground.png` | `body_ground.png` | Ba khung không đầu: nằm chờ, bò A, bò B | Chờ lượt, di chuyển |
| `body_hold.png` | `body_hold.png` | Thân không tay, cánh tay trên rời, cẳng tay kèm nắm tay rời | Rút súng, ngắm, bắn |
| `hair_ninja_front.png` | `hair_front.png` | Tóc buộc cao và mặt nạ, một lớp | Mọi chỗ nhìn thẳng |
| `hair_ninja_side.png` | `hair_side.png` | Như trên, nhìn ngang | Trong trận |

Mắt chớp, khóc và buồn dùng lại mặt model B. Mặt nạ che miệng.

Vũ khí đeo sau lưng được vẽ **dưới** thân. Khăn phải ngắn và nằm thấp ở gáy, không phủ lưng, nếu không sẽ che mất súng.

Khăn đứng yên trong bản đầu. Khăn bay theo gió cần thêm lớp và mã, làm sau nếu muốn.

## Mã đã tích hợp

Ảnh nằm trong `art/equipment/body/chuan/` với tên `body_ninja_front.png`, `body_ninja_ground.png`, `body_ninja_hold.png`, `hair_ninja_front.png`, `hair_ninja_side.png`.

- `equipment/style_b_art.gd`:
  - `BODY_SHEETS` chọn ảnh thân theo số thân (thân 3 là Ninja). Mọi số đo khung, cổ và tay của model B dùng chung.
  - Kiểu đầu `HAIR_NINJA` (số 4) có gốc riêng: nhìn ngang (53, 74), nhìn thẳng (329, 79). Lý do: búi tóc vượt khung cắt chung.
- `equipment/profile_avatar_art.gd`:
  - `SETS` gán thân 3.
  - `SET_HEADS` đội `hair_ninja`.
  - `hair_ninja` không bán riêng.
- `equipment/catalog.gd`: thumbnail là cả người (thân đứng, mặt, `hair_ninja`), ghép tự động từ `StyleB.front_layers` như mọi Set. Sửa 2026-12-10, trước đó chỉ cắt thân như Áo. [Thumbnail](../plan/sd-11-equipment.md#thumbnail-áo-dùng-chung-2026-12-08)
- `catalog.json`: thêm món và giá 320. `catalog_revision` tăng lên 12.
- `tests/avatar_layers.gd`:
  - Kiểm đầu và thân của Set.
  - Bỏ qua kiểm atlas cũ cho Set chỉ có ảnh model B. Rig cũ không bao giờ vẽ Set này, vì loadout chơi được luôn là khung nam.
- Ảnh chụp nghiệm thu nằm ở `captures/2026-12-09/nhan-gia-gio/tich-hop/`. Vị trí khớp bản nháp. Ảnh trong game không có mipmap, giống các ảnh model B khác, nên hơi sắc hơn bản nháp.

### Kế hoạch ban đầu

- `equipment/profile_avatar_art.gd`: thêm vào `SETS` (thân số 3) và `SET_HEADS`.
- `equipment/style_b_art.gd`: chọn ảnh thân theo số thân (hiện chỉ thân 0 dùng ảnh model B), thêm kiểu đầu số 4.
- `equipment/catalog.gd` và `catalog.json`: món mới, thumbnail, giá hoặc nguồn rơi, tăng `catalog_revision`.
- `battle/match_rules.gd` không đổi.

## Nghiệm thu

1. Qua đủ [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau).
2. Mặc vào che hết đồ đang mặc. Tháo ra thấy lại đồ cũ.
3. Chín vũ khí đeo, rút và bắn được, hai hướng, tay chạm đúng chỗ cầm.
4. Đọc được ở 960×540 và 640×360.
5. `avatar_layers` và `ui_smoke` đạt.

## Cổng A: các tờ concept

Năm tờ và prompt đã dùng lưu trong `captures/2026-12-09/nhan-gia-gio/`. Hình cầm Pháo trình cả hai hướng và có bản nằm chờ để xem khăn khi đeo Pháo sau lưng. Tờ thu nhỏ là bản thử tỷ lệ trên nền Bến Mây. Cổng B mới đo điểm neo, kiểm lớp che và chụp Godot.

| Tờ | Nội dung |
| --- | --- |
| `ninja-dau.png` | Đầu nhìn thẳng và nhìn ngang: tóc, mặt nạ |
| `ninja-dung.png` | Đứng nhìn thẳng |
| `ninja-nam-bo.png` | Nằm chờ, bò A, bò B |
| `ninja-cam.png` | Thân không tay, hai khúc tay rời, và một hình ghép đang cầm pháo |
| `ninja-nho.png` | Các hình trên thu về cỡ trận, cạnh Set Phi công |

## Prompt cổng A

Đính kèm: `captures/2026-12-09/set-hoa-than/dang-cam-sung.png`, `art/equipment/body/chuan/body_front.png`, `body_ground.png`, `body_hold.png`, `fit/head_front.png`, `fit/head_side.png` (cùng thư mục), và `art/equipment/arsenal/cannon.png`.

```text
Dùng skill skyline-equipment-art. Làm cổng A cho Set "Nhẫn Giả Gió" (outfit_male_wind_ninja),
theo docs/design/set-nhan-gia-gio.md. Thiết kế gốc, lấy đúng nhân vật nhẫn giả trong ảnh
dang-cam-sung.png: áo chàm xanh đậm viền bạc, tóc đen buộc cao, mặt nạ vải che miệng, khăn
xanh ngọc, cổ tay và ống chân quấn băng. Không giống nhân vật có sẵn của phim, truyện hay
game nào, không biểu tượng làng hay chữ trên trán.
Đầu to thân nhỏ đúng tỉ lệ ma-nơ-canh đính kèm. Nét viền tối dày đều, tô màu phẳng kèm một
lớp bóng đổ, ánh sáng từ trên trái, nền #00ff00, không dùng màu này trên nhân vật.
Vẽ năm tờ:
1. ninja-dau.png: tóc và mặt nạ trên head_front và head_side, giữ nguyên khung và vị trí đầu.
2. ninja-dung.png: thân trên body_front, tay buông.
3. ninja-nam-bo.png: ba khung đúng tư thế, vị trí cổ và đường đế của body_ground, không đầu.
4. ninja-cam.png: đúng bố cục body_hold gồm thân không tay, cánh tay trên rời, cẳng tay kèm
   nắm tay rời; thêm một hình ghép đủ đầu đang cầm pháo.
5. ninja-nho.png: ghép đầu và thân, thu về cỡ trận 960x540 và 640x360, đặt cạnh Set Phi công.
Khăn ngắn, nằm thấp ở gáy, không phủ lưng vì súng đeo sau lưng.
Lưu vào captures/2026-12-09/nhan-gia-gio/. Chỉ làm concept, không sửa art/, catalog hay mã,
rồi dừng chờ duyệt.
```

## Cổng B: bản nháp ingame

Cổng A duyệt 2026-12-09. Mọi tệp ở `captures/2026-12-09/nhan-gia-gio/cong-b/`. Chưa sửa `art/`, `catalog.json` hay mã game.

**Cách dựng.** Tách sprite từ `nguon/concept-goc.png` (thân) và `nguon/dau-model-b.png` (đầu) bằng khóa nền xanh. Thân căn theo đỉnh cổ và đường đế của ma-nơ-canh. Đầu căn theo trục mắt–tai. Script ở `cong-b/script/`. Kịch bản chụp [`sd11_nhan_gia_gio_b.gd`](../../tools/captures/sd11_nhan_gia_gio_b.gd) thay ảnh thân model B ngay trên GPU, cùng khổ và bố cục. Kịch bản cũng vá `style_b_art.gd` trong bộ nhớ để vẽ lớp đầu tại gốc riêng. Tờ Phi công chụp trước khi thay ảnh để làm đối chiếu.

| Tệp | Nội dung |
| --- | --- |
| `body_front.png`, `body_ground.png`, `body_hold.png` | Thân, đúng khổ tệp chuẩn model B |
| `hair_ninja_front.png`, `hair_ninja_side.png` | Tóc và mặt nạ. Ô mặt để trống cho mắt model B. Gốc canvas lưu trong `hair_ninja_origin.json` |
| `nhan-gia-gio-b-tran-{960,640}.png` | Nằm, bò A và B, chớp mắt, trúng đòn, thấp máu, ngắm Pháo hai hướng, chính diện |
| `nhan-gia-gio-b-vu-khi-{960,640}.png` | Mười bốn vũ khí, đeo sau lưng và ngắm (hàng dưới quay trái) |
| `nhan-gia-gio-b-doi-chieu-{960,640}.png` | Phi công với cùng mười bốn vũ khí |
| `crop-tiep-xuc.png` | Cổ với cổ áo, nắm tay cầm Pháo hai hướng, chân chạm đất |
| `crop-deo-sau-lung.png` | Vũ khí đeo: hàng trên Phi công, hàng dưới ninja |
| `fit-hair-front.png`, `fit-hair-side.png`, `fit-body-front.png` | Kết quả `tools/fit_check.py` |

**Kiểm tra.**

- `fit_check` đạt cho tóc nhìn thẳng, tóc nhìn ngang và thân đứng.
  - Tóc che sọ 93–95%, gáy 100%, tai 96–100%.
  - Mặt nạ che 36–43% vùng mặt. Đây là chủ ý.
- Thân nằm và thân cầm súng chưa có loại kiểm trong `fit.json`, nên căn bằng đo đỉnh cổ và đế.

**Chỗ lệch so với concept.**

1. **Đầu thu nhỏ.** Ảnh nguồn vẽ đầu to hơn model B. Nếu căn theo mắt, tóc sau gáy che hết vũ khí đeo. Vì vậy đầu được thu theo khoảng mắt–tai: 0,89 nhìn thẳng, 0,84 nhìn ngang.
   - Mắt hiện ra là mắt model B nên vẫn chớp, khóc, buồn được.
   - Nhìn thẳng, đuôi mắt ngoài bị lọn tóc mai cắt nhẹ.
2. **Búi tóc vượt khung cắt.** Búi vượt khung cắt của tệp tóc hiện có. Khi tích hợp, lớp đầu ninja cần gốc riêng, như mũ NY.
   - Gốc nhìn thẳng: (329, 79). Gốc nhìn ngang: (53, 74).
   - Cả hai vẫn nằm trong canvas đầu đầy đủ.
3. **Chân ngắn lại.** Chân ninja dài hơn ma-nơ-canh, nên khung nằm chờ, bò B và thân cầm súng bị nén dần về phía bàn chân. Gần cổ giữ nguyên tỉ lệ, cuối bàn chân còn khoảng 0,65.
   - Lý do: ba khung này có bề rộng cố định trong mã.
   - Thân đứng bị ép ngang 0,93 để vừa khổ ảnh.
4. **Ảnh mềm hơn ở chính diện.** Ảnh nguồn độ phân giải thấp. Thân đứng phải phóng 1,43 lần, thân cầm súng 1,19 lần, nên chân dung chính diện hơi mềm hơn Phi công.
5. **Mặt khóc lộ miệng.** Nhìn ngang ở mặt khóc, miệng há lộ một chút trên mép mặt nạ.
6. **Vũ khí đeo bị che nhiều hơn Phi công một chút.** Tóc sau gáy dày hơn, nhưng vẫn nhìn ra từng món.
7. **Khăn đứng yên.** Khăn ngắn ở gáy nên không che súng.

Dừng chờ duyệt. Nếu muốn ảnh nét hơn hoặc chân không bị nén, phải tạo lại ảnh nguồn thân ở độ phân giải cao hơn, vẽ đúng bề rộng khung ma-nơ-canh.
