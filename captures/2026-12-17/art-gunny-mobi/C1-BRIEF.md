# Brief C1: vẽ lại Sảnh đảo nổi theo khóa phong cách v2 (SD-02)

Vẽ lại tranh Sảnh (`art/lobby_map.webp` và 9 công trình cắt rời) theo khóa phong cách v2 đã duyệt ở C0.
Giữ nguyên id, vị trí và ý tưởng của 9 công trình để code Sảnh (`ui/lobby.gd`, `ui/lobby_map.json`) chỉ phải
thay ảnh và chỉnh vùng bấm. Lộ trình ở `docs/design/art-gunny-mobi.md`.

**Chỉ bắt đầu khi C0 đã duyệt.** Dùng `out/c0/style-lock-v2.md` cùng mức người dùng đã chọn.
Nếu người dùng duyệt C0 kèm góp ý, áp góp ý đó.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`.
Mọi kết quả ghi vào `captures/2026-12-17/art-gunny-mobi/out/c1/`.

**Qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

## 1. Đọc trước

- `captures/2026-12-17/art-gunny-mobi/out/c0/style-lock-v2.md` và ghi chú duyệt C0
- `docs/design/lobby-map-brief.md`: toàn bộ. C1 dùng lại mục 2 (nội dung, tọa độ), mục 3 và 4 (cách trình).
  Bỏ phần "Style lock" trong prompt mục 6, thay bằng khóa v2
- `ui/lobby_map.json`: id, `polygon`, `label_anchor`, `layer_rect`, `open` hiện tại
- `ui/player_menu.gd`, `ui/lobby.gd`: vị trí HUD hiện tại (bảng mục 2)
- `docs/design/art-gunny-mobi.md`, mục "Học gì từ Gunny Mobi"

## 2. Thay đổi so với brief Sảnh 2026-12-07

| Mục | Giữ | Đổi |
| --- | --- | --- |
| 9 công trình | id, tên, ý tưởng hình, tọa độ tâm trong `lobby-map-brief.md` mục 2. Sai lệch tối đa 3% | Phong cách theo v2. Tăng chi tiết trang trí: hoa, đèn, bậc đá, cờ |
| Đảo | Một đảo lớn, quảng trường giữa, đường tỏa ra | Thêm chiều sâu: vách nhiều tầng, sương và mây dưới đảo, đảo nhỏ xa có màu |
| Công trình "Sắp có" | Vẫn vẽ đủ màu trong tranh. Code sẽ làm xám | — |
| Vùng chừa giao diện | — | Theo HUD hiện tại, bảng dưới |

Vùng chừa (phần trăm màn 16:9, không đặt công trình, chỉ trời, mây hoặc vách đảo):

| Vùng | x | y | Giao diện |
| --- | --- | --- | --- |
| Trên trái | 0–28% | 0–17% | Khung avatar, tên, thanh kinh nghiệm |
| Trên phải | 45–100% | 0–10% | 3 thanh ví và nút Cài đặt |
| Cột phải | 90–100% | 18–50% | Nút tròn Sự kiện, Xếp hạng, sau này thêm 2 nút |
| Dưới trái | 0–22% | 85–100% | Nút "Đấu ngay" |
| Dưới phải | 52–100% | 85–100% | Khay dock 6–8 ô |

## 3. Cổng A · Concept (`out/c1/concept/`)

Trình như `lobby-map-brief.md` mục 3, gồm `sanh-1920.png`, `sanh-ghi-chu.png`, `sanh-vung-ui.png`,
`sanh-960.png`, `sanh-640.png`, `PROMPTS.md`. Thêm:
- `so-sanh-cu-moi.png`: tranh hiện tại và tranh mới đặt cạnh nhau, cùng cỡ.
- `sanh-ghi-chu.png`: công trình "Sắp có" làm xám theo `locked_saturation` 0,4 và `locked_darken` 0,15
  trong `ui/lobby_map.json`, có ổ khóa nhỏ cạnh tên. Kiểm tra công trình còn nhận ra khi xám.
- Ảnh tham chiếu 03 chỉ dùng cho phong cách, không dùng cho bố cục hay hình công trình.

Trình xong thì **dừng**. Liệt kê điểm cần chọn: màu mái chủ đạo, mức trang trí, công trình nào khó đọc ở 640×360.

## 4. Cổng B · Bản nháp ingame (`out/c1/ingame/`)

Chỉ làm khi cổng A đã duyệt. Vẫn không ghi vào `art/`, `ui/`.

Làm như `lobby-map-brief.md` mục 4: `lobby_map.webp` 1440×810 chất lượng 85, `buildings/<id>.png` cùng khung
1440×810, `hotspots.json` cùng cấu trúc `ui/lobby_map.json`, `GHI-CHU-INGAME.md`. Thêm:
- Ảnh chụp Godot 960×540 và 640×360 từ một cảnh preview tạm trong `out/c1/ingame/`, dựng Sảnh thật
  (`res://ui/lobby.tscn`) với ảnh mới bằng cách chép tạm ảnh vào một thư mục override trong `captures/`.
  Không sửa `ui/lobby.gd`. Nếu buộc phải sửa để nạp ảnh từ chỗ khác, ghi lại diff đề xuất vào
  `GHI-CHU-INGAME.md`, đừng áp.
- Ba trạng thái: thường, rê chuột (Sân Đấu), Sắp có (Bến Khí Cầu). Chụp sau 1,5 giây
  (`captures/2026-12-17/art-gunny-mobi/capture_delay.gd`).

Trình xong thì **dừng**. Sau đó Claude tích hợp vào `art/lobby_map*` và `ui/lobby_map.json`.

## 5. Ràng buộc

- Không chép hình, tên, logo hay bố cục của Gunny Mobi hay game khác.
- Không commit. Không sửa ngoài `captures/2026-12-17/art-gunny-mobi/out/c1/`.
- Tranh không chứa chữ, số, logo, khung giao diện.
