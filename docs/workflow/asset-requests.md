# Yêu cầu tạo hoặc sửa áo, vũ khí, phụ kiện bằng một câu

Người dùng chỉ cần nói ngắn, ví dụ "tạo áo phi công nữ màu xanh rêu" hay "sửa vai áo Phi công khi ngắm". Trợ lý tự đọc trang này, [skill trang bị](../skills/skyline-equipment-art/SKILL.md) và mẫu prompt tương ứng, rồi làm đủ các bước dưới đây.

## Cách ra lệnh

| Bạn nói | Trợ lý hiểu |
| --- | --- |
| "Tạo áo …", "thêm bộ …" | Loại **áo**, dùng [mẫu áo](../skills/skyline-equipment-art/prompts/outfit.md) |
| "Tạo vũ khí …", "thêm súng …" | Loại **vũ khí**, dùng [mẫu vũ khí](../skills/skyline-equipment-art/prompts/weapon.md) |
| "Tạo mũ, kính, tóc …" | Loại **món đầu**, dùng [mẫu Tóc, Nón, Kính](../skills/skyline-equipment-art/prompts/accessory.md) |
| "Sửa …" kèm tên món | Cùng mẫu của loại đó, bắt đầu bằng chụp bản hiện tại để tìm nguyên nhân |
| "Tạo đạo cụ trận …" | **Không thuộc quy trình này.** Đạo cụ trận là luật chơi, xem [SD-07](../plan/sd-07-items.md) và [SD-12](../plan/sd-12-gunny-mechanics.md) |

Càng nêu rõ càng ít câu hỏi: tên món, nam hay nữ, màu chủ đạo, chi tiết nổi bật, vai trò nếu là vũ khí. Món nào thiếu thì trợ lý hỏi tối đa 3 câu một lần và đề xuất sẵn giá trị mặc định.

## Hai cổng duyệt: concept trước, ingame sau

Áp dụng cho **mọi tài sản hình**: trang phục (áo, quần, mũ, kính, tóc), vũ khí, icon đạo cụ trận, hiệu ứng đạn và nổ. Sửa concept rẻ hơn nhiều so với sửa sprite đã cắt, đã căn và đã nối vào rig. Vì vậy mọi sai sót về hình, tỉ lệ và cơ chế phải lộ ra ở cổng A.

| Cổng | Trình gì | Làm ở đâu | Chưa được làm |
| --- | --- | --- | --- |
| **A · Concept** | Ảnh concept thể hiện đủ những gì người chơi sẽ thấy. Món avatar vẽ chồng 1:1 lên NV0e V3 theo [quy chuẩn chibi v2](../design/chibi-v2-quy-chuan.md). Vũ khí vẽ trên ma-nơ-canh trận. Vũ khí có cả đạn (các biến thể), nổ và hố, Pow. Icon có bản lớn và bản 19 px. Nhãn, thước, tọa độ vẽ đè bằng script, không để AI tự vẽ số. | `captures/` | Cắt sprite, căn, Godot |
| **B · Bản nháp ingame** | Sprite nền trong suốt tách từ concept đã duyệt, `tools/fit_check.py` nếu là món đeo, chụp Godot 960×540 và 640×360 ở đúng cỡ chơi. Ghi chỗ lệch so với concept. | `captures/` | Sửa `art/`, `catalog.json`, rig, luật |

