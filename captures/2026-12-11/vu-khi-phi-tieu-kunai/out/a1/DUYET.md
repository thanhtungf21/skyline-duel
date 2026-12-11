# SD-11 · Phi Tiêu · A1 chọn dáng

**Đề xuất B · Cánh liềm.** Bốn cánh cong quanh một tâm tạo hình Pow dễ phân biệt với kunai, kể cả khi hai hình bóng đều thu về 20 px. Hai khía và quấn cán đỏ sẫm tạo điểm nhận diện ở ô 48 px. Khi đeo sau lưng, phần cánh nhô ra vẫn đọc được khác với dáng túi và tủ.

| Dáng | Kunai | Shuriken | Nhận xét ở cỡ nhỏ |
| --- | --- | --- | --- |
| A · Cánh thẳng | Lá hẹp, quấn nâu, vòng nhỏ | Bốn cánh thẳng, hình thoi nhọn | Gọn. Cánh mảnh dễ đọc thành hình sao lóe khi chỉ thấy một phần sau đầu. |
| **B · Cánh liềm** | Lá rộng có khía, quấn đỏ sẫm | **Bốn cánh cong theo một chiều** | Các khoảng trống giữa cánh còn rõ ở 20 px. Ở 640×360 chủ yếu đọc được dáng dài và tương phản cán–lưỡi. Khía và lỗ vòng khó thấy ở 9 px. |
| C · Sáu cánh | Lá ngắn, vòng lớn nhất | Sáu cánh vai bầu, chóp nhọn | Chuôi vòng rõ ở ô trang bị. Pow dày hình hơn và nhiều cánh hơn dáng bốn cánh trong mô tả chính. |

- [Tờ chọn dáng](phi-tieu-dang.png) có ô 144 px và 48 px, hình bóng 20 px, Phi Tiêu hiện tại và dải so nhận diện với Lựu Đạn, Lu Gạch, Pháo, Túi Vũ Khí, Tủ Thuốc ở cùng cạnh lớn nhất 25 px.
- [Khung A 640×360](phi-tieu-640-a.png) · [Khung B 640×360](phi-tieu-640-b.png) · [Khung C 640×360](phi-tieu-640-c.png).
- [Tờ vùng chồng ×4](phi-tieu-vung-chong.png) · [72 phép đo](vung-chong.csv) · [Prompt ImageGen](../PROMPTS.md) · [Script Pillow](dung-to.py).

## Tỉ lệ và cách đọc

- Quy ước concept H = 33 px ở lưới 960×540. Cạnh lớn nhất của shuriken đeo là 25 px (0,76 H, giới hạn 0,8 H). Kunai dài 14 px (0,42 H). Hai món tương ứng 17 px và 9 px ở khung 640×360.
- Đeo lưng thử một chuôi vòng trên dây. Hình đeo nằm sau thân và đầu ở cả hai hướng. Lam là giao thân, hồng là giao đầu trong tờ ×4. Số đo lấy giao alpha ≥128 trước lớp che, theo thứ tự thân/đầu. Hai hướng lật cùng lớp nên có số đo đối xứng. Mặt nạ đo phần kunai hoặc shuriken chính, dây và kunai phụ nằm ngoài phép đo dáng đeo.
- Với B ở 960×540, shuriken giao thân/đầu 17/53 px khi đứng và 64/52 px khi bò. Ở 640×360, các số tương ứng là 9/22 và 31/14 px.
- Đứng là bản ghép concept từ thân Phi công chính diện và đầu ngang Model B. Bò dùng khung `body_ground_1`. Dáng cầm dựa trên khung ném P2, tâm nắm phải (18,19; −8,19) so với chân. Kunai nằm ngang, shuriken cầm nghiêng thử 14°, cả hai dùng nắm bầu. Các khung 640×360 là ảnh ghép tĩnh bằng Pillow. Điểm nhả theo luật hiện hành ở (31; −17), dùng để đối chiếu ở A2.
- Chờ chọn A, B hoặc C. Sau khi chốt dáng, A2 sẽ trình nhịp rút, vung và nhả, vệt xé gió, các pha xoay Pow và va chạm.

Dựng lại bằng `python3 captures/2026-12-11/vu-khi-phi-tieu-kunai/out/a1/dung-to.py` từ gốc repo. Ba ảnh nguồn màu xanh ở `nguon/` là đầu vào ghép tờ.

## Đã duyệt (2026-12-11)

Người dùng duyệt **B · Cánh liềm**: kunai lá rộng có khía, quấn cán đỏ sẫm; shuriken bốn cánh cong. Hai câu còn mở chưa được trả lời, A2 dùng mặc định dưới đây và trình lại để duyệt:
- Kunai giữ lá rộng có khía (kiểu B). Ở 640×360 nhận diện bằng dáng dài và tương phản cán đỏ với lưỡi sáng, không dựa vào khía.
- Shuriken đeo thu về khoảng 20 px (0,6 H) ở 960×540 để giảm che thân khi bò. Shuriken Pow trong trận giữ cỡ riêng, to hơn kunai khoảng 2 lần.
