# Brief: vẽ lại trang phục mặc định (khi tháo hết đồ), phong cách B, bản nam và bản nữ

Khi người chơi tháo hết áo, quần, giày, game vẽ thân mặc định `base_body` từ atlas cũ
(`ref/mac-dinh-cu.png`): áo thun kem, quần xanh mòng két, ủng xanh, nét đen, có cổ. Thân này khác
nét và tỉ lệ với đầu B đã duyệt. Đợt này thiết kế lại thân mặc định theo phong cách B, **một bản nam
và một bản nữ**.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Mọi kết quả
ghi vào `captures/2026-12-04/trang-phuc-mac-dinh/out/`. Không commit.

## Các bước và điểm dừng

| Bước | Ai | Nội dung | Dừng chờ |
| --- | --- | --- | --- |
| **0 · Phác thiết kế** | Codex | Mỗi giới một ảnh nhân vật đứng nhìn thẳng mặc đồ mặc định (mục 3). Chỉ để chốt kiểu dáng và màu | Người dùng duyệt kiểu của **cả hai** |
| A · Concept trên ma-nơ-canh | Codex | Vẽ lại đồ đã duyệt lên 3 ô thân: nhìn thẳng, nằm/bò, cầm (mục 4). Nam trước, nữ sau | Người dùng duyệt từng giới |
| B · Bản nháp ingame | Claude | Tách sprite, `fit_check`, chụp Godot | Người dùng duyệt rồi mới tích hợp |

**Đợt giao này chỉ làm bước 0.** Bước A và B ghi sẵn để Codex biết ảnh bước 0 sẽ dùng vào đâu.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/outfit.md`, `prompts/style-lock.md`
- `docs/design/body-size-chuan.md` (ma-nơ-canh, khung, mục **Trong game**)

## 2. Món

| Mục | Nam | Nữ |
| --- | --- | --- |
| Áo | <Đề xuất: áo thun cộc tay kem `#ffedbf`, cổ tròn> | <Đề xuất: áo thun cộc tay kem `#ffedbf`, cổ tròn, tay hơi phồng> |
| Quần, váy | <Đề xuất: quần lửng xanh mòng két nhạt, ống rộng> | <Đề xuất: quần lửng hoặc váy chữ A xanh mòng két nhạt> |
| Giày | <Đề xuất: giày vải tròn xanh xám, đế sáng> | <Đề xuất: giày vải tròn xanh xám, đế sáng> |
| Đầu dùng để phác | Đầu B2 + tóc ngắn C3 đã duyệt (`ref/phi-cong-b-dung.png`). Không vẽ lại đầu | **Chưa có đầu nữ phong cách B.** Vẽ đầu nữ mới cùng cách dựng với B2: cùng cỡ đầu, mắt to có đốm sáng, má hồng, tai, viền. Tóc mặc định nữ: <đề xuất: tóc ngắn ngang vai, mái bằng, nâu> |

Chung: mộc, đơn giản, nhìn ra ngay là "chưa mặc đồ", không lấn các bộ bán trong cửa hàng. Ít chi
tiết, đọc được ở 640×360. Viền `#17284b`, bóng một bậc, không vân, không chuyển màu. Hai bản là một
cặp: cùng bảng màu, cùng độ chi tiết.

## 3. Bước 0 · Phác thiết kế (`out/phac/`)

| Tệp | Ảnh đưa vào | Nội dung |
| --- | --- | --- |
| `nam.png` | `ref/phi-cong-b-dung.png` (edit) | Giữ nguyên đầu và tóc; thay bộ Phi công bằng đồ mặc định nam. Giữ dáng đứng, tỉ lệ thân, không cổ, cằm đè cổ áo, đế giày cùng một đường |
| `nu.png` | `ref/phi-cong-b-dung.png` (chỉ tham chiếu tỉ lệ và nét) + `out/phac/nam.png` khi đã có | Nhân vật nữ cùng chiều cao, cùng tỉ lệ đầu : thân, cùng dáng đứng; đầu nữ mới và đồ mặc định nữ |
| `cap.png` | Claude ghép | Claude ghép nam, nữ và đồ cũ cạnh nhau, có nhãn, để người dùng duyệt. Codex không cần làm |

