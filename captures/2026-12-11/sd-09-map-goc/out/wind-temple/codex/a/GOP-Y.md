# Góp ý cổng A · Đền Đỉnh Gió (lần 1, 2026-12-11)

**Kết quả: chưa duyệt, làm lại cổng A.** Đọc lại [brief](../../../../BRIEF-CODEX-DEN.md) mục 3–5 và
[góp ý lần 1 của sân tàu](../../../skytrain/codex/a/GOP-Y.md) mục 1: sân tàu đã gặp đúng lỗi này và đã sửa đạt. Ghi đè
`codex/a/`. Chép `00-concept.png` hiện tại thành `lan-1/00-concept.png` trước khi dựng lại.

## Giữ nguyên

Claude đã chạy lại `alpha_to_terrain.py`. Kết quả trùng `lop/terrain.json`: 0 lỗi, 378 + 186 `Rect2`, điểm đứng (200; 470)
và (1240; 470), lệch lực tối đa 1%, đi bộ và bốn ca khoét đúng bản phác.

Giữ:
- Cổng đền: cột son, xà chạm mây, mái ngói xanh ngọc, chuông gió, dải lụa.
- Cột đá: trái tông ngọc lam, phải tông đỏ son, có cờ phướn.
- Bậc thang đá rõ nhịp, có dải sáng mép bậc.
- Cầu đá lát phiến, đọc rõ là mỏng.
- Màu đá sa thạch, cỏ vàng rêu trên mặt đỉnh, rễ cây ở sườn.
- Chân núi đá xanh xám có vân sáng, khác hẳn đá khoét được.
- Trời, biển mây, tháp gió xa, cánh hoa bay, viền hố tách đá và gỗ.

Bản phác giữ mặc định: cổng giữa chặn đi bộ tới khi bị khoét, cầu dày 32 (hai hố chồng mới thủng). Không đổi.

## Cần sửa

### 1. Để tranh quyết định đường viền, không cắt tranh theo khối bản phác

`GHI-CHU.md` ghi: "Chất liệu đất và chân núi được căn riêng theo khối rồi cắt bằng mặt nạ bản phác để giữ từng pixel
alpha". Kết quả là mặt nạ trùng bản phác từng pixel: mỏm núi thành khối hình thang có sườn ngoài thẳng tắp, chân núi
là đa giác cắt phẳng. Trông như miếng bánh cắt ra, không như núi nổi.

Bản phác chỉ là **khuôn đăng ký**. Lấy alpha từ chính tranh (tách nền), rồi đo lại bằng công cụ. Biên độ:

| Phần | Được làm | Giới hạn |
| --- | --- | --- |
| Mặt đỉnh (chỗ đứng) | Cỏ, rêu vẽ sát mặt | y 470 ±2, phẳng từ x 40 tới 300 (và 1140 tới 1400); không nhô quá 3 px |
| Bậc thang | Đá phiến lệch nhẹ, mòn mép | Mỗi cột 4 px lên ≤ 7 px, công cụ báo 0 lỗi; chân bậc nối cầu ở y 624 ±2 |
| Cầu đá | Gờ, rễ treo dưới đáy (rễ để ở lớp trang trí) | Mặt y 624 ±2, dày 32 ±2, dưới trống tới đáy ảnh |
| Sườn ngoài mỏm (phía mép sân) | Lởm chởm, có mỏm đá nhô, hõm, vết nứt, rễ | Không vượt ra ngoài x 4–1436; mép đỉnh ngoài bắt đầu từ x 20 ±8 |
| Mặt dưới mỏm và sườn dưới bậc thang | Vách đá gồ ghề, thu dần xuống chân núi | Không lấn vào vùng dưới cầu (x 480–960, dưới y 656) |
| Chân núi bất hoại | Đáy nhọn tự nhiên, khối đá tách lớp, tinh thể | Nằm dưới mỗi mỏm, từ y 680 tới ≤ 800, không lấn vào x 480–960 |
| Cổng và cột đá | Giữ như hiện tại | Sai số mục 5 của brief |

Hai bên vẫn phải **đối xứng gương về hình khối** (lệch lực ≤ 2%). Cách dễ nhất: vẽ hoặc chọn một nửa, lật gương nửa đó
cho alpha, rồi cho chi tiết bề mặt hai bên khác nhau (cây cỏ, vết nứt) ở lớp màu.

`01-so-phac.png` vẽ viền khuôn đè lên tranh mới và **ghi số lệch đo được** của từng dòng trong bảng trên.

### 2. Hoa văn mây trên vách lặp như đóng dấu

Mỗi vách có ba bốn hình mây chạm giống hệt nhau, nhìn như đóng dấu lên đá. Bỏ hầu hết: tối đa một mảng hoa văn chạm
mờ mỗi bên, ở chỗ khác nhau. Để vân lớp đá ngang, vết nứt, hõm và bóng khối làm chất liệu chính.

### 3. Mép ảnh bị răng cưa

Alpha hiện chỉ có 0 và 255, nên mép vách và chân núi có răng cưa. Công cụ coi alpha ≤ 100 là trống, nên được thêm
**dải mép mềm**:
- Pixel đất giữ alpha > 100.
- Thêm dải rộng 1–2 px ngay ngoài mép, alpha 1–100, màu lấy theo pixel đất kề bên (không viền xanh nền).
- Làm cho cả `dat.png` và `nen-cung.png`. Ghi số pixel mép mềm vào `GHI-CHU.md`.

## Trình lại

- Đủ tờ 00–06 như lần 1, thêm `01-lan-1-va-lan-2.png` (hai bản cạnh nhau ở 1440 × 810) và một tờ phóng 3× ở sườn ngoài
  mỏm trái và chân núi.
- Chạy lại `alpha_to_terrain.py` và `do-luot.gd` trên ảnh mới:
  - công cụ báo 0 lỗi;
  - lệch lực hai phía ≤ 2%;
  - đi bộ xuống bậc tới chân cổng;
  - một hố trên cầu chưa thủng, hai hố chồng thì rơi;
  - hố trên mỏm không rơi.
- Cập nhật `GHI-CHU.md`, `PROMPTS.md` (đánh dấu lần 2). Xóa `__pycache__/`.
- **Dừng** ở cổng A chờ duyệt. Không làm cổng B. Không commit. Không sửa `art/`, `battle/`, `ui/`.
