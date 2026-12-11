# Brief cho Codex: thân Phi công nhìn thẳng, phong cách B

Phi công B đã vào game (commit 66ff924). Trong trận đã dùng toàn bộ phong cách B. Ở sảnh, túi đồ và phòng chờ, nhân vật nhìn thẳng: đầu đã là B, nhưng thân vẫn lấy thân áo phi công từ atlas cũ, thu nhỏ 0,75. Thân cũ khác nét và màu với đầu B. Đợt này chỉ vẽ **một thân nhìn thẳng** cho bộ Phi công nam để thay thân cũ.

Đợt này **chưa tích hợp**. Không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Ghi mọi kết quả vào `san-xuat/` trong thư mục này.

**Hai cổng duyệt, dừng ở mỗi cổng:**
1. **Cổng A · Concept.** Codex vẽ ảnh D1 ở mục 3. Claude căn ảnh, ghép thử tóc và mũ, rồi trình người dùng. **Vẽ xong D1 thì dừng.**
2. **Cổng B · Bản nháp ingame.** Claude làm sau khi cổng A được duyệt: tách thân, chụp Godot ở cỡ chân dung. Codex chỉ vẽ lại nếu người dùng góp ý.

## 1. Đọc trước

- `docs/design/body-size-chuan.md`: ma-nơ-canh, khung, mục **Trong game** (tỉ lệ đầu 1,35, thân 0,75, đầu che cổ).
- `BRIEF-SAN-XUAT.md`: khối phong cách của bộ Phi công và cách Claude căn ảnh sửa.
- `out/PROMPTS.md`: khối phong cách B.

## 2. Ảnh tham chiếu

| Tệp | Dùng để |
| --- | --- |
| `san-xuat/B2-khung-than.png` | **Ảnh đưa vào chế độ edit.** Đầu trọc nhìn thẳng B2 (đã duyệt), khung nới xuống dưới 1705×2150, phần dưới trong suốt để vẽ thân |
| `san-xuat/ref-khung-than-chinh-dien.png` | Cỡ thân đã duyệt trong game, vẽ trên B2. Chỉ để tham khảo, **không đưa vào làm ảnh edit**. Khung đỏ là vùng thân, kể cả tay. Vạch đen là sàn, đế giày chạm vạch này. Vạch xanh dương là tâm cổ áo lông. Vạch xanh lá là đáy cằm |
| `out/01-dung-chinh-dien.png` | Trang phục: áo bay xanh mòng két, cổ lông kem, dây đeo nâu, khóa vàng, thắt lưng, cổ tay áo lông, quần xanh, ống quần sáng, ủng nâu. Lấy theo trang phục, **không lấy theo tỉ lệ** (thân demo to bằng đầu, quá to) |
| `san-xuat/A1-than-dat.png`, `A2-than-cam.png` | Nét, màu và độ tròn của thân trong trận đã dùng trong game |

## 3. Cổng A · Ảnh cần vẽ

| Tệp | Ảnh đưa vào | Nội dung |
| --- | --- | --- |
| `san-xuat/D1-than-chinh-dien.png` | `san-xuat/B2-khung-than.png` | Vẽ thêm thân đứng nhìn thẳng dưới đầu B2. **Giữ nguyên đầu** (sọ, tai, mặt, viền, cằm) |

**Tỉ lệ (kiểu Gunny: không cổ, đầu to, thân nhỏ):**
- **Không có cổ.** Cổ áo lông kem ôm ngay dưới cằm. Cằm đè lên mép trên cổ áo, không lộ da cổ.
- Thân thấp: từ tâm cổ áo tới đế giày khoảng **0,8 lần chiều cao đầu**, đúng khung đỏ.
- Thân hẹp hơn đầu: rộng nhất (hai tay) khoảng **0,7 lần bề ngang đầu tính cả tai**, không tràn khỏi khung đỏ.
- Chân ngắn, mập, khoảng 1/3 chiều cao thân. Ủng to tròn.

**Dáng:** đứng thẳng, nhìn thẳng, cân hai bên. Hai tay thả xuôi, hơi tách khỏi thân, nắm tay tròn. Hai chân hơi dang, đế hai ủng cùng một đường sàn. Không vũ khí, không dây đeo súng.

**Trang phục:** như `out/01-dung-chinh-dien.png`, gồm áo bay `#168a9b` với bóng `#126176`, cổ lông và cổ tay áo `#ffedbf`, dây đeo nâu, khóa vàng, huy hiệu cánh vàng, thắt lưng, quần xanh, ủng nâu. Viền `#17284b`, bóng một bậc, không vân.

**Yêu cầu chung:**
- Nền trong suốt thật. Không quầng sáng, không bóng mờ quanh hình, không bóng đổ dưới chân.
- Thân nằm trong ảnh, chừa lề tới mọi mép.
- Khung ảnh được phép đổi. Claude căn về B2 bằng `tools/align_to_mannequin.py` theo **đầu**, nên đầu phải giữ y như ảnh gốc. Nếu công cụ làm đổi đầu (mắt, miệng, tai), sinh lại.

