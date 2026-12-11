# Brief cho Codex: demo phong cách nhân vật B

Đây là ảnh demo để duyệt. **Không sửa `art/`, `equipment/catalog.json` hay code.** Chỉ ghi ảnh vào `out/` trong thư mục này.

## Mục tiêu

Vẽ lại Phi công nam, vũ khí Cannon, mũ phi công và tóc nâu theo phong cách mới gần với icon đạo cụ SD-07:

- Đầu to hơn bản hiện tại. Đầu cao bằng khoảng 55% chiều cao cả người khi đứng.
- Mắt to, có tròng sáng và một đốm sáng. Mặt biểu cảm như phi công trong `ref/mau-net-bang.png`.
- Thân tròn, tay chân ngắn, bàn tay tròn gọn.
- Màu tươi, bão hòa cao, sạch. Không vân cọ, không nhiễu, không vết bẩn.
- Viền xanh than bo mềm, dày khoảng 3–4% bề rộng hình, giống icon. Bóng cel một bậc và một cạnh sáng nhẹ.
- Giữ nhận diện cũ: mũ da phi công có kính bay, áo bay xanh viền lông kem, thắt lưng vàng, tóc nâu.

## Ảnh tham chiếu (`ref/`)

| Tệp | Dùng để |
| --- | --- |
| `mau-net-bang.png`, `mau-net-an-than.png` | **Mẫu nét vẽ, mặt và màu.** Ưu tiên cao nhất về phong cách |
| `cu-quy.png`, `cu-bo-a.png`, `cu-bo-b.png`, `cu-nam-ban.png` | Dáng và trang phục trong trận hiện tại (nhìn ngang, quay phải) |
| `cu-ao-chinh-dien.png` | Áo chính diện ở Túi/hồ sơ |
| `cu-mu-phi-cong.png`, `cu-toc-nau.png` | Mũ và tóc hiện tại |
| `cu-cannon.png` | Vũ khí Cannon hiện tại |

Mỗi lần sinh ảnh, đưa vào **hai ảnh theo thứ tự**: (1) ảnh cũ của đúng món để giữ nhận diện, (2) `mau-net-bang.png` để lấy nét vẽ.

## Danh sách ảnh cần xuất (`out/`)

PNG RGBA nền trong suốt thật, mỗi tệp một hình, chừa khoảng trống quanh hình.

| Tệp | Nội dung | Ảnh cũ đưa vào |
| --- | --- | --- |
| `01-dung-chinh-dien.png` | Phi công đứng thẳng chính diện, đủ mũ, tóc, áo, hai tay buông, không vũ khí | `cu-ao-chinh-dien.png` |
| `02-quy-ngang.png` | Quỳ chờ, nhìn ngang quay phải, như `cu-quy.png` | `cu-quy.png` |
| `03-bo-a-ngang.png` | Bò nhịp A, ngực và hông thấp, Cannon đeo sau lưng | `cu-bo-a.png` |
| `04-nam-ban-ngang.png` | Nằm úp, hai tay cầm Cannon hướng sang phải, nòng hơi chếch lên | `cu-nam-ban.png` |
| `05-cannon.png` | Cannon rời, nằm ngang, miệng nòng bên phải | `cu-cannon.png` |
| `06-mu-phi-cong.png` | Mũ rời nhìn ngang quay phải, có kính bay | `cu-mu-phi-cong.png` |
| `07-toc-nau.png` | Tóc nâu rời nhìn ngang quay phải | `cu-toc-nau.png` |
| `08-dau-tron.png` | Đầu trọc nhìn ngang quay phải, có mắt, tai, không tóc, để kiểm tra việc đeo mũ và tóc | không có |

Ảnh 02–04 phải **cùng tỉ lệ đầu và thân, cùng màu, cùng độ dày nét** với nhau. Nếu lệch thì sinh lại, không sửa tay.

## Prompt mẫu

```text
Image 1 shows the current item to keep its identity. Image 2 is the approved art style reference.
Redraw as a single 2D chibi game sprite on genuine transparent RGBA.
Show: [mô tả từ cột "Nội dung", viết bằng tiếng Anh].
Style: very large head (about 55% of standing height), big glossy eyes with a white
highlight, round body, short limbs. Bright saturated clean colors, no texture, no noise,
no grime. Rounded deep navy outline about 3–4% of sprite width, one step of cel shading,
a restrained edge highlight. Keep the aviator leather helmet with flight goggles,
teal flight suit with cream fur trim, gold belt buckle, brown hair.
One subject only. No text, no logo, no background, no ground shadow, no glow, no particles.
Leave clear space around the subject.
```

## Bàn giao

Ghi các prompt đã dùng thực tế vào `out/PROMPTS.md`. Báo khi xong để Claude ghép bảng duyệt: bản cũ cạnh bản mới, ghép lên nền Bến Mây ở 960×540 và 640×360, đặt cạnh icon SD-07.
