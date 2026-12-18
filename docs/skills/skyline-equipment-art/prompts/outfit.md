# Mẫu: tạo hoặc sửa Áo

Áo ở avatar chibi v2 là **toàn bộ trang phục từ cổ xuống**: áo, quần hoặc váy, giày, cùng đồ cầm theo bộ. Không có ô Quần, ô Giày riêng. Vẽ chính diện trên canvas 1200 × 1800 theo [quy chuẩn thiết kế](../../../design/chibi-v2-quy-chuan.md), dùng [khóa phong cách](style-lock.md#món-avatar-chibi-v2-áo-nón-kính-tóc-mặt-mắt-cánh-set).

Set **không** theo mẫu này: Set là một nhân vật trọn vẹn vẽ riêng, không theo khung mẫu và không đổi theo giới người chơi. Xem [bảng cơ chế từng loại món](../co-che-loai-mon.md) và [thiết kế Set](../../../design/set-idol-va-chien-tuong.md).

## Brief cần có

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Tên và `item_id` | Áo Phi công Rêu, `shirt_moss` | Hỏi |
| Giới vẽ gốc (`designed_for`) | nam | Nam. Món vẫn mặc được ở cả hai giới, chỉ chỉnh bề ngang theo thân |
| Màu chủ đạo, phụ | xanh rêu, viền kem | Hỏi. Tối đa ba mảng màu chính |
| Chi tiết | cầu vai, túi ngực, cổ đứng, huy hiệu cánh vàng | Ít chi tiết, mỗi chi tiết cần nhận ra ≥54 px canvas |
| Dáng và đồ cầm theo bộ | đứng thẳng; ôm mũ bảo hiểm | Đứng thẳng như thân NV0e, không đồ cầm |
| Lấn vùng đầu? | tay giơ cao cạnh mặt | Không. Có thì cần người dùng duyệt riêng món |
| Loại món | `cosmetic` (chỉ ngoại hình) hoặc đồ chỉ số | `cosmetic` |
| Giá bán | 150 | Theo Áo cùng bậc trong `offers` |

## Luật vẽ

Đọc đủ mục 1, 2 và 6 của [quy chuẩn](../../../design/chibi-v2-quy-chuan.md). Tóm tắt:

- Không dời đầu. Đầu, mặt, mắt của NV0e giữ đúng từng pixel.
- Áo nằm gọn trong hộp (20, 716, 1160, 1024). Tay và đồ cầm không vào vùng đầu (310, 175, 580, 551). Chỉ mép cổ áo được chồng lên vùng (542, 716, 116, 38).
- Có đoạn cổ dài ít nhất 18 px khuất sau cằm, để bước xuất hướng A kéo cổ lên mà không hở.
- Dáng tùy ý, nhưng độ dài thật của mỗi đốt tay chân giữ theo bảng 2.2. Đồ dày được phồng ra ngoài bề ngang thân ở bảng 2.3, không bó vào trong.
- Không vẽ phụ kiện gắn ngực, hông hay tay như một ô riêng. Không vẽ Nón, Kính, Tóc vào ảnh Áo.
- Chỉ vẽ chính diện. Bản trận chưa làm: món mới khai báo `avatar_only`, trong trận nhân vật mặc bộ dự phòng tới khi [MB-23](../../../plan/sd-11-mb23-nhan-vat-tran.md) có nhân vật trận mới.

## Cổng A phải trình

Theo [hai cổng duyệt](../../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Thư mục `out/<item_id>/concept/`. Một lần trình có đủ các tờ:

| Tờ | Nội dung |
| --- | --- |
| `so-cu-moi.png` | Chỉ khi sửa món cũ: bản hiện tại (chụp bằng `captures/2026-12-18/a2/chup.gd`) cạnh bản đề xuất, cùng cỡ |
| `ghep-nam.png`, `ghep-nu.png` | Áo chồng 1:1 lên NV0e V3 từng giới, đầu và tóc mặc định giữ nguyên |
| `phoi.png` | Áo phối với tóc dài nữ và nón rộng nhất đang có |
| `hop-va-neo.png` | Mặt nạ alpha ≥128 vẽ đè hộp Áo, vùng đầu, vùng cổ và các khớp ở bảng 2.1, bằng script PIL |
| `thu-nho.png` | Thu về 1/12 (960 × 540) và 1/18 (640 × 360) theo nearest |

Kiểm trước khi trình (ghi số vào `GHI-CHU-CONG-A.md`):

- `python3 tools/fit_check.py <mặt-nạ-nguồn.png> --fit art/equipment/nv1/fit.json --kind ao --item-id <item_id>` báo OK.
- `python3 tools/measure_line_width.py <png>`: mỗi nhóm lệch trung vị ≤2 px so với quy chuẩn mục 3.
- Độ dài đốt chi đo trên ảnh, lệch ≤12 px so với bảng 2.2.
- Lớp đầu trùng V3 theo từng pixel.

Nhãn, thước, tọa độ vẽ đè bằng script, không để AI vẽ chữ số. Ghi prompt vào `out/PROMPTS.md`.

## Prompt tạo ảnh

Đính kèm thân NV0e V3 đúng giới (`than-NV0d-*.png` hoặc `ghep-lai-*.png`) và một Áo đã duyệt làm mẫu nét ([danh sách ở khóa phong cách](style-lock.md#món-avatar-chibi-v2-áo-nón-kính-tóc-mặt-mắt-cánh-set)).

```
<dán khóa phong cách chibi v2>
Vẽ trang phục mới lên thân nhân vật <nam/nữ> ở Image 1, nhìn thẳng chính diện, <dáng>.
Trang phục gồm <áo>, <quần hoặc váy>, <giày>. Màu chủ đạo <màu>, phụ <màu>. Chi tiết: <liệt kê>.
Giữ nguyên đầu, mặt, tóc, cổ phía trên cổ áo và kích thước canvas.
Toàn bộ trang phục nằm trong hộp x 20–1180, y 716–1740. Tay không đưa lên quá cằm.
Cổ áo ôm cổ, phần cổ dưới cằm vẫn liền.
Không nón, không kính, không vũ khí.
```

## Prompt sửa Áo đang có

```
Dùng skill skyline-equipment-art. Sửa Áo "<item_id>" theo quy chuẩn chibi v2.
Vấn đề: <cổ hở, vai thò, lấn vùng đầu, nét mảnh, màu tối ...>.
Chụp bản hiện tại ở Túi và Phòng bằng captures/2026-12-18/a2/chup.gd, tìm nguyên nhân, đề xuất cách sửa rồi chờ duyệt.
```

## Cổng B · Bản nháp ingame

Thư mục `out/<item_id>/ingame/`. Chỉ làm khi cổng A của món đó đã duyệt.

- Lớp PNG nền trong suốt, tên `ao-nam.png`, `ao-nu.png`.
- Xuất qua bước hướng A bằng [`xuat-nv1.py`](../../../../captures/2026-12-17/chibi-v2/out/nv1/cong-b/xuat-nv1.py) hoặc bản chép mở rộng như [`xuat-cong-b.py` của R1](../../../../captures/2026-12-18/chibi-v2-rework/out/r1/xuat-cong-b.py), kèm `layers.json` cùng gốc tọa độ với `art/equipment/nv1/layers.json`.
- `fit_check.py --kind ao_xuat_nam` hoặc `ao_xuat_nu` kèm `--layers` trên lớp đã xuất phải OK ([lệnh ở quy chuẩn 2.4](../../../design/chibi-v2-quy-chuan.md#24-vùng-vẽ-áo-và-vùng-cấm-chốt)). Dán kết quả vào ghi chú.
- Icon Túi và Cửa hàng 192 × 192.
- Ảnh Godot Túi, thẻ Nhân vật, ghế Phòng, Cửa hàng ở 960 × 540 và 640 × 360 trên [màn hình ảo](../../../workflow/screen-capture.md), chạy với `XDG_DATA_HOME="$(mktemp -d)"` để không đổi hồ sơ thật.
- `GHI-CHU-INGAME.md`: số đo, chỗ lệch so với concept, việc cần làm khi tích hợp. Mẫu: [Áo Phi công R1](../../../../captures/2026-12-18/chibi-v2-rework/out/r1/shirt_pilot/ingame/GHI-CHU-INGAME.md).

## Nơi khai báo khi tích hợp

Sau khi cổng B được duyệt:

1. Lớp vào `art/equipment/nv1/` (`<khóa>.png` hoặc `male_<khóa>.png`, `female_<khóa>.png`, icon `<khóa>_icon.png`), bật mipmap trong `.import`, và thêm gốc tọa độ vào `art/equipment/nv1/layers.json`.
2. Món mới: mục trong nhóm `shirt` của `equipment/catalog.json` với `avatar_only: true`, `avatar_layer: "<khóa>"`, `designed_for`. Mẫu: `shirt_nv1_rider`. Thêm `offers` nếu bán.
3. Vẽ lại món cũ còn giữ chỉ số hoặc hình trận Model B: giữ `item_id`, thêm id vào `NV_ART` trong `equipment/nv1_avatar.gd`. Mẫu: `shirt_pilot` (commit A6).
4. Áo lấn vùng đầu đã được duyệt: thêm `item_id` vào `approved` của `art/equipment/nv1/fit.json` và bảng ngoại lệ ở quy chuẩn 2.4.
5. Tăng `catalog_revision`.

## Nghiệm thu

- Mặc, tháo, tải lại hồ sơ ở cả hai giới. Thử với ít nhất một tóc dài và một nón.
- `godot --headless --path . --script res://tests/avatar_stage.gd` đạt. Vào trận thử một ván: nhân vật mặc bộ dự phòng, không lỗi.
- Render 960 × 540 và 640 × 360 ở Túi, Nhân vật, Phòng, Cửa hàng đã xem.
