# Brief lớp tay đè điền sẵn (MB-19)

Dùng khi giao agent khác vẽ hoặc làm lại **lớp tay đè** cho một bộ trang phục và các vũ khí đi cùng. Tay dùng chung theo **cơ chế** (bắn hoặc ném), không vẽ riêng theo từng vũ khí. Số đo, mốc từng khung và cách kiểm nằm trong [hợp đồng lớp tay](../../../design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19). Brief chỉ ghi phạm vi, đầu ra và điểm dừng.

Chép khối dưới vào `captures/<ngày>/<chủ-đề>/BRIEF.md`, thay phần trong `<...>` và xóa mục không dùng. Gửi agent câu: "Đọc `<đường dẫn BRIEF.md>`, làm cổng A, tự kiểm, làm cổng B rồi dừng."

Ví dụ đã điền cho một bộ, một vũ khí ném và một vũ khí bắn: [MB-19 bản 2](../../../../captures/2026-12-11/mb19-tay-de/BRIEF-V2.md) (local).

**Quy tắc chung cho mọi brief tay:**

- Vẽ trên canvas hợp đồng **1480×1000**, chồng lên `mannequin.png` và tay mẫu `mau/`. Không dựng tay bằng hình tròn và dải màu trong Pillow. Pillow chỉ dùng để căn, tách lớp, thu nhỏ và ghép tờ.
- Mỗi khung ba tệp đúng tên kind: `<khung>-gan.png`, `<khung>-xa.png`, `<khung>-ngon.png`. Ba khung `chong_cam`, `nem_nha`, `nem_theo_da` không có `ngon` (30 lớp tất cả). Thêm mặt nạ vải `<khung>-<gan|xa>-vai.png` (trắng là vải) để tô theo bảng màu.
- **Tự kiểm bằng `fit_check`** cho từng lớp. Đạt khi không có `FAIL` hay `WARN`, `nắm` phủ ít nhất 98%, lớp gần có `tay áo` phủ ít nhất 98%. Chép nguyên kết quả vào `KIEM-A.md`. Muốn lệch mốc thì ghi đề xuất, không tự đổi số.
- Tay xa nằm **dưới thân**, sau tay gần. Tay áo bắt đầu từ vai, không bắt đầu giữa ngực.
- Lớp `ngon` là mảng mép nắm ôm qua chuôi, có viền, **không vạch ngón** ([quy tắc tay cầm](../SKILL.md)).
- Tên khung, thời lượng và mốc ném lấy đúng theo `hand.json`. Không thêm hoặc đổi tên khung.

```markdown
# Brief: lớp tay đè cho <bộ trang phục> với <vũ khí ném> và <vũ khí bắn>

<Người dùng muốn gì. Nếu làm lại: bản trước lệch hợp đồng ở đâu, kèm số fit_check.>

Đọc trước: [hợp đồng lớp tay](../../../docs/design/body-size-chuan.md#hợp-đồng-lớp-tay-mb-19),
[kế hoạch MB-19](../../../docs/plan/sd-11-model-b-migration.md#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn),
`docs/skills/skyline-equipment-art/prompts/style-lock.md`.

Bộ kiểm `art/equipment/body/chuan/fit/hand/`: chỉ đọc, không sửa.

## Phạm vi
| Mục | Giá trị |
| --- | --- |
| Bộ trang phục | <tên, số thân, tờ thân cầm `art/equipment/body/chuan/body_<bộ>_hold.png`> |
| Đầu dùng để ghép | <đầu B nam hoặc nữ F2, tóc> |
| Vũ khí ném | <tên, `item_id`, ảnh nguồn, `grip` trong `catalog.json` `art`> |
| Vũ khí bắn | <tên, `item_id`, ảnh nguồn, `grip`, `launch_point`> |
| Pow | <có hoặc không, ảnh nguồn> |
| Thư mục kết quả | `captures/<ngày>/<chủ-đề>/out/` |

Không sửa `art/`, `equipment/`, `battle/`, `ui/`, `tests/`. Không commit, đổi nhánh hay stash.
Không chạy Godot hay xvfb. Được tạo `tools/captures/<tên>.gd`.

## Hai cổng và điểm dừng
1. **Cổng A, concept** (`out/a/`): làm xong, tự kiểm theo tiêu chí A. Đạt thì sang B, không chờ duyệt.
2. **Cổng B, nháp ingame** (`out/b/`): dựng sprite, kịch bản chụp, script đo rồi **dừng**.
   Claude chụp, đo, trình người dùng. Không tự ghi duyệt.
3. **Tích hợp**: brief riêng, sau khi người dùng duyệt cổng B.

## Cổng A
1. `out/a/khung/`: 11 khung × lớp theo `hand.json`, trên canvas 1480×1000, kèm mặt nạ vải.
2. `out/a/kiem/`: ảnh `--preview` của fit_check cho từng lớp.
3. `out/a/bang-mau.json`: ba màu vải (nền, bóng, viền) của <bộ>, màu da của <đầu>.
4. `out/a/01-ghep.png`: <bộ> ở khung ngắm của hai cơ chế, cầm <vũ khí ném> và <vũ khí bắn>,
   hai hướng, ×4 chỗ cầm.
5. `out/a/02-nhip-<vũ khí ném>.png` và `03-nhip-<vũ khí bắn>.png`, kèm GIF: đủ khung từ rút
   đến thu, có hàng Pow. Ném có vệt vung ở khung nhả, bắn có giật 0,06 H và chớp nòng.
6. `out/a/KIEM-A.md`: bảng fit_check 30 lớp và các tiêu chí A bên dưới.

**Tiêu chí A**
- 30 lớp: không `FAIL`/`WARN`; `nắm` ≥ 98%; lớp gần `tay áo` ≥ 98%.
- Nắm rộng ≥ 6 px ở 640×360. Lòng tay chạm chuôi cả hai vũ khí, hai hướng.
- Tay áo khớp nét và màu với thân <bộ>, không có đường nối ở vai.

## Cổng B
7. `out/b/sprite/`: khung tay thu ×0,5 (21,742 px mỗi đơn vị trận, chân tại (174, 457)), thân
   cầm không tay của <bộ>, hai vũ khí. `out/b/than-tay.json` ghi rect, mốc, bảng màu.
8. `tools/captures/<tên>.gd` (bản sao trong `out/b/`): tô vải theo bảng màu trong Godot; tờ ngắm
   960 và 640, hai hướng, góc 15°/45°/78°; dải khung đủ hai cơ chế, có Pow; đường bay 20 bước;
   thước ngắm cung có kim.
9. `out/b/do-ingame.py`: số đo tay theo H, 0 px khác dáng giữa ba góc, lòng tay chạm chuôi,
   đường bay không cắt vũ khí sau điểm phóng và không chạm sàn, thước 0 px chồng nhân vật.
10. `out/b/GHI-CHU-INGAME.md`: điểm phóng (đầu nòng <vũ khí bắn>, mốc ném chung của hợp đồng),
    thời lượng, lệnh chạy cho Claude, điểm người dùng cần xem, dòng "Chờ người dùng duyệt".
```
