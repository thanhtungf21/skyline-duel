# Brief: SD-11 · MB-23 · D2 · Chốt skeleton trận v2

Từ dummy D1 đã duyệt, chốt **skeleton trận v2** ở cỡ thân **0,72**. Skeleton này thay khung T3r. Nó gồm góc từng dáng, độ dài xương, gốc cổ, neo đầu, và các mốc khớp với hợp đồng cầm vũ khí: nắm MB-19, điểm nhả MB-21, điểm phóng luật. D3 sẽ đọc thẳng tệp này để dựng `equipment/battle_dummy.gd`. [Kế hoạch MB-23](../../../docs/plan/sd-11-mb23-nhan-vat-tran.md), bước D2.

Làm trên worktree `/home/f1/Documents/dev/skyline-duel-mb23-dummy`, nhánh `sd-11/mb23-dummy`. Nhánh phải chứa `dev` từ `6c80749` trở về sau, vì huy hiệu máu đã nằm dưới chân. Kiểm bằng `git merge-base --is-ancestor 6c80749 HEAD`. Nếu chưa chứa thì **dừng và báo**, không tự merge.

Trình xong thì **dừng**, chờ duyệt. Không sang D3.

## 1. Đã chốt trước D2

| Mã | Quyết định | Hệ quả cho D2 |
| --- | --- | --- |
| Q1 | Cỡ thân 0,72 so với NV0d | Chỉ dựng mức 0,72. Bỏ 0,60, 0,85 và nhánh đặc biệt dùng `xuong` của T3r ở 0,60 |
| Q4 | Huy hiệu và thanh máu nằm dưới chân (SD-02, đã vào `dev`) | Bỏ phép đo khoảng hở đến dải máu. Vẫn đo phần vượt trần hitbox để tham khảo |
| Tóc nữ | **(b)**: ở D4, đuôi tóc ngang được rút hoặc cắt sao cho không vượt đường tì ở mọi dáng. Neo đầu giữ nguyên | D2 không sửa sprite đầu. D2 đo **giới hạn tóc** cho D4 (mục 3.4) |
| Q6 | Dummy là bước đo tạm | Skeleton là dữ liệu. Thân khối vẫn chỉ để chụp |

## 2. Đọc trước

