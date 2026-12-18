# Phiếu nghiệm thu nhân vật trong trận

## Kích thước và độ nét

| Mục | Chuẩn đối chiếu | Bằng chứng cần ghi |
| --- | --- | --- |
| Hình bóng thân B | Dùng `body_ground_0/1/2` và thân cầm của nhánh đích. Giữ điểm cổ, vai, chân và tỷ lệ đầu. Đường viền alpha thân lệch tối đa **2 px trên canvas fit**, đo riêng từng dáng và tách phụ kiện khỏi phép đo. | Ảnh chồng thân, viền so sánh, sai lệch lớn nhất và vị trí. |
| Khung đầu B | Khung nguồn ngang 1479×1464, chính diện 1705×1625 khi có trong brief. Ngang dùng cổ dưới hàm (700, 1060), mắt (922, 790) và tai (605, 862). Dùng quy cách cắt, gốc và `scale` đang áp dụng trên nhánh đích. | Kích thước nguồn, gốc cắt, kiểm tóc dưới mũ, kính, biểu cảm và viền alpha. |
| Cỡ trong trận | Giữ ma-nơ-canh cùng cỡ trong các khung so sánh. **H** là chiều cao sọ đến cằm. Ghi rõ số đo theo pixel canvas fit, đơn vị trận hoặc pixel render, kèm kích thước viewport. | Toàn cảnh ở **960×540** và **640×360**. Crop phóng to có nhãn tỷ lệ. |
| Độ nét | Theo MB-20, nét viền mục tiêu khoảng **1,5 px màn hình ở 1080p**. Quy ra texel theo mật độ của lớp. Bật mipmap cho PNG tích hợp theo chuẩn import. | So đầu, thân, tay và phụ kiện trên nền sáng lẫn tối. Rà viền màu lạ, quầng và nét quá dày. |
| Biến thể hóa thân | So kích thước, điểm đặt và hình hiển thị với phạm vi được duyệt. Với Set đầu tiên, mốc thiết kế từng đề xuất là cao tối đa 1,25 lần chibi nằm. Nếu dùng mốc này trong brief, ghi rõ cách đo và chờ duyệt cùng concept. | Kích thước và chênh lệch so với bộ đối chứng, ảnh vùng trúng chồng lên hình nếu hình bóng đổi lớn. |

