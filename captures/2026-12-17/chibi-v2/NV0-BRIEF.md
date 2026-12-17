# Brief NV0: khóa phong cách nhân vật chibi v2 (SD-11 · MB-22)

Người dùng muốn dựng lại nhân vật chibi theo phong cách Gunny Mobi. Hướng, phần phải giữ và lộ trình ghi ở
`docs/design/chibi-v2.md`. NV0 **chỉ tìm và khóa phong cách**, trên bộ Phi công nam và nữ đang có. Chưa cắt
sprite, chưa căn khung, chưa Godot.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Mọi kết quả ghi vào
`captures/2026-12-17/chibi-v2/out/nv0/`.

**Chỉ có cổng A.** NV1 trở đi mới dựng lớp đúng khung và có cổng B. Trình xong thì **dừng chờ duyệt**.

## 1. Đọc trước

- `docs/design/chibi-v2.md`: toàn bộ, nhất là bảng "Hiện tại và Gunny Mobi khác gì", "Giữ nguyên", "Khóa nét chung với Sảnh"
- `docs/design/body-size-chuan.md`: số đo chuẩn, hợp đồng tọa độ đầu
- `docs/skills/skyline-equipment-art/prompts/style-lock.md`: khóa hiện tại, để biết cái gì sẽ đổi
- `captures/2026-12-17/art-gunny-mobi/out/c0b/style-lock-v25.md`: phong cách Sảnh V2.5 đang làm
- Ảnh trong checkout chính `/home/f1/Documents/dev/skyline-duel`:
  - `art/equipment/outfit_male_pilot_battle.png` (2172×724): 4 dáng trong trận hiện tại, **mốc dáng**
  - `art/equipment/body/chuan/fit/head_side.png`, `head_front.png`, `body_front.png`: ma-nơ-canh, **mốc tỉ lệ**
  - `art/equipment/body/chuan/head_female_side.png`, `hair_female_default_side.png`: đầu và tóc nữ hiện tại
  - `art/equipment/body/chuan/glasses_round_side.png`, `glasses_lam_side.png`: để thử kính trên mặt mới
  - `screenshots/sd-02/phong-va-tran/02-tran-cau-vong-960.png`: ảnh trận 960×540 để ghép
  - `captures/2026-12-17/art-gunny-mobi/out/c0b/hud-dai-V25.png`: khung avatar V2.5
  - `tham-chieu/sd-02/03-gunny-sanh-mobile.jpg` (góc trên trái), `04-gunny-phong-cho-tran-don.png`: **chỉ để quan sát phong cách**

## 2. Phong cách cần đạt

Theo bảng trong `docs/design/chibi-v2.md`. Tóm tắt:
- Giữ tỉ lệ đầu : thân khoảng 1 : 1,2, góc nhìn, dáng và bộ đồ Phi công (mũ da có kính bay, áo xanh mòng két cổ lông cừu kem, chi tiết vàng).
- Mắt to có tròng màu chuyển sắc, hai điểm sáng, mí trên đậm. Mũi gần như không có, miệng nhỏ, má hồng.
- Tóc lọn to, có vòng sáng và sợi sáng, màu bão hòa hơn.
- Nét mảnh màu tối theo vật liệu, không đen. Viền ngoài dày khoảng gấp đôi nét trong. Mất nét ở mép sáng trên-trái.
- Tô mềm 2–3 tầng, rim light hẹp, da hồng đào bóng ngả hồng.

**Hai mức mắt**, trình cả hai để người dùng chọn:
- **A · Vừa:** mắt cao khoảng 0,20H (H là chiều cao đỉnh sọ tới cằm), gần chibi hiện tại hơn.
- **B · To:** mắt cao khoảng 0,27H, sát Gunny Mobi.

Tâm mắt giữ đúng chỗ ma-nơ-canh (nhìn ngang `(922, 790)` trên khung 1479×1464).

## 3. Cổng A · Tờ cần trình (`out/nv0/`)

