# MB-13 · Cổng B · Bản nháp ingame

Ngày 2026-12-10, người dùng duyệt cổng A với hai lựa chọn: **tay gập ở khuỷu** (dùng lại hai mảnh tay đã duyệt) và **cấu hình nắm tay B2**. Lựu Đạn chạm nhẹ vào cằm ở 78–90°, đợt này để nguyên. Đợt này không thêm ảnh tay mới, nên không có `tay.json`.

Ảnh dựng bằng `tools/captures/sd11_tay_cam_goc_ingame.gd`, chạy trên màn hình ảo. Rig xem trước dùng lại `RigidRig` của `sd11_tay_cam_goc.gd`. Game chưa đổi gì.

| Ảnh | Nội dung |
| --- | --- |
| `sd11-tay-cam-goc-ingame-960.png`, `-640.png` | Cỡ trận thật. Hàng đầu là bản hiện tại (Pháo). Các hàng sau là R1 cho Pháo, Lựu Đạn và Sấm Sét, mỗi vũ khí nhìn phải và nhìn trái, ở 0°, 15°, 45°, 65°, 78°, 90° |
| `sd11-tay-cam-goc-dai-ngam.png` | Pháo nhìn phải, phóng 2 lần, ngắm từ 15° tới 78°, mỗi 3° một khung. Nắm tay dời đều theo góc, không có chỗ nhảy hình |

## Số đo (đơn vị trận, gốc ở chân, nhìn phải)

- Vai: `StyleB.shoulder()` = (3,5; −5,75).
- Nắm tay: vai + 20,5 × hướng tay. Hướng tay nâng 14° khi ngắm 0° và hạ dần tuyến tính còn 8° khi ngắm 90°. Tay thật dài khoảng 21,2 (bắp 9,25, cẳng 11,96), nên khuỷu chỉ gập nhẹ.
- Khuỷu: tính từ độ dài hai mảnh theo định lý cos, gập về phía dưới đường vai → nắm tay. Hai mảnh giữ tỷ lệ 1, không kéo giãn.
- Điểm phóng: nắm tay − R(góc) · g. g là vị trí chuôi so với đầu nòng khi ngắm 0°: Pháo (−16,2; 3,2), Lựu Đạn (−12,6; 5,9), Sấm Sét (−16,2; 2,4). Với Pháo, điểm phóng chạy từ (39,6; −13,9) ở 0° tới (20,6; −24,8) ở 90°. Bảng đủ góc ở `../CONCEPT.md`.

## Việc tích hợp sau khi duyệt

1. `battle/match_rules.gd`: `muzzle()` và `_muzzle_at()` tính theo góc ngắm hiện tại: vai, độ dài 20,5, hướng tay 14° → 8°, cộng g của vũ khí. g nằm trong dữ liệu `combat` của vũ khí, do công cụ đo từ ảnh vũ khí, không nhập tay. Bỏ `MUZZLE_OFFSET`. Luật vẫn độc lập với giao diện.
2. `equipment/battle_avatar.gd`: đặt vũ khí theo điểm phóng mới, lấy từ luật thay cho `options.muzzle` cố định. `arena.gd` và `weapon_fit_editor.gd` truyền theo.
3. `equipment/style_b_art.gd`: `draw_arm` dùng IK hai đoạn cứng thay cho `_limb` kéo giãn. Xóa `stretch`. Thân atlas cũ (`ProfileArt.draw_arm`) và `AvatarRig._reach_arm` xử lý theo L1 trong kế hoạch.
4. Test: `match_rules_items` (đường đỏ admin bắt đầu ở điểm phóng mới, quỹ đạo mẫu SD-12), ca điểm phóng trong `ui_smoke`, và `avatar_layers` thêm các ca 0°, 45°, 78°, 90° kiểm nắm tay nằm trên chuôi và hai mảnh tay giữ tỷ lệ 1.
5. Chụp trước/sau ở 960×540 và 640×360 bằng kịch bản này. Cập nhật luật trận, kế hoạch MB-13 (bỏ bốn ảnh tay mỗi áo cho MB-5, MB-7) và tiến độ.
