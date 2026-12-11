# Brief Codex: vẽ lại Tóc Buộc và Tóc Bạc xéo trên khung đầu B (SD-11 MB-4)

Giao cho Codex. **Chỉ làm Cổng A (concept)**, rồi dừng chờ người dùng duyệt từng kiểu. Không làm Cổng B, không sửa `art/`, `equipment/`, `battle/`, `ui/`, không commit. Kết quả ghi vào `captures/2026-12-10/mb3-mb4-mu-toc/out/<item_id>/concept/`.

Hai kiểu tóc đang **ẩn** vì chưa có lớp đầu B (`hair_ponytail`, `hair_silver`). Mục tiêu: mỗi kiểu thành một lớp ảnh trên ma-nơ-canh đầu B, cùng khung và gốc cắt với tóc đã có (`art/equipment/body/chuan/layers.json`, mục `hair`), hai hướng. Giữ thiết kế, màu, chi tiết nhận diện; chỉ vẽ lại cho đúng đầu B. Giữ `item_id`, giá, chỉ số.

## 1. Đọc trước

- `docs/workflow/asset-requests.md`, `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/accessory.md`, `prompts/style-lock.md`
- `docs/design/body-size-chuan.md`, mục "Hợp đồng tọa độ sprite tóc model B"
- `docs/plan/sd-11-model-b-migration.md`, hàng MB-4 và MB-15, mục "MB-15 và MB-17 · Nhận concept imagegen không lệch"
- **Mẫu tóc đã làm trên khung B**: Tóc Rối (`hair_tousled`) làm mẫu, và Ngắn, Nâu cúp, Vuốt xanh, T1 nữ, Ninja (`layers.json` mục `hair`: ảnh `hair_*_side.png`, `hair_*_front.png`, bản cắt dưới mũ). So độ dày nét và cỡ.
- **Quy trình vừa xong**: `captures/2026-12-10/mb14-kinh/BRIEF-LAM-TIM.md`, `out/glasses_lam/concept/DUYET.md`, prompt ở `mb14-kinh/out/PROMPTS.md`.
- Ma-nơ-canh: `fit/head_side.png` (1479×1464), `fit/head_front.png` (1705×1625); kiểu kiểm `hair_side`, `hair_front` trong `fit/fit.json`. Mốc: cổ (700, 1060), đỉnh sọ y=366, mắt (922, 790), tai (605, 862); chính diện tâm đường mắt (852, 895), khung mặt (406, 406, 893, 813).

## 2. Món

| Mục | Tóc Buộc | Tóc Bạc xéo |
| --- | --- | --- |
| `item_id` | `hair_ponytail` | `hair_silver` |
| Ảnh cũ | `tham-chieu/hair_ponytail-atlas-ngang.png` (chỉ ngang) | `tham-chieu/hair_silver-atlas-thang.png` (**chỉ chính diện**) |
| Dáng | Mái xéo dày sang phải, một **đuôi buộc thấp** có dây vàng, buông ở sau gáy | Mái xéo bay sang một bên, một lọn nhọn dựng lên ở đỉnh sau, các lọn nhọn ở gáy |
| Màu | Nâu đỏ, dây buộc vàng | Bạc xám nhạt, bóng sáng nhạt, nét viền tối |
| Góc thiếu | Chính diện phải vẽ mới | **Góc ngang phải vẽ mới** từ thiết kế chính diện (mái xéo thành dải chạy từ trán ra sau tai, lọn dựng ở sau đỉnh) |

Giữ nét viền dày như tóc B đã có ở cùng tỉ lệ. Tóc là món chung nam và nữ (phương án A): kiểm trên cả hai đầu.

**Tóc Buộc, đuôi sau thân (yêu cầu của MB-4):** đuôi buộc nằm **sau cổ và sau thân**, không che áo. Ở góc ngang đuôi buông xuống sau gáy, một phần nằm dưới mép đầu chuẩn; ở chính diện đuôi gần như khuất sau đầu, chỉ lộ nhẹ hai bên cổ nếu thiết kế cần. Nếu đuôi vượt canvas đầu chuẩn hoặc chạm vùng áo, **báo trong `DUYET.md`** (kèm đo) và đề xuất cắt hoặc rút ngắn; không tự cắt lớp tóc.

