# Brief NV0b: Set gốc nhân vật, bộ đồ nền (SD-11 · MB-22)

NV0 đã nộp ở `out/nv0/`. Người dùng chốt (2026-12-17):

| Quyết định | Giá trị |
| --- | --- |
| Mặt | **Mức B** (mắt cao khoảng 0,25H, cằm thon, mặt thiếu niên) cho **cả game**: avatar, chân dung HUD, Sảnh, Túi, trong trận |
| Thân chính diện (avatar) | **Khung xương S2**: cằm tới đế 1,25H, cổ lộ 0,10H, vai 0,95H. Bỏ ma-nơ-canh D1.3 |
| Thân trong trận | **Giữ tỉ lệ, dáng và rig hiện tại** (khung đầu nhìn ngang, 3 dáng đất, thân cầm, quỳ MB-21). Chỉ đổi mặt, nét, tô |
| **Bộ đồ của Set** | **Bộ đồ nền**, không phải Phi công. Nam: áo phông hoặc áo ba lỗ, quần short. Nữ: áo phông, váy ngắn |
| Vai trò bộ đồ nền | Là ngoại hình **khi không trang bị gì**. Trang bị (áo, tóc, mũ, kính…) vẫn gắn lớp art lên trên như cơ chế hiện tại |
| Mốc mặt | Chân dung `out/nv0/chan-dung-nam-B.png`, `chan-dung-nu-B.png`: **chỉ lấy mặt, tóc, nét, tô**. Bỏ mũ, kính bay, áo Phi công |

NV0b dựng **Set gốc**: bộ tranh chuẩn của nhân vật nam và nữ mặc đồ nền, đủ mọi góc và trạng thái game dùng. Mọi chặng
sau (NV1 đầu, NV2 thân, NV3 tóc mũ kính, trang phục mới, vẽ lại Phi công) vẽ chồng và đối chiếu theo Set này.

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè tệp NV0 và tệp
trong `nv0b/khung/`. Kết quả ghi vào `captures/2026-12-17/chibi-v2/out/nv0b/`.

**Chỉ có cổng A.** Cắt lớp, căn khung thật và bản nháp ingame thuộc NV1–NV4 (cổng B). Trình xong thì **dừng chờ duyệt**.

## 1. Đọc trước

- `captures/2026-12-17/chibi-v2/NV0-BRIEF.md` mục 2 và 5 (khối phong cách, nhân vật). **Bỏ khối Outfit của Phi công**
- `captures/2026-12-17/chibi-v2/out/nv0/GHI-CHU-CONG-A.md`, `style-lock-nhan-vat-v2.md`, `PROMPTS.md`
- `docs/design/chibi-v2.md` mục "Khung xương chính diện (NV0b)"
- `captures/2026-12-17/chibi-v2/nv0b/khung/khung-xuong-S2-guide.png`, `khung-xuong-S2.png`, `so-do.json` (mục `S2`)
- `docs/design/body-size-chuan.md` mục "Hợp đồng tọa độ sprite tóc model B" và "Avatar co giãn, trong trận cố định"
- Ảnh trong checkout chính:
  - `art/equipment/body/chuan/fit/head_side.png` (1479 × 1464): khung đầu nhìn ngang
  - `art/equipment/body/chuan/fit/body_ground_0.png`, `_1`, `_2`, `body_hold.png`: ma-nơ-canh thân trận (hình bóng phải giữ)
  - `art/equipment/outfit_male_pilot_battle.png`: bố cục 4 dáng trận
  - `art/equipment/body/chuan/face_side_{blink,cry,sad}.png`: các trạng thái mặt game đang dùng
  - `art/equipment/body/chuan/glasses_round_side.png`, `glasses_lam_side.png`, `hat_side.png`, `layers.json`

## 2. Bộ đồ nền

Đơn giản, sạch, ít chi tiết để trang bị nổi bật khi mặc lên. Giữ một dấu nhận diện Skyline nhỏ (huy hiệu cánh vàng).
Kín đáo: nhân vật là thiếu niên.

| | Nam | Nữ |
| --- | --- | --- |
| Áo | **Hai phương án để người dùng chọn**: (a) áo phông cổ tròn tay ngắn, (b) áo ba lỗ. Màu kem trắng, viền cổ và gấu tay mòng két, huy hiệu cánh vàng nhỏ trên ngực trái | Áo phông cổ tròn tay ngắn, kem trắng, viền cổ và gấu tay san hô, huy hiệu cánh vàng nhỏ |
| Dưới | Quần short ngang gối, xanh mòng két đậm, đai lưng nâu có khóa vàng nhỏ | **Váy ngắn xếp ly** ngang giữa đùi, xanh mòng két, **có quần short bó bên trong** cùng màu (váy-quần), để dáng bò và nằm trong trận không lộ |
| Chân | Giày thể thao trơn, đế kem, thân mòng két | Như nam, dây giày san hô |
| Tóc mặc định | Tóc ngắn nâu hạt dẻ như chân dung B nam | Tóc nữ như chân dung B nữ (nâu hạt dẻ ngang vai). Màu tóc còn chờ người dùng chọn |

