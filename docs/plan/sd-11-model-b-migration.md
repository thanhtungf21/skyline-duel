# SD-11 · Chuyển toàn bộ trang phục sang model B và dọn model cũ

Lập 2026-12-04, sau khi chốt model B (đầu ×1,35, thân ×0,75) làm hướng đi. Mục tiêu: mọi tổ hợp áo/outfit, mũ, kính, tóc đều vẽ trên model B; model ngang cũ (`art/equipment/profile/atlas-*.png`) chỉ còn là fallback tạm thời và bị bỏ khi đủ món chuyển xong.

## Hiện trạng

`StyleB.applies()` (xem `equipment/style_b_art.gd`) chỉ nhận `body == 0` (bộ Phi công), `hair == 0` (tóc ngắn), `hat in [0, 1]` (không mũ hoặc Mũ Phi công). Tổ hợp khác rơi về `ProfileArt` vẽ từ 6 atlas ngang cũ (`atlas-ao`, `atlas-ao-trinh-sat`, `atlas-dau`, `atlas-phu-kien`, `atlas-chinh-dien`, `atlas-cam-vu-khi`).

Danh mục theo `equipment/catalog.json`:

| Slot | Số món | Trên model B |
| --- | --- | --- |
| Outfit (bộ, nam + nữ) | 10 | Chỉ Phi công; 9 bộ còn lại dùng atlas cũ |
| Áo (stat_gear) | 5 | Chỉ theo bộ Phi công; 4 áo cần thân B |
| Mũ | 5 | Chỉ Mũ Phi công; 4 mũ cần vẽ đầu B |
| Kính | 7 | Gắn lại theo đường mắt–tai đầu B (cơ chế có sẵn) |
| Tóc | 6 | Tóc ngắn có; bob chờ duyệt cổng 2 (feedback "hơi ngố" — giảm độ phồng); 4 kiểu còn lại cần vẽ |

## Việc làm bằng code (không cần art mới)

1. **Bảng tra thay `applies()` cứng**: `StyleB` nhận bảng `outfit/hat/hair → texture + mốc cổ/đế`, mở dần theo từng món có art. Món chưa có giữ fallback atlas cũ.
2. **Kính**: rà 7 cặp bằng cơ chế `_draw_side_glasses` hiện có trên đầu B, chụp 960×540 và 640×360 để duyệt vị trí.
3. **Khuôn fit**: mở rộng `art/equipment/body/chuan/fit/zones` cho từng món mới (cổ, vành mũ, điểm đeo kính) theo chuẩn ma-nơ-canh.
4. **Kiểm thử**: `tests/avatar_layers.gd` thêm ca mặc từng món mới trên model B; `tests/ui_smoke.gd` giữ nguyên.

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

## Thứ tự đề xuất

1. Chỉnh tóc bob bớt ngố rồi duyệt cổng 2 (bán hàng đầu tiên cho tóc).
2. Code bảng tra + rà 7 kính trên đầu B (không chờ art).
3. Brief Codex theo lượt: 4 mũ (chung một đầu) → 4 thân áo nam → 4 tóc → các bộ nữ.
4. Mỗi lượt duyệt xong mở rộng bảng tra, chụp render, chạy test, commit.
