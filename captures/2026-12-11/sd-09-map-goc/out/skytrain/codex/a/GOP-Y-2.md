# Góp ý cổng A · Đoàn Tàu Mây (lần 2, 2026-12-11)

**Kết quả: chưa duyệt, sửa hai điểm rồi trình lại cổng A.** Lần 2 đã làm đúng [góp ý lần 1](GOP-Y.md). Chỉ sửa phần dưới đây,
giữ nguyên mọi thứ khác. Chép `00-concept.png` hiện tại thành `lan-2/00-concept.png` trước khi dựng lại.

## Giữ nguyên

Claude đã chạy lại `alpha_to_terrain.py` trên `lop/dat.png` và `lop/nen-cung.png`. Kết quả trùng `lop/terrain.json`:
0 lỗi, khe 20/24/24/20, điểm đứng (200; 610) và (1240; 610), lệch lực tối đa 1%. Đi bộ và ba ca khoét đúng.

Giữ: viền tàu theo tranh, ống khói loe, khói dài, bậc ván và tay vịn ở toa giữa, đệm mây đầu tròn, cảnh xa có biển
mây và đảo nổi, trời, viền hố, các tờ 01–06.

## Cần sửa

### 1. Cửa sổ trông như đang cháy

Cả năm toa có ánh cam hình ngọn lửa trong khung cửa sổ, nhìn như tàu đang bốc cháy. Sửa lại cửa sổ:
- Kính xanh nhạt phản sáng chéo, rèm kem buộc hai bên như lần 1. Có thể thêm ánh đèn vàng dịu, đều, không có hình
  ngọn lửa, không tỏa ra ngoài khung.
- Đầu máy giữ ô kính cabin. Toa giữa giữ hai hàng cửa sổ.
- Chỉ sửa phần trong khung cửa sổ. Không đổi alpha của `dat.png`, nên va chạm không đổi (chạy lại công cụ để chứng
  minh `terrain.json` trùng từng byte).

### 2. Mép ảnh đất và đệm mây bị răng cưa

Alpha hiện chỉ có 0 và 255, nên đáy đệm mây và mép toa có bậc răng cưa. Công cụ coi alpha ≤ 100 là trống, nên được
thêm **dải mép mềm** để khử răng cưa mà không đổi va chạm:
- Pixel đất giữ alpha > 100 đúng như hiện tại.
- Thêm một dải rộng 1–2 px ngay ngoài mép, alpha từ 1 tới 100, màu lấy theo pixel đất kề bên (không lấy màu nền
  `#00ff00`, không viền xanh).
- Làm cho cả `dat.png` và `nen-cung.png`.
- Chạy lại công cụ: `terrain.json` phải trùng từng byte với bản lần 2. Ghi số pixel mép mềm vào `GHI-CHU.md`.

Khi tích hợp, ảnh khoét hố cũng sẽ dùng mép mềm này. Ghi vào `GHI-CHU.md` mục việc cho cổng B: viền hố dán sau khi
xóa pixel cũng phải khử răng cưa theo cách trên.

## Trình lại

- `00-concept.png`, `01-lan-1-va-lan-2.png` đổi thành ba bản cạnh nhau (lần 1, 2, 3), và một tờ phóng 3× ở một toa
  khách và đáy đệm mây để thấy cửa sổ và mép.
- Tờ 02–06 dựng lại nếu ảnh đổi. Cập nhật `GHI-CHU.md`, `PROMPTS.md` (đánh dấu lần 3). Xóa `__pycache__/`.
- **Dừng** ở cổng A chờ duyệt. Không làm cổng B. Không commit. Không sửa `art/`, `battle/`, `ui/`.
