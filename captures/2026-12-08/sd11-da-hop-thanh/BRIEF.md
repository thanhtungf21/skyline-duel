# Brief: vẽ icon đá Hợp thành, bốn họ thuộc tính, cấp 1–5

Bốn họ đá thuộc tính dùng ở tab Hợp thành của Xưởng đang là hình vẽ bằng code (`S.stone` trong `ui/player_ui.gd`). Mọi họ, mọi cấp cùng một dáng, chỉ khác màu. Đợt này vẽ icon riêng cho 20 viên (4 họ × 5 cấp), **cùng bộ với đá cường hóa** đang làm ở `captures/2026-12-08/sd11-da-cuong-hoa/`.

Đợt này **chưa tích hợp**: không sửa `art/`, `equipment/`, `battle/`, `ui/`. Mọi kết quả ghi vào `captures/2026-12-08/sd11-da-hop-thanh/out/`.

**Làm qua hai cổng duyệt.** Dừng ở mỗi cổng, trình người dùng và chờ trả lời.
1. Cổng A · Concept: 8 viên mốc (cấp 1 và cấp 5 của mỗi họ). Sửa theo góp ý tới khi được duyệt.
2. Cổng B · Bản nháp ingame: đủ 20 viên. Chỉ làm khi cổng A đã duyệt.

**Chỉ bắt đầu khi bộ đá cường hóa đã qua cổng A**, vì đá Hợp thành dùng lại dáng, nét và luật mài của bộ đó.

## 1. Đọc trước

- `docs/workflow/asset-requests.md`, mục hai cổng duyệt.
- `docs/skills/skyline-item-icon/SKILL.md` và `prompt.md` cùng thư mục: phong cách icon đã khóa, cỡ 192×192, kiểm ở 19 px.
- Icon mẫu nét đã duyệt: `art/items/illustrated/teleport.png`, `freeze.png`, `stealth.png`.
- Bộ đá cường hóa đã duyệt cổng A: `captures/2026-12-08/sd11-da-cuong-hoa/out/concept/` (bản mới nhất được duyệt) và `BRIEF.md` cùng thư mục, mục 6.
- Luật: `docs/plan/sd-11-equipment.md`, mục Hợp thành. Hợp thành thay bậc thấp hơn của cùng thuộc tính, mỗi cấp cộng `cấp × 2` điểm.
- Tham chiếu Gunny 4.1 (DDTank41, commit `7fcb552`, gói `gemstone`): `ref-gunny41-ngoc-thuoc-tinh.png`. Mỗi thuộc tính là một viên ngọc màu riêng có **ký hiệu khắc** ở giữa (kiếm, khiên, cánh, sao). Chỉ học cách gắn ký hiệu lên đá, **không chép pixel, dáng hay ký hiệu**.
- gunny-online không có đá thuộc tính, không có tham chiếu ở bản đó.

## 2. Món

| Họ | id trong kho | Chỉ số | Màu chủ (theo `Stones.COLORS`) | Ký hiệu khắc |
| --- | --- | --- | --- | --- |
| Chu Tước | `stone_attack_1` … `_5` | Công | đỏ cam `#d96752` | Lông vũ chim lửa, ba lông xòe |
| Huyền Vũ | `stone_defence_1` … `_5` | Thủ | xanh `#6885c5` | Mai rùa lục giác |
| Thanh Long | `stone_agility_1` … `_5` | Nhanh | lục `#6b9b45` | Xoáy gió hai vòng |
| Bạch Hổ | `stone_luck_1` … `_5` | May mắn | tím `#9d69b6` | Ba vết vuốt hổ |

Tên tệp đề xuất trùng id: `stone_attack_1.png` … `stone_luck_5.png`.

**Phân biệt với đá cường hóa (bắt buộc):** đá Hợp thành **luôn có ký hiệu khắc**, đá cường hóa **không bao giờ có**. Màu một số họ gần màu đá cường hóa (Chu Tước gần C3, Huyền Vũ gần C2). Ở 19 px, ký hiệu phải là thứ tách hai loại.

**Phân biệt họ:** màu chủ và ký hiệu. Ở 19 px, bốn họ cùng cấp phải tách được chỉ nhờ màu. Ký hiệu đọc được từ 32 px trở lên.

