# Brief NV0b vòng 2: sửa Set gốc theo khung S2b (SD-11 · MB-22)

Vòng 1 ở `out/nv0b/` đã rà. Vòng này **chỉ làm lại phần chưa đạt**. Phần đã duyệt giữ nguyên, không vẽ lại.

| Người dùng chốt (2026-12-17) | Giá trị |
| --- | --- |
| Mắt chính diện | **Theo mặt B: 0,70H** tính từ đỉnh sọ (vòng 1 brief ghi 0,60H, mọi mẫu vẽ ra 0,69–0,71H) |
| Áo nam | **Áo phông**. Bỏ áo ba lỗ khỏi Set |
| Màu | **Giữ** bảng màu vòng 1: da, má, tóc nâu hạt dẻ cả nam và nữ, tròng hổ phách nam, mòng két nữ, đồ nền kem, mòng két, san hô, huy hiệu vàng |
| Khung chính diện | **S2b thay S2.** S2 vòng 1 sai phần thân trên: vai là đường ngang phẳng rộng 0,95H, thân hình hộp, cổ bị che, tay là thanh thẳng cắm vào góc vai. Chính diện vòng 1 vẽ theo nên vai vuông và cứng, tay như ống |

Đợt này **chưa tích hợp**: không sửa `art/`, `ui/`, `battle/`, `equipment/`, `docs/`. Không xóa hay ghi đè tệp trong
`out/nv0/`, `out/nv0b/`, `nv0b/khung/`, `nv0b/khung-v2/`. Kết quả ghi vào **`captures/2026-12-17/chibi-v2/out/nv0b-v2/`**.

**Chỉ có cổng A.** Trình xong thì **dừng chờ duyệt**.

## 1. Giữ từ vòng 1 (đã đạt, không vẽ lại)

| Tệp `out/nv0b/` | Dùng làm |
| --- | --- |
| `chan-dung-nam-phong.png`, `chan-dung-nu.png` | Mốc mặt, tóc, nét, tô cho mọi ảnh vòng 2. Chép sang `out/nv0b-v2/` |
| `dau-ngang-tron-nam.png`, `dau-ngang-tron-nu.png` | Đầu ngang trọc đã khớp khung (lệch ≤ 12 px). Chỉ sửa điểm cổ, xem mục 3 |
| `bieu-cam-nu.png` (thường, chớp, khóc, buồn), `bieu-cam-nam.png` (thường, chớp) | Giữ, chỉ căn lại nếu sửa cổ làm dịch đầu |
| `style-lock-nhan-vat-v2.md` | Sửa: mắt chính diện 0,70H, bỏ biến thể ba lỗ, thêm mô tả thân S2b |
| Bảng màu trong `set-goc.png` | Giữ nguyên hex |

## 2. Đọc trước

- `out/nv0b/GHI-CHU-CONG-A.md`: bảng lệch vòng 1
- `nv0b/dung-khung-xuong-v2.py`, `nv0b/khung-v2/khung-xuong-S2b-{nam,nu}.png`, `-guide.png`, `so-do-S2b.json`,
  `so-sanh-S2-S2b.png`
- `NV0b-BRIEF.md` mục 3 (đầu ngang, dáng trận), 5 (ràng buộc), 6 (khối đồ nền, dòng chung, P4–P7)
- Ảnh trong checkout chính: `art/equipment/body/chuan/fit/head_side.png`, `fit/body_ground_0..2.png`, `fit/body_hold.png`,
  `art/equipment/outfit_male_pilot_battle.png`

## 3. Số đo phải giữ

**Chính diện S2b** (canvas 1200 × 1800, nền trong suốt, tâm x 600, H = 580 px). Mốc dọc chung cho nam và nữ:

