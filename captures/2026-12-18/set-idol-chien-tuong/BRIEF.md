# Brief: concept avatar Set Idol Sân Khấu và Set Cầu Thủ (SD-11)

Thiết kế: [docs/design/set-idol-va-cau-thu.md](../../../docs/design/set-idol-va-cau-thu.md). Hai Set mới thay Set Phi công.

| Set | Trạng thái |
| --- | --- |
| Idol Sân Khấu · `set_stage_idol` | **Đã qua cổng A** (2026-12-18, phương án 1 · cầm micro). Tờ `ghep-nam.png` là thừa, bỏ qua |
| Cầu Thủ · `set_soccer_striker` | **Làm cổng A** theo brief này |
| Chiến Tướng · `set_war_general` | Gác lại (2026-12-18). Concept vòng 1 giữ ở `out/set_war_general/` để tham khảo, không làm tiếp |

**Chỉ avatar.** Không vẽ bản trận. Hình trận làm ở đợt 2, sau khi MB-23 chốt skeleton trận.

**Chỉ cổng A.** Không sửa `art/`, `equipment/`, `ui/`, `battle/`, `tests/`, `docs/`. Kết quả ghi vào `captures/2026-12-18/set-idol-chien-tuong/out/<item_id>/concept/`. Trình xong thì **dừng**, chờ người dùng duyệt.

## 0. Cơ chế loại món: Set

Chép từ `docs/skills/skyline-equipment-art/co-che-loai-mon.md`:

- **Set là một nhân vật trọn vẹn vẽ riêng**: đầu, mặt, mắt, tóc, trang phục, đạo cụ, dáng. Không tháo lẻ được.
- **Không theo khung mẫu.** Đầu và thân **không cần giữ bố cục đứng** của NV0e V3: đầu được dời, nghiêng, xoay theo dáng; tay chân tạo dáng tự do (nhảy, sút, xoay người). Không ghép lên đầu, mặt NV0e.
- Chỉ giữ ba điều để Set đứng cạnh nhân vật khác trong Túi, Phòng, Cửa hàng:
  1. Canvas **1200 × 1800**, nền trong suốt, toàn bộ hình nằm trong x 20–1180, y 20–1580.
  2. Điểm chạm đất thấp nhất ở **y1560**.
  3. **Cỡ đầu bằng bộ mặc định ±10%** (sọ rộng khoảng 416 px, sọ tới cằm khoảng 500 px), để mọi nhân vật cùng tỉ lệ.
- **Không đổi theo giới người chơi.** Chỉ trình đúng giới của Set, không ghép lên khung giới kia.
- **Trong trận:** bộ sprite riêng, làm sau theo concept đã duyệt. Đạo cụ (micro, bóng) chỉ ở avatar.

Set vẽ **một lớp trọn** `set.png`. Không cần tách lớp đầu sau, áo, đầu trước như Áo hay Tóc.

## 1. Đọc trước

- `docs/skills/skyline-equipment-art/co-che-loai-mon.md`: bảng cơ chế, dòng Set.
- `docs/design/chibi-v2-quy-chuan.md` mục 3 (nét và tô) và mục 4 (ngưỡng chi tiết). Các mục khung, neo, hộp ô **không áp** cho Set.
- `docs/workflow/asset-requests.md`: hai cổng duyệt.
- `out/set_stage_idol/concept/`: Set đã duyệt, mẫu về nét, tô, mặt và bộ tờ.

## 2. Nguồn

| Tệp | Dùng làm |
| --- | --- |
| `out/set_stage_idol/concept/ghep-nu.png` | Mẫu nét, tô, mặt chibi đã duyệt |
| `captures/2026-12-17/chibi-v2/out/nv0e-v3/ghep-lai-nam.png` | Bộ mặc định nam để so cỡ đầu và chiều cao |
| `captures/2026-12-17/chibi-v2/out/nv1/` | Món NV1 đã duyệt: Áo Tay đua là mẫu một bộ có dáng riêng |

Chỉ đính kèm ảnh của dự án. Không đưa ảnh cầu thủ thật, áo câu lạc bộ, đội tuyển hay game bóng đá vào ImageGen.

## 3. Set Cầu Thủ · `set_soccer_striker`

| Mục | Nội dung |
| --- | --- |
| Giới | **Nam** |
| Ý tưởng | Tiền đạo trẻ đang tung cú sút. Thiết kế gốc: không giống cầu thủ, câu lạc bộ, đội tuyển hay bộ áo đấu thật nào. Không số áo, không tên, không chữ, không logo, không nhà tài trợ |
| Tóc | Tóc nâu hạt dẻ ngắn, mái dựng và bay về sau theo cú sút. Băng đô thể thao trắng trên trán |
| Mặt | Mày chau, mắt sắc quyết tâm, miệng mở như đang hô. Không cười hiền |
| Áo đấu | Áo ngắn tay xanh lam, hai sọc trắng chéo từ vai xuống hông, cổ tròn và viền tay trắng. Băng đội trưởng vàng trơn ở bắp tay |
| Dưới | Quần short trắng viền xanh lam, tất cao xanh lam có bọc ống (ống đồng), giày đá bóng cam đậm, đế đinh tối |
| Đạo cụ | Quả bóng trắng mảng ngũ giác đen, chỉ ở avatar |
| Bảng màu | Xanh lam, trắng, cam đậm, điểm vàng. Tối đa 3 màu chính |
| Gợi ý trận (chỉ ghi, chưa vẽ) | Áo xanh sọc trắng, quần trắng, giày cam |

