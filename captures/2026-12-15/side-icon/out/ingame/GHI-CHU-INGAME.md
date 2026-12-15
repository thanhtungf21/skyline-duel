# SD-02 · Cổng B bốn icon khóa · Ghi chú bản nháp ingame (2026-12-15)

Chờ người dùng duyệt. Chưa sửa `art/` hay `ui/` của repo.

Người dùng chốt Cổng A theo đề xuất review: cột phải dùng **A · icon trần**, Nhiệm vụ giữ **cuộn giấy**,
Bạn bè **vẽ lại** (bỏ mũ phi công, hai đầu tóc khác dáng). Bản vẽ lại cần Codex và chưa chạy, nên bản nháp
này vẫn dùng hình Bạn bè của Cổng A. Khi có hình mới, chỉ cần cắt lại và chụp lại (lệnh bên dưới).

## Tệp

| Tệp | Nội dung |
| --- | --- |
| `dock_quest.png`, `dock_friends.png`, `side_event.png`, `side_ranking.png` | Sprite 128×128, nền trong suốt, khử viền hồng |
| `kiem-vien.png` | Bốn sprite ở 128 px và 46 px (phóng 3×) trên nền xanh, cam, đỏ, xanh ngọc, trắng, xanh đêm |
| `01-cong-b-960.png`, `01-cong-b-640.png` | Tờ duyệt cắt từ ảnh Godot: cột phải, dock Sảnh, dock Phòng chờ, trang Túi |
| `chup/` | 20 ảnh Godot nguyên khung (Sảnh, Phòng chờ, trang Túi; khóa, focus/rê, mở; 960 và 640) |
| `chup-mo-042/` | Lượt chụp đầu với icon khóa vẽ mờ alpha 0,42 như code hiện tại, giữ để so |
| `preview.patch` | Bản vá `ui/lobby_hud.gd` dùng để chụp (trên worktree tạm từ `origin/dev` `5589b8e`) |
| `sd02_cong_b_preview.gd` | Kịch bản chụp, đặt vào `tools/captures/` của worktree khi chạy lại |
| `../cat-ingame.py`, `../ghep-ingame.py` | Cắt sprite; ghép tờ duyệt |

## Cách dựng

- Cắt bằng hàm `key` của `tools/cut_dock_icons.py` (alpha mềm, un-mix hồng ở mép) để cùng cách cắt bộ
  dock. Sự kiện lấy `source/event-trai.png`. Thu nhỏ dạng premultiplied, khung 128 px, cạnh dài 84%.
- Lề thực tế 10–11 px (7,8–8,6%), bằng bộ dock. Mép còn 6–28 điểm ngả hồng trên khoảng 1 100–1 900
  điểm mép, đều ở alpha rất thấp, không thấy trên sáu màu nền ở `kiem-vien.png`.
- Chụp bằng Godot thật trên Xvfb (`tools/capture-script.sh`), worktree tách từ `origin/dev` vì nhánh
  đang mở chưa có dock sáu ô. Vá trong worktree:
  - `DOCK_ICONS` thêm `scroll` → `dock_quest.png`, `friends` → `dock_friends.png`. `dock_tile` tự vẽ
    texture thay đĩa tạm.
  - `SIDE_ICONS` mới (`gift`, `trophy`) trong `art/ui/side/`, bật mipmaps. `round_button` vẽ icon trần
    40 px tại tâm (28, 24), bóng bầu dục mờ dưới chân, nóng thì nhấc 3 px, phóng 42 px, quầng vàng;
    focus có vòng như dock; ổ khóa vẽ sau vòng focus.

## Lệch so với concept và code hiện tại

1. **Bỏ lớp mờ 0,42 cho icon khóa có hình.** `dock_tile` hiện vẽ icon khóa với alpha 0,42 cộng
   shader xám (để cho đĩa glyph tạm). Với icon minh họa, icon gần như tan vào mây và nền dock
   (xem `chup-mo-042/sanh-960-1-khoa.png`). Bản nháp vẽ đủ alpha, shader làm xám × 0,8 như tờ Cổng A.
   Đĩa glyph tạm (khi không có texture) không còn nơi dùng sau tích hợp.
2. **Nhãn khi rê hoặc focus vẫn xám**, không vàng như brief ghi: shader xám phủ cả nút và nhãn. Đây là
   hành vi hiện có của mọi mục khóa; thẻ "Sắp có · <tên>" và vòng focus vẫn báo trạng thái.
3. **Trạng thái "rê" của cột phải chụp bằng focus bàn phím.** Hai đường dùng chung `is_hot` và
   `_show_hint`. Chuột ảo trên Xvfb ở 640 không trúng nút nên bỏ cách đó.
4. **Bạn bè** còn hình Cổng A: trông nhỏ hơn bộ dock (hình nằm ngang) và mũ phi công lặp icon Nhân vật.
   Chờ vẽ lại.
5. Vòng focus của dock (bán kính 27) vẫn vẽ đè lên ổ khóa như code hiện tại; cột phải đã đảo thứ tự.
   Khi tích hợp, đảo luôn ở `dock_tile`.

## Việc khi tích hợp (sau duyệt Cổng B)

- Chép `dock_quest.png`, `dock_friends.png` vào `art/ui/dock/`; `side_event.png`, `side_ranking.png`
  vào `art/ui/side/`; bật mipmaps trong `.import`.
- `ui/lobby_hud.gd`: áp `preview.patch`; bỏ `tint` 0,42 và nhánh đĩa glyph trong `dock_tile` nếu mọi ô
  đã có hình; vẽ ổ khóa sau vòng focus ở cả hai hàm.
- Xóa glyph `scroll`, `gift`, `trophy`, `friends` trong `Hud.glyph` nếu không còn nơi dùng (tra toàn repo).
- Giữ `disabled`, `tooltip_text`, `accessibility_name`, thẻ "Sắp có", điều hướng bàn phím.
- Chạy `godot --headless --path . --script res://tests/ui_smoke.gd`, chụp lại hai cỡ, cập nhật bảng
  Màn hiện hành, thiết kế, tiến độ, bộ nhớ.

## Chạy lại

```sh
python3 captures/2026-12-15/side-icon/out/cat-ingame.py
git worktree add --detach <tạm> origin/dev && cd <tạm>
git apply <repo>/captures/2026-12-15/side-icon/out/ingame/preview.patch
mkdir -p art/ui/side && cp <repo>/captures/.../ingame/dock_*.png art/ui/dock/ && cp <repo>/captures/.../ingame/side_*.png art/ui/side/
cp <repo>/captures/.../ingame/sd02_cong_b_preview.gd tools/captures/
godot --headless --path . --import   # rồi bật mipmaps/generate=true trong bốn .import, import lại
sh tools/capture-script.sh res://tools/captures/sd02_cong_b_preview.gd <repo>/captures/.../ingame/chup
python3 <repo>/captures/2026-12-15/side-icon/out/ghep-ingame.py
```
