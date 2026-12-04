# SD-11 · Chuyển toàn bộ trang phục sang model B và dọn model cũ

Lập 2026-12-04, sau khi chốt model B (đầu ×1,35, thân ×0,75) làm hướng đi. Mục tiêu: mọi tổ hợp áo/outfit, mũ, kính, tóc đều vẽ trên model B; model ngang cũ (`art/equipment/profile/atlas-*.png`) chỉ còn là fallback tạm thời và bị bỏ khi đủ món chuyển xong.

## Trạng thái hiện tại

`StyleB.applies()` nhận `body in [0, 1, 2]` (Phi công, Thuyền trưởng, Trinh sát), `hair == 0` (tóc ngắn), `hat in [0, 1, 2, 3]` (không mũ, Phi công, courier piece, captain). Tổ hợp khác vẫn rơi về `ProfileArt` atlas cũ.

Danh mục theo `equipment/catalog.json`:

| Slot | Số món | Trên model B |
| --- | --- | --- |
| Outfit (bộ, nam + nữ) | 10 | Phi công ✓, Thuyền trưởng ✓, Trinh sát ✓; 7 bộ còn lại dùng atlas cũ |
| Áo (stat_gear) | 5 | Phi công + Chỉ huy + Dã ngoại ✓ (theo bộ); 4 áo lẻ cần thân B |
| Mũ | 5 | Phi công ✓, captain ✓, courier ✓; Mây/La bàn/Thuyền trưởng lẻ cần vẽ |
| Kính | 7 | Tất cả gắn lại trên đầu B (cơ chế mắt–tai) ✓ |
| Tóc | 6 | Tóc ngắn ✓; bob chờ duyệt lại cổng 2 (giảm phồng); 4 kiểu còn ẩn |

## Việc làm bằng code (không cần art mới)

1. ~~**Bảng tra thay `applies()` cứng**~~ **Đã làm:** `StyleB` nhận `body in [0,1,2]`, `hat in [0,1,2,3]`; thân atlas cũ được co về tỉ lệ B.
2. ~~**Kính**~~ **Đã làm:** 7 cặp dùng cơ chế `_draw_side_glasses` trên đầu B, kể cả bộ Trinh sát và Thuyền trưởng.
3. **Khuôn fit**: mở rộng `art/equipment/body/chuan/fit/zones` cho từng món mới khi có art.
4. **Kiểm thử**: `tests/avatar_layers.gd` thêm ca mặc từng món mới khi tích hợp.

## Việc cần vẽ art mới (hai cổng, làm bằng Codex theo brief)

Mỗi món qua cổng A (concept đủ cơ chế, vẽ trên ma-nơ-canh) rồi cổng B (sprite + render 960×540/640×360 trong `captures/`) mới tích hợp. Danh sách brief:

- 4 mũ: Mây, Trinh sát, La bàn, Thuyền trưởng.
- 4 thân áo: Giáp vai (Trinh sát), Chần xanh, Dã ngoại, Chỉ huy.
- 9 bộ outfit không phải Phi công (nam: Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng; nữ: Phi công, Trinh sát, Bưu tá Mây, Thợ máy, Thuyền trưởng).
- 4 tóc: Buộc, Rối, Vuốt xanh, Bạc xéo.
- Tóc bob: bản chỉnh giảm độ phồng ("hơi ngố") trước khi duyệt lại cổng 2.

Lưu ý: torso B dùng `body_ground`/`body_hold`/`body_front` ba tư thế + `GROUND_FRAMES`/`HOLD_*` mốc; brief phải yêu cầu đủ ba tư thế và mốc khớp khung chuẩn.

## Dọn model cũ

1. Khi một món có bản B đã duyệt, bỏ đường fallback atlas cũ của món đó.
2. Chỉ khi cả 10 bộ + 4 mũ + 4 tóc đã có bản B, mới xóa `art/equipment/profile/atlas-*.png` và mã vẽ atlas trong `ProfileArt` (giữ lại hàm phép chiếu `battle_space`, `BATTLE_SCALE`, bảng GLASSES vì style B đang dùng lại).
3. Xóa theo PR riêng, sau khi `avatar_layers` + `ui_smoke` đạt, để dễ hồi phục.

## Thứ tự đề xuất tiếp theo

1. Chỉnh tóc bob bớt phồng rồi duyệt cổng 2 (bán hàng đầu tiên cho tóc).
2. Brief Codex theo lượt: 4 mũ lẻ (Mây, La bàn, Trinh sát, Thuyền trưởng) → 4 thân áo nam → 4 tóc → các bộ nữ.
3. Mỗi lượt duyệt xong mở rộng `HAIR_IDS`/`HAT_IDS`/`SETS`, chụp render, chạy test, commit.
4. Chỉ xóa atlas ngang cũ bằng PR riêng khi tất cả bộ đã chuyển.