Trong trận, áo, quần, váy phải nằm trong hình bóng ma-nơ-canh thân trận (lệch tối đa khoảng 2 px trên canvas `fit`).
Váy không xòe ra ngoài hình bóng khi bò và nằm.

## 3. Số đo phải giữ

**Chính diện S2** (canvas 1200 × 1800, nền trong suốt, tâm x 600, H = 580 px):

| Mốc | y |
| --- | ---: |
| Đỉnh sọ (ước dưới tóc) | 200 |
| Đường mắt | 548 |
| Cằm | 780 |
| Vai (rộng 551 px) | 838 |
| Đáy quần | 1140 |
| Đế giày | 1505 |

**Đầu nhìn ngang** (khung `fit/head_side.png` 1479 × 1464, quay phải): đỉnh sọ y 366, cằm y 1098 (H = 732), cổ dưới hàm
(700, 1060), **tâm mắt (922, 790)**, tai (605, 862). Mắt B to hơn nhưng giữ tâm.

**Dáng trận**: đúng thứ tự, hình bóng, đường sàn, khoảng cách của `outfit_male_pilot_battle.png` (quỳ chờ, bò A, bò B,
nằm cầm). Đầu trong dáng trận vẽ theo đầu nhìn ngang ở trên.

Lệch mốc cho phép sau khi căn: **≤ 0,03H**. Ảnh sinh lệch khung thì script đưa về theo mốc (co giãn đều, không kéo méo) và
ghi tham số.

## 4. Thành phần Set gốc

Làm cho **cả nam và nữ**. Thứ tự ưu tiên từ trên xuống. Nếu không kịp hết, nộp phần đã xong và ghi rõ phần còn thiếu.

| # | Tệp | Nội dung | Ghi chú |
| --- | --- | --- | --- |
| 1 | `chan-dung-{nam-phong,nam-ba-lo,nu}.png` | Chân dung avatar 1024 × 1024, đầu và vai, mặc đồ nền, không mũ | Vẽ lại từ `chan-dung-*-B.png`: giữ mặt, tóc, nét, tô |
| 2 | `chinh-dien-{nam-phong,nam-ba-lo,nu}.png` | Toàn thân chính diện mặc đồ nền, trên guide S2 | Mặt, cổ, vai giống chân dung |
| 3 | `chinh-dien-tron-{nam,nu}.png` | **Ma-nơ-canh chính diện**: như ảnh 2 nhưng đầu trọc, không tóc | Nền để vẽ tóc, mũ. Phần thân giữ nguyên đồ nền |
| 4 | `dau-ngang-{nam,nu}.png` | Đầu nhìn ngang có tóc mặc định, khung 1479 × 1464 | Đúng mốc mục 3 |
| 5 | `dau-ngang-tron-{nam,nu}.png` | Như 4 nhưng đầu trọc, không tóc | Ma-nơ-canh đầu mới |
| 6 | `bieu-cam-{nam,nu}.png` | Bốn mặt nhìn ngang trên đầu ảnh 5: thường, chớp mắt, khóc (trúng đòn), buồn (thấp máu) | Chỉ đổi mắt, mày, miệng |
| 7 | `dang-tran-{nam-phong,nam-ba-lo,nu}.png` | 4 dáng trận khoảng 2172 × 724, mặc đồ nền, đầu ảnh 4 | Giữ hình bóng thân cũ. **Viền ngoài màu theo vật liệu, không đen**: pixel V < 0,10 dưới 3% (NV0 còn 7,6%) |

### Tờ kiểm (script dựng)