- Dừng ở mỗi cổng, trình người dùng và chờ trả lời. Chỉ bắt đầu cổng B khi cổng A của **đúng món đó** đã được duyệt.
- Vũ khí chia cổng A làm hai chặng, A1 chọn dáng rồi A2 cơ chế, dừng chờ duyệt ở mỗi chặng ([mẫu vũ khí](../skills/skyline-equipment-art/prompts/weapon.md#cổng-a-phải-trình)).
- Nhiều món một đợt thì làm từng món. Món sau có thể bắt đầu cổng A khi món trước đã qua cổng A.
- Sau cổng B mới tích hợp thật (bước 5 dưới).
- Brief, prompt và script dựng tờ của đợt để trong thư mục `captures/<ngày>/<đợt>/` và **được commit** cùng tài liệu của đợt, để máy khác mở được. Ảnh trong `captures/` không commit: ảnh nguồn mà brief cần đính kèm thì ghi rõ cách lấy lại, ảnh cần giữ thì đưa vào `screenshots/` bằng `tools/screenshots.py add`.
- Mỗi mẫu loại món có mục **Cổng A phải trình** liệt kê các tờ cần có. Giao Codex thì dùng [mẫu brief](brief-tai-san-hinh.md).
- Lý do: đợt vũ khí Gunny 4.1 (2026-12-04), brief chỉ ghi "concept" nên chỉ nhận một ảnh AI, thiếu cơ chế và không có gì ở đúng cỡ trận. Brief mẫu hai cổng: `captures/2026-12-04/vu-khi-gunny41/BRIEF-VU-KHI.md` mục 5.

## Quy trình trợ lý phải làm

1. **Đọc.** [Skill](../skills/skyline-equipment-art/SKILL.md), [quy chuẩn chibi v2](../design/chibi-v2-quy-chuan.md) (món avatar) hoặc [khung xương và luật gắn](../design/avatar-layering-and-animation.md#11-khung-xương-và-luật-gắn-phụ-kiện) (vũ khí, hình trong trận), [khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md), mẫu của loại món, một món đang có làm chuẩn trong `equipment/catalog.json`, và [tiến độ](../STATUS.md).
2. **Chốt brief.** Ghi lại tên, `item_id` dự kiến (chữ thường, gạch dưới, ổn định về sau), concept, chỉ số hoặc vai trò, ghế áp dụng. Hỏi phần còn thiếu.
3. **Cổng A · Concept.** Điền prompt từ mẫu, tạo ảnh ở `captures/`. Trình concept, bản hiện tại (nếu sửa) cạnh nhau. Món avatar vẽ trên NV0e V3 và chạy [mục 7 của quy chuẩn](../design/chibi-v2-quy-chuan.md#7-kiểm-trước-khi-trình). Vũ khí vẽ trên ma-nơ-canh trận ([body size chuẩn](../design/body-size-chuan.md)). **Dừng chờ duyệt**, sửa theo góp ý.
4. **Cổng B · Bản nháp ingame.** Từ concept đã duyệt: tách lớp (món avatar xuất qua bước hướng A), chạy `tools/fit_check.py`, dựng thử ở `captures/`, kèm crop điểm tiếp xúc và khung Godot 960×540, 640×360. **Dừng chờ duyệt.** Chưa duyệt thì không sửa `art/`, `catalog.json` hay rig.
5. **Tích hợp đúng phương án đã duyệt.** Đưa ảnh vào `art/equipment/` (món avatar vào `art/equipment/nv1/` cùng `layers.json`), khai báo trong `equipment/catalog.json`, thêm mã nếu loại món cần ([mẫu từng loại](../skills/skyline-equipment-art/prompts/outfit.md) ghi rõ). Tăng `catalog_revision` khi đổi định nghĩa món.
6. **Kiểm tra và bàn giao.**
   - Mọi PNG mới trong `art/equipment/` và `art/items/` bật `mipmaps/generate=true` trong tệp `.import` (Godot mặc định tắt). Ảnh tắt mipmap bị thu nhỏ trong trận sẽ răng cưa, lệch độ nét so với các lớp khác. Kiểm bằng `godot --headless --path . --script res://tests/art_import.gd`.
   - Món avatar: nét đo bằng `tools/measure_line_width.py` theo [quy chuẩn mục 3](../design/chibi-v2-quy-chuan.md#3-nét-và-tô). Hai mục dưới (viền trong trận, lớp đầu Model B) chỉ áp cho vũ khí và hình trong trận.
   - Viền trong trận khoảng 1,5 px màn hình ở 1080p (chấp nhận 1,2–2,0): độ dày viền ảnh gốc = 1,5 × tỉ lệ texel của lớp, khoảng 8 px với lớp cùng mật độ đầu. Đo bằng `tools/measure_outline.py` (đo theo độ sáng, sai với tóc, mũ màu tối: so màu viền bằng mắt hoặc đo theo khoảng cách màu), làm đậm vào trong bằng `tools/thicken_outline.py` (tóc, mũ có mép cắt dưới mũ hoặc lỗ nhỏ: `tools/thicken_edge.py`, chỉ làm đậm mép đã có viền), làm mảnh vào trong bằng `tools/thin_outline.py` (giữ silhouette, cần numpy, scipy). Trước khi trình bản nháp ingame, chạy `godot --headless --path . --script res://tests/art_density.gd`: test chặn lớp đầu khác `scale: 2`, icon khác 192×192, vũ khí lệch mật độ hoặc viền, đầu và mặt model B lệch viền.
   - Lớp đầu Model B (tóc, mũ, kính) crop bằng `tools/align_to_mannequin.py crop --scale 2` và ghi `scale: 2` trong `art/equipment/body/chuan/layers.json`, cùng mật độ với đầu. `scale: 1` làm lớp dày gấp đôi, thu nhỏ mạnh trong trận. Đo bằng `tools/captures/sd11_mb20_do_texel.gd` ([MB-20](../plan/sd-11-model-b-migration.md#mb-20--đồng-bộ-độ-nét-lớp-hình-trong-trận)).
   - `godot --headless --path . --script res://tests/avatar_layers.gd` khi đổi rig, lớp hoặc điểm neo.
   - `godot --headless --path . --script res://tests/avatar_stage.gd` cho đường vẽ avatar ở Túi, Nhân vật, Cửa hàng, Phòng chờ. Món có trong trận (vũ khí, áo, Set) chạy thêm `tests/ui_smoke_battle.gd --fixed-fps 60`. Xem render 960×540 và 640×360 ([chụp trên màn hình ảo](screen-capture.md)). [Bảng chọn test](git-sync.md#chọn-test-theo-thay-đổi)
   - Nén ảnh preview bằng `tools/compress_images.py` trước khi commit. Không nén ảnh trong `art/`.
   - Lưu prompt đã dùng vào `<details>` trong [thiết kế xếp lớp](../design/avatar-layering-and-animation.md), như các prompt trước đó.
   - Cập nhật [tiến độ](../STATUS.md) và [bộ nhớ](../../MEMORY.md). **Hỏi trước khi commit.**

## Quyết định: ghi quy trình thay vì để người dùng tự soạn prompt

- **Bối cảnh.** Làm trang bị cần nhiều quy ước rải rác: điểm neo, thứ tự lớp, vùng cắt tóc, danh mục, chỉ số, phong cách ảnh. Prompt viết lại mỗi lần dễ sót bước, nhất là bước chờ duyệt preview. Ảnh do AI sinh lệch nét nếu mỗi lần mô tả phong cách một khác.
- **Quyết định.** Giữ quy trình ở một nơi trong repo ([trang này](asset-requests.md)), phong cách ở một khối cố định ([khóa phong cách](../skills/skyline-equipment-art/prompts/style-lock.md)) và mẫu prompt riêng cho từng loại món. [AGENTS.md](../../AGENTS.md) dẫn tới trang này. Người dùng chỉ nêu yêu cầu ngắn.
- **Hệ quả.**
  - Đổi quy ước (đo neo, tên tệp, kiểm thử) chỉ sửa ở một chỗ.
  - Mọi món mới đi qua cùng cổng duyệt preview và cùng kiểm thử.
  - Mẫu prompt có thể lỗi thời khi rig hoặc danh mục đổi. Mỗi lần đổi `avatar_rig.gd` hoặc cấu trúc `catalog.json`, cập nhật mẫu liên quan trong cùng commit.
  - Ảnh sinh ra vẫn cần người xem. Quy trình không thay bước duyệt bằng mắt.
  - Dự án chưa có thư mục ADR riêng. Bản ghi này đặt tại đây cho đến khi có quy ước chung cho quyết định kỹ thuật.
