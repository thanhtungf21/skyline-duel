# Khóa phong cách ảnh trang bị

Dán khối hợp loại món vào **mọi** prompt tạo ảnh để cả bộ đồng nhất.

## Món avatar chibi v2: Áo, Nón, Kính, Tóc, Mặt, Mắt, Cánh, Set

Luật đầy đủ và số đo ở [quy chuẩn thiết kế avatar chibi v2](../../../design/chibi-v2-quy-chuan.md). Khối dưới là phần rút gọn để dán vào prompt.

```
Avatar chibi 2D nhìn thẳng chính diện, đầu to thân nhỏ, mặt thiếu niên cằm thon.
Nét viền màu tối theo vật liệu, không dùng đen: da nâu đỏ #6B3A2E, tóc và vải lấy chính màu đó giảm sáng.
Viền ngoài đậm hơn nét trong. Mép nhận sáng phía trên trái nhạt dần, có rim light hẹp.
Tô cel 2–3 tông chuyển mềm, ánh sáng từ trên trái, bảng màu bão hòa vừa.
Tối đa ba mảng màu chính. Không chữ, không logo, không quân hiệu thật; huy hiệu dùng cánh vàng của game.
Không bóng đổ xuống nền, không hiệu ứng ánh sáng rời. Nền trong suốt.
Giữ nguyên canvas 1200 × 1800 và mọi pixel của nhân vật mặc định ngoài phần món.
Cùng nét, độ dày nét, tông màu và cách tô với ảnh tham chiếu đính kèm.
```

Ảnh đính kèm:

- **Nhân vật mặc định NV0e V3** ở tọa độ nguồn, đúng giới đang vẽ: `captures/2026-12-17/chibi-v2/out/nv0e-v3/` (đầu trọc `troc-khong-toc-*.png`, tóc `toc-truoc-*`, `toc-sau-*`, mắt, mày, thân `than-NV0d-*.png`, ảnh ghép `ghep-lai-nam.png`, `ghep-lai-nu.png`). Bộ này đã commit làm nguồn chuẩn. Không dựng lại từ lớp đã xuất trong `art/`.
- **Một món đã duyệt cùng ô** trong `art/equipment/nv1/` để giữ nét: Áo dùng `male_pilot.png` hoặc `female_pilot.png`, Tóc dùng `male_hair_short.png` hoặc `female_hair_bob.png`, Nón dùng `male_hat_aviator.png`, Kính dùng `male_glasses_round.png`. Các lớp này đã dời theo [hướng A](../../../design/chibi-v2-quy-chuan.md#6-ghép-đầu-vào-áo), chỉ dùng để so nét và màu, không lấy tọa độ.
- Không đưa ảnh Gunny hay ảnh trong `tham-chieu/` vào công cụ tạo ảnh.

Quy ước:

- **Chỉ vẽ chính diện.** Không vẽ góc ngang hay bản trận cho món avatar. Nhân vật trong trận làm riêng theo [kế hoạch MB-23](../../../plan/sd-11-mb23-nhan-vat-tran.md).
- **Không phân giới.** Mọi món mặc được ở cả hai giới. Món đầu (Tóc, Nón, Kính) vẽ một PNG dùng chung cho hai khung. Áo giữ một thiết kế, chỉnh bề ngang theo thân từng khung. Ghi giới vẽ gốc vào `designed_for`.
- **Vẽ ở tọa độ nguồn V3**, không tự dời đầu theo hướng A. Kịch bản xuất làm việc đó.
- Mỗi món ở lớp riêng. Không đưa Nón, Kính, Tóc vào ảnh Áo. Đồ cầm theo bộ (xe, pom-pom) vẽ chung lớp Áo.
- Sau khi tạo, đo nét bằng `python3 tools/measure_line_width.py <png>`. Mỗi nhóm lệch trung vị quá ±2 px so với [mục 3 của quy chuẩn](../../../design/chibi-v2-quy-chuan.md#3-nét-và-tô) thì sửa hoặc tạo lại.
- Thu ảnh về 1/12 (960 × 540) và 1/18 (640 × 360) theo nearest để xem còn đọc được theo [mục 4](../../../design/chibi-v2-quy-chuan.md#4-cỡ-hiển-thị-và-ngưỡng-chi-tiết).

## Vũ khí và hình trong trận (Model B, tới khi MB-23 xong)

Nhân vật trong trận vẫn dùng rig Model B. Vũ khí và mọi sửa hình trong trận dùng khối cũ dưới đây cho tới khi [MB-23](../../../plan/sd-11-mb23-nhan-vat-tran.md) chốt nhân vật trận mới.

```
Game sprite 2D, nhân vật chibi, đầu to thân nhỏ.
Nét viền tối dày đều, tô màu phẳng kèm một lớp bóng đổ, bảng màu bão hòa vừa,
ánh sáng từ trên trái. Cùng phong cách, tỉ lệ và độ dày nét với ảnh tham chiếu đính kèm.
Chỉ một đối tượng, không chữ, không logo, không bóng đổ xuống nền, không hiệu ứng ánh sáng rời.
Nền đơn sắc xanh lá #00ff00 để tách nền, không dùng màu này trên đối tượng.
```

- Ảnh tham chiếu: một ảnh trong `art/equipment/arsenal/`.
- Hướng nhìn: ngang quay phải theo [khung xương trận](../../../design/avatar-layering-and-animation.md#11-khung-xương-và-luật-gắn-phụ-kiện).
- Ảnh phải tách nền sạch. Viền bị lem xanh thì sinh lại, không sửa tay.
- Viền trong trận khoảng 1,5 px màn hình ở 1080p (chấp nhận 1,2–2,0). Đo bằng `tools/measure_outline.py` trên ảnh đã cắt. Viền mảnh quá thì làm đậm bằng `tools/thicken_outline.py`, dày quá thì làm mảnh bằng `tools/thin_outline.py`. [Quy trình](../../../workflow/asset-requests.md#quy-trình-trợ-lý-phải-làm)
