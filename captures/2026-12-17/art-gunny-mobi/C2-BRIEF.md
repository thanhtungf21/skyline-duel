# Brief C2: khung HUD Sảnh theo khóa phong cách v2 (SD-02)

Thay khung HUD Sảnh đang vẽ bằng code (khối navy phẳng trong `ui/lobby_hud.gd`, `ui/player_menu.gd`) bằng bộ
mảnh vẽ tay, giãn được (9 mảnh), cùng phong cách v2. Lộ trình ở `docs/design/art-gunny-mobi.md`.

**Chỉ bắt đầu khi C0 đã duyệt.** Chạy song song với C1 được.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`.
Mọi kết quả ghi vào `captures/2026-12-17/art-gunny-mobi/out/c2/`.

**Qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.

## 1. Đọc trước

- `out/c0/style-lock-v2.md`, `out/c0/hud-dai-<mức đã chọn>.png` và ghi chú duyệt C0
- `docs/design/ui-kit-brief.md`: cách ghi kích thước gốc 2x và lề không giãn. C2 theo đúng quy ước đó
- `ui/player_menu.gd` (avatar ở dòng 123–147, cột phải ở 161–170, dock ở 174–210), `ui/lobby_hud.gd`, `ui/lobby.gd`
  (nút Đấu ngay ở dòng 190): kích thước và vị trí hiện tại ở khung 960×540
- Ảnh chụp Sảnh có HUD (cách chụp ở `C0-BRIEF.md` mục 1)
- Godot: `StyleBoxTexture` (texture margin), `NinePatchRect`

## 2. Mảnh cần vẽ

Không có chữ trên mảnh nào. Chữ do Godot vẽ. Kích thước là bản 2x.

| Nhóm | Mảnh | Trạng thái | Gốc 2x | Lề không giãn 2x |
| --- | --- | --- | --- | --- |
| Hồ sơ | Khung avatar tròn, ô huy hiệu cấp ở dưới trái | — | 160×160 | Không giãn |
| Hồ sơ | Bảng tên và thanh kinh nghiệm (rãnh và phần đầy) | — | 320×64 | 28 ngang |
| Ví | Thanh ví có ô icon tròn bên trái | — | 280×56 | 56 trái, 24 phải |
| Ví | Nút "+" | thường · rê chuột · bấm · khóa | 48×48 | Không giãn |
| Cài đặt | Nút tròn lớn (dùng cho bánh răng) | thường · rê chuột · bấm | 88×88 | Không giãn |
| Cột phải | Nút tròn icon | thường · rê chuột · bấm · khóa | 104×104 | Không giãn |
| Cột phải | Bảng nhãn dưới nút | — | 140×36 | 16 ngang |
| Dock | Khay dock | — | 512×112 | 48 ngang, 32 dọc |
| Dock | Ô dock | thường · rê chuột · bấm · khóa | 112×112 | 28 |
| Nút chính | Nút "Đấu ngay" | thường · rê chuột · bấm · khóa | 352×104 | 52 ngang, 36 dọc |
| Sảnh | Bảng tên công trình | thường · rê chuột · khóa | 240×56 | 28 ngang |
| Chung | Huy hiệu ổ khóa nhỏ (dùng cho mọi chỗ "Sắp có") | — | 40×40 | Không giãn |
| Chung | Khung tooltip "Sắp có" | — | 200×72 | 20 |

Trạng thái "khóa" phải khác hẳn "thường" khi không có màu: tối hơn, mất bóng, có chỗ cho ổ khóa. Người mù màu
vẫn phải nhận ra. "Bấm" thấp hơn "thường" 2–3 px.

## 3. Cổng A · Concept (`out/c2/concept/`)

| Tệp | Nội dung |
| --- | --- |
| `to-manh.png` | Mọi mảnh xếp lưới trên nền xám trung tính, đủ trạng thái. Tên mảnh và trạng thái do script vẽ |
| `ghep-sanh-1920.png` | Ghép mảnh lên tranh Sảnh (tranh hiện tại, hoặc tranh C1 nếu đã có) theo đúng vị trí HUD hiện tại. Chữ mẫu (tên, số ví, nhãn dock) do script vẽ bằng font `art/fonts/` của dự án |
| `ghep-sanh-960.png`, `ghep-sanh-640.png` | Bản trên thu về cỡ chơi |
| `so-sanh-cu-moi.png` | HUD hiện tại và HUD mới cạnh nhau |
| `PROMPTS.md` | Prompt đã dùng |

Trình xong thì **dừng**. Liệt kê điểm cần chọn: khay dock gỗ và vàng hay toàn vàng, nút tròn có viền đá quý không,
cỡ khung avatar.

## 4. Cổng B · Bản nháp ingame (`out/c2/ingame/`)

Chỉ làm khi cổng A đã duyệt.
- `pieces/<nhóm>_<mảnh>_<trạng thái>.png`, nền trong suốt, đúng cỡ 2x ở bảng mục 2.
- `margins.json`: mỗi mảnh có `texture_margin` trái, trên, phải, dưới (theo 2x).
- Cảnh preview tạm trong `out/c2/ingame/` dựng HUD Sảnh bằng `StyleBoxTexture` và `TextureRect` từ các mảnh, chữ
  bằng font dự án. Chụp 960×540 và 640×360, kèm các trạng thái rê chuột và khóa. Không sửa `ui/`.
- Kiểm tra giãn: khay dock 6 ô và 8 ô, thanh ví số ngắn và số 9 chữ số, bảng tên công trình tên ngắn và
  "Đấu Trường Đội". Ảnh `kiem-gian.png`.
- `GHI-CHU-INGAME.md`: chỗ lệch so với concept, mảnh nào bị lặp vân hoặc vỡ khi giãn, việc cần làm khi tích hợp.

Trình xong thì **dừng**. Sau đó Claude tích hợp vào `art/ui/` và Theme chung.

## 5. Ràng buộc

- Không chép khung, nút, icon hay huy hiệu của Gunny Mobi hay game khác. Chỉ học đặc điểm phong cách.
- Không commit. Không sửa ngoài `captures/2026-12-17/art-gunny-mobi/out/c2/`.
