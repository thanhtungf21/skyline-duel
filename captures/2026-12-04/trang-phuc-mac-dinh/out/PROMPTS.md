# Prompt thực tế · Bước 0

Công cụ: image_gen; nền trong suốt. Giữ nguyên kích thước ảnh do công cụ trả về.

## Nam

Ảnh 1: `../ref/phi-cong-b-dung.png`.

```text
Edit Image 1 only. Keep the head, face, hair, ears, outline and chin exactly as in Image 1, and keep the same standing front pose, body height, width and boot sole line. Replace ONLY the clothing with a plain default outfit for a chibi boy, simple and humble: a short-sleeved cream (#ffedbf) round-neck T-shirt, loose light teal knee shorts, round blue-grey canvas shoes with a light sole. No neck: the T-shirt collar sits right under the chin. No straps, badge, belt buckle or pockets. Deep navy (#17284b) rounded outline of the same weight, flat fills, one crisp cel-shadow step, no texture or gradient. Genuine transparent background, no glow or cast shadow. No hat, glasses or weapon.
```

## Nữ

Ảnh 1: `../ref/phi-cong-b-dung.png`. Ảnh 2: `nhap/nam-lan-1.png` (lúc tạo ảnh nữ nằm tại `phac/nam.png`).

```text
Draw a chibi girl as the matching pair of Image 2 (the boy), in exactly the same style: same head size and construction as Image 1 (big round eyes with a highlight, blush cheeks, ears, deep navy #17284b rounded outline), same body height and head-to-body ratio, same standing front pose, no neck, boot soles on one ground line. Default hair: brown shoulder-length bob with straight bangs. Plain default outfit: short-sleeved cream (#ffedbf) round-neck T-shirt with slightly puffed sleeves, light teal knee shorts, round blue-grey canvas shoes with a light sole. Flat fills, one crisp cel-shadow step, no texture or gradient. Genuine transparent background, no glow or cast shadow. No hat, glasses or weapon.
```

## Bản chưa đạt

- `nhap/nam-lan-1.png`: công cụ vẽ lại đầu, mặt và tóc, nên không giữ nguyên ảnh gốc như yêu cầu.

## Nữ lần 2 · váy ngủ

Ảnh 1: `nhap/nu-lan-1.png` (trước đó là `phac/nu.png`). Ảnh 2: `nhap/nam-lan-1.png`. Bản nữ lần 1 chuyển vào nháp vì trang phục quá giống bản nam.

```text
Edit Image 1, a young chibi girl character, as the distinct feminine counterpart to the boy in Image 2. Keep her head, face, brown shoulder-length bob with straight bangs, ears, standing front pose, proportions, head size, shoes, and the same flat cel-shaded style. Replace the T-shirt and shorts with a simple modest one-piece knee-length sleep dress: soft cream fabric, rounded neckline under the chin, short slightly puffed sleeves, gently flared A-line skirt, a restrained light teal trim. The dress must read clearly as a single sleep dress, no shorts visible, no elaborate accessories or patterns. Deep navy rounded outline, flat colors, one crisp shadow, transparent background, no cast shadow. No hat, glasses or weapon.
```

## Nữ lần 3 · váy ngủ thời trang

Ảnh 1: `nhap/nu-lan-2.png` (trước đó là `phac/nu.png`). Bản lần 2 chuyển vào nháp vì thiết kế quá đơn giản.

```text
Edit Image 1: keep the girl's head, face, brown bob, ears, proportions, front standing pose and shoes. Redesign only her sleep dress to be noticeably more fashionable and charming while remaining a modest comfortable one-piece nightdress for a child: soft cream, pastel teal and a small dusty rose accent; a rounded Peter Pan collar tucked under her chin, puff sleeves with contrasting cuffs, a small bow at the neckline, gentle A-line skirt with a layered ruffled hem and a few simple stitched details. Make the silhouette and embellishments clear and attractive at small game size, tasteful and cohesive rather than plain; no text, no complex patterns. Maintain the same deep navy rounded outline, flat color and crisp cel-shading, genuine transparent background, no cast shadow, no weapon.
```