| Tệp | Nội dung |
| --- | --- |
| `chan-dung-nam-A.png`, `chan-dung-nam-B.png`, `chan-dung-nu-A.png`, `chan-dung-nu-B.png` | Chân dung avatar, đầu và vai, ba phần tư quay phải. Nền trong suốt, 1024×1024. Prompt P1 |
| `chinh-dien-nam.png`, `chinh-dien-nu.png` | Toàn thân chính diện, dùng ở Túi và Sảnh, theo mức mắt Codex khuyên dùng. Khung 1705×2150 như `fit/body_front.png`, nền trong suốt. Prompt P2 |
| `dang-tran-nam.png`, `dang-tran-nu.png` | 4 dáng nhìn ngang quay phải, cùng thứ tự và bố cục với `outfit_male_pilot_battle.png`: quỳ chờ, bò A, bò B, nằm cầm. Nền trong suốt, khoảng 2172×724. Prompt P3 |
| `chong-ma-no-canh.png` | Script chồng `chinh-dien-nam.png` lên `fit/body_front.png` + `fit/head_front.png` (alpha 50%), và đầu dáng quỳ lên `fit/head_side.png` sau khi đưa về cùng H. Vẽ mốc đỉnh sọ, cằm, tâm mắt, cổ. Ghi độ lệch theo px |
| `thu-kinh.png` | Script đặt `glasses_round_side.png`, `glasses_lam_side.png` lên đầu nhìn ngang mới (mức A và B) theo tâm mắt. Phóng to để thấy kính có che đủ mắt không |
| `khung-avatar.png` | Script đặt `chan-dung-*` vào khung avatar của `hud-dai-V25.png` ở cỡ 2x và cỡ thật 76 px |
| `ghep-tran-960.png`, `ghep-tran-640.png` | Script ghép dáng quỳ chờ mới vào `02-tran-cau-vong-960.png`, **đúng chiều cao** của nhân vật đang có trong ảnh (đo khung bao nhân vật cũ trong ảnh rồi khớp chiều cao). Đặt nhân vật mới ở ghế trái, giữ nhân vật cũ ở ghế phải để so. Thu về 640×360 |
| `to-so-sanh-nv0.png` | 1920×1080, ghép bằng script. Hàng 1: hiện tại (crop `outfit_male_pilot_battle.png`, đầu nữ hiện tại). Hàng 2: mức A. Hàng 3: mức B. Cột: chân dung, chính diện (chỉ mức khuyên dùng), dáng quỳ, crop ghép trận 640. Góc tờ để ảnh tham chiếu 03 thu nhỏ, ghi "tham chiếu phong cách" |
| `style-lock-nhan-vat-v2.md` | Bản nháp khóa phong cách nhân vật mới. Dạng như `style-lock.md`: một khối prompt tiếng Anh, kèm quy ước đo được: màu nét theo vật liệu, tỉ lệ dày viền ngoài/nét trong, chiều cao mắt theo H, số điểm sáng, số tầng bóng, mã hex da, bóng da, má. Ghi chỗ phải khớp với `style-lock-v25.md` của Sảnh |
| `PROMPTS.md` | Toàn bộ prompt, kể cả lần sửa, và ảnh nào đính kèm vào prompt nào |

Yêu cầu chung:
- Chữ, nhãn, mốc, số trên tờ do script vẽ. Không để AI vẽ chữ hay số.
- Nhân vật phải nhận ra là Phi công Skyline: mũ da, kính bay vàng, cổ lông cừu, áo xanh mòng két.
- Ảnh nguồn tạo ở cỡ đủ lớn, không phóng ảnh nhỏ lên.
- Không cắt sprite, không chỉnh khung theo hợp đồng tọa độ. Phần đó thuộc NV1.

Trình xong thì **dừng** và liệt kê:
1. Mức mắt Codex khuyên dùng và lý do: đọc được trong trận 640×360, kính còn khớp, hợp với Sảnh V2.5.
2. Độ lệch so với ma-nơ-canh (đỉnh sọ, cằm, tâm mắt, cổ, đế giày) đo trên `chong-ma-no-canh.png`.
3. Kính hiện tại có dùng tiếp được không.
4. Các điểm người dùng cần chọn (màu tóc, màu tròng, độ hồng má, mức mắt…).

## 4. Ràng buộc

- Không chép nhân vật, khuôn mặt, kiểu tóc đặc trưng, trang phục hay tranh của Gunny Mobi hay game khác.
- Không dùng ảnh Gunny (`tham-chieu/sd-02/*`) làm ảnh đầu vào hay đính kèm vào ImageGen. Chỉ quan sát bằng mắt
  rồi mô tả bằng lời. Ảnh đính kèm vào ImageGen chỉ được là ảnh Skyline.
- Không commit. Không sửa tệp ngoài `captures/2026-12-17/chibi-v2/out/nv0/`.

## 5. Prompt mẫu

