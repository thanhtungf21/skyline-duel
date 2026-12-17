# Brief NV0e vòng 2: sửa sọ trọc, vết cắt tóc, tròng mắt (SD-11 · MB-22)

Vòng 1 (`out/nv0e/`) đã rà, **chưa duyệt**. Giữ nguyên mọi thứ của [brief NV0e](NV0e-BRIEF.md) (tên tệp, thứ tự lớp, canvas
1200 × 1800, mốc A1). Vòng này chỉ sửa bốn lỗi dưới đây.

Tờ rà của Claude: `nv0e/so-ghep-{nam,nu}.png`, `nv0e/troc-va-tach-toc-{nam,nu}.png`, `nv0e/phong-to-loi.png`, dựng
bằng `nv0e/ra-nv0e.py`. Chạy lại script này lên bản mới để tự kiểm trước khi trình (đổi biến `R` sang thư mục mới).

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. **Không ghi đè `out/nv0e/`**.
Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/nv0e-v2/`**, đủ bộ tệp như vòng 1 (kể cả lớp không đổi, chép sang
để thư mục tự đủ).

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

## Giữ nguyên

- Mốc đã đạt: đỉnh sọ y 200, tâm tròng y 550–554, cằm khoảng y 700, cổ nối y 750. Từ cổ xuống trùng NV0d.
- Cách tách tóc: `toc-truoc` gồm cả đỉnh đầu, `toc-sau` gồm phần sau gáy và tóc dài sau vai.
- Hình mày, mắt, miệng, má, tai, nét và tô.

## 1. Sọ trọc tròn đầy (`dau-tron-{nam,nu}.png`)

Vòng 1 sọ hẹp, đỉnh nhọn, nhìn như hình trứng. Bề ngang đo ở alpha > 128:

| y | 260 | 300 | 350 | Rộng nhất |
| --- | --- | --- | --- | --- |
| Vòng 1 nam | 256 | 317 | 360 | 376 (y 400) |
| Vòng 1 nữ | 255 | 311 | 352 | 365 (y 400) |
| **Yêu cầu** | **≥ 275** | **≥ 340** | **≥ 385** | **405–430, nằm trong y 380–450** |

- Vòm sọ là một cung tròn đều từ đỉnh y 200 xuống hai thái dương, không đỉnh nhọn, không phẳng.
- Từ y 500 xuống (má, quai hàm, cằm) giữ như vòng 1. Chỗ nối vòm vào má phải liền, không gãy góc.
- Tai giữ đúng chỗ (đỉnh, dái như ghi chú vòng 1). Vòm rộng hơn thì chân tai nối lại vào mép sọ mới.
- Mắt, mày, miệng giữ nguyên tọa độ.
- Tóc mặc định phải vẫn che kín sọ mới ở bản ghép. Chỗ nào sọ mới lòi khỏi tóc thì nới tóc (thêm khối tóc theo đúng nét),
  không thu sọ lại.

## 2. Vẽ bù chỗ tóc từng che

Vòng 1 chỉ xóa tóc, không vẽ phần bên dưới. Bỏ tóc ra thì lộ vết. Vẽ bù cho liền nét, liền tô:

| Giới | Lớp | Chỗ lỗi vòng 1 |
| --- | --- | --- |
| Nữ | `than-NV0d-nu.png` | Dải viền nâu sẫm dọc vai và tay phải ảnh (chỗ tóc dài rủ). Gấu tay áo bị khuyết, mép tay răng cưa. Vẽ lại vai, tay áo, cánh tay như bên trái ảnh |
| Nữ | `dau-tron-nu.png` | Mép mặt, tai chỗ tóc mai che |
| Nam | `dau-tron-nam.png` | Đốm sẫm ở quai hàm trái ảnh, vết bẩn trong tai và chỗ nối tai với mặt |
| Cả hai | `than-NV0d-*`, `dau-tron-*` | Mọi chỗ khác tóc từng che: soát toàn bộ |

Kiểm: ghép thân + đầu trọc + mặt (không tóc) trên nền ô cờ, phóng 2×, không còn vệt nâu, lỗ hay mép răng cưa. Nộp tờ
này thành `troc-khong-toc-{nam,nu}.png`.

## 3. Tròng mắt sáng hơn (`mat-trong-{nam,nu}.png`)

Vòng 1 xám quá tối (trung vị khoảng 100/255 nam, 92/255 nữ). Nhân màu ra màu đục: muốn ra lại mòng két của nữ mặc định
phải nhân màu vượt 255.

- Nâng thang xám: **trung vị 170–190**, vùng sáng nhất tới 250. Đồng tử và viền tròng vẫn tối (≤ 40).
- Giữ chuyển tối ở trên, sáng ở dưới như mắt B.
- Phải nhuộm ra lại được màu mặc định với màu nhân ≤ 255 mỗi kênh: hổ phách nam như NV0d, mòng két nữ như NV0d. Ghi hai
  màu nhân này vào ghi chú.
- Làm lại `thu-mau-mat-{nam,nu}.png` với 6 màu cũ. Thêm ô thứ bảy là xanh lam `#2F6FD6` (dùng cho NV1).

## 4. `ghep-lai` ghép thuần từ các lớp

Vòng 1 `ghep-lai` dùng lại alpha của ảnh gốc, nên không cho thấy lỗi của các lớp.

- `ghep-lai-{nam,nu}.png` chỉ được tạo bằng cách chồng **các tệp lớp đã nộp** theo thứ tự brief, tròng nhuộm màu mặc định.
  Không dùng ảnh NV0d hay alpha của nó.
- Ghi chú báo số px lệch RGB so với NV0d (ngưỡng 10 và 40) và hộp bao vùng lệch, như `nv0e/ra-nv0e.py` in ra. Lệch được
  chấp nhận ở đầu do sọ mới và tóc nới; ghi rõ chỗ nào.

## 5. Ghi chú bắt buộc

- `out/nv0e-v2/GHI-CHU-CONG-A.md`:
  - Bảng bề ngang sọ ở y 260, 300, 350 và rộng nhất (kèm y), hai giới.
  - Chỗ đã vẽ bù ở mục 2.
  - Trung vị, p90 xám tròng; hai màu nhân ra màu mặc định.
  - Lệch `ghep-lai` so với NV0d.
  - Bảng mốc đầu như vòng 1, đo lại trên bản mới.
- `out/nv0e-v2/PROMPTS.md`: thao tác sửa từng tệp.

## 6. Điểm dừng

Trình các tệp rồi **dừng**. Sau khi người dùng duyệt, đo lại neo đầu trong `out/sk1/skeleton-avatar.json` (SK1 đã duyệt), rồi tới [NV1](NV1-BRIEF.md).