Mẫu prompt:

```text
Edit Image 1 only by adding a standing front-view body under the head. Keep the head, face, ears,
outline and chin exactly as in Image 1. Chibi proportions with NO neck: a cream shearling collar
sits right under the chin and the chin overlaps its top edge. The body is small: from the collar to
the boot soles about 0.8 of the head height, and at most 0.7 of the head width including the arms.
Short chubby legs, big round brown boots, both soles on one ground line. Arms hang relaxed slightly
away from the torso, round fists. Teal (#168a9b) flight jacket with one darker shadow step
(#126176), cream (#ffedbf) collar and cuffs, brown straps with gold buckles, a small gold wing badge,
belt, teal trousers with light cuffs. Same deep navy (#17284b) rounded outline, one cel-shadow step,
flat clean colors, transparent background, clear space to every edge. No weapon, glow or shadow.
```

**Bàn giao cổng A:** ghi prompt thật đã dùng vào `san-xuat/PROMPTS.md`, mục D1. Giữ ảnh đúng cỡ công cụ trả về, không co giãn hay cắt tay. Bản chưa đạt để vào `san-xuat/nhap/` kèm lý do. Báo xong rồi **dừng**.

Sau đó Claude căn D1 về B2 và đo tỉ lệ so với khung đỏ. Claude ghép thử với tóc C3, tóc và mũ C4, kính tròn, đặt cạnh bản đang chạy trong game ở cỡ chân dung, rồi trình người dùng duyệt.

### 3b. Lần 3 (sau lượt rà của Claude, 2026-12-04)

Claude đo hai bản đã vẽ. Số đo tính từ **đáy cằm tới đế giày**, chia cho chiều cao đầu. Mục tiêu là 0,74, tương ứng 0,8 nếu đo từ tâm cổ áo.

| Bản | Cao thân / cao đầu | Rộng thân / rộng đầu kể cả tai | Kết luận |
| --- | --- | --- | --- |
| `nhap/D1-lan-1.png` | 0,84 (hơi cao) | 0,89 (quá rộng) | Loại |
| `nhap/D1-lan-2.png` | **0,61 (quá thấp)** | 0,67 (đạt) | Loại. Cụm "very small" trong prompt làm thân co cả chiều cao |
| Mục tiêu | **0,74** | ≤ 0,70 | |

Ma-nơ-canh `B2-khung-than.png` vẫn đúng chuẩn: phần đầu trùng từng điểm ảnh với `chuan/head_front.png`, phần dưới trong suốt. **Không cần đổi ma-nơ-canh.**

Lần 3 vẫn dùng `B2-khung-than.png` làm **Image 1** (ảnh edit). Đưa thêm `nhap/D1-lan-2.png` làm **Image 2**, chỉ để tham chiếu thân: giữ trang phục, nét và bề ngang, chỉ kéo dài chân. Prompt bỏ chữ "small" và so trực tiếp với Image 2:

```text
Edit Image 1 only, by adding a standing front-view body under the head. Keep the head, face, eyes,
ears, outline and chin of Image 1 exactly; do not redraw them.
Image 2 is the previous attempt: copy its outfit, colors, line weight, arm pose and body WIDTH
exactly, but make the body TALLER: the trousers and boots about 1.5 times as long as in Image 2 and
the torso slightly longer. Target: from the bottom of the chin to the boot soles = 3/4 of the head
height (head = top of skull to bottom of chin). Width including both fists stays at most 0.7 of the
head width including ears. No neck: the cream shearling collar sits right under the chin and the
chin overlaps its top edge. Both boot soles on one flat ground line.
Teal #168a9b flight jacket with one darker #126176 shadow step, cream #ffedbf collar and cuffs,
brown straps with gold buckles, small gold wing badge, belt, teal trousers with light cuffs, big
round brown boots. Deep navy #17284b rounded outline, flat fills, one crisp cel-shadow step.
Genuine transparent background, clear margin to every edge. No weapon, strap gun, hair, hat, glow,
texture or cast shadow.
```

Nếu thân ra quá 0,80 hoặc dưới 0,68, cho vào `nhap/` rồi sinh lại, tối đa 3 lần, và ghi số lần vào `PROMPTS.md`. Đặt bản đạt tên `san-xuat/D1-than-chinh-dien.png` rồi **dừng**.

## 4. Cổng B · Bản nháp ingame (Claude)

