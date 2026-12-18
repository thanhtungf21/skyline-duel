# C0a vòng 2 · Rà cổng A1 (Claude, 2026-12-18)

Kết luận: **chưa đạt A1**. Váy và tờ đối chiếu gần đạt. Đầu trọc đúng số nhưng lộ vết ghép, phải sửa thêm một vòng.

## Số đã đo lại (khớp ghi chú Codex)

- Đầu trọc khác bản có tóc ngoài mặt nạ tóc: 0 px (nam, nữ). Alpha trọc vượt bản có tóc: 0 px. Đỉnh y200, cằm y702/y701.
- `nguon/dau-toc-*.png` vòng 2 trùng vòng 1: 0 px khác.
- `ngang-nam.png` trùng vòng 1 từng byte. `ngang-nu.png` khác vòng 1 0 px ngoài `mat-na-vay.png`, 43 154 px trong mặt nạ.
- Sọ trọc lùi vào trong bao tóc khoảng 55 px ở sau gáy, sâu 392→799 ≈ bề ngang sọ V3 chính diện (415 px). Dáng tròn, hết hình trứng.

## Đạt

- Sọ tròn, đỉnh y200, không nhọn, không phình sau.
- Mặt, mắt, má, miệng, cằm giữ nguyên bản có tóc.
- Váy: hết khối túi sau. Dáng chữ A ôm hông, nếp ly dọc, gấu liền một đường. Mẩu da tay xa đã che.
- `doi-chieu.png`: nền đặc sáng, cột số riêng, nhãn không đè số, ba hàng ghi "mốc dựng".
- Màu, nét, gần đen, mốc dọc giữ như vòng 1.

## Phải sửa

1. **Đầu trọc lộ vết ghép quanh mép mặt nạ tóc** ([phóng nam](ra/zoom-nam.png), [phóng nữ](ra/zoom-nu.png), [toàn đầu nam](ra/troc-nam-crop.png), [toàn đầu nữ](ra/troc-nu-crop.png)).
   - Vệt bóng và nét viền tóc cũ còn trên da: đường dọc trước tai, vệt chéo trên mày, đường từ tai xuống má. Codex ghi là "vệt nhẹ", nhưng ở cỡ duyệt nhìn rõ như vết xước.
   - Trán: viền trước là đoạn thẳng đứng, đứt ở ngang mày rồi nối lệch vào viền mặt. Nữ có bậc lệch ở mày, đuôi mày bị cắt thẳng.
   - Tai: viền trên và sau tai bị cắt ngang thành mảng đen dày, có bậc răng cưa. Mép dưới tai nối hàm bị răng cưa.
   - Mi trên nữ có mảng đen vuông bị cắt (góc trên trái của mắt).
   - Gốc lỗi: quy tắc "ngoài mặt nạ tóc lệch 0 px" của brief giữ cả những pixel da bị bóng tóc và viền tóc ăn vào. Vòng sau cho phép vẽ lại một dải hẹp quanh mép mặt nạ.
2. **Váy, eo sau mất viền** ([phóng](ra/vay-zoom2.png), phải). Mép trên mảng sau váy và mảng áo phía trên là cạnh alpha cắt thẳng, răng cưa, không có nét viền. Thân sau đoạn y1000–1040 hở silhouette.
3. **Đầu ngón tay gần không khép** ([phóng](ra/vay-zoom2.png), trái). Ba ngón chạm gấu váy, đáy ngón không có nét viền. Khép viền đáy ngón hoặc để ngón kết thúc trên gấu.

## Nhỏ

- Tiêu đề `dau-ngang-nu.png` ghi "nu", thiếu dấu ("nữ").

## Hướng sửa cho vòng 3

- Đầu trọc: nở mặt nạ tóc thêm dải 12–20 px vào vùng da (trừ mắt, mày, mi). Trong dải, tô lại da theo cel V3 và nối liền viền: trán cong nhẹ từ sọ xuống mày rồi vào viền mặt, viền trên và sau tai liền một nét 7–10 px. Kiểm mới: ngoài mặt nạ nở 0 px khác; in số px trong dải; ảnh phóng nearest 2× vùng trán–mày và tai–hàm.
- Váy: vẽ viền ngoài liền cho mép trên váy sau và mảng áo ở eo sau, nối với viền tóc. Khép đáy ngón tay gần.
- Giữ nguyên mọi phần đã đạt ở trên.