## Lượt 2026-12-04 · viền cổ, thân nam và tóc bob

Công cụ: image_gen tích hợp; nền trong suốt; ảnh giữ nguyên kích thước trả về. Ảnh 1 là ảnh sửa, ảnh 2 là ảnh kiểu khi có.

### Viền cổ · ảnh 1: nhap/nam-lan-2.png → phac/nam.png

```text
Edit Image 1 only. Keep the head, face, hair, ears, outline, chin, body, arms, shorts, shoes, pose, size and canvas exactly as in Image 1. Change ONLY the T-shirt neckline: add a light teal ribbed collar band (the same teal as the shorts, with one darker teal shadow step) around the round neck of the cream T-shirt. The band is clearly visible at both sides of the chin where it meets the shoulders, about as thick as the outline is twice. No other trim, badge, print or pocket. Deep navy #17284b rounded outline of the same weight, flat fills, one crisp cel-shadow step, no texture or gradient. Genuine transparent background, no glow or cast shadow.
```

### Đứng · ảnh 1: B2-khung-than.png; ảnh 2: phac/nam.png → nhap/mac-dinh-nam-dung-lan-1.png. Chưa đạt: đầu và khung bị vẽ lại/thay đổi so với B2.

```text
Edit Image 1 only. Keep the head, face, ears, outline, chin, canvas size and every position exactly as in Image 1. Draw ONLY the clothed body under the head, in the outfit of Image 2: Plain default outfit for a chibi boy: short-sleeved cream (#ffedbf) round-neck T-shirt with a light teal ribbed collar band, loose light teal knee shorts, round navy-blue canvas sneakers with white laces and a light sole. No straps, badge, belt buckle, pockets, fur or cuffs. Standing front pose, arms relaxed at the sides with round fists, no neck: the collar sits right under the chin. The shoe soles rest on one flat line at y 1787; body width including arms is at most 0.7 head width. Same flat clean chibi style, rounded deep navy #17284b outline of the same weight, flat fills, one crisp cel-shadow step, no texture or gradient, no text, genuine transparent background, no glow or soft shadow.
```

### Nằm/bò · ảnh 1: A1-than-dat.png; ảnh 2: phac/nam.png → a/mac-dinh-nam-nam-bo.png

```text
Edit Image 1 only. Keep all three poses, frame positions, body size, neck position, ground line and canvas size exactly as in Image 1. Replace ONLY the clothing with the outfit of Image 2: Plain default outfit for a chibi boy: short-sleeved cream (#ffedbf) round-neck T-shirt with a light teal ribbed collar band, loose light teal knee shorts, round navy-blue canvas sneakers with white laces and a light sole. No straps, badge, belt buckle, pockets, fur or cuffs. The short skin neck stays; the teal collar band replaces the fur collar. Remove all fur, patches, buttons, boots and straps of the old suit. Neck top y 271, shoe soles y 519. Same flat clean chibi style, rounded deep navy #17284b outline of the same weight, flat fills, one crisp cel-shadow step, no texture or gradient, no text, genuine transparent background, no glow or soft shadow.
```

### Cầm · ảnh 1: A2-than-cam.png; ảnh 2: phac/nam.png → a/mac-dinh-nam-cam.png

