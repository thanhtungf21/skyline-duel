# SD-11 · Sản xuất Phi công B

ImageGen tích hợp, `transparent_background=true`. Lượt 1 trong `nhap/` chưa đạt: A1 lệch tỉ lệ và có dây; A2 thiếu cổ da; B2 sai nét mặt; B3a sau đó đã được Claude căn. B1 gốc giữ nguyên. Lượt 2 bên dưới chờ Claude kiểm tra và căn.

Phong cách chung trong ba prompt A1, A2, B2:

```text
Style: clean flat chibi game sprite, bold rounded deep navy #17284b outlines, teal #168a9b and #126176 suit, cream #ffedbf fur, one cel-shadow step, one restrained highlight, no texture, no text, genuine transparent background.
```

## A1 · tham chiếu out/03 và out/04

```text
References show approved style and proportions. Produce ONE horizontal sprite sheet with THREE separated complete headless bodies, left to right prone idle, crawl A, crawl B, strict side view facing right. Each has a short skin neck and cream fur collar, round body, short legs, both hands braced on ground in crawl rhythm. Common baseline, equal size and neck-to-hip alignment. Wide transparent gaps. No heads, weapons or gun straps.
```

## A2 · tham chiếu out/03 và out/04

```text
References show approved style and proportions. Produce ONE horizontal sheet with THREE separate pieces, left to right: prone side-facing-right headless armless torso for holding weapon, detached upper arm from shoulder to elbow with cream fur cuff, detached forearm with clenched fist. Keep torso same size as reference's body; wide transparent gaps. No head, no weapon or gun strap.
```

## B2 · tham chiếu out/01 và out/08

```text
Create one isolated bald male chibi head facing directly forward, matching face and style of Image 1 and head style of Image 2: two large glossy amber eyes with white highlights, rosy cheeks, two ears, chin. No neck, hair, cap, body. Transparent margin on each side at least half the height of the head.
```

## B3a · hai lần sửa B1

```text
Edit Image 1 only by changing the facial expression to blinking: close the eye as a single downward curve. Keep the cheeks and mouth unchanged. Keep the skull, ear, outline, all other pixels, canvas size 1479×1464 and position pixel-identical. Transparent background.
```

```text
Edit the original image in place. Exact canvas size 1479 × 1464 pixels, do not resize or reposition any pixel. Change only the eye into a closed downward curve for blinking; keep mouth and blush as is. Preserve the original head, ear, skull, outline and all pixels outside the eye exactly. Transparent background.
```

## Lượt 2 · ImageGen tích hợp

Ảnh nguyên trạng, chưa căn hoặc tách lớp. A1, A2 là bản để Claude kiểm tỷ lệ; B2, B3b–c, C1–C4 chờ căn và kiểm khớp. Nháp B3c lần đầu có giọt mồ hôi nằm trên vùng tóc che; lần 2 đã chuyển xuống cạnh mắt. C4 có đường chỉ trên mũ, cần xem khi duyệt.

Ảnh tham chiếu theo thứ tự: A1 dùng `art/equipment/profile/atlas-ao.png`, `out/03-bo-a-ngang.png`, `out/04-nam-ban-ngang.png`; A2 dùng A1 và `art/equipment/profile/atlas-cam-vu-khi.png`; B2 dùng B1 và `out/01-dung-chinh-dien.png`; B3b, B3c và C1 dùng B1; C2 dùng C1; C3 dùng B2; C4 dùng C3.

### A1-lan-2

```text
Image 1 top row supplies pose layout; Images 2 and 3 supply approved style, colors and chibi anatomy. Produce ONE horizontal sprite sheet with THREE separated headless bodies, left to right prone idle, crawl A, crawl B, strict side view facing right. All three use the SAME torso: identical length and thickness; only the arms, legs and a slight chest lift (at most 10% of torso height) change. Neck-to-hip distance and neck height match across frames; no frame flatter, longer or more hunched. Each has a short skin neck and cream fur collar, round body, short legs, hands braced on the ground in crawl rhythm. Common ground line, wide transparent gaps. No head, weapon, strap. Style: clean flat chibi game sprite, bold rounded deep navy #17284b outlines, teal #168a9b and #126176 suit, cream #ffedbf fur, one cel-shadow step, no texture, no text, genuine transparent background, no glow or soft shadow.
```

