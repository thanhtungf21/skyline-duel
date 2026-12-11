# Brief gộp: Rương Thần Tài và Chìa Thần Tài (SD-18 FC-3)

Đợt này gộp với đợt hình Hòm may mắn trong cùng thư mục (`BRIEF.md`), theo quyết định của người dùng ngày 2026-12-08. Đọc `BRIEF.md` trước: phong cách, ràng buộc, hai cổng và cách dựng tờ giữ nguyên. Phần dưới chỉ ghi chỗ khác.

Rương Thần Tài (`docs/plan/sd-18-fortune-chest.md`) đã chạy trong Cửa hàng › Đạo cụ › Hòm và trong Túi (commit `e83581e` cho màn quay). Hình đang là **viên đá vàng vẽ bằng code**, rương và chìa trùng hình nhau. Ảnh màn hiện tại: `captures/2026-12-08/sd18-ruong-than-tai/` (`03-vong-moi-960.png` có rương trên bệ gỗ giữa vòng 18 ô) và `captures/2026-12-08/sd18-tui-hom/` (Túi).

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-08/sd17-hom/out/sd18/`.

**Làm qua hai cổng duyệt, dừng ở mỗi cổng.** Có thể trình cổng A của rương cùng lúc với lượt sửa cổng A của Hòm may mắn, nhưng là tờ riêng.

## 1. Món

| Mục | Rương Thần Tài | Chìa Thần Tài |
| --- | --- | --- |
| id trong kho | `chest_fortune` | `key_fortune` |
| Tên tệp | `chest_fortune.png` (đóng), `chest_fortune_open.png` (mở nắp) | `key_fortune.png` |
| Công dụng | Mở ra vòng 18 ô, quay tối đa 8 lượt | Lượt quay thứ k cần k chìa |
| Màu chủ | Vàng `#d9a42c` là chủ, sơn đỏ thẫm `#9e2a1e` làm mảng phụ, viền đồng | Đồng thau `#b8862b` |
| Dấu hiệu | Đồng xu tròn lỗ vuông làm khóa hoặc huy hiệu nắp (hình chung, không lấy từ game nào) | Đầu chìa hình đồng xu lỗ vuông, khớp với khóa của rương |
| Chữ trên hình | Không | Không |

**Phải khác hẳn Hòm may mắn.** Hòm may mắn là đỏ cam `#c4411b`. Rương Thần Tài phải nhận ra ở 18 px nhờ **vàng là màu chủ** và đồng xu, không chỉ nhờ dáng. Đặt cạnh nhau trong cùng lưới Đạo cụ › Hòm.

## 2. Hướng cho cổng A

Rương dùng **cùng ba dáng** đã vẽ ở cổng A Hòm may mắn (`out/concept/nguyen-ban-A.png`, `-B.png`, `-C.png` làm ảnh tham chiếu dáng), đổi vật liệu và dấu hiệu sang Thần Tài:

| Hướng | Mô tả |
| --- | --- |
| A′ · Rương khí cầu vàng | Dáng A, thân sơn đỏ thẫm, nắp vòm và hai đai vàng to, khóa đồng xu thay khóa đám mây |
| B′ · Hộp quà vàng | Dáng B, thân vàng, ruy băng đỏ thẫm, giữa nơ là đồng xu |
| C′ · Hòm hải tặc vàng | Dáng C, gỗ đỏ thẫm, đai và góc bọc vàng, huy hiệu tròn khắc đồng xu thay dấu "?" |

Người dùng chọn hướng hòm và hướng rương **khác nhau**, để hai món không lẫn. Mỗi hướng rương có bản đóng và bản mở (nắp bật khoảng 60°, trong lòng mảng vàng phẳng), đáy cùng dòng y.

Chìa vẽ **hai phương án**, cùng nét với rương:
- K1: chìa đồng thau, đầu đồng xu lỗ vuông, răng chìa ngắn hai nấc.
- K2: chìa đồng thau, đầu tròn có đồng xu nhỏ nổi ở giữa, thân dày hơn, có tua đỏ ngắn.

