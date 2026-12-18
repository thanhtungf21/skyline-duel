# Đợt A3: 21 món avatar cũ

Ngày 2026-12-18, theo [kế hoạch SD-11 MB-22](../../../docs/plan/sd-11-mb22-thay-avatar-cu.md) (bước A3, mục 2.3 và quyết định Q2, Q3). Commit trước khi lưu trữ: `3b0b422`.

## Đã thay bởi gì

Các món này đang ẩn, không mặc được hoặc lệch chuẩn chibi v2, nên không vẽ lại. Món còn bán được thay bằng món khác:

- Áo Chỉ huy (đã bán 150): Áo Tay đua đường phố và Áo Cổ động viên NV1 (A1, cùng giá). Phần thưởng hiếm ở Hộp May mắn và Rương Thần Tài đã chia cho hai áo này ở A1.
- Kính Đỏ, Kính Sương: không có món thay. Ba kính còn lại (Tròn, Lam, Dạ Hội) được vẽ lại ở NV3.
- Set Thuyền trưởng · Nam, Set Trinh sát · Nam: không có món thay. Set Nhẫn Giả Gió · Nam vẫn bán.
- Các món còn lại đã ẩn từ trước, không có món thay.

## Danh sách

21 món, ghi ở [`archived_ids.txt`](archived_ids.txt) cùng 34 mảnh Set (`piece_<Set>_<ô>`):

- Mũ: `hat_scout`, `hat_compass`.
- Áo: `shirt_scout`, `shirt_quilt`, `shirt_utility`, `shirt_commander`.
- Kính: `glasses_angular`, `glasses_oval`, `glasses_red`, `glasses_mist`.
- Tóc: `hair_ponytail`, `hair_silver`.
- Set nam: `outfit_male_captain`, `outfit_male_scout`, `outfit_male_courier`, `outfit_male_mechanic`.
- Set nữ: `outfit_female_pilot`, `outfit_female_scout`, `outfit_female_courier`, `outfit_female_mechanic`, `outfit_female_captain`.

## Tệp trong đợt

| Tệp | Nội dung |
| --- | --- |
| `code/catalog-removed.json` | Các dòng `slots`, 4 dòng `offers` và 22 mục `art` gỡ khỏi `equipment/catalog.json` (bản 22, nay là bản 23) |
| `code/code-removed.diff` | Đoạn code gỡ khỏi `equipment/catalog.gd`, `profile_avatar_art.gd`, `wardrobe_art.gd`, `profile.gd`, so với `3b0b422` |
| `tests/removed-cases.md` | Ca test chỉ kiểm món đã lưu trữ, nguyên văn, có tên tệp, hàm và dòng |
| `tests/tests-changed.diff` | Toàn bộ thay đổi trong `tests/` của đợt |
| `tools/*.gd` | Sáu kịch bản chụp chỉ phục vụ rà món cũ: `sd11_captain_hat`, `sd11_courier_hat`, `sd11_mb20_do_net`, `sd11_model_b_outfits`, `sd11_ra_trang_phuc_cu`, `sd11_than_cong_kiem_tra` |
| `tools/tools-changed.diff` | Id gỡ khỏi các công cụ còn dùng (`tools/avatar_sheet.gd` và năm kịch bản chụp) |
| [`art/archive/avatar-cu/a3/`](../../../art/archive/avatar-cu/a3/) | `outfits_female.png`, `courier_front.png` |

## Hồ sơ cũ

Bản ghi `items` có id đã lưu trữ vẫn nằm trong hồ sơ, giữ `instance_id`. Catalog không còn định nghĩa id đó, nên món không mặc được, không hiện ở Túi, Cửa hàng, Xưởng và Admin. Ô đang mặc món đó tải lên thành ô trống. Có thể đổi bù sau (Q2).

## Khôi phục

Chỉ làm khi người dùng yêu cầu.

1. Lấy lại tệp từ commit `3b0b422`, ví dụ `git checkout 3b0b422 -- equipment/catalog.json equipment/catalog.gd equipment/wardrobe_art.gd equipment/profile_avatar_art.gd equipment/profile.gd`, hoặc chép các mục trong `code/catalog-removed.json` về `catalog.json` và áp ngược `code/code-removed.diff`.
2. Chuyển hai ảnh từ `art/archive/avatar-cu/a3/` về `art/equipment/`, rồi chạy `godot --headless --path . --import` để tạo lại `.import`.
3. Chuyển kịch bản chụp từ `tools/` của đợt về `tools/captures/`. Ca test lấy từ `tests/removed-cases.md`.
4. Xóa id tương ứng khỏi `archived_ids.txt`, rồi chạy `python3 -I tools/check_archive_refs.py`.
