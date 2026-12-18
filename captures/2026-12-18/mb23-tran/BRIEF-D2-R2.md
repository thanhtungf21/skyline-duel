# Brief: SD-11 · MB-23 · D2 vòng 2 · Dáng niệm lực quỳ

Vòng 1 ([tờ trình](out/d2/GHI-CHU-D2.md)) đã rà ngày 2026-12-18 và **không duyệt**. Vòng 2 làm lại skeleton trận v2 theo các quyết định mới của người dùng. Phần nào của [brief D2](BRIEF-D2.md) không bị trang này thay thì vẫn giữ: cỡ 0,72, độ dài đốt, neo đầu, filter đầu, ràng buộc ở mục 7.

Làm trên worktree `/home/f1/Documents/dev/skyline-duel-mb23-dummy`, nhánh `sd-11/mb23-dummy`. Trình xong thì **dừng** chờ duyệt, không sang D3.

## 1. Quyết định mới (người dùng chốt 2026-12-18)

| Mã | Quyết định |
| --- | --- |
| Q10 | **Mọi món quỳ khi niệm lực.** Món bắn (`hold.hand.action == "shot"`) cầm vũ khí phía trước như cầm súng, chuẩn là **Sấm Sét**. Món ném (`"throw"`) giơ tay ra sau như đang gồng lực, chuẩn là **Lu Gạch**. Lu Gạch quỳ cả khi ngắm, bỏ đề xuất "nửa khi ngắm". [Chuẩn thiết kế](../../../docs/design/vu-khi-gunny.md#dáng-niệm-lực-chuẩn-sấm-sét-và-lu-gạch-người-dùng-chốt-2026-12-18) |
| — | **Pháo là món ném** (catalog `action: "throw"`), dùng dáng của Lu Gạch. Bảng ở mục 3.2 brief D2 xếp Pháo vào dáng nằm là sai |
| Q9 | **(a)**: cả thân xoay theo `ground_contact`. Bỏ bản (b) |

## 2. Lỗi vòng 1 phải sửa

1. Pháo dùng `nam_cam`, IK bẻ tay gập ngược (góc tay gần 4,61 / 170,3 / 109,18) để chạm nắm rig, tay đè lên thân 52,55 đơn vị². Độ lệch 0,00 vì thế không có giá trị.
2. `_loadout()` đổi Pháo và Boomerang sang `outfit_male_wind_ninja` để né `kneeling_throw()`. Bỏ cách này. Mọi cặp so với rig dùng `Catalog.starter(seat)`, chỉ thay vũ khí.
3. Phép so vai với `shoulder_hold_world` không dùng được, vì đó là vai của dáng đứng cầm. Bỏ.

## 3. Dáng

Skeleton v2 còn **năm dáng** và **một khung nhả**. Bỏ `nam_cam` và `nua`.

| Dáng | Dùng cho | Hình dáng phải đạt |
| --- | --- | --- |
| `nam_cho`, `bo_a`, `bo_b` | Chờ, di chuyển | Giữ góc vòng 1 |
| `quy_ban` | Niệm lực món bắn. Chuẩn Sấm Sét | Quỳ một gối, chân kia chống. Thân dựng, nghiêng tới trước không quá 15°. **Hai tay cầm vũ khí phía trước thân**: nắm gần ngang ngực đến dưới cằm, phía trước đường vai; tay xa đỡ nòng. Cẳng tay không cắt ngang thân, khuỷu nằm dưới đường vươn |
| `quy_nem` | Niệm lực món ném. Chuẩn Lu Gạch, dùng chung cho Pháo và Boomerang | Quỳ như `quy_ban`. **Tay ném giơ ra sau**: nắm gần ở sau đường vai (x nhỏ hơn `vai_g.x`) và cao hơn vai (y nhỏ hơn `vai_g.y`), khuỷu hướng lên, như đang gồng lực. Tay xa duỗi ra trước để giữ thăng bằng. Vật ném ở sau hoặc trên đầu |
| `quy_nha` | Khung nhả MB-21 của món ném | Giữ thân và chân của `quy_nem`, tay ném vung qua đầu ra trước |

Nếu dáng quỳ dựng thẳng vượt trần hitbox 42 quá 15 đơn vị (vòng 1 đo 21,39), thử thêm **một biến thể thấp hơn**, ví dụ ngồi lên gót hoặc thân nghiêng tới. Ghi cả hai biến thể để người dùng chọn.

## 4. Đo

Tất cả số đo ở cả hai ghế, hai hướng, hai sân. Sân đặt ghế như D1. Rig hiện hành dùng `Catalog.starter(seat)`.

### 4.1. Nắm khi niệm lực (`quy_ban`, `quy_nem`)

Dáng ở mục 3 là yêu cầu chính. **Không bẻ dáng** để chạm nắm rig hiện hành. Nắm `fixed_pose()` hiện hành nằm thấp: Sấm Sét ở `ban_ngam` (15,03 / −5,09), món ném ở `nem_ngam` (14,90 / −7,58), Lu Gạch ở `nem_ngam_nua` (15,00 / −10,20). Thân quỳ có thể không với tới.

Ghi với từng vũ khí:

- `nam_g` của dummy, theo tọa độ từ chân đã qua `ground_contact` và hướng.
- Khoảng cách đến `fixed_pose().fist` hiện hành. Không đặt ngưỡng. Đây là độ lệch D3 phải xử lý bằng mốc nắm mới cho rig mới.
- **Nắm đề xuất** cho D3, theo dạng `near_fist` của khung `ban_ngam`, `nem_ngam`, `nem_ngam_nua`. Chỉ ghi vào JSON, **không** sửa `equipment/hand_layer.gd` hay dữ liệu khung.

### 4.2. Nòng Sấm Sét và điểm phóng

Vẽ Sấm Sét tại nắm `quy_ban` theo phép đặt của `_hand_pose()`: góc `hand.angle`, tỉ lệ và `grip` của `HandLayer.held_art()`. Lấy `flash_point` theo phép đặt đó rồi so với `MatchRules.muzzle_at()`. Ghi khoảng cách.

Nếu lệch quá 2 đơn vị, thử chỉnh góc thân hoặc tay trong giới hạn của dáng ở mục 3, rồi ghi số tốt nhất. Không đổi `launch_point`. Nếu vẫn lệch thì ghi rõ D3 cần đổi `launch_point`, để người dùng quyết vì đó là đổi luật.

Với món ném, chỉ ghi khoảng cách từ vật ném tới điểm phóng. Đạn bay từ khung nhả, không bay từ khung gồng.

### 4.3. Khung nhả (`quy_nha`)

So nắm gần với nắm của rig ở khung nhả (vòng 1 là `nem_nha_nhom`, (11,30 / −24,00)). Ngưỡng **≤ 0,5**, chỉnh bằng IK như brief D2. Ghi thêm khoảng cách tới `HandLayer.throw_release()`.

### 4.4. Kiểm luật

Giữ phép kiểm `muzzle_at()` và `fixed_pose()` của vòng 1 (32/32), ghi rõ là phép kiểm luật, không đo dummy.

### 4.5. Hình bao và tóc

- Với năm dáng và `quy_nha`: cao, phần vượt trần hitbox 42, diện tích tay đè thân.
- Làm lại `hair_floor_limit` và `dau-gioi-han-toc.png` (mục 3.4 brief D2) cho năm dáng. Không sửa `dau-nu-4x.png`.

### 4.6. Dốc

Chỉ chụp (a). Dùng `quy_ban` và `quy_nem` ở ghế dốc Đền Đỉnh Gió, hai hướng. Kiểm gối và giày không lơ lửng, không lún quá `GROUND_SINK`.

## 5. Kịch bản và chụp

- Sửa `tools/captures/sd11_mb23_dummy.gd`, không tạo kịch bản mới. `DRAFT` trỏ tới `out/d2-r2/skeleton-tran-v2.json`.
- **Bản có vũ khí:** vẽ art vũ khí tại nắm của dummy theo phép đặt `_hand_pose()` (mục 4.2), dùng hình cầm `held` hoặc `held_pow` nếu catalog có. Không dùng lớp tay rig đè lên, vì lớp đó vẽ ở nắm cũ. Code này chỉ nằm trong kịch bản chụp.
- **Bản chồng:** rig hiện hành mờ 50% ở dáng ngắm thật của nó, dấu vàng là nắm rig, dấu lam là nắm dummy, dấu đỏ là điểm phóng `muzzle_at`.
- Ra `captures/2026-12-18/mb23-tran/out/d2-r2/`. **Giữ nguyên** `out/d2/` để đối chiếu vòng 1.
- Lệnh chụp, cỡ 960 và 640, cách đặt tên như brief D2. Dáng mới dùng số thứ tự `04-quy_ban`, `05-quy_nem`, `06-quy_nha`.

## 6. Tờ trình (`out/d2-r2/`)

| Tờ | Nội dung |
| --- | --- |
| `nam-dang-960.png`, `nam-dang-640.png` | Năm dáng và `quy_nha`, bản có chỉ dẫn, Tàu Mây và Đền hai hướng. Thêm biến thể thấp nếu có |
| `vu-khi.png` | Sấm Sét `quy_ban`; Lu Gạch, Pháo, Boomerang `quy_nem` và `quy_nha`. Mỗi cặp có bản vũ khí, bản chồng, ô phóng 4× quanh nắm, ghi số mục 4.1–4.3 |
| `doc.png` | Mục 4.6 |
| `dau-gioi-han-toc.png` | Mục 4.5 |
| `skeleton-tran-v2.json` | Như mục 3.3 brief D2. Thêm `aim_rule` (Q10), `proposed_near_fist` theo khung, `muzzle_check` của Sấm Sét. Bỏ `slope_experiment` |
| `godot/`, `dung-to.py`, `GHI-CHU-D2-R2.md` | Ảnh gốc và `so-do-chup.json`, script dựng tờ, ghi chú |

`GHI-CHU-D2-R2.md` gồm: bảng góc năm dáng và `quy_nha` (ghi đổi so với vòng 1), bảng số mục 4.1–4.3 theo từng ô, kiểm luật, hình bao và biến thể thấp, giới hạn tóc, dốc (a). Cuối ghi chú liệt kê: skeleton v2 đã sẵn cho D3 chưa, nắm đề xuất có đổi luật không, điểm nào người dùng phải chọn, tệp đã sửa.

## 7. Ràng buộc

Như mục 7 brief D2. Thêm: chỉ sửa dòng D2 trong `docs/plan/sd-11-mb23-nhan-vat-tran.md` và `docs/STATUS.md`. Không sửa mục Quyết định của kế hoạch và không sửa `docs/design/`.