### A2-lan-2

```text
Image 1 is the approved size and style; match its LEFT idle body's torso length, thickness, clothing and short peach skin neck with cream fur collar. Image 2 top row gives the piece layout, not its painted style. Draw ONE horizontal sheet with three widely separated pieces: left is a headless armless prone torso facing right, with short skin neck and cream fur collar, legs and boots, no arms, no weapon, no gun strap; center detached upper arm from shoulder to elbow with cream fur cuff; right detached forearm with small clenched fist. Transparent gaps. Same flat clean chibi style, rounded deep navy #17284b outline, one cel shadow, no texture, no glow or soft shadow, genuine transparent background.
```

### B2-lan-2

```text
Create an isolated bald male chibi head strictly front-facing, the same gentle expression as Image 1 and facial style of Image 2: two big glossy amber eyes with white catchlights, relaxed gently curved eyebrows, small closed smile like Image 1, rosy cheeks, two ears, ends at chin. No frown, angry eyebrows, open mouth, hair, hat, neck or body. Style: clean flat chibi game sprite, bold rounded deep navy #17284b outlines, teal #168a9b and #126176 suit, cream #ffedbf fur, one cel-shadow step, no texture, no text, genuine transparent background, no glow or soft shadow.
```

### B3b

```text
Edit Image 1 only by changing the facial expression to crying from a hit. Keep the skull shape, ear, outline, chin and cheeks exactly as in Image 1. Eye squeezed shut as a bold > shape, brow knitted, mouth open in a wobbly wail, one pale-blue tear stream running from the eye corner down the cheek, staying inside the head outline. Same deep navy #17284b outline, flat colors, transparent background.
```

### B3c

```text
Edit Image 1 only by changing the facial expression to sadness from low health. Keep skull shape, ear, outline, chin and cheeks exactly as in Image 1. Eye remains open with drooping upper lid, eyebrow raised toward center, small downward-curving mouth, one small sweat drop on temple. All facial features stay within head outline and below hairline. Same deep navy #17284b outline, flat colors, transparent background.
```

### B3c-lan-2

```text
Edit Image 1 only to express sadness from low health. Keep skull, ear, outline, chin and cheeks as in Image 1. The eye is open, drooping upper lid, brow raised toward center, small downturned mouth. Place ONE small blue sweat drop on the exposed temple immediately beside the outer eye, at eye height, BELOW the eyebrow line, well away from skull and future hair fringe. All details inside head. Same flat clean chibi style, rounded deep navy #17284b outline, one cel shadow, no texture, no glow or soft shadow, genuine transparent background.
```

### C1

```text
Edit Image 1 only by adding hair. Keep the head shape, face, ear, outline and chin exactly as in Image 1. Add a chestnut-brown chibi hairstyle that covers the entire cranium from forehead to nape, hugging the skull curve with an even thickness (about 7% of head height). The back of the head is fully covered down to the earlobe line and nape; no bald skin anywhere. Fringe covers the forehead down to the brow, ending just past the brow line, not pushed forward. A few short locks at the temple and nape. The ear stays fully visible. Same rounded deep navy #17284b outline, one cel-shadow step, one small highlight, flat clean colors, transparent background. Hair stays inside the image with clear space to every edge. No glow or soft shadow.
```

### C2

```text
Edit Image 1 only by adding a brown leather aviator cap. Keep the face, chin and hair fringe exactly as in Image 1. The cap fits over the hair; its cream shearling rim sits one band above the brow so a strip of fringe shows below it. A round ear flap with one gold stud covers the ear. Blue flight goggles in thick gold rings sit on the upper front of the cap: large near lens high on the forehead, small far lens at the right edge. The back of the cap covers the back hair; only a few nape locks show below its edge. Cap stays inside image with space to every edge. Same flat clean chibi style, rounded deep navy #17284b outline, one cel shadow, no texture, no glow or soft shadow, genuine transparent background.
```

### C3