Mẫu prompt nam:

```text
Edit Image 1 only. Keep the head, face, hair, ears, outline and chin exactly as in Image 1, and keep
the same standing front pose, body height, width and boot sole line. Replace ONLY the clothing with
a plain default outfit for a chibi boy, simple and humble: a short-sleeved cream (#ffedbf)
round-neck T-shirt, loose light teal knee shorts, round blue-grey canvas shoes with a light sole.
No neck: the T-shirt collar sits right under the chin. No straps, badge, belt buckle or pockets.
Deep navy (#17284b) rounded outline of the same weight, flat fills, one crisp cel-shadow step, no
texture or gradient. Genuine transparent background, no glow or cast shadow. No hat, glasses or weapon.
```

Mẫu prompt nữ:

```text
Draw a chibi girl as the matching pair of Image 2 (the boy), in exactly the same style: same head
size and construction as Image 1 (big round eyes with a highlight, blush cheeks, ears, deep navy
#17284b rounded outline), same body height and head-to-body ratio, same standing front pose, no
neck, boot soles on one ground line. Default hair: brown shoulder-length bob with straight bangs.
Plain default outfit: short-sleeved cream (#ffedbf) round-neck T-shirt with slightly puffed sleeves,
light teal knee shorts, round blue-grey canvas shoes with a light sole. Flat fills, one crisp
cel-shadow step, no texture or gradient. Genuine transparent background, no glow or cast shadow.
No hat, glasses or weapon.
```

Yêu cầu chung:
- Giữ ảnh đúng cỡ công cụ trả về, không co giãn hay cắt. Bản chưa đạt để vào `out/nhap/` kèm lý do.
- Ghi prompt thật đã dùng vào `out/PROMPTS.md`.
- Làm xong `nam.png` và `nu.png` thì **dừng**. Không làm bước A.

## 4. Bước A · Concept trên ma-nơ-canh (sau khi bước 0 đã duyệt)

Giữ nguyên khung, đầu, dáng, vị trí cổ, vai, hông, đế giày của ảnh đưa vào; chỉ thay quần áo theo
kiểu đã duyệt ở bước 0.

| Tờ | Ảnh đưa vào | Mốc giữ |
| --- | --- | --- |
| `mac-dinh-<gioi>-dung.png` | `../phong-cach-b-demo/san-xuat/B2-khung-than.png` (ô `body_front`) | Cằm đè cổ áo; đế giày y 1787 (D1.3); rộng kể cả tay ≤ 0,7 bề ngang đầu |
| `mac-dinh-<gioi>-nam-bo.png` | `../phong-cach-b-demo/san-xuat/A1-than-dat.png` (ô `body_ground`, 3 khung) | Đỉnh cổ y 271, đế giày y 519 |
| `mac-dinh-<gioi>-cam.png` | `../phong-cach-b-demo/san-xuat/A2-than-cam.png` (ô `body_hold`) | Đỉnh cổ (681, 203), đế giày y 520; bắp tay, cẳng tay tách lớp |

Bản nữ chỉ làm bước A khi đã có ma-nơ-canh đầu nữ (nhìn thẳng và nhìn ngang) được duyệt. Claude sẽ
ghi brief riêng cho phần đó.

## 5. Bước B · Bản nháp ingame (Claude, sau khi bước A đã duyệt)

Tách sprite theo hộp cắt của `body_front`, `body_ground`, `body_hold`; `fit_check`; chụp Godot
960×540 và 640×360 ở sảnh, Túi, phòng và trong trận. Duyệt xong mới đưa vào `art/` và cho `StyleB`
vẽ thân mặc định thay `base_body`.

## 6. Ràng buộc

- Không vẽ lại đầu, mặt, tóc nam. Không chép hình hay trang phục của game khác.
- Không commit.