## 3. Cổng A · Concept

Làm **Tóc Buộc trước, Tóc Bạc xéo sau**, dừng sau mỗi kiểu. Tờ đặt tên `<item_id>-…`:

| Tờ | Nội dung |
| --- | --- |
| `-dau-ngang.png` | Tóc trên `fit/head_side.png`. Mốc: đỉnh sọ, chân tóc trán, gáy, điểm thấp nhất của tóc/đuôi, so với mắt (922, 790), tai (605, 862). Bản cũ cạnh bản đề xuất |
| `-dau-thang.png` | Tóc trên `fit/head_front.png`. Mốc: đỉnh, chân tóc, hai bên mặt, tâm đường mắt (852, 895) |
| `-phoi.png` | Tóc đội dưới mũ Phi công, Bưu tá, Thuyền trưởng, NY (xem phần tóc còn lộ), và trên đầu nữ B; có cả kính Tròn và Lam. Quay phải, quay trái, chính diện |
| `-bieu-cam.png` | Ngang: thường, chớp, buồn, khóc, nam và nữ. Tóc không che mắt và mày |
| `-nho.png` | Bộ Phi công ở 960×540 và 640×360, nền Bến Mây; thêm ô so cạnh tóc Ngắn, Nâu cúp, Rối ở 640×360 để thấy khác biệt |
| `-side-ma-no-canh.png`, `-front-ma-no-canh.png` | Ảnh đầy canvas (không nhãn) để Cổng B tách lớp bằng so khác biệt với ma-nơ-canh trọc |
| `DUYET.md`, `fit-check.txt` | Tóm tắt, điểm cần duyệt, kết quả `fit_check`, prompt ghi vào `out/PROMPTS.md` |

## 4. Cách làm

1. Mỗi lần đưa ImageGen **một ma-nơ-canh** kèm ảnh cũ làm tham chiếu thiết kế. Prompt "Phong cách B" của `accessory.md`, thêm "Add only the hair to the bald head. Keep the canvas size and every head pixel unchanged." Với góc thiếu, đưa thêm ảnh góc còn lại của chính kiểu tóc đó làm tham chiếu thiết kế. Ghi prompt vào `out/PROMPTS.md`.
2. ImageGen thường ra ảnh nhỏ hơn canvas: không phóng lên; vẽ lại concept trên canvas chuẩn, giữ pixel đầu, ghi vào `DUYET.md`.
3. `tools/fit_check.py ẢNH --fit art/equipment/body/chuan/fit/fit.json --kind hair_side` (và `hair_front`) với `--over-mannequin`. Phải `OK`. Máy báo độ phủ chỉ để tham khảo: tự kiểm chân tóc, đỉnh, gáy, khe hở, xuyên lớp.
4. Tóc **dưới** kính và mũ trong thứ tự tóc → kính → mũ. Ở `-phoi.png` thấy tóc nằm dưới vành mũ, tóc xù ra ngoài vành (hai bên, sau gáy) vẫn hiện. Cổng B sẽ cắt bản dưới mũ (`--under-hat`), nên cổng A đã phải chỉ ra phần nào bị mũ che.
5. Nhãn, mốc, thước vẽ đè bằng script (PIL).

## 5. Điểm người dùng cần chọn (liệt kê khi trình)

- Góc vẽ mới: chính diện Tóc Buộc, **ngang** Tóc Bạc xéo.
- Độ dài và chỗ đuôi Tóc Buộc so với cổ và áo; có bị vai che hay không.
- Tóc còn lộ dưới Phi công, Bưu tá, NY.
- Độ đọc ở 640×360 so với Ngắn, Nâu cúp, Rối (độ phân biệt Bạc với Ngắn).

## Dừng

Trình Tóc Buộc, **dừng** chờ duyệt Cổng A. Sau đó làm Tóc Bạc xéo và dừng lần nữa. Claude làm Cổng B và tích hợp sau khi người dùng duyệt từng kiểu.