Dán **khối phong cách** vào cả ba prompt. Thay `<EYES>` bằng dòng của mức A hoặc B. Thay `<WHO>` bằng dòng nam hoặc nữ.

**Khối phong cách:**

```
Original 2D chibi character art for the game Skyline Duel. Glossy casual mobile game style.
Big head, small body, head-to-body ratio about 1:1.2. Thin line art tinted by material, never black:
dark reddish brown on skin, darker hair hue on hair, darker cloth hue on clothes. Outer silhouette line
about twice as thick as interior lines; lines fade out on sunlit upper-left edges. Soft painted shading
with two or three blended value tiers, narrow upper-left rim light, single upper-left light source.
Saturated jewel-tone colours. Peach skin with pink-tinted shadow and soft rosy cheeks. Hair in large
pointed locks with a glossy highlight band on the crown and thin light streaks along the locks.
Tiny or no nose, small mouth.
<EYES>
No text, no logo, no ground shadow, no detached glow or particles.
```

**Mức mắt:**

```
A: Moderately large eyes, each eye about one fifth of the head height, vertical oval iris with
colour gradient dark at top to bright at bottom, one big white highlight upper-left and one small
highlight lower-right, bold upper eyelid line with a few short lashes.
```

```
B: Very large expressive eyes, each eye about a quarter of the head height, tall oval iris with
colour gradient dark at top to bright at bottom, one big white highlight upper-left and one small
highlight lower-right, thick upper eyelid line with short lashes, small lower lash line.
```

**Nhân vật:**

```
Male: young boy pilot, chestnut brown short tousled hair, warm amber eyes.
```

```
Female: young girl pilot, chestnut brown shoulder-length hair with soft bangs, teal eyes.
```

Bộ đồ dùng chung cho mọi prompt:

```
Outfit (keep exactly, from the attached Skyline Duel sprite): brown leather aviator cap with
sheepskin trim and ear flaps, round brass flight goggles pushed up on the cap, teal-blue flight
jacket with thick cream sheepskin collar and cuffs, small gold badge and buttons, gold belt buckle,
teal trousers, dark teal boots with gold straps.
```

### P1 · Chân dung avatar

Đính kèm: `art/equipment/outfit_male_pilot_battle.png` (bộ đồ và nhận diện). Với nữ, đính kèm thêm
`art/equipment/body/chuan/head_female_side.png` và `hair_female_default_side.png`.

```
Use case: character portrait for a round avatar frame, 1024x1024, true transparent background.
Head and shoulders only, three-quarter view facing right, looking slightly toward the viewer,
friendly confident smile. Centre the face; leave a small margin so a circular crop keeps the whole head
and goggles.
<WHO>
<Outfit block>
<Style block with EYES>
The attached image is our own game sprite: keep its outfit, colours and identity, but repaint the face,
hair and rendering in the new style described here.
```

### P2 · Toàn thân chính diện

Đính kèm: `art/equipment/body/chuan/fit/body_front.png` (tỉ lệ thân, chân, tay) và `fit/head_front.png`
(cỡ và vị trí đầu), `outfit_male_pilot_battle.png` (bộ đồ). Với nữ, thêm đầu và tóc nữ hiện tại.

```
Use case: full-body front view character for an inventory screen, canvas 1705x2150, true transparent
background. Standing front view, arms relaxed slightly away from the body, feet apart, facing the viewer.
Images 1 and 2 are the body and head mannequins: match their proportions, head size, head position,
shoulder width, arm length and foot line exactly; draw the character over them, never show the
mannequin. Image 3 is our own sprite for the outfit.
<WHO>
<Outfit block>
<Style block with EYES>
```

### P3 · 4 dáng trong trận

Đính kèm: `art/equipment/outfit_male_pilot_battle.png` (đúng dáng, thứ tự, khoảng cách). Với nữ, thêm đầu và
tóc nữ hiện tại.

```
Use case: in-game side-view pose sheet, about 2172x724, true transparent background, four separate poses
in one row with clear gaps. The attached image is the exact pose and layout reference: keep each pose,
its silhouette, the ground line, limb positions and spacing exactly, left to right: kneeling idle,
crawl A, crawl B, prone holding pose with fists forward. Three-quarter side view facing right.
Repaint only the face, hair and rendering in the new style.
<WHO>
<Outfit block>
<Style block with EYES>
The character is shown small in battle: keep the silhouette clean and the outer line readable,
avoid tiny details that disappear at 60 px tall.
```
