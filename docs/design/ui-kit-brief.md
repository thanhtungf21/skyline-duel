# Brief bộ khung giao diện (UI kit) theo theme gỗ

Viết ngày 2026-12-09, phương án 3 của [khung giao diện so với tranh vẽ](ui-style-gap.md#phương-án): Phòng chờ đã làm bằng code ([`ui/room_kit.gd`](../../ui/room_kit.gd)), bộ khung vẽ tay đi song song rồi thay vào. Đây là tài sản hình nên đi qua [hai cổng duyệt](../workflow/asset-requests.md#hai-cổng-duyệt-concept-trước-ingame-sau) và dừng ở mỗi cổng.

## Vì sao cần

Tranh nhân vật, trang bị, Sảnh có nét viền tối dày và khối nổi. Khung, ô, nút ở mọi màn ngoài trận vẽ bằng `StyleBoxFlat` nên phẳng: không có vân gỗ, cạnh vát, góc trang trí như concept Gunny. Không cần đổi khóa phong cách tranh; cần **thêm** một bộ khung cùng nét và hướng sáng với tranh, giãn được (ảnh 9 mảnh).

## Phạm vi đợt đầu

Đủ để thay toàn bộ khung của Phòng chờ, rồi Túi, Cửa hàng, Xưởng dùng chung.

| Nhóm | Mảnh | Trạng thái | Kích thước gốc (2x) | Lề không giãn (2x) |
| --- | --- | --- | --- | --- |
| Cửa sổ | Khung gỗ viền vàng, dải tiêu đề tối | — | 256×256 | 40 mỗi cạnh, dải tiêu đề cao 100 nằm trong lề trên |
| Tấm nền | Giấy kem có viền nâu | — | 128×128 | 20 |
| Ô | Ô lõm (bóng trong), ô trống viền đứt, ô khóa | thường · rê chuột · khóa | 128×128 | 22 |
| Ghế | Thẻ ghế viền đội Xanh, đội Cam, ghế trống sọc, ghế đóng | thường · rê chuột (ghế trống) | 160×160 | 26 |
| Nút lớn | Vàng (Bắt đầu), xanh (Chuẩn bị, Vào trận), đỏ (Hủy), kem (phụ) | thường · rê chuột · bấm · khóa | 192×112 | 40 ngang, 36 dọc |
| Tab | Tab gỗ, tab đang chọn cam | thường · rê chuột · đang chọn · khóa | 160×64 | 24 ngang, 20 dọc |
| Nhãn nhỏ | Huy hiệu Chủ phòng (vàng), dấu Đã chuẩn bị (xanh), băng đội Xanh, Cam | — | 192×48 | 20 ngang |
| Icon nút | Mời, Đổi đội, Rời phòng, Chủ phòng (vương miện), Khóa | thường · khóa | 64×64 | — |
| Tranh | Tranh VS cho panel tìm trận | — | 592×412 | — |

- Không chữ trên mảnh nào. Chữ do Godot vẽ (Baloo 2, Noto Serif) để dịch và đổi nhãn.
- Màu nền mảnh theo hằng `BAG_*` trong [`ui/equipment.gd`](../../ui/equipment.gd) và màu đội `#2f8a86`, `#d9702a`, nút xanh `#3d9e52`, nút đỏ `#dc4f36`.
- Nút "bấm" thấp hơn "thường" 2–3 px (gờ dưới mỏng lại), để khớp chuyển động co 0,96 đang có.

**Bổ sung 2026-12-10 (concept cửa hàng):** mái hiên sọc (xanh ngọc + hồng, nâu + cam) có mép vỏ sò, ruộng kaki có đường khâu, ô icon tối, dải "Hot" đỏ, nút thép. Hiện các mảnh này vẽ bằng code trong [`ui/wood_kit.gd`](../../ui/wood_kit.gd) cho Cửa hàng, Túi, Xưởng ([phân tích](../plan/sd-16-shop.md#giao-diện-theo-concept-2026-12-10)); khi vẽ tay thì thay `draw_frame`, `draw_awning`, `field_style`, `TONES`.

Ngoài phạm vi: font vẽ sẵn, hiệu ứng hạt, khung HUD trận, Sảnh.

## Khóa phong cách UI kit

Khác khóa tranh trang bị ở ba điểm: được có vân chất liệu, mảnh phải giãn được, nền tách là hồng sen (nút xanh lá trùng màu `#00ff00`).

```
Mảnh giao diện game 2D casual cartoon, chất liệu gỗ nâu ấm và giấy kem, nổi khối nhẹ.
Viền ngoài tối nâu #2b170a dày đều, cùng độ dày với nét viền nhân vật trong ảnh tham chiếu.
Ánh sáng từ trên trái: cạnh trên sáng, cạnh dưới có gờ tối. Vân gỗ mảnh, không lặp lộ ở phần giữa.
Phần giữa mảnh phẳng và đều để giãn được (ảnh 9 mảnh): trang trí chỉ nằm ở góc và mép.
Không chữ, không số, không logo, không nhân vật. Nhìn thẳng, không phối cảnh.
Nền đơn sắc hồng sen #ff00ff để tách nền, không dùng màu này trên mảnh.
```

Ảnh tham chiếu đính kèm mỗi lần sinh: một ảnh chibi (`art/equipment/outfit_male_pilot_battle.png`) để khớp độ dày nét, và ảnh Phòng hiện tại `captures/2026-12-09/phong-cho-godot/05-kc-san-sang-960.png` để khớp màu và bố cục. Không đưa ảnh Gunny vào làm ảnh tham chiếu sinh hình: chỉ học pattern (vân, vát, mật độ), không chép khung hay họa tiết.

### Prompt theo mảnh

Ghép khóa phong cách ở trên với một dòng dưới đây.

| Mảnh | Dòng prompt |
| --- | --- |
| Cửa sổ | `Khung cửa sổ vuông gỗ nâu #6e4120, viền trong vàng đồng #e2a63c, dải tiêu đề tối #3f2311 ở trên, bốn góc có miếng đồng nhỏ, ruột giữa trống phẳng.` |
| Tấm nền | `Tấm giấy kem #f3e2bd viền nâu #b08048 bo góc 10 px, mép hơi sẫm, giữa phẳng.` |
| Ô | `Ô vuông lõm màu kem #fbf3e0, bóng trong ở cạnh trên trái, viền #c4a372; thêm bản ô trống viền đứt và bản ô khóa xám nâu.` |
| Ghế | `Thẻ ghế chữ nhật bo góc, nền kem, viền dày màu <xanh #2f8a86 / cam #d9702a>; bản ghế trống nền sọc chéo nhạt viền đứt; bản ghế đóng nền nâu nhạt có dấu X khắc chìm ở giữa.` |
| Nút lớn | `Nút chữ nhật bo góc nổi khối màu <vàng #f6c443 / xanh #3d9e52 / đỏ #dc4f36 / kem #fbecc8>, viền tối, bóng sáng nửa trên, gờ tối dưới đáy dày 8 px; bốn trạng thái xếp dọc: thường, sáng hơn khi rê chuột, ấn xuống gờ mỏng 2 px, khóa xám nâu.` |
| Tab | `Tab gỗ nâu #7a4520 bo góc trên; bản đang chọn màu cam #e0791f viền sáng #ffd08a.` |
| Nhãn nhỏ | `Băng nhãn bo góc nổi khối màu <vàng / xanh lá #26773a / xanh đội / cam đội>, viền tối, giữa phẳng để đặt chữ.` |
| Icon nút | `Icon <phong thư có dấu cộng / hai mũi tên ngược chiều / cửa mở có mũi tên ra / vương miện / ổ khóa> nét viền tối dày, tô phẳng một lớp bóng, đọc được ở 24 px.` |
| Tranh VS | `Chữ VS lớn kiểu khắc gỗ và đồng, tia sáng tỏa ra hai bên, khoảng trống trái phải để đặt hai nhân vật, nền trong suốt.` |

## Cổng A · Concept

Trình trong `captures/<ngày>/ui-kit/`:

1. **Tờ bộ khung**: mọi mảnh ở 1x trên nền trung tính, có nhãn tên mảnh và lưới lề 9 mảnh vẽ đè bằng script (không để AI vẽ nhãn).
2. **Tờ giãn**: mỗi mảnh 9 mảnh giãn ở ba cỡ (nhỏ nhất, cỡ dùng trong Phòng, gấp đôi) để thấy góc không méo, vân không lặp lộ.
3. **Tờ trạng thái**: các nút và tab đủ bốn trạng thái cạnh nhau.
4. **Ghép thử**: Phòng chờ 960×540 ghép bằng script từ các mảnh (lấy bố cục từ `ui/hub.gd`), cạnh ảnh Godot hiện tại cùng trạng thái. Thêm bản 640×360.
5. **Icon ở 24 px và 48 px**, trên nút kem và nút vàng.

Dừng, trình người dùng, sửa theo góp ý tới khi duyệt.

## Cổng B · Bản nháp ingame

Chỉ làm khi cổng A đã duyệt.

1. Tách nền hồng sen, cắt PNG trong suốt vào `captures/<ngày>/ui-kit/out/` (chưa vào `art/`). Ghi lề 9 mảnh từng tệp vào `kit.json`.
2. Kịch bản chụp dựng Phòng với `StyleBoxTexture` từ các tệp đó (ghi đè `Kit.box` và `Kit.set_tone` trong kịch bản, không sửa `ui/`). Chụp 960×540 và 640×360 cho các trạng thái của `tools/captures/sd02_phong_cho.gd`.
3. Ghi chỗ lệch so với concept: mép mờ, vân lặp, gờ nút lệch khi co 0,96.

Dừng, trình, chờ duyệt.

## Tích hợp (sau cổng B)

1. Đưa tệp vào `art/ui/kit/` (không nén ảnh trong `art/`).
2. `ui/room_kit.gd`: `box` và `set_tone` trả `StyleBoxTexture` từ `art/ui/kit/`; giữ `StyleBoxFlat` làm dự phòng khi thiếu tệp.
3. Đưa các hàm khung dùng chung của Túi (`bag_window`, `bag_button` trong `ui/equipment.gd`) sang dùng cùng bộ, để Túi, Cửa hàng, Xưởng, Cài đặt đổi theo. Theo [quy trình thay giao diện](../workflow/ui-refactor.md).
4. Chạy `tests/ui_smoke.gd`, chụp lại, cập nhật [ui-style-gap.md](ui-style-gap.md) và bảng Màn hiện hành.

## Giao Codex

Chép khung [mẫu brief tài sản hình](../workflow/brief-tai-san-hinh.md) vào `captures/<ngày>/ui-kit/BRIEF.md`. Bảng "Món" lấy từ bảng Phạm vi ở trên, tờ cổng A lấy từ mục Cổng A. Thứ tự: nút lớn và ô trước (dùng nhiều nhất), rồi cửa sổ, tấm nền, ghế, tab, nhãn, icon, tranh VS. Gửi: "Đọc `captures/<ngày>/ui-kit/BRIEF.md`, làm cổng A cho nhóm Nút lớn rồi dừng chờ duyệt."
