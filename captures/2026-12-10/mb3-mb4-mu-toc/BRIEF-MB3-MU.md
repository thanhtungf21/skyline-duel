# Brief Codex: vẽ lại Mũ Trinh sát và Mũ La bàn trên khung đầu B (SD-11 MB-3)

Giao cho Codex. **Chỉ làm Cổng A (concept)**, rồi dừng chờ người dùng duyệt từng món. Không làm Cổng B, không sửa `art/`, `equipment/`, `battle/`, `ui/`, không commit. Kết quả ghi vào `captures/2026-12-10/mb3-mb4-mu-toc/out/<item_id>/concept/`.

Hai mũ này đang **ẩn** (`Catalog.HIDDEN_HATS`) vì chưa có lớp đầu B. Mục tiêu: mỗi mũ thành một lớp ảnh trên ma-nơ-canh đầu B, cùng khung và gốc cắt với tóc, mũ khác (`art/equipment/body/chuan/layers.json`), hai hướng (ngang quay phải, chính diện). Giữ thiết kế, màu, chi tiết nhận diện của bản cũ; chỉ vẽ lại cho đúng đầu B. Giữ `item_id`, giá, chỉ số.

## 1. Đọc trước

- `docs/workflow/asset-requests.md` (hai cổng duyệt)
- `docs/skills/skyline-equipment-art/SKILL.md`, `prompts/accessory.md` (mục "Phong cách B", "Từ concept được duyệt đến sprite và đối chiếu"), `prompts/style-lock.md`
- `docs/design/body-size-chuan.md`, mục "Hợp đồng tọa độ sprite tóc model B"
- `docs/plan/sd-11-model-b-migration.md`, hàng MB-3 và MB-15, mục "MB-15 và MB-17 · Nhận concept imagegen không lệch"
- **Mẫu đã duyệt cho mũ**: Mũ Bưu tá và Mũ Thuyền trưởng (`hat_courier_*`, `hat_captain_*`, `layers.json` mục `hat`), Mào Tù Trưởng (`captures/2026-12-10/sd11-mao-tu-truong/`), Mũ Phi công. Xem cách mũ che tóc (`hair_under_hat`) và cách ảnh ma-nơ-canh được dùng.
- **Mẫu quy trình vừa xong**: `captures/2026-12-10/mb14-kinh/BRIEF-LAM-TIM.md` và `out/glasses_lam/concept/DUYET.md`, `fit-check.txt`; prompt đã dùng ở `captures/2026-12-10/mb14-kinh/out/PROMPTS.md`.
- Ma-nơ-canh: `art/equipment/body/chuan/fit/head_side.png` (1479×1464), `head_front.png` (1705×1625); vùng kiểm `fit/zones/`; `fit/fit.json` (kiểu `hat_side`, `hat_front`).
- Mốc: ngang cổ (700, 1060), đỉnh sọ y=366, mắt (922, 790), tai (605, 862); chính diện tâm đường mắt (852, 895), khung mặt (406, 406, 893, 813).

## 2. Món

| Mục | Mũ Trinh sát | Mũ La bàn |
| --- | --- | --- |
| `item_id` / `appearance_id` | `hat_scout` | `hat_compass` |
| Ảnh cũ (chỉ góc ngang) | `tham-chieu/hat_scout-atlas-ngang.png` | `tham-chieu/hat_compass-atlas-ngang.png` |
| Dáng | Mũ nồi cao vành rộng phía trước (kiểu mũ thám hiểm), vành bẻ xuống che trán, nghiêng nhẹ | Mũ len bó sát đầu, gấp mép dày gân dọc, **chỏm bông** trên đỉnh |
| Màu | Vàng mù tạt, dải đỏ gạch quanh chân mũ, nút vàng tròn bên | Xanh lá đậm gân dọc, bông kem, **huy hiệu la bàn** tròn kem (kim đỏ) ở bên |
| Che | Không trùm kín: tóc bị cắt theo vành, tóc mai, gáy vẫn lộ | Ôm sát: che tóc đỉnh và thái dương, tóc gáy vẫn lộ; không che tai (quyết định ở cổng A, xem bảng dưới) |
| Giữ | Nút vàng tròn có viền tối; đường viền tối dày như tóc B | Huy hiệu la bàn nhìn rõ ở cả hai góc, bông ở đỉnh |

