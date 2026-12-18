# Brief: SD-11 · MB-23 · D2 vòng 3 · Sửa dáng quỳ

Claude đã rà vòng 2 ([tờ trình](out/d2-r2/GHI-CHU-D2-R2.md)) ngày 2026-12-18. Kết quả: **chưa duyệt**. Vòng 3 chỉ sửa các lỗi ở mục 2. Các phần không được nhắc trong trang này giữ nguyên như [brief D2](BRIEF-D2.md) và [brief vòng 2](BRIEF-D2-R2.md): cỡ 0,72, độ dài đốt, neo đầu, năm dáng cộng khung nhả `quy_nha`, cách đo nắm, kiểm luật 32/32, giới hạn tóc.

Làm trên worktree `/home/f1/Documents/dev/skyline-duel-mb23-dummy`, nhánh `sd-11/mb23-dummy`. Trình xong thì **dừng** chờ duyệt, không sang D3.

## 1. Quyết định mới (người dùng chốt 2026-12-18)

| Mã | Quyết định |
| --- | --- |
| Q10 bổ sung | **Vật ném được phép che mặt.** Khi gồng lực, vật ném (Lu Gạch, Boomerang, Pháo…) giơ lên che mắt hoặc mặt là thiết kế đúng. Không dời nắm ném để tránh mặt, và không coi đây là lỗi. [Chuẩn thiết kế](../../../docs/design/vu-khi-gunny.md#dáng-niệm-lực-chuẩn-sấm-sét-và-lu-gạch-người-dùng-chốt-2026-12-18) |

Ba câu hỏi sau **chưa chốt**. Vòng 3 trình đủ số liệu để người dùng chọn, nhưng **không tự chọn thay**:

- Có đổi `launch_point` của Sấm Sét không (đây là đổi luật).
- Dùng hông chính hay hông thấp.
- Có giữ Q9(a) cho dốc 38° không.

## 2. Lỗi phải sửa

### 2.1. `quy_nem`: tay gồng lực không nhìn thấy

Ở vòng 2, tay gần bị đầu che (nhân vật nam) hoặc bị tóc che (nhân vật nữ). Ảnh chỉ còn thấy tay xa vươn ra trước, nên trông như đang đấm chứ không phải đang ném.

**Yêu cầu:**

- Tay gần (tay ném) phải **đọc được** ở ảnh sạch 960, ở cả hai ghế và hai hướng.
- Đo theo alpha: phần cẳng tay cộng nắm của tay gần **không bị đầu che** phải đạt **≥ 50 %** diện tích của chính nó. Bắp tay được phép bị che.
- Hai cách được phép dùng. Thử cả hai, ghi số của từng cách và chọn cách tốt hơn:
  - (a) Nâng khuỷu, để cẳng tay và nắm ló ra khỏi khối đầu, ở trên đỉnh đầu hoặc sau gáy. Vẫn giữ điều kiện của brief vòng 2: nắm có x < `vai_g.x` và y < `vai_g.y`, khuỷu hướng lên.
  - (b) Chỉ trong `quy_nem`, cho lớp `near_arm` vẽ trên `head`. Nếu chọn cách này, ghi ngoại lệ vào `layers_back_to_front` của JSON dưới dạng `pose_overrides.quy_nem`.
- Vật ném che mặt thì chấp nhận (xem mục 1). Không đổi chỗ vật chỉ để lộ mặt.

### 2.2. `quy_ban`: tay xa không đỡ nòng

Ở vòng 2, góc hai tay gần như trùng nhau, nên hai nắm chồng lên một chỗ. Súng lại kề sát miệng.

**Yêu cầu:**

- Nắm tay xa nằm **trên thân súng, về phía nòng**. Khoảng cách giữa hai nắm, đo dọc theo trục súng, đạt **≥ 0,3 lần chiều dài hình `held`** của Sấm Sét sau khi đã áp tỉ lệ. Nắm xa cách trục súng không quá 2 đơn vị.
- Nắm gần (tay cò) nằm **từ ngang ngực đến dưới cằm, phía trước đường vai**. Toàn bộ hình súng không được đè lên vùng miệng của đầu: lấy hình bao alpha đầu, phần dưới mũi, và đo diện tích giao. Diện tích giao phải **= 0**.
- Vẫn giữ các ràng buộc của vòng 2: thân nghiêng tới không quá 15°, cẳng tay không cắt ngang thân, khuỷu nằm dưới đường vươn.
- Áp cho cả `quy_ban` và `quy_ban_thap`.

### 2.3. `quy_nha_thap`: tay đè thân

Ở vòng 2, cẳng tay và nắm đè lên thân 46,97 đv².

**Yêu cầu:** đưa phần đè xuống **≤ 10 đv²**, ở cả `quy_nha` và `quy_nha_thap`. Nắm khung nhả vẫn phải lệch **≤ 0,5** so với nắm rig ở `nem_nha_nhom`. Nếu không đạt được cả hai điều kiện cùng lúc thì ghi rõ, và trình bản tốt nhất của từng điều kiện.

### 2.4. Dốc: giày và gối còn hở

Ở vòng 2, trên sườn 38,07°, giày gần còn hở tới 3,81 đơn vị.

**Yêu cầu:**

- Hai điểm tì (giày gần, gối xa) phải đạt **hở ≤ 1,0** và **lún ≤ `AvatarRig.GROUND_SINK` (2,0)**, ở dáng `quy_ban`, `quy_nem` và các bản thấp, ghế P1 dốc, cả hai hướng.
- Giữ Q9(a): cả thân xoay theo `ground_contact`. Không quay lại cách (b).
- Được phép chỉnh hai thứ: (1) độ dời cả hình theo pháp tuyến sau khi xoay, (2) góc chân trong phạm vi vẫn đọc là quỳ một gối. Nếu chỉnh góc chân thì ghi đó là **biến thể dốc** của dáng, thêm `slope_variant` vào JSON để D3 đọc. Không sửa dáng trên nền phẳng.
- Nếu phải chỉnh hàm `ground_contact` của game mới đạt, thì **chỉ ghi đề xuất** để D3 xử lý, không sửa code game.

### 2.5. `doc.png` lệch số với ghi chú

Tờ ảnh và bảng mục 6 của ghi chú đang dùng hai phép đo khác nhau (ví dụ −1,9 so với −1,75). Dùng **một** phép đo duy nhất cho cả tờ ảnh và bảng. Ghi định nghĩa của phép đo ngay trên đầu bảng.

### 2.6. Thiếu bước kiểm điều kiện `quy_nem`

Thêm cột kiểm cho mỗi ghế và mỗi hướng: nắm gần có x < `vai_g.x`, nắm gần có y < `vai_g.y`, khuỷu nằm trên vai. Ghi đạt hoặc không đạt, kèm số đo.

## 3. Số liệu để người dùng quyết (không tự chọn)

Ghi các số sau vào mục **Quyết định chờ** của ghi chú.

1. **Điểm phóng Sấm Sét.** Với dáng `quy_ban` mới, tính `launch_point` **đề xuất** (cả bản chính và bản thấp) sao cho đầu nòng nằm trong 2 đơn vị, ở mọi ghế và hướng. Đặt cạnh `launch_point` hiện hành. Ghi thêm độ dịch của điểm xuất đạn và ảnh hưởng tới quỹ đạo: dùng `MatchRules` mô phỏng một phát 45°, lực 50, trên Tàu Mây, ghi điểm rơi trước và sau. **Không sửa** catalog hay `battle/`.
2. **Hông chính và hông thấp.** Lập bảng: chiều cao, phần vượt trần hitbox 42, diện tích tay đè thân, và mục 2.1–2.3 có đạt không, cho từng dáng ở cả hai mức hông.
3. **Dốc Q9(a).** Trình `doc.png` sau khi sửa theo mục 2.4, để người dùng nhìn được độ nghiêng 38° của thân.

## 4. Kịch bản và tờ trình

- Sửa `tools/captures/sd11_mb23_dummy.gd`. `DRAFT` trỏ tới `out/d2-r3/skeleton-tran-v2.json`.
- Ra `captures/2026-12-18/mb23-tran/out/d2-r3/`. **Giữ nguyên** `out/d2/` và `out/d2-r2/`.
- Bộ tờ giống vòng 2: `nam-dang-960.png`, `nam-dang-640.png`, `vu-khi.png`, `doc.png`, `dau-gioi-han-toc.png`, `skeleton-tran-v2.json`, `godot/`, `dung-to.py`, `GHI-CHU-D2-R3.md`.
- Thêm tờ `tay-zoom.png`: ảnh sạch phóng 3× quanh nhân vật, gồm `quy_ban`, `quy_nem`, `quy_nha` ở cả hai mức hông, P1 nam và P2 nữ, Tàu Mây. Ghi số của mục 2.1–2.3 dưới mỗi ô.
- Mỗi ô `vu-khi.png` của `quy_ban` có thêm dấu xanh lá ở nắm tay xa.
- `GHI-CHU-D2-R3.md` có các phần sau:
  - Bảng góc mới và những gì đổi so với vòng 2.
  - Bảng đạt hoặc không đạt cho mục 2.1–2.6.
  - Số liệu mục 3.
  - Kiểm luật 32/32.
  - Danh sách tệp đã sửa.

## 5. Ràng buộc

Giữ như mục 7 của brief D2. Chỉ sửa dòng D2 trong `docs/plan/sd-11-mb23-nhan-vat-tran.md` và trong `docs/STATUS.md`. Không sửa mục Quyết định của kế hoạch, và không sửa `docs/design/`.