- [Tờ trình D1](out/d1/GHI-CHU-D1.md), số đo `out/d1/godot/so-do-chup.json`, neo đầu `out/d1/nguon/neo.json`.
- `tools/captures/sd11_mb23_dummy.gd`: lớp `Dummy`, FK, `build`, `head_bounds`.
- SK1 `captures/2026-12-17/chibi-v2/out/sk1/skeleton-tran.json`. Đọc khối `runtime`: `hitbox_xywh_world`, `ground_sink`, `neck_body_world`, `head_seat_world`, `shoulder_hold_world`, `arm_MB19_nominal_H`, `aim_fist`, `launch_default`, `launch_from_catalog`, `throw_release_MB21_pilot`, `kneel_over_head`. Đọc thêm `layers_back_to_front` và `frame_rules`.
- `equipment/battle_avatar.gd`: `fixed_pose()`, `_hand_pose()`, `kneeling_throw()`, `visual_feet()`. `equipment/hand_layer.gd`: `fist()`, `throw_release()`. `battle/match_rules.gd`: `muzzle_at()`, `ground_contact()`, `HITBOX`.
- [MB-19](../../../docs/plan/sd-11-model-b-migration.md#mb-19--lớp-tay-đè-theo-cơ-chế-ném-và-bắn) và MB-21 trong kế hoạch Model B.

## 3. Việc cần làm

### 3.1 Sửa kịch bản

Sửa `tools/captures/sd11_mb23_dummy.gd` thành bản D2. Không tạo kịch bản thứ hai.

- Chỉ giữ mức 0,72. Mọi đốt `co`, `than`, `dui`, `cang_chan`, `ban_chan` = `xuong_nv0d × 0,72`. Tay, nắm, giày và bề dày giữ như T3r.
- Đọc góc từ tệp skeleton v2 (mục 3.3) khi tệp có, không đọc `dang` của T3r. Nhờ vậy D3 và kịch bản dùng chung một nguồn.
- Đầu dùng `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` và gọi `image.generate_mipmaps()` trước `ImageTexture.create_from_image`. Đặt filter trên chính đầu hoặc trên một node con, **không** đặt trên `arena`, để nền sân giữ nguyên như trong trận. Ảnh rig hiện hành và ảnh dummy phải dùng cùng một filter cho nền.
- Thêm bản **có vũ khí**: vẽ dummy rồi gọi đường vẽ tay và vũ khí MB-19/MB-21 của rig hiện hành tại `fixed_pose()` (lớp tay đè lên dummy, như phương án Q2 (a)). Vẽ thân bằng cách khác đều không tính.

### 3.2 Gắn tay vào hợp đồng cầm

Mỗi vũ khí có một dáng cầm. Lấy dáng từ dữ liệu, không đoán:

| Vũ khí | Cách xác định dáng | Dáng dummy |
| --- | --- | --- |
| Pháo (`weapon_cannon`) | `hold.hand.action` không phải `throw`, khung `ban_ngam` | `nam_cam` |
| Sấm Sét (`weapon_lightning`) | Theo `hold` trong catalog, ghi lại khung dùng | `nam_cam` hoặc `nua`, ghi lý do |
| Boomerang (`weapon_boomerang`) | Ném không quỳ, khung `nem_ngam` | `nua` |
| Lu Gạch (`weapon_brick`) | `kneeling_throw()`, khung `nem_ngam_nua` | `quy` |

Với từng cặp, ở cả hai ghế, hai hướng và hai sân:

- **Nắm:** khớp `nam_g` của dummy (đã qua `ground_contact` và hướng) so với `fixed_pose().fist` của rig. Ngưỡng **≤ 0,5** đơn vị trận.
- **Vai:** `vai_g` so với `shoulder_hold_world`. Ghi độ lệch, không đặt ngưỡng.
- **Điểm phóng:** `MatchRules.muzzle_at()` phải bằng mốc ghi trước khi thay rig. Đây là phép kiểm luật. Ghi rõ trong tờ trình rằng phép này **không** đo dummy.
- **Điểm nhả MB-21** (chỉ Lu Gạch): điểm nhả `throw_release` so với nắm của dummy ở khung nhả.

Nắm lệch quá 0,5 thì chỉnh **góc tay gần** (`tay_g`) của dáng đó. Chỉnh bằng IK hai đốt: giữ `bap_tay` 0,19 và `cang_tay` 0,21, chọn nghiệm khuỷu nằm dưới đường vươn như SK1 `than_cam_sung`. Nếu nắm nằm ngoài tầm với `max_reach` 0,4 H tính từ vai, đừng kéo dài tay. Chỉnh `than` hoặc `co` của dáng, tối đa ±10°, rồi ghi lại. Không đổi `launch_point`, `fixed_pose`, catalog hay luật.

Chỉnh xong thì kiểm lại các lỗi rõ của D1 brief: đầu cắm xuống sàn, tay xuyên thân, gối thủng sàn.

### 3.3 Tệp skeleton v2

Ghi `captures/2026-12-18/mb23-tran/out/d2/skeleton-tran-v2.json`, gồm:

- `id`, `status: "D2_draft"`, `body_scale: 0.72`, `H_world: 33`, `axes`. Gốc ở hông, y hướng xuống, quay phải. Ghi thêm phép dời đặt đáy lên đường tì.
- `lengths_H`: mọi đốt, kèm nguồn của từng đốt (`xuong_nv0d × 0,72` hoặc giữ T3r).
- `be_day`, `giay`, `nam_tay`.
- `head`: tọa độ neo trên C0a 4× của nam và nữ, `pivot = goc_co`, tỉ lệ vẽ 0,25.
- `poses`: với mỗi dáng `nam_cho`, `bo_a`, `bo_b`, `nam_cam`, `nua`, `quy`, ghi góc (`than`, `co`, `dau`, `tay_g`, `tay_x`, `chan_g`, `chan_x`), khớp FK theo H sau khi dời lên đường tì, và hình bao thân.
- `weapon_fit`: mỗi vũ khí ở mục 3.2 ghi dáng, `fixed_pose().fist`, `nam_g`, độ lệch, góc tay đã chỉnh.
- `layers_back_to_front`: rút gọn từ SK1 như D1.
- `changed_from_T3r`: danh sách góc đã đổi, kèm cũ, mới và lý do.

Không ghi vào `equipment/`. D3 mới chuyển tệp vào code.

### 3.4 Giới hạn tóc cho D4

Đầu nữ C0a vượt đường tì ở các dáng thấp. Với mỗi dáng, xoay đầu theo `dau` và tìm **đường cắt tóc**: trong tọa độ PNG 4× của đầu nữ, vùng alpha nằm dưới đường tì cộng `ground_sink` 2,0 đơn vị. Ghi đường này thành đa giác trong JSON (`hair_floor_limit`) và vẽ nó lên `dau-gioi-han-toc.png` (đầu 4×, tô đỏ phần phải rút ở từng dáng). Làm cả với đầu nam để chắc là không có phần vượt. **Không** sửa `dau-nu-4x.png`.

### 3.5 Dốc 38°

Hiện cả thân xoay theo `ground_contact`, nên dáng nửa và quỳ trên dốc Đền Đỉnh Gió trông như sắp ngã. Chụp hai bản cho `nua` và `quy` trên dốc, cả hai hướng:

- **(a)** Như hiện tại: cả thân xoay theo dốc.
- **(b)** Chỉ chân theo dốc. Hông giữ chỗ tì, thân dựng thẳng đứng bằng cách bù góc `than` và `co` theo độ dốc. Nắm phải về đúng chỗ của `fixed_pose().fist` đã xoay theo dốc, như `muzzle_at`, ≤ 0,5.

Ghi độ lệch nắm của (b). Nếu (b) cần đổi luật hoặc `fixed_pose`, ghi lý do và để mở. Chỉ đề xuất.

## 4. Chụp

```sh
tools/capture-script.sh res://tools/captures/sd11_mb23_dummy.gd captures/2026-12-18/mb23-tran/out/d2/godot
```

- Tàu Mây và Đền Đỉnh Gió giữ vị trí ghế như D1. Chụp 960 × 540 và 640 × 360. Ở Đền chụp hai hướng.
- Mỗi dáng chụp ba bản: có chỉ dẫn, sạch, có vũ khí. Riêng bản có vũ khí chỉ chụp cho bốn cặp ở mục 3.2.
- Mỗi cặp vũ khí chụp thêm một ảnh **chồng**: rig hiện hành mờ 50% đè lên dummy cùng chỗ, có dấu nắm của rig (vàng) và của dummy (lam).
- Tên tệp: `<san>-<nn>-<dang>[-<vu-khi>][-quay-trai][-sach|-vu-khi|-chong][-doc-a|-doc-b]-<960|640>.png`.

## 5. Tờ trình (`captures/2026-12-18/mb23-tran/out/d2/`)

Tờ ghép dựng bằng PIL, nền sáng. Ảnh Godot dán nguyên pixel. Phóng to thì dùng nearest.

| Tờ | Nội dung |
| --- | --- |
| `sau-dang-960.png`, `sau-dang-640.png` | Sáu dáng ở mức 0,72, bản có chỉ dẫn, Đền hai hướng và Tàu Mây |
| `vu-khi.png` | Bốn cặp vũ khí–dáng: bản có vũ khí, bản chồng, ô phóng 4× quanh nắm, ghi độ lệch |
| `doc.png` | `nua`, `quy` trên dốc, bản (a) cạnh bản (b), hai hướng |
| `dau-gioi-han-toc.png` | Mục 3.4 |
| `skeleton-tran-v2.json` | Mục 3.3 |
| `godot/` | Mọi ảnh Godot gốc và `so-do-chup.json` |
| `dung-to.py` | Script dựng tờ |
| `GHI-CHU-D2.md` | Mục 6 |

## 6. Ghi chú phải có (`GHI-CHU-D2.md`)

1. Bảng độ dài đốt ở mức 0,72, kèm nguồn từng đốt.
2. Bảng góc sáu dáng. Góc nào đổi so với T3r thì ghi cũ, mới và lý do.
3. Bảng vũ khí: dáng, khung, độ lệch nắm hai ghế × hai hướng × hai sân, độ lệch vai, điểm nhả (Lu Gạch). Ghi đạt hoặc chưa đạt với ngưỡng 0,5.
4. Phép kiểm `muzzle_at` và `fixed_pose`, ghi rõ đó là phép kiểm luật, không đo dummy.
5. Hình bao từng dáng: cao, phần vượt trần hitbox 42, và phần tóc nữ vượt đường tì (trước khi cắt).
6. Giới hạn tóc cho D4: dáng nào phải rút, rút bao nhiêu px trên PNG 4×.
7. Dốc: (a) so với (b), độ lệch nắm của (b), (b) có cần đổi luật không. Đề xuất một bản.
8. Đề xuất: skeleton v2 sẵn để D3 dùng chưa, còn điểm nào người dùng phải chọn.
9. Danh sách tệp đã sửa.

## 7. Ràng buộc

- Chỉ sửa `tools/captures/sd11_mb23_dummy.gd`, `captures/2026-12-18/mb23-tran/out/d2/`, và các dòng D2 trong `docs/plan/sd-11-mb23-nhan-vat-tran.md` và `docs/STATUS.md`. **Không sửa** `battle/`, `equipment/`, `ui/`, `art/`, `tests/`. Cảnh chơi mặc định không đổi.
- Không commit, không push, không merge.
- Không đọc, nạp hay chép từ `archive/`, `art/archive/`. Chạy `python3 -I tools/check_archive_refs.py` và `tests/ui_smoke_battle.gd` trước khi trình.
- Chụp trên màn hình ảo. Không mở cửa sổ game trên desktop. Thiếu Xvfb thì dừng và báo.
- Không sinh ảnh bằng ImageGen.
- Trình xong thì dừng, liệt kê các điểm cần người dùng chọn.
