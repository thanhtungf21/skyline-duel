# Prompt Codex · Set Idol Sân Khấu · Cổng B (SD-11)

Dán nguyên khối dưới đây cho Codex, chạy ở gốc repo trên nhánh `sd-11/set-idol-chien-tuong` (hoặc nhánh đã merge nhánh này). Đủ để làm trên máy khác: ảnh nguồn, prompt ImageGen, tờ cổng A và mẫu Cầu Thủ đều đã commit.

Trạng thái lúc viết (2026-12-18): Idol qua cổng A (phương án 1 · cầm micro), **chưa có cổng B**. Cầu Thủ đã qua hai cổng và tích hợp ở `b850806`, nên mã đã vẽ được Set trọn (`full_avatar`). Idol chỉ cần dữ liệu và ảnh.

## Nguồn đã commit

| Tệp | Vai trò |
| --- | --- |
| [`out/set_stage_idol/concept/ghep-nu.png`](out/set_stage_idol/concept/ghep-nu.png) | **Hình trọn đã duyệt**, RGBA 1200 × 1800, chưa nén. SHA-256 `4447a970b4b43208f08eac32f9ba41436c609578eec9e4ee01bdf4c6e0039a10`. Nguồn duy nhất của `set.png` |
| [`dau-sau.png`](out/set_stage_idol/concept/dau-sau.png) · [`ao.png`](out/set_stage_idol/concept/ao.png) · [`dau-truoc.png`](out/set_stage_idol/concept/dau-truoc.png) · [`mat-na-toc.png`](out/set_stage_idol/concept/mat-na-toc.png) | Lớp tách của concept, chưa nén. Chỉ để đối chiếu, không dùng làm lớp ingame |
| [`ghep-nam.png`](out/set_stage_idol/concept/ghep-nam.png) · [`dao-cu.png`](out/set_stage_idol/concept/dao-cu.png) · [`so-voi-bo-mac-dinh.png`](out/set_stage_idol/concept/so-voi-bo-mac-dinh.png) · [`hop-va-neo.png`](out/set_stage_idol/concept/hop-va-neo.png) · [`thu-nho.png`](out/set_stage_idol/concept/thu-nho.png) | Tờ duyệt cổng A, đã nén palette. `ghep-nam.png` là bản ghép cũ trên khung nam, **không** dùng: Set không đổi theo giới |
| [`GHI-CHU-CONG-A.md`](out/set_stage_idol/concept/GHI-CHU-CONG-A.md) | Tờ cổng A và kết quả duyệt |
| [`out/PROMPTS.md`](out/PROMPTS.md#sd-11--set-idol-sân-khấu--cổng-a) | Prompt ImageGen phác dáng. Concept dựng lại bằng [`dung-concept.py`](out/set_stage_idol/concept/dung-concept.py) trên đầu NV0e V3 (`captures/2026-12-17/chibi-v2/out/nv0e-v3/`) |
| [Tờ cổng B Cầu Thủ](out/set_soccer_striker/ingame/GHI-CHU-INGAME.md) · [kịch bản chụp](out/set_soccer_striker/ingame/sd11_set_soccer_ingame.gd) · [script dựng tờ](out/set_soccer_striker/ingame/dung-to.py) | **Mẫu phải theo**: cùng bộ ảnh, cùng phép đo, cùng bố cục ghi chú |

## Nội dung concept đã duyệt

Nữ thần tượng nhạc pop đang biểu diễn, thiết kế gốc, không giống người, nhóm hay trang phục thật nào; không chữ, không logo.

- Tóc dài ngang eo màu bạch kim ánh tím pastel, mái lệch phủ trán, buộc nửa đầu bằng nơ tím nhỏ bên phải người xem.
- Headset bạc vòng qua đỉnh đầu, chụp tai bên phải, cần micro cài má tới góc miệng.
- Áo khoác sân khấu ngắn trắng ngà, vai độn góc cạnh, viền vàng, kim sa là mảng bạc mặt cắt trên ve áo. Áo trong đen.
- Váy xếp ly đen sọc bạc, tất cao đen, bốt đế dày trắng ngà.
- Dáng: tay trái người xem cầm micro than-bạc dựng cạnh vai, tay kia chống hông.
- Bảng màu: trắng ngà, than, bạch kim ánh tím; bạc và vàng là điểm nhấn.
- Nhận diện ở 640: tóc sáng, headset, áo trắng vai độn.

## Prompt cho Codex

```text
Làm CỔNG B (bản nháp ingame) cho Set Idol Sân Khấu, item_id `set_stage_idol`, SD-11. Chỉ Idol. Không làm hình trận.

Đọc trước, theo thứ tự:
1. AGENTS.md, docs/STATUS.md, MEMORY.md.
2. docs/design/set-idol-va-cau-thu.md (mục 2 Idol, mục 6 việc còn lại).
3. docs/skills/skyline-equipment-art/co-che-loai-mon.md dòng Set.
4. captures/2026-12-18/set-idol-chien-tuong/BRIEF-CONG-B.md mục 0, 1, 4, 5, 6 (mục 2, 3 đã cũ, dùng bước dưới đây thay).
5. captures/2026-12-18/set-idol-chien-tuong/PROMPT-CODEX-IDOL-CONG-B.md (tệp này): nguồn và concept.
6. Mẫu Cầu Thủ: captures/2026-12-18/set-idol-chien-tuong/out/set_soccer_striker/ingame/GHI-CHU-INGAME.md, sd11_set_soccer_ingame.gd, dung-to.py.

Nguồn: out/set_stage_idol/concept/ghep-nu.png (RGBA 1200x1800, đã duyệt). Kiểm SHA-256 4447a970b4b43208f08eac32f9ba41436c609578eec9e4ee01bdf4c6e0039a10 trước khi dùng. Dùng nguyên pixel, không vẽ lại, không chỉnh màu. Kiểm đế y1560 ở alpha >= 128, hình nằm trong x20-1180, y20-1580. Lỗi hình thì ghi vào ghi chú, không tự sửa.

Xem thử trong Godot bằng bản sao tạm (mã đã hỗ trợ Set trọn từ commit b850806, KHÔNG sửa mã):
1. git worktree add --detach <thư-mục-tạm>/idol-xem-thu HEAD
2. Trong bản sao tạm:
   - Cắt ghep-nu.png theo hộp alpha > 0, lưu art/equipment/nv1/set_stage_idol.png; ghi gốc góc trên trái vào art/equipment/nv1/layers.json khóa "set_stage_idol".
   - Icon art/equipment/nv1/set_stage_idol_icon.png 192x192 nền trong suốt, thu cả dáng vào cạnh tối đa 184 px như icon Cầu Thủ; xuất thêm bản 64 px để xem.
   - .import của hai PNG bật mipmaps/generate=true.
   - equipment/catalog.json nhóm outfit thêm, theo đúng mẫu set_soccer_striker:
     {"item_id":"set_stage_idol","name":"Idol Sân Khấu","kind":"cosmetic","slot_type":"outfit","designed_for":"female","appearance_id":"set_stage_idol","full_avatar":true,"avatar_layer":"set_stage_idol","avatar_icon":"set_stage_idol_icon"}
     và offers {"item_id":"set_stage_idol","price":320,"section":"apparel"} (giá tạm). Tăng catalog_revision 1.
3. Chép kịch bản chụp sd11_set_soccer_ingame.gd, đổi sang set_stage_idol, chạy trên màn hình ảo (docs/workflow/screen-capture.md) với XDG_DATA_HOME="$(mktemp -d)". Tài khoản cùng giới là NỮ, giới kia là NAM.
4. Chạy trong bản sao tạm: tests/avatar_stage.gd, tests/avatar_layers.gd, tests/ui_smoke_client.gd, tests/ui_smoke_battle.gd --fixed-fps 60. Ghi kết quả; ca Cầu Thủ trong avatar_stage có thể nhân bản cho Idol để thử, ghi vào patch.
5. Lưu git diff (không kèm PNG) thành out/set_stage_idol/ingame/xem-thu.patch, chép kịch bản và script dựng tờ vào out/set_stage_idol/ingame/, rồi git worktree remove bản sao tạm.

Tờ phải trình trong captures/2026-12-18/set-idol-chien-tuong/out/set_stage_idol/ingame/ (đủ như Cầu Thủ):
set_stage_idol.png, set_stage_idol_icon.png, set_stage_idol_icon-64.png, tui-960.png, tui-640.png, tui-khac-gioi-960.png (tài khoản nam vẫn hiện Idol nữ), tui-an-set-960.png, nhan-vat-960.png, nhan-vat-640.png, phong-960.png, phong-640.png (Idol cạnh nam và nữ mặc định, cùng đường đế), phong-do-dau-960.png, cua-hang-960.png, cua-hang-640.png, hud-chan-dung-960.png, hud-chan-dung-crop-3x.png, vu-khi-960.png, toa-do-render.json, GHI-CHU-INGAME.md.

GHI-CHU-INGAME.md ghi theo mẫu Cầu Thủ: gốc lớp, kích thước cắt, đế; cỡ đầu sọ-tới-cằm ở Phòng 960 so nam và nữ mặc định (lệch quá ±10% là lỗi); bảng lọt khung bốn màn ở 960 và 640 (micro, tóc dài, nơ không bị cắt); ở 640 còn đọc được tóc bạch kim, headset, áo trắng vai độn; ẩn, tháo, tải lại hồ sơ trả đúng bộ cũ; chân dung HUD giữ khung cắt chung (người dùng đã chốt ở Cầu Thủ), chỉ ghi phần mặt nằm trong ô và đề xuất nếu lệch, không sửa ảnh; huy hiệu vũ khí Phòng đã ở vị trí mới mọi ghế, ghi nếu đè micro hay tóc; bảng chỗ lệch so với concept; việc cần làm khi tích hợp.

Ràng buộc:
- Không sửa repo ngoài captures/2026-12-18/set-idol-chien-tuong/out/set_stage_idol/ingame/. Không commit. Không mở game trên desktop.
- Không đọc, nạp, chép từ archive/ và art/archive/.
- Trình xong thì DỪNG, chờ người dùng duyệt cổng B. Chưa tích hợp vào art/ hay equipment/ của repo.
```

## Sau khi người dùng duyệt cổng B

Tích hợp như Cầu Thủ ([thiết kế mục 6](../../../docs/design/set-idol-va-cau-thu.md#6-idol-việc-còn-lại)): áp phần dữ liệu của `xem-thu.patch`, thêm ca Idol vào `_check_full_avatar_set` trong `tests/avatar_stage.gd`, chụp ảnh nghiệm thu vào `screenshots/SD-11/set-idol/` bằng `tools/screenshots.py add`, cập nhật tài liệu, tiến độ, bộ nhớ.
