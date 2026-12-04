# Brief: ma-nơ-canh đầu nữ phong cách B (tóc bob mặc định)

Bản nữ mặc định (`out/phac/nu.png`, nữ lần 3) cần đầu nữ trên ma-nơ-canh trước khi làm bước A.

## Quyết định: dùng chung mặt, đầu nữ = đầu B + tóc bob

Mặt nữ trong `out/phac/nu.png` dựng giống hệt đầu trọc B1/B2: cùng mắt hổ phách to có đốm sáng,
má hồng, tai, viền. Chỗ khác chỉ là tóc. Vì vậy:

- **Không vẽ đầu nữ mới.** Dùng lại đầu B1 (nhìn ngang) và B2 (nhìn thẳng). Mọi mũ, kính và biểu
  cảm (nhắm, khóc, buồn) đã khớp với hai đầu này nên dùng được ngay cho nữ, không phải vẽ thêm.
- **Tóc bob nâu mái bằng là một món tóc** (`hair_side`, `hair_front`), vẽ như tóc nam C1/C3.
- Muốn mặt nữ khác (ví dụ thêm lông mi) thì phải vẽ lại cả bộ biểu cảm cho nữ. Đợt này không làm.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Kết quả ghi
vào `captures/2026-12-04/trang-phuc-mac-dinh/out/dau-nu/`. Không commit. Ghi prompt thật vào
`out/PROMPTS.md`.

## Các bước và điểm dừng

| Bước | Ai | Nội dung | Dừng chờ |
| --- | --- | --- | --- |
| **Tóc bob** | Codex | 2 ảnh tóc trên đầu B1 và B2 (mục 2) | **Dừng**. Claude căn, chạy `fit_check`; người dùng duyệt |
| Mũ trên tóc bob | Claude | Chụp tóc bob dưới mũ phi công và vài mũ có sẵn | Người dùng duyệt |
| Bước A nữ | Codex | Như `BRIEF-BUOC-A-NAM.md`, dùng váy ngủ nữ lần 3 | Sau khi tóc bob được duyệt |

## 1. Đọc trước

- `docs/skills/skyline-equipment-art/prompts/` (mẫu tóc), `prompts/style-lock.md`
- `docs/design/body-size-chuan.md` (khung đầu, vùng mặt và tai phải để trống)
- `../phong-cach-b-demo/san-xuat/PROMPTS.md`, mục **C1** và **C3** (cách đã vẽ tóc nam)

## 2. Hai ảnh tóc

| Tệp | Ảnh 1 (sửa) | Ảnh 2 (kiểu tóc) | Mốc giữ |
| --- | --- | --- | --- |
| `toc-bob-ngang.png` | `../phong-cach-b-demo/san-xuat/B1-dau-ngang.png` | `out/phac/nu.png` | Đầu nhìn sang phải. Giữ mặt, mắt, má, tai, cằm. Tai lộ hoàn toàn |
| `toc-bob-thang.png` | `../phong-cach-b-demo/san-xuat/B2-dau-chinh-dien.png` | `out/phac/nu.png` | Nhìn thẳng. Giữ mặt, mắt, lông mày, hai tai, cằm. Hai tai lộ |

Mẫu prompt nhìn thẳng:

```text
Edit Image 1 only by adding hair. Keep the face, eyes, eyebrows, both ears, outline and chin
exactly as in Image 1. Add the girl's hairstyle from Image 2: a chestnut-brown chin-length bob
with straight blunt bangs ending just above the eyebrows. The hair covers the whole cranium,
hugging the skull with even thickness, and falls straight down at both sides to the jaw line,
just outside the cheeks; it ends level with the chin. Both ears stay fully visible beside the
hair, not covered. No bald skin, high peaks, ribbons or clips. Hair stays inside the image with
clear space to every edge. Same flat clean chibi style, rounded deep navy #17284b outline, one
cel-shadow step, one small highlight, no texture, no glow or soft shadow, genuine transparent
background.
```

Mẫu prompt nhìn ngang:

```text
Edit Image 1 only by adding hair. Keep the head shape, face, eye, ear, outline and chin exactly
as in Image 1. Add the girl's hairstyle from Image 2 seen from the side: a chestnut-brown
chin-length bob with straight blunt bangs ending just above the brow. The hair covers the entire
cranium from forehead to nape with even thickness and falls straight down at the back to the
chin line; the back of the head is fully covered, no bald skin. The ear stays fully visible, the
hair passes behind it. No ribbons or clips. Hair stays inside the image with clear space to
every edge. Same flat clean chibi style, rounded deep navy #17284b outline, one cel-shadow step,
one small highlight, no texture, no glow or soft shadow, genuine transparent background.
```

Yêu cầu chung:
- Giữ ảnh đúng cỡ công cụ trả về. Claude căn về `head_side` / `head_front` và chạy
  `tools/fit_check.py` loại `hair_side`, `hair_front` (vùng mặt và tai phải để trống).
- Bản chưa đạt để vào `out/nhap/` kèm lý do.
- Làm xong 2 ảnh thì **dừng**.

## 3. Điểm cần xem khi duyệt

- Tóc bob dài tới cằm, thấp hơn tóc nam. Mũ chỉ che phần đỉnh, nên đuôi tóc lộ dưới vành mũ. Claude
  sẽ chụp kiểm cùng mũ phi công trước khi duyệt.
- Ở cỡ game (~95 px), mái bằng và hai bên tóc dài là chỗ nhận ra nữ. Không cần chi tiết thêm.

## 4. Ràng buộc

- Không sửa mặt, mắt, tai của B1/B2. Không chép hình hay kiểu tóc của game khác.
- Không commit.
