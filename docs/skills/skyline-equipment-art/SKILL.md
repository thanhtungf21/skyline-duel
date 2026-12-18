---
name: skyline-equipment-art
description: Thiết kế, duyệt preview và tích hợp sprite trang phục, phụ kiện và vũ khí nhìn thấy trên nhân vật Skyline Duel. Dùng khi tạo hoặc thay sprite, kiểm tra lệch vị trí, sửa điểm neo, vùng che hay thứ tự lớp trong preview và trận.
---

# Trang phục và trang bị Skyline Duel

Áp dụng tại repo có `project.godot` và `equipment/catalog.json`. Game có hai đường vẽ nhân vật:

- **Avatar ngoài trận** (Túi, thẻ Nhân vật, Cửa hàng, ghế Phòng) vẽ bằng chibi v2 trong `equipment/nv1_avatar.gd`. Mọi món ngoại hình mới (Áo, Nón, Kính, Tóc, Mặt, Mắt, Cánh, Set) vẽ theo [quy chuẩn thiết kế avatar chibi v2](../../design/chibi-v2-quy-chuan.md).
- **Nhân vật trong trận** vẫn dùng rig Model B (`equipment/avatar_rig.gd`, [khung xương và luật gắn](../../design/avatar-layering-and-animation.md#11-khung-xương-và-luật-gắn-phụ-kiện), [body size chuẩn](../../design/body-size-chuan.md)) cho tới khi [MB-23](../../plan/sd-11-mb23-nhan-vat-tran.md) thay bằng nhân vật trận mới. Món avatar mới không có hình trận; trong trận nhân vật mặc bộ dự phòng. Vũ khí và sửa hình trong trận vẫn theo đường này.

Khi làm hoặc rà cả nhân vật mặc trang phục trong trận, dùng thêm [skill thiết kế nhân vật trong trận](../skyline-ingame-character/SKILL.md) để lập ma trận tư thế và phiếu nghiệm thu.

## Cơ chế từng loại món (đọc trước tiên)

Trước khi viết brief, prompt hay rà món, tra [bảng cơ chế từng loại món](co-che-loai-mon.md): avatar vẽ gì, có theo khung mẫu không, có đổi theo giới không, trong trận dùng bản nào, cổng A phải có gì và không làm gì. Chép dòng của loại món vào brief. Luật lấy từ tài liệu thiết kế, không lấy từ cách code đang vẽ.

## Yêu cầu ngắn của người dùng

Khi người dùng chỉ nói "tạo áo …", "sửa vũ khí …" hay "thêm mũ …", làm theo [quy trình yêu cầu](../../workflow/asset-requests.md). Chọn mẫu prompt theo loại món: [Áo và Set](prompts/outfit.md), [vũ khí](prompts/weapon.md) (giao agent khác thì [brief vũ khí](prompts/weapon-brief.md)), [lớp tay đè](prompts/hand-layer-brief.md) cho tay ném và bắn của một bộ, [Tóc, Nón, Kính](prompts/accessory.md), và luôn dán [khóa phong cách](prompts/style-lock.md) đúng loại món vào prompt tạo ảnh.

## Tay cầm vũ khí chibi

Vẽ tay cầm thành một nắm tròn hoặc bầu nhẹ, một mảng có viền. Bỏ vạch ngón và lớp ngón rời. Gắn nắm vào cổ tay áo, chồng nhẹ lên báng hoặc đầu vật ném. Cho tay khuất tự nhiên sau vật lớn. Duyệt hình bóng và tiếp xúc ở cả hai hướng, tại 960×540 và 640×360. Đặt điểm phóng theo đặc tả từng món. [Luật hiển thị](../../rules/architecture.md#tay-cầm-vũ-khí-của-nhân-vật-chibi) · [Mẫu prompt vũ khí](prompts/weapon.md#quy-tắc-tay-cầm-súng-ở-góc-ngang-2d)

## Duyệt preview

Mọi món đi qua [hai cổng duyệt](../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau): concept được duyệt rồi mới dựng bản nháp ingame, bản nháp được duyệt rồi mới tích hợp.

1. Mở concept đã duyệt, đầu/thân gốc và render Godot hiện tại nếu có. Chọn cùng nhân vật, bộ phối, hướng nhìn và tư thế để so sánh. Nếu chỉ được yêu cầu review, dùng ảnh và dữ liệu để xác định nguyên nhân.
2. Với mẫu mới hoặc thay đổi hình dáng, tỉ lệ, vị trí đeo hay lớp che, dựng thử tách khỏi dữ liệu và scene đang dùng. Trình ảnh cạnh nhau gồm concept, bản hiện tại nếu có và bản đề xuất. Cho xem cả crop đủ lớn để đọc điểm tiếp xúc và khung Godot ở kích thước chơi. Ghi những lệch chuẩn có chủ ý và món phối kiểm tra. Dùng [Xvfb](../../workflow/screen-capture.md) để chụp ảnh.
3. Chờ người dùng duyệt preview tương ứng trước khi cập nhật atlas, danh mục hoặc rig đang dùng cho thay đổi hình ảnh đó. Khi preview đã được duyệt, tích hợp đúng phương án đã chọn. Nếu người dùng đã giao triển khai từ mẫu đã duyệt, dùng mẫu đó làm chuẩn.

## Đặt món theo mẫu thiết kế

### Avatar chibi v2

Món vẽ chồng 1:1 lên nhân vật mặc định NV0e V3 trên canvas 1200 × 1800, ở tọa độ nguồn. Không có neo hay `anchor` riêng cho từng món: mọi món dùng chung gốc của canvas, bước xuất áp [hướng A](../../design/chibi-v2-quy-chuan.md#6-ghép-đầu-vào-áo) rồi cắt theo hộp bao và ghi gốc vào `art/equipment/nv1/layers.json`.

- Hộp ô, vùng cấm, neo đầu, mức che và thứ tự lớp: [quy chuẩn mục 2.4 và 5](../../design/chibi-v2-quy-chuan.md#24-vùng-vẽ-áo-và-vùng-cấm-chốt).
- Bảng kiểm trước mỗi cổng: [quy chuẩn mục 7](../../design/chibi-v2-quy-chuan.md#7-kiểm-trước-khi-trình). Áo chạy `tools/fit_check.py --fit art/equipment/nv1/fit.json`.
- Mẫu đã làm trọn hai cổng: [Áo Phi công R1](../../../captures/2026-12-18/chibi-v2-rework/out/r1/shirt_pilot/ingame/GHI-CHU-INGAME.md), [lô Tóc, Nón, Kính R2](../../../captures/2026-12-18/chibi-v2-rework/out/r2/GHI-CHU-CONG-B.md).

### Trận Model B (vũ khí, món cũ trong trận)

Áp dụng cho atlas và rig trận hiện tại, tới khi MB-23 thay. Món vẽ chồng lên ma-nơ-canh của ô theo [quy chuẩn tọa độ sprite](../../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b). Chạy `tools/fit_check.py` và xem bản ghép bằng sprite ở đúng vị trí.

- Dùng một bản ghép có đầu/thân gốc theo góc ba phần tư quay phải. Đánh dấu trên bản ghép các mốc đủ để phân biệt vị trí, tỷ lệ và hướng. Với mũ, lấy điểm tiếp xúc với sọ hoặc tóc và đường vành. Với kính, lấy cầu kính, hai tâm tròng và chỗ gọng đi qua tai. Với tóc, lấy đường chân tóc, đỉnh sọ và gáy. Với áo, lấy cổ, vai và khớp tay. Với vũ khí, lấy miệng nòng và tay nắm.
- Dùng neo ô như `brow`, `eyes`, `crown` để truyền chuyển động. Căn món theo vị trí tương đối trong bản ghép đã duyệt. Mũ đặt cao phải giữ khoảng hở hoặc vị trí tiếp xúc đã duyệt. Kính đeo thấp phải giữ độ chênh giữa hai tròng và hai mắt trong concept. Giữ độ lệch có chủ ý khi lật hướng hoặc đổi tư thế.
- Đo `anchor` trên atlas từ mốc tương ứng với neo đích ở **bản ghép đã duyệt**. Khi dùng một neo đích chung, điểm quy chiếu này có thể nằm trong vùng trong suốt hoặc ngoài phần ảnh thấy được. Với tỉ lệ `scale`, góc trên trái vùng atlas `region.position` và góc trên trái muốn đặt trong rig `origin`, công thức hiện tại cho `anchor = region.position + (target - origin) / scale`. Trục Y dương hướng xuống. Đối chiếu lại hình ở tỷ lệ thật trước khi chốt.
- Nếu vị trí đeo và điểm xoay khi chuyển động cần hai mốc khác nhau, ghi rõ cả hai trong preview. Nếu dữ liệu hiện tại thiếu cách biểu diễn, đề xuất độ lệch hoặc điểm xoay riêng cho đúng mẫu trong không gian xương. Kiểm tra các mẫu cũ trước khi thay quy tắc của cả ô.
- Chốt phần nào ở trước/sau mặt, tóc và thân cùng lỗ mặt, gọng, lòng mũ và vùng cắt tóc qua các bộ phối đại diện. Lưu các đa giác cắt và điểm phụ theo pixel atlas. Vùng cắt tóc đi theo đúng phép biến đổi của mũ, lớp tóc sau đi theo điểm buộc khi có đuôi. Khi tạo bitmap mới, dùng hình đã duyệt làm tham chiếu và ghi nguồn hoặc prompt cạnh tài liệu thiết kế.
- Với Áo, đối chiếu cả hai vai trên sprite gốc và bản ghép khi ẩn vũ khí. Xuất vũ khí thành lớp riêng và giữ nguyên viền vai theo mẫu đã duyệt. [Quy tắc vai áo và vũ khí](../../design/avatar-layering-and-animation.md#quy-tắc-vai-áo-và-vũ-khí)

## Nghiệm thu trong Godot

- Avatar: mặc, tháo, tải lại hồ sơ ở cả hai giới, xem Túi, Nhân vật, Phòng, Cửa hàng ở 960×540 và 640×360. Chạy `tests/avatar_stage.gd`.
- Trận Model B: dùng cùng bộ đồ trên preview và trong trận. So với concept ở tư thế đứng trước, rồi xem ngắm, bắn hoặc trúng đòn, chuyển động của món và cả hai hướng. Với phần đầu, thử ít nhất bộ đang bị lỗi và một bộ tiêu biểu có kiểu tóc hoặc mũ khác. Kiểm tra vùng tiếp xúc, xuyên lớp, viền alpha và độ đọc ở kích thước chơi.
- Chạy `godot --headless --path . --script res://tests/avatar_layers.gd` khi đổi rig, lớp hoặc điểm neo. Nếu thêm kiểm thử độ khớp, lấy mốc hoặc độ chênh kỳ vọng từ ảnh đã duyệt độc lập với `anchor` đang kiểm tra. Ảnh dựng ở tư thế hoặc tỷ lệ khác cần có cùng mốc để đối chiếu.
- Với đổi preview, chạy `godot --headless --path . --script res://tests/avatar_stage.gd`; với phần hiển thị trận, chạy `tests/ui_smoke_battle.gd`. Kiểm tra bản render 960×540, 640×360. Dùng `tools/capture-avatar-sheet.sh` khi cần duyệt nhiều món hoặc tư thế cùng lúc. Giữ ID trang bị, hồ sơ, va chạm và điểm phóng đạn theo phạm vi đã duyệt.