**Phân biệt cấp:** dùng chung luật dáng với đá cường hóa, cấp càng cao càng mài: C1 thô, C2 tinh thể thô, C3 nửa thô nửa mài, C4 mài, C5 mài kiểu khiên. Ký hiệu khắc giữ nguyên ở mọi cấp, chỉ rõ và sắc hơn khi lên cấp. Màu chủ giữ nguyên, có thể đậm dần. Số cấp do game vẽ ("C1"…"C5" ở góc ô), không vẽ chữ hay số trên hình.

**Phong cách Skyline:** viền xanh than bo mềm, 3–4 tông mỗi màu, một mảng bóng, một cạnh sáng trắng, sáng từ trên trái. Ký hiệu là mảng khắc chìm một tông tối hơn cộng một viền sáng mảnh, không phát sáng. Không nền ô, không khung, không hào quang, không hạt sáng rời.

## 3. Cổng A · Concept (`out/concept/`)

Một tờ PNG `cong-a-da-hop-thanh.png`:
- 8 viên mốc (cấp 1 và cấp 5 của bốn họ) ở cỡ chi tiết khoảng 192 px, rồi ở 56, 32 và 19 px.
- Hàng 19 px đặt trên nền xanh than HUD (`#183c37`) và trên nền giấy Túi (`#faf4e6`).
- Một hàng đặt mỗi viên Hợp thành cạnh viên đá cường hóa cùng cấp (đã duyệt), ở 56 và 19 px, để thấy hai loại khác nhau.
- Một hàng có icon cũ (chụp `S.stone` của bốn họ) để so.
- Lưu prompt đã dùng vào `out/concept/prompt.md`.
- Nhãn và cỡ chữ trên tờ vẽ bằng script (PIL), không để AI vẽ chữ.

**Dừng chờ người dùng duyệt ký hiệu, màu bốn họ và cách tách với đá cường hóa.**

## 4. Cổng B · Bản nháp ingame (`out/ingame/`)

- Vẽ đủ 20 viên theo bản cổng A đã duyệt.
- Xuất PNG RGBA nền trong suốt thật, cắt vào ô 192×192, chừa 6 px mỗi bên (đoạn mã trong `SKILL.md`).
- Render Godot ở 960×540 và 640×360 qua màn hình ảo (`docs/workflow/screen-capture.md`), không ghi đè `art/`. Nạp ảnh từ `captures/` bằng `Image.load_from_file` trong một kịch bản chụp riêng, rồi chụp:
  - Xưởng → Hợp thành, lưới đá có đủ bốn họ;
  - Xưởng → Dung luyện (gộp 4 viên lên một cấp);
  - Túi → Đạo cụ, có cả đá cường hóa lẫn đá Hợp thành.

**Dừng chờ người dùng duyệt.**

## 5. Sau duyệt (Claude làm, không thuộc đợt này)

- Chép vào `art/items/stones/`, bật mipmaps.
- Thay `S.stone` cho bốn họ trong `ui/forge_panel.gd` và `ui/equipment.gd`.
- Chạy `tests/ui_smoke.gd`, chụp lại Xưởng và Túi ở hai cỡ.

## 6. Quyết định của người dùng (2026-12-08)

- **Cổng A đã duyệt:** `out/concept/cong-a-da-hop-thanh-phoi-mau.png` (năm dáng theo `cong-a-da-hop-thanh-5-cap-v2.png`). Người dùng đã yêu cầu Codex làm tiếp cổng B.
- Thay mục 2 ở các điểm sau:
  - Đá Hợp thành là **quặng mờ**, tách với đá cường hóa nhờ chất liệu, không dùng chung dáng với bộ đá cường hóa.
  - **C1–C3 để trơn**, chỉ C4 và C5 có ký hiệu khắc.
  - **Bạch Hổ màu vàng** `#f2d582` như Gunny, thay tím. Code đã đổi `Stones.COLORS`.
- Góp ý nhẹ khi làm cổng B, không bắt buộc: C1 ở 19 px còn như ba chấm; lông vũ Chu Tước mảnh ở 32 px; C5 bát giác cân đối dễ giống đồng xu; Bạch Hổ hơi chìm trên nền Túi.
