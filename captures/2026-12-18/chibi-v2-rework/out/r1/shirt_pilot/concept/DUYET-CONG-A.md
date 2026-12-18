# R1 · Áo Phi công · Cổng A đã duyệt (2026-12-18)

Người dùng duyệt cổng A cả **nam và nữ** theo đề xuất ở [RA-SOAT-CLAUDE.md](RA-SOAT-CLAUDE.md).
Giữ nguyên thiết kế, bảng màu và dáng của tờ concept. Bản nam và nữ giống nhau là đúng ý.

## Việc của Codex: xuất cổng B

Làm theo [BRIEF.md mục 5](../../../../BRIEF.md#5-cổng-b--bản-nháp-ingame-outđợtitem_idingame), ghi vào
`out/r1/shirt_pilot/ingame/`.

1. **Làm sạch mép trên lớp áo ở cổ (bắt buộc).** Bỏ hai đốm trắng ở đỉnh hai bên cổ (khoảng x554 và x646,
   y717) và hai mảnh hồng ở chỗ mép cổ gặp cổ lông (khoảng x547–553 và x647–653, y728–735). Kiểm cả hai giới,
   nữ rõ hơn. Không còn điểm alpha lẻ hay màu da lọt ở mép trên lớp áo.
2. Xuất qua hướng A (cổ thân +18 px, đầu −25 px) bằng `xuat-nv1.py` hoặc bản chép mở rộng. Lớp `ao-nam`,
   `ao-nu`, kèm `layers.json` gốc tọa độ như `art/equipment/nv1/layers.json`.
3. Icon Túi và Cửa hàng 192 × 192.
4. Ảnh Godot Túi, thẻ Nhân vật, ghế Phòng, Cửa hàng ở 960 × 540 và 640 × 360, cả nam và nữ, dùng cảnh preview
   tạm và `XDG_DATA_HOME` tạm.
5. `GHI-CHU-INGAME.md`: hộp bao từng lớp, số đo nét (`tools/measure_line_width.py`), chỗ lệch so với concept,
   ảnh phóng to vùng cổ y700–750 trước/sau khi làm sạch, việc cần làm khi tích hợp.

Huy hiệu cánh vàng giữ cỡ hiện tại (ở 640 thành một đốm, chấp nhận được).

Trình xong thì **dừng**. Không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`, `docs/`. Không commit.

R1 đã qua cổng A nên được bắt đầu **R2 cổng A** (brief mục 3) song song, dừng ở cổng A như thường lệ.
