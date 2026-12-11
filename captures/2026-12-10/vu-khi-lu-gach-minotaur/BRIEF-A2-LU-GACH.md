# A2 Lu Gạch · Cơ chế (dáng A · lu tròn)

Người dùng đã chọn **dáng A (lu tròn)** ở A1. Làm **A2 Lu Gạch**, trình xong thì **dừng**. Không làm B, không làm Minotaur. Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`, không commit. Ghi vào `out/lu-gach/a2/`.

Đọc: `BRIEF.md` (mục Món 1, A2, Ràng buộc), `out/lu-gach/a1/DUYET.md` và ảnh dáng A, `docs/skills/skyline-equipment-art/prompts/weapon.md` (mục A2), `docs/design/vu-khi-gunny.md` mục "Tư thế cầm và che mặt".

## Chốt cần nhớ
- **Thường:** rút một viên gạch từ lu đeo lưng, ném một tay. Đạn là viên gạch (sprite thật, thay hình chữ nhật code).
- **Pow:** gỡ cả lu đầy gạch nóng, ôm và ném. **Một đạn duy nhất.** Gạch văng khi vỡ chỉ là hiệu ứng, không có vòng sát thương riêng. `combat` giữ nguyên: `attack` 198, `defence` 143, `agility` 33, `luck` 44, `angles` 20–75, `damage` 220, `crater` 32, `pow` 1,38, `shots` 1.
- **Che mặt không sao** (người dùng chốt 2026-12-11), miễn tư thế cầm hợp lý: tay đúng chiều dài ma-nơ-canh P2, nắm ngang ngực hoặc dưới cằm, lu ở chỗ người thật sẽ ôm. **Không cần hạ lu 4 px** để giảm che. Vẫn đo và ghi số px chồng vùng đầu, chỉ để tham khảo. Không che hai nắm tay hay điểm nhả.
- Hình vũ khí **không xoay theo góc ngắm**. Góc ngắm hiện bằng thước cạnh nhân vật.

## Bốn tờ
1. **`lu-gach-vu-khi.png`**: dáng A đứng riêng; **cầm thường (viên gạch)** và **cầm Pow (ôm cả lu)** trên khung thân cầm ném P2; và **đeo lưng**. Đánh dấu điểm nắm, điểm nhả, điểm đeo. Ghi số px che đầu ở 960, 640, ×4, hai hướng (tham khảo). Khung 640×360 và 960×540.
2. **`lu-gach-dan.png`**: đạn thường (viên gạch), +ST (vòng vàng không xoay), +1/+2, ×3 (ba viên phân biệt, không chồng), và **Pow (cả lu gạch)**. Mỗi biến thể có vệt bay và chiều xoay, ghi tốc độ xoay. Hàng 640×360: đầu đạn ≥ 8 px có viền. Hàng giảm chuyển động (đứng yên, bám hướng bay). Viên gạch và lu Pow là sprite thật.
3. **`lu-gach-no-ho.png`**: nổ bụi đất nung, hố vừa. Pow: lu vỡ, gạch nóng văng ra (chỉ hiệu ứng), bụi nóng hơn, lõi vàng, **không thêm vòng sát thương**. Chớp → mảnh → bụi → hố trên nền sân thật. Vòng bán kính hố (32 và hố Pow 32 × `pow_crater` mặc định 1) và vòng sát thương đúng tỉ lệ, có người đứng cạnh để thấy luật rơi. Nổ do AI vẽ dùng prompt "Nổ (A2)" của mẫu vũ khí, màu đất nung.
4. **`lu-gach-pow.png`**: từng khung rút → giữ lực → nhả → bay → chạm → hố. Với Pow: gỡ lu khỏi lưng, lu rung và gạch nóng lên (0,2–0,3 s), ôm lu, ném. Đạn thường đặt cạnh Pow ở khung nhả. Ghi nhịp (giây).

## Phần chữ
Kiểu động tác (rút gạch ném một tay; ôm lu ném) và nhịp (giây); bảng `combat` trước và sau (không đổi) kèm nguồn; Pow (một đạn, hệ số 1,38, hố thường); câu hỏi còn mở cho người dùng. Nếu thấy cần `pow_crater` hay luật riêng thì nêu ra, **không tự đặt**.

## Ràng buộc
- Nhãn, thước, tọa độ, vòng bán kính vẽ đè bằng Pillow, không để AI vẽ chữ số.
- Ghi prompt ảnh vào `out/PROMPTS.md` (mục A2 Lu Gạch).
- Ảnh Gunny (`captures/gunny-vu-khi-tham-khao/03-lu-gach/`) chỉ để đối chiếu nhịp xoay và cách Pow đổi vật. Không chép hình, không đính cho AI.
- Trình xong: liệt kê điểm cần người dùng chọn, rồi **dừng**.