Chỉ làm khi cổng A đã duyệt.
- Tách thân dưới cằm thành lớp riêng, đo tâm cổ áo và đế giày.
- Chụp Godot 960×540 và 640×360 trên màn hình ảo. Cảnh: chân dung sảnh, túi đồ, phòng chờ, với các biến thể không mũ, có mũ, kính tròn. Thân đọc từ `captures/`, chưa vào `art/`.
- Trình người dùng rồi **dừng**. Sau khi người dùng duyệt mới đưa vào `art/equipment/body/chuan/` và thay `ProfileArt.draw_front_body` trong `StyleB.draw_front`.

## 5. Ràng buộc

- Chỉ bộ Phi công nam. Áo trinh sát, áo thuyền trưởng và các tóc khác giữ atlas cũ.
- Không vẽ lại đầu, tóc, mũ hay mặt. Các lớp đó đã duyệt.
- Không chép hình hay trang phục của game khác. Chỉ học tỉ lệ chibi.
- Không commit.

### 3c. Chốt (2026-12-04)

Người dùng xem cả hai và chọn **lần 2** (thân ngắn: cằm→đế 0,60H, rộng 0,67), thấy đẹp hơn lần 4 (0,80H). `san-xuat/D1-than-chinh-dien.png` = `nhap/D1-lan-2.png`. Lần 3–5 giữ trong `nhap/` để tra. Khung thân nhìn thẳng lấy theo số đo thật của lần 2: đế giày y 1714 trên khung B2 1705×2150, thay vạch sàn y 1829 của khung đỏ.

### 3d. D1.3 · bản giữa (2026-12-04)

Người dùng muốn thêm một bản thân **dài hơn D1.2 nhưng ngắn hơn D1.4** để so. Tên trong trao đổi là
"D1.3"; tệp đặt tên `giua` để không lẫn với `nhap/D1-lan-3.png` cũ.

| Bản | Cằm→đế / cao đầu | Đế giày trên khung B2 | Rộng / rộng đầu |
| --- | --- | --- | --- |
| D1.2 (`nhap/D1-lan-2.png`, đang chạy) | 0,60 | y 1714 | 0,67 |
| **D1.3 · mục tiêu** | **0,70 (nhận 0,67–0,73)** | **y ≈ 1793** | **≤ 0,70** |
| D1.4 (`nhap/D1-lan-4.png`) | 0,80 | y 1877 | 0,67 |

- Image 1 (edit): `san-xuat/B2-khung-than.png`. Giữ nguyên đầu.
- Image 2 (tham chiếu chính): `san-xuat/nhap/D1-lan-2.png`. Chép y trang phục, màu, nét, dáng tay, bề ngang.
- Image 3 (giới hạn trên): `san-xuat/nhap/D1-lan-4.png`. Thân **không được dài bằng** ảnh này.

```text
Edit Image 1 only, by adding a standing front-view body under the head. Keep the head, face, eyes,
ears, outline and chin of Image 1 exactly; do not redraw them.
Image 2 is the approved short body: copy its outfit, colors, line weight, arm pose, fists, boots and
body WIDTH exactly. Make the body a little TALLER than Image 2 but clearly SHORTER than Image 3:
trousers about 1.3 times as long as in Image 2, torso about the same, boots the same size.
Target: from the bottom of the chin to the boot soles = 0.7 of the head height (head = top of skull
to bottom of chin). Width including both fists at most 0.7 of the head width including ears.
No neck: the cream shearling collar sits right under the chin and the chin overlaps its top edge.
Both boot soles on one flat ground line.
Teal #168a9b flight jacket with one darker #126176 shadow step, cream #ffedbf collar and cuffs,
brown straps with gold buckles, small gold wing badge, belt, teal trousers with light cuffs, big
round brown boots. Deep navy #17284b rounded outline, flat fills, one crisp cel-shadow step.
Genuine transparent background, clear margin to every edge. No weapon, gun strap, hair, hat, glow,
texture or cast shadow.
```

**Tự đo mỗi bản** (không ước lượng bằng mắt), chạy trong `san-xuat/`:

```sh
python3 d1/do_d1.py nhap/D1-giua-lan-1.png
```

Lệnh in `h` (cằm→đế / cao đầu), `w` (rộng / rộng đầu) và `err` (độ khớp đầu, phải ≤ 6). Đạt khi
`h` trong 0,67–0,73, `w` ≤ 0,70, `err` ≤ 6.

- Mỗi lần sinh lưu `nhap/D1-giua-lan-<n>.png`, tối đa 4 lần. Sau mỗi lần chạy lệnh đo; lần sau
  chỉnh "1.3 times" lên hoặc xuống theo kết quả.
- Bản đạt chép thêm thành `san-xuat/D1-giua.png`. **Không ghi đè** `D1-than-chinh-dien.png`.
- Ghi prompt thật và số đo từng lần vào `san-xuat/PROMPTS.md`, mục **D1.3 · bản giữa**.
- Không sửa `art/`, `equipment/`, `battle/`, `ui/` hay code. Không commit. Xong thì **dừng**.
