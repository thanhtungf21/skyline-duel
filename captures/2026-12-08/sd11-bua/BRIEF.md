# Brief: vẽ icon Bùa may 25% và Bùa bảo vệ

Hai bùa rèn đang vẽ bằng code (`S.charm` trong `ui/player_ui.gd`): sao vàng bốn cánh và khiên xanh trên bệ gỗ phẳng. Đây là bản tạm, giữ trong game tới khi icon mới qua cổng B. Đợt này vẽ icon thật theo kiểu bùa của gunny-online, nét Skyline.

Brief này tách phần bùa ra khỏi `captures/2026-12-08/sd11-da-cuong-hoa/BRIEF.md`. Người dùng cho làm bùa ngay (2026-12-08), không chờ bộ đá qua cổng A.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-08/sd11-bua/out/`.

**Làm qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: tờ ở mục 3. Sửa theo góp ý tới khi được duyệt.
2. Cổng B · Bản nháp ingame: chỉ làm khi cổng A đã duyệt.

## 1. Đọc trước

- **Tờ tham khảo `ref-bua-tham-khao.png`** (cùng thư mục): bùa gunny-online, bùa code hiện tại trong Xưởng, nét Skyline đã duyệt, yêu cầu.
- `ref/craft-material-5.png` (Bùa may 25%), `ref/craft-material-6.png` (Bùa bảo vệ), `ref/craft-material-0.png` (đá cấp 1 để so). Nguồn: gunny-online (Gunny Java 7.9.22, commit `65a65c7`). Chỉ học dáng, bố cục và bảng màu, **không chép pixel**.
- `docs/workflow/asset-requests.md`, mục hai cổng duyệt.
- `docs/skills/skyline-item-icon/SKILL.md` và `prompt.md` cùng thư mục: phong cách icon đã khóa, cỡ 192×192, kiểm ở 19 px.
- Icon mẫu nét đã duyệt: `art/items/illustrated/teleport.png`, `freeze.png`, `stealth.png`.
- Bộ đá cường hóa mới nhất: `captures/2026-12-08/sd11-da-cuong-hoa/out/concept/` (bản có số lượt cao nhất). Bùa phải khác hẳn đá.

## 2. Món

| Mục | Bùa may mắn 25% | Bùa bảo vệ |
| --- | --- | --- |
| id trong kho | `charm_lucky` | `charm_protect` |
| Tên tệp | `charm_lucky.png` | `charm_protect.png` |
| Công dụng | Tỷ lệ cường hóa ×1,25 | Thất bại không tụt cấp |
| Chủ thể | Ngôi sao vàng **năm cánh**, dày, cánh bo nhẹ, đặt nổi trên bàn gỗ nhỏ | Khiên xanh dáng huy hiệu, có một vệt sáng chéo, đặt nổi trên cùng kiểu bàn gỗ |
| Màu chủ | Vàng ấm, khác đá C4 hổ phách (nghiêng cam) | Xanh lam sáng, khác đá C2 |
| Chữ trên hình | Không | Không |
| Đọc ở 19 px | Nhận ra ngôi sao và bàn gỗ | Nhận ra khiên và bàn gỗ |

**Bàn gỗ là dấu hiệu chung của mọi bùa**, như gunny-online: mặt bàn nhìn nghiêng từ trên, hai hoặc bốn chân ngắn, gỗ nâu ấm. Hai bùa dùng **cùng một bàn**, chỉ khác vật đặt trên. Vật chiếm khoảng 60% chiều cao icon, bàn khoảng 35%.

**Phong cách Skyline đè lên kiểu gunny-online:** viền xanh than bo mềm, 3–4 tông phẳng mỗi màu, một mảng bóng, một cạnh sáng, sáng từ trên trái. **Bỏ** nền ô đen, quầng sáng, tia sáng và hạt sáng rời của gunny-online. Khiên không trong mờ, dùng mảng phẳng.

## 3. Cổng A · Concept (`out/concept/`)

Một tờ PNG `cong-a-bua.png`:
- Hai bùa ở cỡ chi tiết khoảng 192 px, rồi ở 56, 32 và 19 px.
- Hàng 19 px đặt trên nền xanh than HUD (`#183c37`) và trên nền giấy Túi (`#faf4e6`).
- Một hàng đặt hai bùa cạnh đá cường hóa C1 và C5 (bản concept mới nhất) ở 56 và 19 px, để thấy bùa khác hẳn đá.
- Một hàng có bùa code hiện tại (cắt từ `ref-bua-tham-khao.png`, mục 2) và bùa gunny-online để so.
- Lưu prompt đã dùng vào `out/concept/prompt.md`.
- Nhãn và cỡ chữ trên tờ vẽ bằng script (PIL), không để AI vẽ chữ.

**Dừng chờ người dùng duyệt dáng sao, dáng khiên và bàn gỗ.**

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)

- Xuất PNG RGBA nền trong suốt thật, cắt vào ô 192×192, chừa 6 px mỗi bên (đoạn mã trong `SKILL.md`).
- Render Godot ở 960×540 và 640×360 qua màn hình ảo (`docs/workflow/screen-capture.md`), không ghi đè `art/`. Nạp ảnh từ `captures/` bằng `Image.load_from_file` trong một kịch bản chụp riêng, dùng `tools/captures/sd11_forge_enhance.gd` làm mẫu, rồi chụp:
  - Xưởng → Cường hóa: hai ô bùa bên trái (bật và tắt, còn và hết bùa) và lưới Đạo cụ;
  - Túi → Đạo cụ.

**Dừng chờ người dùng duyệt.**

## 5. Sau duyệt (Claude làm, không thuộc đợt này)

- Chép vào `art/items/stones/`, bật mipmaps.
- Thay `S.charm` bằng ảnh trong `ui/player_ui.gd`. Bản hết bùa làm nhạt bằng `modulate`.
- Chạy `tests/ui_smoke.gd`, chụp lại Xưởng và Túi ở hai cỡ.

## 6. Quyết định của người dùng (2026-12-08)

- **Cổng A đã duyệt:** `out/concept/cong-a-bua-v2.png` (lượt 2, prompt `out/concept/prompt-v2.md`). Thay mục 2:
  - Bùa là **lá bùa giấy** dọc, góc trên phải gập, đáy cắt đuôi én, dấu in to ở giữa. **Bỏ bàn gỗ.**
  - Bốn bùa: Bùa may 15% (giấy đỏ, sao), Bùa may 25% (giấy vàng, sao), Bùa may 50% (giấy bảy sắc, sao, hai đốm sáng và bóng tím lệch), Bùa chống hạ cấp (giấy xanh nước biển nhạt, khiên).
  - id và tên tệp: `charm_lucky_15`, `charm_lucky` (giữ id cũ cho 25%), `charm_lucky_50`, `charm_protect`.
- Luật: hệ số ×1,15, ×1,25, ×1,5. Mỗi lượt rèn **chỉ đặt một bùa may**. Giá Vàng của 15% và 50% chưa chốt.
- Góp ý nhẹ khi làm cổng B: sao ở 19 px còn như chấm, có thể phóng sao to hơn khoảng 10%; bóng tím của bùa 50% không được chạm mép khi cắt vào ô 192×192 chừa 6 px.
- Cổng B: làm đủ bốn tệp, chụp Xưởng → Cường hóa (ô bùa may hiện bùa đang chọn) và Túi → Đạo cụ như mục 4.
