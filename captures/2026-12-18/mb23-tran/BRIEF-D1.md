# Brief: SD-11 · MB-23 · D1 · Dummy thiết kế dáng trận

Dựng dummy nhân vật trận v2 trong kịch bản chụp Arena để chọn **cỡ thân** (Q1) và **sáu dáng**
bằng ảnh Godot thật, có hitbox, dải máu và điểm phóng thật. Dummy là công cụ thiết kế, không phải
tài sản hình: thân khối màu, chỉ đầu là hình vẽ. [Kế hoạch MB-23](../../../docs/plan/sd-11-mb23-nhan-vat-tran.md), bước D1.

Làm trên worktree `/home/f1/Documents/dev/skyline-duel-mb23-dummy` (nhánh `sd-11/mb23-dummy`).
Trình xong thì **dừng**, chờ duyệt. Không sang D2.

## 1. Đọc trước

- [Kế hoạch MB-23](../../../docs/plan/sd-11-mb23-nhan-vat-tran.md): mục 1 (hợp đồng trận), bảng bước, mục 5 (Q1, Q4).
- Kịch bản hiện có `tools/captures/sd11_nv2_dummy.gd` và [ghi chú Dummy trận NV2](../../../docs/design/chibi-v2.md#dummy-trận-nv2): cách thay rig trong Arena, lấy `ground_contact`, `muzzle_world`, chụp hai sân.
- Khung T3r `captures/2026-12-17/chibi-v2/nv2/khung/so-do-T3r.json`: `xuong_nv0d`, `xuong`, `he_so_rut` 0,6, `be_day`, `dang`, `khop_H`, `nam_tay`, `giay`, `tran_hitbox_H`.
- SK1 `captures/2026-12-17/chibi-v2/out/sk1/skeleton-tran.json` (`runtime`, `T3r_body_reference`, `axes`) và `PHAN-TICH.md` mục 3.
- [Quy trình chụp màn hình ảo](../../../docs/workflow/screen-capture.md).

## 2. Đầu vào đầu ngang C0a

Đầu ngang có tóc đã chốt chỉ có ở checkout chính (không commit):

- `/home/f1/Documents/dev/skyline-duel/captures/2026-12-18/mb23-tran/out/c0a/nguon/dau-toc-nam.png`
- `/home/f1/Documents/dev/skyline-duel/captures/2026-12-18/mb23-tran/out/c0a/nguon/dau-toc-nu.png`

Canvas 1200 × 1800, quay phải. Đỉnh sọ y200, cằm y702 (nam) và y701 (nữ), tức H = 502 và 501 px.

Chép hai tệp vào `captures/2026-12-18/mb23-tran/out/d1/nguon/` của worktree. Dùng PIL (Lanczos) cắt theo bao alpha và thu về **H = 132 px** (4× cỡ trận), lưu `dau-nam-4x.png`, `dau-nu-4x.png`. Godot vẽ ở tỉ lệ 0,25, lọc linear, nên H = 33 đơn vị trận.

`captures/` có `.gdignore`: nạp PNG bằng `Image.load_from_file(ProjectSettings.globalize_path(...))` rồi `ImageTexture.create_from_image`, không dùng `load()`.

**Điểm neo đầu.** Đo trên đầu C0a điểm cổ nối đầu (giữa đáy hàm sau, sau tai, ngay trên hàng cằm) và ghi tọa độ px. Đặt điểm này trùng `goc_co` của khung, xoay đầu quanh nó theo `dang.<dáng>.dau`. Đối chiếu với đầu oval cũ (tâm `HEAD_CENTER` (3,3; −14,8) so với `goc_co`). Lệch tâm quá 3 đơn vị thì ghi lại và giải thích.

## 3. Dựng dummy

Thay lớp `Dummy` cũ bằng bản mới. Tạo `tools/captures/sd11_mb23_dummy.gd` từ `sd11_nv2_dummy.gd`, rồi **xóa** `sd11_nv2_dummy.gd` và sửa mọi chỗ dẫn tới nó (`docs/design/chibi-v2.md` mục Dummy trận NV2 ghi là bản cũ và trỏ sang kịch bản mới; các dòng trong kế hoạch MB-23). Không sửa `C0-BRIEF.md`.

### 3.1 Ba mức thân

- Đầu giữ H = 33. Mức thân `k` ∈ {0,6; 0,72; 0,85}: `co`, `than`, `dui`, `cang_chan`, `ban_chan` = `xuong_nv0d × k`. Ở k = 0,6 kết quả phải bằng `xuong` của T3r.
- **Tay giữ cố định** theo hợp đồng MB-19 (`vai`, `bap_tay` 0,19, `cang_tay` 0,21, `nam_tay`) ở cả ba mức.
- Bề dày (`be_day`), giày, nắm tay giữ như T3r ở cả ba mức.
- Tính khớp bằng FK từ góc `dang` và độ dài trên, không dùng `khop_px` dựng sẵn. Kiểm: ở k = 0,6 khớp FK lệch `khop_H` của T3r ≤ 0,01 H. In bảng lệch.
- Sau FK, dời cả hình để đáy capsule thấp nhất chạm đường tì, như kịch bản cũ.

### 3.2 Sáu dáng

`nam_cho`, `bo_a`, `bo_b`, `nam_cam` (Pháo), `nua`, `quy` (Lu Gạch). Góc lấy từ `dang` của T3r, chưa chỉnh. Nếu một dáng ở mức nào đó lỗi rõ (đầu cắm xuống sàn, tay xuyên thân, đầu gối thủng sàn), được chỉnh góc của dáng đó. Ghi góc cũ, góc mới và lý do. Không đổi điểm phóng và dữ liệu cầm cố định: kịch bản cũ đã kiểm hai điều này, giữ nguyên các phép kiểm.

Được đề xuất **tối đa một dáng nghỉ khác**, nếu `nam_cho` khó đọc ở 640. Chụp cùng bộ với sáu dáng, đặt tên `nghi-de-xuat`.

### 3.3 Màu và lớp

- Thân, chi là khối đặc màu ghế. P1 và P2 lấy màu ghế đang dùng ở HUD hoặc Arena (tìm trong `ui/match_hud.gd`, `battle/arena.gd`). Không có thì dùng P1 `#3d7fd9`, P2 `#d9573d`. Chi xa tối hơn chi gần khoảng 35%. Viền khối 0,7 đơn vị, màu tối của màu ghế.
- Thứ tự lớp theo `layers_back_to_front` của SK1, rút gọn: tóc sau (phần của sprite), chi xa, thân, chi gần, đầu. Đầu là một sprite, không tách tóc trước và sau.
- Lớp chỉ dẫn (xương, khớp, hitbox, đường tì, điểm phóng) như kịch bản cũ, bật và tắt được. Mỗi dáng chụp cả hai bản: có chỉ dẫn và sạch.
- P1 dùng đầu nam, P2 dùng đầu nữ. Thêm một bộ đảo (P1 nữ, P2 nam) ở mức thân giữa.

## 4. Chụp

Hai sân, hai cỡ, chụp trên màn hình ảo:

```sh
tools/capture-script.sh res://tools/captures/sd11_mb23_dummy.gd captures/2026-12-18/mb23-tran/out/d1/godot
```

- Đền Đỉnh Gió (dốc) và Đoàn Tàu Mây (P1 ở mép toa): giữ vị trí ghế của kịch bản cũ.
- 960 × 540 và 640 × 360. Cùng vị trí thì chụp thêm một ảnh rig hiện hành.
- Ở Đền Đỉnh Gió chụp cả hai hướng (quay phải, quay trái).
- **Dải máu phải hiện trong ảnh** như trong trận thật. Nếu kịch bản cũ không vẽ dải máu trên đầu, bật nó lên bằng đường vẽ của Arena hoặc HUD, không vẽ giả.

Tên tệp: `<san>-k<060|072|085>-<nn>-<dang>[-quay-trai][-sach]-<960|640>.png`.

## 5. Tờ trình (`captures/2026-12-18/mb23-tran/out/d1/`)

Tờ ghép dựng bằng PIL, nền đặc sáng. Nhãn, số, thước vẽ bằng script. Ảnh Godot dán nguyên pixel, phóng thì dùng nearest.

| Tờ | Nội dung |
| --- | --- |
| `ba-muc-960.png`, `ba-muc-640.png` | Một hàng mỗi mức thân với `nam_cho`, `bo_a`, `quy` trên Tàu Mây (bản sạch), cạnh rig hiện hành cùng vị trí. Có ô phóng nearest 3× quanh nhân vật |
| `sau-dang-k<muc>-960.png`, `sau-dang-k<muc>-640.png` | Mỗi mức một tờ: sáu dáng (cộng dáng nghỉ nếu có), bản có chỉ dẫn, trên dốc Đền Đỉnh Gió, hai hướng |
| `dai-mau.png` | `nua` và `quy` ở ba mức, cắt sát đầu và dải máu, phóng 3×, 960 và 640 |
| `doi-ghe.png` | Bộ đảo P1 nữ, P2 nam ở mức giữa, 960 và 640 |
| `dau-neo.png` | Đầu C0a nam và nữ ở 4×, đánh dấu điểm neo, đỉnh sọ, cằm, kèm ô H = 33 và 22 px nearest |
| `godot/` | Mọi ảnh Godot gốc |
| `nguon/` | Đầu đã cắt và thu |
| `dung-to.py` | Script dựng tờ |
| `GHI-CHU-D1.md` | Mục 6 |

## 6. Ghi chú phải có (`GHI-CHU-D1.md`)

1. Bảng FK ở k = 0,6 so với `khop_H` (lệch lớn nhất).
2. Điểm neo đầu (px trên C0a, đơn vị trận so với `goc_co`), lệch so với đầu oval cũ.
3. Bảng mỗi mức × dáng (sàn phẳng): hình bao x, cao, vượt trần hitbox (`tran_hitbox_H` 1,273 H = 42), khoảng hở từ đỉnh đầu tới mép dưới dải máu (âm là đè).
4. Góc đã chỉnh (nếu có) và lý do.
5. Kết quả phép kiểm điểm phóng và dữ liệu cầm (phải đạt ở cả ba mức).
6. Nhận xét đọc hình ở 640: mức nào phân biệt được bò A với bò B, nằm chờ với nằm cầm, thân có lọt thỏm dưới đầu không.
7. **Đề xuất** Q1 (một mức thân) và Q4 (nâng dải máu theo đỉnh hình bao · cho đè · hạ dáng quỳ) kèm lý do. Chỉ đề xuất, người dùng chốt.
8. Danh sách tệp đã sửa, đã xóa.

## 7. Ràng buộc

- Chỉ sửa `tools/captures/`, `captures/2026-12-18/mb23-tran/out/d1/`, và các dòng tài liệu nêu ở mục 3. **Không sửa** `battle/`, `equipment/`, `ui/`, `art/`, `tests/`. Cảnh chơi mặc định không đổi.
- Không commit, không push.
- Không đọc, nạp hay chép từ `archive/`, `art/archive/`. Chạy `python3 -I tools/check_archive_refs.py` trước khi trình.
- Không mở cửa sổ game trên desktop. Thiếu Xvfb thì dừng và báo.
- Không sinh ảnh bằng ImageGen ở bước này.
- Trình xong thì dừng, liệt kê điểm cần người dùng chọn.