Chìa đặt chéo khoảng 35°, nhận ra ở 18 px, không lẫn với đá cường hóa hay bùa.

## 3. Cổng A · Concept (`out/sd18/concept/`)

Một tờ PNG `cong-a-ruong-chia.png`, dựng bằng script như `out/concept/dung-to.py`:
- Ba hướng rương, mỗi hướng hai bản (đóng, mở) ở khoảng 192 px. Hai phương án chìa ở khoảng 192 px.
- Các cỡ trong game, trên hai nền giấy `#f6e9cb` viền `#b98d55` và nền ô Túi `#23465a` viền `#537082` trên tấm `#102436`:
  - rương **110 px** trên bệ gỗ tròn (`#5a3112` đường kính 116, `#7a4218` đường kính 80), như giữa vòng quay ở `03-vong-moi-960.png`;
  - rương và chìa ở **56 px** (thẻ lưới, ô Túi), **40 px** (dải Đã nhận), **32 px** (giỏ), **18 px** (dòng tỉ lệ).
- Hàng so ở 56 và 18 px: ba hướng Hòm may mắn của cổng A, Bùa may 15% và đá cường hóa C1, để thấy rương và chìa khác hẳn.
- Nhãn bằng script, không để AI vẽ chữ. Lưu prompt vào `out/sd18/concept/prompt.md`.

**Dừng chờ người dùng chọn hướng rương, phương án chìa và duyệt bản đóng, bản mở.**

## 4. Cổng B · Bản nháp ingame (`out/sd18/ingame/`)

Chỉ làm khi cổng A đã duyệt.
- Xuất ba PNG RGBA nền trong suốt thật, ô 192×192, chừa 6 px mỗi bên, theo đoạn mã trong `docs/skills/skyline-item-icon/SKILL.md`. Đáy rương cùng dòng y ở bản đóng và bản mở.
- Render Godot 960×540 và 640×360 qua màn hình ảo, không ghi đè `art/`. `ui/player_ui.gd` có `material_preview_dir`: trỏ nó vào `out/sd18/ingame/` trong một kịch bản chụp riêng (mẫu: `tools/captures/sd11_material_icons.gd` cách đặt thư mục, `tools/captures/sd18_fortune_chest.gd` và `tools/captures/sd18_bag_boxes.gd` cách chụp), rồi chụp:
  - Đạo cụ › Hòm: thẻ rương, thẻ chìa cạnh thẻ Hòm may mắn;
  - màn Rương Thần Tài: chưa có rương (bản đóng làm nhạt), vòng mới, sau 5 lượt;
  - Túi › Đạo cụ › Hòm: ô rương, ô chìa, ô chi tiết.
- `GHI-CHU-INGAME.md`: cỡ đo được, chỗ lệch so với concept.

**Dừng chờ người dùng duyệt.**

## 5. Sau duyệt (Claude làm, không thuộc đợt này)

- Chép vào `art/items/stones/` (thư mục `S.material` đọc), bật mipmaps.
- Màn quay dùng bản mở khi đèn đang chạy và sau khi trúng. Chạy `tests/ui_smoke.gd`, `tests/fortune_chest.gd`, chụp lại hai kịch bản trên.

## 6. Ràng buộc

Như `BRIEF.md` mục 6. Đồng xu lỗ vuông là hình chung; không chép hình rương, chìa, tên riêng hay hiệu ứng của Gunny, DDTank hay game khác.

## 7. Kết quả cổng A (2026-12-08)

Người dùng duyệt trong `out/sd18/concept/cong-a-ruong-chia.png`:
- Rương: **C′ · Hòm hải tặc vàng**, cả bản đóng và bản mở.
- Chìa: **K1 · Đầu đồng xu**.
- Hòm may mắn: hướng **A** (khác dáng rương C′).

Làm cổng B (mục 4) với C′ và K1. Ảnh nguồn ImageGen ghi trong `out/sd18/concept/prompt.md`. Ở thẻ lưới Đạo cụ › Hòm, đặt rương cạnh Hòm may mắn hướng A từ `out/ingame/` của cùng lượt.