Nguồn số đo và ngưỡng kỹ thuật. [Thân chuẩn](../../../design/body-size-chuan.md#avatar-co-giãn-trong-trận-cố-định-chốt-2026-12-11) · [Tọa độ đầu](../../../design/body-size-chuan.md#hợp-đồng-tọa-độ-sprite-tóc-model-b) · [Độ nét MB-20](../../../plan/sd-11-model-b-migration.md#mb-20--đồng-bộ-độ-nét-lớp-hình-trong-trận)

## Thiết kế, lớp hình và ma trận chụp

| Kiểm | Ca đối chiếu | Dấu hiệu đạt |
| --- | --- | --- |
| Nhận diện và phối lớp | Bộ mặc đủ, phụ kiện lớn bật và tắt nếu slot hỗ trợ, tháo Set về đồ cũ. Nếu Set dùng chung thân cho hai giới, xem đầu của cả hai. | Chủ đề và chi tiết nhận diện đọc được ở 640. Đường chân tóc, vành mũ, kính, cổ áo và tay áo nối đúng. Vùng mặt che theo concept và có ghi chú. Set thay hình che đủ đồ bên dưới. |
| Thân và mặt đỡ | Chờ, hai khung bò, đổi hướng, trúng và gục theo phạm vi bộ. Có sàn ngang và dốc đối xứng, ví dụ hai ghế Cầu Vồng. | Cổ, vai và điểm tì theo ma-nơ-canh. Cánh, vạt áo, đuôi kiểm xuyên lớp và xuyên sàn. Ghi riêng lỗi đã xuất hiện ở bộ đối chứng. |
| Đeo và cầm | Đeo → rút → ngắm/lấy đà → nhả → thu. Chọn một vũ khí cho mỗi cơ chế bị ảnh hưởng, đủ hai hướng. Rà mọi vũ khí bị thay điểm đặt. Hóa thân mới kiểm toàn bộ danh sách vũ khí được cam kết trong brief. | Mốc lưng và mốc cầm bám hình. Kiểm cả Thường và Pow khi đổi ảnh cầm hoặc hiệu ứng. Đo vật cầm so mặt sàn, mốc nhả so nắm/đầu nòng, phần giao mặt và thứ tự lớp. |
| Dải tay MB-19, MB-21 | Lấy `hold.hand.action` và `hand_layer.json` trên nhánh đích. Rà nhịp ném hoặc bắn theo thân. Nếu thân đã có dải quỳ, kiểm cả nằm → nửa → quỳ và chiều thu. Thân chưa có dáng quỳ dùng dải nằm. | Tay xa, thân, vật cầm, tay gần và lớp ngón nếu frame khai báo ghép đúng. Nắm chạm vật cầm. Đầu theo gốc cổ và thứ tự lớp đã duyệt. Dải bắn dùng dáng hiện hành. |
| HUD và nền | Hai hướng và hai cỡ, ở dáng cao nhất, với mũ và vật cầm tiêu biểu. | Đo khoảng hở mũ tới thanh HP, huy hiệu và thước ngắm. Kiểm vùng nhìn thấy ngoài đường viền trên nền sáng/tối. |

Các mức phủ mặt, tai và gáy hỗ trợ duyệt thiết kế. Dùng `FAIL` kỹ thuật của `fit_check` và điều kiện trong cấu hình tương ứng để xử lý sai kích thước, cắt hình hoặc sai vùng bắt buộc. Với lớp tay dùng bộ guide MB-19, áp dụng tiêu chí phủ nắm và tay áo của hợp đồng đó. [Hợp đồng MB-19](../../../design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19)

## Kiểm mặt đỡ và mốc phóng

Áp dụng phép đo chi tiết khi đổi thân, dáng, điểm tiếp đất hoặc `GROUND_SINK`. Trên sàn phẳng và dốc thật ở hai ghế, so đáy thân nhìn thấy với **mép đất đang render** tại cùng X. Có thể dùng mặt nạ alpha 50% như MB-21. Ghi khe hở theo đơn vị trận, quy ước số dương là hở, số âm là chìm. Báo điểm chìm sâu nhất và khe trung vị hoặc phần đáy còn hở rõ. Ghi riêng mũi giày cong có chủ ý. Chụp bóng và kiểm ca bay/rơi nếu thay độ lún. Mức lún lấy từ nhánh đích. Số thử hoặc mức đề xuất ghi cùng ảnh để duyệt.

Khi đổi mốc phóng hoặc phép đặt thân trên dốc, đối chiếu tâm đạn lúc sinh với mốc nhả của tay hoặc miệng nòng đã duyệt. Ghi cặp ghế, góc dốc và khoảng lệch. Trên nhánh áp dụng MB-21, kiểm thứ tự cộng độ lún vào Y trong loadout, lật X theo hướng, rồi xoay vectơ theo dốc. Đối chiếu bóng và vùng trúng với mốc đứng theo luật. [Luật điểm phóng](../../../rules/ballistics.md#điểm-phóng)

## Kiểm thử và bằng chứng

- Kiểm `tools/fit_check.py` trên **từng lớp bị đổi** với `--kind` thích hợp và lưu preview. Lệnh `--self-test` chỉ xác minh công cụ.
- Chạy `godot --headless --path . --script res://tests/avatar_layers.gd` khi tích hợp hình và lớp avatar. Chạy `body_fit.gd` khi thay thân, khung hoặc mốc. Chạy `art_import.gd` và `art_density.gd` khi thêm hoặc thay ảnh import. Chạy `ui_smoke_battle.gd` khi đổi hiển thị trong trận, `avatar_stage.gd` khi đổi nhân vật ở Túi, Nhân vật, Cửa hàng, Phòng chờ.
- Ghi ca không áp dụng và lý do. Ảnh làm việc ở `captures/`. Đưa ảnh cần giữ vào kho theo quy trình đăng ký. [Quản lý ảnh](../../../workflow/screenshots.md)

## Mẫu báo cáo gửi duyệt

```markdown
# SD-11 · <Set> · Cổng <A/B> · <phiên bản>

- Nhánh đích và mẫu đối chứng
- Thân sử dụng và phần được phép đổi
- Các lớp giao, giới/hướng và vũ khí trong phạm vi
- Hình bóng, màu chủ đạo, dấu hiệu nhận diện và phần che có chủ ý
- Ảnh đối chiếu, ảnh Godot 960×540 và 640×360, crop có nhãn
- Lệch concept/chỗ cần chốt và kết quả test
- Phiên bản trình duyệt và thao tác chờ duyệt

| Mục | Ca kiểm | Chuẩn | Đo được | Đạt / Trượt / Chưa kiểm | Ảnh hoặc log |
| --- | --- | --- | --- | --- | --- |
| Hình bóng thân | Nằm chờ, quay phải | ≤ 2 px canvas fit | … | … | … |
| Mũ và HP | Dáng cao nhất, P1/P2 | Có khoảng hở | … | … | … |
| Nắm và vũ khí | Lấy đà, Thường/Pow | Tay chạm vật cầm | … | … | … |
| Đáy thân và mặt đỡ | Sàn phẳng và dốc, P1/P2 | Ngưỡng theo brief | Khe trung vị / chìm sâu nhất | … | … |
| Mốc sinh đạn | Nhả, P1/P2 trên dốc | Mốc nhả hoặc miệng nòng đã duyệt | Sai lệch và góc dốc | … | … |
```
