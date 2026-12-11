# Góp ý cổng A · Đoàn Tàu Mây (lần 1, 2026-12-11)

**Kết quả: chưa duyệt, làm lại cổng A.** Đọc lại [brief](../../../../BRIEF-CODEX-TAU.md) mục 3–5 trước khi sửa. Vẫn ghi vào
`codex/a/`, ghi đè bản cũ. Giữ bản cũ để so: chép `00-concept.png` thành `lan-1/00-concept.png` trước khi dựng lại.

## Giữ nguyên

Claude đã chạy lại `alpha_to_terrain.py` trên `lop/dat.png` và `lop/nen-cung.png`: kết quả đúng như báo cáo. Giữ:
- Chất liệu toa: gỗ có ván, đinh tán, cửa sổ có rèm, bánh có nan, dải sáng vàng trên nóc.
- Viền hố r28 và hố thang, cách thử xóa alpha rồi dán viền trong `02-lop.png`.
- Trời, cách tách lớp, cách ghép nhân vật bằng `chup-nhan-vat.gd`, các tờ 02–06, ghi prompt.
- Số đo lối chơi: lệch lực ≤ 1%, ba ca khoét ở sàn nối, đi bộ lên nóc toa giữa.

Nhân vật chỉ hiện đầu và thân trên là cách rig trận hiện vẽ, không phải lỗi. Không sửa.

## Cần sửa

### 1. Để tranh quyết định đường viền, không cắt tranh theo khối bản phác

Bản lần 1 cắt tranh bằng đúng mặt nạ hướng B, nên mặt nạ mới trùng bản phác từng pixel. Hậu quả: toa thành hộp
vuông, ống khói là ống thẳng (brief ghi "loe miệng"), mép trái ống khói có vệt tối do tranh và mặt nạ lệch nhau.

Bản phác chỉ là **khuôn đăng ký**. Đường viền của ảnh đất phải lấy từ alpha của chính tranh (tách nền `#00ff00`),
rồi đo lại bằng công cụ. Lệch so với khuôn được phép **trong sai số mục 5 của brief**, cụ thể:
- Mặt đi được (nóc toa y 610, nóc toa giữa y 520, sàn nối): ±2, không thêm chi tiết nhô quá 3 px.
- Thân toa ở dưới mặt đi được: được bo góc, vát đầu toa, thêm mũi gạt, đèn, bậc lên xuống, miễn là không lấn vào khe.
- Ống khói và chòi canh: được loe miệng, thêm mũ, nhưng vẫn nằm trong khoảng x 80–122 và 1318–1360 (`chan.json`).
- Vòm kính: trong khoảng x 688–752.

Không còn viền tối, vệt nền hay pixel lẻ ở mép. Tờ `01-so-phac.png` vẽ viền khuôn đè lên tranh mới và
**ghi số lệch đo được** của từng mục trong bảng mục 5.

### 2. Đệm mây có đầu tròn, không cắt phẳng

Mây dưới mỗi toa đang bị cắt thẳng đứng ở hai đầu. Lỗi này có một phần từ bản phác: Claude cắt mây theo đúng thân toa.
Vẽ lại mỗi đệm mây thành một khối mây có hai đầu bo tròn tự nhiên, đáy gợn, mặt trên phẳng đủ đỡ bánh xe.
- Mỗi đệm mây có thể rộng hoặc hẹp hơn thân toa tới 8 px mỗi bên, nhưng **không lấn vào cột khe**: cả bốn khe vẫn
  thông xuống đáy ảnh và rộng 20–28 px ở mọi độ cao.
- `nen-cung.png` lấy từ alpha của tranh mây mới, đo lại bằng công cụ.

### 3. Toa giữa phải đọc là cầu thang đi lên, không phải mái nhà

Hai dốc 45° hiện chỉ là một dải ván mỏng, trông như mái hiên của một ngôi nhà. Người chơi phải nhìn ra đây là lối
đi lên nóc toa giữa.
- Mặt dốc vẽ thành **bậc ván** rõ nhịp, mỗi bậc có dải sáng mép trên như nóc toa. Bậc vẽ phẳng trong ảnh; độ cao
  mặt dốc vẫn đi theo đường 45° của khuôn, mỗi cột 4 px lên ≤ 7 px (công cụ báo 0 lỗi).
- Có **tay vịn** bằng đồng dọc theo dốc, vẽ dán sát mặt dốc. Tay vịn nằm ở lớp trang trí nếu nhô quá 3 px.
- Thân toa giữa nối liền với dốc (hai tầng có sàn, cửa sổ tầng trên thấy rõ), không phải khối nhà đứng tách rời
  dưới một mái.
- Kiểm ở 640 × 360: dốc, nóc phẳng và vòm kính phải tách rõ khỏi nền trời.

### 4. Có cảm giác tàu đang chạy

Lớp cảnh xa và mây gần gần như trống, khói nhỏ và cụt, không thấy vệt gió.
- **Cảnh xa:** biển mây nhiều tầng thấy rõ ở phần dưới khung, vài đảo nổi xa mờ dần theo phối cảnh khí quyển.
  Không che nhân vật và không làm rối các khe.
- **Khói:** một dải khói dày từ ống khói, kéo dài về phía sau qua ít nhất hai toa, mỏng và nhạt dần.
- **Vệt gió:** vài vệt gió ngang mảnh ở tầng toa và tầng trời, cùng chiều với khói.
- **Mây gần:** dải mây trôi sát đáy ảnh thấy rõ, không che quá nửa đệm mây.
- Đây đều là lớp trang trí, không có va chạm.

## Trình lại

- Các tờ 00–06 như lần 1. `01-so-phac.png` có bảng số lệch, thêm một ảnh **lần 1 và lần 2 cạnh nhau** ở cỡ
  1440 × 810.
- Chạy lại `alpha_to_terrain.py` và `do-luot.gd` trên ảnh mới. Công cụ báo 0 lỗi; lệch lực hai phía ≤ 2%; ba ca
  khoét ở sàn nối cho kết quả như lần 1.
- Cập nhật `GHI-CHU.md` và `PROMPTS.md` (ghi prompt mới, đánh dấu lần 2). Xóa `__pycache__/`.
- **Dừng** ở cổng A chờ duyệt. Không làm cổng B. Không commit. Không sửa `art/`, `battle/`, `ui/`.
