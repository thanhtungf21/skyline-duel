# Brief: concept nhân vật trận chibi v2, bản ngang và dáng trận (SD-11 · MB-23 · C0)

> **2026-12-18: bỏ C0b, C0c.** Tỉ lệ trận và dáng trận làm bằng dummy trong Godot ([kế hoạch MB-23](../../../docs/plan/sd-11-mb23-nhan-vat-tran.md), bước D1). C0a chốt ở đầu ngang có tóc; đầu trọc, chớp mắt dời sang D4. Phần C0b, C0c dưới đây chỉ giữ để tra.

Nhân vật trên sân đấu đang vẽ bằng rig Model B cũ. Avatar ngoài trận đã chuyển sang chibi v2: đầu NV0e V3, thân NV0d, chỉ có chính diện. Đợt này thiết kế **bản ngang** của model v2 rồi đưa vào **dáng trận**. Sau khi duyệt, Claude bóc tách concept thành dummy để đo khung (không thuộc brief này).

Kế hoạch tổng: [MB-23](../../../docs/plan/sd-11-mb23-nhan-vat-tran.md), bước C0a, C0b, C0c.

**Chỉ concept, cổng A.** Không cắt lớp ingame, không mở Godot để tích hợp. Không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`, `docs/`. Không xóa hay ghi đè tệp trong các thư mục `out/` của đợt trước. Mọi kết quả ghi vào `captures/2026-12-18/mb23-tran/out/`.

**Ba chặng, dừng ở mỗi chặng.** Trình người dùng và chờ trả lời. Sửa theo góp ý tới khi được duyệt rồi mới sang chặng sau.

1. **C0a · Bản ngang chuẩn** (cổng A1): model v2 quay ngang, tỉ lệ avatar.
2. **C0b · Tỉ lệ trận** (cổng A2): bản ngang đã duyệt ở ba mức thân. Người dùng chọn một mức.
3. **C0c · Dáng trận** (cổng A3): sáu dáng ở mức đã chọn, ghép vào sân.

Cổng B (lớp ingame) làm ở bước D4 bằng brief riêng, sau khi skeleton trận v2 đã chốt.

## 1. Đọc trước

- `docs/design/chibi-v2-quy-chuan.md`: khung tranh, mốc, đốt chi, nét (viền ngoài 7–11 px, nét trong 4–7 px canvas), ngưỡng chi tiết, mục 7 "Kiểm trước khi trình". **Đây là luật chính.**
- `docs/design/chibi-v2.md`: quyết định đã chốt, luật avatar và trận, mục [Dummy trận NV2](../../../docs/design/chibi-v2.md#dummy-trận-nv2).
- `captures/2026-12-17/chibi-v2/out/sk1/PHAN-TICH.md` mục 3: mặt B ngang, xương thân theo H, góc từng dáng, độ đọc ở cỡ chơi, lớp trận.
- `docs/workflow/asset-requests.md` (hai cổng duyệt) và `docs/workflow/brief-tai-san-hinh.md`.

## 2. Nguồn

| Tệp | Dùng làm |
| --- | --- |
| `captures/2026-12-17/chibi-v2/out/nv0e-v3/ghep-lai-nam.png`, `ghep-lai-nu.png` | **Model chuẩn chính diện.** Tóc, mắt, màu da, bảng màu, đồ nền phải khớp bản này |
| `captures/2026-12-17/chibi-v2/out/nv0e-v3/` (tóc trước/sau, trọc, mắt, miệng) | Hình khối tóc và mắt để chuyển sang ngang |
| `captures/2026-12-17/chibi-v2/out/nv0d/` | Thân và đồ nền: nam áo phông, nữ áo phông và váy |
| `captures/2026-12-17/chibi-v2/out/sk1/khung-mat-tran.png`, `skeleton-tran.json` | Mốc mặt B ngang (mắt gần, tai, cổ) và xương thân trận |
| `captures/2026-12-17/chibi-v2/out/nv0b-v2/dau-ngang-nam.png`, `dau-ngang-nu.png`, `dang-tran-*.png` | **Chỉ tham khảo cách vẽ ngang của phong cách.** Đầu và thân bản này lệch NV0e/NV0d: không chép tóc, mặt, tỉ lệ |
| `captures/2026-12-17/chibi-v2/nv2/dummy/` | Ảnh sân ở cỡ chơi: rig hiện hành (`tau-hien-tai-*.png`) và dummy T3r (`tau-dummy-*.png`, `den-*.png`) |
| `tools/captures/sd11_nv2_dummy.gd` | Kịch bản chụp Arena để lấy nền sân, hitbox, điểm phóng |

Ảnh trong `captures/` không commit. Máy khác chụp lại sân bằng:

```bash
tools/capture-script.sh res://tools/captures/sd11_nv2_dummy.gd captures/2026-12-17/chibi-v2/nv2/dummy
```

Chỉ dùng ảnh của dự án. Không đưa ảnh Gunny hay `tham-chieu/` vào ImageGen.

## 3. Quy ước chung

- Quay mặt **sang phải**, đúng ba phần tư rất hẹp hoặc ngang hẳn như mặt B của SK1: thấy một mắt gần, tai, gáy. Bản quay trái do game lật gương, không vẽ.
- Canvas C0a **1200 × 1800**, nền trong suốt, **cùng mốc dọc với chính diện V3**: đỉnh sọ y200, cằm y702 (nam) và y701 (nữ), đế y1560. Hai bản đặt cạnh nhau phải trùng các đường này.
- Nét, độ đậm và cách tô như NV0e V3. Không thêm chi tiết dưới ngưỡng 18 px canvas.
- Nhãn, đường mốc, hitbox, thước và số đo **vẽ đè bằng script PIL**, không để ImageGen vẽ chữ hay số.
- Mỗi chặng ghi `PROMPTS.md` (prompt đã dùng) và `GHI-CHU-CONG-A.md` (tờ đã trình, số đo, chỗ chưa đạt, câu hỏi cho người dùng).

## C0a · Bản ngang chuẩn

Thư mục `out/c0a/`.

| Tờ | Nội dung |
| --- | --- |
| `ngang-nam.png`, `ngang-nu.png` | Toàn thân đứng ngang, đồ nền, tỉ lệ avatar (cằm–đế ≈ 1,71H). Tay buông tự nhiên, tay xa thấy một phần |
| `dau-ngang-nam.png`, `dau-ngang-nu.png` | Đầu ngang cỡ lớn: có tóc, trọc, chớp mắt. Cùng khung, chồng khít nhau |
| `doi-chieu.png` | Chính diện V3 và bản ngang cạnh nhau, đường ngang qua đỉnh sọ, đường mày, mắt, cằm, vai, thắt lưng, gối, đế (script). Ghi lệch từng đường |
| `thu-nho.png` | Bản ngang thu theo H sọ–cằm = 33 px (960) và 22 px (640), nearest, đặt cạnh rig hiện hành cùng cỡ (cắt từ `tau-hien-tai-*.png`) |

Yêu cầu:

- Tóc ngang giữ đúng khối, màu, mảng sáng của tóc trước và sau V3. Nữ giữ độ dài và kiểu tóc V3.
- Mắt gần theo mặt B: lòng trắng cao 0,23–0,24H, tròng có đốm sáng, mi trên dày như chính diện.
- Thân ngang dày hợp lý với thân chính diện: ngực, lưng, mông, bắp chân không phẳng như giấy.
- Đồ nền: áo phông kem viền xanh mòng két, huy hiệu cánh trên ngực vẫn thấy ở bản ngang; quần short xanh mòng két, thắt lưng nâu khóa vàng, giày xanh đế kem. Nữ váy theo NV0d.

**Dừng ở cổng A1.** Câu hỏi trình kèm: chỗ nào bản ngang phải tự quyết vì chính diện không cho biết (gáy, mặt sau tóc, độ nhô mũi).

## C0b · Tỉ lệ trận

Chỉ làm khi C0a đã duyệt. Thư mục `out/c0b/`.

Đầu giữ nguyên H. Thân và chân rút theo ba mức (cằm–đế so với NV0d):

| Mức | Thân | Cằm–đế xấp xỉ |
| --- | ---: | ---: |
| M1 | 0,6 | 1,03H (mức T3r hiện tại) |
| M2 | 0,72 | 1,23H |
| M3 | 0,85 | 1,45H |

Vẽ lại thân ở từng mức cho cân, không kéo giãn ảnh bằng script.

| Tờ | Nội dung |
| --- | --- |
| `ba-muc-nam.png`, `ba-muc-nu.png` | Đứng ngang ba mức cạnh nhau, cùng đường cằm và đế (script) |
| `ba-muc-nam-cho.png`, `ba-muc-nu-nam-cho.png` | Dáng nằm chờ (dáng nghỉ mặc định của trận) ở ba mức |
| `ghep-san-960.png`, `ghep-san-640.png` | Nằm chờ ba mức ghép vào Tàu Mây (mép toa) và Đền Đỉnh Gió (dốc 38°, quay phải) ở cỡ chơi. Script vẽ hitbox 28 × 42 đơn vị, dải máu và thẻ P1 đúng vị trí trong ảnh sân, đường sàn |

Trình kèm bảng số: cao hình bao từng mức (đơn vị trận), phần vượt trần hitbox, khoảng cách tới dải máu.

**Dừng ở cổng A2.** Người dùng chọn một mức (Q1).

## C0c · Dáng trận

Chỉ làm khi C0b đã chọn mức. Thư mục `out/c0c/`.

Sáu dáng theo cơ chế đang chạy (góc tham khảo ở SK1 mục 3.2):

| Dáng | Dùng khi | Ghi chú |
| --- | --- | --- |
| Nằm chờ | Nghỉ, ngắm chưa tích lực | Vũ khí đeo lưng |
| Bò A, Bò B | Di chuyển, hai pha đảo chi gần/xa | Đế và tay tì sàn |
| Nằm cầm | Bắn (cầm Pháo) | Nắm tay ngang ngực, tay ngắn theo MB-18/19 |
| Nửa | Ném, nhịp lấy đà (cầm Lu Gạch) | Thân nghiêng khoảng 50° |
| Quỳ | Ném, quỳ nhả (cầm Lu Gạch) | Thân dựng gần 90°. Đây là dáng cao nhất |

Được đề xuất thêm **tối đa một** dáng nghỉ khác (ví dụ ngồi) nếu thấy nằm chờ khó đọc ở 640. Ghi rõ là đề xuất, vẽ thêm, không thay dáng nào trong sáu dáng.

| Tờ | Nội dung |
| --- | --- |
| `dang-nam.png`, `dang-nu.png` | Sáu dáng đủ tay, cùng một đầu C0a xoay theo dáng |
| `than-khong-tay-nam.png`, `than-khong-tay-nu.png` | Nằm cầm, nửa, quỳ không tay gần (tay gần do lớp MB-19 vẽ đè trong game) |
| `ghep-san-960.png`, `ghep-san-640.png` | Sáu dáng ghép Tàu Mây sàn phẳng và Đền Đỉnh Gió dốc hai hướng (bản quay trái lật bằng script). Script vẽ hitbox, đường tì, dải máu, thẻ P1, điểm phóng của Pháo và Lu Gạch lấy từ ảnh chụp kịch bản |
| `phuong-an-dai-mau.png` | Dáng quỳ với ba cách xử lý dải máu: nâng dải theo đỉnh hình bao, cho đầu đè dải, hạ dáng quỳ. Vẽ bằng script trên ảnh sân |
| `thu-nho.png` | Sáu dáng ở cỡ 960 và 640, nearest, cạnh rig hiện hành |

Yêu cầu:

- Đầu dùng lại đúng đầu ngang C0a, chỉ xoay và đặt theo gốc cổ. Không vẽ lại mặt mỗi dáng.
- Đáy giày, gối, tay tì chạm đường sàn, không lơ lửng hay lún quá 2 đơn vị.
- Tay ngắn và nắm to như rig hiện hành (khoảng 0,35–0,4H khi duỗi). Không vẽ tay dài.
- Váy nữ không tràn khỏi hình bóng ở bò và nằm cầm.

**Dừng ở cổng A3.** Người dùng duyệt dáng, chọn cách xử lý dải máu (Q4) và quyết dáng nghỉ đề xuất (nếu có).

## 4. Kiểm trước khi trình (mỗi chặng)

- Đo nét bằng `python3 tools/measure_line_width.py <png>`, ghi số vào ghi chú.
- So màu với V3: mẫu màu da, tóc, áo, quần lấy từ `ghep-lai-*.png` bằng script, lệch ΔE nhỏ.
- Pixel gần đen (V < 0,10) dưới 3% mỗi hình.
- Thu nhỏ 1/15 (960) và 1/23 (640) vẫn đọc được hướng mặt, mắt, tóc, màu áo.

## 5. Ràng buộc

- Không chép hình, tên riêng của game khác.
- Không commit. Không sửa số liệu chiến đấu, luật trận, rig hay `catalog.json`.
- Không đọc, nạp hay sao chép từ `archive/` và `art/archive/`.
- Không đổi đầu, mặt, mắt, tóc chính diện NV0e V3. Chỗ nào bản ngang buộc phải khác chính diện thì báo ở cổng.