| Mốc | y |
| --- | ---: |
| Đỉnh sọ (đầu trọc, hoặc ước dưới tóc) | 200 |
| **Đường mắt (0,70H)** | 606 |
| Cằm | 780 |
| Đáy cổ (cổ lộ khoảng 35 px) | 815 |
| Đầu vai (mỏm vai, điểm cuối dốc cơ thang) | 855 |
| Khuỷu tay, eo | khoảng 1018 / 1035 |
| Cổ tay | 1111 |
| Đáy quần | 1140 |
| Đế giày | 1505 |

Bề ngang (px):

| | Nam | Nữ |
| --- | ---: | ---: |
| Cổ | 110 | 99 |
| Vai ngoài (mép cơ delta) | 441 | 389 |
| Giữa hai mỏm vai | 348 | 307 |
| Ngực | 319 | 284 |
| Eo | 290 | 249 |
| Hông | 307 | 302 |

**Dáng vai và tay** (lý do làm lại vòng này):

- Từ cổ xuống mỏm vai là **đường dốc cong** (cơ thang), không có đoạn vai nằm ngang. Đầu vai **tròn**.
- Cổ lộ giữa cằm và cổ áo, không để cổ áo chạm cằm.
- Tay có **hai đốt**: khuỷu ngang eo. Cánh tay buông tự nhiên, hơi xòe khỏi thân, khuỷu hơi cong. Cổ tay thon hơn
  cánh tay. Bàn tay thả lỏng, có ngón cái, lòng tay hướng vào đùi. Không vẽ tay thành ống đều, không có mỏm vai vuông.
- Tay áo phông ôm theo vai dốc. Đường may vai nằm trên dốc, gấu tay ở khoảng giữa cánh tay trên.
- Thân thon nhẹ từ ngực xuống eo, không phải khối hộp. Nữ eo hẹp hơn, hông bằng nam. Dáng thiếu niên, kín đáo.
- Ma-nơ-canh là **khung đo**, không phải nét mẫu. Vẽ mềm theo phong cách B trên khung, mốc đúng là được.

**Đầu nhìn ngang**: giữ khung vòng 1 (1479 × 1464, sọ y 366, cằm y 1098, **cổ dưới hàm (700, 1060)**, mắt (922, 790),
tai (605, 862)). Vòng 1 lệch cổ x +54 đến +80 px ở mọi đầu: điểm nối cổ phải về (700, 1060).

**Dáng trận**: như vòng 1 (thứ tự, đường sàn, hình bóng `outfit_male_pilot_battle.png`).

Lệch mốc cho phép sau khi căn: **≤ 0,03H** (17 px ở chính diện, 22 px ở đầu ngang). Căn bằng co giãn đều và tịnh tiến,
không kéo méo. Đo vai ở mốc giải phẫu (mỏm vai, mép delta), không đo ở mép tay áo hay tóc.

## 4. Làm lại

| # | Tệp `out/nv0b-v2/` | Nội dung | Lỗi vòng 1 phải sửa |
| --- | --- | --- | --- |
| R1 | `chinh-dien-nam.png`, `chinh-dien-nu.png` | Toàn thân chính diện mặc đồ nền (nam áo phông) trên guide S2b giới tương ứng | Đế cao hơn mốc 71–91 px, vai hẹp hơn 70–113 px, đáy quần thấp hơn 59–77 px, vai vuông cứng, tay ống |
| R2 | `chinh-dien-tron-nam.png`, `chinh-dien-tron-nu.png` | Ảnh R1 bỏ tóc, đầu trọc **đủ vòm sọ tới y 200** | Sọ thấp hơn 102–105 px. Nữ dùng nhầm thân cũ (đế lệch +198 px) |
| R3 | `dau-ngang-nam.png`, `dau-ngang-nu.png` | Đầu ngang có tóc: **lấy đúng đầu trọc vòng 1 (đã đạt) rồi vẽ thêm tóc**, không sinh lại cả đầu | Cằm lệch −90 / −49 px, cổ lệch +61 / +80 px |
| R3b | `dau-ngang-tron-{nam,nu}.png` | Đầu trọc vòng 1, chỉ sửa điểm nối cổ về (700, 1060) | Cổ x +54 / +62 px |
| R4 | `bieu-cam-nam.png` | Đủ bốn ô: thường, chớp (giữ vòng 1), **khóc, buồn** (mới) trên đầu trọc R3b | Thiếu khóc, buồn (ImageGen 429) |
| R5 | `dang-tran-nam.png`, `dang-tran-nu.png` | Bốn dáng trận mặc đồ nền, **dùng chung một đầu R3** (co giãn theo rig) cho cả bốn ô | Đầu mỗi ô vẽ lại một kiểu. Váy tràn: bò A 1.226 px, nằm cầm 214 px |

