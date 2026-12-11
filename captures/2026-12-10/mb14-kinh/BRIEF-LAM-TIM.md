# Brief Codex: Cổng A Kính Lam và Kính Tím (SD-11 MB-14)

Giao cho Codex. **Chỉ làm Cổng A (concept)**, rồi dừng chờ người dùng duyệt. Không làm Cổng B, không sửa `art/`, `equipment/`, `battle/`, `ui/`, không commit. Kết quả ghi vào `captures/2026-12-10/mb14-kinh/out/<item_id>/concept/`.

Brief gốc đầy đủ ở [BRIEF.md](BRIEF.md) (đọc mục 1, 2, 3 và 5). Brief này chỉ ghi phần mới sau khi Kính Tròn đã xong cả hai cổng và đã tích hợp.

## Đã có

- **Kính Tròn xong, đã duyệt và tích hợp** (commit `5c92374`). Dùng làm chuẩn: `out/glasses_round/concept/` (năm tờ + `DUYET.md` + `fit-check.txt`), `out/glasses_round/ingame/GHI-CHU-INGAME.md`, prompt đã dùng ở `out/PROMPTS.md`.
- Cổng B của Tròn cho cỡ chuẩn: viền ngang **30 px**, chính diện **32 px** trên canvas chuẩn; tròng trong suốt, không tô; gọng vàng đồng.
- Mốc chuẩn: ngang 1479×1464, mắt (922, 790), tai (605, 862); chính diện 1705×1625, tâm đường mắt (852, 895). Tròn đặt tâm tròng ngang (930, 803), cầu (1057, 795), gọng qua tai (623, 823); chính diện hai tâm tròng (687, 892) và (1017, 892), cầu (852, 876), đầu gọng (533, 892) và (1171, 892). Lam và Tím dùng cùng mắt, tai, cầu, bản lề, chỉ **đổi hình tròng và màu**.

## Món

Giữ `item_id`, giá, chỉ số. Làm **Kính Lam trước, Kính Tím sau**; Tím bắt đầu cổng A khi Lam qua cổng A.

| Mục | Kính Lam | Kính Tím |
| --- | --- | --- |
| `item_id` | `glasses_lam` | `glasses_purple` |
| Ảnh cũ | `tham-chieu/glasses_lam-atlas-ngang.png`, `-thang.png` | `tham-chieu/glasses_purple-atlas-ngang.png`, `-thang.png` |
| Tròng | Chữ nhật bo góc, gọng dày | Hình thang: mép trên rộng hơn mép dưới, góc ngoài nhếch lên |
| Màu gọng | **Xanh lam ngọc ở cả hai góc** (người dùng chốt 2026-12-10; bản chính diện cũ xanh than thì bỏ) | Tím mận, bóng tím nhạt |
| Giữ | Bản lề vuông vàng có đinh tán, càng nâu sau tai, như Tròn | Như Tròn, **cầu kính vàng** |
| Tròng | Trong suốt, không tô, thấy rõ mắt | Như Lam |

Giữ thiết kế cũ (hình dáng, màu, bản lề). Chỉ vẽ lại cho đúng đầu B, nét viền dày ngang nét tóc B. Không chép hình, tên riêng của game khác.

## Tọa độ tròng đo trên atlas cũ

Đo **lỗ trong của tròng** (vùng trong suốt bị gọng bao kín, ngưỡng alpha 128) trên sáu ảnh `tham-chieu/glasses_*-atlas-*.png`, rồi đổi sang canvas chuẩn bằng hệ số rút từ Tròn (cùng phép đo trên atlas Tròn và trên concept Tròn đã duyệt). Dung sai ±8%: đây là cỡ gợi ý để Lam, Tím cùng tầm với Tròn, không phải số bắt buộc. Nếu concept đẹp hơn khi lệch trong dung sai thì giữ concept.

**Tâm tròng giữ y hệt Tròn** (atlas cũ đặt tâm lỗ đúng điểm neo mắt cho cả ba kính): ngang (930, 803); chính diện (687, 892) và (1017, 892). Cầu kính và bản lề cũng ở chỗ của Tròn.

| Góc | Kính | Lỗ trong atlas (rộng × cao) | Hệ số | Lỗ trong trên canvas (rộng × cao) |
| --- | --- | --- | --- | --- |
| Ngang | Tròn (chuẩn) | 114 × 134 | 1,49 | 176 × 189 (concept đã duyệt) |
| Ngang | **Lam** | 141 × 102 | 1,49 | **≈ 210 × 152** |
| Ngang | **Tím** | 136 × 93 | 1,49 | **≈ 203 × 139** |
| Chính diện, mỗi tròng | Tròn (chuẩn) | 70 × 70 | 3,08 | 213 × 211 (concept đã duyệt) |
| Chính diện, mỗi tròng | **Lam** | 68 × 54 | 3,08 | **≈ 209 × 166** |
| Chính diện, mỗi tròng | **Tím** | 72 × 49 | 3,08 | **≈ 222 × 151** |

