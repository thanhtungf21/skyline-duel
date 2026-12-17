# Brief C0: khóa phong cách v2 cho Sảnh và khung giao diện (SD-02)

Người dùng thích art kiểu Gunny Mobi hơn art Sảnh hiện tại. Lý do và lộ trình ở
`docs/design/art-gunny-mobi.md`. C0 **chỉ tìm hướng phong cách**. Đầu ra là một tờ so sánh và một khối
khóa phong cách v2 có số đo, để các chặng C1–C4 dùng chung.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`.
Mọi kết quả ghi vào `captures/2026-12-17/art-gunny-mobi/out/c0/`.

**Chỉ có cổng A.** Phong cách là quyết định nên không có bản nháp ingame. Tuy vậy vẫn phải có ảnh
thu về đúng cỡ chơi (mục 3). Trình xong thì **dừng chờ duyệt**.

## 1. Đọc trước

- `docs/design/art-gunny-mobi.md`, mục "Học gì từ Gunny Mobi và không được chép gì"
- `docs/workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau`
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`: khóa của nhân vật và trang bị, **không đổi**
- `docs/design/lobby-map-brief.md`: mục 2 (công trình) và mục 6 (prompt Sảnh hiện tại)
- `docs/design/ui-kit-brief.md`: các mảnh khung đã định
- Ảnh có sẵn trong checkout chính `/home/f1/Documents/dev/skyline-duel`:
  - `tham-chieu/sd-02/03-gunny-sanh-mobile.jpg`: tham chiếu **phong cách**, không chép hình
  - `art/lobby_map.webp`, `art/lobby_map/arena.png`, `art/lobby_map/forge.png`: bản hiện tại
  - `art/equipment/outfit_male_pilot_battle.png`: nhân vật chibi để kiểm độ hợp
  - `art/ui/dock/dock_shop.png`, `art/ui/side/side_event.png`: icon hiện tại
- Ảnh Sảnh hiện tại có HUD: chụp bằng
  `xvfb-run -a godot --display-driver x11 --audio-driver Dummy --path . --script captures/2026-12-17/art-gunny-mobi/capture_delay.gd -- res://ui/lobby.tscn <đường dẫn tuyệt đối>.png`
  (đợi 1,5 giây cho HUD hiện xong. `tools/capture-ui.sh` chụp quá sớm nên thiếu HUD). Chạy trong checkout
  chính, nơi Godot đã import ảnh. Worktree mới sẽ báo thiếu `.godot/imported`.

## 2. Ba mức phong cách cần thử

Cùng một nội dung, vẽ ở ba mức đậm dần. Không mức nào được chép hình của Gunny.

| Mức | Hướng | Viền | Tô | Màu |
| --- | --- | --- | --- | --- |
| V1 · Nâng nhẹ | Giữ nét hiện tại, thêm kim loại vàng và điểm bóng | Nâu tối, mảnh hơn hiện tại khoảng 25% | Phẳng, 2 tầng bóng, điểm bóng trắng | Bão hòa cao hơn, thêm tím, hồng, vàng kim |
| V2 · Giữa | Khối tròn như cũ, chất liệu bóng như Gunny Mobi | Tối đổi màu theo vật, mép sáng có viền sáng | Chuyển mềm 2–3 tầng, kim loại có dải phản chiếu | Màu đá quý, mái tím, xanh ngọc, cam, viền vàng |
| V3 · Sát tham chiếu | Gần độ dày chi tiết và độ bóng của Gunny Mobi | Mảnh, có chỗ mất viền trong vùng sáng | Vẽ mềm kiểu painterly, rim light | Bão hòa rất cao, sương và ánh sáng môi trường |

## 3. Cổng A · Tờ cần trình (`out/c0/`)

