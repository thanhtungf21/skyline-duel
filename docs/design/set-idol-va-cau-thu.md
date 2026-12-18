# Set Idol Sân Khấu và Set Cầu Thủ

SD-11 · 2026-12-18 · **Cầu Thủ đã tích hợp avatar (tên, giá tạm); Idol chờ cổng B; hình trận chờ MB-23.** Thay Set Phi công bằng hai Set mới.

| Set | Cổng A | Cổng B | Tích hợp avatar | Hình trận |
| --- | --- | --- | --- | --- |
| Cầu Thủ `set_soccer_striker` | Duyệt 2026-12-18, dáng chạm bóng | Duyệt 2026-12-18 | Xong, commit `b850806` | Chờ MB-23 D2 |
| Idol Sân Khấu `set_stage_idol` | Duyệt 2026-12-18, phương án 1 cầm micro ([tờ](../../captures/2026-12-18/set-idol-chien-tuong/out/set_stage_idol/concept/GHI-CHU-CONG-A.md)) | **Chưa làm.** Người dùng làm sau ([mục 6](#6-idol-việc-còn-lại)) | Chưa | Chờ MB-23 D2 |

Set khác hẳn Áo, Nón, Tóc, Kính. **Set là một nhân vật trọn vẹn, thay hoàn toàn giao diện** (người dùng chốt 2026-12-18):

- **Avatar:** một hình nhân vật hoàn chỉnh vẽ riêng: đầu, mặt, mắt, tóc, trang phục, đạo cụ, dáng và tỉ lệ. **Không theo khung mẫu** NV0e V3, A1 hay neo đầu: đầu và thân không cần giữ bố cục đứng, đầu được dời, nghiêng, xoay theo dáng. Chỉ giữ canvas 1200 × 1800, điểm chạm đất y1560 và cỡ đầu bằng bộ mặc định ±10%. Không tách được từng món, như một bộ Tay đua lắp sẵn mà không tháo lẻ được.
- **Không phụ thuộc khung người chơi.** Mặc Set Idol trên tài khoản nam vẫn hiện đúng idol nữ. Mặt, Mắt, Tóc, Nón, Kính, Áo của người chơi bị ẩn hết.
- **Trong trận:** thiết kế riêng theo concept avatar đã duyệt, bộ sprite riêng. Luật trận vẫn giữ: rig, hitbox, điểm cầm vũ khí, điểm phóng theo skeleton trận MB-23 (khung xương trận là luật chơi, không đổi theo Set).
- Đồ đang mặc bên dưới vẫn được lưu và vẫn tính chỉ số. Tháo Set thì thấy lại đồ cũ.
- Vũ khí vẫn hiện trong trận. Đạo cụ cầm của Set (micro, bóng) chỉ ở avatar.

Cách dùng giống Set của DDTank41: thay vì phối từng món cho đẹp, người chơi mặc một Set để có avatar và hình trong trận cố định, đồng bộ. Bên dưới vẫn mặc món nào cũng được để lấy chỉ số.

Mã hiện tại (`Nv1.layers`) mới chỉ cho Set thay Áo, Tóc, Nón và giữ đầu, mặt của khung. Đó là cầu nối tạm, phải đổi khi tích hợp: Set vẽ một lớp hình trọn, bỏ mọi lớp đầu của khung.

## 1. Gỡ Set Phi công

Món `outfit_male_pilot` còn hai vai trò, nên phải tách khi gỡ:

| Vai trò | Hiện ở | Khi gỡ Set |
| --- | --- | --- |
| Set bán và mặc được | `catalog.json`, Cửa hàng, Túi, `ProfileArt.SETS`, `SET_HEADS`, `Nv1.NV_ART` (mảnh áo và mũ) | Rút khỏi Cửa hàng (`offers`), không cấp cho hồ sơ mới. Món còn trong catalog nên hồ sơ đã sở hữu vẫn giữ. Cách chặn mặc lại (nếu cần) chốt khi làm mã, vì `dev` đã bỏ `HIDDEN_SETS` ở A3 |
| Thân trận mặc định | `avatar_rig.gd` (`PILOT_PROFILE`, nằm chờ), `Catalog.ARMOR_KITS`, `wardrobe_art.gd`, `layers.json` | Giữ nguyên tới khi MB-23 thay thân trận chibi v2. Đây là phần nền, không phải Set |

Áo Phi công (`shirt_pilot`) và Mũ Phi công (`hat_aviator`) là món lẻ, giữ nguyên. Khoảng 15 test nhắc Set Phi công (`ui_smoke_client`, `avatar_layers`, `wardrobe_gender`…), cần đổi sang Set Nhẫn Giả Gió hoặc Set mới.

## 2. Set Idol Sân Khấu

Tên tạm. Mã đề xuất `set_stage_idol`.

**Ý tưởng.** Nữ thần tượng nhạc pop đang biểu diễn. Thiết kế cho khung nữ. Thiết kế gốc, không giống thành viên, nhóm, MV hay trang phục lưu diễn thật nào. Không chữ Hàn, không logo hay tên hãng.

| Phần | Đề xuất |
| --- | --- |
| Tóc | Tóc dài ngang lưng, mái lệch, nhuộm bạch kim ánh tím pastel, buộc nửa đầu bằng nơ nhỏ |
| Đầu | Tai nghe kèm micro cài má (headset). Đây là dấu hiệu nhận ra Set khi thu nhỏ trong trận |
| Thân | Áo khoác sân khấu ngắn, vai độn, đính kim sa, màu trắng ngà viền vàng. Áo trong đen |
| Dưới | Váy xếp ly ngắn đen sọc bạc, tất cao đen, bốt đế dày trắng |
| Đạo cụ avatar | Micro cầm tay (cổng A chọn phương án 1). Chỉ ở avatar |
| Bảng màu | Trắng ngà, đen, bạc, tím pastel, điểm vàng |
| Hình trong trận | Mái tóc bạch kim, headset và áo khoác trắng vai độn. Bỏ kim sa |

## 3. Set Cầu Thủ

Tên tạm. Mã đề xuất `set_soccer_striker`. Thay Chiến Tướng (người dùng chốt 2026-12-18). Chiến Tướng gác lại; concept vòng 1 ở `captures/2026-12-18/set-idol-chien-tuong/out/set_war_general/`.

**Ý tưởng.** Nam tiền đạo trẻ đang tung cú sút. Thiết kế gốc, không giống cầu thủ, câu lạc bộ, đội tuyển hay áo đấu thật nào. Không số áo, không tên, không chữ, không logo, không nhà tài trợ.

| Phần | Đề xuất |
| --- | --- |
| Tóc | Nâu hạt dẻ ngắn, mái dựng bay về sau, băng đô thể thao trắng |
| Mặt | Mày chau, mắt quyết tâm, miệng mở như đang hô |
| Áo đấu | Xanh lam, hai sọc trắng chéo, cổ tròn và viền tay trắng, băng đội trưởng vàng trơn |
| Dưới | Quần short trắng viền xanh lam, tất cao xanh lam, giày đá bóng cam đậm |
| Đạo cụ avatar | Quả bóng trắng mảng ngũ giác đen |
| Dáng | Đang sút, chạm bóng: chân sút duỗi ra trước, mũi giày chạm bóng (duyệt cổng A 2026-12-18) |
| Bảng màu | Xanh lam, trắng, cam đậm, điểm vàng |
| Hình trong trận | Áo xanh sọc trắng, quần trắng, giày cam. Không có bóng |

## 4. Phần cần vẽ cho mỗi Set

| Phần | Bám theo | Trạng thái |
| --- | --- | --- |
| Avatar | Hình trọn tự do theo dáng, một lớp `set.png`. Chỉ giữ canvas, điểm chạm đất y1560 và cỡ đầu bằng bộ mặc định ±10% để đứng cạnh người khác trong Phòng | Cầu Thủ xong. Idol chờ cổng B |
| Icon Túi và Cửa hàng | Ghép từ avatar, 192 × 192 | Cầu Thủ xong. Idol chờ cổng B |
| Hình trận riêng theo concept (đứng, nằm chờ, bò, cầm, đầu nhìn ngang) | Skeleton trận chibi v2 của MB-23 | **Chờ MB-23 D2 chốt skeleton.** Vẽ theo thân Model B cũ thì phải vẽ lại |

Brief cổng A avatar: [captures/2026-12-18/set-idol-chien-tuong/BRIEF.md](../../captures/2026-12-18/set-idol-chien-tuong/BRIEF.md). Brief cổng B (bản nháp ingame, xem thử bằng bản sao tạm): [BRIEF-CONG-B.md](../../captures/2026-12-18/set-idol-chien-tuong/BRIEF-CONG-B.md). Làm theo hai đợt. Đợt 1 vẽ concept và avatar cho cả hai Set, đi qua hai cổng duyệt. Đợt 2 vẽ hình trận khi MB-23 xong skeleton.

## 5. Quyết định

Người dùng chốt 2026-12-18:

| Điểm | Quyết định |
| --- | --- |
| Gỡ Set Phi công | Rút khỏi Cửa hàng (`offers`). Hồ sơ đã sở hữu vẫn giữ món. Thân trận mặc định, Áo và Mũ Phi công lẻ giữ nguyên |
| Giới | Idol là nhân vật nữ, Cầu Thủ là nhân vật nam. Hình Set không đổi theo khung người chơi |
| Thứ tự | Đợt 1: concept, avatar và icon cho cả hai Set. Đợt 2: hình trận sau khi MB-23 chốt skeleton |
| Cổng A Idol | Phương án 1, cầm micro. [Tờ duyệt](../../captures/2026-12-18/set-idol-chien-tuong/out/set_stage_idol/concept/GHI-CHU-CONG-A.md) |
| Cổng B Idol | Chưa làm. Người dùng tự làm sau theo [brief cổng B](../../captures/2026-12-18/set-idol-chien-tuong/BRIEF-CONG-B.md) (2026-12-18) |
| Cổng A Cầu Thủ | Dáng chạm bóng, cầm bóng. Giữ áo lam sọc trắng (dải lam tươi giữa hai sọc giữ nguyên), giày cam, băng đội trưởng vàng, cỡ bóng và đuôi băng đô như concept. [Tờ duyệt](../../captures/2026-12-18/set-idol-chien-tuong/out/set_soccer_striker/concept/GHI-CHU-CONG-A.md) |
| Chỉ số và hiệu ứng | Chỉ đổi hình, cộng chỉ số ít như món trang trí. Ô `outfit` trong `slot_stats` đã cộng 5 Công, 5 Thủ, 5 Nhanh, 5 May, bằng Tóc và Kính, nên không cần luật mới. Không hiệu ứng riêng |
| Cổng B Cầu Thủ | Duyệt 2026-12-18. Giữ khung chân dung HUD chung (cắt bớt tóc trái và đuôi băng đô, đủ nét mặt). [Tờ duyệt](../../captures/2026-12-18/set-idol-chien-tuong/out/set_soccer_striker/ingame/GHI-CHU-INGAME.md) |
| Vũ khí ở ghế Phòng chờ | Chốt 2026-12-18: huy hiệu hạ 32 px ở 960, nằm góc phải ngang dòng tên và cấp, cùng vị trí ở **mọi ghế** (không riêng ghế mặc Set). Tên và cấp ngắn lại để chừa chỗ, quá dài thì cắt "…". [Phòng 960](../../screenshots/SD-11/set-cau-thu/01-phong-huy-hieu-moi-960.png) · [640](../../screenshots/SD-11/set-cau-thu/02-phong-huy-hieu-moi-640.png) |
| Cách tích hợp Set trọn | Món `outfit` mang `full_avatar: true`, `avatar_layer` (lớp trọn trong `art/equipment/nv1/`, gốc trong `layers.json`) và `avatar_icon` (192 px). `Nv1.layers` chỉ vẽ lớp đó ở cả hai khung. Set trọn giữ chỉ số ô `outfit`, không cấp phần lẻ (`Wardrobe.parts` rỗng), mô hình trận tháo ra và dùng bộ dự phòng tới MB-23. [Túi](../../screenshots/SD-11/set-cau-thu/03-tui-mac-set-960.png) · [Cửa hàng](../../screenshots/SD-11/set-cau-thu/04-cua-hang-960.png) |

Còn mở:

1. **Tên hiển thị.** Tên tạm "Idol Sân Khấu", "Cầu Thủ" (Cầu Thủ đã vào catalog với tên tạm).
2. **Giá và nguồn.** Cầu Thủ bán tạm 320 Xu khóa ở mục Trang phục (người dùng chốt giá tạm 2026-12-18), không hạn dùng. Chờ chốt giá thật.
3. **Bảng màu và chi tiết** ở mục 2: người dùng duyệt qua concept cổng A.
4. **Cổng B và tích hợp Idol**: chưa làm ([mục 6](#6-idol-việc-còn-lại)).
5. **Gỡ Set Phi công** (tiêu chí 6): chưa kiểm trong đợt Cầu Thủ.

## 6. Idol: việc còn lại

Idol đã qua cổng A nhưng **chưa có cổng B** (2026-12-18). Người dùng làm sau. Prompt giao Codex, đủ nguồn và nội dung concept để chạy trên máy khác: [PROMPT-CODEX-IDOL-CONG-B.md](../../captures/2026-12-18/set-idol-chien-tuong/PROMPT-CODEX-IDOL-CONG-B.md). Ảnh concept cổng A đã commit trong `captures/2026-12-18/set-idol-chien-tuong/out/set_stage_idol/concept/`: `ghep-nu.png` và bốn lớp tách giữ RGBA chưa nén vì là nguồn, các tờ duyệt nén palette.

1. **Cổng B** theo [brief cổng B](../../captures/2026-12-18/set-idol-chien-tuong/BRIEF-CONG-B.md): làm phẳng `out/set_stage_idol/concept/ghep-nu.png` thành `set.png`, dựng tờ Túi, Nhân vật, Phòng, Cửa hàng ở 960 × 540 và 640 × 360, chân dung HUD, đo cỡ đầu và lọt khung như [tờ cổng B Cầu Thủ](../../captures/2026-12-18/set-idol-chien-tuong/out/set_soccer_striker/ingame/GHI-CHU-INGAME.md). Dừng chờ duyệt.
2. **Tích hợp** sau khi duyệt, cùng đường Cầu Thủ: dòng `set_stage_idol` trong nhóm `outfit` (`designed_for: female`, `full_avatar`, `avatar_layer`, `avatar_icon`), lớp và icon trong `art/equipment/nv1/` có mipmap, gốc lớp trong `layers.json`, `offers`, tăng `catalog_revision`. Mã vẽ, Túi, Phòng không cần đổi.
3. **Test:** mở rộng ca Set trọn trong `tests/avatar_stage.gd` cho Idol (nữ trên khung nam), kiểm lại smoke Cửa hàng khi thêm một Set.

## 7. Tiêu chí nghiệm thu

1. Qua đủ [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) cho avatar và cho hình trận.
2. Mặc vào che hết Áo, Nón, Tóc, Kính, Mặt, Mắt. Tháo ra thấy lại đúng bộ đã lưu.
3. Mặc được ở cả khung nam và nữ. Cánh vẫn hiện sau Set.
4. Chín vũ khí đeo, rút và bắn được, hai hướng, tay chạm đúng chỗ cầm. Tóc và trang phục không che vũ khí đeo sau lưng.
5. Nhận ra từng Set ở 960 × 540 và 640 × 360 trong trận.
6. Set Phi công không còn ở Cửa hàng và Túi. Thân trận mặc định không đổi.
7. Chạy `tests/avatar_stage.gd`, `tests/avatar_layers.gd`, `tests/ui_smoke_client.gd`, `tests/ui_smoke_battle.gd --fixed-fps 60`.
