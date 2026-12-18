# R1 cổng A · Áo Phi công · Rà soát của Claude (2026-12-18)

Đối chiếu [brief](../../../../BRIEF.md) mục 3 (R1), 4 (cổng A) và [quy chuẩn chibi v2](../../../../../../../docs/design/chibi-v2-quy-chuan.md).

## Đạt

| Mục | Kết quả |
| --- | --- |
| Đủ tờ cổng A | `so-cu-moi`, `ghep-nam`, `ghep-nu`, `phoi`, `hop-va-neo`, `thu-nho` |
| Hộp Áo (20, 716, 1160, 1024) | Nam (337, 716, 526, 845), nữ (350, 716, 500, 845): nằm trong hộp, chạm đế y1560 |
| Vùng đầu | 0 px alpha ≥128 ngoài hộp cổ. Cổ lông không thò lên vai như bản A2 |
| Đoạn cổ khuất sau cằm | 36 px (yêu cầu ≥18) |
| Nét (mục 3: viền ngoài 7–11, nét trong 4–7) | Viền thân 9, chân 8, nét trong 7: trong chuẩn, nét trong ở mức trên |
| Màu | Mòng két, nâu, kem, điểm nhấn vàng đồng: tối đa ba màu chính |
| Giới | Nữ vai hẹp, khuỷu sát thân hơn, theo NV0e |
| Phối tóc dài nữ và Mào Tù Trưởng | Tóc nằm trên vai áo, không hở cổ |
| Thu nhỏ 640 | Cổ lông, khóa thắt lưng, bốt còn đọc được |

## Cần sửa ở cổng B (không chặn cổng A)

1. **Mép nối cổ ở y≈716–735, nhất là bản nữ.** Phóng to tờ ghép thấy hai đốm trắng nhỏ ở đỉnh hai bên cổ (khoảng x554 và x646, y717). Có thêm hai mảnh hồng nhỏ ở chỗ mép cổ gặp cổ lông (khoảng x547–553 và x647–653, y728–735). Cần làm sạch viền alpha ở mép trên của lớp áo.
2. **Huy hiệu cánh vàng** ở 640 chỉ còn một đốm. Chấp nhận được, nhưng nếu muốn đọc ra hình cánh thì cần to hơn 54 px.
3. **Bản nam và nữ gần như giống hệt.** Đúng brief (giữ bảng màu cũ). Nếu muốn nữ khác hơn, nói ở bước duyệt.

## Đề xuất

Duyệt cổng A cả nam và nữ, kèm ghi chú 1 cho lượt xuất cổng B. Cổng B xuất theo hướng A: kéo cổ thân lên 18 px, hạ cụm đầu 25 px.