```text
Edit Image 1 only. Keep all three separate pieces, their positions, body size, neck position, ground line and canvas size exactly as in Image 1. Replace ONLY the clothing with the outfit of Image 2: Plain default outfit for a chibi boy: short-sleeved cream (#ffedbf) round-neck T-shirt with a light teal ribbed collar band, loose light teal knee shorts, round navy-blue canvas sneakers with white laces and a light sole. No straps, badge, belt buckle, pockets, fur or cuffs. The short skin neck stays; the teal collar band replaces the fur collar. Remove all fur, patches, buttons, boots and straps of the old suit. Neck top (681, 203), shoe soles y 520. Upper arm piece: short cream sleeve to mid upper arm, bare skin down to the elbow. Forearm piece: bare skin and the same small clenched fist. Same flat clean chibi style, rounded deep navy #17284b outline of the same weight, flat fills, one crisp cel-shadow step, no texture or gradient, no text, genuine transparent background, no glow or soft shadow.
```

### Bob ngang · ảnh 1: B1-dau-ngang.png; ảnh 2: phac/nu.png → nhap/toc-bob-ngang-lan-1.png. Chưa đạt: tóc phủ một phần viền tai, mặt/đầu có dấu hiệu vẽ lại.

```text
Edit Image 1 only by adding hair. Keep the head shape, face, eye, ear, outline and chin exactly as in Image 1. Add the girl's hairstyle from Image 2 seen from the side: a chestnut-brown chin-length bob with straight blunt bangs ending just above the brow. The hair covers the entire cranium from forehead to nape with even thickness and falls straight down at the back to the chin line; the back of the head is fully covered, no bald skin. The ear stays fully visible, the hair passes behind it. No ribbons or clips. Hair stays inside the image with clear space to every edge. Same flat clean chibi style, rounded deep navy #17284b outline, one cel-shadow step, one small highlight, no texture, no glow or soft shadow, genuine transparent background.
```

### Bob thẳng · ảnh 1: B2-dau-chinh-dien.png; ảnh 2: phac/nu.png → dau-nu/toc-bob-thang.png

```text
Edit Image 1 only by adding hair. Keep the face, eyes, eyebrows, both ears, outline and chin exactly as in Image 1. Add the girl's hairstyle from Image 2: a chestnut-brown chin-length bob with straight blunt bangs ending just above the eyebrows. The hair covers the whole cranium, hugging the skull with even thickness, and falls straight down at both sides to the jaw line, just outside the cheeks; it ends level with the chin. Both ears stay fully visible beside the hair, not covered. No bald skin, high peaks, ribbons or clips. Hair stays inside the image with clear space to every edge. Same flat clean chibi style, rounded deep navy #17284b outline, one cel-shadow step, one small highlight, no texture, no glow or soft shadow, genuine transparent background.
```

Các tờ chưa căn/đo; cần đối chiếu mốc và mặt gốc. Dừng trước tách sprite, fit_check và Godot theo brief.


### nhap/toc-bob-ngang-lan-2.png

Chưa đạt: Tóc vẫn đè lên cạnh tai, đầu và mắt bị vẽ lại.

```text
Edit Image 1 by adding only the hairstyle of Image 2: chestnut bob to chin with straight bangs, side view facing right. Preserve every pixel of the original face and the entire ear including its complete outline: the hair must pass behind the ear, do not overlap or redraw any part of the ear. Preserve eye, eyebrow, nose, cheeks, mouth, chin and all their original positions and shapes. Cover the bald crown and nape with hair, no accessories. Keep composition and margins. Flat chibi, navy #17284b outline, one cel shadow, transparent background, no glow.
```

### nhap/mac-dinh-nam-dung-lan-2.png

Chưa đạt: Đầu và khung bị vẽ lại, chưa giữ nguyên mẫu B2.

```text
Edit Image 1 only by adding the body from Image 2 beneath the head. Preserve the original B2 head, face, ears, chin, outline, size, location and canvas exactly, without redrawing or altering any of the head. Standing pose, no neck; cream short-sleeved round-neck T-shirt with teal collar directly below chin, loose teal knee shorts and navy sneakers with white laces and pale soles, arms relaxed with round fists. Body including arms no wider than 70 percent of head; shoe soles y 1787. No badges or pockets. Flat chibi, navy #17284b outline, one cel shadow, transparent background, no glow.
```