```text
Edit Image 1 only by adding chestnut-brown chibi hair. Keep face, eyes, eyebrows, both ears and chin exactly as Image 1. Cover the entire cranium with hair, hugging skull in even thickness around 7% head height, with short fringe ending at brow and above eyes, and short locks at temples and nape. Both ears remain fully visible. No bald skin, high peaks or forward protrusion. Hair stays inside image with clear space to edges. Same flat clean chibi style, rounded deep navy #17284b outline, one cel shadow, no texture, no glow or soft shadow, genuine transparent background.
```

### C4

```text
Edit Image 1 only by adding a brown leather aviator cap in front view. Keep the face, chin, eyes and chestnut hair fringe exactly as in Image 1. Cap fits over hair; cream shearling rim sits one band above eyebrows so a visible strip of fringe remains below it. Round ear flaps cover both ears, each with one gold stud. Two blue flight goggles in thick gold rings sit above the rim, symmetric front view. Back of cap covers back hair, with only a few short nape locks visible below. Rounded deep navy #17284b outlines, flat clean colors, one cel-shadow, transparent background, no glow or soft shadow. Cap stays inside image with clear space to each edge.
```


## D1 · Thân chính diện, cổng A (2026-12-04)

ImageGen tích hợp, `transparent_background=true`; ảnh edit duy nhất `B2-khung-than.png`. Giữ nguyên kích thước công cụ trả về. Bản nháp `nhap/D1-lan-1.png`: thân rộng hơn tỷ lệ yêu cầu. Bản lần 2 `D1-than-chinh-dien.png`: cần Claude căn theo đầu và đo tỉ lệ; chưa xác nhận đầu giữ chính xác.

### Lần 1

```text
Use case: precise-object-edit. Edit Image 1 only by adding a standing front-view male aviator body under the head. Keep the head, face, eyes, ears, outline and chin exactly as in Image 1. Chibi proportions with NO neck: a cream shearling collar sits right under the chin and the chin overlaps its top edge. The body is small: from the collar to the boot soles about 0.8 of the head height, and at most 0.7 of the head width including the arms and ears. Short chubby legs about one third of body height, big round brown boots, both soles on one ground line. Arms hang relaxed slightly away from the torso, round fists. Teal (#168a9b) flight jacket with one darker shadow step (#126176), cream (#ffedbf) collar and cuffs, brown straps with gold buckles, a small gold wing badge, belt, teal trousers with light cuffs. Same deep navy (#17284b) rounded outline, one cel-shadow step, flat clean colors, transparent background, clear space to every edge. No weapon, gun strap, glow, texture, gradient or shadow.
```

### Lần 2

```text
Edit this image by adding ONLY a very small front-facing body underneath the existing head. Preserve the original head completely: identical eyes, brows, ears, face, smile, head contour, chin and colors. Do not redraw or change the head. No neck; cream shearling collar tucked behind the chin. Strict body size: collar to soles 80% of original head height; total width including both hands at most 70% of original head width including ears. Short round legs, big brown boots, same sole height, arms down with round fists. Teal #168a9b aviator jacket, darker #126176 shadow, cream #ffedbf collar and cuffs, brown straps and gold buckles, gold wing badge, belt, teal trousers and light cuffs. Rounded deep navy #17284b outline, flat clean fills and one crisp shadow step. Genuine transparent background, generous margins. No weapon, gun strap, hair, hat, glow, texture or cast shadow.
```

### D1 › Lần 3 · sinh lại theo brief

ImageGen tích hợp, nền trong suốt; Image 1 `B2-khung-than.png`, Image 2 `nhap/D1-lan-2.png`. Đã sinh 3 lần, cùng prompt dưới đây. Ước lượng theo ảnh gốc, cần đo chính xác sau khi căn:

- `nhap/D1-lan-3.png`: cao khoảng 0,84, rộng khoảng 0,67; loại vì cao quá 0,80.
- `nhap/D1-lan-4.png`: cao khoảng 0,82, rộng khoảng 0,67; loại vì cao quá 0,80.
- `nhap/D1-lan-5.png`: cao khoảng 0,90, rộng khoảng 0,67; loại vì cao quá 0,80.

Không có bản đạt để ghi đè D1.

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

### D1 › Chốt

Người dùng chọn lần 2 (`nhap/D1-lan-2.png`), không dùng lần 3–5.