Atlas cũ chỉ có góc ngang. **Góc chính diện phải vẽ mới** từ thiết kế ngang: giữ màu, dải, nút, huy hiệu, bông. Huy hiệu La bàn ở bên trái người xem khi nhìn chính diện (cùng phía mũ ở ảnh ngang). Giữ nét viền dày ngang tóc B (`hair_side.png`, `hair_front.png`) ở cùng tỉ lệ.

## 3. Cổng A · Concept

Với mỗi mũ (làm **Trinh sát trước, La bàn sau**, dừng sau mỗi mũ), đặt tên `<item_id>-…`:

| Tờ | Nội dung |
| --- | --- |
| `-dau-ngang.png` | Mũ trên `fit/head_side.png`. Mốc do script vẽ: đỉnh sọ, đường vành và chỗ chạm trán, điểm che tai (nếu có), so với mắt (922, 790) và tai (605, 862). Bản cũ (atlas) cạnh bản đề xuất |
| `-dau-thang.png` | Mũ trên `fit/head_front.png`. Mốc: đỉnh sọ, vành, hai mép, so với tâm đường mắt (852, 895) |
| `-phoi.png` | Mũ trên tóc Ngắn, tóc Nâu cúp (hoặc tóc Rối) và đầu nữ B với tóc mặc định T1, cả hai hướng và quay trái. Thấy phần tóc còn lộ dưới vành |
| `-vung-che.png` | Vùng che tóc cùng khung, và phần tóc còn lộ ra (theo mẫu mũ Bưu tá) |
| `-bieu-cam.png` | Ngang: thường, chớp, buồn, khóc, nam và nữ. Vành không che mắt, mày ở bốn mặt |
| `-nho.png` | Bộ Phi công đội mũ ở 960×540 và 640×360, nền Bến Mây; thêm ô so sánh cạnh Phi công, Bưu tá, Thuyền trưởng ở 640×360 |
| `-side-ma-no-canh.png`, `-front-ma-no-canh.png` | Ảnh đầy canvas (không nhãn), để Cổng B tách lớp bằng so khác biệt với ma-nơ-canh |
| `DUYET.md`, `fit-check.txt` | Tóm tắt, điểm cần duyệt, kết quả `fit_check`, prompt ghi vào `out/PROMPTS.md` |

## 4. Cách làm (rút từ kính, mũ đã làm)

1. Mỗi lần đưa ImageGen **một ma-nơ-canh** kèm ảnh atlas cũ (góc ngang) làm tham chiếu thiết kế. Prompt "Phong cách B" của `accessory.md`, thêm: "Add only the hat to the bald head. Keep the canvas size and every head pixel unchanged." Ghi prompt đã dùng vào `out/PROMPTS.md`.
2. **ImageGen thường ra ảnh nhỏ hơn canvas.** Không phóng ảnh nhỏ lên. Khi lệch, vẽ lại concept ngay trên canvas chuẩn, giữ nguyên pixel đầu ngoài phần mũ, theo hình ảnh sinh và atlas. Ghi vào `DUYET.md`.
3. Chạy `tools/fit_check.py ẢNH --fit art/equipment/body/chuan/fit/fit.json --kind hat_side` (và `hat_front`), thêm `--over-mannequin` cho ảnh đầy canvas. Phải `OK`; số che tai, mặt chỉ để tham khảo.
4. Mũ phải nằm **trên** tóc và **dưới** không món nào khác trong thứ tự tóc → kính → mũ. Kính (Tròn, Lam, Dạ Hội) đã nằm dưới mũ: kiểm vành không che mắt, kính vẫn thấy qua gầm vành.
5. Nhãn, mốc, thước vẽ đè bằng script (PIL), không để AI vẽ chữ.
6. Giữ ma-nơ-canh sạch: ảnh `-ma-no-canh` chỉ khác ma-nơ-canh gốc ở phần mũ.

## 5. Điểm người dùng cần chọn (liệt kê khi trình)

- Độ che tai ở góc ngang (Trinh sát để lộ tai, La bàn ôm kín hay để lộ), và có dùng `hide_side_ear` như Mào Tù Trưởng không.
- Chỗ chính diện: dựng mới nên chọn kiểu vành Trinh sát, chỏm bông La bàn.
- Độ đọc ở 640×360: huy hiệu la bàn, nút vàng.
- Phần tóc lộ dưới vành với tóc dài (Nâu cúp, T1).

## Dừng

Trình Mũ Trinh sát, **dừng** chờ duyệt Cổng A. Sau đó làm Mũ La bàn và dừng lần nữa. Claude làm Cổng B và tích hợp sau khi người dùng duyệt từng mũ.
