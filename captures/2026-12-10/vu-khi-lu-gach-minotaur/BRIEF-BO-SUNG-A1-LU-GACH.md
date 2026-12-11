# Bổ sung A1 Lu Gạch: viên gạch cầm tay và cả xô gạch khi Pow

Đọc lại `BRIEF.md` mục "Món 1 · Lu Gạch" và "A1" (đã sửa 2026-12-11, người dùng chốt hướng mới). A1 hiện có ở `out/lu-gach/a1/` làm theo brief cũ. **Giữ nguyên ba dáng bao đựng A, B, C đã vẽ** (lu tròn, lu cao có quai, giỏ gạch). Chỉ bổ sung phần vật cầm và vật ném. Không làm A2. Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit.

## Hướng mới
- **Bao đựng** (A, B, C hiện có) là món đeo lưng. Không đổi hình.
- **Bắn thường:** nhân vật rút **một viên gạch nung nóng** từ bao đựng, cầm trong tay, ném. Đạn là viên gạch đó.
- **Pow:** nhân vật gỡ **cả xô** (chính bao đựng, đầy gạch nung nóng, gạch thò ra miệng) và ném. Đạn Pow là **một vật duy nhất**. Gạch văng ra khi vỡ chỉ là hiệu ứng nổ, không tính sát thương riêng.
- Số liệu `combat` không đổi. Không đạn con.
- Bỏ các hình Pow cũ (khối nêm vỡ, lõi lò vỡ, khối ba chấu).

## Việc cần làm, mỗi dáng A, B, C
1. **Viên gạch thường:** gạch chữ nhật dày, đỏ cam nung nóng, vài vết nứt sáng, viền xanh đen. Cạnh dài ≤ 0,3 H. Dùng chung hình cho cả ba dáng, chỉ chỉnh màu viền nếu cần.
2. **Xô Pow:** chính bao đựng dáng đó nhưng **đầy gạch nóng**, gạch đỏ cam thò ra miệng, lõi vàng, viền tối. Cạnh dài ≤ 0,8 H. Phải khác hình bóng hẳn viên gạch đơn ở 20 px (mặt nạ hình bóng như tờ cũ).
3. **Khung cầm P2 640×360** (dùng lại `than-cam-nem-x4.png` và `dung-to.py`): đổi hai trạng thái:
   - thường: viên gạch trong tay;
   - Pow: cả xô ôm trước ngực, tâm nắm như cũ.
   Đo lại vùng che đầu ở 640×360 cho **cả xô** (xô lớn hơn nhiều, dự kiến che nhiều). Ghi số vào bảng. Nếu quá che mặt, đề xuất lệch điểm nắm hoặc hạ thấp xô, nêu rõ.
4. Hàng so 20 px: viên gạch, xô Pow, bao đựng, đặt cạnh Phi Tiêu và Lựu Đạn cùng tỉ lệ.
5. Ô trang bị 48 px: bao đựng như cũ.

## Đối chiếu Gunny (không chép)
Gunny: thường là viên gạch nung đỏ cam, Bpow là bó gạch buộc dây thừng. Chỉ để học ý "Pow là vật to khác hình bóng". Xem `captures/gunny-vu-khi-tham-khao/03-lu-gach/cam-tay.png`, `dan.png`. **Không đính làm ảnh tham chiếu cho AI.** Hình Skyline phải khác: xô, lu, giỏ của mình, không dùng bó dây thừng.

## Ghi và trình
- Ghi vào `out/lu-gach/a1/`, cập nhật `DUYET.md` và tờ duyệt (đổi tên tệp mới nếu cần, giữ bản cũ trong `cu/`).
- Ghi prompt ảnh mới vào `out/PROMPTS.md`, theo hai mẫu prompt Lu Gạch đã sửa trong `BRIEF.md`.
- Nhãn, thước, số vẽ bằng Pillow, không để AI vẽ chữ.
- Trình xong, nêu khuyến nghị A, B hay C, nhất là xét vùng che mặt của xô Pow, rồi **dừng**.