| Tệp | Nội dung |
| --- | --- |
| `cong-trinh-sandau-V1.png` … `V3.png` | **Sân Đấu** vẽ lại một mình theo mỗi mức. Giữ ý tưởng hiện tại: đấu trường tròn, mái vải sọc, cổng vòm sáng, cờ đuôi nheo. Nền trong suốt, 1024×1024 |
| `cong-trinh-xuongren-V1.png` … `V3.png` | **Xưởng Rèn** tương tự: lò gạch, miệng lò cam, đe, ống khói, bánh răng |
| `hud-dai-V1.png` … `V3.png` | Dải khung HUD mẫu, không chữ: khung avatar tròn có ô huy hiệu cấp, một thanh ví có ô icon và nút "+", một nút tròn cột phải kèm bảng nhãn, một đoạn khay dock có 2 ô (thường và khóa), nút lớn "Đấu ngay" (chưa có chữ). Nền trong suốt, 2x |
| `to-so-sanh.png` | Tờ ghép bằng script (PIL), 1920×1080. Hàng 1: bản hiện tại (`arena.png`, `forge.png`, ảnh chụp HUD). Hàng 2–4: V1, V2, V3. Mỗi ô đặt `outfit_male_pilot_battle.png` ở đúng tỉ lệ trong Sảnh, để thấy nhân vật có lạc tông không. Góc tờ có ảnh tham chiếu 03 thu nhỏ, ghi "tham chiếu phong cách" |
| `sanh-ghep-V2-960.png`, `sanh-ghep-V2-640.png` | Ghép thử Sân Đấu và Xưởng Rèn V2 vào ảnh chụp Sảnh hiện tại ở đúng vị trí. Bỏ qua phần còn lại. Thu về 960×540 và 640×360 để xem ở cỡ chơi. Làm thêm cho V1 hoặc V3 nếu thấy cần |
| `bang-mau.png` | Bảng màu đề xuất cho từng mức. Ô màu và mã hex do script vẽ |
| `style-lock-v2.md` | Khối khóa phong cách v2 viết cho **mức Codex khuyên dùng**. Dạng giống `style-lock.md`: một khối prompt tiếng Anh dán vào mọi prompt Sảnh và khung, kèm quy ước đo được: màu và độ dày viền ở 1920 px, số tầng bóng, quy tắc điểm bóng, dải bão hòa, mã hex chính, tỉ lệ kim loại vàng. Ghi rõ cái gì giữ nguyên với nhân vật |
| `PROMPTS.md` | Toàn bộ prompt ảnh đã dùng, kể cả các lần sửa |

Yêu cầu chung:
- Chữ, mã hex, nhãn hàng và cột trên tờ so sánh do script vẽ. Không để AI vẽ chữ hay số.
- Công trình phải nhận ra là cùng công trình với bản hiện tại (người chơi đã quen), chỉ đổi phong cách.
- Nhân vật chibi không vẽ lại. Mục tiêu là art Sảnh và khung phải hợp với nhân vật hiện có.
- Ảnh nguồn tạo ở cỡ đủ lớn, không phóng ảnh nhỏ lên.

Trình xong thì **dừng**. Liệt kê:
1. Mức Codex khuyên dùng và lý do: độ hợp với nhân vật, đọc được ở 640×360, chi phí vẽ lại 9 công trình.
2. Các điểm người dùng cần chọn, ví dụ: độ dày viền, có rim light không, màu mái chủ đạo, khung HUD vàng hay gỗ và vàng.

## 4. Ràng buộc

- Không chép hình công trình, tên khu, logo, nhân vật, icon, khung UI hay bố cục của Gunny Mobi hay game
  nào khác. Ảnh tham chiếu 03 chỉ để học đặc điểm phong cách ghi ở `docs/design/art-gunny-mobi.md`.
- Không dùng ảnh tham chiếu 03 làm ảnh đầu vào kiểu image-to-image hay inpaint. Chỉ được đính kèm làm tham chiếu
  phong cách. Ghi rõ trong `PROMPTS.md` ảnh nào đã đính kèm vào prompt nào.
- Không commit. Không sửa tệp ngoài `captures/2026-12-17/art-gunny-mobi/out/c0/`.

## 5. Gợi ý prompt (Codex sửa theo mức)

Đính kèm: `art/lobby_map/arena.png` (giữ hình dáng), `outfit_male_pilot_battle.png` (giữ hợp tông),
`tham-chieu/sd-02/03-gunny-sanh-mobile.jpg` (chỉ phong cách).

```
Use case: single isolated building for a 2D game lobby, transparent background, 1024x1024.
Redraw the attached "arena" building from Skyline Duel keeping its exact concept and silhouette:
round open-air arena, striped canvas roof, glowing warm arched gate, pennant flags.
Change ONLY the rendering style toward a glossy, high-saturation Asian casual mobile MMO look:
<V1|V2|V3 rendering rules from the brief table>.
Jewel-tone palette (amethyst purple, rose pink, teal, tangerine) with polished gold metal trim
and crisp white specular highlights, soft ambient light from the upper left.
Must still sit naturally next to the attached chibi character sprite (same viewing angle and scale feel).
Learn only rendering traits from the third attached image; do NOT copy any of its buildings,
shapes, colours placement, text or decorations.
No text, no logo, no ground shadow outside the building footprint.
```