| Tệp | Nội dung |
| --- | --- |
| `chong-khung.png` | Ảnh 2, 3 chồng `khung-xuong-S2.png`. Ảnh 4, 5 chồng `fit/head_side.png`. Ảnh 7 chồng `fit/body_ground_*` và `body_hold` ở vùng thân tương ứng nếu khớp được bố cục, nếu không thì ghi rõ. Alpha 50%, vẽ mốc, ghi Δ theo px và H |
| `thu-kinh.png` | Kính tròn, kính lam đặt trên ảnh 5 theo `layers.json`. Phóng to. Ghi kính có phải vẽ lại không (dự kiến vẽ lại ở NV3) |
| `thu-mu-phi-cong.png` | Mũ Phi công hiện tại (`hat_side.png` theo `layers.json`) đặt lên ảnh 4 và 5, để thấy trang bị cũ đè lên đầu mới ra sao. Chỉ để tham khảo, không sửa mũ |
| `khung-avatar.png` | Ảnh 1 trong khung avatar `captures/2026-12-17/art-gunny-mobi/out/c0c/hud-dai-V25c.png` ở 152 px và 76 px |
| `ghep-nhan-vat-*`, `ghep-tui-*`, `ghep-phong-*` | Ghép chính diện vào **màn đang dùng** bằng `nv0b/ghep-man-moi.py` (thẻ Nhân vật `screenshots/sd-15/pha-d/01-nhan-vat-960.png`, Túi `03-tui-trang-phuc-960.png`, ghế Phòng `screenshots/sd-02/pha-6-dock-chung/dock-focus-phong-640.png`). **Không dùng** ảnh D1 `screenshots/sd-11/than-chinh-dien/02-sanh-d1-960.png`, `04-tui-trang-bi-d1-960.png`: hai màn đó đã bị thay (sửa 2026-12-17) |
| `ghep-tran-960.png`, `ghep-tran-640.png` | Dáng quỳ chờ mới (nam ghế trái, nữ ghế phải) vào `screenshots/sd-02/phong-va-tran/02-tran-cau-vong-960.png`, cùng chiều cao nhân vật cũ |
| `set-goc.png` | **Tờ chuẩn 1920 × 1080**: chân dung, chính diện, ma-nơ-canh chính diện, đầu ngang (tóc, trọc), bốn biểu cảm, bốn dáng trận, bảng màu (hex da, bóng da, má, tóc, tròng, áo, quần, váy, giày, nét từng vật liệu). Nam và nữ. Nam để áo phông và ba lỗ cạnh nhau |
| `set-goc-nu.png` | Nếu một tờ quá chật, tách tờ nữ riêng cùng bố cục |

### Văn bản

| Tệp | Nội dung |
| --- | --- |
| `style-lock-nhan-vat-v2.md` | Bản khóa phong cách **chốt theo mức B**, sửa từ bản NV0. Một khối prompt tiếng Anh, kèm số đo thật: màu nét theo vật liệu, tỉ lệ dày viền ngoài/nét trong, chiều cao mắt theo H, điểm sáng, số tầng bóng, hex da, bóng da, má, tóc, tròng, bảng màu đồ nền. Ghi chỗ khớp với `style-lock-v25c.md` của Sảnh |
| `so-do-set.json` | Mốc đo được trên từng ảnh 2–7 (sọ, mắt, cằm, cổ, vai, đáy quần, đế, tai) |
| `dung-to.py` | Script căn, đo, ghép, dựng tờ. Chạy lại được |
| `PROMPTS.md` | Toàn bộ prompt, kể cả lần sửa, ảnh đính kèm từng lần |
| `GHI-CHU-CONG-A.md` | Kết quả, bảng lệch mốc, phần chưa đạt, điểm cần chọn |

Chữ, nhãn, mốc, số do script vẽ. Ảnh nguồn sinh đủ lớn, không phóng ảnh nhỏ.

Trình xong thì **dừng** và liệt kê:

1. Bảng lệch mốc của ảnh 2–7.
2. Tỉ lệ pixel gần đen của từng dáng trận.
3. Váy nữ có nằm trong hình bóng thân trận ở cả bốn dáng không.
4. Kính và mũ Phi công hiện tại đè lên đầu mới ra sao.
5. Chỗ nên chỉnh trên khung xương S2 (vai, cổ, chân) để Claude sửa số đo trước NV1.
6. Điểm người dùng cần chọn: áo phông hay ba lỗ cho nam, màu tóc nữ, tròng, má, màu đồ nền.

## 5. Ràng buộc

- Không chép nhân vật, khuôn mặt, kiểu tóc đặc trưng, trang phục hay tranh của Gunny Mobi hay game khác. Không đưa ảnh
  `tham-chieu/sd-02/*` vào ImageGen. Chỉ đính kèm ảnh Skyline.
- Mọi ảnh trong Set phải nhận ra là cùng một người với chân dung B.
- Đồ nền kín đáo, hợp lứa tuổi thiếu niên: không bó sát gợi dáng, không hở bụng.
- Không commit. Không sửa tệp ngoài `captures/2026-12-17/chibi-v2/out/nv0b/`.

## 6. Prompt mẫu