Váy ở R5: ở bò A và nằm cầm, vẽ **váy rủ theo đùi và mông**, ly váy khép, không phồng lên vùng hông. Mọi pixel váy phải nằm
trong alpha atlas Phi công nở 2 px. Đếm lại bằng script như vòng 1, ghi theo từng dáng.

Pixel gần đen (V < 0,10) dưới 3% ở mỗi dáng như vòng 1.

### Tờ kiểm (script dựng)

| Tệp | Nội dung |
| --- | --- |
| `chong-khung.png` | R1, R2 chồng `khung-xuong-S2b-<giới>.png`; R3, R3b chồng `fit/head_side.png`. Alpha 50%, vẽ mốc, ghi Δ px và H. **Thêm Δ của mỏm vai (x, y), mép delta, khuỷu, cổ tay** |
| `so-vai.png` | Phóng to vùng cằm tới eo của R1 nam và nữ cạnh chính diện vòng 1, để thấy vai dốc, cổ lộ, khuỷu |
| `chong-khung-tran.png` | R5 chồng atlas Phi công như vòng 1, tô đỏ pixel váy vượt biên |
| `ghep-nhan-vat-*`, `ghep-tui-*`, `ghep-phong-*` | Ghép chính diện vào **màn đang dùng** bằng `nv0b/ghep-man-moi.py` (thẻ Nhân vật `screenshots/sd-15/pha-d/01-nhan-vat-960.png`, Túi `03-tui-trang-phuc-960.png`, ghế Phòng `screenshots/sd-02/pha-6-dock-chung/dock-focus-phong-640.png`). **Không dùng** ảnh D1 `screenshots/sd-11/than-chinh-dien/02-sanh-d1-960.png`, `04-tui-trang-bi-d1-960.png`: hai màn đó đã bị thay |
| `ghep-tran-960.png`, `ghep-tran-640.png` | Như vòng 1, dùng R5 |
| `set-goc.png` | Tờ chuẩn 1920 × 1080, **nam và nữ trên cùng một tờ** (đã bỏ ba lỗ nên đủ chỗ): chân dung, chính diện, chính diện trọc, đầu ngang tóc và trọc, bốn biểu cảm, bốn dáng trận, bảng màu |

### Văn bản

`style-lock-nhan-vat-v2.md` (bản sửa), `so-do-set.json`, `dung-to.py`, `PROMPTS.md`, `GHI-CHU-CONG-A.md`, như vòng 1.

Nếu ImageGen trả lỗi giới hạn (429) hay lỗi khác: **dừng ô đó, ghi rõ trong ghi chú**, không thay bằng ảnh ghép tay giả
làm ảnh sinh. Paintover có chủ đích (như R3 vẽ tóc lên đầu cũ) thì được, ghi cách làm vào `PROMPTS.md`.

Trình xong thì **dừng** và liệt kê:

1. Bảng lệch mốc R1–R3b, gồm mỏm vai, mép delta, khuỷu, cổ tay.
2. Pixel gần đen và pixel váy vượt biên của từng dáng R5.
3. Chỗ khung S2b còn gây khó khi vẽ (nếu có), để Claude sửa số đo trước NV1.
4. Ô nào chưa làm được và lý do.

## 5. Ràng buộc

