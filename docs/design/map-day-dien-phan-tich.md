# Phân tích map Dây điện (DDTank41 1024) và hướng cho Skyline (2026-12-15)

**Kết luận.** Dây điện là map **ba tầng sàn mỏng 17 px treo trên hư không, nối ba cột trụ**, gần như không có đất liền. Cơ chế này khớp luật rơi và độ dày sàn của Skyline, nên làm được một sân gốc cùng kiểu. Chỉ học cơ chế, không chép bố cục, ảnh hay tên (theo [skill map](../skills/skyline-map-design/SKILL.md) mục 1). Đã dựng khối hai hướng và đo bắn chéo tầng ([mục dưới](#bắn-chéo-tầng-2026-12-15)). Người dùng chê đường dây còn thô cứng, cần làm lại trước khi chọn hướng ([mục cuối](#việc-còn-mở-dây-thô-cứng)). Chưa chơi thử.

Nguồn: DDTank41 `7fcb552`, `Tank.Request/LoadMapsItems.xml` (ID 1024, `Type=2`, 2100×817) và mặt nạ `Fighting.Service/bin/Debug/net48/map/1024/{fore,dead}.map` (bit, tiêu đề 8 byte, hàng `W/8+1` byte). Số đo là mặt nạ va chạm, không xem ảnh nền.

## Số đo

| Lớp | Pixel đất | Nội dung |
| --- | --- | --- |
| `fore.map` (khoét được) | 251 870 (14,7%) | Một khối nối liền: hai trụ ngoài x 112–2000, một trụ giữa quanh x 1050 (dày ~100 px, cao tới đáy), ba dây võng giữa các trụ |
| `dead.map` (bất hoại) | 10 884 (0,6%) | Bốn đảo nhỏ rộng 126–138 px, dày 29–42 px, đối xứng gương, nằm y 669–733 ở chân dây dưới |

Ba dây, tầng cách nhau khoảng 187 px theo chiều dọc, **dày 16–17 px** ở phần dây trơn, dày hơn (24–60 px) ở chỗ gần trụ. Mỗi nửa dài ~900 px, võng sâu ~150 px (từ y 164–197 ở trụ xuống y 340–345 giữa nhịp). Hai nửa đối xứng gương qua trụ giữa. Dưới dây dưới là hư không tới đáy sân (817 px).

## Cơ chế rút ra

1. **Sàn mỏng khắp nơi.** Dây dày 17 px: theo bảng độ dày sàn của skill, **một hố r28 là rơi**. Mọi phát bắn trúng dây đều có thể cắt đường.
2. **Ba tầng, ba độ cao.** Người đứng tầng nào cũng bắn xuống hoặc lên tầng khác. Khác Đền và Tàu (một tầng chính).
3. **Dây võng.** Mặt đi được dốc liên tục (độ dốc lớn nhất ~20°, trong `MAX_CLIMB` 7 px mỗi cột 4 px), nên bắn phải tính cả dốc của chỗ đứng.
4. **Đảo bất hoại ở chân dây dưới** làm chỗ đứng an toàn cho cả hai phía, chống việc cắt hết sàn ngay phát đầu.
5. **Trụ giữa dày là vật chắn** buộc bắn vòng trên đỉnh hoặc xuyên khe giữa các dây.

## So với Skyline

| Mục | Dây điện | Skyline hiện hành | Hệ quả |
| --- | --- | --- | --- |
| Cỡ sân | 2100×817 | 1440×810 (D1) | Giữ cao 810, rút rộng: mỗi nhịp ~560 px thay 900 |
| Số tầng | 3 | 1–2 | Cần kiểm tầm bắn giữa tầng bằng `MatchRules` |
| Sàn | 17 px | 32–90 px | Bảng độ dày: chọn 24–32 px để một hố không rơi, hai hố rơi |
| Rơi khỏi đáy | thua | thua (`_settle`) | Khớp |

## Hướng triển khai (đề xuất, chờ người dùng chốt)

1. **Chốt cỡ và số tầng** trước khi dựng khối: 1440×810, hai hay ba tầng, một trụ giữa hay hai cột chia ba nhịp.
2. **Claude dựng khối** `dung-bo-cuc.py`: dựng nửa trái rồi lật gương alpha. Dây là đường võng dày 24–32 px (không phải 17, để khớp bảng độ dày). Đảo bất hoại ở hai chân. Điểm đứng x 200 và 1240 trên tầng giữa hoặc đảo.
3. **Công cụ và đo:** `alpha_to_terrain.py` phải 0 lỗi (khe ≥ 20 px, dốc 4 px mỗi cột); `do-luot.gd` đo lệch lực ≤ 2%, đi bộ, ca khoét một và hai hố trên dây.
4. **Rủi ro cần đo:** dây võng quá thoải thì đạn lướt dọc mặt dây; vật chắn giữa quá cao làm 1v1 thành bắn vòng bắt buộc; rơi quá dễ làm trận kết thúc sớm.
5. **Codex vẽ tranh** (dây cáp, sứ cách điện, trụ) theo brief chép khuôn `BRIEF-CODEX-TAU.md`; hai cổng duyệt; tích hợp theo mục 7 của skill (cần thêm `Id` ở cuối enum, hiện còn `WIND_TEMPLE`, `SKYTRAIN`).

Không làm trước khi người dùng chốt bước 1. Trạng thái đóng băng mở rộng ở [STATUS](../STATUS.md) ưu tiên hoàn thiện cơ chế trận: sân mới là việc tùy chọn.

## Đã dựng khối (2026-12-15)

Chốt: ba tầng, một trụ giữa. Hồ sơ ở `captures/2026-12-15/sd-09-map-day-dien/out/day-dien/a/` (không commit ảnh; commit script, `GHI-CHU.md`). Lần đầu dây dày 28 px (sau đổi 18 px, xem mục dưới), võng 150 px, tầng cách 190 px, mảng bất hoại ở tầng dưới, điểm đứng tầng 1.

| Đo | Kết quả |
| --- | --- |
| Công cụ `alpha_to_terrain.py` | 0 lỗi, 810 + 182 Rect2 |
| Lực trúng 45° | 48% gió 0, 44% gió xuôi 4, 52% gió ngược 4; lệch hai phía ≤ 1% |
| Đi bộ tới trụ giữa | 2,0 lượt thể lực, chặn ở trụ |
| Khoét r28 trên dây | một hố tụt 22 px; hai hố chồng rơi xuống tầng kế |


## Bắn chéo tầng (2026-12-15)

Người dùng chốt dây **18 px**. Một hố r28 trên dây tầng 1 hoặc 2 làm rơi xuống tầng kế, không ra khỏi sân. Mảng bất hoại tầng 3 giữ nguyên. Công cụ 0 lỗi, mốc 45° vẫn 48/44/52%, lệch hai phía 1%.

`do-cheo-tang.gd` quét góc 15–85°, lực 0–100%, gió 0 và ±4, 9 cặp tầng, người bắn ở x 200 và 400. Số cặp góc-lực trúng ở gió 0:

| Cặp tầng | Hướng A: trụ giữa đặc tới đáy | Hướng B: trụ giữa chỉ ở tầng 1 |
| --- | --- | --- |
| 1 ↔ 1 | 120, góc 15–80° | 120, góc 15–80° |
| 2 ↔ 2, 3 ↔ 3 | 0 | 19 ở x 200 (góc 15–20°), 59 ở x 400 (góc 15–50°) |
| 2 → 1, 3 → 2 | 0 | 8 ở x 400 (góc 20–25°) |
| Tầng trên → tầng dưới | 0 | 0 |

Hướng A: dây tầng trên chặn phát lob, trụ đặc chặn phát thẳng, người rơi xuống tầng 2–3 không bắn được và không bị bắn. Hướng B mở cùng tầng nhưng cửa hẹp. Claude đề xuất B, **người dùng chưa chọn**.

Chưa giải thích: một hố ở dây tầng 3 đoạn dốc (x 1330) không làm rơi, chân còn ở y 602; nghi mẩu dây dốc còn lại sau khoét.

## Việc còn mở: dây thô cứng

**Phản hồi người dùng (2026-12-15):** dây điện của Skyline còn thô cứng, thiếu mềm mại. Ghi lại, **chưa sửa**.

Nguyên nhân đo được trong `dung-bo-cuc.py`:
- Đường dây ghép 6 đoạn, mỗi đoạn làm trơn bằng smoothstep riêng, nên độ dốc về 0 ở mọi điểm nối. Mỗi nhịp có 5 chỗ phẳng (x 212, 328, 448, 552, 624 ở nửa trái) xen đoạn dốc, đọc thành dây gợn khúc thay vì một đường võng.
- Dốc lớn nhất 1,02 (≈ 45°) ngay sát trụ ngoài rồi gãy sang phẳng: dây trông như bị bẻ, không như dây chùng.
- Độ dày tính theo phương dọc, đầu dây cắt vuông vào trụ, không có chỗ bám (sứ, kẹp), nên chỗ nối trụ cứng.

Hướng sửa khi làm:
1. Thay chuỗi đoạn bằng **một đường võng liên tục** cho mỗi nhịp: dây xích (catenary) hoặc spline bậc ba có đạo hàm liên tục, hai đầu treo khác độ cao. Độ dốc chỉ đổi dấu một lần mỗi nhịp (ở điểm thấp nhất).
2. Đo được: độ dốc đổi dấu đúng một lần mỗi nhịp; chênh độ dốc giữa hai cột 4 px liền nhau ≤ 0,15; dốc lớn nhất ≤ 0,8 để vẫn leo được.
3. Độ dày lấy theo pháp tuyến, đầu dây loe nhẹ vào trụ.
4. Dựng lại cả hai hướng, chạy lại `alpha_to_terrain.py`, `do-luot.gd`, `do-cheo-tang.gd`; trình lại tờ tổng quan rồi mới chọn A hay B.
5. Phần mềm mại của nét vẽ (dây cáp tròn, bóng, độ chùng) là việc của Codex ở bước tranh; brief phải ghi yêu cầu này.

Tên sân vẫn là tên tạm, trùng tên map DDTank; cần đặt tên gốc trước khi viết brief cho Codex.
