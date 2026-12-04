# Brief: trang phục mặc định nam · thêm viền cổ và bước A (concept trên ma-nơ-canh)

Người dùng đã duyệt bước 0: **nam lần 2** (`out/nhap/nam-lan-2.png`), **thêm viền cổ**. Đợt này
gồm hai việc: thêm viền cổ vào bản phác, rồi vẽ đồ lên 3 ma-nơ-canh thân.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Mọi kết quả
ghi vào `captures/2026-12-04/trang-phuc-mac-dinh/out/`. Không commit. Ghi prompt thật đã dùng vào
`out/PROMPTS.md` (cả prompt của nam lần 2 và lần 3 nếu còn giữ).

## Các bước và điểm dừng

| Bước | Ai | Nội dung | Dừng chờ |
| --- | --- | --- | --- |
| 0b · Viền cổ | Codex | Sửa `nam-lan-2` → `out/phac/nam.png` (mục 2) | Không dừng: kiểu đã duyệt, làm tiếp bước A |
| **A · Concept trên ma-nơ-canh** | Codex | 3 tờ thân (mục 3) | **Dừng**. Claude căn, kiểm, ghép bảng; người dùng duyệt |
| B · Bản nháp ingame | Claude | Tách sprite, `fit_check`, chụp Godot | Người dùng duyệt rồi mới tích hợp |

## 1. Đọc trước

- `BRIEF.md` (cùng thư mục): bước 0 và các ràng buộc chung
- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/prompts/outfit.md` (mục **Cổng A phải trình**), `prompts/style-lock.md`
- `docs/design/body-size-chuan.md` (ma-nơ-canh, khung, mục **Trong game**)

## 2. Bước 0b · Thêm viền cổ (`out/phac/nam.png`)

Ảnh 1: `out/nhap/nam-lan-2.png`.

```text
Edit Image 1 only. Keep the head, face, hair, ears, outline, chin, body, arms, shorts, shoes,
pose, size and canvas exactly as in Image 1. Change ONLY the T-shirt neckline: add a light teal
ribbed collar band (the same teal as the shorts, with one darker teal shadow step) around the
round neck of the cream T-shirt. The band is clearly visible at both sides of the chin where it
meets the shoulders, about as thick as the outline is twice. No other trim, badge, print or
pocket. Deep navy #17284b rounded outline of the same weight, flat fills, one crisp cel-shadow
step, no texture or gradient. Genuine transparent background, no glow or cast shadow.
```

Đạt khi: đầu và thân giữ nguyên như lần 2, viền cổ xanh mòng két đọc được ở hai bên cằm. Bản chưa
đạt để vào `out/nhap/nam-vien-co-lan-N.png` kèm lý do trong `out/PROMPTS.md`.

## 3. Bước A · Ba tờ thân (`out/a/`)

Mô tả đồ (dùng chung cho cả ba tờ, `out/phac/nam.png` làm ảnh tham chiếu kiểu):

```text
Plain default outfit for a chibi boy: short-sleeved cream (#ffedbf) round-neck T-shirt with a
light teal ribbed collar band, loose light teal knee shorts, round navy-blue canvas sneakers with
white laces and a light sole. No straps, badge, belt buckle, pockets, fur or cuffs.
```

Phong cách (thêm cuối mọi prompt):

```text
Same flat clean chibi style, rounded deep navy #17284b outline of the same weight, flat fills,
one crisp cel-shadow step, no texture or gradient, no text, genuine transparent background, no
glow or soft shadow.
```

| Tệp | Ảnh 1 (sửa) | Ảnh 2 (kiểu) | Mốc phải giữ |
| --- | --- | --- | --- |
| `mac-dinh-nam-dung.png` | `../phong-cach-b-demo/san-xuat/D1-giua.png` (thân phi công D1.3 trên khung 1705×2150; **lần 1–2 dùng `B2-khung-than.png` bị loại**: không có thân nên công cụ vẽ lại đầu và thân ngắn 27%, đế y 1632) | `out/phac/nam.png` | Dùng mẫu prompt **nằm/bò** (chỉ thay quần áo). Giữ đầu B2, dáng, tay, chiều cao thân. Không cổ, cằm đè cổ áo. Đế giày y 1787. Ống quần phi công dài thành quần short tới gối, phần dưới là chân da và giày |
| `mac-dinh-nam-nam-bo.png` | `../phong-cach-b-demo/san-xuat/A1-than-dat.png` (3 khung, 2172×724) | `out/phac/nam.png` | Giữ nguyên dáng nằm, bò A, bò B, vị trí từng khung. Đỉnh cổ y 271, đế giày y 519. Cổ da ngắn giữ nguyên, viền cổ áo xanh thay cổ lông |
| `mac-dinh-nam-cam.png` | `../phong-cach-b-demo/san-xuat/A2-than-cam.png` (3 mảnh, 2172×724) | `out/phac/nam.png` | Giữ 3 mảnh tách rời và vị trí. Đỉnh cổ (681, 203), đế giày y 520. Bắp tay: tay áo ngắn kem tới giữa bắp, phần còn lại da tới khuỷu. Cẳng tay: da trần và nắm tay |

Mẫu prompt tờ đứng:

```text
Edit Image 1 only. Keep the head, face, ears, outline, chin, canvas size and every position
exactly as in Image 1. Draw ONLY the clothed body under the head, in the outfit of Image 2:
<mô tả đồ>. Standing front pose, arms relaxed at the sides with round fists, no neck: the collar
sits right under the chin. The shoe soles rest on one flat line at y 1787. <phong cách>
```

Mẫu prompt tờ nằm/bò và tờ cầm:

```text
Edit Image 1 only. Keep every pose, frame position, body size, neck position, ground line and
canvas size exactly as in Image 1. Replace ONLY the clothing with the outfit of Image 2:
<mô tả đồ>. The short skin neck stays; the teal collar band replaces the fur collar. Remove all
fur, patches, buttons, boots and straps of the old suit. <phong cách>
```

Tờ cầm thêm câu: `Upper arm piece: short cream sleeve to mid upper arm, bare skin down to the
elbow. Forearm piece: bare skin and the same small clenched fist.`

Yêu cầu chung:
- Giữ ảnh đúng cỡ công cụ trả về, không co giãn hay cắt. Claude căn lại về ma-nơ-canh bằng
  `tools/align_to_mannequin.py` và đo mốc.
- Bản chưa đạt để vào `out/nhap/` kèm lý do.
- Làm xong 3 tờ thì **dừng**. Không làm bản nữ, không tách sprite.

## 4. Claude làm sau khi Codex xong

- Căn 3 tờ về ma-nơ-canh, đo đế giày, đỉnh cổ, độ rộng. Lệch quá 6 px → trả Codex làm lại.
- Ghép các tờ trình cổng A theo `prompts/outfit.md`: `-cam` (có và ẩn vũ khí), `-ghep` (có mũ,
  không mũ, hai hướng, đặt cạnh đồ mặc định cũ), `-nho` (960×540 và 640×360 trên nền sân).

## 5. Ràng buộc

- Không vẽ lại đầu, mặt, tóc. Không chép hình hay trang phục của game khác.
- Không commit.