Hình dáng theo bề rộng lỗ ở 10%, 50%, 90% chiều cao (atlas, rồi nhân hệ số):

| Góc | Kính | 10% | 50% | 90% | Ghi chú |
| --- | --- | --- | --- | --- | --- |
| Ngang | Lam | 128 | 141 | 124 | Chữ nhật bo góc lớn, hai cạnh bên hơi phồng, đáy hẹp hơn đỉnh chút ít |
| Ngang | Tím | 118 | 126 | 104 | Mép trên rộng hơn mép dưới; cạnh trước (phía mũi) dốc vào về đáy: 367 → 347 theo trục atlas, cạnh sau gần thẳng |
| Chính diện | Lam | 61 | 68 | 59 | Chữ nhật bo góc, cầu là **dải mảnh cùng màu gọng**, không vàng |
| Chính diện | Tím | 55 | 69 | 52 | Hình thang: mép trên rộng, đáy hẹp, góc ngoài nhếch lên; cầu vàng |

Canvas = atlas × 1,49 (ngang) hoặc × 3,08 (chính diện), ví dụ Tím chính diện 55 / 69 / 52 → khoảng 169 / 212 / 160.

Chiều dày gọng giữ như Tròn (30 px ngang, 32 px chính diện). Chưa đo độ dày gọng trên atlas cũ.

## Cách làm (rút từ Kính Tròn)

1. Mỗi lần đưa ImageGen **một ma-nơ-canh** (`art/equipment/body/chuan/fit/head_side.png`, `head_front.png`) kèm ảnh atlas cũ cùng góc của đúng kính đó. Dùng prompt ở `out/PROMPTS.md` (mục Tròn) làm mẫu; đổi tên kính, hình tròng, màu gọng và tọa độ. Giữ câu: "Draw only the glasses on the bald head. Keep the canvas size and every head pixel unchanged. Lenses are clear and unpainted so both eyes show through."
2. **ImageGen thường xuất ảnh nhỏ hơn canvas** (Tròn ra 1261×1247 và 1284×1225). Không phóng ảnh nhỏ lên. Khi kích thước lệch: vẽ lại concept ngay trên canvas chuẩn, giữ nguyên pixel đầu ngoài phần gọng, theo hai góc ImageGen và atlas. Ghi chuyện này vào `DUYET.md`.
3. Tách riêng lớp gọng (so khác biệt với ma-nơ-canh trọc) chỉ ở Cổng B. Ở Cổng A, ảnh vẫn là ma-nơ-canh có kính.
4. Chạy `tools/fit_check.py ẢNH --fit art/equipment/body/chuan/fit/fit.json --kind glasses_side` (và `glasses_front`) cho ảnh ma-nơ-canh kèm kính. Phải `OK`.
5. Tròng không che mày quá nửa ở mặt buồn, cả đầu nam và nữ B. Gọng nằm **trên** tóc mai và **dưới** vành mũ.
6. Nhãn, mốc, thước vẽ đè bằng script (PIL), không để AI vẽ chữ hay số. Mỗi tờ đặt bản hiện tại cạnh bản đề xuất.

## Tờ phải trình cho từng kính (Cổng A)

Giống Tròn, đặt tên `<item_id>-…`:

| Tờ | Nội dung |
| --- | --- |
| `-dau-ngang.png` | Kính trên `head_side.png`, mốc tâm tròng trước, cầu, gọng qua tai so với mắt (922, 790) và tai (605, 862) |
| `-dau-thang.png` | Kính trên `head_front.png`, hai tâm tròng, cầu, hai đầu gọng so với (852, 895) |
| `-phoi.png` | Trên tóc Ngắn, dưới mũ Phi công, và trên đầu nữ B tóc T1, cả hai hướng |
| `-bieu-cam.png` | Ngang, bốn mặt (thường, chớp, buồn, khóc), nam và nữ |
| `-nho.png` | Bộ Phi công ở 960×540 và 640×360, nền Bến Mây; mắt vẫn đọc được qua tròng |
| `-side-ma-no-canh.png`, `-front-ma-no-canh.png` | Ảnh đầy canvas (không nhãn) để Cổng B tách lớp |
| `DUYET.md`, `fit-check.txt` | Tóm tắt, điểm cần duyệt, kết quả `fit_check`, prompt ghi vào `out/PROMPTS.md` |

## Điểm người dùng cần chọn (liệt kê khi trình)

- Hình tròng Lam (độ bo góc) và Tím (độ nghiêng mép) so với bản cũ.
- Độ dày gọng ở 640×360 và độ phân biệt Lam với Tím với Tròn khi nhìn nhỏ.
- Chỗ gọng qua tai dưới tóc Ngắn, tóc T1, mũ Phi công.

## Dừng

Trình Kính Lam, **dừng** chờ duyệt cổng A. Sau đó làm Kính Tím và dừng lần nữa. Claude làm Cổng B và tích hợp sau khi người dùng duyệt từng món.
