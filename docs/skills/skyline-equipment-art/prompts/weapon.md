# Mẫu: tạo hoặc sửa vũ khí

Vũ khí có hai phần tách bạch: **ảnh** (art) và **số liệu chiến đấu** (combat, chỉ số, bán kính hố). Ảnh là việc của skill này. Số liệu là gameplay, phải theo [bốn thuộc tính vũ khí](../../../plan/sd-11-equipment.md#bốn-thuộc-tính-vũ-khí-theo-gunny-wow) và [công thức sát thương](../../../plan/sd-11-equipment.md#công-thức-sát-thương-cường-hóa-theo-gunny-pc). **Không tự đặt số mới ngoài ngân sách đã duyệt.**

## Brief cần có

| Mục | Ví dụ | Mặc định nếu thiếu |
| --- | --- | --- |
| Tên và `item_id` | Pháo Mây, `cloud_cannon` | Hỏi |
| Vai trò | chuẩn, sát thương tập trung, khoét hố rộng | Hỏi, không đoán |
| Hình dáng | nòng dài, ống phóng, trượng, thiết bị | Hỏi |
| Màu chủ đạo | cyan, vàng | Hỏi |
| Cách đeo khi nghỉ | sau lưng, bên hông, ống đạn | Theo `style` của vũ khí gần nhất ở `ITEMS` trong `equipment/battle_weapon_art.gd` |
| Số liệu | `attributes`, và `combat` (góc, sát thương, `crater`, `pow`) | Từ ngân sách bốn thuộc tính và vũ khí cùng vai trò, ghi rõ nguồn từng số |

## Cổng A phải trình

Theo [hai cổng duyệt](../../../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau). Vũ khí là cả hình lẫn cơ chế, nên concept phải có cả đạn và Pow. Một lần trình có đủ bốn tờ và phần chữ.

| Tờ | Nội dung |
| --- | --- |
| `<id>-vu-khi.png` | Vũ khí đứng riêng, khi cầm (`body_hold`) và khi đeo lưng trên ma-nơ-canh chuẩn. Đánh dấu điểm nắm, điểm phát, điểm đeo, thước chiều dài theo H (súng ≤ 2H, vật ném ≤ 0,8H). Một ô thu nhỏ 640×360. |
| `<id>-dan.png` | Các biến thể đạn: thường, khi +ST, khi nhiều viên (+1/+2/×3), Pow. Mỗi biến thể có vệt bay và chiều xoay. Hàng thu nhỏ 640×360 (đầu đạn tối thiểu ~8 px, có viền) và hàng giảm chuyển động. |
| `<id>-no-ho.png` | Chớp → mảnh → bụi → hố trên nền sân thật. Vòng bán kính hố và vòng bán kính sát thương đúng tỉ lệ. Có người đứng cạnh hố để thấy luật rơi. Hố thường và hố Pow. |
| `<id>-pow.png` | Từng khung: rút → giữ lực → nhả → bay → chạm → hố. Đạn thường đặt cạnh Pow ở khung nhả. |

Phần chữ: kiểu động tác (nâng súng hay ném) và nhịp (giây), bảng số `combat` trước/sau kèm nguồn, Pow (số viên, hệ số, góc xòe), câu hỏi còn mở. Nhãn, thước, vòng bán kính vẽ đè bằng script. Mẫu đầy đủ: mục 3 và 5 của `captures/2026-12-04/vu-khi-gunny41/BRIEF-VU-KHI.md`.

## Prompt tạo ảnh

```
<dán khóa phong cách>
Vũ khí <hình dáng> cho game bắn tọa độ, đặt nằm ngang, đầu nòng hướng sang phải.
Màu chủ đạo <màu>, chi tiết kim loại <màu>. Đọc rõ hình dáng ở kích thước 20 px.
Không có tay, không có nhân vật.
```

Sau khi có ảnh, ghi kích thước canvas và tọa độ pixel từ góc trên trái của điểm nắm, điểm phát và điểm dùng để ghép khi đeo lưng. Giữ các mốc đi cùng ảnh khi cắt hoặc đổi cỡ. Dùng lớp vũ khí đó để ghép các tư thế trên ma-nơ-canh và làm ảnh xem trước. Vũ khí có phép đặt riêng cho tư thế cầm và đeo, dùng mốc của từng tư thế thay vì khung chung của phụ kiện đầu.

## Prompt sửa vũ khí

```
Dùng skill skyline-equipment-art. Sửa vũ khí "<item_id>".
Vấn đề: <lệch miệng nòng, che mặt, đạn không ra đúng chỗ, đeo sai vị trí khi bò ...>.
Chụp bản render hiện tại ở tư thế đứng, ngắm, bắn và bò, tìm nguyên nhân rồi đề xuất cách sửa.
```

## Nơi khai báo khi tích hợp

1. Ảnh vào `art/equipment/arsenal/<id>.png`.
2. `ITEMS` trong `equipment/battle_weapon_art.gd`: `style`, `size`, `color`.
3. Món `kind: "weapon"` trong nhóm `weapon` của `equipment/catalog.json`. Sao một vũ khí gần vai trò nhất làm khuôn rồi đổi:
   - `item_id`, `weapon_id`, `appearance_id` (dạng `weapon_<id>`), `name`, `description`.
   - `attributes` (`attack`, `defence`, `agility`, `luck`) theo ngân sách bốn thuộc tính.
   - `combat`: `id`, `angles`, `damage`, `crater`, `pow`, `shots`, `pierce`.
   - Cách đeo: `mount` (`pack`, `pouch`, `long`…), `tilt`, `carry_size`.
4. Miệng nòng và tay nắm theo [quy tắc vai áo và vũ khí](../../../design/avatar-layering-and-animation.md#quy-tắc-vai-áo-và-vũ-khí). Đạn bắn ra từ miệng nòng đã duyệt.
5. Chỉnh điểm đeo, đường rút, tay cầm và tay đỡ trong trận bằng [công cụ kéo thả](../../../workflow/weapon-fit-editor.md); kết quả lưu ở `equipment/weapon_fit.json`. Không đoán số rồi chụp lại.
6. Tăng `catalog_revision`.

## Nghiệm thu

- `tests/ui_smoke.gd --fixed-fps 60` đạt, trong đó kiểm tra chỉ số mọi vũ khí.
- Chạy `tests/match_rules_items.gd` khi đổi `combat` hoặc bán kính hố.
- Xem ngắm, bắn, bò và hai hướng ở 960×540 và 640×360. Mức che mặt theo thiết kế phù hợp ma-nơ-canh; đạn ra đúng miệng nòng.
