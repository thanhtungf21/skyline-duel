# Brief: vẽ lại ba kính trên khung đầu B (SD-11 MB-14)

Ba kính đeo được (Kính Tròn, Kính Lam, Kính Tím) vẫn lấy ảnh từ atlas ngang cũ (`ProfileArt.GLASSES`, `FRONT_GLASSES`). Khi vẽ, code tính một phép xoay và co từ đường "mắt–tai" của atlas sang đầu B (`StyleB._draw_side_glasses`). Ở chính diện, code đặt ảnh theo tâm đường mắt (`StyleB.front_layers`). Mỗi kính vì thế có neo riêng, không cùng khung với tóc và mũ B. Kính cũng là lý do cuối cùng còn phải giữ atlas cũ (MB-9 chờ MB-14).

Mục tiêu: mỗi kính thành **một lớp ảnh vẽ trên ma-nơ-canh đầu B**, cùng khung và gốc cắt chung với tóc, mũ (`art/equipment/body/chuan/layers.json`, MB-15), hai hướng (ngang quay phải, chính diện). Giữ nguyên thiết kế, màu và chi tiết nhận diện của bản cũ (`tham-chieu/00-ba-kinh-atlas-cu.png`), chỉ vẽ lại cho đúng đầu B.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-10/mb14-kinh/out/`.

**Làm từng món, qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

1. Cổng A · Concept: đủ các tờ ở mục 3. Sửa theo góp ý cho tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A của món đó đã duyệt.

Thứ tự món: **Kính Tròn, Kính Lam, Kính Tím**. Kính Tròn là kính của bộ khởi đầu (`Catalog` cấp `glasses_round` cho ghế 1), nên làm trước để chốt cỡ tròng, độ dày gọng và chỗ gọng qua tai cho hai kính sau. Món sau bắt đầu cổng A khi món trước đã qua cổng A.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/accessory.md` (mục "Phong cách B: vẽ trên ma-nơ-canh", "Từ concept được duyệt đến sprite và đối chiếu")
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`
- `docs/design/body-size-chuan.md`, mục "Hợp đồng tọa độ sprite tóc model B"
- `docs/plan/sd-11-model-b-migration.md`, hàng MB-14, MB-15 và mục "MB-15 và MB-17 · Nhận concept imagegen không lệch"
- Lớp đầu B đã duyệt để so độ dày nét và tỉ lệ: `art/equipment/body/chuan/hair_side.png`, `hair_front.png`, mũ Phi công `hat_side.png`, `hat_front.png` (trong `fit/` và thư mục `chuan/`)
- Ma-nơ-canh: `art/equipment/body/chuan/fit/head_side.png` (1479×1464), `head_front.png` (1705×1625); vùng kiểm `fit/zones/head_*-tai.png`, `head_*-mặt.png`; `fit/fit.json` đã có kiểu `glasses_side`, `glasses_front`

## 2. Món

Giữ nguyên `item_id`, giá và chỉ số. Đây là vẽ lại món cũ, không phải món mới.

| Mục | Kính Tròn | Kính Lam | Kính Tím |
| --- | --- | --- | --- |
| `item_id` | `glasses_round` | `glasses_lam` | `glasses_purple` |
| Ảnh cũ | `tham-chieu/glasses_round-atlas-ngang.png`, `-thang.png` | `glasses_lam-atlas-…` | `glasses_purple-atlas-…` |
| Hình dáng | Hai tròng tròn, cầu kính cong | Tròng chữ nhật bo góc, gọng dày | Tròng thang, mép trên rộng hơn mép dưới, góc ngoài nhếch lên |
| Màu gọng | Vàng đồng, bóng vàng sáng | Xanh lam ngọc như bản ngang cũ, cả hai góc (đã chốt) | Tím mận, bóng tím nhạt |
| Chi tiết giữ | Bản lề vuông vàng có đinh tán, càng kính nâu ở đoạn sau tai | Như Kính Tròn | Như Kính Tròn, cầu kính vàng |
| Tròng | Trong suốt, **không tô màu**, thấy rõ mắt | Như Kính Tròn | Như Kính Tròn |
| Lỗi đang gặp | Neo riêng và phép xoay từ atlas; gọng ngang mảnh hơn nét tóc B | Như Kính Tròn; màu ngang và chính diện khác nhau | Như Kính Tròn |

Bản hiện tại trên đầu B: `tham-chieu/mb14-kinh-hien-tai-chi-tiet.png` (ngang hai hướng, khóc, dưới mũ Phi công, đầu nữ, chính diện), `mb14-kinh-hien-tai-960.png`, `-640.png`. Kịch bản chụp: `tools/captures/sd11_kinh_hien_tai.gd`.

## 3. Cổng A · Concept (`out/<item_id>/concept/`)

Theo mục "Cổng A phải trình" của `prompts/accessory.md`:

| Tờ | Nội dung |
| --- | --- |
| `<id>-dau-ngang.png` | Kính trên `fit/head_side.png`. Mốc do script vẽ: tâm tròng trước, cầu kính (mép trước mặt), điểm gọng qua tai, so với mắt (922, 790) và tai (605, 862) của ma-nơ-canh |
| `<id>-dau-thang.png` | Kính trên `fit/head_front.png`. Mốc: hai tâm tròng, cầu kính, hai đầu gọng chạm mép đầu, so với tâm đường mắt (852, 895) |
| `<id>-phoi.png` | Kính ghép trên tóc Ngắn (`hair_short`), dưới mũ Phi công (`hat_aviator`) và trên đầu nữ B với tóc mặc định T1, cả hai hướng. Thấy rõ gọng nằm **trên** tóc mai và **dưới** vành mũ |
| `<id>-bieu-cam.png` | Ngang: bốn mặt của đầu B (thường, chớp `face_side_blink`, buồn `face_side_sad`, khóc `face_side_cry`), và bản nữ. Tròng nằm đúng mắt ở cả bốn, không che lông mày quá nửa |
| `<id>-nho.png` | Nhân vật đủ bộ Phi công ở đúng cỡ 960×540 và 640×360, nền Bến Mây; mắt vẫn đọc được qua tròng |

Yêu cầu chung:

- Đưa imagegen **một ma-nơ-canh mỗi lần**, kèm ảnh atlas cũ cùng góc của đúng kính đó làm tham chiếu thiết kế. Dùng prompt "Phong cách B" của `prompts/accessory.md` với tọa độ ở bảng trên. Thêm: "Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through."
- Góc ngang: chỉ thấy **một tròng phía trước** và càng kính chạy về tai; tròng phía sau bị mặt che như bản cũ. Càng kính dừng ở tai, đoạn nâu cong xuống sau tai.
- Ảnh lệch khung thì căn bằng `tools/align_to_mannequin.py align`. Chạy `tools/fit_check.py ẢNH --fit art/equipment/body/chuan/fit/fit.json --kind glasses_side` (hoặc `glasses_front`), thêm `--over-mannequin` khi kiểm ảnh ghép.
- Độ dày nét viền ngang với nét tóc B (`hair_side.png`) ở cùng tỉ lệ. Bản cũ mảnh hơn và bị mất nét ở cỡ trận.
- Ảnh nguồn tạo ở cỡ bằng ma-nơ-canh hoặc lớn hơn; không phóng ảnh nhỏ lên.
- Nhãn, mốc, thước vẽ đè bằng script (PIL), không để AI vẽ chữ số.
- Mỗi tờ đặt bản hiện tại (cắt từ `tham-chieu/mb14-kinh-hien-tai-chi-tiet.png`) cạnh bản đề xuất.
- Ghi prompt ảnh đã dùng vào `out/PROMPTS.md`.

Trình xong thì **dừng**. Liệt kê những điểm người dùng cần chọn.

### Đã chốt (người dùng duyệt 2026-12-10)

1. **Màu Kính Lam:** cả hai góc dùng xanh lam ngọc của bản ngang cũ (atlas chính diện cũ là xanh than, bỏ). Khớp tên "Lam", khác hẳn Kính Tím.
2. **Giữ thiết kế cũ:** giữ hình dáng, màu, bản lề vàng có đinh tán; chỉ vẽ lại cho đúng đầu B và nét viền dày ngang nét tóc B.

## 4. Cổng B · Bản nháp ingame (`out/<item_id>/ingame/`)

Chỉ làm khi cổng A của món đó đã duyệt. Vẫn không ghi vào `art/`, `equipment/`.

- Tách lớp RGBA cùng canvas với đầu chuẩn, rồi `tools/align_to_mannequin.py crop` ra ảnh cắt kèm `origin`, `size`, `scale` để ghi vào `layers.json` (mục `glasses` mới, cùng cấu trúc `hair`, `hat`: `index`, `items`, `side`, `front`).
- `fit_check.py --kind glasses_side`, `glasses_front`, kết quả đưa vào thư mục.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo bằng cảnh preview tạm, thay ảnh kính trên GPU (chép cách của `tools/captures/sd11_nhan_gia_gio_b.gd`). Chụp: ngang hai hướng, bốn biểu cảm, nằm, bò A và B, ngắm Pháo, trúng đòn, dưới mũ Phi công, Thuyền trưởng, Bưu tá, Mào Tù Trưởng, đầu nữ, chính diện ở Túi và chân dung HUD.
- `GHI-CHU-INGAME.md`: kết quả `fit_check`, chỗ lệch so với concept, việc cần làm khi tích hợp.

Trình xong thì **dừng** chờ duyệt. Sau đó Claude tích hợp: thêm mục `glasses` vào `layers.json`, `StyleB` vẽ kính bằng đường chung đọc bảng (giữ thứ tự lớp kính hiện tại so với tóc, mũ), xóa `ProfileArt.GLASSES`, `FRONT_GLASSES`, `StyleB._draw_side_glasses`, hằng `SIDE_EYE`, `SIDE_EAR`, `FRONT_EYES` nếu không còn dùng, rồi chạy `avatar_layers`, `body_fit`, `ui_smoke`.

## 5. Ràng buộc

- Không chép hình, tên riêng của game khác. Thiết kế lấy từ atlas cũ của chính dự án.
- Không commit. Không đổi giá, chỉ số hay `item_id`.
- Chỉ làm ba kính đeo được. Bốn mục còn lại trong `catalog.json` (`glasses_angular`, `glasses_oval`, `glasses_red`, `glasses_mist`) không có trong `ProfileArt.GLASSES_IDS` nên hiện không đeo được trên model B; không thuộc đợt này.
- Kính bảo hộ Thợ máy (`hat_mechanic_goggles`) thuộc MB-5, không thuộc đợt này.
