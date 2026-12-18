# Mẫu: tạo hoặc sửa phụ kiện (mũ, kính, tóc)

Phụ kiện là sprite gắn lên đầu qua các neo như `brow`, `eyes`, `crown`. Khác áo, chúng cần **vùng che** và **thứ tự lớp** đúng. Dùng cùng [khóa phong cách](style-lock.md).

## Brief cần có

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Loại | mũ, kính, tóc | Hỏi |
| Tên và `appearance_id` | Mũ La bàn, `hat_compass` | Hỏi |
| Hình dáng, màu | mũ lưỡi trai, màu xanh, viền kem | Hỏi |
| Mũ: có trùm kín không | trùm kín thì phải ẩn tóc | Không trùm, tóc bị cắt theo vành |
| Chỉ số | `agility: 8` | Một chỉ số, theo mốc phụ kiện cùng loại |

## Cổng A phải trình

Theo [hai cổng duyệt](../../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Một lần trình có đủ các tờ dưới.

| Tờ | Nội dung |
| --- | --- |
| `<id>-dau-ngang.png`, `<id>-dau-thang.png` | Món ghép trên từng ma-nơ-canh chuẩn. Đánh dấu sọ và vành (mũ), cầu kính và tâm tròng (kính), chân tóc, đỉnh và gáy (tóc). |
| `<id>-phoi.png` | Món ghép với 2–3 bộ khác nhau: mũ trên 2 kiểu tóc, kính dưới 1 mũ và 1 tóc, tóc dưới 1 mũ. Thấy rõ phần ở trước hay sau mặt. |
| `<id>-vung-che.png` | Chỉ với mũ: vùng che cùng khung, và phần tóc còn lộ ra |
| `<id>-nho.png` | Nhân vật đủ bộ ở đúng cỡ 960×540 và 640×360; thể hiện phần mặt và mắt có thể bị che theo thiết kế. |

Mốc và nhãn vẽ đè bằng script. Nếu là sửa món cũ, thêm bản hiện tại cạnh bản đề xuất.

## Prompt tạo ảnh phụ kiện cho atlas cũ

```
<dán khóa phong cách>
<Mũ/Kính/Kiểu tóc> cho nhân vật chibi, đặt đúng vị trí đeo trên đầu trống, ba phần tư quay phải.
<mô tả hình dáng và màu>. Chỉ vẽ phụ kiện, không vẽ đầu, mặt hay thân.
Với mũ: thấy rõ vành và lòng mũ. Với kính: thấy cầu kính, hai tròng và gọng. Với tóc: thấy chân tóc, đỉnh và gáy.
```

## Phong cách B: vẽ trên ma-nơ-canh

Đính kèm ma-nơ-canh đúng góc trong `art/equipment/body/chuan/fit/` và chạy riêng từng góc. Thay các chỗ giữ chỗ trong prompt bằng số của góc đó. Bảng gốc, mốc và vùng cắt nằm trong [quy chuẩn tọa độ sprite](../../../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b).

Sau khi có hướng concept, luôn generate **hai ảnh concept riêng: chính diện và ngang quay phải**, mỗi ảnh trên đúng ma-nơ-canh của góc đó. Dùng cùng concept tham chiếu để giữ hình dáng, màu và chi tiết nhất quán. Trình cả hai góc cùng các tờ cổng A trước khi tạo sprite từ concept được duyệt.

| Góc | `<canvas>` | `<coordinates>` trên khung gốc |
| --- | --- | --- |
| Ngang quay phải | `head_side.png`, 1479×1464 px | Cổ (700, 1060), đỉnh sọ y=366, mắt (922, 790), tai (605, 862) |
| Chính diện | `head_front.png`, 1705×1625 px | Tâm đường mắt (852, 895), khung mặt (406, 406, 893, 813) |

```
<dán khóa phong cách>
Edit Image 1 by adding <hair / hat / glasses> to the approved mannequin on <canvas>.
The origin is (0, 0) at the top left. X increases rightward and Y increases downward.
Use <coordinates> as references for position and scale. For hair, follow the skull, hairline
and nape. For a hat, fit the crown and brim contact. For glasses, align the lenses with the eye
line and the side temple with the ear reference. <mô tả hình dáng và màu>.
Preserve the mannequin pixels where visible and the position of the entire head.
The item may cover or reveal features as its design calls for.
Keep a fitted composite and a transparent item layer at the same full size and origin.
For hats, provide the hair occlusion mask on that same canvas.
```

Ở cổng A, dùng ảnh ghép gốc để đối chiếu mốc. Ở cổng B, xuất lớp sprite RGBA và chồng lên đầu tại `(0, 0)`. Chạy `tools/fit_check.py ẢNH --fit art/equipment/body/chuan/fit/fit.json --kind <hair_side|hair_front|hat_side|hat_front|glasses_side|glasses_front>`. Thêm `--over-mannequin` chỉ khi kiểm ảnh ghép. Kiểm mốc và vùng cắt chung trước khi xuất texture. Tạo ảnh xem trước từ cùng sprite và phép ghép của game, rồi xem trên UI và trong trận. Kiểm tra kích thước ảnh chỉ là một phần của kiểm độ khớp.

### Từ concept được duyệt đến sprite và đối chiếu

Thực hiện riêng cho chính diện và ngang, lấy **concept của đúng góc đã duyệt** làm chuẩn; không suy vị trí của góc này từ góc kia.

1. **Đo trước khi tạo sprite.** Ghi kích thước concept, khung ma-nơ-canh, gốc và chiều trục. Trên concept đánh dấu ít nhất hai mốc đầu không bị che (ví dụ tâm mắt, miệng, cằm) và các mốc của món: đỉnh, hai mép, tiếp xúc vành–trán, điểm che tai và điểm thấp nhất. Với kính/tóc, dùng mốc tương ứng ở bảng cổng A. Lưu tọa độ pixel và ảnh đánh dấu trong `captures/`; mốc và nhãn do script vẽ, không để AI tự ghi số.
2. **Map về đầu chuẩn.** Dùng các mốc đầu chung để xác định phép biến đổi từ concept sang canvas ma-nơ-canh của cùng góc, ghi cách đo, tỉ lệ, độ dời và sai số mốc. Nếu không đủ mốc đáng tin hoặc mặt đã bị AI thay đổi khiến căn không đạt, dựng lại concept trên ma-nơ-canh hoặc dùng ảnh ghép có thể căn; không tự đoán tỉ lệ/vị trí. Cùng phép biến đổi áp cho mọi mốc và phần mũ; không kéo giãn riêng để làm vừa mắt. Ghi nhận vùng tai/tóc bị che theo concept.
3. **Tạo sprite theo bản đồ đã đo.** Từ đúng concept đó tạo hoặc tách lớp RGBA cùng canvas, gốc và tỉ lệ với đầu chuẩn. Giữ đúng hình dáng, mốc và che/lộ đã duyệt; mũ gồm cả phần che tai nếu concept yêu cầu. Nếu công cụ sinh ảnh đổi khung, vẽ lại chi tiết hoặc dời món, phải căn và kiểm so với mốc đã đo; sai thì sửa hoặc dựng lại, không xem việc đúng kích thước canvas là đủ.
4. **Ghép lại và nghiệm thu.** Chồng sprite lên ma-nơ-canh tại `(0, 0)` bằng đúng phép đặt trong game. Trình concept đã duyệt và ảnh ghép sprite cạnh nhau ở cùng góc, cùng mốc đầu và cùng tỉ lệ, kèm ảnh chồng hoặc sai lệch và crop chỗ tiếp xúc/vùng che. So đỉnh, mép, vành–trán, tai, tóc, đường viền và các mốc khác đã đo; báo chênh lệch, phương pháp và chỗ chưa khớp. `fit_check` chỉ kiểm khung/vùng phủ, không thay đối chiếu hình. Chưa khớp thì tiếp tục sửa, chưa coi là đạt hoặc trình như bản ingame hoàn chỉnh.
5. **Render cổng B.** Khi ảnh ghép khớp concept, dùng chính sprite và phép ghép đó dựng thử Godot 960×540 và 640×360, với bộ phối và tư thế đại diện. Trình ảnh so sánh cùng render, nêu sai lệch còn lại và chờ duyệt cổng B trước khi tích hợp.

Với mũ model B cần che tai ở góc ngang, đối chiếu viền lông với concept trước. Nếu hình tai của đầu chuẩn còn lộ, có thể dùng `AvatarRig.show_side_ear = false` để ẩn nét tai ở lớp đầu thay vì kéo sprite mũ lấn vào má. Kiểm cả hai hướng, các biểu cảm và cỡ chơi vì tùy chọn này áp dụng cho mọi khung mặt ngang.

## Điểm cần đo khi tích hợp (atlas hiện tại)

Lấy mốc trên bản ghép đã duyệt theo [skill](../SKILL.md#đặt-món-theo-mẫu-thiết-kế): mũ lấy điểm tiếp xúc với sọ và đường vành, kính lấy cầu kính cùng tâm hai tròng, tóc lấy đường chân tóc, đỉnh sọ và gáy. Chốt phần ở trước hay sau mặt và vùng cắt tóc qua các bộ phối đại diện. Mũ trùm kín cần ẩn hẳn tóc: `hides` mới nằm trong [đề xuất thiết kế](../../../design/avatar-layering-and-animation.md), chưa có trong danh mục. Làm cách nào thì hỏi người dùng và ghi quyết định trước.

## Nơi khai báo khi tích hợp

Lớp model B mới dùng gốc và phép đặt chung của đầu. Các bước về sheet và neo riêng dưới đây mô tả đường atlas cũ.

1. Ảnh vào sheet tương ứng trong `art/equipment/` (`hat.png`, `glasses.png`, `hair.png`).
2. Mục `art` trong `equipment/catalog.json`: `region`, `anchor`, `scale`, các đa giác cắt.
3. Món `stat_gear` (mũ) hoặc `cosmetic` (kính, tóc) trong nhóm tương ứng, cùng `offers` nếu bán.
4. Tăng `catalog_revision`.

## Nghiệm thu

- Thử trên bộ đang lỗi và ít nhất một bộ có kiểu tóc hoặc mũ khác, cả hai hướng.
- Không xuyên lớp ngoài ý đồ, không hở viền alpha; vùng che khớp thiết kế được duyệt.
- `tests/avatar_layers.gd` và `tests/avatar_stage.gd` đạt (món có trong trận: thêm `tests/ui_smoke_battle.gd --fixed-fps 60`), render 960×540 và 640×360 đã xem.