Như `NV0b-BRIEF.md` mục 5: không chép Gunny Mobi hay game khác, không đưa ảnh `tham-chieu/` vào ImageGen, cùng một người
với chân dung B, đồ nền kín đáo hợp lứa tuổi, không commit, chỉ ghi vào `out/nv0b-v2/`.

## 6. Prompt mẫu

Dùng dòng chung, khối đồ nền (bản áo phông nam, bản nữ) và khối phong cách như `NV0b-BRIEF.md` mục 6. Bỏ khối ba lỗ.
Thêm **khối thân** vào mọi prompt chính diện:

```text
Body build: young teen chibi on a 1 : 1.25 head-to-body front frame. A short visible neck between chin and collar.
Shoulders slope down from the neck in a soft curve to small rounded shoulder caps; no flat horizontal shoulder line,
no square corners. The torso narrows gently from chest to waist, not a box. Arms in two segments with the elbow at
waist height, hanging relaxed and slightly away from the body with a soft elbow bend, tapering to slimmer wrists.
Relaxed hands with a visible thumb, palms facing the thighs. No rigid mannequin arms, no tube arms.
T-shirt sleeves follow the sloped shoulder; the shoulder seam sits on the slope.
```

### R1 · Chính diện

Đính kèm: `nv0b/khung-v2/khung-xuong-S2b-<giới>-guide.png`, `out/nv0b/chan-dung-<giới>.png`.

```text
Use case: full-body front view character for an inventory and lobby screen, canvas 1200x1800, true transparent background.
Image 1 is the skeleton guide: a grey mannequin with coloured landmark lines (skull top, eye line, chin, neck base,
shoulder point, waist and elbow, crotch, shoe soles). Match it exactly: head size and position, eye line, visible neck,
sloped shoulders and their width, elbow and wrist height, torso length, leg length and the sole line. The mannequin is
only a measuring frame: draw soft natural forms in our style over it and never show the mannequin, lines or labels.
Image 2 is our own approved portrait (see the common line).
Standing front view, symmetric relaxed pose, feet slightly apart, facing the viewer, friendly confident smile.
<WHO>
<Body build block>
<Default outfit block>
<Style block with EYES = B>
```

### R2 · Chính diện trọc

Như P3 vòng 1, đính kèm ảnh R1. Thêm: `The bald skull is full and round, reaching the skull-top line of the guide (y 200);
keep the eye line at y 606.` Đính kèm thêm guide S2b làm ảnh 2.

### R3 · Đầu ngang có tóc

Đính kèm: `out/nv0b-v2/dau-ngang-tron-<giới>.png` (R3b), `out/nv0b/chan-dung-<giới>.png`.

```text
Use case: add the default hair to an approved bald side-view head, canvas 1479x1464, true transparent background.
Image 1 is the approved bald head: keep its skull, face, ear, jaw, chin and neck pixels exactly where they are; only
paint hair over the scalp, around the ear and at the nape. Image 2 shows the hair shape, colour and shading to match.
No headwear.
<WHO>
<Style block with EYES = B>
```

### R4 · Khóc, buồn nam

Như P6 vòng 1, đính kèm `out/nv0b-v2/dau-ngang-tron-nam.png` và `out/nv0b/bieu-cam-nu.png` (để khớp cách vẽ nước mắt
và mày buồn). Mỗi mặt một lần sinh, chỉ đổi mắt, mày, miệng.

### R5 · Dáng trận

Như P7 vòng 1, thay ảnh 2 bằng `out/nv0b-v2/dau-ngang-<giới>.png`. Thêm: `Use exactly the same head drawing on all four
poses, only scaled and placed by the rig; do not redraw the face per pose. The skirt drapes along the thighs and hips in
crawl and prone poses, pleats closed, never puffing up above the hip.`

Nếu sinh cả tờ không giữ được đầu giống nhau, sinh thân bốn dáng không đầu rồi script ghép đầu R3 theo điểm cổ của rig.