Dán **khối phong cách** và **nhân vật** từ NV0-BRIEF mục 5. `<EYES>` luôn dùng **dòng mức B**. **Không dùng khối Outfit
Phi công**, thay bằng khối đồ nền dưới đây. Thêm dòng chung vào mọi prompt:

```text
Image <n> is our own approved portrait of this character: match its face shape, slim chin, eye size and shape,
eyebrows, hair locks, colours, line colours and soft shading exactly. Same person, same style. Ignore the aviator
cap, goggles and flight jacket in that image: this character now wears the default outfit below and no headwear.
```

**Khối đồ nền:**

```text
Male default outfit, tee variant: plain cream-white crew-neck short-sleeve T-shirt with teal collar and sleeve trims,
a small gold wing badge on the left chest, knee-length dark teal shorts with a brown belt and small gold buckle,
plain teal sneakers with cream soles. Clean and simple, few details.
```

```text
Male default outfit, tank variant: same as the tee variant but a cream-white tank top with teal trims instead of the T-shirt.
```

```text
Female default outfit: plain cream-white crew-neck short-sleeve T-shirt with coral collar and sleeve trims, a small
gold wing badge on the left chest, teal pleated skirt reaching mid-thigh with matching fitted shorts underneath,
plain teal sneakers with cream soles and coral laces. Modest, age-appropriate, clean and simple, few details.
```

### P1 · Chân dung

Đính kèm: `chan-dung-<giới>-B.png`.

```text
Use case: character portrait for a round avatar frame, 1024x1024, true transparent background.
Head and shoulders only, three-quarter view facing right, looking slightly toward the viewer, friendly confident smile,
no headwear, default hair visible. Same framing as image 1.
<WHO>
<Default outfit block>
<Style block with EYES = B>
```

### P2 · Chính diện S2

Đính kèm: `khung-xuong-S2-guide.png`, chân dung P1 đã có.

```text
Use case: full-body front view character for an inventory and lobby screen, canvas 1200x1800, true transparent background.
Image 1 is the skeleton guide: a grey mannequin with coloured landmark lines (skull top, eye line, chin, shoulders,
crotch, shoe soles). Match its proportions exactly: head size and position, visible neck, shoulder width, torso
length, leg length and the sole line. Draw the character over it and never show the mannequin, lines or labels.
Image 2 is our own approved portrait (see the common line).
Standing front view, arms relaxed slightly away from the body, feet apart, facing the viewer, friendly confident smile.
<WHO>
<Default outfit block>
<Style block with EYES = B>
```

### P3 · Ma-nơ-canh chính diện

Đính kèm: ảnh P2 đã có.

```text
Use case: front mannequin for a paper-doll hair and hat system, canvas 1200x1800, true transparent background.
Same character, outfit, pose, proportions and position as image 1, but bald head with no hair at all. Keep the face,
ears, neck, outfit and every landmark of image 1 exactly; only the hair is removed and the bald scalp is painted in
the same skin tone and shading.
<Style block with EYES = B>
```

### P4–P6 · Đầu nhìn ngang và biểu cảm

Đính kèm: `art/equipment/body/chuan/fit/head_side.png`, chân dung P1 đã có.

```text
Use case: side-view head for a paper-doll rig, canvas 1479x1464, true transparent background, three-quarter side view
facing right. Image 1 is the head mannequin: keep its skull top, chin, jaw, neck point, ear position and eye centre
exactly; draw over it and never show the mannequin. No headwear. <VARIANT>
<WHO>
<Style block with EYES = B>
```

`<VARIANT>`: tóc mặc định (P4) · đầu trọc, không tóc (P5) · đầu trọc như P5, bốn ô riêng: mặt thường, chớp mắt, khóc với
nước mắt to, buồn (P6, mỗi mặt một lần sinh, căn chung khung).

### P7 · Dáng trận

Đính kèm: `art/equipment/outfit_male_pilot_battle.png`, ảnh P4 đã có, chân dung P1 đã có.

```text
Use case: in-game side-view pose sheet, about 2172x724, true transparent background, four separate poses in one row.
Image 1 is the exact pose and layout reference: keep each body silhouette, limb position, ground line and spacing,
left to right: kneeling idle, crawl A, crawl B, prone holding pose with fists forward. Replace its flight suit with the
default outfit below, staying inside the same body silhouette; the skirt stays close to the body and never flares out.
Image 2 is the approved side head: use that head, face and hair on every pose, no headwear. Outer outline in dark
material-tinted colours (dark brown on skin and hair, dark teal on cloth), never black, about twice the interior line
weight, fading on sunlit upper-left edges. The character is small in battle: keep the silhouette clean and readable
at 60 px tall.
<WHO>
<Default outfit block>
<Style block with EYES = B>
```
