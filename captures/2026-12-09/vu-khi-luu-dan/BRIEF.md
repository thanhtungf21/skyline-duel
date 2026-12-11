# SD-11 · Rework Lựu Đạn thành thần công

Chỉ đạo cập nhật ngày 2026-12-09. Trong Túi, ảnh trang bị là thần công nghiêng 45°, miệng nòng hướng lên góc phải. Trong trận, nhân vật dùng thần công ở cả hai chế độ. Bắn thường phóng một quả bom. Pow phóng một quả ngư lôi.

## Điểm dừng

1. **A1 · Chọn dáng**. Trình icon và dáng cầm rồi dừng chờ chọn.
2. **A2 · Cơ chế**. Chỉ dựng sau khi duyệt A1. Trình và dừng chờ duyệt.
3. **B · Nháp ingame**. Dựng Godot sau khi duyệt A2, kiểm ở 960 × 540, 640 × 360 và cả hai hướng trên màn hình ảo. Dừng chờ duyệt trước khi tích hợp.

Mọi kết quả lưu trong `out/`. Trong thời gian duyệt, dữ liệu trang bị, hình dùng trong game và code trận vẫn thuộc phiên bản hiện hành.

## Món và phạm vi

| Mục | Bình thường | Pow |
| --- | --- | --- |
| `item_id` | `weapon_grenade` | Cùng món |
| Ảnh Túi | Thần công đen than, thân xám gang, vành thép sáng, xoay 45° | Dùng chung icon |
| Trong trận | Vác và bắn thần công, góc ngang chỉ hiện tay gần | Cùng thân súng và dáng cầm |
| Đạn | Bom tròn màu xám | Ngư lôi xám thân thuôn, mũi tù và có cánh đuôi |
| Số liệu | Góc 45–78°, sát thương 220, hố 47, 1 viên, xuyên 0, bán kính sát thương 82 | Cùng bảng, hệ số Pow ×1,24 |

Nguồn số liệu là `equipment/catalog.json` và `battle/match_rules.gd`. Giữ góc, lực, gió và quỹ đạo. Thân đen xám, nòng ngắn rộng cần tách rõ với ống pháo hoa đỏ `weapon_cannon` ở 48 px.

## A1

[Tờ concept đen xám](out/a1-than-cong-den/grenade-than-cong-den.png) gồm icon, dáng cầm góc ngang, hai loại đạn và ba ô thu nhỏ. [Khung 640 × 360](out/a1-than-cong-den/grenade-than-cong-den-640.png) đặt hai phát trên Bến Mây. Mẫu lấy thân nòng bo tròn và vành nòng dày từ [ảnh tham chiếu người dùng gửi](../../../tham-chieu/sd-11/03-than-cong-co-dien.png).

## A2

[Bộ bốn tờ cơ chế](out/a2-than-cong-den/DUYET.md) đã duyệt.

- Vẽ nhịp nghỉ → nâng súng → giữ lực → bắn → giật → hạ súng. Đặt phát bom và ngư lôi Pow cạnh nhau tại nhịp nhả, ghi thời lượng mỗi nhịp.
- Chốt chỗ đeo và đường rút thần công. Rà khớp tay gần và độ lệch miệng nòng so với vị trí phóng trong luật trước khi dựng B.
- Dựng bom ở các biến thể thường, +ST, +1/+2, ×3. Ngư lôi bám hướng bay khi Pow. Có hàng giảm chuyển động và hai chuỗi nổ, hố trên sân thật.
- Tất cả nhãn, thước, tọa độ và vòng bán kính do script vẽ. Concept dùng tài nguyên nội bộ và nét vẽ riêng cho Skyline Duel.