### Dáng: đang sút (trình hai phương án)

| Phương án | Mô tả |
| --- | --- |
| **1 · Chạm bóng** | Thân xoay ba phần tư sang phải người xem. Chân trụ chạm đất ở y1560, gối hơi khuỵu. Chân sút vung ra trước chéo sang phải, mũi giày vừa chạm bóng, bóng ở phía dưới bên phải. Người ngả nhẹ về sau. Hai tay dang thăng bằng: tay trái ra trước, tay phải ra sau. Đầu nghiêng theo thân, mặt vẫn thấy rõ hai mắt |
| **2 · Lấy đà** | Chân sút kéo ra sau cao, gối gập. Bóng nằm trên đất trước chân trụ. Thân nghiêng tới trước, tay đối diện vung lên cao, tay kia ra sau. Mắt nhìn bóng |

Yêu cầu chung của dáng:

- Đường lực rõ: thân, chân sút và bóng tạo một đường chéo đọc được ở 640.
- Áo, tóc, đuôi băng đô có nếp bay theo chuyển động. Không vệt tốc độ, không hiệu ứng rời.
- Chân sút và tay không bị cắt bởi mép canvas. Dáng rộng thì thu cả hình, nhưng giữ cỡ đầu theo mục 0.

## 4. Cổng A · tờ phải trình (`out/set_soccer_striker/concept/`)

| Tờ | Nội dung |
| --- | --- |
| `set.png` | Lớp trọn 1200 × 1800, nền trong suốt, phương án 1 |
| `dang.png` | Hai phương án dáng đặt cạnh nhau, cùng cỡ |
| `so-voi-bo-mac-dinh.png` | Cầu Thủ, bộ nam mặc định và Idol đã duyệt, cùng cỡ, cùng đường đế y1560 |
| `bien.png` | Mặt nạ alpha ≥128 của `set.png` vẽ đè khung giới hạn x 20–1180, y 20–1580, đường đế y1560, và hộp đo cỡ đầu so với bộ mặc định. Vẽ bằng script PIL |
| `thu-nho.png` | Hai phương án thu về 1/12 (960) và 1/18 (640) theo nearest, cạnh bộ mặc định và Idol |
| `phac-imagegen.png` | Ảnh ImageGen gốc trước khi dựng lại |

**Giữ độ chi tiết của bản phác ImageGen.** Ở Chiến Tướng vòng 1, bản dựng lại mất vảy giáp, sống mũ và nếp tua so với bản phác. Nếu dựng lại theo tọa độ thì giữ nguyên các mảng chi tiết lớn của bản phác.

Yêu cầu chung:

- Nét và tô như Idol: nét nâu sẫm theo vật liệu, cel hai đến ba tông, viền ngoài đậm hơn nét trong. Ánh sáng từ trên trái. Đo nét bằng `python3 tools/measure_line_width.py <png>`.
- Chi tiết nhận ra ≥54 px, khoảng hở giữa mảng màu ≥36 px.
- Nhãn, thước, tọa độ vẽ bằng script, không để AI vẽ chữ số.
- Ghi prompt vào `out/PROMPTS.md`.

Khóa phong cách dán vào prompt ImageGen:

```text
Chibi game avatar, big head small body, full character in a dynamic action pose, matching the attached approved
Idol set for line weight, face style, eye style and shading. Dark brown outlines that follow the material, thicker
outer outline than inner lines, flat cel shading with two to three tones, light from the upper left, medium saturation.
Whole character inside a 1200x1800 canvas, lowest foot contact on one ground line, head the same size as the
attached default character.
No text, no numbers, no letters, no logos, no sponsor marks, no cast shadow on the background, no speed lines,
no loose light effects. Solid #00ff00 background for keying; never use that green on the character.
Original design: must not resemble any real person, club, national team kit, or existing game character.
```

Trình xong thì **dừng**. Ghi `out/set_soccer_striker/concept/GHI-CHU-CONG-A.md`: các tờ, bảng đo nét, cỡ đầu đo được, điểm người dùng cần chọn (dáng, màu, chi tiết).

## 5. Kiểm trước khi trình

- `set.png` đúng 1200 × 1800, nền trong suốt, không lem xanh ở viền.
- Toàn hình trong x 20–1180, y 20–1580. Điểm chạm đất thấp nhất ở y1560 ± 2 px.
- Cỡ đầu trong ±10% bộ mặc định.
- Thu về 640 vẫn nhận ra: áo xanh sọc trắng, giày cam, bóng, dáng sút.
- Không chữ, số, logo ở bất kỳ đâu (áo, giày, bóng).
